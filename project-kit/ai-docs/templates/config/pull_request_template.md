<!-- Copy to .github/pull_request_template.md -->

## What and why

<!-- One or two sentences. Task id and spec section, for example: T-012, SPEC 3.2 -->

## Changes

<!-- The main changes, one line each. Call out anything touching data model, auth, permissions, payments or env vars. -->

-

## How it was tested

<!-- Commands run and results. For UI: screenshots at mobile (360 px) and desktop width. -->

- [ ] `pnpm check` passes
- [ ] End-to-end tests pass (when a user journey changed)
- [ ] Checked in the preview deployment

## Risk and rollback

<!-- What could go wrong. Does it include a migration? Is the migration safe for existing data? How to roll back. -->

## Checklist

- [ ] Only this task's scope; no unrelated changes
- [ ] Server entry points: authenticate, validate, authorize, then act
- [ ] New tables have RLS and policies; a wrong-user test exists
- [ ] No secrets, debug output or dead code
- [ ] Loading, empty and error states; keyboard and mobile checked
- [ ] No new dependency, or the new dependency was approved and is listed here:
- [ ] `.env.example`, README and `ai-docs/project/` files updated
- [ ] Reviewed against `ai-docs/checklists/code-review.md` in a fresh session

## Notes for the reviewer

<!-- Where to look first. Anything assumed or left for a follow-up task. -->
