# Supabase account setup

The app uses Supabase Auth for password verification and account recovery. Account data is stored in `public.account_data`; database row-level security restricts every operation to the signed-in user's own row.

## Host on GitHub Pages

The workflow at [`.github/workflows/pages.yml`](./.github/workflows/pages.yml) publishes the app over HTTPS. It uses the existing HTML file as the site's `index.html` and includes `supabase-config.js`.

1. Create a **public** GitHub repository (required for free GitHub Pages) and push the project files, including the workflow.
2. In the repository, open **Settings → Pages** and select **GitHub Actions** as the build and deployment source.
3. Push to the `main` branch, or run the workflow manually from **Actions**. After deployment, the site URL is `https://<owner>.github.io/<repository>/`.

The repository contents are public. Do not commit credentials or Supabase secret/service-role keys. The included `supabase-config.js` contains empty placeholders; account sign-in remains unavailable until configured as described below.

## Configure the Supabase project

1. Create a Supabase project and keep its database password and service-role key private.
2. In the Supabase SQL Editor, run [`supabase-account-data.sql`](./supabase-account-data.sql).
3. In **Authentication → Providers → Email**, require email confirmation. Set the minimum password length to at least 12 characters and enable leaked-password protection when available.
4. Configure the site's HTTPS URL and exact sign-up/recovery redirect URLs under **Authentication → URL Configuration**. For local development, use a local HTTP server on `localhost`; opening this HTML file with `file://` is intentionally not supported for account access.
5. Add the deployed HTTPS origin and local development URL to the redirect allow list. Configure email rate limits and CAPTCHA/anti-bot protection in the Supabase project.
6. Put the project URL and its **publishable** key in `supabase-config.js`. A publishable key is expected in browser code; never put a `service_role` or secret key there.
7. Host the HTML file and `supabase-config.js` together on HTTPS. The Supabase JavaScript client is loaded from jsDelivr.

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
