# ai-docs

Everything an AI coding agent and the project owner need to take this project from idea to production. Start with `../AGENTS.md`; it tells the agent what to read and when.

| Path | What it is | When it is read |
| --- | --- | --- |
| `PLAYBOOK.md` | The ten phases from empty folder to live site, with approval gates | At project start, and at each phase change |
| `blueprints/` | 14 site-type starter maps (booking, store, clinic, real estate, SaaS, etc.) | Phase 0, 1 and 2 |
| `guides/` | One guide per topic, 01 to 39 | Only the ones the current task needs (routing table in `AGENTS.md`) |
| `checklists/completeness.md` | "What did we miss?" cross-cutting audit (interfaces, edge cases, laws, ops) | Phases 1, 2 and 6 |
| `checklists/release-evidence.md` | 10 proof-based acceptance gates + single highest-value rehearsal | Phases 6 and 7 |
| `checklists/definition-of-done.md` | When a task counts as finished | End of every task |
| `checklists/code-review.md` | Review of every diff | Before every merge, in a fresh session |
| `checklists/security.md` | Full security review | Phase 6, before each launch, after auth or data changes |
| `checklists/pre-launch.md` | Launch gate | Phase 7 |
| `checklists/post-launch.md` | Smoke test and follow-up | Phases 8 and 9 |
| `prompts/prompt-library.md` | 36 ready prompts for the owner | Any time |
| `templates/` | Blank project documents | Copied once into `project/` |
| `templates/config/` | Starting config, SQL/pgTAP/billing-inbox-outbox & hardened CI files | Phase 3 and 4 |
| `project/` | This project's own documents | Every session |

Rules for the AI:

- Files in `blueprints/`, `guides/`, `checklists/`, `prompts/` and `templates/` are shared reference. Do not edit them during normal project work. If one is wrong or out of date, tell the owner.
- Files in `project/` belong to this project. Keep them true and current; they are the memory between sessions.
- Do not load every guide. Use the routing table.
