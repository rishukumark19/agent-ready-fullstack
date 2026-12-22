# Code review checklist

Applied to every diff before it is merged: first by a fresh agent session that did not write the code, then by the owner.

Rules for the reviewing AI:

1. Review the diff, not the description. Assume the author made the mistakes in `ai-docs/guides/02-common-ai-mistakes.md` until the code shows otherwise.
2. Report findings as a list: severity (blocker, should fix, note), file and line, what is wrong, why it matters, the suggested fix. No praise, no summary of what the code does.
3. Do not fix anything during review. Findings go back to the author or the owner.
4. If you could not verify something, say so. "Not checked" is an acceptable answer; a guess is not.

## 1. Does it do the right thing

- [ ] The diff implements the task and only the task. No unrelated refactors, renames or reformatting.
- [ ] Each acceptance criterion maps to code and to a test.
- [ ] Edge cases: empty input, very long input, zero, negative, duplicates, special characters, time zones, concurrent requests.
- [ ] Nothing that existed before was removed or changed without reason (check deleted lines as carefully as added ones).

## 2. Security (blockers)

- [ ] Each server entry point: authentication, schema validation, per-record authorization, in that order, before any work.
- [ ] The user id comes from the verified session. No id, role, price, amount or status taken from the client and trusted.
- [ ] Database queries are scoped to the user or tenant. Changing an id in the request cannot return another user's record.
- [ ] New tables: RLS enabled, a policy per operation, explicit role, `with check` on insert and update, column limits where users must not edit every field.
- [ ] The privileged database key appears only in server-only files, and each use is justified.
- [ ] No secret, token or personal data in code, comments, logs, error messages, URLs or test fixtures.
- [ ] No string-built SQL, HTML, shell command, file path or redirect URL using user input.
- [ ] No raw HTML rendering of user content without sanitizing.
- [ ] Webhooks verify the signature on the raw body and are idempotent.
- [ ] Responses return only the fields the caller needs; no whole database rows with internal columns.
- [ ] Nothing was loosened to make it work: CORS, RLS, validation, CSP, signature checks, TypeScript strictness.

## 3. Correctness and failure handling

- [ ] Every awaited call that can fail is handled; no empty `catch`; errors are logged on the server with context and shown to users in plain language.
- [ ] Multi-step writes are atomic (a transaction or a database function), or the partial-failure state is handled.
- [ ] Rules that must hold under concurrency are enforced by the database, not by checking first in code.
- [ ] Timeouts on outbound calls; retries only for safe, idempotent operations.
- [ ] Cached data cannot leak between users; caches are invalidated after writes.
- [ ] Dates stored in UTC and formatted for the user at the edge.

## 4. Was any of it invented

- [ ] Every imported package exists in `package.json` and was approved.
- [ ] Framework and library APIs used exist in the installed version (check the docs, not memory).
- [ ] No placeholder logic, fake data, hard-coded sample values or "in a real app" comments.
- [ ] Config keys, environment variable names and CLI flags are real.

## 5. Types and code quality

- [ ] No `any`, `as` casts that hide a mismatch, `@ts-ignore` or `!` assertions.
- [ ] External data is parsed with a schema before it is typed.
- [ ] Names say what things are. Functions do one thing. No function is long because two tasks were merged.
- [ ] No duplication of an existing helper or component. No abstraction with a single use.
- [ ] Server-only code cannot be imported into client code.
- [ ] No dead code, debug output or commented-out blocks.

## 6. Frontend

- [ ] Loading, empty, error and success states.
- [ ] Client components only where interaction needs them; no data fetching in effects where the server can do it.
- [ ] Forms: labels, inline errors, disabled or pending state while submitting, no double submit, server errors mapped to fields.
- [ ] Semantic HTML, keyboard access, visible focus, alt text, sufficient contrast.
- [ ] Images sized and optimized; fonts loaded through the framework; no layout shift.
- [ ] Animation follows `DESIGN.md`, uses transform and opacity, respects reduced motion.
- [ ] Design tokens used; no one-off colours, sizes or magic numbers.

## 7. Database and migrations

- [ ] Schema changes are in a new migration file; existing migrations are not edited.
- [ ] Foreign keys declared with a deliberate delete action and indexed.
- [ ] Destructive or locking changes are flagged, with a plan for existing data.
- [ ] Queries select needed columns, are paginated, and do not run inside loops.

## 8. Tests

- [ ] Tests would fail if the feature were broken (they assert behaviour, not that a mock was called).
- [ ] Success, invalid input and unauthorized cases are covered.
- [ ] No test was removed, skipped or loosened to get green.
- [ ] Tests do not depend on order, real time, the network or production services.

## 9. Housekeeping

- [ ] `.env.example` updated for new variables; README and project docs updated.
- [ ] Lockfile changes match the intended dependency change and nothing else.
- [ ] Commit messages and pull request description are accurate.

## Reading order for the owner

When time is short, read in this order: migrations and policies, server entry points, anything touching auth or payments, environment and config changes, dependency changes, then the UI.
