# 25. Admin panels and dashboards

Most real full-stack projects are not just a public website. A booking site, store, clinic, real-estate portal or SaaS app needs a back-office where staff and the client run the business every day. This guide covers how to design, secure and build admin panels, staff workspaces, customer portals and owner dashboards so they stay fast, safe and usable by non-technical people.

## Rules for the AI

1. List every interface in `SPEC.md` before building: public site, customer portal, staff view, admin panel, and super-admin view where multi-tenant. Never assume "just a public page".
2. An admin route prefix (`/admin`), hidden menu item or layout redirect is UX only. Every admin query, server action, route handler and RPC must verify the caller's role on the server and in RLS (`07-auth-and-authorization.md`).
3. Every sensitive admin mutation writes an immutable audit log entry: who, what action, which target record, old and new summary, timestamp, and reason when destructive.
4. Keep tables server-paginated, server-filtered and server-sorted with an enforced maximum page size. Never load all rows into the browser to filter them.
5. Prefer soft delete or archive with confirmation and undo for business records (bookings, orders, customers, invoices). Never cascade-delete financial or audit history.
6. Admin accounts require multi-factor authentication (MFA) and stricter session rules. Never ship a default admin password or a public "make me admin" endpoint.
7. Never invent KPI formulas or fake dashboard numbers. Define every metric (time window, timezone, cancelled/refunded handling, gross vs net) in `SPEC.md` or `ARCHITECTURE.md` first.

## Multi-interface architecture

Most client projects are one repository, one database and one backend with role-scoped route groups:

| Interface | Example route | Who uses it | Primary job |
| --- | --- | --- | --- |
| Public site | `/` , `/services`, `/book` | Visitors, search engines | Discover, trust, convert, submit forms or bookings |
| Customer portal | `/account/*` | Signed-in customers | View own records, reschedule, cancel, download receipts, manage consent |
| Staff workspace | `/staff/*` | Employees, trainers, doctors, ops | Today's queue/schedule, check-in, update assigned work, internal notes |
| Admin panel | `/admin/*` | Client owner, managers | Manage catalog, prices, staff, hours, holidays, customers, refunds, reports, settings |
| Super-admin (multi-tenant) | `/ops/*` | Product owner only | Manage tenants, billing issues, feature flags, system health |

Use separate layouts (navigation, density, mobile drawer) so public SEO pages never ship admin bundle code. Put `noindex` on every non-public interface (`14-seo-and-content.md`).

## Build vs admin framework

| Approach | Best for | Trade-off |
| --- | --- | --- |
| Custom screens with shadcn/ui + [TanStack Table](https://tanstack.com/table/latest) + [nuqs](https://nuqs.dev/) | Client-facing apps, branded dashboards, tailored workflows (bookings, clinics, stores) | Slightly more initial code; total control over UX, validation and permissions |
| [Refine](https://refine.dev/) or [react-admin](https://marmelab.com/react-admin/) | CRUD-heavy internal tools with many uniform resources | Fast scaffolding; steeper learning curve when deviating into custom workflows |
| [AG Grid](https://www.ag-grid.com/) | Spreadsheet-like ops grids with inline editing and huge datasets | Check Community vs Enterprise licensing before adopting |
| Database GUI (Supabase Studio / Directus) | Temporary dev inspection only | Never hand a raw database dashboard to a non-technical client as the product |

Note: keep table filters, sort order, search query and page number in the URL (for example with `nuqs` or search params) so refreshing, sharing a link with support, or pressing Back keeps the exact view.

## Essential admin modules to consider in Phase 1

Ask which of these the client actually needs before locking `SPEC.md`:

- Overview dashboard: actionable KPIs (today's bookings, pending approvals, failed payments, low stock, unread enquiries) and shortcuts to the next tasks, not decorative charts.
- Record list and detail drawer/page: search, multi-facet filters, sort, server pagination, status badges, quick actions, timeline/activity history, internal notes (hidden from customers!).
- Create/edit forms: clear labels, inline Zod errors, dirty-state warning on navigate away, optimistic feedback only when failure rolls back cleanly, disabled submit to stop double writes.
- Bulk actions: select rows across the page (clearly show count vs "select all matching filter"), confirm destructive batches, cap batch size, report partial successes and failures per row.
- Settings and master data: business name, address, tax details (GSTIN), opening hours, holiday/blackout dates, service catalog, prices (new price must NOT rewrite past orders!), notification toggles, legal policy versions.
- Users, staff and roles: invite by email (no manually shared passwords), assign least-privilege role, suspend/revoke immediately (invalidate sessions), prevent removing the last owner/admin.
- Audit log viewer: read-only, filterable by actor, action, target and date range.
- Export: CSV/PDF exports scoped by permission, formula-safe, logged in the audit log (`35-documents-imports-and-exports.md`).
- System status & queues (for larger apps): failed emails, failed webhooks with manual safe retry, background job status.

## Security rules specific to admin panels

- Role storage: store roles in a server-controlled table (such as `user_roles` or `memberships`) with RLS blocking client writes; never in `user_metadata` (`06-database.md`, `07-auth-and-authorization.md`).
- MFA enforcement: enforce MFA (TOTP / passkeys) for admin and staff roles at login and before sensitive actions (refunds, role changes, exports, account deletion). With Supabase Auth, check the assurance level (`aal2`) on the server and in RLS policies where needed ([Supabase MFA docs](https://supabase.com/docs/guides/auth/auth-mfa)).
- Re-authentication (step-up): ask for recent password/MFA confirmation before destructive actions like deleting a tenant, exporting all customer emails, changing payout details or granting admin role.
- Server-only admin client: operations using the Supabase secret key (`auth.admin.*`, cross-tenant maintenance) live strictly in `server-only` files and run only after checking the caller's session and role ([Supabase Admin API](https://supabase.com/docs/reference/javascript/auth-admin-createuser)).
- Internal notes and private fields: keep staff-only columns (`internal_note`, `cost_price`, `fraud_score`) in a separate table or omit them explicitly from customer queries and API projections. Never rely on hiding them in the UI.
- Support impersonation ("view as user"): avoid it unless clearly needed. If required, restrict to super-admin, require a ticket/reason, display a permanent red banner, block password/payout/delete actions while impersonating, time-box the session, and log start, every action, and end.
- Rate limit admin login, bulk exports and destructive endpoints. Log failed admin access attempts.

## Audit log table pattern

Pattern to adapt:

```sql
create table public.audit_logs (
  id          bigint generated always as identity primary key,
  actor_id    uuid references auth.users (id) on delete set null,
  actor_role  text not null,
  action      text not null,          -- e.g. 'booking.cancelled', 'role.updated', 'export.csv'
  entity_type text not null,
  entity_id   text not null,
  reason      text check (char_length(reason) <= 500),
  diff        jsonb,                  -- redacted summary: never passwords, tokens, raw cards
  ip_address  inet,
  created_at  timestamptz not null default now()
);

create index audit_logs_entity_idx on public.audit_logs (entity_type, entity_id, created_at desc);
create index audit_logs_actor_idx on public.audit_logs (actor_id, created_at desc);

alter table public.audit_logs enable row level security;

-- Read-only for admins; NO insert/update/delete policy for client roles.
-- Writes happen inside server-side functions or SECURITY DEFINER triggers.
create policy "audit_logs_select_admin" on public.audit_logs
  for select to authenticated
  using ((select private.is_admin()));
```

Never put passwords, API keys, OTPs, full card numbers or full sensitive documents inside `diff`.

## UX quality standards for non-technical clients

- Plain language labels ("Block holiday dates" instead of "Create blackout record").
- Clear empty states with the exact first action ("No services yet — add your first service to open bookings").
- Destructive action confirmations name the item and the consequence ("Cancel Ravi Kumar's 4:00 PM haircut? This emails the customer and cannot be undone.") rather than generic "Are you sure?".
- Preserve historical snapshots: orders, invoices and bookings copy the service name, price and tax rate at the time of transaction so changing a price later does not alter old invoices.
- Mobile usability: staff often open `/staff` or `/admin` on a phone at a front desk. Keep tables horizontally scrollable inside a container or switch to stacked cards on 360 px width, with tap targets at least 44 px tall (`12-accessibility.md`).
- Date and timezone clarity: always display the business timezone clearly next to dates and reports (`Asia/Kolkata` / IST where relevant; `32-internationalization-and-india-formats.md`).
- First-run admin checklist: show setup progress for a new client (add business details, add services, set hours, connect payments, invite staff) until completed.
- Print views: daily schedule, order slip and invoice screens should print cleanly via `@media print` (`35-documents-imports-and-exports.md`).

## How to verify

- [ ] A signed-out visitor hitting `/admin` or any admin API/server action is rejected (redirect or 401), with zero admin HTML/data leaked.
- [ ] A normal customer calling an admin action directly gets 403/404, and nothing changes.
- [ ] Staff cannot access admin-only screens (pricing, payouts, role management, billing).
- [ ] Customer queries never return internal notes, cost fields or other customers' records.
- [ ] Every list view paginates on the server, persists filters/sort/page in the URL, and handles empty, loading and error states.
- [ ] Editing a service price or name does not alter previously created bookings, orders or invoices.
- [ ] Destructive actions require confirmation, prevent double-submit, respect soft-delete/archive rules and record an audit log entry.
- [ ] Admin accounts cannot perform privileged actions without MFA enabled (where MFA is required in `SPEC.md`).
- [ ] Last remaining admin cannot accidentally demote or delete themselves.
- [ ] Admin and staff views are usable at 360 px width and marked `noindex`.
