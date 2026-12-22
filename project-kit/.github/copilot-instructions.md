# Copilot instructions

The full rules for this repository are in `AGENTS.md` at the repository root. Read it before making changes and follow it exactly. Detailed guides are in `ai-docs/guides/`; `AGENTS.md` contains a routing table that says which guide applies to which task.

The rules that matter most:

- Secrets stay in server-only environment variables. Never in client code, public env vars, git or logs.
- Every server entry point authenticates, validates input with a schema, authorizes for the specific resource, then acts.
- Every client-reachable table has Row Level Security with per-operation policies.
- TypeScript strict, no `any`, no `@ts-ignore`.
- Schema changes only through committed migration files.
- Never edit tests or disable checks to get a green build.
- Do not add dependencies without approval. Confirm the package exists and check the docs for the installed version.
