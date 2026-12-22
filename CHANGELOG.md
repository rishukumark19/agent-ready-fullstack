# Changelog

## v2.1 — 2026-12-23

Release-evidence upgrade and live 22 Dec 2026 regulatory/repo verification (with PGlite Postgres tests and `Test-ClientExport.ps1`).

### Added to `project-kit/`

- **5 runnable starter SQL & hardened CI templates (`ai-docs/templates/config/`):**
  - `tenant-contract.sql` (`app_private` schema, composite `(tenant_id, id)` FKs, `SECURITY DEFINER`, explicit `revoke all` + grants, RLS)
  - `pgtap-tenant-contract.sql` (8 negative + positive pgTAP isolation tests incl. `42501` & `23503`)
  - `billing-inbox-outbox.sql` (`billing.inbox`, leased `billing.outbox`, 4 independent money state streams: `payment`/`refund`/`dispute`/`settlement`, anti-regression CTE guard)
  - `db-contract.yml` (hardened GitHub Actions `supabase start` -> `db reset --local` -> `test db`)
  - `security-scan.yml` (hardened Trivy `vuln,misconfig,secret` scan with SHA pin + digest placeholder)
- **New safety gate script:** `Test-ClientExport.ps1` (pure ASCII, PowerShell 5.1 safe) — scans a client repo and exits `1` if private `agency-kit/` files/references, `.env*`, key files, Playwright `storageState`/traces, unpinned `REPLACE_WITH_REVIEWED_DIGEST`, or high-signal secret prefixes appear (values redacted).
- **Real Postgres SQL verification (PGlite WebAssembly Postgres):** executed and verified `tenant-contract.sql` (all 8 pgTAP-equivalent assertions + `anon` denial + instant suspension), `billing-inbox-outbox.sql` (anti-regression CTE, amount mismatch block, duplicate webhook guard, schema lock), and the booking `btree_gist` + `tstzrange` exclusion constraint (`23P01` overlap rejection, back-to-back `[)` allowed, cancelled overlap allowed).
- **New checklist:** `ai-docs/checklists/release-evidence.md` (10 high-value acceptance proof gates + single end-to-end launch rehearsal + clean-clone CI command contract).

### Added to `agency-kit/` (PRIVATE)

- **New client template (now 9):** `templates/client/APPLICABILITY_AND_LICENSE_REGISTER.md` (law-status register + deployed-artifact license procurement table).
- **12 nightmare scenarios with starter contract clauses** added to `agency-kit/guides/08-difficult-client-situations.md`.
- Updated `agency-kit/guides/03-proposals-contracts-and-payments.md` with **Income-tax Act, 2025 §393** (from 1 Apr 2026: rows `6(i)`, `6(iii)`, `8(v)`), **GST Notification 10/2023-CT / IRP 30-day ≥₹10 Cr**, **RBI `P0802` caveat**, and **FIRA vs physical FIRC**.

### Verified 2026 corrections merged into existing guides

- `guides/20`: DPDP Rules 2025 phased tranches (Gazette 13 Nov 2025 -> immediate / Nov 2026 / May 2027), fiduciary vs processor, no blanket localization myth.
- `guides/24`: Live 22 Dec 2026 repo flags (`cal.diy` non-production warning, `NocoDB` SUL, `Saleor` storefront FSL, `Medusa` nested `ENTERPRISE-LICENSE.md`, `Invoice Ninja` ELv2, `Documenso`/`ToolJet`/`Frappe CRM`/`Kimai` AGPL-3.0, `Vendure` dual GPLv3/commercial, `Budibase` GPLv3+BSL, `vidstack` deprecated for Video.js 10, `Playwright 1.66` dropped Node 20 testing, 3 archived, 4 stale, 2 404s, 10 renamed repos).
- `guides/26`: `calcom/cal.diy` non-production warning, FullCalendar v7.2.0 MIT vs paid Scheduler.
- `guides/27`: Razorpay live activation (`1+5` URLs, sample invoice, test creds), refunds (`5–7d`, `6-mo` limit, fees not reversed), GST e-invoicing IRP 30-day cap, RBI PA 2025 Master Direction (upd. 11 Nov 2026), 4-stream billing pointer, commerce license warnings.
- `guides/30`: TRAI DLT PE–TM chain enforcement (11 Dec 2024+).
- `guides/32`: UIDAI **Circular No. 14 of 2025 (4 Nov 2025)** — Aadhaar Data Vault (ADV) & Reference Keys.
- `guides/34`: India IT Rules Amendment 2026 (26 Feb 2026 corrigenda) — audio/visual/AV SGI scope vs plain text.
- `guides/38`: CERT-In 6h NOT after RCA + India log residency warning; RPwD / GIGW 3.0 / *Rajive Raturi* nuance.
- `guides/39`: Deployed-artifact/tag license clearance, `NOASSERTION` = not cleared, procurement line template.
- `checklists/pre-launch.md`: named form-inbox owner, cutover mail/OAuth/webhook check, allowlist logging, `release-evidence.md` gate.
- `AGENTS.md`, `ai-docs/README.md`, `agency-kit/README.md`, `setup-new-client.ps1` synced.

## v2.0 — 2026-12-22

Major expansion closing v1's blind spots across multi-interface apps (admin panels, staff views, customer portals), real-world product domains, India/global regulations, migrations, self-hosting, asset licensing, and the private business side of running a web agency.

### Added to `project-kit/` (safe to copy into client repos)

- **15 new guides (`25`–`39`):**
  - `25-admin-panels-and-dashboards.md` (multi-interface architecture, RBAC/MFA, audit logs, tables, soft delete, KPI honesty)
  - `26-booking-and-scheduling.md` (exclusion constraints, buffers, timezones/DST, holds/expiry, reschedules, `.ics`, Google Calendar)
  - `27-ecommerce.md` (build vs Shopify/Medusa, stock locking, GST Rule 46, Consumer Protection E-Commerce Rules, Legal Metrology, CCPA Dark Patterns, BIS IS 19000, COD/RTO)
  - `28-content-management.md` (Git/MDX vs Payload/Sanity/Strapi/Directus, draft preview, revalidation, redirects, XSS/media safety)
  - `29-multi-tenancy-teams-and-subscriptions.md` (`org_id` + RLS isolation, invites, RBI e-mandate ₹15k/₹1L & tokenization, dunning, offboarding)
  - `30-notifications-messaging-and-realtime.md` (outbox/idempotency, TRAI DLT SMS, WhatsApp Cloud API per-delivered pricing vs `wa.me`, Web Push/iOS, OTP fraud, Realtime RLS)
  - `31-search-filters-maps-and-location.md` (Postgres FTS/trigram, URL-synced filters, cursor pagination, PostGIS, Google Maps March 2025 per-SKU caps, MapLibre/OSM)
  - `32-internationalization-and-india-formats.md` (`Intl`, `en-IN` lakh/crore, `Asia/Kolkata`, FY Apr–Mar, phone/PIN/GSTIN/PAN/IFSC, Aadhaar warning, i18n/RTL/`hreflang`, Indian script fonts)
  - `33-analytics-and-marketing-integrations.md` (Plausible/Umami/PostHog/GA4, Consent Mode v2, GTM governance, UTMs, Meta CAPI dedup, review schema trap)
  - `34-ai-features-in-the-product.md` (OWASP LLM Top 10, tenant-safe `pgvector` RAG, spend caps, EU AI Act Art. 50 Aug 2026, India IT Rules Amendment 2026 SGI labelling)
  - `35-documents-imports-and-exports.md` (PDFs + `₹`/Indian fonts, safe CSV/XLSX imports, CSV formula-injection neutralization, UPI deep-link caveat, QR tickets)
  - `36-migrations-redesigns-and-takeovers.md` (inherited repo audit, DNS/MX export, SEO 301 redirect map, user/password migration, zero-downtime cutover, account transfers)
  - `37-self-hosting-and-client-infrastructure.md` (managed vs Coolify/Dokploy/VPS, standalone non-root Dockerfile, VPS hardening, Caddy, self-hosted Supabase caveats, off-site backups, email DNS split)
  - `38-sector-rules-and-regulated-industries.md` (RERA, FSSAI, CCPA coaching 2024, healthcare/telemedicine, BCI Rule 36, ICAI, Online Gaming Act 2025, NGO/FCRA, Companies Act Rule 26, IT Rules 2021, CERT-In 6h/180d, RPwD/IS 17802, EAA June 2025, ADA, FTC accessiBe overlay warning, PCI SAQ A)
  - `39-content-assets-and-licensing.md` (asset ledger, stock/model/property releases, webfont vs desktop licenses, OSS licenses, AI-generated copyright limits, client warranty)
- **15 site-type blueprints (`ai-docs/blueprints/`):** `README.md` + 14 vertical blueprints (`marketing-site`, `content-publication`, `booking-appointments`, `ecommerce-store`, `real-estate-listings`, `restaurant-food`, `clinic-healthcare`, `education-courses`, `saas-web-app`, `marketplace-directory`, `events-ticketing`, `membership-community`, `ngo-donations`, `internal-tool-portal`).
- **New checklist:** `ai-docs/checklists/completeness.md` ("What did we miss?" gate for Phases 1, 2 and 6).
- **Updated core files:** `AGENTS.md` (still under 200 lines), `PLAYBOOK.md`, `ai-docs/README.md`, `prompt-library.md` (prompts 29–35), `PROJECT_BRIEF.md`, `SPEC.md`, `ARCHITECTURE.md`, `HANDOVER.md`, `guides/22-client-work-and-handover.md`, `guides/24-resource-library.md` (added curated v2 domain stacks section).

### Added at kit root (PRIVATE — never copied into client repos)

- **`agency-kit/`:** separate private kit with `README.md`, `AGENTS.md`, 11 guides (leads/discovery, estimating/pricing, proposals/contracts/India billing laws, onboarding/access/content, communication/change control, acceptance/launch/handover, maintenance/retainers, difficult client situations, requests to refuse/ethics, incidents & client comms, running the practice), `message-templates.md`, `prompts/agency-prompts.md`, and 8 client templates in `templates/client/`.
- **`setup-new-client.ps1`:** PowerShell 5.1-safe script to initialize a private per-client folder outside any client Git repo.
- **`COVERAGE-MAP.md`:** full v1-to-v2 gap audit, topic index, agency-vs-client risk matrix and known limits.
- **`CHANGELOG.md`:** this file.

## v1.0 — 2026-12-22

Initial 56-file full-stack project kit (`AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.github/copilot-instructions.md`, `PLAYBOOK.md`, guides `01`–`24`, 5 checklists, 28 prompts, 8 project templates, 9 config templates, `setup-new-project.ps1`, root `README.md`).
