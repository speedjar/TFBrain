# Cloud setup guide: Treeficus Brain

Do these once. Everything is free. Screen names can differ slightly from what is written here because the dashboards change often. Follow the intent if a label is different.

You will end up with three values to give back to me:
1. Supabase **Project URL**
2. Supabase **anon (public) key**
3. Confirmation that `brain.treeficus.com` points to Cloudflare Pages (step C, later)

Do not share any password, the Google client secret or the Supabase **service_role** key in chat or in the repo.

---

## A. Supabase (database, login, files)

1. Go to https://supabase.com and sign up (GitHub or email).
2. **New project**
   - Organization: personal one is fine.
   - Name: `treeficus-brain`
   - Database password: generate a strong one and save it in your password manager.
   - Region: **South Asia (Mumbai)**.
   - Plan: Free.
3. Wait until the project finishes setting up.
4. Open **SQL Editor > New query**, paste the full contents of `supabase/migrations/0001_init.sql`, and click **Run**. It should finish with "Success".
5. In a new query, allow your Google account. Replace the email with the Google account you will sign in with:
   ```sql
   insert into public.allowed_users (email) values ('your-google-email@example.com');
   ```
   Keep this in the dashboard only and never commit your email.
6. Copy your keys: **Project Settings > API** (or **Data API**). Note the **Project URL** and the **anon / publishable key**. The anon key is designed to be public. Never use or share the service_role key.

## B. Google sign-in

1. Go to https://console.cloud.google.com and create a project named `treeficus-brain`.
2. **APIs & Services > OAuth consent screen** (may appear as **Google Auth Platform**).
   - User type: External.
   - App name: Treeficus Brain. Support email and developer email: yours.
   - Scopes: only the defaults (email, profile, openid).
   - Publish the app (move from Testing to In production) so sign-in does not expire. With these basic scopes Google does not require verification.
3. **Credentials > Create credentials > OAuth client ID**
   - Application type: **Web application**.
   - Authorized JavaScript origins: `https://brain.treeficus.com` and, for testing, `http://localhost:8080`.
   - Authorized redirect URIs: `https://<your-project-ref>.supabase.co/auth/v1/callback`. Supabase shows the exact URL on its Google provider page.
   - Create, then copy the **Client ID** and **Client secret**.
4. In Supabase: **Authentication > Providers > Google**. Enable it and paste the Client ID and secret. Save.
5. In Supabase: **Authentication > URL Configuration**
   - Site URL: `https://brain.treeficus.com`
   - Redirect URLs: add **`https://brain.treeficus.com/**`** and **`http://localhost:8080/**`**. Use the `/**` form. The app asks for the address with a trailing slash, and without a match Supabase falls back to the Site URL (symptom: after Google sign-in the browser says it cannot find brain.treeficus.com).
6. After your **first successful sign-in**, go to **Authentication > Sign In / Providers** and turn **off** "Allow new users to sign up". Even without this, the database rules reject any account not in `allowed_users`.

## C. GitHub Pages and the domain (chosen route)

Registrar: Spaceship (nothing to change there). DNS and the existing website: Hostinger. The app page is served by GitHub Pages. Only the `brain` record is added in Hostinger.

1. **Make the repo public:** GitHub, repo `speedjar/TFBrain`, **Settings > General > Danger Zone > Change visibility > Public**. GitHub Pages on a free account needs a public repo. The repo holds code, specs and SQL, no client data.
2. **Turn on Pages:** repo **Settings > Pages > Build and deployment > Source: GitHub Actions**.
3. **Run the first deploy:** push to `main` (or **Actions > Deploy to GitHub Pages > Run workflow**). Wait for the green tick. The site is then reachable at `https://speedjar.github.io/TFBrain/`, which is only a check and will not sign in correctly until the custom domain is set.
4. **Add the DNS record in Hostinger:** hPanel > **Domains > treeficus.com > DNS / Nameservers > DNS records > Add record**
   - Type: `CNAME`
   - Name: `brain`
   - Target: `speedjar.github.io`
   - TTL: default
5. **Set the custom domain in GitHub:** repo **Settings > Pages > Custom domain** = `brain.treeficus.com`, Save. Wait for the "DNS check successful" message (can take a few minutes up to an hour), then tick **Enforce HTTPS**.
6. Open `https://brain.treeficus.com`, click **Continue with Google**. Make sure `https://brain.treeficus.com/**` is in the Supabase Redirect URLs and `https://brain.treeficus.com` is in the Google Authorized JavaScript origins (steps B3 and B5).

Do not delete or edit any other record at Hostinger. The existing `www` and root records, and any email (MX) records, stay as they are.

### Alternative: Cloudflare Workers (not used)
`wrangler.jsonc` is kept in the repo in case Cloudflare is used later. A Cloudflare custom domain needs the whole `treeficus.com` DNS to be managed by Cloudflare, so it was not chosen.

### Alternative: Netlify (not used)
Works with the same single CNAME at Hostinger. The free plan has a monthly credit limit, and each deploy uses credits.

## C (old). Cloudflare Pages and the domain

1. Go to https://dash.cloudflare.com and sign up.
2. Cloudflare has merged Pages into Workers. Open **Workers & Pages > Create application > From Git repository > Connect GitHub**, and pick the `speedjar/TFBrain` repo.
3. Project name: `treeficus-brain` (must match `name` in `wrangler.jsonc`). Production branch: `main`.
4. Build command: `mkdir -p public && cp -r index.html vendor public/`. Deploy command: keep the default `npx wrangler deploy`. Save and Deploy.
5. When the first build finishes, open the `*.workers.dev` address it shows and check the sign-in screen appears. Add that address to the Supabase redirect list (`https://<name>.<account>.workers.dev/**`) and the Google origins if you want to test there.
6. Attach the domain: open the Worker, **Settings > Domains & Routes > Add > Custom domain**, enter `brain.treeficus.com`. A custom domain on Workers needs the domain's DNS to be managed by Cloudflare. If `treeficus.com` DNS is elsewhere, move just DNS hosting for that domain to Cloudflare (change the nameservers at your registrar) or ask me for the alternative.
5. Add `https://brain.treeficus.com` to the Google and Supabase redirect lists from step B if you have not already.

---

## Try it locally before deploying

Cloud sign-in only works when the app is served over http, not when you double-click `index.html`. From the `TF Brain` folder run:

```
python -m http.server 8080 --bind 127.0.0.1
```

Then open http://localhost:8080 in Chrome. This needs `http://localhost:8080` in both the Google "Authorized JavaScript origins" and the Supabase "Redirect URLs" (steps B3 and B5). Opening `index.html` directly from the folder still gives the old local mode.

### Moving your existing data into the cloud (one time)

Your local data lives in the `TF Brain\data` folder (one JSON file per kind of data). To load it into Supabase:
1. Open the cloud copy (http://localhost:8080 or https://brain.treeficus.com) and sign in with Google.
2. Go to **Settings > Backup & data > Import from data folder**.
3. In the folder picker choose the **`data`** folder itself (the one containing `leads.json`, `clients.json` and so on) and confirm. The browser may ask to allow access to the files.
4. The app shows what it found (for example "31 leads, 2 clients, 23 tasks..."), downloads a safety backup of whatever is in the cloud now, replaces the cloud data with the folder contents, and syncs.
5. Check the counts on the dashboard, then in Supabase **Table Editor** (for example `leads` should show your rows).

This replaces everything in the cloud database, so do it once. The local `data` folder is not changed. Keep it as a backup.

Alternative: in the old local copy use **Export JSON**, then in the cloud copy use **Import JSON**.

## Network Radar (LinkedIn analysis)
`network.html` is deployed with the app at `https://brain.treeficus.com/network.html` and needs no Supabase or Google setup. Open it from the **Network Radar** link in the Brain sidebar. To use it:
1. LinkedIn > Settings & Privacy > Data privacy > **Get a copy of your data** > tick **Connections** > Request archive.
2. Unzip the email download and drop the connections file (`.xlsx` or `Connections.csv`) onto the page. If you keep your list in Excel, use a sheet with First Name, Last Name, URL, Company, Position and Connected On columns.
3. The data stays in your browser. Do not commit the file (`.gitignore` already excludes `Connections*.csv` and LinkedIn zips).

## Checks after setup
- In Supabase **Table Editor** you should see 15 tables (`leads`, `clients`, `tasks` and so on) with a lock icon (RLS enabled).
- **Authentication > Users** shows your Google account after the first sign-in.
- Table Editor and API access with a different Google account must return no rows.

## Backups (free plan has none)
Use the app's Export JSON each week. I will add a scheduled export later.

## Keep-alive
Free Supabase projects pause after about a week without activity. Opening the app regularly avoids this. I will add a small scheduled ping as an extra safety.
