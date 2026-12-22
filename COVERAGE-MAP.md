# Coverage map and gap audit (v1 to v2)

This map answers two questions: **what v1 missed**, and **where every engineering, compliance, domain and agency-business topic now lives**.

## 1. What v1 missed (and how v2 closed it)

| Gap found in v1 | Why it mattered | Closed in v2 |
| --- | --- | --- |
| No admin panel, staff workspace or customer portal guide | A booking site, store or clinic isn't just public pages — it needs role-scoped back-office interfaces, tables, MFA, audit logs, soft-deletes and settings | `guides/25-admin-panels-and-dashboards.md` + `SPEC.md` interfaces table |
| No domain blueprints for common client websites | Starting every site from a blank `SPEC.md` caused missed tables, workflows and interfaces | `ai-docs/blueprints/` (14 site types + index) |
| Thin booking & scheduling coverage | Missed buffers, split shifts, DST/timezones, hold expiry, late payment after expiry, capacity vs 1:1, reschedules, walk-ins, `.ics` and Calendar sync | `guides/26-booking-and-scheduling.md` + `blueprints/booking-appointments.md` |
| No e-commerce guide | Missed inventory locking, coupon races, GST Rule 46 invoices, COD/RTO, shipping, E-Commerce Rules 2020, Legal Metrology, CCPA Dark Patterns and BIS IS 19000 | `guides/27-ecommerce.md` + `blueprints/ecommerce-store.md` |
| Thin CMS guidance | Missed Git vs headless CMS choice, Draft Mode security, revalidation, slug redirects, client-broken layouts and rich-text XSS | `guides/28-content-management.md` |
| No multi-tenancy or recurring billing guide | Missed `org_id` RLS isolation, invites, seat caps, RBI e-mandate limits (₹15k/₹1L + 24h notice), tokenisation, dunning and offboarding | `guides/29-multi-tenancy-teams-and-subscriptions.md` |
| Thin notifications & no realtime guide | Missed TRAI DLT SMS registration, WhatsApp Cloud API per-delivered pricing vs `wa.me`, iOS Web Push limits, OTP pumping fraud and Realtime RLS | `guides/30-notifications-messaging-and-realtime.md` |
| No search, filters or maps guide | Missed Postgres FTS/trigram, URL-synced facets, PostGIS `(lon, lat)` order, Google Maps March 2025 per-SKU caps and MapLibre/OSM alternatives | `guides/31-search-filters-maps-and-location.md` |
| No i18n or India-formats guide | Missed `Intl` `en-IN` lakh/crore, `Asia/Kolkata` midnight reports, Apr–Mar FY, GSTIN/PAN/IFSC/PIN, Aadhaar ban warning, `hreflang`, RTL and Indian script fonts | `guides/32-internationalization-and-india-formats.md` |
| Thin analytics / marketing guide | Missed Consent Mode v2, GTM publish risk, UTM attribution, Meta CAPI deduplication and Google self-serving review-markup bans | `guides/33-analytics-and-marketing-integrations.md` |
| No product AI features guide | Missed OWASP LLM Top 10, tenant-safe `pgvector` RAG, spend caps, EU AI Act Art. 50 (Aug 2026) and India IT Rules Amendment 2026 (SGI labelling) | `guides/34-ai-features-in-the-product.md` |
| No documents / imports / exports guide | Missed PDF `₹`/Indic fonts, safe CSV/XLSX imports, CSV formula injection, HTML-to-PDF SSRF, UPI deep-link caveats and single-use QR tickets | `guides/35-documents-imports-and-exports.md` |
| Thin migration / takeover guidance | Missed inherited-repo audit, DNS/`MX` export, SEO 301 map, password-hash migration, zero-downtime cutover and platform ownership transfer | `guides/36-migrations-redesigns-and-takeovers.md` |
| Thin self-hosting / infra guide | Missed standalone non-root Docker, VPS hardening, Coolify/Dokploy trade-offs, self-hosted Supabase caveats, off-site backups and business vs transactional email DNS | `guides/37-self-hosting-and-client-infrastructure.md` |
| No regulated-sector guide | Missed RERA QR, FSSAI, CCPA coaching 2024, healthcare/telemedicine, BCI Rule 36, ICAI, Online Gaming Act 2025, NGO/FCRA, Companies Act Rule 26, IT Rules 2021, CERT-In 6h/180d, RPwD/IS 17802, EAA June 2025, ADA and FTC accessiBe overlay warning | `guides/38-sector-rules-and-regulated-industries.md` |
| Thin asset & licensing guide | Missed asset provenance ledger, webfont vs desktop licenses, stock model/property releases, OSS license matrix, AI-generated copyright uncertainty and client warranties | `guides/39-content-assets-and-licensing.md` |
| No "what did we miss?" gate | Needed one final cross-cutting check before locking scope/architecture and before launch | `ai-docs/checklists/completeness.md` |
| No private agency business / client-defence kit | Putting pricing, negotiation, late-payment scripts and refusal rules inside `project-kit/` would expose internal notes to clients | Separate private `agency-kit/` + `setup-new-client.ps1` |

## 2. Agency-vs-client risk matrix (where each scenario lives)

| Real-world scenario | Where handled |
| --- | --- |
| Client asks "isn't admin panel + login included?" after seeing a public-site quote | `agency-kit/guides/01`, `02`, `completeness.md`, `SPEC.md` |
| Scope creep ("just one small thing") | `agency-kit/guides/05`, `message-templates.md` (#2), `CHANGE_REQUESTS.md` |
| Client ghosts or delays content then blames launch date | `agency-kit/guides/04`, `08`, `message-templates.md` (#3, #6), `CONTENT_TRACKER.md` |
| Non-payment / overdue invoice / >45-day terms | `agency-kit/guides/03` (MSMED Sec 15/16, IT Act), `08`, `message-templates.md` (#5) |
| Copyright dispute over who owns the code | `agency-kit/guides/03` (Copyright Act Sec 17/19 worldwide/perpetual!), `11` (subcontractors) |
| Client demands "free forever" fixes post-launch | `agency-kit/guides/07` (warranty vs retainer + written decline), `message-templates.md` (#8) |
| Client breaks site via CMS edits | `guides/28` (revisions, field limits), `agency-kit/guides/07`, `08` |
| Previous dev vanished / hostage domain / broke email `MX` | `guides/36`, `agency-kit/guides/01`, `08`, `ACCESS_AND_ACCOUNTS.md` |
| Price haggling / "my nephew said ₹5,000" / chargeback | `agency-kit/guides/02`, `08`, `ACCEPTANCE_SIGN_OFF.md` |
| Unethical/unlawful asks (fake reviews, dark patterns, scraped sites, betting, overlays) | `agency-kit/guides/09`, `message-templates.md` (#9), `guides/38`, `39` |
| Client adds heavy ad pixels then demands Lighthouse 100 | `guides/33`, `agency-kit/guides/08` |
| Live outage / leaked key / breach & legal clocks | `guides/18`, `38`, `agency-kit/guides/10` (CERT-In 6h, DPDP/GDPR 72h), `message-templates.md` (#10) |
| AI confidentiality / client forbids training on their data | `guides/01`, `20`, `34`, `agency-kit/guides/03`, `11` |
| GST, export LUT/FIRC, Pure Agent Rule 33, TDS 194J/194C, Sec 44ADA | `agency-kit/guides/03`, `11`, `INVOICES_AND_MILESTONES.md` |
| Surprise SaaS/Maps/SMS/AI bills | `guides/17`, `30`, `31`, `34`, `completeness.md` |

## 3. Future roadmap (v2.2 / v3.0 — beyond docs)

Docs alone don't prove safety — the next leap is runnable starters, automated enforcement scripts, and multi-client fleet patching:

- **v2.2 (Runnable reference starters + CI proof):**
  - Build and CI-test `starters/next-supabase-tenant/`, `starters/payment-inbox-worker/`, `starters/next-lead-site/`, and `starters/angular-ssr-portal/`.
  - Add automated PowerShell/CI scripts: `Test-ClientExport.ps1` (fail build if `agency-kit/`, auth state, secrets or prod IDs leak into a client repo!), `Test-KitBootstrap.ps1`, `Invoke-LocalChecks.ps1`, `Test-DbCompatibility.ps1`, `Invoke-RestoreDrill.ps1`, `Export-ReleaseEvidence.ps1`, `Update-RepoRegistry.ps1`.
  - Split deep release-engineering reference guides where needed (`40`–`49`: invariants/threat model, RLS verification, durable webhooks/reconciliation, migrations/backfills/DR, CI/supply-chain, Next.js/Angular SSR boundaries, device acceptance, SLOs/on-call).
- **v3.0 (Multi-client fleet operations):**
  - `Get-ClientFleetVersions.ps1` & `50-client-fleet-management-and-patching.md` to roll a security fix (e.g. framework CVE) cleanly across 10+ client repos without overwriting custom code.
  - Extra starters: `booking-capacity/`, `provider-settled-marketplace/`, `vps-restore-lab/`.
  - Additional deep guides (`51`–`55`): marketplace funds flow, DSAR/retention/subprocessors, content provenance/moderation, self-hosted capacity, OSS distribution rights.

## 4. Known limits (what this kit does NOT do)

- **Not legal, tax or CA advice:** legal/tax/sector guides are engineering and business orientation. Have a lawyer and CA review contracts, invoices, privacy policies and regulated verticals.
- **Not a pre-built codebase:** it is a structured instruction, spec, blueprint and checklist system that guides AI coding agents to build each project cleanly.
- **Native mobile apps (iOS/Android App Store / Play Store) & desktop apps:** covered only lightly (responsive web + PWA/Web Push notes). If building native Flutter/React Native/Swift/Kotlin apps, add a dedicated mobile profile guide covering app-store review, signing keys, push certs and in-app purchase rules.
- **Enterprise compliance audits (SOC 2, ISO 27001, HIPAA, full PCI DSS Level 1):** out of scope for SMB web kit — engage specialist auditors.
- **Physical POS hardware, ERP/Tally deep sync, custom video streaming infrastructure:** flagged conceptually; require vendor-specific integration discovery.
- **Versions, pricing, tax rates and platform limits age:** verify against official docs at Phase 2 of every project (snapshot date: **22 December 2026**).
- **Guide 24 star counts:** the original 227 repositories were verified via GitHub API on 22 December 2026; newly added v2 ecosystem tools list official repo/docs links with a note to verify stars, license and maintenance before installing.
