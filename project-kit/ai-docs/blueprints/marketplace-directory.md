# Blueprint: marketplace and local directory

Two-sided marketplaces (vendors + buyers, tutors + students, venues + guests) or curated local directories with listings, inquiries and reviews. **Highest legal, fraud and ops complexity — scope v1 tightly (often start as a curated directory/lead-gen before building automated split payouts!).**

## Interfaces

- Public site: home, category/city SEO pages, search + map + multi-facet filters, vendor/listing detail (verified badge criteria explained, reviews, contact/book/order), policy pages (buyer protection, seller terms, Grievance Officer!).
- Customer portal (`/account`): saved listings, messages/enquiries, orders/bookings, disputes, reviews.
- Vendor / Seller portal (`/vendor`): onboarding/KYC status, manage own listings/prices/availability, incoming orders/leads, payout summary, support tickets.
- Admin / Moderation panel (`/admin`): approve/reject/suspend vendors & listings, reported content moderation queue, dispute/refund handling, commission & payout ledger, featured slots disclosure, Grievance Officer queue, audit log.

## Roles

- Visitor: browse, search, view public listings.
- Customer: own enquiries, orders, reviews, reports.
- Vendor/Seller: ONLY own listings, own orders/leads, own payouts (cannot self-verify or alter commission rate!).
- Moderator / Support: review queues, hide violating content.
- Admin: vendor approval, commissions, payouts, disputes, roles, settings.

## Core tables

- `vendors` (owner `user_id`, KYC/approval status, commission rate BP set by admin only, bank/payout provider account id — never store raw bank passwords).
- `listings` (`vendor_id`, `status`: draft/pending_review/active/suspended, `location` PostGIS, `search_vec`, `featured_until`, media).
- `enquiries` / `threads` / `messages` (rate-limited, spam-filtered, participants-only RLS).
- `orders` / `bookings`, `ledger_entries` (gross, platform commission, gateway fee, tax/TCS if applicable, vendor net payable — immutable double-entry style!).
- `reviews` (verified transaction FK, moderation status, BIS IS 19000 transparency), `reports` (flag abuse/fake/copyright!), `grievance_tickets`, `audit_logs`.

## Critical workflows and edge cases

- **Split payouts & marketplace tax (India):** confirm marketplace GST **TCS** / income tax **TDS (e.g. 194-O)** obligations and payment aggregator nodal/escrow rules (**Razorpay Route** / Stripe Connect) with a CA and payment provider *before* holding seller money in your own bank account!
- **Vendor isolation:** Vendor A must never read Vendor B's leads, revenue, payouts or draft listings.
- **Spam, scams & UGC law (IT Rules 2021):** pre-moderation or fast takedown workflow, `"Report listing"` button, India-resident **Grievance Officer** (24 h ack / 15 d resolve), copyrighted photo takedowns (`38-sector-rules-and-regulated-industries.md`, `39-content-assets-and-licensing.md`).
- **Fake reviews / disguised ads:** clearly label `"Sponsored"` / `"Featured"` paid placements (CCPA Dark Patterns Guidelines!).
- **Cold-start SEO trap:** do NOT generate thousands of empty city×category pages with 0 listings (thin content penalty). Only index pages with real listings!

## Key guides to open

`06`, `07`, `09`, `14`, `19`, `25`, `27`, `29`, `30`, `31`, `35`, `38`, `39`.
