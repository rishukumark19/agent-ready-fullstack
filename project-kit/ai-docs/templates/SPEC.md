# Specification

Phase 1 output. What the product does, in terms the owner can check. No technology here; that belongs in `ARCHITECTURE.md`. Copy to `ai-docs/project/SPEC.md`.

Rules for the AI:

- Every story has acceptance criteria covering success, invalid input and no permission.
- Every resource and action has a row in the permission matrix. Default is deny.
- When scope changes, change this file first, then `TASKS.md`, then code.
- Number everything so tasks and tests can refer to it (for example "SPEC 3.2").

Status: `TODO draft / approved on YYYY-MM-DD`
Version: 1

## 1. Summary

TODO: two or three sentences from the brief.

## 2. Roles

| Role | Description | How someone gets this role |
| --- | --- | --- |
| Visitor | Not signed in | Default |
| User | TODO | Signs up |
| Admin | TODO | Assigned by TODO; never self-assigned |

## 3. Features and user stories

### 3.1 TODO feature name

Story: As a TODO role, I want TODO, so that TODO.

Acceptance criteria:

- Given TODO starting state, when TODO action, then TODO observable result.
- Given TODO invalid input, when TODO action, then TODO specific error and nothing is saved.
- Given TODO a user without permission, when TODO action, then it is denied and nothing changes.

Rules and limits: TODO (field lengths, allowed values, quantities, time windows)

Notifications: TODO (emails or messages sent)

### 3.2 TODO feature name

TODO

## 4. Permission matrix

Cells: `no`, `yes`, `own` (records whose owner is the signed-in user), or a specific condition.

| Resource / action | Visitor | User | Admin |
| --- | --- | --- | --- |
| TODO resource: create | | | |
| TODO resource: read | | | |
| TODO resource: update | | | |
| TODO resource: delete | | | |

Fields a user may never change, even on their own records: TODO (for example role, price, status, owner)

## 5. Interfaces, pages and states

First list every separate interface (see `ai-docs/guides/25-admin-panels-and-dashboards.md`):

| Interface | Route prefix | Roles | Purpose | Indexed by Google |
| --- | --- | --- | --- | --- |
| Public site | `/` | everyone | Discovery, conversion, legal pages | yes |
| Customer portal | `/account` | customer | Own records, reschedule/cancel, receipts | no (`noindex`) |
| Staff workspace | `/staff` | staff | Daily queue/schedule, walk-ins, internal notes | no (`noindex`) |
| Admin panel | `/admin` | admin | Catalog, prices, hours, holidays, staff, refunds, reports, audit logs | no (`noindex`) |
| Super-admin (if multi-tenant) | `/ops` | super-admin | Tenants, billing overrides, health | no (`noindex`) |

| Route | Purpose | Who can access | Data shown | Actions | Unauthorized behaviour |
| --- | --- | --- | --- | --- | --- |
| `/` | TODO | everyone | TODO | TODO | not applicable |
| TODO | | | | | redirect to sign-in / 404 |

Every page with asynchronous data has loading, empty, error and success states. Note any page-specific states here: TODO

Also required: 404 page, error page, sign-in and sign-up pages, legal pages.

### Workflows and state machines

- Key status transitions (for example booking hold -> pending_payment -> confirmed -> checked_in -> completed / cancelled / no_show / expired, or order payment vs fulfillment states): TODO
- Policies (cancel cutoff, refund window, deposit, grace period, soft delete vs hard delete): TODO
- Imports / exports / PDFs needed: TODO

## 6. Content

| Content | Source | Who supplies it | Ready |
| --- | --- | --- | --- |
| TODO | TODO | TODO | TODO |

## 7. Emails and notifications

| Trigger | Recipient | Channel | Content summary |
| --- | --- | --- | --- |
| TODO | | | |

## 8. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Devices | Mobile first, 360 px to wide desktop |
| Browsers | Current and previous major versions of Chrome, Edge, Safari, Firefox |
| Performance | Core Web Vitals "good" on mobile: LCP 2.5 s or less, INP 200 ms or less, CLS 0.1 or less |
| Accessibility | WCAG 2.2 level AA |
| Languages | TODO |
| SEO | TODO which pages must rank; structured data needed |
| Privacy, legal & sector rules | TODO (include DPDP/GDPR + sector rules from guide 38) |
| Timezone & financial year | TODO (for example `Asia/Kolkata`, FY Apr–Mar) |
| Completeness checklist run | TODO `ai-docs/checklists/completeness.md` reviewed on YYYY-MM-DD |
| Availability | Uptime monitoring; tested backup restore |
| Data retention | TODO how long each kind of data is kept |
| Expected scale | TODO users, records, files in year one |

## 9. Non-goals

Things this version deliberately does not do:

- TODO

## 10. Open questions

| # | Question | Recommended answer | Decision |
| --- | --- | --- | --- |
| 1 | TODO | TODO | TODO |

## 11. Change log

| Date | Change | Requested by | Approved |
| --- | --- | --- | --- |
| | | | |
