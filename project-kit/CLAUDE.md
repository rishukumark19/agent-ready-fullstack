# CLAUDE.md

All project rules live in AGENTS.md. This file only imports it so Claude Code loads the same rules as every other agent.

@AGENTS.md

## Claude Code specifics

- Use Plan Mode for anything touching the data model, auth, permissions, payments or more than three files. Wait for approval of the plan.
- Use `/clear` between unrelated tasks. Before clearing, update `ai-docs/project/PROGRESS.md`.
- `.claude/settings.json` denies reading `.env` files. Do not try to work around it (for example with `cat`).
- When a task is finished, run a fresh-context review of the diff against `ai-docs/checklists/code-review.md` before reporting done.
