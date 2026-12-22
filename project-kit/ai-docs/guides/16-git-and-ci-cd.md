# 16. Git and CI/CD

Git is the undo button for everything an agent does. CI is the reviewer that never gets tired. Together they are what make it safe to let an AI write code.

## Rules for the AI

1. Never commit to `main`. One task, one short-lived branch, one pull request.
2. Commit small and often, at every working state. Before a risky change, make sure the tree is clean so it can be reverted.
3. Never run `git push --force` on shared branches, `git reset --hard` on work that is not yours, history rewrites, or branch deletions without explicit approval.
4. Never push, merge or deploy without approval (rule 25 in `AGENTS.md`).
5. Never use `--no-verify` to skip hooks, and never edit CI to skip a failing step.
6. Stage files deliberately. Read `git status` and `git diff --staged` before committing; never `git add .` blindly. No secrets, no build output, no editor or OS files, no large binaries.
7. If the working tree has changes you did not make, stop and ask. Do not overwrite or stash the owner's work.
8. Commit messages describe why, in the project's convention.

## Branching

Trunk-based, kept simple:

- `main` is always deployable and protected.
- Branch names: `feat/booking-form`, `fix/login-redirect`, `chore/update-deps`.
- Branches live hours or days, not weeks. Rebase or merge `main` in often.
- Merge by squash so `main` has one clean commit per task.
- Delete the branch after merge.

Running several agents at once: give each its own git worktree so they do not edit the same files, for example `git worktree add ../project-feature-a feature-a` ([Anthropic](https://www.anthropic.com/research/claude-code-best-practices)). Only do this for tasks that do not overlap.

## Commits

Follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): `<type>[optional scope]: <description>`.

| Type | Use |
| --- | --- |
| `feat` | A new feature |
| `fix` | A bug fix |
| `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore` | Everything else, by kind |
| `!` after the type, or a `BREAKING CHANGE:` footer | A breaking change |

Examples:

```
feat(bookings): prevent overlapping bookings with exclusion constraint
fix(auth): accept only relative paths in post-login redirect
chore(deps): update next to 16.5.3
```

One logical change per commit. Enforce the format with [commitlint](https://github.com/conventional-changelog/commitlint) if wanted. Versions and release notes, if the project needs them, follow [Semantic Versioning](https://semver.org/).

## Pull requests

Even when working alone, the pull request is where checks run, the preview is created and the diff is read.

A good pull request:

- Does one thing, and is small enough to read (aim for under about 400 changed lines, excluding generated files and lockfiles).
- Uses the template in `ai-docs/templates/config/pull_request_template.md`: what and why, how it was tested, screenshots for UI, risks, checklist.
- Has green CI before review.
- Was reviewed against `ai-docs/checklists/code-review.md` by a fresh agent session and then by the owner.

How the owner should review AI-written diffs without reading every line equally:

1. Read the description, then the tests. Do the tests describe what you asked for?
2. Read in full, slowly: migrations and policies, anything under auth, server actions and route handlers, payment code, environment and config changes, dependency changes, CI changes.
3. Skim: UI markup and styles (the preview shows those better).
4. Open the preview URL and use the feature on a phone.
5. Ask the agent to explain any line you do not understand. If it cannot explain it simply, it should not merge.

## Repository settings

Set once in Phase 3:

- Protect `main` with a branch protection rule or ruleset: require a pull request, require status checks to pass, block force pushes and deletion ([GitHub repository best practices](https://docs.github.com/en/repositories/creating-and-managing-repositories/best-practices-for-repositories)).
- Enable secret scanning and push protection, Dependabot alerts and security updates ([GitHub security quickstart](https://docs.github.com/en/code-security/getting-started/quickstart-for-securing-your-repository)).
- Enable code scanning with CodeQL default setup where available ([GitHub security quickstart](https://docs.github.com/en/code-security/getting-started/quickstart-for-securing-your-repository)).
- Private repository for client work; access limited to people who need it; two-factor authentication on every account.

## Continuous integration

Every pull request runs, in this order, and must pass before merge:

1. Install with the frozen lockfile.
2. Typecheck.
3. Lint and format check.
4. Unit and integration tests (with a local database where needed).
5. Production build.
6. End-to-end tests.
7. Dependency audit and secret scan.
8. Optional: Lighthouse CI against the preview URL, bundle size check.

A starting workflow is in `ai-docs/templates/config/ci.yml`.

### Securing GitHub Actions

From GitHub's [secure use reference](https://docs.github.com/en/actions/reference/security/secure-use):

- Pin every third-party action to a full-length commit SHA, with the version in a comment. Tags can be moved; a SHA cannot. Let Dependabot update the SHAs.
- Set `permissions: contents: read` at the top of the workflow and raise permissions only per job where needed.
- Store credentials as secrets, never in the workflow file. Use one secret per value.
- Treat pull request titles, branch names and bodies as untrusted input. Never interpolate `${{ github.event... }}` values directly into a `run:` script; pass them through an environment variable.
- Avoid `pull_request_target` and `workflow_run` unless you fully understand them; they run with secrets and write access and must never check out untrusted pull request code.
- Prefer short-lived credentials (OIDC) over long-lived cloud keys where the provider supports it.
- Browse actions carefully; a list such as [awesome-actions](https://github.com/sdras/awesome-actions) is a starting point, not an endorsement.

## Continuous deployment

| Event | Result |
| --- | --- |
| Pull request opened or updated | CI runs; host builds a preview deployment with preview environment variables and non-production data |
| Merge to `main` | CI runs; host deploys to production (or to staging first, if the project has one) |
| Database migrations | Applied by a deliberate CI job or manual step, before the code that needs them goes live (`17-deployment-and-go-live.md`) |

Rules:

- The same commit that passed CI is what gets deployed. Build once per environment from the same source.
- Production deploys happen when someone is around to watch them, not at the end of the day on a Friday.
- Know how to roll back before you need to.

## Dependency updates

- Dependabot or [Renovate](https://github.com/renovatebot/renovate) opens update pull requests weekly, grouped to keep noise down. A starting config is in `ai-docs/templates/config/dependabot.yml`.
- Security updates are merged quickly after CI passes.
- Major version upgrades are their own task: read the upgrade guide, run the official codemod if there is one, test fully.
- Review lockfile changes; an unexpected new package deserves a question.

## When things go wrong in git

| Situation | Safe response |
| --- | --- |
| A bad commit is already on `main` | `git revert <sha>` creates an undo commit. Do not rewrite history |
| The agent made a mess in the working tree | `git status`, then `git restore <file>` for specific files, or go back to the last commit after confirming nothing valuable is uncommitted |
| A commit seems lost | `git reflog` shows where every branch tip has been |
| A secret was committed | Rotate it at the provider immediately. Then remove it from the code. History cleaning is secondary and needs approval |
| Merge conflict | Understand both sides before resolving. Never resolve by deleting the other side's work. Re-run all checks after |

## Files every repository has

- `.gitignore`: dependencies, build output, `.env*` (except `.env.example`), logs, coverage, editor and OS files, local agent settings. Additions in `ai-docs/templates/config/gitignore-additions.txt`.
- `.gitattributes`: line ending normalization (important on Windows).
- `.editorconfig`: indentation and newline settings shared by every editor and agent.
- `README.md`, `.env.example`, a license or a note on ownership for client work.

## How to verify

- [ ] Direct push to `main` is rejected.
- [ ] A pull request with a failing test cannot be merged.
- [ ] CI installs with the frozen lockfile and all actions are pinned to SHAs.
- [ ] A test commit containing a fake secret pattern is blocked by push protection or the secret scan.
- [ ] `git log --oneline` on `main` reads as a clear history of the project.
