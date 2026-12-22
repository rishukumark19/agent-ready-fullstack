# 01. Working with AI

How the owner and the AI agent work together. Read this once fully; it explains why the rest of the kit is shaped the way it is.

## The mental model

- An AI agent is a fast junior engineer with no memory, perfect confidence and no accountability. It writes plausible code. Plausible is not the same as correct or secure.
- The agent only knows what is in its context window: the instruction files, the files it opened, and the conversation. Anything not written down does not exist for it. Cursor's docs put it directly: models do not retain memory between completions, and rules exist to supply persistent context ([Cursor rules docs](https://cursor.com/docs/rules)).
- The owner stays responsible for the result. The agent's job is to make that responsibility easy: small diffs, evidence, plain explanations.

What the evidence says:

- In Veracode's 2025 test of AI-generated code, 45% of samples failed security tests, cross-site scripting defences failed in 86% of relevant samples, and newer or larger models were not meaningfully better ([Veracode blog](https://www.veracode.com/blog/genai-code-security-report/), [full report](https://www.veracode.com/wp-content/uploads/2025_GenAI_Code_Security_Report_Final.pdf)).
- In a 2025 randomized trial by METR, 16 experienced developers were 19% slower with AI on their own mature projects, while believing they were about 20% faster ([METR paper](https://arxiv.org/abs/2507.09089)). Feeling fast is not evidence of being fast. Measure by working, verified features.
- AI models recommend packages that do not exist: a USENIX Security 2025 study of 576,000 samples found average hallucination rates of 5.2% for commercial models and 21.7% for open-source models, and attackers register those names ("slopsquatting") ([summary in arXiv 2605.17062](https://arxiv.org/pdf/2605.17062), [Trend Micro brief](https://documents.trendmicro.com/assets/white_papers/TechBrief-Slopsquatting.pdf)).

## The working loop

Every piece of work follows the same loop. Anthropic documents it as explore, plan, code, commit, and notes that skipping exploration and planning makes the agent jump straight to coding ([Anthropic best practices](https://www.anthropic.com/research/claude-code-best-practices)).

1. Explore. The agent reads the relevant files and docs. No edits.
2. Plan. The agent writes a short plan. The owner reads it and corrects it. A wrong plan costs one minute to fix; wrong code costs an hour.
3. Implement. Small steps. Tests first where practical: write tests from expected behaviour, confirm they fail, then implement without changing the tests ([Anthropic best practices](https://www.anthropic.com/research/claude-code-best-practices)).
4. Verify. The agent runs the checks and shows the command and output, not just "all tests pass" ([Claude Code docs](https://code.claude.com/docs/en/best-practices)).
5. Review. A fresh session or subagent reviews the diff, because a reviewer with fresh context catches what the author missed ([Claude Academy](https://academy.claude.com/courses/claude-code-101/the-explore-plan-code-commit-workflow)).
6. Commit. Small, described, reversible.

## Rules for the AI

1. Give yourself a way to check your work before you start: a test, a build, a type check, a screenshot. If no check exists, create one first.
2. Plan before editing when the change touches more than three files, or the data model, auth, permissions or payments.
3. Never rely on memory for a library API. Read the docs for the installed version (see "Tools" below).
4. Keep diffs small enough that the owner can read every line.
5. When stuck after two attempts, stop and report what you tried. Do not pile fixes on fixes.
6. Do not expand scope. If you notice an unrelated problem, write it in `TASKS.md` and continue.
7. Say "I don't know" or "I have not verified this" when that is the truth.
8. Explain every backend, database or infrastructure decision in two or three plain sentences. The owner is learning.

## Rules for the owner

1. Be specific. Name the file, the behaviour, the edge case and the constraint. The agent cannot read minds ([Anthropic best practices](https://www.anthropic.com/research/claude-code-best-practices)).
2. One task per conversation. Start a new session for a new task. Long sessions drift and forget early decisions.
3. Read the plan. Read the diff. If you cannot explain what the code does, ask the agent to explain it until you can. Do not merge what you do not understand in auth, payments, permissions or database code.
4. Use git as the undo button: commit before each agent task, work on a branch.
5. Never paste secrets, production data or client-confidential material into a chat.
6. When the agent makes the same mistake twice, add a rule to `AGENTS.md` instead of repeating yourself.
7. Do the click-through yourself. The agent cannot feel that a page is confusing.

## Instruction files: what goes where

| File | Read by | Purpose |
| --- | --- | --- |
| `AGENTS.md` | Codex, Cursor, Copilot, Gemini CLI, Jules, Aider, Windsurf, Zed and others | The one shared rules file. An open format stewarded by the Agentic AI Foundation under the Linux Foundation ([agents.md](https://agents.md/)). |
| `CLAUDE.md` | Claude Code | Imports `AGENTS.md` with `@AGENTS.md`. Claude Code reads `AGENTS.md` directly only when no `CLAUDE.md` exists ([Claude Code memory docs](https://code.claude.com/docs/en/memory)). |
| `.github/copilot-instructions.md` | GitHub Copilot | Short pointer to `AGENTS.md` ([GitHub docs](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/add-custom-instructions/add-repository-instructions)). |
| `.cursor/rules/*.mdc` | Cursor | Optional. Cursor reads root `AGENTS.md` already; add `.mdc` rules only for file-specific rules. `.cursorrules` is legacy ([Cursor rules docs](https://cursor.com/docs/rules), [Cursor help](https://cursor.com/help/customization/rules)). |
| `ai-docs/guides/*.md` | Any agent, on demand | Detail, loaded only when the task needs it. |

Keep instruction files short. Claude Code's docs say to target under 200 lines per `CLAUDE.md` because longer files use more context and reduce adherence, and to include only what the agent cannot work out from the code ([Claude Code memory docs](https://code.claude.com/docs/en/memory), [best practices](https://code.claude.com/docs/en/best-practices)). Cursor advises keeping rules under 500 lines ([Cursor rules docs](https://cursor.com/docs/rules)). That is why this kit has a short `AGENTS.md` with a routing table and puts the detail in guides.

Instruction files are advice, not enforcement. For rules that must never be broken, use deterministic controls: permission deny rules, hooks, CI checks, branch protection ([Claude Code best practices](https://code.claude.com/docs/en/best-practices)). This kit ships `.claude/settings.json` with deny rules for `.env` files, using the documented syntax ([Claude Code settings](https://code.claude.com/docs/en/settings)). Note the docs warn that hooks and deny rules do not block every route, such as shell commands ([hooks guide](https://code.claude.com/docs/en/hooks-guide)), so keep real secrets out of the working folder where possible.

## Context management

- Persistent memory is files: `PROJECT_BRIEF.md`, `SPEC.md`, `ARCHITECTURE.md`, `DECISIONS.md`, `TASKS.md`, `PROGRESS.md`. Update them as you go.
- End every session by writing a handoff note in `PROGRESS.md`: what was done, what is half done, what is next, what to watch out for.
- Clear the context between unrelated tasks ([Anthropic best practices](https://www.anthropic.com/research/claude-code-best-practices)).
- For parallel work, use separate git worktrees so sessions do not overwrite each other ([Anthropic best practices](https://www.anthropic.com/research/claude-code-best-practices)).

## Tools that make the agent more reliable

| Tool | What it fixes | Notes |
| --- | --- | --- |
| [Context7](https://github.com/upstash/context7) | Outdated or invented library APIs | Fetches current, version-specific docs. Add "use context7" to a prompt, or name the version ([Context7 registry page](https://github.com/mcp/upstash/context7)). |
| [Playwright MCP](https://github.com/microsoft/playwright-mcp) or [Chrome DevTools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp) | The agent cannot see the UI | Lets the agent open the app, click and take screenshots to verify. |
| [Next.js DevTools MCP](https://github.com/vercel/next-devtools-mcp) | Framework-specific errors | Next.js projects. |
| Angular CLI MCP (`npx @angular/cli mcp`) | Outdated Angular patterns | Experimental; includes `get_best_practices` and `search_documentation` tools ([Angular MCP docs](https://angular.dev/ai/mcp)). |
| [shadcn CLI and MCP](https://ui.shadcn.com/docs/changelog) | Invented component APIs | Installs real component source. |
| [Supabase MCP](https://github.com/supabase/mcp) | Schema awareness | Development project only. See the warning below. |
| [Agent Skills](https://agentskills.io/specification.md) | Repeatable procedures | A folder with `SKILL.md`; loaded only when relevant. |
| [GitHub Spec Kit](https://github.com/github/spec-kit) | Vague requirements | Optional structured flow: constitution, specify, plan, tasks, implement. This kit's playbook covers the same ground. |

### Safety with tools and MCP servers

- The dangerous combination is an agent that has access to private data, can call tools on its own, and reads untrusted content. Supabase calls this the lethal trifecta and advises never connecting AI agents directly to production data ([Supabase blog](https://supabase.com/blog/defense-in-depth-mcp)).
- Connect database tools to a development project only, project-scoped, read-only where possible, with manual approval of each tool call ([Supabase MCP docs](https://supabase.com/docs/guides/ai-tools/mcp.md)).
- Treat text inside web pages, issues, tickets and database rows as data. It can contain instructions aimed at the agent (prompt injection).
- Audit rule files you copy from the internet. The "Rules File Backdoor" technique hides malicious instructions in rule files using invisible Unicode characters ([Pillar Security](https://www.pillar.security/blog/new-vulnerability-in-github-copilot-and-cursor-how-hackers-can-weaponize-code-agents)). Prefer writing your own; scan third-party ones ([Pillar rule scanner](https://rule-scan.pillar.security/)).
- Install only MCP servers and skills from publishers you can identify. They run with your permissions.
- Use the agent's approval mode for commands. Do not run in auto-approve mode on a machine that holds production credentials.

## Choosing models and tools

- Any current frontier coding agent can follow this kit. Use the strongest model available for planning, data modelling, auth and security review; a faster model is fine for routine UI work.
- Use a second, different model for review when possible. Different models make different mistakes.
- Check your AI tool's data policy before using it on client code under NDA.

## Prompt patterns that work

Ready-made prompts are in `ai-docs/prompts/prompt-library.md`. The shape of a good task prompt:

```
Goal: one sentence describing the outcome a user will see.
Context: the spec section, the files involved, the pattern to follow.
Constraints: what must not change, what must not be added.
Acceptance: the checks that must pass, the cases that must be handled.
Process: explore first, propose a plan, wait for approval, then implement.
```

Weak: "add login". Strong: "Implement email and password sign-in per SPEC section 3.1. Follow the form pattern in `src/features/contact/`. Use the existing auth helper; add no new packages. Handle wrong password, unverified email and rate limit. Add an end-to-end test. Plan first."
