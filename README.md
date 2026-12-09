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
3. Open a second **New query**. Open `seed-content-CONFIDENTIAL.sql` in Notepad, select everything (Ctrl+A), copy, paste it into the query and press **Run**.
4. Go to **Authentication → Sign In / Providers → Email**. Keep Email enabled, switch **Confirm email** off and save.
   - Why: without your own email server, Supabase only sends emails to your own team.
   - What replaces it: nobody can see anything until ESSAlcoitão approves them on the People page.
5. Press **Connect**, or go to **Project Settings → API Keys**. Copy:
   - the **Project URL**;
   - the **publishable key**, which starts with `sb_publishable_`, or the legacy **anon public** key.

   Never copy the *secret* or *service_role* key.
6. Open `config.js` in Notepad. Replace the two `YOUR-…` values and save.

### 2. GitHub Pages (about 10 minutes)
1. On https://github.com press **New repository**.
   - Name: `restore`.
   - Visibility: **Public**. The free plan needs a public repository for Pages, and the code holds no proposal text.
   - Tick **Add a README**.
2. Press **Add file → Upload files**. Drag in `index.html`, `config.js`, `setup.sql` and `README.md`, then press **Commit changes**.
3. Go to **Settings → Pages**.
   - Source: **Deploy from a branch**.
   - Branch: `main`, folder `/ (root)`.
   - Press **Save**.
4. After one or two minutes the site is live at `https://sonicant1984.github.io/restore/`.

### 3. Connect the two
1. In Supabase go to **Authentication → URL Configuration**.
2. Set **Site URL** to the GitHub Pages address and save.

### 4. First sign-in and making yourself reviewer
1. Open the site. Type your email and a password of at least 8 characters, then press **Create account**.
2. Press **Sign in**. Fill in your name, choose ESSAlcoitão, and press **Request access**.
3. In Supabase **SQL Editor** run the following, with your own email:

   ```sql
   update public.members set approved = true, role = 'reviewer' where email = 'your.email@essa.scml.pt';
   ```

4. Reload the site. You are now a reviewer.

### 5. Invite the partners
1. Send the site link to each partner contact.
2. They create an account and request access for their organisation.
3. You approve them on the **People** page. You can also make Ana a reviewer there.

## Who can do what (enforced by the database)
- **Before approval:** nobody sees anything.
- **Approved partners:** read everything and comment anywhere. They edit only:
  - their organisation's answers, contacts and organisation type;
  - the work packages they lead: HVL WP3, Metropolia WP4 and Bochum WP5;
  - the dissemination answer, for Bochum.
- **Submitting:** partners can submit an answer, but cannot approve it.
- **Reviewers (SCML):** edit and approve everything, set the budget and decisions, and manage people.

## Not in this version
- **"Improve with Claude":** this button needs an Anthropic API key held on a server. It could be added later as a Supabase Edge Function.
- **Password reset emails:** these need your own email sender, for example a free Brevo account under **Authentication → Emails → SMTP**. Until then, a reviewer can delete the user in Supabase under **Authentication → Users**, and the person signs up again.
