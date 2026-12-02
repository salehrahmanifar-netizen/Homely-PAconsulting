# Supabase account setup

The app uses Supabase Auth for email/password sign-up, sign-in, email verification, and password recovery. Tasks, points, completion progress, unlocked badges, streaks, wellbeing answers, help requests, and settings are stored in the user's JSONB record in `public.account_data`. Row-level security restricts access to the signed-in user's own row.

## Host on GitHub Pages

The repository's GitHub Actions Pages workflow publishes the app over HTTPS. It uses the existing HTML file as the site's `index.html` and includes `supabase-config.js`.

1. Create a **public** GitHub repository (required for free GitHub Pages) and push the project files, including the workflow.
2. In the repository, open **Settings → Pages** and select **GitHub Actions** as the build and deployment source.
3. Push to the `main` branch, or run the workflow manually from **Actions**. After deployment, the site URL is `https://<owner>.github.io/<repository>/`.

The repository contents are public. Never commit or publish Supabase secret/service-role keys. `supabase-config.js` contains the public browser config fallback; the Pages workflow can override it from the Actions variables `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`. Only a Supabase publishable key (or legacy anon key) may be used in either place.

## Configure the Supabase project

1. Create a Supabase project and keep its database password and service-role key private.
2. In the Supabase SQL Editor, run [`supabase-account-data.sql`](./supabase-account-data.sql).
3. In **Authentication → Providers → Email**, require email confirmation. Set the minimum password length to at least 12 characters and enable leaked-password protection when available.
4. Configure the site's HTTPS URL and exact sign-up/recovery redirect URLs under **Authentication → URL Configuration**. For local development, use a local HTTP server on `localhost`; opening this HTML file with `file://` is intentionally not supported for account access.
5. Add the deployed HTTPS origin and local development URL to the redirect allow list. Configure email rate limits and CAPTCHA/anti-bot protection in the Supabase project.
6. To override the checked-in public fallback, in the GitHub repository open **Settings → Secrets and variables → Actions → Variables** and add:
   - `SUPABASE_URL`: the project's HTTPS URL from **Project Settings → API**.
   - `SUPABASE_PUBLISHABLE_KEY`: its publishable key (or legacy anon key) from **Project Settings → API**.
   These values are intended for browser use. Do not use a `service_role` or secret key.
7. Push to `main` or run the Pages workflow manually. It writes the two public values into the generated `supabase-config.js` in the deployment artifact when both Actions variables are set; otherwise the checked-in fallback is used. The Supabase JavaScript client is loaded from jsDelivr.

To run the SQL script, open the Supabase project dashboard, select **SQL Editor → New query**, paste the complete contents of [`supabase-account-data.sql`](./supabase-account-data.sql), and choose **Run**. The app expects the resulting `public.account_data` table to be available to the authenticated role.

## Data and privacy

The app syncs tasks, points, wellbeing answers/results, help requests, and settings after the user signs in and acknowledges the sync notice. The wellbeing and help-request fields may contain sensitive personal information. Before public launch, provide a privacy notice explaining the controller, purpose, legal basis, retention, international processing, and how users can access or delete their account data. Obtain any consent required for the applicable jurisdiction.

Account deletion in Supabase cascades to `account_data`, but this static app does not yet provide a self-service account deletion flow. Add and test a trusted server-side deletion path before production use; never expose the service-role key to implement it in the browser.

The 30-day task streak is currently recorded by the browser. Device dates and client-side data can be changed, so the “discount coming soon” reward is only a placeholder and must not qualify anyone for a real discount. Before connecting a live offer, verify streak events and eligibility on a trusted server and publish the partner's actual terms and redemption process.

## Security checks before launch

- Test with two accounts: each should read and change only its own `account_data` row.
- Verify email confirmation, password reset, and redirect handling on the deployed HTTPS origin.
- Keep RLS enabled. Do not add a public/anonymous policy to `account_data`.
- Review Supabase Auth rate limits, email delivery, backups, retention, and project access controls.
- The browser stores the auth session in `sessionStorage`; only the temporary PKCE verifier is kept in `localStorage` so email links can complete in a newly opened tab. Do not serve the app with unsafe inline script changes or third-party scripts you do not trust.
