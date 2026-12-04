# Cloudflare Worker migration

This directory contains a separate Cloudflare Workers implementation; the original PHP/MySQL application remains unchanged.

## Current status

- D1 database `acc-alumni` exists and migration `0001_init.sql` has been applied remotely. It contains the schema and course lookup rows only; application records and credentials have not been imported.
- Public GET pages for Home, About, Announcements, and Events are ported, including announcement and event detail views.
- Static assets are served from `../public/assets`.
- The existing Worker still returns `503` for login, registration, alumni, admin, messaging, upload, and other routes that have not been migrated. Do not deploy it as the live site.
- R2 is not enabled for this account, so the `acc-alumni-files` bucket has not been created. Profile photos, message attachments, and private claim documents need R2.
- Gmail SMTP delivery, secrets, secure initial administrator provisioning, data import, and end-to-end testing are not implemented. Do not import production credentials or personal records.

## Local checks

From this directory in PowerShell:

```powershell
npm.cmd run types
npm.cmd run typecheck
npx.cmd wrangler d1 migrations apply acc-alumni --local
npm.cmd run dev
```

Before deploying, enable R2 in the Cloudflare dashboard, create the configured bucket, finish the remaining application routes and email delivery, and verify the complete site end to end. Cloudflare may request billing setup to activate R2; review any plan or payment prompt yourself.
