# Project documents

This folder holds the documents for this specific project. They are the project's memory: an agent starts every session by reading them.

| File | Written in | Purpose |
| --- | --- | --- |
| `PROJECT_BRIEF.md` | Phase 0 | What is being built, for whom, constraints |
| `SPEC.md` | Phase 1 | Features, acceptance criteria, permission matrix, pages |
| `ARCHITECTURE.md` | Phase 2 | Stack and versions, data model, entry points, services, env vars, threats |
| `DESIGN.md` | Phase 2 | Visual rules |
| `DECISIONS.md` | From Phase 2 | Why each significant choice was made |
| `TASKS.md` | From Phase 2 | The ordered work list |
| `PROGRESS.md` | Every session | Handoff note between sessions |
| `HANDOVER.md` | From Phase 3, finished in Phase 9 | How to own and run the product |

If a file is missing, copy it from `../templates/`. A file that still contains `TODO` is not finished.

Rules for the AI:

- Never put secrets, passwords or real customer data in these files.
- Update `TASKS.md` and `PROGRESS.md` at the end of every task and session.
- Change `SPEC.md` before changing scope in code; change `ARCHITECTURE.md` in the same pull request as the code that changes the architecture.
