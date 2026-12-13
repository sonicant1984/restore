# ReSTORE application workspace

A shared writing space for the ReSTORE Erasmus+ KA220-HED 2027 application. Each partner signs in and writes their own answers. ESSAlcoitão (SCML) reviews and approves them, then exports the full draft.

- **Hosting:** GitHub Pages, for `index.html` and `config.js`.
- **Data and logins:** Supabase. `setup.sql` creates the tables and access rules.
- **Proposal content:** the 2026 reference texts are loaded into Supabase from a separate file. That file is kept out of this repository.

## Setup, step by step

### 1. Supabase project (about 10 minutes)
1. Sign in at https://supabase.com and press **New project**.
   - Name: `restore`.
   - Region: an EU region, such as Frankfurt or Ireland.
   - Save the database password somewhere safe. You don't need it for this setup.
2. Open **SQL Editor**, then **New query**. Paste all of `setup.sql` and press **Run**.
3. Open a second **New query**. Open `seed-content-CONFIDENTIAL.sql` from the Website folder on your PC (it is not in GitHub) in Notepad. Select everything (Ctrl+A), copy, paste it into the query and press **Run**.
4. Go to **Authentication → Sign In / Providers**. Switch **Allow new users to sign up** off and save.
   - Why: only the coordinator creates logins, so nobody else can register.
5. Press **Connect**, or go to **Project Settings → API Keys**. Copy:
   - the **Project URL**;
   - the **publishable key**, which starts with `sb_publishable_`, or the legacy **anon public** key.

   Never copy the *secret* or *service_role* key.

### 2. GitHub Pages (about 5 minutes)
The repository https://github.com/sonicant1984/restore already exists and holds all the site files. It is public, which the free plan needs for Pages; the code holds no proposal text.
1. In the repository, open `config.js` and press the pencil icon (**Edit**). Replace the two `YOUR-…` values with the Project URL and publishable key from step 1, then press **Commit changes**.
2. Go to **Settings → Pages**.
   - Source: **Deploy from a branch**.
   - Branch: `main`, folder `/ (root)`.
   - Press **Save**.
3. After one or two minutes the site is live at https://sonicant1984.github.io/restore/.

### 3. Connect the two
1. In Supabase go to **Authentication → URL Configuration**.
2. Set **Site URL** to the GitHub Pages address and save.

### 4. Your own login, as the first reviewer
1. In Supabase **SQL Editor**, run the following with your own email and name:

   ```sql
   insert into public.invites (email, name, org, role) values ('your.email@essa.scml.pt', 'Your Name', 'scml', 'reviewer');
   ```

2. Go to **Authentication → Users → Add user → Create new user**. Enter the same email and a password, tick **Auto Confirm User**, and create the user.
3. Open the site and sign in. You are now a reviewer.

### 5. Adding each team member (you choose the passwords)
1. On the site, open **People and account**. Under **Add a person**, enter their name, email, organisation and role, and press **Add person**.
2. In Supabase, go to **Authentication → Users → Add user → Create new user**. Use the same email and a password you choose, and tick **Auto Confirm User**.
3. Send them the site link, their email and their password. When they first sign in they are linked to their organisation automatically.
4. Everyone can change their own password under **People and account**.
5. To pause someone, set their access to **Paused** on the same page.
6. To reset a forgotten password: in Supabase **Authentication → Users**, delete that user, then create them again with the same email and a new password. Their answers and their organisation are kept.

## Finding your way around the site
- **On a computer:** a sidebar on the left lists every section. **Partners** (one page per organisation, form section 4) and **Work packages** (WP1 to WP5, with the lead partner of each) are always open beneath it. Every entry shows how many of its answers are approved.
- **On a phone:** the menu runs along the top. **Partners ▾** and **Work packages ▾** open a second row with the individual pages.
- **Main pages:** Overview, My tasks, Context, Partners, Relevance, Partnership, Work packages, Impact, Summary, Budget, People and account, and for reviewers only the Tools: Preview (the whole application assembled in form order, with character-limit flags and print or save as PDF) and Export (downloads and backups).
- **Header:** days left to the partner input date (31 January 2027) and to the EU deadline (9 March 2027, 12:00 Brussels), plus the organisation you are writing for.

## Who can do what (enforced by the database)
- **Not added on the People page, or paused:** sees nothing.
- **Approved partners:** read everything and comment anywhere. They edit only:
  - their organisation's answers, contacts and organisation type;
  - the work packages they lead: HVL WP3, Metropolia WP4 and Bochum WP5;
  - the dissemination answer, for Bochum.
- **Submitting:** partners can submit an answer, but cannot approve it.
- **Reviewers (SCML):** edit and approve everything, set the budget and decisions, and manage people.

## Keeping the workspace safe
- **Backups:** the free Supabase plan keeps none. Reviewers find **Download backup (.json)** under **Export**. Do it weekly and keep the file in the Website folder on your PC, never in this public repository. **Restore from a backup** on the same page puts the saved records back.
- **Staying awake:** a free Supabase project pauses after 7 days without use. The GitHub Action *Keep Supabase awake* calls the database twice a week. GitHub switches scheduled Actions off after 60 days without commits; re-enable it under **Actions** if that happens.
- **Unsaved text:** if a save fails, the page keeps trying, keeps the text in the browser and warns before the tab closes. On the next visit it offers to restore any text that never reached the workspace.
- **After updating `setup.sql`:** run the whole file again in the SQL Editor. It is safe to re-run and keeps all data.

## Not in this version
- **"Improve with Claude":** this button needs an Anthropic API key held on a server. It could be added later as a Supabase Edge Function.
- **"Forgot password" emails:** these need your own email sender, for example a free Brevo account under **Authentication → Emails → SMTP**. Until then, the coordinator sets new passwords in Supabase.
