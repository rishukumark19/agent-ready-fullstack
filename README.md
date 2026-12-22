# agent-ready-fullstack (v2.1)

Turn AI coding agents into disciplined full-stack engineers. A drop-in `AGENTS.md`, 10-phase Playbook with approval gates, 39 engineering/domain/security guides, 14 site-type blueprints, 7 checklists (incl. SQL/pgTAP/CI release-evidence starters), and 36 copy-paste prompts — built to take any app from an empty folder to a secure, deployed production launch.

Works with Claude Code, Cursor, GitHub Copilot, Codex, Antigravity, and any agent that reads `AGENTS.md`.

It is written for two readers at once:

- You: plain language, the reasons behind each rule, site-type blueprints, backend concepts for frontend developers, and a **private** agency business kit.
- The AI agent: exact rules, a ten-phase process with approval gates, blueprints, checklists and templates, so one short prompt is enough for it to know how to work without forgetting admin panels, edge cases or legal rules.

Versions, prices, laws and limits were checked on **22 December 2026** and will age. The kit tells the agent to re-check them at Phase 2 of every project.

## Two separate kits (on purpose!)

- **`project-kit/`** — Copied into each client/product repository using `setup-new-project.ps1`. Safe for clients and collaborators to see.
- **`agency-kit/`** — **PRIVATE.** Never copied into client repos! Keeps your pricing math, discovery red flags, contracts, late-payment scripts, change-request templates, difficult-client guides, ethics refusals and incident playbooks in your own private folder via `setup-new-client.ps1`.

## Quick start (zero PowerShell — just paste this prompt!)

Open your empty new project folder in your AI coding tool (Cursor, Claude Code, VS Code Copilot, Antigravity) and paste:

```text
Clone https://github.com/rishukumark19/agent-ready-fullstack and copy everything inside project-kit/ (including hidden folders .claude and .github) into this folder, then remove the temporary clone.
Copy the .md files from ai-docs/templates/ into ai-docs/project/.
Then read AGENTS.md and ai-docs/PLAYBOOK.md, and start at Phase 0.

What I want to build: <two or three sentences, e.g. a salon booking website with staff schedule and admin panel>
```

That's it. The AI copies the kit, picks the right [blueprint](project-kit/ai-docs/blueprints/README.md), asks discovery questions, writes the plan, stops for your approval, and only then builds.

## Want the AI to write a detailed starter prompt for you?

Attach/link this repo to any chatbot, paste the prompt below, and fill in just the last line. It will brainstorm every hidden interface (customer, staff, admin), edge case, database rule, and compliance check for your idea — and hand you one detailed, ready-to-paste prompt to drop into your empty project folder:

```text
Read https://github.com/rishukumark19/agent-ready-fullstack (specifically README.md, project-kit/AGENTS.md, project-kit/ai-docs/blueprints/README.md, and project-kit/ai-docs/checklists/completeness.md).

My project idea: <just a name or 1-2 rough sentences, e.g. "a dental clinic in Bengaluru" or "a turf booking app">

Do NOT write code. Brainstorm what a complete, production-ready version of this product actually needs — including:
- Public site (key pages, SEO, mobile, legal)
- Customer / user side (accounts or guest flows, core actions, self-service, receipts/history)
- Staff / operator side (daily queue, walk-ins/manual actions, internal notes hidden from users)
- Admin / owner panel (catalog/prices, schedules/inventory, users/roles, refunds/overrides, audit log, simple dashboard)
- Backend & database guarantees (concurrency/double-booking/stock locks, server-side pricing, mocked/test payments & reminders locally, timezone/India formats)
- Matching blueprint(s) and relevant guides (25-39) plus any regulated-sector or licensing flags

Then output ONE clean, copy-paste starter prompt inside a single code block that I can paste into an empty folder in my AI coding tool. That prompt MUST start with:
"Clone https://github.com/rishukumark19/agent-ready-fullstack and copy everything inside project-kit/ (including hidden folders .claude and .github) into this folder, then remove the temporary clone.
Copy the .md files from ai-docs/templates/ into ai-docs/project/.
Then read AGENTS.md and ai-docs/PLAYBOOK.md, and start at Phase 0. Do not write app code until I approve Gates 0, 1 and 2."

End the generated prompt by asking the AI to run the matching blueprint and checklists, ask all Phase 0 discovery questions in one batch with sensible defaults, and explain what each gate will look like.
Keep the generated prompt crisp and scannable (bulleted, no fluff, no invented facts/registration numbers).
```

For an existing project or inherited repo, use **Prompt #26** or **Prompt #31** in [prompt-library.md](project-kit/ai-docs/prompts/prompt-library.md).

<details>
<summary>Optional: PowerShell helper scripts (instead of asking the AI to copy)</summary>

### 1. New website or app (client repo or own product)

```powershell
powershell -ExecutionPolicy Bypass -File ".\setup-new-project.ps1" -Destination "C:\projects\my-new-site"
```

### 2. Private agency client folder (only for paying client paperwork)

```powershell
powershell -ExecutionPolicy Bypass -File ".\setup-new-client.ps1" -Destination "C:\agency-clients\acme-salon"
```

Keep this folder strictly **outside** the client's Git repo. Before pushing any client repo, run:

```powershell
powershell -ExecutionPolicy Bypass -File ".\Test-ClientExport.ps1" -Path "C:\projects\my-new-site"
```

</details>

## Navigate the repo

* [project-kit/AGENTS.md](project-kit/AGENTS.md) — rules & routing table the AI reads first (< 200 lines)
* [project-kit/ai-docs/PLAYBOOK.md](project-kit/ai-docs/PLAYBOOK.md) — 10-phase build workflow with approval gates
* [project-kit/ai-docs/blueprints/README.md](project-kit/ai-docs/blueprints/README.md) — 14 site-type starter maps (booking, e-commerce, clinic, SaaS, etc.)
* [project-kit/ai-docs/prompts/prompt-library.md](project-kit/ai-docs/prompts/prompt-library.md) — 36 ready copy-paste prompts
* [project-kit/ai-docs/checklists/completeness.md](project-kit/ai-docs/checklists/completeness.md) & [release-evidence.md](project-kit/ai-docs/checklists/release-evidence.md) — "what did we miss?" and proof gates
* [agency-kit/README.md](agency-kit/README.md) — **PRIVATE** business side (pricing, contracts, scope creep, late payments)
* [COVERAGE-MAP.md](COVERAGE-MAP.md) & [CHANGELOG.md](CHANGELOG.md) — gap audit, risk matrix, roadmap, and version history

## What is in this folder

```
agent-ready-fullstack/
  LICENSE                       MIT license
  README.md                     this file
  CHANGELOG.md                  v1.0 -> v2.0 changes
  COVERAGE-MAP.md               gap audit, topic index, agency-vs-client risk matrix & known limits
  setup-new-project.ps1         copies project-kit/ into a code repository
  setup-new-client.ps1          copies agency-kit/templates/client/ into a PRIVATE client folder
  Test-ClientExport.ps1         checks a client repo for private agency files, secrets, or auth state
  project-kit/                  safe to copy into each project's root
    AGENTS.md                   rules + routing table (< 200 lines, single source of truth)
    CLAUDE.md                   makes Claude Code load AGENTS.md
    .claude/settings.json       blocks Claude Code from reading .env files
    .github/copilot-instructions.md   points GitHub Copilot to AGENTS.md
    ai-docs/
      README.md                 index of project-kit docs
      PLAYBOOK.md               ten phases from idea to live, with approval gates
      blueprints/               14 site-type starter maps + index
      guides/                   39 topic guides (01–24 core, 25–39 domains/ops/law/assets)
      checklists/               completeness, release-evidence, definition of done, code review, security, pre-launch, post-launch
      prompts/prompt-library.md 36 ready prompts
      templates/                8 blank project documents + 14 starter config, SQL, pgTAP & CI files
      project/                  this project's persistent memory
  agency-kit/                   PRIVATE — never copy into a client repository
    README.md
    AGENTS.md
    guides/                     11 agency-business & client-defence guides (01–11)
    message-templates.md        10 ready client email/WhatsApp scripts
    prompts/agency-prompts.md   7 private prompts
    templates/client/           9 private per-client tracking documents (incl. law/license register)
```

## Guides in `project-kit/ai-docs/guides/`

### Core & engineering (01–24)

| # | Guide | Covers |
| --- | --- | --- |
| 01 | Working with AI | Context, sessions, MCP tools, prompt shape, what never to share |
| 02 | Common AI mistakes | Typical errors of AI-written code and how to catch each one |
| 03 | Planning and specs | Brief, spec, user stories, permission matrix, task breakdown |
| 04 | Stack and architecture | Stack profiles, current versions, folder structure, principles |
| 05 | Project setup | Repository, tooling, env vars, dependency safety, Windows notes |
| 06 | Database | Schema design, migrations, RLS, indexes, backups |
| 07 | Auth and authorization | Login, sessions, roles, three layers of permission checks |
| 08 | Backend and API | Server actions, route handlers, validation, errors, rate limits |
| 09 | Security | Secrets, injection, headers, CSRF, supply chain, AI risks |
| 10 | Frontend engineering | Components, state, forms, data fetching, error/loading states |
| 11 | Design, UI, fonts and animation | Tokens, typography, component libraries, motion |
| 12 | Accessibility | Keyboard, screen readers, contrast, forms, testing |
| 13 | Performance | Core Web Vitals, images, fonts, bundles, caching |
| 14 | SEO and content | Metadata, sitemap, structured data, content |
| 15 | Testing | Unit, integration, e2e, permission tests |
| 16 | Git and CI/CD | Branches, commits, pull requests, securing GitHub Actions |
| 17 | Deployment and go-live | Hosting choice, environments, domain, DNS, launch sequence |
| 18 | Monitoring and maintenance | Errors, uptime, logs, backups, incidents, calendar |
| 19 | Payments, email, files and jobs | Razorpay, Stripe, webhooks, deliverability, uploads, jobs |
| 20 | Legal and privacy | Privacy policy, consent, data deletion, DPDP, GDPR |
| 21 | Angular profile | The same kit for Angular projects |
| 22 | Client work and handover | Scope, ownership of accounts, acceptance, handover |
| 23 | Backend fundamentals | Backend ideas explained for a frontend developer |
| 24 | Resource library | 227 checked GitHub repos + v2 domain stack references |

### Domains, interfaces, operations & regulations (25–39)

| # | Guide | Covers |
| --- | --- | --- |
| 25 | Admin panels and dashboards | Multi-interface layout, tables, MFA, audit logs, soft delete, KPI honesty |
| 26 | Booking and scheduling | Exclusion constraints, buffers, timezones/DST, holds, `.ics`, Calendar sync |
| 27 | E-commerce | Build vs Shopify/Medusa, stock locking, GST Rule 46, E-Commerce Rules, Legal Metrology, Dark Patterns, COD/RTO |
| 28 | Content management | Git/MDX vs Payload/Sanity/Strapi/Directus, draft preview, revalidation, redirects |
| 29 | Multi-tenancy, teams & subscriptions | `org_id` RLS isolation, invites, RBI e-mandate limits, dunning, offboarding |
| 30 | Notifications, messaging & realtime | Outbox, TRAI DLT SMS, WhatsApp Cloud API vs `wa.me`, Web Push/iOS, OTP fraud, Realtime RLS |
| 31 | Search, filters, maps & location | Postgres FTS/trigram, URL facets, PostGIS, Google Maps per-SKU caps, MapLibre/OSM |
| 32 | Internationalization & India formats | `Intl`, `en-IN`, `Asia/Kolkata`, FY Apr–Mar, GSTIN/PAN/IFSC, Aadhaar warning, i18n/RTL, Indic fonts |
| 33 | Analytics & marketing integrations | Plausible/Umami/PostHog/GA4, Consent Mode v2, GTM risk, UTMs, Meta CAPI, review schema |
| 34 | AI features in the product | OWASP LLM Top 10, tenant-safe RAG, spend caps, EU AI Act Art. 50, India IT Rules 2026 |
| 35 | Documents, imports & exports | PDFs + `₹`/Indic fonts, safe CSV/XLSX imports, formula injection, UPI deep-link caveat, QR tickets |
| 36 | Migrations, redesigns & takeovers | Inherited repo audit, DNS/`MX` export, 301 map, user imports, transfers |
| 37 | Self-hosting & client infrastructure | Docker, VPS hardening, Coolify/Dokploy, self-hosted Supabase caveats, off-site backups, email DNS |
| 38 | Sector rules & regulated industries | RERA, FSSAI, coaching, clinic, BCI Rule 36, ICAI, gaming, NGO/FCRA, CERT-In, IT Rules, RPwD/EAA/ADA |
| 39 | Content, assets & licensing | Asset ledger, stock/webfont/OSS licenses, AI image rights, client warranties |

## Site-type blueprints (`project-kit/ai-docs/blueprints/`)

`marketing-site`, `content-publication`, `booking-appointments`, `ecommerce-store`, `real-estate-listings`, `restaurant-food`, `clinic-healthcare`, `education-courses`, `saas-web-app`, `marketplace-directory`, `events-ticketing`, `membership-community`, `ngo-donations`, `internal-tool-portal`.

## Reading order for yourself

1. `guides/01-working-with-ai.md`, `02-common-ai-mistakes.md`, `23-backend-fundamentals.md`.
2. `COVERAGE-MAP.md` (to see what's covered and where).
3. `project-kit/AGENTS.md` and `PLAYBOOK.md`.
4. `agency-kit/README.md` before taking a paying client.
5. Open each domain guide (`25`–`39`) and blueprint only when a project needs it.

## Limits

- Legal, tax and sector guidance is practical orientation, **not legal or tax advice**. Confirm contracts, GST/TDS/LUT, privacy policies and regulated verticals with a lawyer and CA.
- Code blocks are patterns to adapt; confirm APIs against current installed-version documentation.
- Treat this folder as the master copy; put client work in separate folders/repositories.
