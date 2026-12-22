<p align="center">
  <img src="assets/banner.svg" alt="agent-ready-fullstack banner" width="100%" />
</p>

<p align="center">
  <strong>Everything AI coding agents need to build complete, production-ready apps.</strong><br/>
  From discovery, specs, UI &amp; admin panels to database, payments, security, tests, CI/CD, launch &amp; handover — works with Claude Code, Cursor, Copilot, Codex &amp; Antigravity.
</p>

<p align="center">
  <a href="https://github.com/rishukumark19/agent-ready-fullstack/releases/tag/v2.1.0"><img src="https://img.shields.io/badge/release-v2.1.0-10B981?style=flat-square" alt="Release v2.1.0" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-6366F1?style=flat-square" alt="MIT License" /></a>
  <img src="https://img.shields.io/badge/AGENTS.md-162_lines-0EA5E9?style=flat-square" alt="AGENTS.md 162 lines" />
  <img src="https://img.shields.io/badge/guides-39-334155?style=flat-square" alt="39 Guides" />
  <img src="https://img.shields.io/badge/blueprints-14-334155?style=flat-square" alt="14 Blueprints" />
  <img src="https://img.shields.io/badge/prompts-36-F59E0B?style=flat-square" alt="36 Prompts" />
  <a href="https://github.com/rishukumark19/agent-ready-fullstack/stargazers"><img src="https://img.shields.io/github/stars/rishukumark19/agent-ready-fullstack?style=flat-square&color=EAB308" alt="GitHub Stars" /></a>
</p>

<p align="center">
  <a href="#quick-start-1-paste">Quick Start</a> ·
  <a href="#let-the-ai-write-your-prompt">Prompt Generator</a> ·
  <a href="#how-it-works">How It Works</a> ·
  <a href="#site-type-blueprints">Blueprints</a> ·
  <a href="#all-39-guides">Guides</a> ·
  <a href="#optional-agency-kit">Agency Kit</a>
</p>

---

## What changes when you drop this in?

| Without a kit | With `agent-ready-fullstack` |
| --- | --- |
| AI jumps straight into code and guesses your schema | Stops at **Gates 0, 1 & 2** until Brief, Spec, Roles & Architecture are approved |
| Forgets admin panel, staff view, holidays, audit logs | Picks a **site-type blueprint** covering public, customer, staff & admin sides |
| Skips RLS, trusts client prices, ships demo auth | Enforces **server + DB rules**, composite FKs, webhook idempotency & pgTAP tests |
| Loses context between chats | Persists memory in `ai-docs/project/` (`PROGRESS.md`, `TASKS.md`, `DECISIONS.md`) |

<table>
  <tr>
    <td align="center" width="16%"><strong>39</strong><br/><sub>Topic Guides</sub></td>
    <td align="center" width="16%"><strong>14</strong><br/><sub>Site Blueprints</sub></td>
    <td align="center" width="16%"><strong>7</strong><br/><sub>Checklists</sub></td>
    <td align="center" width="18%"><strong>14</strong><br/><sub>SQL / CI Starters</sub></td>
    <td align="center" width="16%"><strong>36</strong><br/><sub>Ready Prompts</sub></td>
    <td align="center" width="18%"><strong>11</strong><br/><sub>Agency Guides</sub></td>
  </tr>
</table>

---

## Quick Start (1 paste)

Open an **empty folder** in Cursor, Claude Code, VS Code Copilot, Codex, or Antigravity and paste:

```text
Clone https://github.com/rishukumark19/agent-ready-fullstack and copy everything inside project-kit/ (including hidden folders .claude and .github) into this folder, then remove the temporary clone.
Copy the .md files from ai-docs/templates/ into ai-docs/project/.
Then read AGENTS.md and ai-docs/PLAYBOOK.md, and start at Phase 0.

What I want to build: <two or three sentences, e.g. a salon booking website with staff schedule and admin panel>
```

> **That's it.** The AI installs the rules, picks the matching [blueprint](project-kit/ai-docs/blueprints/README.md), asks all discovery questions in one batch, writes the plan, waits for your green light, and only then writes code.
>
> Working on an **existing or inherited repo**? Use **Prompt #26** or **#31** in [prompt-library.md](project-kit/ai-docs/prompts/prompt-library.md).

---

## Let the AI write your prompt

Only have a rough idea? Attach/link this repo to **any chatbot**, fill in the one line below, and it will brainstorm every hidden interface (customer, staff, admin), DB constraint, edge case, and compliance check — returning **one ready-to-paste Phase 0 prompt**:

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

End the generated prompt by asking the AI to run the matching blueprint and checklists, ask Phase 0 discovery questions in short readable rounds (8–10 max per round, blank line between each, sensible defaults), and explain what each gate will look like.
Keep the generated prompt crisp and scannable (bulleted, no fluff, no invented facts/registration numbers).
```

---

## How It Works

```mermaid
flowchart LR
  P0["Phase 0: Discovery"] --> G0{"Gate 0: Approve Brief"}
  G0 --> P1["Phase 1: Spec & RBAC"]
  P1 --> G1{"Gate 1: Approve Scope"}
  G1 --> P2["Phase 2: Architecture & SQL"]
  P2 --> G2{"Gate 2: Approve Plan"}
  G2 --> P3["Phases 3-4: Setup, Auth & RLS"]
  P3 --> P5["Phase 5: Vertical Feature Slices"]
  P5 --> P6["Phases 6-7: Hardening & Proof"]
  P6 --> P8["Phases 8-9: Launch & Handover"]
```

Why `AGENTS.md` stays **162 lines** (`< 200`): AI agents follow fewer rules when handed everything at once. Every session reads the short rulebook + your project's memory, and loads **only the guides needed for the current task** through the routing table.

| Key File | Role |
| --- | --- |
| [project-kit/AGENTS.md](project-kit/AGENTS.md) | Non-negotiable security, data, code, process rules & guide router |
| [PLAYBOOK.md](project-kit/ai-docs/PLAYBOOK.md) | 10-phase workflow with hard approval gates |
| [completeness.md](project-kit/ai-docs/checklists/completeness.md) | "What did we miss?" gate (interfaces, edge cases, laws, ops) |
| [release-evidence.md](project-kit/ai-docs/checklists/release-evidence.md) | 10 proof-based release tests + end-to-end launch rehearsal |
| [prompt-library.md](project-kit/ai-docs/prompts/prompt-library.md) | 36 copy-paste prompts for every build stage |
| [templates/config/](project-kit/ai-docs/templates/config/) | Tested SQL starters (`tenant-contract.sql`, `billing-inbox-outbox.sql`, `rls-policies.sql`), pgTAP, hardened GitHub Actions & security headers |
| [COVERAGE-MAP.md](COVERAGE-MAP.md) · [CHANGELOG.md](CHANGELOG.md) | Gap audit, risk matrix, v2.2/v3.0 roadmap & release history |

### Switching Between AI Tools (Built-In Sync)

Use Antigravity, Codex, OpenCode, Claude Code, Cursor, and Copilot on the **same repo** without losing context — memory lives in `ai-docs/project/` (`PROGRESS.md`, `TASKS.md`, `DECISIONS.md`), not in chat history:

1. **Before switching tools:** run **Prompt #25** (*End of session handoff*) in [prompt-library.md](project-kit/ai-docs/prompts/prompt-library.md) — updates `PROGRESS.md` & `TASKS.md` and commits on your branch.
2. **In the next tool:** run **Prompt #2** (*Continue where the last session stopped*) — reads project state and picks up right where you left off.
3. **Rule:** Never let two tools edit the same folder at the same time (or use separate Git branches/worktrees). Push your task branch to GitHub to back up or switch machines.

---

## Site-Type Blueprints

Pick one (or combine two) in Phase 0 so you never forget an admin screen, table, or edge case:

| Blueprint | Covers | Blueprint | Covers |
| --- | --- | --- | --- |
| [marketing-site](project-kit/ai-docs/blueprints/marketing-site.md) | Brochures, agencies, lead-gen | [education-courses](project-kit/ai-docs/blueprints/education-courses.md) | Courses, cohorts, certificates |
| [content-publication](project-kit/ai-docs/blueprints/content-publication.md) | Blogs, news, docs, CMS | [saas-web-app](project-kit/ai-docs/blueprints/saas-web-app.md) | Multi-tenant B2B/B2C SaaS |
| [booking-appointments](project-kit/ai-docs/blueprints/booking-appointments.md) | Salons, studios, turfs, consultants | [marketplace-directory](project-kit/ai-docs/blueprints/marketplace-directory.md) | Vendors, listings, reviews |
| [ecommerce-store](project-kit/ai-docs/blueprints/ecommerce-store.md) | D2C stores, stock, GST, COD | [events-ticketing](project-kit/ai-docs/blueprints/events-ticketing.md) | Tiers, QR check-in, rush holds |
| [real-estate-listings](project-kit/ai-docs/blueprints/real-estate-listings.md) | Projects, maps, RERA, leads | [membership-community](project-kit/ai-docs/blueprints/membership-community.md) | Gated content, renewals |
| [restaurant-food](project-kit/ai-docs/blueprints/restaurant-food.md) | Digital menu, orders, FSSAI | [ngo-donations](project-kit/ai-docs/blueprints/ngo-donations.md) | Campaigns, 80G, FCRA guard |
| [clinic-healthcare](project-kit/ai-docs/blueprints/clinic-healthcare.md) | Doctors, private PDFs, intake | [internal-tool-portal](project-kit/ai-docs/blueprints/internal-tool-portal.md) | CRMs, approvals, ops portals |

---

## All 39 Guides

<details>
<summary><strong>Core Engineering & AI Workflow (Guides 01–24)</strong> — click to expand</summary>

| # | Guide | Covers |
| --- | --- | --- |
| 01 | [Working with AI](project-kit/ai-docs/guides/01-working-with-ai.md) | Context, sessions, MCP tools, prompt shape, what never to share |
| 02 | [Common AI mistakes](project-kit/ai-docs/guides/02-common-ai-mistakes.md) | Typical errors of AI-written code and how to catch each one |
| 03 | [Planning and specs](project-kit/ai-docs/guides/03-planning-and-specs.md) | Brief, spec, user stories, permission matrix, task breakdown |
| 04 | [Stack and architecture](project-kit/ai-docs/guides/04-stack-and-architecture.md) | Stack profiles, versions, folder structure, principles |
| 05 | [Project setup](project-kit/ai-docs/guides/05-project-setup.md) | Repository, tooling, env vars, dependency safety, Windows notes |
| 06 | [Database](project-kit/ai-docs/guides/06-database.md) | Schema design, migrations, RLS, indexes, backups |
| 07 | [Auth and authorization](project-kit/ai-docs/guides/07-auth-and-authorization.md) | Login, sessions, roles, three layers of permission checks |
| 08 | [Backend and API](project-kit/ai-docs/guides/08-backend-and-api.md) | Server actions, route handlers, validation, errors, rate limits |
| 09 | [Security](project-kit/ai-docs/guides/09-security.md) | Secrets, injection, headers, CSRF, supply chain, AI risks |
| 10 | [Frontend engineering](project-kit/ai-docs/guides/10-frontend-engineering.md) | Components, state, forms, data fetching, error/loading states |
| 11 | [Design, UI, fonts and animation](project-kit/ai-docs/guides/11-design-ui-fonts-animation.md) | Tokens, typography, component libraries, motion |
| 12 | [Accessibility](project-kit/ai-docs/guides/12-accessibility.md) | Keyboard, screen readers, contrast, forms, testing |
| 13 | [Performance](project-kit/ai-docs/guides/13-performance.md) | Core Web Vitals, images, fonts, bundles, caching |
| 14 | [SEO and content](project-kit/ai-docs/guides/14-seo-and-content.md) | Metadata, sitemap, structured data, content |
| 15 | [Testing](project-kit/ai-docs/guides/15-testing.md) | Unit, integration, e2e, permission tests |
| 16 | [Git and CI/CD](project-kit/ai-docs/guides/16-git-and-ci-cd.md) | Branches, commits, pull requests, securing GitHub Actions |
| 17 | [Deployment and go-live](project-kit/ai-docs/guides/17-deployment-and-go-live.md) | Hosting choice, environments, domain, DNS, launch sequence |
| 18 | [Monitoring and maintenance](project-kit/ai-docs/guides/18-monitoring-and-maintenance.md) | Errors, uptime, logs, backups, incidents, calendar |
| 19 | [Payments, email, files and jobs](project-kit/ai-docs/guides/19-payments-email-files-jobs.md) | Razorpay, Stripe, webhooks, deliverability, uploads, jobs |
| 20 | [Legal and privacy](project-kit/ai-docs/guides/20-legal-and-privacy.md) | Privacy policy, consent, data deletion, DPDP (phased 2025 Rules), GDPR |
| 21 | [Angular profile](project-kit/ai-docs/guides/21-angular-profile.md) | The same kit adapted for Angular projects |
| 22 | [Client work and handover](project-kit/ai-docs/guides/22-client-work-and-handover.md) | Scope, account ownership, acceptance, handover |
| 23 | [Backend fundamentals](project-kit/ai-docs/guides/23-backend-fundamentals.md) | Backend ideas explained for frontend developers |
| 24 | [Resource library](project-kit/ai-docs/guides/24-resource-library.md) | 227 checked GitHub repos + 2026 domain license/status flags |

</details>

<details>
<summary><strong>Domains, Interfaces, Ops &amp; Regulations (Guides 25–39)</strong> — click to expand</summary>

| # | Guide | Covers |
| --- | --- | --- |
| 25 | [Admin panels and dashboards](project-kit/ai-docs/guides/25-admin-panels-and-dashboards.md) | Multi-interface layout, tables, MFA, audit logs, soft delete, KPI honesty |
| 26 | [Booking and scheduling](project-kit/ai-docs/guides/26-booking-and-scheduling.md) | Exclusion constraints, buffers, timezones/DST, holds, `.ics`, `cal.diy` warning |
| 27 | [E-commerce](project-kit/ai-docs/guides/27-ecommerce.md) | Build vs Shopify/Medusa, stock locks, GST Rule 46, IRP 30-day, Dark Patterns, COD |
| 28 | [Content management](project-kit/ai-docs/guides/28-content-management.md) | Git/MDX vs Payload/Sanity/Strapi/Directus, draft preview, revalidation, redirects |
| 29 | [Multi-tenancy, teams & subscriptions](project-kit/ai-docs/guides/29-multi-tenancy-teams-and-subscriptions.md) | `org_id` RLS isolation, invites, RBI e-mandate limits, dunning, offboarding |
| 30 | [Notifications, messaging & realtime](project-kit/ai-docs/guides/30-notifications-messaging-and-realtime.md) | Outbox, TRAI DLT PE–TM chain, WhatsApp Cloud API vs `wa.me`, OTP fraud, Realtime |
| 31 | [Search, filters, maps & location](project-kit/ai-docs/guides/31-search-filters-maps-and-location.md) | Postgres FTS/trigram, URL facets, PostGIS, Google Maps per-SKU caps, MapLibre |
| 32 | [i18n & India formats](project-kit/ai-docs/guides/32-internationalization-and-india-formats.md) | `Intl`, `en-IN`, `Asia/Kolkata`, FY Apr–Mar, GSTIN/PAN/IFSC, UIDAI Circular 14/2025 |
| 33 | [Analytics & marketing](project-kit/ai-docs/guides/33-analytics-and-marketing-integrations.md) | Plausible/Umami/PostHog/GA4, Consent Mode v2, GTM risk, UTMs, Meta CAPI |
| 34 | [AI features in the product](project-kit/ai-docs/guides/34-ai-features-in-the-product.md) | OWASP LLM Top 10, tenant-safe RAG, spend caps, EU AI Act Art. 50, IT Rules 2026 |
| 35 | [Documents, imports & exports](project-kit/ai-docs/guides/35-documents-imports-and-exports.md) | PDFs + `₹`/Indic fonts, safe CSV/XLSX imports, formula injection, UPI caveat, QR |
| 36 | [Migrations, redesigns & takeovers](project-kit/ai-docs/guides/36-migrations-redesigns-and-takeovers.md) | Inherited repo audit, DNS/`MX` export, 301 map, user imports, ownership transfer |
| 37 | [Self-hosting & infrastructure](project-kit/ai-docs/guides/37-self-hosting-and-client-infrastructure.md) | Docker, VPS hardening, Coolify/Dokploy, off-site backups, email DNS split |
| 38 | [Sector rules & regulated industries](project-kit/ai-docs/guides/38-sector-rules-and-regulated-industries.md) | RERA, FSSAI, coaching, clinic, BCI, ICAI, gaming, NGO/FCRA, CERT-In, RPwD/EAA |
| 39 | [Content, assets & licensing](project-kit/ai-docs/guides/39-content-assets-and-licensing.md) | Asset ledger, deployed-artifact license checks, webfont/stock/OSS/AI rights |

</details>

---

## Optional: Agency Kit

Everything to build the **finished product** (public site + customer side + staff view + buyer's admin panel + backend) lives inside **`project-kit/`**.

Separately, **[agency-kit/](agency-kit/README.md)** holds optional **private business templates** for freelancers and agencies selling websites — pricing worksheets, discovery red flags, contract tips (India `MSMED`, `Copyright Act Sec 17/19`, `GST`/`LUT`, `Income-tax Act 2025 §393`), **12 nightmare client scenarios**, 10 WhatsApp/email scripts, and a law/license register. Keep it **outside** your client's Git repo.

---

<details>
<summary><strong>Repository structure &amp; optional PowerShell scripts</strong></summary>

```text
agent-ready-fullstack/
  assets/banner.svg             hero banner
  LICENSE                       MIT license
  README.md                     this file
  CHANGELOG.md                  version history (v1.0 -> v2.1.0)
  COVERAGE-MAP.md               gap audit, risk matrix & v2.2/v3.0 roadmap
  setup-new-project.ps1         copies project-kit/ into a code repository (optional)
  setup-new-client.ps1          copies agency-kit/templates/client/ into a private folder (optional)
  Test-ClientExport.ps1         verifies no private agency files, secrets, or auth state leaked
  project-kit/                  safe to drop into any app repo
    AGENTS.md                   rules + routing table (162 lines)
    CLAUDE.md · .claude/ · .github/copilot-instructions.md
    ai-docs/                    PLAYBOOK, 14 blueprints, 39 guides, 7 checklists, 36 prompts, 8 doc + 14 SQL/CI starters
  agency-kit/                   optional private business side (never copy into client repos)
    README.md · AGENTS.md · 11 guides · message-templates · 7 prompts · 9 client templates
```

```powershell
# Copy project-kit/ into a repo safely (skips existing files; never overwrites ai-docs/project/)
powershell -ExecutionPolicy Bypass -File ".\setup-new-project.ps1" -Destination "C:\projects\my-new-site"

# Create a separate private business folder for a paying client
powershell -ExecutionPolicy Bypass -File ".\setup-new-client.ps1" -Destination "C:\agency-clients\acme-salon"

# Safety scan before pushing/handing over a client repo
powershell -ExecutionPolicy Bypass -File ".\Test-ClientExport.ps1" -Path "C:\projects\my-new-site"
```

</details>

<details>
<summary><strong>Recommended reading order (for humans)</strong></summary>

1. [01-working-with-ai.md](project-kit/ai-docs/guides/01-working-with-ai.md), [02-common-ai-mistakes.md](project-kit/ai-docs/guides/02-common-ai-mistakes.md), and [23-backend-fundamentals.md](project-kit/ai-docs/guides/23-backend-fundamentals.md).
2. [COVERAGE-MAP.md](COVERAGE-MAP.md) to see what is covered where.
3. [project-kit/AGENTS.md](project-kit/AGENTS.md) and [PLAYBOOK.md](project-kit/ai-docs/PLAYBOOK.md).
4. [agency-kit/README.md](agency-kit/README.md) before quoting a paying client.
5. Open domain guides (`25`–`39`) and blueprints only when a project needs them.

</details>

<details>
<summary><strong>Suggested models by phase (optional)</strong></summary>

Purely a suggestion based on December 2026 benchmarks — the kit works with any model you prefer.

| Phase | Suggested models | Why |
| --- | --- | --- |
| **Phases 0–2** (Discovery, `SPEC.md`, DB schema, RBAC) | Claude Opus 5.5 or GPT-6.3 Astra (Thinking / High) | Catches edge cases, hidden interfaces & bad data models before coding |
| **Phases 3–5** (Setup, UI, CRUD slices, tests) | Claude Sonnet 5.5, GPT-6.1/6.2 Sol, or Gemini 4 Neon / Carbon | Fast, cost-efficient daily drivers once `SPEC.md` and `TASKS.md` are locked |
| **Phase 4 & 6 reviews** (auth/RLS, payments, security) | Switch to a **different** model family than the author | Avoids shared blind spots when running `code-review.md` and `security.md` |
| **Small repetitive tasks / copy** | DeepSeek-V4 Flash or your tool's fast/lite tier | Low cost for boilerplate and simple tests |

</details>

---

## Disclaimer & Limits

- Versions, prices, limits, and laws were checked on **22 December 2026**; the kit instructs agents to re-verify against official docs at Phase 2 of every project.
- Legal, tax, and regulated-sector content is practical engineering orientation — **not legal or tax advice**. Confirm contracts, GST/TDS/LUT, privacy policies, and regulated verticals with a lawyer and CA.
- SQL/CI/code templates are patterns to adapt and test against your project's pinned versions.

<p align="center">
  <br/>
  <strong>Saved you from a missing admin panel, broken RLS rule, or surprise scope creep?</strong><br/>
  <a href="https://github.com/rishukumark19/agent-ready-fullstack">Give it a star</a> · Licensed under <a href="LICENSE">MIT</a>
</p>
