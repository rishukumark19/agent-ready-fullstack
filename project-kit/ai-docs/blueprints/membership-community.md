# Blueprint: membership and paid community

Alumni associations, clubs, paid newsletters, gyms/studios with monthly passes, private resource libraries, creator communities.

## Interfaces

- Public site: value proposition, tiers/benefits comparison, transparent recurring billing terms (frequency, renewal, cancellation policy!), public preview posts/events, sign-up, legal pages.
- Member portal (`/member`): membership card (QR/ID if offline club!), member directory (opt-in privacy!), gated articles/downloads/videos, events RSVP, billing/invoices/pause/one-click cancel, notification preferences.
- Admin panel (`/admin`): plans & pricing, members list & status (`active`, `past_due`, `paused`, `cancelled`, `expired`), manual comp/offline renewals, gated content publishing, member approvals (for curated clubs), announcements, audit log.

## Roles

- Visitor: public site and previews only.
- Applicant (if approval-based): submitted application pending review.
- Member (tiered): ONLY content/perks matching active tier + own profile/billing.
- Admin: approvals, plans, offline renewals, moderation, broadcasts, exports.

## Core tables

- `membership_plans` (interval, price_minor, currency, provider `plan_id`, tier rank, perks JSON).
- `memberships` (`user_id`, `plan_id`, `status`, `current_period_start`, `current_period_end`, `grace_until`, `cancel_at_period_end`, `member_number`).
- `gated_resources` (`min_tier_rank`, `storage_path` in **private** bucket!), `member_directory_settings` (`opt_in_public` default `false`!), `billing_events`, `audit_logs`.

## Critical workflows and edge cases

- **No client-side paywall leaks:** NEVER send gated article HTML, PDF links or private downloads in the page bundle and merely blur/overlay them with CSS! Enforce entitlement on the server and serve private files via short-lived signed URLs (`07-auth-and-authorization.md`, `19-payments-email-files-jobs.md`).
- **One-click cancel & RBI rules:** cancelling must be as easy as joining (no "call us between 2–4 PM to cancel" — subscription trap!). Respect RBI e-mandate limits & 24 h pre-debit notifications for INR auto-renewals (`29-multi-tenancy-teams-and-subscriptions.md`).
- **Grace period on failed renewal:** keep access briefly (`past_due`) with polite payment retry link instead of abruptly locking out loyal members.
- **Directory privacy:** member emails/phones MUST NOT appear in a directory without explicit opt-in consent; scrape-proof with pagination + rate limits + signed-in RLS.
- **User-generated forum/comments (if included):** moderation queue, block/report button, IT Rules 2021 Grievance Officer (`38-sector-rules-and-regulated-industries.md`).
- **Offline club renewals:** allow admin to record cheque/UPI/cash renewal with receipt note and audit log.

## Key guides to open

`07`, `19`, `20`, `25`, `28`, `29`, `30`, `35`, `38`.
