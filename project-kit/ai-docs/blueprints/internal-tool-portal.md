# Blueprint: internal tool, CRM and client portal

Private business operations apps, agency/client portals, inventory trackers, approval workflows, field-service trackers, internal CRMs. **Often ideal for Angular (`21-angular-profile.md`) OR Next.js + shadcn/ui + TanStack Table (`25-admin-panels-and-dashboards.md`).**

## Interfaces

- Auth gate: private login (often **invite-only** — disable public sign-up!), SSO/Google Workspace restricted to company domain where available, MFA mandatory for admins.
- Main workspace: role-scoped dashboards, searchable/filterable data tables (URL-synced state), record detail page with activity timeline & comments/internal notes, file attachments, approval queues, CSV/Excel import & export.
- Client-facing portal view (if external clients log in): strictly scoped read/comment/approve/download subset (zero internal margins, cost prices, team chat or other clients' rows!).
- Admin settings: users & roles, master dropdowns/categories, workflow statuses, audit log, notification rules, integrations/webhooks.

## Roles

- Viewer / Read-only: view permitted reports/records only.
- Operator / Staff: create/edit assigned records, upload docs, comment.
- Manager / Approver: approve/reject workflows, view team-wide metrics, bulk edits.
- Client External User (if applicable): ONLY own company's shared deliverables/invoices/tickets.
- Admin: users, roles, master data, exports, audit logs, settings.

## Core tables

- `accounts` / `clients`, `users` / `profiles`, `roles` / `permissions` (least privilege), core domain records (`status` state machine, `assigned_to`, `archived_at` soft delete).
- `record_comments` (`visibility`: `'internal'` vs `'client_visible'` — enforce in RLS, never UI only!), `attachments` (private storage `<record_id>/<uuid>.ext`), `approvals`, `audit_logs`, `saved_views` (optional custom filter presets).

## Critical workflows and edge cases

- **No public indexing / no public signup:** block search engines (`robots.txt` + `X-Robots-Tag: noindex`), disable self-signup in Supabase Auth, restrict OAuth domain if internal-only, add IP allowlisting/VPN if client requests extra protection.
- **Replacing chaotic Excel sheets:** design **safe CSV/Excel imports** with dry-run validation preview, exact error report download, natural-key upsert (re-import won't duplicate!), and formula-safe exports (`35-documents-imports-and-exports.md`).
- **Concurrency / lost updates:** if two staff edit the same record simultaneously, use optimistic concurrency (`version` integer or `updated_at` check in `WHERE`) so Staff B does not silently overwrite Staff A's edit!
- **Offboarding employees:** instant single-click disable account (blocks API/RLS immediately even with existing JWT), reassign open tasks/leads to another owner, log in audit log.
- **Approval immutability:** once a manager approves an expense/quote/PO, lock key fields (or require a new revision + audit reason) so edits can't sneak in post-approval.
- **Keyboard productivity & desktop density:** shortcuts, quick-search palette, dense readable tables, crisp `@media print` views, AND clean 360 px mobile view if field staff update status on phones!

## Key guides to open

`06`, `07`, `09`, `15`, `21` (if Angular), `25`, `30`, `31`, `32`, `35`, `37` (if self-hosted).
