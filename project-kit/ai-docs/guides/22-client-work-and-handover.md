# 22. Client work and handover

Building for a client adds things that have nothing to do with code and cause most freelance disasters: unclear scope, accounts in the wrong name, no agreement on who pays for hosting, and a site nobody can maintain once the developer is gone.

This is practical guidance, not legal advice.

## Rules for the AI

1. Treat everything about the client (business details, documents, customer data, credentials) as confidential. Never place it in public repositories, examples, prompts to other tools or test fixtures.
2. Do not invent client facts: prices, addresses, registration numbers, testimonials, team members, policies. List what is missing as owner-input tasks.
3. Keep `HANDOVER.md` current from Phase 3 onward. Every new service, environment variable, scheduled job and manual step is recorded when it is added, not at the end.
4. Write for the next developer, who may be another agent with no memory of this project. Nothing important lives only in chat.
5. Never create accounts, buy domains or subscribe to paid plans on anyone's behalf.

## Before starting

Agree in writing (a short contract or a clear email thread the client confirms):

| Topic | Decide |
| --- | --- |
| Scope | The list of pages and features, from `SPEC.md`. What is explicitly not included |
| Deliverables | Live site, source code, accounts, documentation, training session |
| Timeline | Milestones with dates, and what the client must supply by when (content, photos, logo, access) |
| Price and payment | Total or rate; advance payment; milestone payments; what happens when the client is late with content |
| Changes | How new requests are handled: written, estimated, approved before work starts |
| Revisions | How many design revision rounds are included |
| Running costs | Domain, hosting, database, email, payment gateway fees, paid plugins. Who pays, on whose card, roughly how much per month |
| Ownership | Client owns the domain, content and, after final payment, the project code; you keep rights to your reusable tools and this kit; open-source parts stay under their licenses |
| Maintenance | What is included after launch (for example 30 days of bug fixes) and what a monthly retainer covers |
| Credit and portfolio | Whether you may show the work publicly |
| Responsibilities | Client supplies accurate content and legal text and approves it; you build to the agreed standard |
| AI use | That AI tools assist development, and that no confidential client data is sent to them without consent |

## Accounts and ownership

The rule: the client owns every account; you are invited as a member.

| Asset | Owner | Your access |
| --- | --- | --- |
| Domain registrar | Client, on the client's email and card, auto-renew on | Delegated access or DNS-only access |
| DNS | Client | Member |
| Hosting | Client's team or organisation | Member |
| Database and auth project | Client's organisation | Member |
| Payment gateway | Client (their bank account and KYC) | Limited developer role; never the owner login |
| Email sending provider | Client | Member |
| Analytics and Search Console | Client | Added as a user |
| Git repository | Client's organisation, or yours with a transfer at handover, as agreed | Admin during the build |
| Google Business Profile, social accounts | Client | Manager if needed |

Why: if you are unreachable, the client can still renew the domain and pay the bills; if the relationship ends, nothing needs to be "given back".

Sharing credentials: through invitations and roles, never shared passwords. If a secret must be passed, use a password manager's sharing feature, not email or chat. Turn on two-factor authentication everywhere. Remove your access to anything you no longer need when the engagement ends, and record that you did.

## Working with the client during the build

- Show progress on preview links early and often. A surprise at the end is always a bad surprise.
- Ask for real content at the start. Design built around placeholder text breaks when the real text arrives.
- One channel for decisions, and confirm verbal decisions in writing.
- Write change requests into `TASKS.md` with the date and who asked.
- Get explicit sign-off at each gate: spec, design direction, staging site, launch.
- Say no, or "that is a separate phase", to scope that was not agreed. Offer an estimate instead.
- Be honest about what you do not know and about the limits of the first version.

## Acceptance before launch

Walk the client through the staging site against the spec:

- Every page and feature in scope, on a phone and a laptop.
- Every piece of text, price, contact detail and legal page read and approved by the client.
- A real test of the main journey, including a test payment and the emails it sends.
- The admin tasks the client will do themselves, performed by the client while you watch.
- Written approval to launch.

## Handover package

`ai-docs/project/HANDOVER.md` (template in `ai-docs/templates/HANDOVER.md`) contains:

1. What the product is and who uses it.
2. Architecture in one page: stack, services, how they connect.
3. Accounts and services: name, purpose, plan, monthly cost, renewal date, who owns it, who has access. No passwords.
4. Environments and URLs.
5. Environment variables: names and what each is for, where the values live. No values.
6. How to run locally, test, and deploy. How to roll back.
7. Database: how migrations work, where backups are, how to restore (tested steps).
8. Scheduled jobs and webhooks: what runs, when, and what breaks if it stops.
9. How to do common tasks: add a page, edit content, add a user, refund a payment, export data.
10. Monitoring: where errors, uptime and analytics are, and who receives alerts.
11. Known issues, limits and decisions that might surprise a newcomer (link to `DECISIONS.md`).
12. Maintenance calendar and what is covered by any retainer.
13. Emergency steps: site down, payment failures, suspected breach, domain expiry.
14. Contacts.

Also hand over:

- A recorded or live walkthrough for the client's non-technical team, focused on the tasks they will actually do.
- A short plain-language guide for content editing if there is a CMS or admin panel.
- The repository, with a clean `main`, passing CI and a tagged release.
- Confirmation that all accounts are in the client's name and your access is at the agreed level.

## After launch

- A defined warranty period for bug fixes, distinct from new features.
- If on a retainer, follow the maintenance calendar in `18-monitoring-and-maintenance.md` and send a short monthly note: uptime, updates applied, issues, recommendations.
- If not on a retainer, tell the client in writing what will go stale without maintenance (security updates, dependencies, renewals) so the choice is informed.
- Keep your own private notes of what you learned for the next project, and improve this kit.

## Using this kit across clients

- Each client project gets its own copy of the kit, its own repository and its own service accounts. Never share databases, keys or storage between clients.
- The kit folder itself contains nothing client-specific. Project files live in `ai-docs/project/` inside each project.
- Keep private business records (pricing, contracts, proposals, change-request negotiations, invoices, client risk notes) in a **separate private folder outside the client repository** — never commit them alongside application code.
- When the owner corrects an agent mistake that would apply to every project, add the rule to the master copy of the kit as well as to the current project.

## How to verify

- [ ] Scope, price, running costs and ownership are agreed in writing.
- [ ] Every account is owned by the client; access is by invitation; two-factor authentication is on.
- [ ] The client has approved all content and legal pages.
- [ ] `HANDOVER.md` is complete and a different person (or a fresh agent session) can run and deploy the project using only it and the README.
- [ ] No client secret or confidential data is in the repository, in prompts or in public places.
