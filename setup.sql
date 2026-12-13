-- ReSTORE application workspace: database setup.
-- Run once in Supabase: SQL Editor > New query > paste everything > Run.

create table if not exists public.members (
  user_id uuid primary key references auth.users on delete cascade,
  email text,
  name text,
  org text check (org in ('scml','metropolia','hvl','bochum','newp')),
  role text not null default 'partner' check (role in ('partner','reviewer')),
  approved boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.kv (
  col text not null,
  id text not null,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid(),
  primary key (col, id)
);
-- People the coordinator has added; linked to their login at first sign-in.
create table if not exists public.invites (
  email text primary key,
  name text,
  org text check (org in ('scml','metropolia','hvl','bochum','newp')),
  role text not null default 'partner' check (role in ('partner','reviewer')),
  created_at timestamptz not null default now()
);
alter table public.invites enable row level security;

create index if not exists kv_fid on public.kv (col, (data->>'fid'));

alter table public.members enable row level security;
alter table public.kv enable row level security;

create or replace function public.is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from members where user_id = auth.uid() and approved) $$;

create or replace function public.is_reviewer() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from members where user_id = auth.uid() and approved and role = 'reviewer') $$;

create or replace function public.me_org() returns text
language sql stable security definer set search_path = public as $$
  select org from members where user_id = auth.uid() and approved $$;

-- Which organisation writes each answer (mirrors the page).
create or replace function public.field_owner(fid text) returns text
language sql immutable as $$
  select case
    when fid like 'org.%' then split_part(fid, '.', 2)
    when fid like 'wp3.%' then 'hvl'
    when fid like 'wp4.%' then 'metropolia'
    when fid like 'wp5.%' then 'bochum'
    when fid = 'part.third' then 'newp'
    when fid = 'imp.diss' then 'bochum'
    else 'scml' end $$;

-- strict = also check the status a partner may set.
create or replace function public.can_write(c text, k text, d jsonb, strict boolean) returns boolean
language sql stable security definer set search_path = public as $$
  select is_reviewer() or (is_member() and case c
    when 'f' then field_owner(d->>'fid') = me_org()
                  and (not strict or coalesce(d->>'status','') in ('', 'draft', 'submitted', 'changes'))
    when 'c' then true
    when 'h' then true
    when 'd' then (k like 'newp\_%' and me_org() = 'newp') or k = 'type_' || me_org()
    when 'a' then (k = 'wp3' and me_org() = 'hvl') or (k = 'wp4' and me_org() = 'metropolia') or (k = 'wp5' and me_org() = 'bochum')
    when 'k' then k = me_org()
    else false end) $$;

drop policy if exists kv_read on public.kv;
drop policy if exists kv_insert on public.kv;
drop policy if exists kv_update on public.kv;
drop policy if exists kv_delete on public.kv;
create policy kv_read on public.kv for select to authenticated using (is_member());
create policy kv_insert on public.kv for insert to authenticated with check (can_write(col, id, data, true));
create policy kv_update on public.kv for update to authenticated using (can_write(col, id, data, false)) with check (can_write(col, id, data, true));
create policy kv_delete on public.kv for delete to authenticated using (is_reviewer());

-- Called by the page at sign-in: links the login to the person the coordinator added.
create or replace function public.claim_invite() returns void
language sql security definer set search_path = public as $$
  insert into members (user_id, email, name, org, role, approved)
  select auth.uid(), i.email, i.name, i.org, i.role, true
  from invites i where lower(i.email) = lower(auth.jwt() ->> 'email')
  on conflict (user_id) do nothing $$;
revoke execute on function public.claim_invite() from public, anon;
grant execute on function public.claim_invite() to authenticated;

drop policy if exists inv_admin on public.invites;
create policy inv_admin on public.invites for all to authenticated using (is_reviewer()) with check (is_reviewer());

drop policy if exists m_read on public.members;
drop policy if exists m_join on public.members;
drop policy if exists m_admin on public.members;
create policy m_read on public.members for select to authenticated using (user_id = auth.uid() or is_member());
create policy m_admin on public.members for update to authenticated using (is_reviewer()) with check (is_reviewer());

-- New Supabase projects no longer grant table access to signed-in users automatically.
-- Row-level security above still decides who sees and changes what.
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.kv to authenticated;
grant select, insert, update, delete on public.invites to authenticated;
grant select, update on public.members to authenticated;

-- Live updates between partners.
do $$ begin
  alter publication supabase_realtime add table public.kv;
exception when duplicate_object then null; end $$;

-- Keeps the free Supabase project awake: a scheduled GitHub Action calls this every few days.
create or replace function public.ping() returns int language sql stable as $$ select 1 $$;
revoke execute on function public.ping() from public;
grant execute on function public.ping() to anon, authenticated;

-- First reviewer: replace the email with yours and run once (before or after creating your login).
-- insert into public.invites (email, name, org, role) values ('your.email@essa.scml.pt', 'Your Name', 'scml', 'reviewer');
