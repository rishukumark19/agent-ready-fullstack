# 29. Multi-tenancy, teams and subscriptions

Building a SaaS product or a multi-branch/agency portal where multiple companies share one app raises the stakes on isolation, permissions and recurring billing. A single missing `org_id` filter leaks every customer's data to a competitor, and a buggy subscription webhook locks paying customers out (or gives free access forever).

## Rules for the AI

1. Decide single-tenant vs multi-tenant in Phase 2. Do not bolt `org_id` onto an existing app late without a full migration and RLS audit.
2. Every tenant-owned table has a `not null org_id` column, composite indexes leading with `org_id`, and RLS policies verifying active membership — never trusting an `org_id` sent by the client.
3. Enforce plan limits, feature gates and seat counts on the server at the moment of write (inside a transaction), never only by hiding buttons in the UI.
4. Keep subscription/entitlement status strictly synced from verified, idempotent payment webhooks — never from browser redirects or client flags.
5. Handle every subscription lifecycle state: trialing, active, past_due (grace period!), paused, cancelled (access until period end vs immediate), unpaid/expired, plan upgrade/downgrade and refunds.
6. Test cross-tenant isolation with at least TWO separate organizations and users in automated tests (User in Org A tries to read/update/delete Org B's row by ID and via URL/API tampering).
7. Account for India's RBI recurring payment rules (e-mandate limits, pre-debit notifications, card tokenisation) before promising automated recurring billing in INR.

## Tenant isolation architecture

### Choosing the isolation model

| Model | Best for | Trade-off |
| --- | --- | --- |
| Shared DB, shared schema with `org_id` + RLS (default) | Almost all B2B SaaS, multi-branch clinics/salons, agencies | Cheapest and simplest to operate; RLS and tests MUST be airtight |
| Shared DB, schema per tenant | Rare compliance requests | Migrations run N times; slower deploys and harder analytics |
| Database per tenant | Enterprise contracts requiring physical isolation or custom regions | High operational overhead and cost |

### Core tables and RLS helper pattern

Pattern to adapt (see [Supabase RLS performance guidance](https://supabase.com/docs/guides/troubleshooting/rls-performance-and-best-practices-Z5Jjwv)):

```sql
create table public.organizations (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(name) between 1 and 120),
  slug       text not null unique,
  created_at timestamptz not null default now()
);

create table public.memberships (
  org_id     uuid not null references public.organizations (id) on delete cascade,
  user_id    uuid not null references auth.users (id) on delete cascade,
  role       text not null check (role in ('owner', 'admin', 'member', 'viewer')),
  status     text not null default 'active' check (status in ('active', 'suspended')),
  created_at timestamptz not null default now(),
  primary key (org_id, user_id)
);
create index memberships_user_id_idx on public.memberships (user_id);

-- Helper lives in private schema, fixed search_path, SECURITY DEFINER.
create or replace function private.has_org_role(target_org uuid, allowed_roles text[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    where m.org_id = target_org
      and m.user_id = (select auth.uid())
      and m.status = 'active'
      and m.role = any (allowed_roles)
  );
$$;

revoke all on function private.has_org_role(uuid, text[]) from public, anon, authenticated;
grant usage on schema private to authenticated;
grant execute on function private.has_org_role(uuid, text[]) to authenticated;
```

On every tenant-owned table (e.g. `projects`, `invoices`, `bookings`):
- Add `org_id uuid not null references public.organizations (id) on delete cascade`.
- Add composite FK/integrity checks where a child references another tenant row (e.g. include `org_id` in unique key + foreign key so a row in Org A can never point to a `project_id` belonging to Org B!).
- Policy pattern: `using ((select private.has_org_role(org_id, array['owner','admin','member'])))` — wrap `(select ...)` where appropriate and index `(org_id, created_at)` / `(org_id, user_id)`.
- Always watch RLS performance: run `explain analyze` on realistic row counts; avoid per-row correlated subqueries across giant tables.

If using Better Auth instead of Supabase Auth, its official [Organization plugin](https://www.better-auth.com/docs/plugins/organization) provides orgs, teams, invitations and roles out of the box (still enforce org scoping in your data access layer!).

## Teams, invitations and lifecycle

- Active org context: put the org slug in the URL (`/app/[orgSlug]/...`) instead of hidden cookies/localStorage — users open two orgs in two tabs without overwriting each other!
- Invitations:
  - Generate a cryptographically random token, store only its SHA-256 hash, set short expiry (for example 7 days), single-use.
  - Check the signed-in user's verified email matches the invited email (or require explicit approval/confirmation if accepting under a different email).
  - Re-check seat limits inside the acceptance transaction, not only when sending the invite.
- Removing / suspending a member: mark suspended or delete membership immediately so the next request fails authorization even if their JWT hasn't expired yet. Never rely on stale JWT claims alone for immediate revocation.
- Ownership transfer: require the current `owner` to confirm with MFA/re-auth; guarantee every org always has at least one `owner` (prevent the last owner from leaving or deleting themselves without transferring or deleting the org).
- Storage paths: prefix private files with `<org_id>/<entity>/<uuid>.ext` and write `storage.objects` policies verifying org membership (`19-payments-email-files-jobs.md`).
- Background jobs and caches: include `org_id` in every cache key and verify `org_id` inside every job payload before querying.

## Subscriptions and recurring billing

### India regulatory notes (RBI)

Re-verify current RBI circulars and gateway limits before launching INR subscriptions:

- RBI e-mandate framework: automated recurring transactions without repeated OTP/AFA are capped at **₹15,000** per debit for general categories (SaaS, OTT, utilities) and up to **₹1,00,000** for specific categories (mutual funds, insurance, credit card bills). Above the cap, the customer must approve each debit with AFA ([Razorpay Subscriptions docs](https://razorpay.com/docs/payments/subscriptions/)).
- Mandatory pre-debit notification: customers must be notified at least 24 hours before each auto-debit, with an easy way to opt out/pause.
- RBI card tokenisation: merchants and gateways may not store raw Card-on-File (CoF) numbers or CVVs; rely solely on provider-managed tokens/checkout ([RBI tokenization framework](https://www.rbi.org.in/)).
- Stripe India note: check Stripe's current India invite/onboarding availability and international vs domestic support before promising Stripe to an Indian business; Razorpay is typically the default for domestic INR + UPI Autopay + e-NACH.

### Subscription data model and webhooks

| Table | Purpose |
| --- | --- |
| `plans` | Internal plan key (`starter`, `pro`), billing interval, price (minor units), currency, provider `plan_id`/`price_id`, limits (`max_seats`, `max_projects`, `ai_credits`) |
| `subscriptions` | `org_id`, `plan_id`, `provider`, `provider_subscription_id` (unique), `status`, `current_period_start`, `current_period_end`, `cancel_at_period_end`, `grace_until` |
| `entitlement_overrides` | Manual comps/enterprise deals (with expiry and reason in audit log) |
| `billing_events` | Immutable webhook event log (`event_id` unique) for idempotency and reconciliation |

Rules:

- Entitlement check helper: derive effective limits from `active`/`trialing`/`within grace_until` subscription + any override; fall back safely to free/read-only tier otherwise.
- Grace period & dunning: on renewal failure (`past_due`), DO NOT lock customers out instantly — keep access for a defined grace period (e.g. 7 days), send clear recovery emails with a payment-update link, and downgrade cleanly if unpaid after grace ends.
- Downgrading below current usage: never silently delete customer data when they downgrade from 10 seats to 3. Block *new* additions above the limit and let them choose what to archive/deactivate.
- Cancellation UX: cancelling must be as easy as subscribing (avoid subscription traps flagged under CCPA Dark Patterns Guidelines and global consumer laws; `27-ecommerce.md`).
- Provider customer portal: use the provider's hosted billing portal where available so users update cards/mandates and download invoices safely.
- GST/tax invoices for SaaS: capture buyer GSTIN + Place of Supply (state code), apply 18% GST domestically or zero-rate exports under LUT where eligible (confirm with CA; `27-ecommerce.md`).

## Tenant offboarding and deletion

- Provide org owner self-service export (JSON/CSV) of their tenant's data.
- Deleting an org: require step-up re-auth + typing the org name, cancel active provider subscriptions first, delete files in object storage, delete/anonymize personal data (keeping immutable statutory tax invoices required by law), and log the action.

## How to verify

- [ ] Two-org isolation test: Org A user cannot read, update, delete or reference Org B's rows or private storage files (direct API + UI).
- [ ] Forging `org_id` in a request body or URL switches nothing and returns 403/404.
- [ ] Suspending a member immediately blocks their next request even before session expiry.
- [ ] Last owner cannot remove/demote themselves; invite tokens are hashed, single-use and expire.
- [ ] Re-sending the same subscription webhook twice produces one state transition and one email.
- [ ] Renewal failure triggers `past_due` + grace period access, not immediate data loss or lockout.
- [ ] Reaching a plan limit (`max_seats`, `max_projects`) blocks concurrent writes at the server/DB, not only in the UI.
- [ ] Downgrade preserves existing data while blocking creation above the new limit.
