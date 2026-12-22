# Playbook: from empty folder to live in production

This is the process an AI agent follows when the owner says "this is a full-stack project, from scratch to deployment". It has ten phases. Each phase has a goal, steps, outputs and a gate. A gate is a hard stop: present the outputs, ask the owner to approve, and only then continue.

Rules for the whole playbook:

- One phase at a time, in order. Never skip a gate.
- Outputs are written as files in `ai-docs/project/`, not only as chat messages. Chat is lost; files persist.
- If the owner already has part of the work (a design, a schema, an existing repo), read it first and adapt the phase instead of redoing it.
- For a small site (for example a marketing site with a contact form), phases still apply but each one is short. Do not invent complexity.

| Phase | Name | Main output | Gate |
| --- | --- | --- | --- |
| 0 | Discovery | `PROJECT_BRIEF.md` | Owner approves the brief |
| 1 | Specification | `SPEC.md` | Owner approves scope and permission matrix |
| 2 | Architecture and plan | `ARCHITECTURE.md`, `DECISIONS.md`, `DESIGN.md`, `TASKS.md` | Owner approves stack, data model, cost and task list |
| 3 | Project setup | Repo, tooling, CI, first preview deploy | CI green and a live preview URL |
| 4 | Foundation | Database, auth, app shell, error handling | Two-user permission test passes |
| 5 | Features | Vertical slices, one at a time | Each slice meets the definition of done |
| 6 | Hardening | Security, accessibility, performance, SEO, legal | All hardening checklists pass |
| 7 | Pre-launch | Staging, backups, monitoring, domain, email | Pre-launch checklist fully ticked |
| 8 | Launch | Production deploy, smoke test | Owner says go; smoke test passes |
| 9 | After launch | Monitoring, updates, handover | Handover document accepted |

---

## Phase 0: Discovery

Goal: understand what is being built, for whom, and under which constraints, before any technical decision.

Steps:

1. Copy `ai-docs/templates/PROJECT_BRIEF.md` to `ai-docs/project/PROJECT_BRIEF.md` if it does not exist.
2. Open `ai-docs/blueprints/README.md` and identify the matching site-type blueprint(s) (for example `booking-appointments.md`, `ecommerce-store.md`, `clinic-healthcare.md`). Combine two when hybrid.
3. Ask the owner the discovery questions below **in short, readable rounds (8–10 questions max per round)** — if more apply, split into Round 1 (product, roles & business rules) and Round 2 (legal, stack, hosting & design). Leave a **blank line between every question**, keep each question + proposed default to **2 lines max**, and save full gap notes inside `PROJECT_BRIEF.md` instead of dumping a wall of text in chat. Do not ask what you can decide yourself later.
4. Fill in the brief. Mark anything unknown as an explicit assumption.

Discovery questions:

- What is the product in one sentence? Who uses it, and what is the single most important thing they do?
- Is this for a client or your own product? Who will own the accounts (domain, hosting, database, payment provider)?
- Which interfaces are needed beyond the public site (customer portal, staff workspace, admin panel, super-admin)? Which types of users exist, and what can each do?
- Which pages or screens are needed? Who will edit content after launch (developer vs client self-edit/CMS)? Is there an existing site, design, branding, copy, or reference site to migrate?
- Does it need login? Which methods (email and password, magic link, Google, phone OTP)? MFA for admins?
- Does it take payments or subscriptions? One-time, deposit, COD, or recurring? Which country, currency and invoicing (e.g. GST)?
- What is the business sector (real estate, food, clinic, coaching, law, CA, NGO, gaming, e-commerce)? Any personal/health/finance data or users under 18? Where are users located?
- Does it need email, SMS (DLT lead time), WhatsApp (wa.me vs Business API), push, search, maps, PDFs/imports/exports, AI features, multiple languages?
- Expected traffic and data size in the first year? Managed hosting vs self-hosted? Any hard deadline? Monthly budget for hosting and services?
- Preferred framework (Next.js, Angular, other) and any service the owner already pays for?
- What is explicitly out of scope for version 1?

Outputs: completed `PROJECT_BRIEF.md` naming chosen blueprint(s).

Gate 0: the owner confirms the brief is correct.

Guides: `03-planning-and-specs.md`, `22-client-work-and-handover.md`, `38-sector-rules-and-regulated-industries.md`, `ai-docs/blueprints/README.md`.

---

## Phase 1: Specification

Goal: describe what the product does, in terms the owner can verify, without technical detail.

Steps:

1. Create `ai-docs/project/SPEC.md` from the template, informed by the chosen blueprint(s).
2. List **every interface/portal** (public site, customer portal, staff workspace, admin panel, super-admin) — do not leave back-office screens implied.
3. Write user stories with acceptance criteria for each feature ("Given, When, Then"), plus key workflows/state machines (booking holds, order/payment states, approvals).
4. Write the permission matrix: rows are resources and actions, columns are roles, cells are allow, deny or "own records only". This matrix later becomes database policies and tests.
5. List every page with its states: loading, empty, error, success, unauthorized. Include notification triggers (email/WhatsApp/SMS) and any imports/exports/PDFs.
6. List non-goals, sector/legal display rules (`38-sector-rules-and-regulated-industries.md`), and non-functional requirements: performance targets, browsers, devices, accessibility level, languages, timezone/FY, legal requirements.
7. Run `ai-docs/checklists/completeness.md` and list open questions. Resolve them with the owner.

Outputs: `SPEC.md` with all interfaces, stories, permission matrix, page list, notifications, non-goals, non-functional requirements, and completeness review.

Gate 1: the owner approves scope, all interfaces, and the permission matrix. Scope added later goes through the same spec update, not directly into code.

Guides: `03-planning-and-specs.md`, `25-admin-panels-and-dashboards.md`, `38-sector-rules-and-regulated-industries.md`, `ai-docs/checklists/completeness.md`.

---

## Phase 2: Architecture and plan

Goal: decide how it will be built, what it will cost, and in which order.

Steps:

1. Choose the stack using `04-stack-and-architecture.md`. Check the current stable version of every major dependency in the official docs or the npm registry today. Record versions and the date checked.
2. Design the data model: tables, columns, types, relations, constraints, indexes, and the RLS policy for each table derived from the permission matrix.
3. List every server entry point (pages, actions, route handlers, webhooks, scheduled jobs) with who may call it.
4. List every third-party service, why it is needed, its free-tier limits, expected monthly cost, and whether the free tier allows commercial use.
5. List every environment variable with its scope (server or public) and where it is set.
6. Do a short **adversarial threat review**: try to break your own design! List what is valuable, who might attack, and at least the five most likely failures or abuses (for example scraping/reading other users' data, fake or late payments, bot hold-locking/spam sign-ups, double-booking/overselling race conditions, careless staff mistakes, bill run-up) — and name the **exact** DB constraint, server check, or test that stops each one.
7. Write `DESIGN.md`: colours, type scale, spacing, radius, component rules, motion rules.
8. If replacing an existing site or inheriting a repo, document the migration/cutover plan, DNS/`MX` export, and 301 redirect map (`36-migrations-redesigns-and-takeovers.md`).
9. Run `ai-docs/checklists/completeness.md` (Phase 2 pass). Break the work into vertical slices in `TASKS.md`. A slice is one user-visible capability end to end (database, server, UI, tests), covering both user-facing and admin/staff slices.
10. Record each significant choice and its reason in `DECISIONS.md`.

Outputs: `ARCHITECTURE.md`, `DECISIONS.md`, `DESIGN.md`, `TASKS.md`.

Gate 2: the owner approves stack, data model, monthly cost estimate and task list.

Guides: `04`, `06`, `07`, `09`, `11`, `22`, `25`–`39` (whichever apply).

---

## Phase 3: Project setup

Goal: a working, empty, deployed application with all quality gates running. Deploy on day one so deployment problems appear early, not at launch.

Steps:

1. Create the repository (private by default). Add `.gitignore`, `.gitattributes`, `.editorconfig`, `.env.example`, `README.md`.
2. Scaffold with the framework's official CLI. Do not hand-write boilerplate the CLI generates.
3. Enable strict TypeScript, linting, formatting, and a pre-commit hook that runs them on staged files.
4. Add environment variable validation that fails the build when a variable is missing or malformed.
5. Add the test runners (unit and end-to-end) with one passing example test each.
6. Add CI from `ai-docs/templates/config/ci.yml`: install with frozen lockfile, typecheck, lint, test, build. Add dependency update automation and secret scanning.
7. Protect `main`: pull request required, CI must pass.
8. Create separate development and production projects for the database and other services. Never share keys between them.
9. Connect the repo to the host. Confirm that a pull request produces a preview deployment.
10. Fill in the "Project commands" table in `AGENTS.md`.

Outputs: repository, green CI, preview URL, completed commands table.

Gate 3: CI is green on a pull request and the preview URL loads.

Guides: `05`, `16`, `17`.

---

## Phase 4: Foundation

Goal: the parts every feature depends on, built once and built correctly.

Steps:

1. Database: first migrations for core tables, constraints, indexes, RLS enabled with policies, seed data for local development, generated TypeScript types.
2. Auth: sign up, sign in, sign out, password reset or magic link, email verification, protected routes, session handling on the server.
3. Authorization: one central place for "who can do what" on the server, matching the permission matrix.
4. App shell: layout, navigation, design tokens from `DESIGN.md`, base components, fonts, dark mode if specified.
5. Cross-cutting: error boundary, not-found page, error page, toast or inline error pattern, form pattern, loading pattern, logging, error monitoring.
6. Security baseline: security headers, rate limiting on auth and write endpoints, input validation helper.
7. Write the two-user test: user A creates data, user B must not be able to read, update or delete it, through the UI and by calling the API directly.

Outputs: migrations, auth flows, shell, baseline tests.

Gate 4: the two-user permission test passes, and an unauthenticated direct API call to a protected resource is rejected.

Guides: `06`, `07`, `08`, `09`, `10`, `11`.

---

## Phase 5: Features

Goal: deliver the spec slice by slice.

For each slice in `TASKS.md`, run this loop:

1. Explore: read the related code and the relevant spec section. No edits.
2. Plan: write a short plan (files to change, data changes, server entry points, tests). Get approval when it touches data model, auth, permissions or payments.
3. Test first where practical: write tests from the acceptance criteria, confirm they fail.
4. Implement the smallest change that passes.
5. Verify: typecheck, lint, tests, build, and look at the result in a browser at mobile and desktop widths.
6. Review: apply `checklists/code-review.md` to the diff with fresh eyes (a new session or a subagent).
7. Commit with a conventional commit message, open a pull request, wait for CI, check the preview.
8. Update `TASKS.md` and `PROGRESS.md`.

Gate 5 (per slice): definition of done met, owner has seen the preview.

Guides: whichever the slice touches.

---

## Phase 6: Hardening

Goal: close the gap between "works on my machine" and "safe to give to strangers".

Steps:

1. Security review using `checklists/security.md`, run in a fresh session that did not write the code. Fix every finding or record why it is accepted.
2. Abuse test: try to read and change another user's data, call every endpoint logged out, tamper with ids, prices and roles, submit oversized and malformed input, repeat requests quickly.
3. Accessibility pass: keyboard only, screen reader spot check, contrast, automated scan.
4. Performance pass: Lighthouse on key pages on mobile settings, image and font audit, bundle check, slow query check.
5. SEO and sharing: titles, descriptions, canonical URLs, sitemap, robots, Open Graph image, structured data where relevant.
6. Content and states: real copy, no lorem ipsum, 404 and 500 pages, empty states, form errors, transactional emails.
7. Legal and asset licensing: privacy policy, terms, cookie/tracking consent, sector disclosures (`38`), account/data deletion path, and complete asset/font/license ledger (`39-content-assets-and-licensing.md`).
8. Dependency audit: remove unused packages, resolve known vulnerabilities, check licenses.
9. Completeness pass: re-check `ai-docs/checklists/completeness.md` to confirm no admin workflow, notification, import/export, redirect or edge case slipped through.

Outputs: findings list with status in `PROGRESS.md`.

Gate 6: no open high-severity finding; owner accepts any remaining items in writing.

Guides: `09`, `12`, `13`, `14`, `20`, `33`, `38`, `39`, `ai-docs/checklists/completeness.md`.

---

## Phase 7: Pre-launch

Goal: production infrastructure ready, and proof that recovery works.

Steps:

1. Production environment: production env vars set on the host, production database migrated through the pipeline, no test keys.
2. Backups enabled and one restore tested. Know how long a restore takes.
3. Monitoring: error tracking, uptime check, log access, alerts to a channel the owner reads. Billing alerts and spend caps on every paid service.
4. Domain: DNS records, HTTPS, redirect between `www` and apex, old URLs redirected.
5. Email: sending domain verified with SPF, DKIM and DMARC. Test delivery to Gmail and Outlook.
6. Payments: live keys, live webhook endpoint with its own secret, one real low-value transaction and refund.
7. Rollback plan written down: how to revert the app, how to revert a migration, who decides.
8. Go through `checklists/pre-launch.md` line by line.

Gate 7: every line of the pre-launch checklist is ticked or explicitly waived by the owner.

Guides: `17`, `18`, `19`.

---

## Phase 8: Launch

Steps:

1. Owner gives explicit go.
2. Merge to `main`, production deploy through the pipeline. No manual hot edits.
3. Smoke test on the real domain: sign up, sign in, the main journey, a payment if applicable, an email received, a 404 page, mobile.
4. Watch error tracking and logs for the first hour. Roll back rather than debug live if the main journey is broken.
5. Submit the sitemap to search engines. Announce.

Gate 8: smoke test passes on production.

Guides: `17`, `checklists/post-launch.md`.

---

## Phase 9: After launch

Steps:

1. First week: check errors, uptime, performance field data, costs and sign-up abuse daily.
2. Set the maintenance rhythm: weekly dependency updates, monthly restore test and access review, security advisories for the framework watched.
3. Write `HANDOVER.md`: accounts and owners, how to deploy, how to roll back, env var list (names only), costs, known limitations, contacts.
4. Feed lessons back: update `AGENTS.md` "Lessons learned" and the guides.

Gate 9: the owner (and the client, for client work) accepts the handover document.

Guides: `18`, `22`.
