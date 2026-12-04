<<<<<<< HEAD
# ACC Alumni Management System

A web-based alumni records platform for **Aklan Catholic College**, built from the ACC Alumni System blueprint. Alumni register once with a verified email, keep personal details in one place, and maintain a separate record for every education level they completed (Kindergarten through College), including College employment information with a record of when it last changed. The alumni office gets an admin panel for records, reports, messaging, announcements and events.

## Tech stack

| Layer    | Technology                                   |
| -------- | -------------------------------------------- |
| Frontend | HTML5, CSS3, vanilla JavaScript (no build step) |
| Backend  | PHP 8.1+ (tested on PHP 8.2), procedural + PDO |
| Database | MySQL 5.7+ / MariaDB 10.4+                   |
| Mail     | PHPMailer 6 over SMTP (optional)             |
| Server   | Apache (XAMPP) or PHP's built-in web server  |

No JavaScript framework and no bundler are required. All pages are server-rendered PHP; the only AJAX features are the message thread (polls `public/api/messages.php` every 5 seconds) and the cascading country → state → city address selector (queries `public/api/locations/`). Both fall back to normal form posts without JavaScript.

## Features

**Public site**
- Landing page with live counts, latest announcements and upcoming events
- Announcement and event listings plus detail pages (event categories, schedules, locations, images)
- Event RSVP: on events where the admin enables it, logged-in alumni mark Going / Not going and can change their answer; response counts show on the event page
- Registration with country-code phone selector, six-digit email verification (15-minute expiry), login, logout
- One-account-per-alumnus policy: duplicate email, Gmail dot/plus aliases, School ID per level, and claimed identity (same name and birth date under a different email) are rejected with login/reset links; admins cannot add a second record for a person who already has one
- Forgot-password / reset-password flow using the same verification codes
- **Claim Profile** without a School ID: fuzzy biographical matching against unclaimed records, email OTP, or a manual verification request with an optional document

**Alumni portal**
- Dashboard with profile banner and one card per education level
- Shared personal-information editor (name, gender, civil status, birth date, structured address, contact number, password)
- Add an education level (levels already on file are hidden), edit or remove a level record
- College employment details (status, job title, employer) per College record; job title and employer are required when employed or self-employed, and the last change date is displayed
- Optional profile picture per level (JPG/PNG, max 2 MB)
- Six education levels: Kindergarten, Elementary, High School (the pre-K-12 four-year programme, recorded as 1st–4th Year), Junior High School, Senior High School and College
- Edit history page showing every change made to the account's records
- Message thread with the alumni office

**Admin panel**
- Dashboard with record/account/message counts, education-level breakdown, recent activity and College employment summary
- Searchable, filterable alumni records (name/email/school ID/reference, level, year, employment, country, city, ZIP) with pagination
- Add, view and edit records; add a missing level for an existing email without duplicating personal info
- Profile claim queue: review manual requests and private documents, link an unclaimed record, approve and email a one-time access link, resend it, or reject with notes
- CSV / Excel / Word bulk import with a validation preview, per-row errors, course-name checking and a forgiving minimal-column mode
- Excel-compatible export of the current alumni list
- Reports page: totals, gender distribution, College employment rate, graduates by course/year/month, printable layout and summary/records export
- Messages inbox with conversation list, unread badges and polling chat
- Announcement and event management (drafts/publish toggle, images, delete, in-page preview)
- Event response list: per-event Going / Not going counts on the events table plus a full responder list (name, email, response, date)
- Administrator accounts: create additional office logins and change any admin password (every change is written to the activity log)
- My Profile page where each administrator can change their own full name, username, email and profile picture
- Activity log of admin actions

## Requirements

- PHP **8.1 or newer** with `pdo_mysql`, `fileinfo`, `mbstring`, `session` and `zlib` extensions (`zlib` is enabled by default and is only used by the location importer)
- MySQL **5.7+** or MariaDB **10.4+**
- Composer (optional; PHPMailer is already vendored in `vendor/`)
- Apache with `mod_rewrite` is **not** required

## Project structure

```
alumni/
├── app/                    Application bootstrap and shared logic
│   ├── bootstrap.php       Loads config, DB, helpers, auth, mailer, session
│   ├── config.php          .env reader and global constants
│   ├── database.php        PDO connection + db_one/db_all/db_run helpers
│   ├── helpers.php         Escaping, URLs, flash, CSRF, uploads, formatting, cached JSON
│   ├── locations.php       Country/state/city lookup, postal rules, address validation
│   ├── auth.php            Alumni/admin sessions, throttled login attempts
│   ├── records.php         Record validation, insert/update, shared personal data
│   ├── otp.php             Six-digit code storage, expiry, throttling and activation
│   ├── claims.php          Fuzzy record matching, claim requests, access tokens
│   ├── history.php         Edit-history writing
│   ├── mailer.php          PHPMailer SMTP with log-file fallback
│   └── views/              Shared header/footer, cards, pagination partials
├── database/
│   ├── schema.sql          Creates the acc_alumni database and 14 tables
│   ├── seed.sql            Optional demo accounts, records and content
│   ├── import-locations.php  Imports the GeoNames directory (CLI)
│   ├── locations/          GeoNames dataset files + attribution
│   └── migrations/         Incremental SQL for existing installations
├── public/                 Web root — point Apache here
│   ├── index.php           Public landing page
│   ├── about.php           About the college / system
│   ├── announcements.php, announcement.php
│   ├── events.php, event.php
│   ├── register.php, verify.php, login.php, logout.php
│   ├── forgot-password.php, reset-password.php
│   ├── claim.php, claim-access.php   Profile claim form + one-time access link
│   ├── alumni/             Alumni portal (records, editing, history, messages)
│   ├── admin/              Admin panel (records, claims, reports, messages, content)
│   ├── api/messages.php    JSON chat endpoint (GET poll / POST send, edit, delete)
│   ├── api/locations/      countries.php, states.php, cities.php (cached JSON)
│   ├── assets/             css/style.css, js/app.js, img/acc-logo.jpg
│   └── uploads/            profile/, events/, announcements/, admins/ and messages/ upload folders
├── storage/
│   ├── logs/               mail.log when SMTP is not configured
│   ├── claims/             Private verification documents (never web-accessible)
│   └── tmp/                Scratch space
├── composer.json           Optional PHPMailer dependency
├── .env.example            Configuration template
└── README.md
```

## Setup

### 1. Place the project

For XAMPP, copy the project to `C:\xampp\htdocs\acc-alumni` (or clone it there).

Recommended: point an Apache virtual host's `DocumentRoot` at the `public/` folder. If you would rather use the default `htdocs` URL, keep the project in `htdocs/acc-alumni`, set `APP_URL=http://localhost/acc-alumni/public` in `.env`, and open that URL. The app never hard-codes paths, so both layouts work.

### 2. Create the database

Start MySQL in the XAMPP Control Panel, then import the schema:

```bash
mysql -u root -p < database/schema.sql
mysql -u root -p < database/seed.sql   # optional demo data
```

Or in phpMyAdmin: **Import** → choose `database/schema.sql`, then optionally `database/seed.sql`.

`schema.sql` creates the `acc_alumni` database and its tables, including the default administrator and the official course list. `seed.sql` adds demo alumni, announcements, events, messages and history entries.

After creating the schema, import the global country / state / city directory:

```bash
php database/import-locations.php --fresh
```

This reads the bundled GeoNames files in `database/locations/` and takes roughly 10-15 seconds. It creates 252 countries, about 4,000 states/provinces and about 170,000 cities/municipalities. The directory is required for the address dropdowns; without it the location selector falls back to free-text fields.

Existing installations upgrading from an older schema should run both migrations once:

```bash
mysql -u root -p < database/migrations/2026-11-14-course-standardization.sql
mysql -u root -p < database/migrations/2026-11-14-global-locations.sql
```

The course migration creates the `courses` table, seeds the official programs, and lists any existing records whose course is not on the list so they can be corrected. The locations migration creates the `countries`/`states`/`cities` tables, adds the six structured address columns to `alumni`, backfills the old `address` text into `street_address` (country `PH`), and adds the geographic indexes. Re-run the importer afterwards.

### 3. Configure the environment

```bash
cp .env.example .env
```

Edit `.env`:

| Variable        | Purpose                                                        |
| --------------- | -------------------------------------------------------------- |
| `APP_URL`       | Public base URL, no trailing slash (e.g. `http://localhost/acc-alumni/public`) |
| `APP_DEBUG`     | Show PHP errors locally; **set to `false` in production**      |
| `APP_TIMEZONE`  | Display/storage timezone, default `Asia/Manila`                |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS` | Database connection |
| `MAIL_*`        | SMTP settings for verification/reset emails                    |
| `DEV_SHOW_CODE` | Show the six-digit code on screen when mail is unavailable; **set to `false` in production** |

If `MAIL_HOST` is left empty (or PHPMailer is not installed), outgoing messages are written to `storage/logs/mail.log` instead of being sent. With `DEV_SHOW_CODE=true`, the code is also printed on the verification/reset page during development.

### 4. PHPMailer and Gmail SMTP

PHPMailer 6.12 is already vendored in `vendor/phpmailer/phpmailer`, so no install step is required. If you prefer Composer, `composer install` produces the same result. Without PHPMailer (or with `MAIL_HOST` empty) the app still runs and writes mail to `storage/logs/mail.log`.

To deliver through Gmail:

1. Open the Google account that will send the mail → **Security** → turn on **2-Step Verification**.
2. Still under Security, open **App passwords**, create one for "Mail", and copy the 16-character password.
3. Fill `.env`:

```dotenv
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=your.address@gmail.com
MAIL_PASSWORD=abcdefghijklmnop      # the 16-character App Password, no spaces
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS=                  # blank = use MAIL_USERNAME
```

A normal Gmail password will **not** work. Google rewrites or rejects a From address that the signed-in account does not own, which is why `MAIL_FROM_ADDRESS` should stay blank (or equal `MAIL_USERNAME`) unless the account has a verified alias. Port 465 works too with `MAIL_ENCRYPTION=ssl`.

Each send is recorded in `storage/logs/mail.log` as `SENT`, `FAILED` (with the SMTP error) or `NOT-SENT (SMTP not configured)`. After changing `.env`, no restart is needed for the PHP built-in server.

### 5. Set permissions

Ensure the web server can write to:

```
public/uploads/profile/
public/uploads/events/
storage/logs/
storage/tmp/
```

On Linux/macOS: `chmod -R 775 public/uploads storage`.

### 6. Run

**XAMPP/Apache:** start Apache and open the `APP_URL` from your `.env`.

**PHP built-in server (no Apache):**

```bash
php -S localhost:8000 -t public public/router.php
```

Then set `APP_URL=http://localhost:8000` in `.env`. The optional `public/router.php` argument maps `/verify-otp` and `/resend-otp` to their API files; plain `php -S localhost:8000 -t public` also works, using `/api/verify-otp.php` and `/api/resend-otp.php` directly. The built-in server is for development only.

## Default accounts

| Role   | Login                                 | Password      |
| ------ | ------------------------------------- | ------------- |
| Admin  | `admin`                               | `Admin@123`   |
| Alumni | `maria.santos@example.com` (demo)     | `Alumni@123`  |

Admin sign-in: `/admin/login.php`. Alumni sign-in: `/login.php`.

Change the administrator password and remove the demo account before using the system with real data.

## How email verification works

Registration does not create an account immediately. It stores a pending request in `email_verifications`; the account and alumni record are created only after the six-digit code is confirmed.

1. **Generate and save** — `register.php` validates the form, uploads the photo to `storage/tmp/`, and calls `otp_store()` (`app/otp.php`). That writes the pending form data (including the bcrypt password hash) plus a bcrypt hash of a random six-digit code with `expires_at = NOW() + INTERVAL 15 MINUTE` and `purpose = registration`. Codes are never stored in plain text.
2. **Send** — `send_verification_email()` sends the code through PHPMailer over SMTP. When SMTP is not configured (or sending fails), the message is written to `storage/logs/mail.log`. With `DEV_SHOW_CODE=true` the current code is also shown on the verification page.
3. **Verify and activate** — `verify.php` (or `POST /verify-otp`) checks the hash and expiry via `otp_check()`, then `otp_activate_registration()` runs one transaction: it creates the `alumni_accounts` row, claims the matching admin-entered `alumni` row in place (or inserts a new record), moves the temporary photo, deletes the code, and the session is logged in. Because an account only exists after this step, an existing account is itself the "email verified" state.
4. **Resend** — `POST /resend-otp` (or the button on `verify.php`) replaces the pending code, restarts the 15-minute window, and re-sends the email. Repeated requests are throttled per email + IP, with a 60-second cooldown between sends.
5. **Password reset** — `forgot-password.php` stores a code with `purpose = reset`; `reset-password.php` verifies it and writes the new bcrypt password.
6. Codes are single-use. Wrong codes are counted per email and block verification for 15 minutes after 12 failures; resend requests are capped at 5 per 15 minutes.

### OTP endpoints

| Method | URL | Body | Success |
| ------ | --- | ---- | ------- |
| `POST` | `/verify-otp` | `email`, `code`, `csrf_token` | `{ "ok": true, "redirect": ".../alumni/index.php" }` and the session is logged in |
| `POST` | `/resend-otp` | `email`, `purpose` (`registration` or `reset`), `csrf_token` | `{ "ok": true }` plus `dev_code` when `DEV_SHOW_CODE=true` |

Both endpoints return JSON and require a POST request plus the session CSRF token (form field `csrf_token` or header `X-CSRF-Token`; the token is exposed in `<meta name="csrf-token">`). Status codes: `419` stale session, `422` invalid input or wrong/expired code (`expired: true` when expired), `429` throttled (`retry_after` seconds), `409` duplicate/claimed record, `410` no pending verification, `405` wrong method, `500` unexpected failure.

`/verify-otp` and `/resend-otp` are aliases for `api/verify-otp.php` and `api/resend-otp.php`, handled by `public/.htaccess` on Apache or `public/router.php` on the PHP built-in server (run with `php -S localhost:8000 -t public public/router.php`). The `/api/...php` paths work everywhere without rewriting.


## One account per alumnus

The existing `alumni` rows act as the master list, so no separate approval table is needed. Registration enforces three layers:

1. **Database constraints** — `alumni_accounts.email` is UNIQUE, and `alumni` has UNIQUE `(email, education_level)` plus UNIQUE `(school_id, education_level)`. Contact numbers are intentionally not unique because family members often share one.
2. **Master-list checks** — the submitted School ID must not already exist for the same education level under a different email, and the same first name + last name + date of birth must not already belong to a registered account. A record the admin entered but nobody has claimed can still be claimed: `verify.php` updates that existing row in place instead of inserting a duplicate.
3. **Email verification** — the account is only created after the six-digit code is confirmed, so unverified addresses cannot hold a record.

Duplicate email and identity errors include direct **Log in** and **Reset password** links. The same School ID guard runs when an alumnus adds/edits a level and when an admin adds/edits a record.

## Claiming an existing profile (no School ID)

`public/claim.php` lets an alumnus who is already on the master list open an account without knowing their School ID. The logic lives in `app/claims.php`.

### Automatic biographical matching

A record is **unclaimed** when no `alumni_accounts` row uses its email. The matcher only considers unclaimed **College** records, because course and graduation year are College-level fields.

1. **Hard filters** — exact `date_of_birth`, exact `year_graduated` and the canonical course name from the official `courses` list.
2. **Fuzzy names** — `claim_clean_name()` lowercases, strips accents, punctuation and extra spaces. `claim_similarity()` combines Levenshtein and `similar_text`, treats spacing-only differences as 0.98, and `claim_first_name_similarity()` tolerates an extra given name (for example "Maria Clara" vs "Maria"). Middle names add weight only when both sides have one. Suffixes such as Jr./Sr. do not affect the score.
3. **Threshold** — the weighted score (55% last name, 45% first name, or 50/40/10 with middle names) must reach **0.82**. If two records are within 0.02 and have different emails, the result is ambiguous and the applicant is sent to manual review.
4. **Email match** — the email entered must equal the email on the record. If it differs, the page never reveals the real address: it shows a masked hint (`masked_email()`) and switches to manual review, so a third party cannot enumerate addresses.
5. **OTP activation** — a match is stored like a normal registration but the payload includes `claim_record_id`. After the six-digit code is confirmed, `otp_activate_registration()` links that exact row, keeps the official name, School ID and education data, and only applies a new contact number. Account creation and record linking share one transaction.

Claim attempts are throttled to 10 per 15 minutes per session.

### Manual verification fallback

If matching fails, or the applicant clicks **Request manual verification** (`claim.php?manual=1`), they submit the same biographical details (course optional), a note, and an optional document:

- JPG, PNG or PDF up to 5 MB, validated with `finfo` and `getimagesize()`.
- Files are stored under `storage/claims/` with a random name, outside the web root, and are streamed only to signed-in admins through `admin/claim-document.php`.
- Only one pending or approved request is allowed per email address.

### Admin review queue

- `admin/claims.php` lists requests with All / Pending / Approved / Rejected / Completed tabs and name/email/School ID search.
- `admin/claim-view.php` shows the claim details, private document preview, and the possible record found by the matcher.
- **Approve & Send Access Link** requires selecting an unclaimed alumni record (search is available). Approval stores the target record, generates a 32-byte token, stores only its SHA-256 hash, and emails a link that expires after **7 days**.
- **Resend** issues a new token and invalidates the previous link. **Reject** records review notes and leaves the record unclaimed; the applicant may submit a new request.
- If email delivery fails, the review page displays the raw link so the office can send it manually.

`claim-access.php?token=...` validates the token, lets the applicant set a password, creates the account, links the approved record, updates the record email when approval intentionally used a different address, marks the claim `used`, and clears the token. Access attempts are throttled to 8 per 15 minutes.

Existing installations must run `database/migrations/2026-11-14-profile-claims.sql` (safe to repeat). Fresh installs get `profile_claims` from `database/schema.sql`.

For announcement photos and types, run `database/migrations/2026-11-18-announcement-categories-images.sql` (safe to repeat). For administrator profile pictures, run `database/migrations/2026-11-19-admin-avatars.sql` (safe to repeat). For chat photos, editing and deleted-message placeholders, run `database/migrations/2026-11-19-message-attachments-editing.sql` (safe to repeat). For imports without an email column, run `database/migrations/2026-11-19-alumni-email-optional.sql` (safe to repeat).

## Course / program list

The `courses` table is the single source of truth for undergraduate programs (`id`, `code`, `name`, `sort_order`). The 21 official programs are seeded by `schema.sql`, so the public registration form, the alumni add/edit forms, the admin add/edit forms, and the CSV importer all render the same list.

- The Course field is a `<select>`; free-text entry is not possible in the UI.
- `validate_record()` rejects any value that does not match an official program (comparison ignores case and extra whitespace, and the stored value is rewritten to the official spelling).
- `normalize_record()` clears the course for non-College levels, matching the existing level rules.
- Admin → Alumni Records → **Import CSV** parses the uploaded file, shows every row in a preview table with per-field errors, highlights an invalid course in red, and only imports rows without errors. A downloadable Excel sample (Name, Birthday, Address, City / Municipality, Province, Education Level, Course, Year Graduated) lists a few old alumni to replace with your own list — it has no Reference No column because reference numbers are generated on import — and a CSV template documents every recognized column. Imported records stay unclaimed until the alumnus registers. A name column is the only required header: a single “Name” column is split into first/middle/last (and suffix), an “Age” column is ignored, and email, gender, contact number, School ID, country, grade level, graduation period, employment status, job title and employer may be left blank. A course column infers the College level, and blank emails are stored as NULL so many imported records can share the same level.

To change the list later, update the `courses` table and keep `sort_order` for the dropdown order; existing alumni rows keep the canonical name they were saved with.

## Global locations and structured addresses

Addresses are stored as structured fields instead of one free-text line, so the directory can be filtered and exported geographically:

| Column | Notes |
| ------ | ----- |
| `country_code` / `country_name` | ISO 3166-1 alpha-2 code plus the official name, resolved from `countries` |
| `state_name` | State / province / region from `states` |
| `city_name` | City / municipality from `cities` |
| `zip_code` | `VARCHAR(20)`, so alphanumeric international codes fit |
| `street_address` | Optional house number, street or barangay |

`schema.sql` also creates the `countries`, `states` and `cities` tables, and indexes `alumni.country_name`, `alumni.city_name` and `alumni.zip_code` for the admin directory.

### Data source and import

The bundled dataset is from [GeoNames](https://www.geonames.org) and is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The files and their contents are described in `database/locations/README.md`. The importer streams the gzip file directly, so the PHP `zip` extension is not needed.

```bash
php database/import-locations.php --fresh   # empty and repopulate
php database/import-locations.php           # upsert without deleting
```

Philippine addresses are normalised into a natural hierarchy: GeoNames first-level regions are skipped in favour of the 83 provinces (`admin2`), the National Capital Region becomes a single state, and municipalities/cities are grouped under their province. Countries without first-level regions get a synthetic state named after the country, and countries whose cities have no province match are skipped. Barangay-prefixed records are omitted to keep city lists readable.

### Lookup API

All three endpoints return JSON and are safe to cache publicly for a week:

```text
GET /api/locations/countries.php
GET /api/locations/states.php?country=PH
GET /api/locations/cities.php?country=PH&state=Aklan
```

- `countries` returns `code`, `name`, `has_postal`, `postal_format` and `postal_regex`.
- `states` returns the country's postal rules plus `states` and `has_states`.
- `cities` returns the canonical `state`, `cities` and `has_cities`; an unknown state for a country that has a state directory is rejected with HTTP 422.
- Responses send `Cache-Control: public, max-age=604800, stale-while-revalidate=86400`, an `ETag`, and answer `If-None-Match` with `304 Not Modified`.

### Frontend component

`app/views/location-selector.php` renders the reusable Country → State → City → ZIP → Street block. It is included by public registration, the alumni profile editor, admin add/edit and the CSV importer previews. `public/assets/js/app.js` enhances it with:

- search boxes that filter the country, state and city selects;
- dependent loading from the JSON endpoints, with stale-response guards;
- a free-text fallback for countries or states that have no directory data;
- automatic disabling and clearing of the ZIP field for countries that do not use postal codes;
- no duplicate `name` submission — hidden controls are disabled.

Without JavaScript the form still works across multiple submissions: the server re-renders the saved country's states, then the saved state's cities.

### Validation

`normalize_location()` canonicalises the country code and official spellings, clears the ZIP for countries without postal codes, and trims the street line. `validate_location()` enforces:

- a valid country from the directory;
- a state from the directory when the country has states, otherwise a free-text state up to 150 characters;
- a city from the directory when the selected state has cities, otherwise free text up to 150 characters;
- a ZIP matching the country's GeoNames format or regex (for example `5600` for PH, `12345-6789` for US), maximum 20 characters;
- a street address of at most 255 characters.

The same rules run for public registration, profile editing, add-level copying, admin add/edit, and every row of a CSV import. Invalid rows are highlighted in the importer preview and skipped.

### Admin filters and exports

Admin → Alumni Records adds **Country**, **City / Municipality** and **ZIP / Postal Code** filters, backed by the new indexes. The city input suggests cities for the selected country. The same filters apply to the printable records report, whose export now has separate Street Address, City, State, ZIP and Country columns. CSV import/export and the downloadable template use the six field names above (`country_code` instead of `address`).

## Security notes for production

- Set `APP_DEBUG=false`, `DEV_SHOW_CODE=false`, and configure real SMTP credentials.
- Serve only the `public/` directory; keep `app/`, `database/`, `storage/` and `.env` outside the document root.
- Use HTTPS and set `APP_URL` to the `https://` address so session cookies are marked `secure`.
- Uploaded files are renamed, MIME-validated with `finfo` plus `getimagesize`, capped at 2 MB, and `public/uploads/.htaccess` blocks script execution on Apache.
- All SQL uses prepared statements; all dynamic output is escaped with `e()`; state-changing requests require a CSRF token.
- Delete the default admin and demo alumni after provisioning real accounts.

## Troubleshooting

- **Styles or images 404** — `APP_URL` does not match the URL you opened. It must include the same scheme, host, port and subfolder as the browser address.
- **Database connection failed** — check `DB_*` values and confirm MySQL is running on that port. `APP_DEBUG=true` prints the PDO message.
- **Verification code "expired"** — codes live for 15 minutes; request a new one. Times are stored in `APP_TIMEZONE`, and the DB session timezone is aligned automatically.
- **Mail not arriving** — read `storage/logs/mail.log`: `NOT-SENT (SMTP not configured)` means `MAIL_HOST`/`MAIL_USERNAME` are empty; `FAILED` includes the SMTP error. For Gmail use an App Password (not the normal password), keep `MAIL_FROM_ADDRESS` blank or equal to `MAIL_USERNAME`, and check Spam/All Mail. Port 587 uses `tls`, port 465 uses `ssl`.
- **Uploads rejected** — only JPG/PNG up to 2 MB are accepted.
- **Login throttled** — wait a few minutes; repeated failures are rate-limited per username/IP.
- **Claim access link rejected** — access links are single-use and expire 7 days after approval. In the admin claim page, use **Resend access link**; the previous link immediately stops working.
- **No automatic claim match** — matching requires the exact birthdate, course and graduation year on the record, plus a name score of at least 0.82. If the email on file has changed, use **Request manual verification** and upload a supporting document.

## Database overview

| Table                | Purpose                                                        |
| -------------------- | -------------------------------------------------------------- |
| `courses`            | Official undergraduate programs (single source of truth)      |
| `countries`          | ISO codes, names, phone codes and postal-code rules            |
| `states`             | First-level regions; Philippine provinces and NCR              |
| `cities`             | Cities / municipalities, linked to a state                     |
| `alumni`             | One row per education level; personal fields shared by email   |
| `alumni_accounts`    | Verified login accounts (email + bcrypt password)              |
| `email_verifications`| Hashed 6-digit codes for registration and password reset       |
| `profile_claims`     | Manual identity requests, uploaded documents and one-time access tokens |
| `messages`           | Alumni ↔ admin chat: text, photos, read flags, edits  |
| `edit_history`       | Field-level change log, `record_id` NULL for shared personal data |
| `announcements`      | Admin-authored news with publish/draft state, type (general / alumni achievement / event notice) and optional photo |
| `events`             | School/alumni events with schedule, location, image            |
| `admins`             | Alumni-office accounts                                         |
| `activity_logs`      | Admin action audit trail                                       |
=======
# ACC_Alumni
>>>>>>> 929e7a8bf7b59bd40066aeaec418e25190365a3b
