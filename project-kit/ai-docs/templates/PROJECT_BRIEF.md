# Project brief

Phase 0 output. One page that says what is being built, for whom and under which constraints. Copy to `ai-docs/project/PROJECT_BRIEF.md` and replace every `TODO`.

Rule for the AI: fill this from the owner's answers, never from guesses. Anything the owner did not confirm goes under "Assumptions" until confirmed. A brief with `TODO` left in it means Phase 0 is not finished.

Status: `TODO draft / approved on YYYY-MM-DD`

## Product

- Name: TODO
- One sentence: TODO (what it is, for whom)
- The single most important thing a user does: TODO
- Why it exists (the problem it solves): TODO
- Success in three months looks like: TODO (a number where possible)

## People

- Owner or client: TODO
- Client project or own product: TODO
- Who approves decisions: TODO
- Who supplies content, images and legal text: TODO
- Who owns the accounts (domain, hosting, database, payments, email): TODO

## Users and roles

| Role | Who they are | What they mainly do |
| --- | --- | --- |
| Visitor | TODO | TODO |
| User | TODO | TODO |
| Admin | TODO | TODO |

Where the users are (countries): TODO
Languages: TODO
Main devices: TODO

## Scope for version 1

Pages and features, in priority order:

1. TODO
2. TODO
3. TODO

Explicitly out of scope for version 1:

- TODO

## Capabilities needed

| Capability | Needed | Notes |
| --- | --- | --- |
| Login | TODO yes / no | Methods: TODO |
| Payments | TODO | One-time or subscription, currency, provider |
| Email sending | TODO | Which emails |
| SMS or WhatsApp | TODO | |
| File uploads | TODO | Types, size, public or private |
| Admin panel | TODO | |
| CMS or blog | TODO | Who edits content |
| Search / filters / maps | TODO | Postgres FTS / PostGIS / MapLibre / Google Maps |
| PDFs / imports / exports | TODO | Invoices, tickets, CSV dry-run import, formula-safe export |
| Multiple languages / i18n | TODO | Locale(s), timezone, financial year |
| Analytics & marketing | TODO | Plausible / Umami / GA4 / Meta CAPI / Consent Mode |
| AI features in product | TODO | Disclosure, spend caps, RAG isolation |
| Self-hosting / Docker | TODO | Managed vs VPS/Coolify |

## Data and legal

- Personal data collected: TODO (list the fields)
- Sensitive data (children, health, finance, identity documents): TODO
- Laws that apply: TODO (see `ai-docs/guides/20-legal-and-privacy.md`)
- Legal pages needed and who writes them: TODO

## Existing material

- Branding (logo, colours, fonts): TODO
- Design or reference sites: TODO
- Existing site, domain or data to migrate: TODO
- Copy and images: TODO ready / partly / not yet

## Constraints

- Deadline: TODO
- Budget for the build: TODO
- Monthly budget for hosting and services: TODO
- Expected traffic and data in year one: TODO
- Preferred stack or services already paid for: TODO
- Anything that must not be used: TODO

## Stack direction

Blueprint(s) selected (see `ai-docs/blueprints/README.md`): TODO (for example `booking-appointments`, `ecommerce-store`, `clinic-healthcare`)
Profile (see `ai-docs/guides/04-stack-and-architecture.md`): TODO A / B / C / D
Reason: TODO

## Interfaces needed

List every interface, not just the public website (see `ai-docs/guides/25-admin-panels-and-dashboards.md`):

| Interface | Needed | Notes |
| --- | --- | --- |
| Public website | yes | |
| Customer / end-user portal | TODO yes / no | |
| Staff / operator workspace | TODO yes / no | |
| Admin / client owner panel | TODO yes / no | |
| Super-admin / multi-tenant ops | TODO yes / no | |

## Migration and existing site

- Replacing an existing website or app? TODO yes / no
- Existing URLs / domain / business email (`MX`) to preserve: TODO
- Users or records to migrate (platform + format): TODO

## Sector and asset licensing

- Industry sector (`ai-docs/guides/38-sector-rules-and-regulated-industries.md`): TODO (real estate / food / clinic / coaching / law / CA / NGO / gaming / e-commerce / general)
- Statutory IDs required on site (client-supplied only): TODO (GSTIN / CIN / RERA / FSSAI / 80G / reg#)
- Asset rights confirmed (client-supplied photos/fonts/text): TODO yes / pending

Final stack and versions are decided in Phase 2 and recorded in `ARCHITECTURE.md`.

## Assumptions

Things decided without confirmation. Each needs the owner's yes or a correction.

- TODO

## Open questions

- TODO

## Risks

| Risk | Likelihood | Effect | What we do about it |
| --- | --- | --- | --- |
| TODO | | | |
