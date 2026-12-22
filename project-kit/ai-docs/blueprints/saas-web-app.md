# Blueprint: SaaS web application

Multi-tenant B2B or B2C subscription web apps, team workspaces, analytics tools, vertical SaaS products.

## Interfaces

- Public marketing site: landing, features, pricing (monthly/annual clear total + tax note), docs/help center, changelog, status page link, legal pages (Terms, Privacy, DPA for B2B, Refund/Cancel).
- Auth & onboarding: sign up, email verification, OAuth/SSO, create first workspace, invite teammates, first-run checklist.
- Tenant workspace (`/app/[orgSlug]/*`): core product workflows, team & roles, API keys/webhooks (if offered), billing/plan/invoices/cancel, audit log, data export & org deletion.
- Internal super-admin (`/ops/*`): tenant lookup, plan overrides/comps, failed webhooks/jobs, feature flags, safe audited support tools (MFA required!).

## Roles

- Visitor: marketing/docs.
- Org Owner: full org control, billing, ownership transfer, delete org.
- Org Admin: members, settings, integrations (no org deletion / billing transfer unless allowed).
- Org Member / Viewer: core workflows scoped strictly to `org_id` and role.
- Platform Super-Admin: isolated internal ops role.

## Core tables

- `organizations`, `memberships` (`(org_id, user_id)` PK, `role`, `status`), `invitations` (hashed token, expiry, single-use).
- `plans`, `subscriptions` (`grace_until`, `cancel_at_period_end`), `entitlement_overrides`, `billing_events` (unique webhook event id).
- Every domain table has `org_id not null`, composite indexes starting with `org_id`, composite FKs preventing cross-tenant references, and RLS using `private.has_org_role(...)`.
- `audit_logs`, `api_keys` (store SHA-256 hash + prefix only, never plaintext after creation!).

## Critical workflows and edge cases

- Cross-tenant isolation tested automatically with TWO orgs (`Org A` vs `Org B`) across DB, API, storage (`<org_id>/...`), caches, RAG/vector search, realtime channels and background jobs.
- Subscription state machine: trial expiry, active, `past_due` (grace period + dunning emails!), downgrade (preserve data, block new adds), self-serve one-click cancel.
- India recurring rules (RBI e-mandate ₹15,000 cap for general SaaS, 24 h pre-debit notification, card tokenisation; `29-multi-tenancy-teams-and-subscriptions.md`).
- Plan limits enforced atomically inside DB/server writes (seats, usage quotas, AI credits).
- Data export (JSON/CSV) and clean org deletion/offboarding.
- Outbound customer webhooks (if offered): signed HMAC headers, retry backoff, SSRF protection (block internal/private IP ranges!), delivery log.
- Feature flags, error monitoring, uptime checks, rate limiting & spend caps.

## Key guides to open

`06`, `07`, `08`, `09`, `15`, `18`, `19`, `25`, `29`, `30`, `33`, `34` (if AI), `35`, `37`.
