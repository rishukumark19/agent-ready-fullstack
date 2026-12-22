# 04. Stack and architecture

How to choose the stack, which versions are current, and how to organise the code.

## Rules for the AI

1. Choose boring, popular, well-documented technology. Agents write better code for mainstream stacks, and the owner can find help.
2. Check versions today. The table below was verified on 22 December 2026 and will age. Before Phase 2 ends, confirm the current stable version of each major dependency on the npm registry or official docs and record it in `ARCHITECTURE.md`.
3. Use the framework's official CLI to scaffold. Read the current upgrade guide before writing code, because your training data is older than the framework.
4. One tool per job. Do not add a second state library, a second form library, a second date library or a second styling system.
5. Fewer services is better. Each service is an account, a bill, a key and a failure point.
6. Record every choice and its reason in `DECISIONS.md`.

## Version snapshot (verified 22 December 2026)

Source: `npm view <package> version` against the npm registry, plus the linked release notes.

| Technology | Current | What changed that AI often gets wrong |
| --- | --- | --- |
| Node.js | 26.x is Active LTS; 24.x and 22.x are Maintenance LTS ([Node.js release schedule](https://github.com/nodejs/Release)) | Use an LTS line; pin it in `.nvmrc` and `engines` |
| TypeScript | 7.1 ([TypeScript blog](https://devblogs.microsoft.com/typescript/)) | 7.0 is the native Go port; `strict` is on by default ([7.0 announcement](https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/)). Use the version your framework supports |
| Next.js | 16.5 ([npm](https://www.npmjs.com/package/next)) | `middleware` is deprecated in favour of `proxy`; `cookies()`, `headers()`, `params`, `searchParams` are async only; Turbopack is the default bundler; `next lint` was removed; Node 20.9 or later required ([Next.js 16 upgrade guide](https://nextjs.org/docs/app/guides/upgrading/version-16), [Next.js 16 blog](https://nextjs.org/blog/next-16)) |
| React | 19.3 ([npm](https://www.npmjs.com/package/react)) | Keep patched: a CVSS 10.0 remote code execution bug in React Server Components (CVE-2025-55182) was fixed in 19.0.1, 19.1.2 and 19.2.1 ([React advisory](https://react.dev/blog/2025/12/03/critical-security-vulnerability-in-react-server-components)) |
| Angular | 22.3; v22 released 3 June 2026, v21 is LTS ([Angular releases](https://angular.dev/reference/releases)) | Zoneless is the default from v21 ([zoneless guide](https://angular.dev/guide/zoneless)); Signal Forms and Angular Aria are stable in v22 ([v22 event page](https://angular.dev/events/v22)) |
| Tailwind CSS | 4.3 ([Tailwind blog](https://tailwindcss.com/blog/tailwindcss-v4-3)) | v4 targets modern browsers (Safari 16.4 and up) ([v4.1 notes](https://tailwindcss.com/blog/tailwindcss-v4-1)); configuration differs from v3, so follow the v4 docs |
| shadcn/ui CLI | 4.x ([npm](https://www.npmjs.com/package/shadcn)) | Base UI is the default primitive for new projects since July 2026; Radix is still supported ([shadcn changelog](https://ui.shadcn.com/docs/changelog)) |
| Supabase JS | `@supabase/supabase-js` 2.x, `@supabase/ssr` 0.12 ([npm](https://www.npmjs.com/package/@supabase/ssr)) | New key names: `sb_publishable_...` and `sb_secret_...`; legacy `anon` and `service_role` keys are being deprecated in early 2027 ([Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)) |
| Zod | 4.6 ([Zod docs](https://zod.dev/)) | `z.email()` style top-level formats; unified `error` parameter replaces older error options ([Zod 4 notes](https://zod.dev/v4)) |
| Drizzle ORM | 0.45 stable; 1.0 is in release candidate ([Drizzle releases](https://github.com/drizzle-team/drizzle-orm/releases)) | Check which line the docs page you read refers to |
| Prisma ORM | 7 stable; 8 in release candidate ([Prisma changelog](https://www.prisma.io/changelog.md)) | Since 7: Rust-free client, driver adapters required, config in `prisma.config.ts`, env vars not auto-loaded ([Prisma 7 notes](https://www.prisma.io/changelog/2025-11-19)) |
| Vitest | 5.1 ([Vitest blog](https://vitest.dev/blog/vitest-5-1)) | Browser mode is stable since 4.0 ([Vitest 4](https://vitest.dev/blog/vitest-4)) |
| Playwright | 1.66 ([npm](https://www.npmjs.com/package/@playwright/test)) | Use role-based locators and web-first assertions |
| pnpm | 12.x ([npm](https://www.npmjs.com/package/pnpm)) | New versions are delayed one day by default (`minimumReleaseAge`), dependency build scripts run only when allowed ([pnpm supply-chain page](https://pnpm.io/supply-chain-security)) |
| Motion | 15 ([npm](https://www.npmjs.com/package/motion)) | Package is `motion`, import from `motion/react`; the old name was Framer Motion ([Motion docs](https://motion.dev/docs/react)) |
| Better Auth | 1.7 ([npm](https://www.npmjs.com/package/better-auth)) | Auth.js (NextAuth) is now maintained by the Better Auth team, which recommends Better Auth for new projects ([announcement](https://better-auth.com/blog/authjs-joins-better-auth)) |

## Stack profiles

Pick one in Phase 2. The rules in this kit apply to all of them; guides mark stack-specific parts.

### Profile A (default): Next.js and Supabase

- Next.js App Router, TypeScript, Tailwind CSS, shadcn/ui.
- Supabase for Postgres, Auth and Storage. Row Level Security is the main authorization layer.
- Zod for validation. Server actions and route handlers for writes.
- Hosting: Vercel (Pro for commercial work) or Cloudflare Workers.
- Good for: SaaS dashboards, booking systems, marketplaces, client portals, content sites with accounts.

### Profile B: Angular and Supabase

- Angular with standalone components and signals, optional SSR.
- Supabase accessed from the browser with the publishable key; RLS does the authorization.
- Anything that needs a secret (payments, email, admin actions) goes into Supabase Edge Functions or a small API.
- Good for: the owner's strongest framework; admin panels and apps behind login.
- See `21-angular-profile.md`.

### Profile C: content site

- Astro or statically rendered Next.js, Markdown or a headless CMS, one server endpoint for forms.
- Good for: marketing sites, portfolios, real-estate listings, blogs. Do not build a SaaS stack for a brochure site.

### Profile D: separate API

- A TypeScript API (NestJS or Hono) with Postgres and an ORM, plus any frontend.
- Good for: several clients (web and mobile), heavy business logic, long-running jobs. More to operate; choose it only when A or B clearly does not fit.

## Key decisions and defaults

| Decision | Default | Choose differently when |
| --- | --- | --- |
| Database | Postgres | Almost never. Relational data with constraints suits nearly every web app |
| Data access | Supabase client with the user's session, so RLS applies | You need complex queries or transactions on the server: add an ORM for server-only code |
| Auth | The platform's auth (Supabase Auth) | You are not on Supabase: Better Auth, Clerk or another maintained provider. Never hand-rolled |
| Validation | Zod schemas shared by client and server | Team already uses another Standard Schema library |
| Styling | Tailwind with design tokens | Angular Material or PrimeNG project: use its theming |
| Components | shadcn/ui (source lives in the repo) | A full design system is mandated |
| Server state (React) | Server components first; TanStack Query for interactive client data | Simple pages: no client cache needed |
| Client state | URL and component state first; a small store only when needed | Complex cross-page client state |
| Forms | React Hook Form with the Zod resolver, or Angular Signal Forms | Trivial forms: native form with a server action |
| Package manager | pnpm | The host or team requires npm |
| Lint and format | ESLint with typescript-eslint and Prettier, or Biome | Follow what the framework CLI sets up |
| Tests | Vitest and Playwright | Angular CLI default runner is fine |

Important: when server code connects to Postgres directly through an ORM, it usually connects as a privileged role and RLS does not protect you. In that case every query must filter by the authenticated user in a server-only data access layer. Next.js recommends exactly this pattern: a Data Access Layer that runs only on the server, performs the authorization checks and returns minimal data ([Next.js data security guide](https://nextjs.org/docs/app/guides/data-security)). Decide in Phase 2 which model each table uses and write it in `ARCHITECTURE.md`.

## Folder structure (Profile A)

Feature-based, following the idea behind [bulletproof-react](https://github.com/alan2207/bulletproof-react): code that changes together lives together.

```
src/
  app/                 routes only: page, layout, loading, error, not-found, route handlers
  features/
    bookings/
      components/      UI for this feature
      actions.ts       server actions (auth, validate, authorize, act)
      queries.ts       server-only reads
      schema.ts        Zod schemas and inferred types
      bookings.test.ts
  components/
    ui/                shared primitives (shadcn)
    layout/            header, footer, navigation
  lib/
    env.ts             validated environment variables
    supabase/          browser client, server client
    auth.ts            requireUser, role helpers
    errors.ts          error types and result helpers
    logger.ts
  styles/
supabase/
  migrations/          SQL migrations, committed
  seed.sql             local development data
tests/
  e2e/                 Playwright
ai-docs/               this kit
```

Rules:

- `app/` contains routing and composition only. Logic lives in `features/` and `lib/`.
- A feature may import from `lib/` and `components/`, not from another feature's internals. Share through `lib/` or a public `index.ts`.
- Server-only modules import `server-only` so a mistaken client import fails the build ([Next.js data security guide](https://nextjs.org/docs/app/guides/data-security)).
- No `utils.ts` dumping ground. Name files after what they do.

## Architecture principles

- Server by default. Fetch data and enforce rules on the server; send the client only what it needs to render.
- The database enforces truth: constraints, foreign keys, unique indexes, RLS. Application code can have bugs; constraints do not forget.
- Stateless app servers. State lives in the database, object storage or a cache. This is what lets serverless hosting scale and recover ([Twelve-Factor App](https://12factor.net/)).
- Configuration in environment variables, never in code ([Twelve-Factor App](https://12factor.net/)).
- Development, preview and production as similar as possible, with separate data and keys.
- Slow or unreliable work (email, webhooks to others, image processing, AI calls) goes to background jobs, not the request path.
- Design for deletion: every feature should be removable without archaeology.

## Reference repositories

Real codebases worth reading before designing your own. Full list in `24-resource-library.md`.

- [alan2207/bulletproof-react](https://github.com/alan2207/bulletproof-react): React project structure.
- [vercel/next-forge](https://github.com/vercel/next-forge): production-grade Next.js monorepo template.
- [nextjs/saas-starter](https://github.com/nextjs/saas-starter): Next.js, Postgres, Stripe, shadcn/ui.
- [ixartz/Next-js-Boilerplate](https://github.com/ixartz/Next-js-Boilerplate): tooling setup reference.
- [goldbergyoni/nodebestpractices](https://github.com/goldbergyoni/nodebestpractices): Node.js backend practices.
