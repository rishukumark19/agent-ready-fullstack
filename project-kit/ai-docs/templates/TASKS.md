# Tasks

The ordered work list. Copy to `ai-docs/project/TASKS.md`.

Rules for the AI:

- Take the first unchecked task that is not blocked. One task at a time, one branch per task.
- A task is a vertical slice: one user-visible capability end to end (data, server, UI, tests).
- Tick a task only when `ai-docs/checklists/definition-of-done.md` is met.
- New work discovered on the way becomes a new task here. Do not do it inside the current task.
- Do not reorder, delete or reword tasks without the owner's agreement. Scope changes go through `SPEC.md` first.
- Tasks that need something from the owner are marked `OWNER` and raised early.

Format:

```
- [ ] T-012 Create booking (SPEC 3.2)
      Done when: signed-in user can submit the form; row is created with owner from session;
      overlapping slot is rejected by a database constraint; e2e test covers success, overlap, signed-out.
      Touches: migration, booking action, booking form.
      Depends on: T-008. Blocked by: nothing.
```

## Owner input needed

- [ ] OWNER-01 TODO (for example: final copy for the home page, logo files, payment provider account verified)

## Phase 3: Setup

- [ ] T-001 Repository, scaffold, strict TypeScript, lint, format, pre-commit hook
      Done when: `pnpm check` passes on an empty app.
- [ ] T-002 Environment variable validation and `.env.example`
      Done when: the build fails when a required variable is missing.
- [ ] T-003 Test runners with one passing unit test and one passing end-to-end test
- [ ] T-004 CI workflow, branch protection, secret scanning, dependency updates
      Done when: a pull request shows green checks and cannot merge when a check fails.
- [ ] T-005 Hosting connected, preview deployment per pull request
      Done when: the preview URL loads.

## Phase 4: Foundation

- [ ] T-006 Core tables, constraints, indexes, RLS policies, seed data, generated types
- [ ] T-007 Auth flows: sign up, sign in, sign out, reset, email verification
- [ ] T-008 Central authorization helper and protected routes
- [ ] T-009 App shell: layout, navigation, tokens from `DESIGN.md`, fonts, base components
- [ ] T-010 Error, not-found and loading patterns; logging; error monitoring
- [ ] T-011 Security headers, rate limiting, input validation helper
- [ ] T-012 Two-user permission test
      Done when: user B cannot read, update or delete user A's data through the UI or the API.

## Phase 5: Features

Most important journey first.

- [ ] T-013 TODO (SPEC 3.1)
      Done when: TODO
      Touches: TODO

## Phase 6: Hardening

- [ ] T-090 Security review with `checklists/security.md` in a fresh session; fix findings
- [ ] T-091 Accessibility pass
- [ ] T-092 Performance pass
- [ ] T-093 SEO: metadata, sitemap, robots, social image, structured data
- [ ] T-094 Final content, 404 and error pages, transactional emails
- [ ] T-095 Legal pages, consent, data deletion path
- [ ] T-096 Dependency audit and cleanup

## Phase 7 and 8: Launch

- [ ] T-100 Production environment, variables, migrations
- [ ] T-101 Backups on and one restore tested
- [ ] T-102 Monitoring, uptime, alerts, billing alerts
- [ ] T-103 Domain, DNS, HTTPS, redirects
- [ ] T-104 Email domain authentication and delivery test
- [ ] T-105 Live payment and refund test (if payments)
- [ ] T-106 `checklists/pre-launch.md` complete
- [ ] T-107 Launch and smoke test

## Phase 9: After launch

- [ ] T-110 First-week monitoring
- [ ] T-111 `HANDOVER.md` complete and accepted
- [ ] T-112 Maintenance rhythm in the calendar

## Backlog (not in version 1)

- TODO

## Done

Move ticked tasks here with the date and the pull request, newest first.

- (none yet)
