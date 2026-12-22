# 36. Migrations, redesigns and takeovers

Many agency projects do not start from an empty folder: you inherit a buggy freelancer repo, redesign an old WordPress/Wix/Shopify site, or move a live database with real customers and Google rankings. Careless cutovers break business email (`MX` records!), wipe SEO rankings overnight, lock users out of their accounts or expose leaked secrets left in old git history.

## Rules for the AI

1. Audit before editing. On any inherited codebase or existing site, map everything that exists first (routes, URLs, DNS, email records, database, integrations, secrets, licenses) before touching code.
2. Never overwrite or delete live data, DNS records or old hosting until a full backup is exported, verified and a rollback path is documented.
3. Export **all** existing DNS records (especially `MX`, `TXT`, SPF, DKIM, DMARC, verification tokens) before touching nameservers or domain settings — breaking a client's company email is the fastest way to trigger an emergency!
4. Never copy-paste old password hashes into an incompatible system or email plaintext passwords to users. Check hash compatibility or plan a clean "first sign-in password reset" migration.
5. Map every old ranking URL to its new URL with a permanent redirect (`301`/`308`) before launch. Missing redirects silently tank organic traffic.
6. Rotate any credential, API key or admin account that was previously shared over chat/email, or exposed in git history/previous developer machines.

## Taking over an inherited codebase (Day 1 audit)

Run this read-only audit before promising timelines or pricing:

1. **Ownership & access:** verify the client actually controls the domain registrar, DNS, hosting, Git repo, database, payment gateway, email sender, Search Console and analytics. (Do NOT refactor code while the previous agency still holds the domain hostage!)
2. **Code & history check:** check `package.json`, lockfile, framework versions (EOL/unpatched CVEs?), CI status, git history for committed secrets (run a secret scanner!), and license compliance.
3. **Database & data audit:** check schema drift vs repo migrations, backup status, RLS status (many rushed repos have RLS disabled!), storage bucket privacy and orphan files.
4. **Live environment audit:** verify which env vars exist (names only), which third-party accounts are billed to whose card, cron jobs/webhooks registered and any undocumented scripts.
5. **Rebuild vs stabilize decision:** write an honest short recommendation in `DECISIONS.md` comparing incremental stabilization against a clean rebuild (with cost, SEO risk, downtime and data migration risk for each).

## Redesigning and moving an existing site (SEO-safe)

Follow Google's [site move with URL changes](https://developers.google.com/search/docs/crawling-indexing/site-move-with-url-changes) guidance:

1. **Crawl and inventory the old site:** pull every URL from the old `sitemap.xml`, Google Search Console (top pages by clicks/impressions + backlinks), Analytics and a site crawler.
2. **Build the redirect map:** create a spreadsheet/code table mapping `old_path` → `new_path`.
   - Use direct `301` or `308` permanent redirects (avoid multi-hop chains `A -> B -> C`!).
   - Never redirect every removed page lazily to `/` (Google treats irrelevant redirects to the homepage as soft 404s). Redirect to the closest relevant page, or return a genuine `404`/`410` for truly obsolete pages.
3. **Preserve or improve on-page SEO:** keep titles, headings, key body copy, structured data, image `alt` text and internal links at least as strong as the old site.
4. **Platform exports:**
   - **WordPress:** export XML/REST API JSON + `wp-content/uploads` media + redirect plugin rules + WooCommerce customers/orders/coupons CSV + Yoast/RankMath SEO metadata. Watch for shortcodes and embedded plugin bloat!
   - **Shopify / Wix / Squarespace:** export products, customers, orders, blog posts and URL redirects; confirm custom apps/scripts that need replacement.
5. **Cutover timing:** lower DNS TTL (e.g. to 300 s) 24–48 hours before launch. Launch early on a weekday morning when you and the client are available to monitor.
6. **Keep the old site alive briefly:** move it to a non-indexed private subdomain/snapshot for 2–4 weeks so missing assets, missed forms or old links can be recovered instantly.
7. **Post-move monitoring:** verify the new sitemap in Search Console, watch 404/crawl error reports daily for 2 weeks, and add missing redirects immediately. (If changing domains too, use Search Console's Change of Address tool.)

## Migrating users and database records

### Password hashes and user accounts

- Importing users into **Supabase Auth** (`auth.admin.createUser` or bulk migration): Supabase supports bcrypt (`password_hash`) hashes via admin API in supported workflows; confirm current docs for your Auth version ([Supabase Auth Admin API](https://supabase.com/docs/reference/javascript/auth-admin-createuser)).
- If the old platform uses proprietary hashes, unsupported algorithms or plaintext (flag immediately as a breach/security risk!), migrate user accounts **without passwords** and trigger a friendly branded `"We upgraded our security — set a new password"` flow using single-use reset links. Never email passwords!
- Preserve internal external IDs (`legacy_id`) on migrated tables so invoices, bookings and old support tickets can still be traced accurately.

### Data cleansing and ETL checklist

- Deduplicate emails (case-insensitive `lower(trim(email))`), normalize phone numbers to E.164 (`+91...`), fix encoding issues (mojibake from Latin-1 vs UTF-8), standardize Indian state names/GST codes, and convert local dates/times accurately to UTC `timestamptz`.
- Write migration scripts to be **idempotent** (safe to re-run against staging using `legacy_id` upserts).
- Run a **dry-run count reconciliation**: compare row counts, sum of invoice totals, active bookings and sample records between old DB and new DB before cutting over!
- Never leave personal customer dumps sitting in Downloads folders or committed to git — delete temporary CSV/SQL dumps securely once verified.

## Zero-downtime cutover sequence

1. Rehearse the full import + redirects + smoke test on staging first (measure exact elapsed time!).
2. Freeze content/orders on the old site briefly if delta-syncing (or run an incremental delta sync right after switching).
3. Switch DNS / proxy to the new host (keeping `MX`, `TXT`, SPF, DKIM, DMARC untouched!).
4. Verify HTTPS certificate, apex/`www` redirect, live forms, auth reset emails, webhooks and business email receipt immediately.
5. Watch logs, 404s and error tracker closely for 48 hours; keep the rollback target ready until clean.

## Transferring ownership cleanly

Checklist of platform transfers when taking over from (or handing off to) another developer/agency:

- **Domain registrar:** ICANN transfer lock / auth EPP code + verify registrant email (note: ICANN 60-day transfer lock can apply after registration or registrant contact change — check early!).
- **Cloudflare / DNS:** recreate zone records first, compare side by side, flip nameservers, wait for Active SSL status, never delete old zone immediately.
- **GitHub:** repo Transfer Ownership to client's organization (preserves history, issues, PRs; update local remotes and CI secrets if needed).
- **Vercel / hosting:** transfer project to client's Team/Pro account (update environment variables and domain settings; check commercial terms).
- **Supabase:** transfer organization/project ownership or invite client as Owner, confirm billing card switched before removing yourself.
- **Google properties (GA4, Search Console, Tag Manager, Business Profile):** add client email as **Owner / Primary Owner** before removing previous agency!

## How to verify

- [ ] Full export of old DNS records (`MX`, `TXT`, `CNAME`, `A`) saved safely before any change; email still sends and receives after cutover.
- [ ] Every top URL from the old sitemap and Search Console either loads `200` or redirects in 1 hop (`301`/`308`) to its closest equivalent.
- [ ] Row counts, order totals and sample customer/booking records match between old DB and new DB after migration.
- [ ] Migrated users can sign in or complete password reset cleanly; old leaked/shared secrets have been rotated.
- [ ] Rollback plan and private snapshot of the old site are kept for at least 2–4 weeks post-launch.
- [ ] Zero migration dumps or customer CSVs remain in the repository or unsecured local folders.
