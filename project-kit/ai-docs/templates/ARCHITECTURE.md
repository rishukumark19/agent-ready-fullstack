# Architecture

Phase 2 output. How the product is built. Copy to `ai-docs/project/ARCHITECTURE.md` and keep it true: when the code changes the architecture, this file changes in the same pull request.

Rules for the AI:

- Versions are looked up on the day this is written, with the date. Not from memory.
- Every table has an access rule derived from the permission matrix in `SPEC.md`.
- Every server entry point says who may call it.
- Environment variables are listed by name and scope only. Never a value.

Status: `TODO draft / approved on YYYY-MM-DD`

## 1. Overview

TODO: one paragraph. What runs where, and how a request travels from the browser to the database and back.

```
Browser  ->  Host / CDN  ->  App server code  ->  Database
                               |-> Auth
                               |-> Storage
                               |-> Email / Payments / other services
```

## 2. Stack and versions

Checked on: TODO date

| Layer | Choice | Version | Why (one line; detail in `DECISIONS.md`) |
| --- | --- | --- | --- |
| Runtime | Node.js | TODO | |
| Package manager | pnpm | TODO | |
| Language | TypeScript | TODO | |
| Framework | TODO | TODO | |
| Styling | TODO | TODO | |
| UI components | TODO | TODO | |
| Database | TODO | TODO | |
| Auth | TODO | TODO | |
| Data access | TODO | TODO | |
| Validation | TODO | TODO | |
| Forms | TODO | TODO | |
| Animation | TODO | TODO | |
| Unit tests | TODO | TODO | |
| End-to-end tests | TODO | TODO | |
| Hosting | TODO | plan: TODO | |
| Error monitoring | TODO | TODO | |
| Analytics | TODO | TODO | |

Approved additional packages (anything else needs the owner's approval first):

- TODO

## 3. Folder structure

```
TODO: the structure from guide 04 (or 21 for Angular), adapted
```

Conventions: TODO (naming, where server-only code lives, where features live)

## 4. Data model

One block per table.

### `TODO table_name`

Purpose: TODO

| Column | Type | Null | Default | Constraint or note |
| --- | --- | --- | --- | --- |
| `id` | uuid | no | `gen_random_uuid()` | primary key |
| `user_id` | uuid | no | `auth.uid()` | references `auth.users`, on delete TODO |
| TODO | | | | |
| `created_at` | timestamptz | no | `now()` | |
| `updated_at` | timestamptz | no | `now()` | maintained by trigger |

Indexes: TODO
Rules the database enforces: TODO (unique, check, exclusion constraints)

Access model:

| Operation | Visitor | User | Admin | Enforced by |
| --- | --- | --- | --- | --- |
| select | TODO | TODO | TODO | RLS policy `TODO` |
| insert | | | | |
| update | | | | plus column privileges: TODO |
| delete | | | | |

Relations diagram or list: TODO

## 5. Data inventory

Every kind of personal or sensitive data the system holds. Feeds the privacy policy and the deletion flow.

| Data | Where stored | Why it is needed | Who can read it | Sent to which third party | Kept for | How it is deleted |
| --- | --- | --- | --- | --- | --- | --- |
| Email address | TODO | TODO | TODO | TODO | TODO | TODO |
| TODO | | | | | | |

## 6. Authentication and authorization

- Sign-in methods: TODO
- Where the session lives and how the server verifies it: TODO
- Roles and where they are stored: TODO
- The three layers (see guide 07): route protection TODO; server checks TODO; database policies TODO
- Admin access: TODO

## 7. Server entry points

Everything a browser or another service can call.

| Entry point | Type | Who may call | Input validated by | Authorization rule | Rate limit | Side effects |
| --- | --- | --- | --- | --- | --- | --- |
| TODO `createBooking` | server action | signed-in user | `bookingSchema` | owner from session | TODO | sends email |
| TODO `/api/webhooks/payments` | webhook | provider only | signature, then schema | not applicable | not applicable | marks order paid, idempotent |
| TODO | scheduled job | scheduler secret | | | | |

## 8. Third-party services

| Service | Purpose | Plan | Free-tier limits | Commercial use allowed on this plan | Expected monthly cost | Account owner | Data sent |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TODO | | | | | | | |

Total expected monthly cost: TODO
What happens when each service is down: TODO

## 9. Environment variables

| Name | Scope (server / public) | Purpose | Set in (local, preview, production) | Differs per environment |
| --- | --- | --- | --- | --- |
| `NEXT_PUBLIC_SITE_URL` | public | Canonical site URL | all | yes |
| TODO | | | | |

## 10. Environments

| Environment | URL | Database project | Keys | Deployed by |
| --- | --- | --- | --- | --- |
| Local | `http://localhost:3000` | local | development | developer |
| Preview | per pull request | development | development or test | pull request |
| Production | TODO | production | live | merge to `main` |

## 11. Rendering, caching and performance decisions

- Which pages are static, which are rendered per request, and why: TODO
- What is cached, for how long, and how it is invalidated: TODO
- Images and fonts: TODO

## 12. Threat review

What is valuable here: TODO

| # | Likely abuse | Who would do it | Control | Where it is tested |
| --- | --- | --- | --- | --- |
| 1 | Reading another user's data by changing an id | any signed-in user | RLS and server ownership checks | two-user test |
| 2 | TODO fake or replayed payment | | | |
| 3 | TODO spam sign-ups or form abuse | | | |
| 4 | TODO running up the bill | | | |
| 5 | TODO | | | |

## 13. Background work

| Job | Trigger | What it does | What happens when it fails |
| --- | --- | --- | --- |
| TODO | | | |

## 14. Backup and recovery

- What is backed up, how often, kept for how long (include storage files + off-site copy if self-hosted): TODO
- RTO / RPO targets (how fast to restore / max acceptable data loss): TODO
- How to restore, and when a restore was last tested: TODO
- How to roll back a deploy and a migration: TODO

## 15. Multi-tenancy, audit logs and migrations (if applicable)

- Single-tenant vs multi-tenant (`org_id` + RLS + storage prefix + cache/RAG scoping): TODO
- Admin MFA & audit log table coverage: TODO
- Migration / redesign plan (DNS/`MX` backup, 301 redirect map, user/password import, cutover date): TODO

## 16. Known limits and future work

- TODO
