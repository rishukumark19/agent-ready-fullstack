# Definition of done

A task is done when every line that applies is true and the evidence is shown. "It should work" is not evidence; a command and its output is.

Rule for the AI: go through this list at the end of every task and report each section as pass, not applicable (with the reason) or fail. Never tick a line you did not check.

## Behaviour

- [ ] Every acceptance criterion of the task in `TASKS.md` is met, and the spec section it implements is named.
- [ ] The feature was exercised for real: in a browser for UI, by calling it for server code. Not only by reading the code.
- [ ] Success, invalid input and no-permission cases all behave as specified.
- [ ] Nothing outside the task's scope was changed.

## Checks

- [ ] `pnpm check` passes (typecheck, lint, tests, production build). Output pasted.
- [ ] End-to-end tests pass when the task touches a user journey.
- [ ] New behaviour has tests: at least one success case, one failure case, and one permission case where data access is involved.
- [ ] No test was deleted, skipped or weakened; no lint rule or CI step was disabled.

## Security

- [ ] Every new server entry point authenticates, validates input with a schema, authorizes for the specific record, then acts.
- [ ] Identity, role, price and ownership come from the server, never from the request body.
- [ ] Every new table has RLS enabled with policies per operation, and indexes on policy columns.
- [ ] No secret in the diff, in client code, in logs or in public environment variables.
- [ ] New inputs have length and type limits; new endpoints that can be abused have rate limits.

## User interface (when the task has UI)

- [ ] Loading, empty, error and success states exist.
- [ ] Works at 360 px width and at desktop width; no horizontal scroll.
- [ ] Works with keyboard only; focus is visible; form fields have labels; images have alt text.
- [ ] Follows `ai-docs/project/DESIGN.md`: tokens, spacing, type scale, motion rules. Respects reduced motion.
- [ ] Real content or realistic content, no lorem ipsum, no invented facts.
- [ ] No layout shift when data or images load.

## Data (when the task changes the database)

- [ ] The change is a migration file in git, applied locally from a clean reset.
- [ ] Constraints enforce the rules (not null, unique, check, foreign key); code is not the only guard.
- [ ] Generated database types are updated.
- [ ] The migration is safe for existing production data, or the risk was raised with the owner.

## Cleanliness

- [ ] No debug logging, commented-out code, unused files, unused exports or unused packages.
- [ ] No `any`, `@ts-ignore` or non-null assertions added to silence errors.
- [ ] No new dependency without approval; lockfile changes are explained.
- [ ] Follows the existing patterns and folder structure.

## Records

- [ ] `TASKS.md` ticked; `PROGRESS.md` updated with what was done and what is next.
- [ ] `DECISIONS.md` updated when a significant choice was made.
- [ ] `.env.example`, `README.md` and `HANDOVER.md` updated when variables, commands or services changed.
- [ ] Commit message follows the convention; pull request describes what, why and how it was tested.

## Report

- [ ] The final message lists what changed, the evidence, what is not done or was assumed, and the recommended next step.
