# Blueprint: NGO, trust and donations

Non-profits, charities, Section 8 companies, community foundations, religious/educational trusts, fundraising campaigns.

## Interfaces

- Public site: mission/impact, active campaigns (real progress bar from DB — never hardcoded fake totals!), transparency/annual reports PDFs, registration details (Trust/Society/Section 8, PAN, 12A/80G status if verified), one-time / recurring donation flow, volunteer sign-up form, contact & grievance page, legal pages.
- Donor portal (optional or signed link): donation history, download **80G / donation receipts** PDF, pause/cancel monthly donations.
- Admin panel (`/admin`): campaigns & goals, donations ledger (online + offline cash/bank entries with reconciliation), automated receipts & resend, annual report PDFs, volunteer enquiries, donor privacy export/deletion, audit log.

## Roles

- Visitor: read impact, donate, volunteer.
- Donor: own receipts & recurring plan management.
- Finance / Admin: campaigns, verify offline donations, issue/cancel receipts, exports, reports (require MFA!).

## Core tables

- `campaigns` (`slug`, `title`, `goal_minor`, `raised_cached_minor` updated transactionally or computed from verified donations, `status`, `currency`).
- `donations` (`receipt_number` sequential per FY, `campaign_id`, `donor_name`, `donor_email`, `donor_pan` — **encrypted/masked sensitive PII!**, `donor_address`, `amount_minor`, `currency`, `frequency`, `is_anonymous_public`, `payment_status`, `source`: gateway/offline, `gateway_payment_id` unique).
- `volunteers`, `annual_reports`, `audit_logs`, `billing_events`.

## Critical workflows and edge cases

- **80G & PAN accuracy (India):** confirm exact current Income Tax Form 10BD/10BE reporting fields with the NGO's CA before printing `"Tax exempt under 80G"` on receipts! Collect donor PAN only when required for 80G claims, store securely, mask in admin lists (`AB******1F`), never expose publicly or in emails.
- **FCRA foreign-donation hard stop:** Indian NGOs **cannot accept foreign-currency / foreign-passport donations** unless they hold a valid **FCRA registration** and designated FCRA bank account! Block international cards/currencies cleanly on domestic-only setups and get written confirmation from the trustee/CA (`38-sector-rules-and-regulated-industries.md`).
- **Truthful campaign totals:** calculate `raised` only from `payment_status = 'captured'` (plus verified offline entries), subtract refunded/disputed donations, and never seed fake donor names or inflated counters.
- **Anonymous public wall:** if displaying recent donors, default to opt-in (or first name/initials + `"Anonymous"` toggle) — never publish full emails, phones or PANs!
- **Monthly recurring gifts:** follow RBI e-mandate limits & easy self-serve pause/cancel (`29-multi-tenancy-teams-and-subscriptions.md`).
- **Low-fee payment options:** confirm whether Razorpay/Stripe charity fees apply; never trust static UPI QR screenshots automatically (`35-documents-imports-and-exports.md`).
- **Receipt PDFs:** generate sequential FY receipts with rupee font (`₹`), trust seal/signature image (client-supplied), trust PAN/80G details and `"Subject to realization"` handling only where offline cheque pending.

## Key guides to open

`19`, `20`, `25`, `27` (gateway KYC), `29` (recurring), `32`, `35` (80G PDF), `38`, `39`.
