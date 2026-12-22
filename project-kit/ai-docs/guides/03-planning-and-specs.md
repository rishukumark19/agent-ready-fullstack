# 03. Planning and specs

Most failed AI-built projects fail here, not in the code: the agent was asked to "build an app" and filled every gap with a guess. A written spec turns guesses into decisions the owner made on purpose.

The approach is spec-driven development: the specification is the source of truth, and each stage (specify, plan, tasks, implement) has a checkpoint where a human reviews before moving on ([GitHub blog on spec-driven development](https://github.blog/ai-and-ml/generative-ai/spec-driven-development-with-ai-get-started-with-a-new-open-source-toolkit/)).

## Rules for the AI

1. No application code before `PROJECT_BRIEF.md`, `SPEC.md` and `ARCHITECTURE.md` are approved.
2. Ask questions in one batch, each with a recommended default. Do not ask what the owner cannot be expected to know; decide it and record the decision.
3. Separate what from how. The spec describes behaviour and users. The architecture describes technology.
4. Every feature has acceptance criteria that can be turned into a test.
5. Every resource has a row in the permission matrix. If you cannot fill a cell, ask.
6. Write non-goals. They stop scope creep and stop you from building extras.
7. When scope changes, update the spec first, then the tasks, then the code.

## The project documents

All live in `ai-docs/project/`. Templates are in `ai-docs/templates/`.

| File | Answers | Written in |
| --- | --- | --- |
| `PROJECT_BRIEF.md` | What, for whom, constraints, budget, deadline, stack choice | Phase 0 |
| `SPEC.md` | User stories, acceptance criteria, permission matrix, pages and states, non-goals | Phase 1 |
| `ARCHITECTURE.md` | Stack and versions, data model, server entry points, services, env vars, threat review | Phase 2 |
| `DESIGN.md` | Visual rules the agent must follow | Phase 2 |
| `DECISIONS.md` | Why each significant choice was made | From Phase 2 on |
| `TASKS.md` | Ordered, checkable work items | From Phase 2 on |
| `PROGRESS.md` | Session-to-session handoff notes | Every session |
| `HANDOVER.md` | How to run and own the product | Phase 9 |

## Writing good user stories

Format:

```
As a <role>, I want <capability>, so that <benefit>.

Acceptance criteria
- Given <starting state>, when <action>, then <observable result>.
- Given <invalid input>, when <action>, then <specific error>.
- Given <a user without permission>, when <action>, then <denied, nothing changes>.
```

Each story needs at least one success case, one invalid-input case and one permission case. The permission case is the one AI most often forgets.

## The permission matrix

This is the most valuable table in the project. It becomes RLS policies, server checks and tests.

| Resource / action | Visitor | User | Staff | Admin |
| --- | --- | --- | --- | --- |
| Profile: read | no | own | all | all |
| Profile: update | no | own (not role) | no | all |
| Order: create | no | yes | yes | yes |
| Order: read | no | own | all | all |
| Order: update status | no | no | yes | yes |
| Order: delete | no | no | no | yes |

Rules: default is deny. "Own" means the record's owner column equals the signed-in user id from the session. Fields a user must never change (role, price, status, owner) are listed explicitly.

## Pages and states

For each page list: route, who can access it, data shown, actions, and the states. Every async view has loading, empty, error and success. Every protected page has an unauthorized behaviour (redirect to sign-in, or 404 for resources that should not reveal their existence).

## Non-functional requirements to decide up front

| Area | Default if the owner has no preference |
| --- | --- |
| Devices | Mobile first; works from 360 px to wide desktop |
| Browsers | Current and previous major versions of Chrome, Edge, Safari, Firefox |
| Performance | Core Web Vitals "good" on mobile: LCP at or under 2.5 s, INP at or under 200 ms, CLS at or under 0.1 ([web.dev](https://web.dev/articles/defining-core-web-vitals-thresholds)) |
| Accessibility | WCAG 2.2 level AA ([W3C](https://www.w3.org/WAI/standards-guidelines/wcag/)) |
| Languages | One language; structure text so a second can be added |
| Availability | Uptime monitoring and a tested backup restore |
| Privacy | Collect the minimum; deletion path exists; see `20-legal-and-privacy.md` |
| Security | Baseline in `09-security.md`; target OWASP ASVS as the reference standard ([OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/)) |

## Task breakdown

- Slice vertically. "User can create a booking" (table, policy, action, form, test) is a slice. "Build all tables" is not; nothing is testable until much later.
- Each task: fits in one session, has a clear check, names the spec section it implements.
- Order: setup, foundation (database, auth, shell), the single most important user journey end to end, remaining features by value, hardening, launch.
- Mark dependencies. Mark tasks that need owner input (content, credentials, design assets) early, because they block.

Task format in `TASKS.md`:

```
- [ ] T-012 Create booking (SPEC 3.2)
      Done when: signed-in user can submit the form; row is created with owner from session;
      overlapping slot is rejected by a database constraint; e2e test covers success, overlap, signed-out.
      Touches: migration, booking action, booking form.
```

## Estimating cost before building

Before Gate 2, list each service with free-tier limits and the first paid tier, and note commercial-use terms. Two that catch people out:

- Vercel's Terms of Service restrict the Hobby plan to personal or non-commercial use ([Vercel terms, section 4](https://vercel.com/legal/terms)). Client and business sites need Pro or another host.
- Supabase Free projects are paused after one week of inactivity and have no automatic backups; Pro starts at $25 per month with daily backups and no pausing ([Supabase pricing](https://supabase.com/pricing)).

## Optional tooling

If you want a tool to drive this flow, [GitHub Spec Kit](https://github.com/github/spec-kit) and [OpenSpec](https://github.com/Fission-AI/OpenSpec) implement spec-driven development for coding agents. They are optional; the templates in this kit are enough.
