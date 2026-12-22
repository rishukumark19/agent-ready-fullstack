# Completeness checklist ("What did we miss?")

Run this in **Phase 1** (before locking `SPEC.md`), **Phase 2** (before approving `ARCHITECTURE.md`), and **Phase 6** (hardening). Mark every item **yes**, **no (explicitly out of scope)**, or **owner decides**. The goal is to catch forgotten interfaces, back-office needs, edge cases, laws and ops items before they turn into surprise unpaid rework.

## 1. All interfaces and user types

- [ ] Public marketing / discovery pages mapped (including legal, 404, error, status/maintenance page).
- [ ] Customer / end-user portal mapped (profile, history, receipts, cancel/reschedule, export, delete account).
- [ ] Staff / operator workspace mapped (daily queue, check-in, assigned records, internal notes, mobile use at 360 px).
- [ ] Admin / client owner panel mapped (catalog, pricing, hours, holidays, users/roles, refunds, settings, audit log, reports, exports).
- [ ] Super-admin / platform ops panel mapped (if multi-tenant SaaS or marketplace).
- [ ] Guest / non-logged-in flows decided (e.g. guest checkout, signed manage/cancel booking link, public enquiry form).
- [ ] First-run / onboarding state designed for a brand-new empty client account.

## 2. Core data, history and edge cases

- [ ] Historical price/tax/name/policy snapshots stored on bookings, orders and invoices (editing catalog never rewrites history).
- [ ] Soft delete / archive vs hard delete decided per table (never silently cascade-delete financial/audit records).
- [ ] Concurrency rules enforced in the database (double booking exclusion, stock >= 0 atomic update, unique webhook event id, sequential invoice number).
- [ ] Unhappy paths handled: expired holds, late webhook after expiry, failed/partial payments, refunds, chargebacks, cancelled mid-way, timeouts, duplicate submits.
- [ ] Empty, loading, error, offline, unauthorized, not-found and zero-search-results states listed for every screen.
- [ ] Realistic scale limits defined: pagination, max page size, upload caps, rate limits, batch import limits.

## 3. Back-office, content and client self-service

- [ ] Content editing decided: hardcoded vs lightweight `/admin` fields vs headless CMS (`28-content-management.md`).
- [ ] Client can edit routine items without calling the developer (hours, holidays, prices, banners, FAQs, photos, team).
- [ ] Draft preview, cache revalidation on publish, and automatic redirects on slug change planned.
- [ ] Audit log records sensitive admin mutations, role changes, refunds and bulk exports.
- [ ] Printable views (`@media print`) or PDF outputs designed for daily schedules, order slips, tickets and GST invoices (`35-documents-imports-and-exports.md`).
- [ ] CSV/Excel bulk import (with dry-run preview) and formula-safe export decided (`35-documents-imports-and-exports.md`).

## 4. Communication and notifications

- [ ] Every transactional trigger listed (signup, reset, confirmation, reschedule, cancellation, receipt, refund, admin alert, enquiry).
- [ ] Channel chosen per trigger: Email, Click-to-WhatsApp, WhatsApp Business API, SMS, Web Push, In-app (`30-notifications-messaging-and-realtime.md`).
- [ ] India lead times accounted for: TRAI DLT registration (SMS) and Meta template approvals (WhatsApp).
- [ ] Marketing opt-in, unsubscribe / STOP handling and quiet hours decided.
- [ ] Calendar invites (`.ics` with sequence updates) included for bookings/events.
- [ ] Failure path decided: failed email/WhatsApp retries silently and alerts admin without rolling back the booking/order.

## 5. Money, taxes and international / India formats

- [ ] Currency, integer minor-unit storage and `Intl` formatting pinned with explicit locale and timezone (`32-internationalization-and-india-formats.md`).
- [ ] Business timezone vs UTC storage and Apr–Mar financial year (India) explicitly defined.
- [ ] GST invoice fields (CGST Rule 46), HSN/SAC, Place of Supply, credit notes for refunds confirmed with CA (`27-ecommerce.md`).
- [ ] Razorpay/Stripe activation pages ready (About, Contact, Pricing, Privacy, Terms, Refund/Cancel, Shipping).
- [ ] UPI deep link caveat understood (no automatic proof of payment without gateway webhook).
- [ ] Internationalization (`next-intl` / Angular i18n, `hreflang`, Indian script fonts, RTL if needed) decided.

## 6. Search, maps, analytics and AI

- [ ] Server-side search/filters/sort synced to URL; `pg_trgm` / FTS / PostGIS or external engine chosen (`31-search-filters-maps-and-location.md`).
- [ ] Google Maps key restrictions, per-SKU cap check (March 2025 pricing) and hard quotas planned — or MapLibre/embed chosen.
- [ ] Analytics, Consent Mode v2, UTM attribution, Meta CAPI (if ads run) and non-production exclusion planned (`33-analytics-and-marketing-integrations.md`).
- [ ] If app has AI features: spend caps, rate limits, prompt-injection defenses, tenant-scoped RAG, provider zero-training check, EU/India AI disclosure rules (`34-ai-features-in-the-product.md`).

## 7. Migrations, infrastructure and takeovers

- [ ] Existing site/URLs inventoried and `301`/`308` redirect map created (`36-migrations-redesigns-and-takeovers.md`).
- [ ] Existing DNS exported (`MX`, `TXT`, SPF, DKIM, DMARC) so business email does NOT break during cutover.
- [ ] Existing users/data import & password reset strategy planned (no plaintext passwords).
- [ ] Hosting commercial-use terms verified (e.g. Vercel Pro vs Hobby, Supabase Pro backups/no pause).
- [ ] Self-hosting vs managed decided; off-site encrypted backups + restore drill + uptime + billing alerts/caps planned (`37-self-hosting-and-client-infrastructure.md`).

## 8. Legal, sector rules and asset licensing

- [ ] Industry sector checked in `38-sector-rules-and-regulated-industries.md` (RERA, FSSAI, coaching, clinic, BCI Rule 36, ICAI, gaming, NGO/FCRA, E-Commerce Rules, Legal Metrology, Dark Patterns, CERT-In, IT Rules).
- [ ] Accessibility target (WCAG 2.2 AA, RPwD/IS 17802, EAA, ADA) implemented in real code — NO overlay shortcut.
- [ ] Grievance Officer / privacy contact + data export/deletion + DPDP/GDPR consent notices ready (`20-legal-and-privacy.md`).
- [ ] Aadhaar NOT collected casually without legal mandate.
- [ ] Every font, icon, photo, video, library and AI-generated asset recorded with license in `DESIGN.md` (`39-content-assets-and-licensing.md`).
- [ ] Client-supplied content & asset rights confirmed; zero placeholders or invented facts left.

## 9. Ownership and handover

- [ ] Every account (domain, DNS, hosting, DB, payments, email, analytics, Search Console, Git) is in the **client's** name with 2FA on.
- [ ] `HANDOVER.md` includes non-technical admin guide, training session, service costs, renewals, env var names, rollback and emergency contacts.
- [ ] Post-launch warranty vs ongoing maintenance/retainer terms agreed in writing.
