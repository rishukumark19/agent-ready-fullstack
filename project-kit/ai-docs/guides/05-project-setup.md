# 05. Project setup

Phase 3 of the playbook. The goal is an empty application with every guard rail running and a live preview URL, before any feature exists.

## Rules for the AI

1. Scaffold with the official CLI of the chosen framework, using its current recommended options. Do not paste a boilerplate from memory.
2. Every quality check must be runnable with one command and must run in CI.
3. Environment variables are validated at build time. A missing variable fails the build, not a user request.
4. `.env.example` lists every variable name with a comment and no real values. Update it in the same commit that introduces a variable.
5. Create separate development and production projects for every backing service from the start.
6. Fill in the "Project commands" table in `AGENTS.md` when setup is complete.

## Setup sequence

1. Repository
   - Create a private repository. Default branch `main`.
   - Add `.gitignore` (framework default plus the additions in `templates/config/gitignore-additions.txt`), `.gitattributes`, `.editorconfig`.
   - First commit before any agent edits, so everything is reversible.
2. Runtime and package manager
   - Pin Node to an LTS line in `.nvmrc` and in `package.json` `engines`.
   - Set `packageManager` in `package.json` so everyone and CI use the same version.
   - Commit the lockfile. Always.
3. Scaffold the app with the official CLI.
4. TypeScript: strict mode on, plus `noUncheckedIndexedAccess`. No `allowJs` unless migrating.
5. Lint and format: the framework's recommended ESLint config with typescript-eslint, plus Prettier, or Biome for both. Next.js 16 removed `next lint`, so call the linter directly ([Next.js 16 upgrade guide](https://nextjs.org/docs/app/guides/upgrading/version-16)).
6. Git hooks: a pre-commit hook that runs lint and format on staged files ([husky](https://github.com/typicode/husky) with [lint-staged](https://github.com/lint-staged/lint-staged), or [lefthook](https://github.com/evilmartians/lefthook)). Optional commit message check with [commitlint](https://github.com/conventional-changelog/commitlint).
7. Environment validation: see below.
8. Tests: unit runner and Playwright, each with one passing example test.
9. CI: copy `templates/config/ci.yml`, resolve action versions to commit SHAs, make it green.
10. Repository security settings: enable secret scanning and push protection, Dependabot alerts and security updates, and branch protection on `main`. GitHub provides these free for public repositories, and push protection is not on by default ([GitHub repository best practices](https://docs.github.com/en/repositories/creating-and-managing-repositories/best-practices-for-repositories), [security settings](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-security-and-analysis-settings-for-your-repository)).
11. Services: create development and production projects (database, auth, email, payments in test mode). Put development keys in `.env.local`. Put production keys only in the host's environment settings.
12. Hosting: connect the repository, set environment variables per environment, confirm a pull request creates a preview deployment.
13. Documentation: `README.md` with what the project is, prerequisites, how to run, how to test, how to deploy.

## Standard scripts

Every project exposes the same script names so agents and CI never guess:

```json
{
  "scripts": {
    "dev": "…",
    "build": "…",
    "start": "…",
    "typecheck": "tsc --noEmit",
    "lint": "…",
    "format": "…",
    "test": "vitest run",
    "test:e2e": "playwright test",
    "check": "pnpm typecheck && pnpm lint && pnpm test && pnpm build"
  }
}
```

`pnpm check` is the one command the agent runs before saying a task is done.

## Environment variables

Rules:

- Two kinds only: server (secret) and public (shipped to the browser). In Next.js, only variables prefixed `NEXT_PUBLIC_` reach the client; everything else stays on the server ([Next.js data security guide](https://nextjs.org/docs/app/guides/data-security)). In Vite it is the `VITE_` prefix. In Angular, anything in `environment*.ts` is public.
- Public variables may hold: site URL, Supabase URL, Supabase publishable key, analytics id, payment provider public key id. Nothing else.
- Never commit `.env`, `.env.local` or any file with real values. Commit `.env.example`.
- Different values per environment. Production secrets exist only in the host's settings and the service dashboards.
- On Vercel, variable changes apply to new deployments only, so redeploy after changing one; mark secrets as sensitive so they are write-only after saving ([Vercel environment variables](https://vercel.com/docs/environment-variables), [sensitive variables](https://vercel.com/docs/environment-variables/sensitive-environment-variables)).
- Rotate a secret immediately if it was ever committed, pasted into a chat, logged or shared in a screenshot. Deleting the commit is not enough.

Validate at startup with a schema. [T3 Env](https://env.t3.gg/docs/introduction) does this and throws if server variables are accessed on the client ([t3-env repository](https://github.com/t3-oss/t3-env)):

```ts
// src/lib/env.ts
import { createEnv } from "@t3-oss/env-nextjs";
import { z } from "zod";

export const env = createEnv({
  server: {
    SUPABASE_SECRET_KEY: z.string().min(1),
    RESEND_API_KEY: z.string().min(1),
  },
  client: {
    NEXT_PUBLIC_SITE_URL: z.url(),
    NEXT_PUBLIC_SUPABASE_URL: z.url(),
    NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY: z.string().min(1),
  },
  runtimeEnv: {
    SUPABASE_SECRET_KEY: process.env.SUPABASE_SECRET_KEY,
    RESEND_API_KEY: process.env.RESEND_API_KEY,
    NEXT_PUBLIC_SITE_URL: process.env.NEXT_PUBLIC_SITE_URL,
    NEXT_PUBLIC_SUPABASE_URL: process.env.NEXT_PUBLIC_SUPABASE_URL,
    NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY: process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY,
  },
});
```

Import `env` everywhere instead of reading `process.env` directly. Check the T3 Env docs for the current API before copying this; treat it as the pattern, not the exact code.

## Dependency hygiene

npm is an active attack surface. In 2026 alone, malicious versions of axios were published on 31 March ([Microsoft advisory](https://www.microsoft.com/en-us/security/blog/2026/04/01/mitigating-the-axios-npm-supply-chain-compromise/)), and an August campaign compromised over 1,300 package versions ([Singapore CSA advisory](https://www.csa.gov.sg/alerts-and-advisories/advisories/ad-2026-009/)).

- Commit the lockfile; in CI install with the frozen lockfile (`pnpm install --frozen-lockfile` or `npm ci`).
- Keep pnpm's defaults: new versions wait one day before they can be installed, and dependency build scripts run only for packages you allow in `allowBuilds`. Do not use `dangerouslyAllowAllBuilds` ([pnpm supply-chain security](https://pnpm.io/supply-chain-security)).
- With npm, disable install scripts by default (`npm config set ignore-scripts true`) ([Microsoft advisory](https://www.microsoft.com/en-us/security/blog/2026/05/28/typosquatted-npm-packages-used-steal-cloud-ci-cd-secrets/)).
- Before adding a package the agent suggests: open its npm page and repository, check the name spelling, age, downloads, last release, license and open security advisories. A package that merely exists is not proof of safety, because attackers register names that AI models tend to invent ([Trend Micro](https://documents.trendmicro.com/assets/white_papers/TechBrief-Slopsquatting.pdf)).
- Fewer dependencies. If twenty lines of code replace a package, write the twenty lines.
- Automated update pull requests weekly (Dependabot or [Renovate](https://github.com/renovatebot/renovate)); security updates immediately.

## Windows notes

The owner develops on Windows.

- Add `.gitattributes` with `* text=auto eol=lf` so line endings do not create noisy diffs or break shell scripts.
- Keep project paths short and without spaces where possible; some tools still mishandle them. If the path has spaces, quote it in every command.
- Many tools assume a POSIX shell. If a script fails in PowerShell, run it in Git Bash or WSL rather than rewriting it.
- GitHub Spec Kit's default Windows scripts need PowerShell 7 or later ([spec-kit README](https://github.com/github/spec-kit)).
- File names are case-insensitive on Windows and case-sensitive on Linux hosts. An import with the wrong case works locally and fails in CI. Keep `forceConsistentCasingInFileNames` on.

## Setup is complete when

- [ ] `pnpm check` passes locally and in CI.
- [ ] A pull request shows green checks and a preview URL.
- [ ] `main` cannot be pushed to directly.
- [ ] `.env.example` is complete; no real secret is in git history.
- [ ] Development and production service projects are separate.
- [ ] `AGENTS.md` commands table and `README.md` are filled in.
