# Prompt library

Copy, fill the parts in `<angle brackets>`, paste. Each prompt assumes the agent can read this repository, so it points to files instead of repeating rules.

How to use them well:

- One prompt, one job. Start a fresh session for each new task so old context does not leak in.
- Keep the "plan first, wait for approval" line. It is the cheapest safety check there is.
- Never paste secrets, real customer data or `.env` contents into a prompt.
- When the agent's answer is vague ("this should work"), reply with prompt 16.

Contents:

1. Start a new project
2. Continue where the last session stopped
3. Phase 1: write the spec
4. Phase 2: architecture and plan
5. Phase 3: set up the project
6. Build one feature
7. Database change
8. Fix a bug
9. Code review in a fresh session
10. Security review
11. UI polish
12. Add animation
13. Accessibility pass
14. Performance pass
15. SEO pass
16. Prove it
17. Explain it to me
18. Write tests for existing code
19. Refactor safely
20. Upgrade dependencies
21. Add a third-party service
22. Pre-launch audit
23. Launch day
24. Production incident
25. End of session handoff
26. Onboard into an existing project
27. Write the handover document
28. The agent is stuck or going in circles
29. Build a booking or multi-interface app (with admin panel)
30. Build an e-commerce store
31. Migrate or redesign an existing site (SEO-safe)
32. Run the "what did we miss?" completeness audit
33. Regulated-sector & legal display check
34. Add AI features inside the product safely
35. Scope and design an admin panel for an existing app
36. Generate a detailed starter prompt for a new project idea

---

## 1. Start a new project

The trigger prompt. Use it in an empty folder that contains this kit.

```
This is a full-stack project, from scratch to deployment and making it live.

Read AGENTS.md, then ai-docs/PLAYBOOK.md, and start at Phase 0.
Do not write application code until I have approved the Phase 0, 1 and 2 gates.

What I want to build:
<two or three sentences: what it is, who uses it, the most important thing they do>

What I already know:
- Client or own product: <...>
- Preferred frontend: <Next.js / Angular / no preference>
- Needs login: <yes / no / not sure>
- Needs payments: <yes / no / not sure>
- Deadline and monthly budget: <...>

Ask me the discovery questions in short readable rounds (8–10 max per round, blank line between each), with a recommended default for each.
```

## 2. Continue where the last session stopped

```
Read AGENTS.md, ai-docs/project/PROJECT_BRIEF.md, ai-docs/project/PROGRESS.md and ai-docs/project/TASKS.md.

Tell me in five lines: which phase we are in, what was finished last session, what the next unchecked task is, and anything blocked on me.
Then wait. Do not start the task until I say go.
```

## 3. Phase 1: write the spec

```
Phase 0 is approved. Run Phase 1 of ai-docs/PLAYBOOK.md using ai-docs/guides/03-planning-and-specs.md.

Create ai-docs/project/SPEC.md from the template. Include user stories with Given/When/Then acceptance criteria (success, invalid input and no-permission cases), the permission matrix, every page with its states, non-goals and non-functional requirements.

Do not choose technology yet. List open questions at the end, each with your recommended answer. Stop at Gate 1.
```

## 4. Phase 2: architecture and plan

```
The spec is approved. Run Phase 2 of ai-docs/PLAYBOOK.md.

1. Recommend a stack using ai-docs/guides/04-stack-and-architecture.md. Check today's stable version of each major dependency in official docs or the npm registry and record the version and the date.
2. Write ai-docs/project/ARCHITECTURE.md: data model with the access rule for every table, every server entry point and who may call it, services with free-tier limits, monthly cost and commercial-use terms, environment variables, and a short threat review.
3. Write DESIGN.md with me: ask what you need to know about brand, tone and references first.
4. Write TASKS.md as vertical slices in the format from guide 03.
5. Record choices and reasons in DECISIONS.md.

Explain every backend and hosting choice in plain language. Tell me the total expected monthly cost. Stop at Gate 2.
```

## 5. Phase 3: set up the project

```
Gate 2 is approved. Run Phase 3 of ai-docs/PLAYBOOK.md using guides 05 and 16.

Scaffold with the official CLI. Then strict TypeScript, lint and format, pre-commit hook, validated environment variables, unit and end-to-end test runners with one passing test each, CI from ai-docs/templates/config/ci.yml with actions pinned to commit SHAs, and the files from ai-docs/templates/config/.

Before running any command that installs packages or creates files, show me the list of commands and packages and wait for approval.
List the steps only I can do (creating accounts, adding secrets to dashboards, connecting the host) as a numbered list with exact instructions. Never ask me to paste a secret into chat.
Finish by filling the Project commands table in AGENTS.md. Stop at Gate 3.
```

## 6. Build one feature

```
Implement task <T-0XX> from ai-docs/project/TASKS.md (spec section <N>).

Process:
1. Explore: read the spec section, related code and the guides the routing table in AGENTS.md lists for this kind of work. No edits yet.
2. Plan: list files to create or change, database changes, server entry points with their auth, validation and authorization, and the tests you will write. Wait for my approval.
3. Write the tests from the acceptance criteria first where practical, then the smallest implementation that passes.
4. Verify: run pnpm check, then look at the result in a browser at 360 px and desktop width.
5. Go through ai-docs/checklists/definition-of-done.md and report each section.

Constraints: follow the existing patterns in <path to a similar feature>; no new packages without asking; do not touch files outside this task.
```

## 7. Database change

```
I need this data change: <describe what must be stored or changed, in plain words>.

Using ai-docs/guides/06-database.md:
1. Propose the schema change in plain language first: tables, columns, constraints, indexes, and who may read and write each table according to the permission matrix.
2. Tell me whether it is safe for existing data, and whether it can be reversed.
3. After I approve, write it as a new migration file. RLS enabled, one policy per operation with an explicit role, indexes on foreign keys and policy columns, column limits where users must not edit every field.
4. Apply it to the local database from a clean reset, regenerate types, and add a test proving a second user cannot read or change the first user's rows.

Do not touch the remote or production database.
```

## 8. Fix a bug

```
Bug: <what happens>.
Expected: <what should happen>.
Steps to reproduce: <steps, URL, account type>.
Evidence: <error message, log line, screenshot description>. (No secrets or personal data.)

Process:
1. Reproduce it first, and write a failing test that captures it.
2. Find the root cause. Explain it to me in plain language before changing anything.
3. Make the smallest fix for the cause, not the symptom. Do not add try/catch to hide it, and do not change the test to pass.
4. Run pnpm check. Tell me whether the same mistake could exist elsewhere, and check those places.
```

## 9. Code review in a fresh session

Use in a new session, ideally with a different model than the one that wrote the code.

```
You are reviewing a diff you did not write. Be strict.

Review the changes on this branch against main using ai-docs/checklists/code-review.md and ai-docs/guides/02-common-ai-mistakes.md.

Output only findings, ordered by severity (blocker, should fix, note). For each: file and line, what is wrong, why it matters, suggested fix.
State clearly anything you could not verify. Do not modify any file.
```

## 10. Security review

```
Act as a security reviewer who did not write this code.

Go through ai-docs/checklists/security.md section by section against this repository and the local environment. Use ai-docs/guides/09-security.md, 06 and 07 for detail.

For every line: pass with evidence, fail with file, line and fix, or not applicable with the reason.
Actually attempt the abuse cases locally: a second user reading and changing the first user's data, every protected endpoint called signed out, tampered ids, roles and prices, oversized input, repeated requests.

Rank findings critical, high, medium, low. Do not fix anything yet and do not print any secret you find. Never test against production.
```

## 11. UI polish

```
Polish <page or component> so it looks intentionally designed, not generated.

Read ai-docs/project/DESIGN.md and ai-docs/guides/11-design-ui-fonts-animation.md first.
Check and fix: spacing rhythm and alignment, type hierarchy, colour and contrast, consistent radius and shadows, hover, focus, active and disabled states, empty, loading and error states, mobile at 360 px, tablet, wide desktop, dark mode if the project has it.

Use only the project's tokens and existing components. No new libraries, no new colours, no gradients or effects that DESIGN.md does not allow.
Show me before and after screenshots at mobile and desktop width, and list each change in one line.
```

## 12. Add animation

```
Add motion to <page or component>: <describe the effect and its purpose>.

Follow the motion rules in ai-docs/project/DESIGN.md and guide 11. Use the animation library already in the project; if there is none, propose one from guide 24 with its license and bundle cost and wait for approval.

Requirements: animate transform and opacity only, respect prefers-reduced-motion, no layout shift, no blocking of interaction or content, clean up listeners and timelines on unmount, nothing that delays the main content from appearing.
Verify in the browser's performance panel that it stays smooth on a throttled CPU, and tell me what you measured.
```

## 13. Accessibility pass

```
Audit <pages> against ai-docs/guides/12-accessibility.md (target: WCAG 2.2 AA).

Do: an automated scan, a keyboard-only walk through each main journey, a check of headings, landmarks, labels, alt text, focus order, focus visibility, contrast, target sizes, form errors and reduced motion.
Report findings by severity with the element and the fix. Then fix them after I approve, and add automated accessibility checks to the end-to-end tests for these pages.
```

## 14. Performance pass

```
Measure, then improve the performance of <pages>, using ai-docs/guides/13-performance.md.

1. Measure first: Lighthouse on mobile settings for each page, the build's bundle output, and the slowest database queries. Give me the numbers.
2. List the causes in order of impact, with the expected gain of each fix.
3. After I approve, fix one cause at a time and re-measure after each.

Do not add a library to fix performance. Do not change behaviour or design. Report before and after numbers.
```

## 15. SEO pass

```
Audit the public pages against ai-docs/guides/14-seo-and-content.md.

Check per page: unique title and description, one h1, canonical URL, Open Graph and Twitter tags, structured data where it fits, image alt text, internal links. Check site-wide: sitemap, robots, 404 status, redirects, that preview deployments are not indexable, and that content is in the server-rendered HTML.

Give me a table of pages and issues. Do not invent business facts, reviews or ratings for structured data; list what you need from me.
```

## 16. Prove it

For any claim that something works.

```
Do not tell me it works. Show me.

Run the checks now and paste the exact commands and their output. For UI, open it in the browser and describe what you see at 360 px and at desktop width. For a permission rule, show the request made as the wrong user and the refusal.

If anything was not actually run or could not be verified, list it explicitly.
```

## 17. Explain it to me

```
Explain <file, function, migration or concept> to me. I am a frontend developer and new to backend.

Use ai-docs/guides/23-backend-fundamentals.md vocabulary. Cover: what it does step by step, why each step exists, what would break or become unsafe if a step were removed, and what I should look at when reviewing changes to it.
Keep it short. Point to line numbers. Then ask me two questions to check that I understood.
```

## 18. Write tests for existing code

```
Add tests for <feature or file> following ai-docs/guides/15-testing.md.

First list the behaviours worth testing, from the spec and from reading the code: success cases, invalid input, permission cases, edge cases. Wait for my approval of the list.
Then write the tests. If a test fails because the code is wrong, stop and tell me; do not change the test to match the bug, and do not change the code without asking.
```

## 19. Refactor safely

```
Refactor <area> to <goal>, without changing behaviour.

1. Confirm tests cover the current behaviour. If they do not, write them first and show they pass.
2. Propose the refactor as small steps. Wait for approval.
3. Do one step at a time, running pnpm check after each. Commit after each green step.

No new features, no dependency changes, no formatting changes to untouched files. If you find a bug on the way, report it and leave it for a separate task.
```

## 20. Upgrade dependencies

```
Update dependencies following guides 05, 16 and 18.

1. List outdated packages in three groups: security fixes, minor and patch updates, major updates.
2. For each major update, read the official upgrade guide and summarize the breaking changes that affect this codebase.
3. After I approve, do security fixes first, then minors and patches together, then each major in its own branch using the official codemod where one exists.
4. Run pnpm check and the end-to-end tests after each group.

Do not upgrade anything not on the approved list. Review the lockfile diff and tell me about any new transitive package that looks unexpected.
```

## 21. Add a third-party service

```
I want to add <service> for <purpose>.

Before any code:
1. Read its current official docs and confirm the integration steps for our framework and version.
2. Tell me: what it costs, free-tier limits, whether the free tier allows commercial use, which data we send it, where that data is stored, and which secrets and environment variables it needs (names and scope only).
3. Describe the integration: where the server code lives, how its webhooks are verified, what happens when the service is down.
4. List what I must do myself in its dashboard.

After I approve: implement it per guide 19, add the variables to .env.example and the env schema, update ARCHITECTURE.md, HANDOVER.md and the privacy policy's list of processors.
```

## 22. Pre-launch audit

```
Run Phase 6 and Phase 7 of ai-docs/PLAYBOOK.md.

Go through ai-docs/checklists/pre-launch.md line by line against the preview deployment at <URL>. For each line give: pass with the evidence you looked at today, fail with the fix, or "owner must confirm" with the exact thing I should check and where.

Do not tick anything from memory. Do not change production. End with a short list: blockers, things I must do, things you can fix now.
```

## 23. Launch day

```
We are launching today. Follow the launch sequence in ai-docs/guides/17-deployment-and-go-live.md and Phase 8 of the playbook.

First confirm with me: the pre-launch checklist is complete, backups are on, the rollback steps are known, and I have given explicit go.
Then give me the exact ordered steps, marking which you do and which I do. Do not deploy, change DNS or change production variables without my approval for that specific step.
After the deploy, run the smoke test from ai-docs/checklists/post-launch.md with me and watch errors for the first hour.
```

## 24. Production incident

```
Production problem: <what users see, since when, how many are affected>.
Evidence: <error id or log lines with personal data and secrets removed>.

Follow "Handling an incident" in ai-docs/guides/18-monitoring-and-maintenance.md.
1. First tell me whether to roll back now. Restoring service comes before finding the cause.
2. Then investigate using logs and the recent deploys and migrations. Read-only: do not run anything that writes to production.
3. Reproduce locally, write a failing test, propose the fix and wait for approval.
4. Afterwards write the five-line incident note and propose what would have caught this earlier.
```

## 25. End of session handoff

```
We are stopping here. Before the session ends:

1. Make sure the working tree is committed on the task branch, or tell me exactly what is uncommitted and why.
2. Update ai-docs/project/TASKS.md.
3. Update ai-docs/project/PROGRESS.md: what was done, what is in progress and its exact state, decisions made, problems hit, anything waiting on me, and the precise next step, written for an agent with no memory of this session.
4. Add any significant decision to DECISIONS.md, and any correction I gave you to "Lessons learned" in AGENTS.md.
```

## 26. Onboard into an existing project

For a codebase that was not built with this kit.

```
This is an existing project. Do not change any code yet.

1. Read the repository and write ai-docs/project/ARCHITECTURE.md describing what actually exists: stack and versions, folder structure, data model, auth, server entry points, services, environment variable names, how it is built, tested and deployed.
2. Fill the Project commands table in AGENTS.md with commands you have verified by running them.
3. Compare the project with the rules in AGENTS.md and with ai-docs/checklists/security.md. Give me a prioritized list of gaps: critical security problems first, then missing guard rails (tests, CI, env validation, RLS), then quality issues.
4. Propose a TASKS.md that fixes the critical items first without rewriting the project.

Mark anything you inferred but could not confirm.
```

## 27. Write the handover document

```
Write ai-docs/project/HANDOVER.md from the template, following ai-docs/guides/22-client-work-and-handover.md.

Use only what is true in this repository and its project docs. Names of environment variables and services, never values or passwords. Where you need facts from me (account owners, plans, costs, renewal dates, contacts), list them as questions instead of guessing.

Then test it: act as a new developer and follow the document from a clean clone to a running local app, and tell me every step that was missing or wrong.
```

## 28. The agent is stuck or going in circles

```
Stop. We have tried this more than twice and it is not converging.

1. Summarize in five lines: the goal, what you tried, what happened each time, and what you now believe the cause is.
2. List the assumptions you have not verified. Check each one against the real docs for the installed version, the real file contents and the real error output.
3. Propose two different approaches, including the simplest one that could work, with the trade-off of each.
Do not write more code until I choose.
```

If that does not help: commit or stash, start a fresh session, and give it prompt 8 with what was learned. A long, confused context rarely recovers.

## 29. Build a booking or multi-interface app (with admin panel)

```
This is a full-stack booking / multi-interface project, from scratch to deployment.
Read AGENTS.md, ai-docs/PLAYBOOK.md, ai-docs/blueprints/booking-appointments.md, ai-docs/guides/25-admin-panels-and-dashboards.md and ai-docs/guides/26-booking-and-scheduling.md.
Start at Phase 0. Do not write code until Gates 0, 1 and 2 are approved.

Business type: <salon / clinic / turf / consultant / studio / other>
Interfaces needed:
- Public site (services, prices, live availability)
- Customer area (book, reschedule, cancel, receipts — or guest signed manage link)
- Staff workspace (daily schedule, walk-ins, check-in, complete, no-show, internal notes)
- Admin panel (services, prices, hours, split shifts, holidays, staff, payments, refunds, audit log, reports)

Ask all discovery questions in one batch with defaults, including cancellation cutoffs, deposits/payments, WhatsApp/SMS/email reminders, timezones, and any regulated-sector rules.
```

## 30. Build an e-commerce store

```
This is an e-commerce project. Read AGENTS.md, ai-docs/PLAYBOOK.md, ai-docs/blueprints/ecommerce-store.md and ai-docs/guides/27-ecommerce.md.
Start at Phase 0. Do not write code until Gates 0, 1 and 2 are approved.

What I sell: <physical / digital / custom / B2B>
Target market: <India / international / both>

First compare Shopify / Medusa vs a custom Next.js + Supabase + Razorpay build honestly (cost, maintenance, timeline, risks). Then cover catalog/variants, stock locking, GST Rule 46 invoicing, COD/shipping, refunds/credit notes, Legal Metrology fields, CCPA Dark Patterns rules, and the full admin panel.
```

## 31. Migrate or redesign an existing site (SEO-safe)

```
We are redesigning / migrating an existing live site. Do not change DNS, data or production yet.
Read AGENTS.md, ai-docs/guides/36-migrations-redesigns-and-takeovers.md and ai-docs/checklists/completeness.md.

Existing platform & URL: <WordPress / Wix / Shopify / custom — URL>
What must move: <pages, blog posts, products, users, orders, domain, business email>

Produce:
1. A full pre-migration audit checklist (including DNS/MX export so company email never breaks!).
2. A 301/308 redirect mapping template from old sitemap/Search Console URLs to new routes.
3. A user/password migration and dry-run data-reconciliation plan.
4. A zero-downtime cutover and rollback checklist.
```

## 32. Run the "what did we miss?" completeness audit

```
Audit this project's specs and current code against ai-docs/checklists/completeness.md.

Go through every section (interfaces, back-office/admin, data history & edge cases, notifications/DLT, money/GST/India formats, search/maps/analytics/AI, migrations/infra, sector laws, asset licensing, ownership/handover).
For each line return: covered (with file path), missing (with impact & fix), or not applicable (with reason).
End with the top 5 gaps most likely to cause surprise rework or launch failure. Do not edit files yet.
```

## 33. Regulated-sector & legal display check

```
Read ai-docs/guides/38-sector-rules-and-regulated-industries.md and ai-docs/guides/20-legal-and-privacy.md.
Sector: <real estate / restaurant / clinic / coaching / law / CA / NGO / gaming / e-commerce / SaaS>
Target countries: <India / EU / UK / US>

Remember this is engineering orientation, not legal advice. List every mandatory disclosure, prohibited claim/UI pattern, statutory ID placeholder (do NOT invent values!), accessibility law note, grievance/incident clock, and lawyer/CA review item for our SPEC.md and pre-launch checklist.
```

## 34. Add AI features inside the product safely

```
I want to add this AI feature to the app: <describe feature>.
Read ai-docs/guides/34-ai-features-in-the-product.md and ai-docs/guides/09-security.md.

Before writing code:
1. Tell me honestly if non-AI search/templates/code would be better.
2. Specify server-only API keys, per-user rate limits, token caps, daily/monthly spend caps and non-AI fallback.
3. Design prompt-injection & tool-authorization defenses (and tenant-scoped RLS for RAG/pgvector if used).
4. List provider data-retention/zero-training settings and EU AI Act Art. 50 / India IT Rules 2026 disclosure requirements.
5. Propose a 20-case eval set before shipping. Wait for approval.
```

## 35. Scope and design an admin panel for an existing app

```
Read ai-docs/guides/25-admin-panels-and-dashboards.md and ai-docs/guides/07-auth-and-authorization.md.
Inspect the repository without editing code yet.

Propose the complete admin and staff workspace architecture matching our existing database and roles:
- Separate route groups (`/staff`, `/admin`) marked `noindex`
- Exact screens, server-paginated/URL-filtered tables, create/edit forms, bulk actions, settings, audit log, exports and print views
- MFA, server role checks, RLS policies, column/internal-note isolation and historical snapshots
- Vertical task slices for TASKS.md. Wait for my approval before building.
```

## 36. Generate a detailed starter prompt for a new project idea

Use this when you only have a rough project name/idea and want any chatbot to brainstorm every hidden interface, edge case, and compliance item and write your detailed Phase 0 prompt for you.

```
Read AGENTS.md, ai-docs/blueprints/README.md, and ai-docs/checklists/completeness.md.

My project idea: <just a name or 1-2 rough sentences, e.g. "a dental clinic" or "a bakery with online ordering">

Do NOT write code. Brainstorm what a complete, production-ready version of this product actually needs:
- Public site (pages, SEO, mobile, legal)
- Customer / user side (accounts or guest flows, self-service, receipts/history)
- Staff / operator side (daily queue, walk-ins/manual actions, internal notes hidden from users)
- Admin / owner panel (catalog/prices, schedules/inventory, roles, refunds/overrides, audit log, dashboard)
- Backend & DB guarantees (concurrency locks, server-side pricing, test payments/mocked reminders locally, timezone/formats)
- Matching blueprint(s), relevant guides (25-39), and regulated-sector or licensing flags

Output ONE clean, copy-paste Phase 0 starter prompt inside a single code block telling the coding agent to read AGENTS.md + PLAYBOOK.md, run the matching blueprint and checklists, ask Phase 0 discovery questions in short readable rounds (8–10 max per round, blank line between each, sensible defaults), and wait for approval before coding.
Keep it crisp and bulleted. No invented facts or registration numbers.
```
