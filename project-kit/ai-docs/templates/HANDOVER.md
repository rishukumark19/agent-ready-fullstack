# Handover

Everything someone needs to own, run and change this product without the person who built it. Copy to `ai-docs/project/HANDOVER.md` and keep it current from Phase 3 on.

Rules for the AI:

- Names only. Never a password, key, token or connection string in this file.
- Only facts that are true in the repository or confirmed by the owner. Unknowns are listed as questions.
- Test the document: a fresh session should be able to go from a clean clone to a running app using only this file and the README.

Last updated: YYYY-MM-DD
Launched commit or tag: TODO

## 1. The product

- What it is and who uses it: TODO
- Live URL: TODO
- Admin URL: TODO
- Repository: TODO
- Spec and architecture: `ai-docs/project/SPEC.md`, `ai-docs/project/ARCHITECTURE.md`

## 2. Architecture in one page

TODO: stack, services and how they connect, in a short paragraph and a diagram or list.

## 3. Accounts and services

| Service | Purpose | Account owner | Who has access and role | Plan | Monthly cost | Renewal date | 2FA on |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Domain registrar | Domain | TODO | | | | | |
| DNS | | | | | | | |
| Hosting | | | | | | | |
| Database and auth | | | | | | | |
| Email sending | | | | | | | |
| Payments | | | | | | | |
| Error monitoring | | | | | | | |
| Analytics | | | | | | | |
| Git hosting | | | | | | | |
| TODO | | | | | | | |

Total monthly running cost: TODO
Where passwords and recovery codes are kept: TODO (a password manager; not this file)

## 4. Environments

| Environment | URL | Database project | Deployed from |
| --- | --- | --- | --- |
| Production | TODO | TODO | `main` |
| Preview | per pull request | TODO | pull request branches |
| Local | `http://localhost:3000` | local | developer machine |

## 5. Environment variables

| Name | Scope | Purpose | Where the value lives |
| --- | --- | --- | --- |
| TODO | server / public | TODO | host settings, provider dashboard |

Rotating a secret: TODO steps per secret (create new in the provider, update in the host, redeploy, revoke old).

## 6. Running it

Prerequisites: TODO Node version, package manager, CLI tools

```
TODO: install
TODO: set up .env.local from .env.example
TODO: start the local database
TODO: run the dev server
TODO: run all checks
TODO: run end-to-end tests
```

## 7. Deploying and rolling back

- How a change reaches production: TODO (branch, pull request, CI, merge, automatic deploy)
- How to roll back the app: TODO exact steps
- How to deploy a change that includes a migration: TODO
- How to roll back a migration: TODO
- Who may deploy: TODO

## 8. Database

- Where it is, region, plan: TODO
- Migrations: where they live and how they are applied: TODO
- Backups: schedule, retention, where to find them: TODO
- Restore: exact steps, and the date a restore was last tested: TODO
- Tables that hold personal data: see the data inventory in `ARCHITECTURE.md`

## 9. Scheduled jobs and webhooks

| Name | Runs or is called when | What it does | Where it is configured | What breaks if it stops |
| --- | --- | --- | --- | --- |
| TODO | | | | |

## 10. Common tasks

| Task | How |
| --- | --- |
| Edit page content | TODO |
| Add a page | TODO |
| Add or remove an admin | TODO |
| Refund a payment | TODO |
| Export data | TODO |
| Delete a user's data on request | TODO |
| Add an environment variable | TODO |
| Update dependencies | TODO |

## 11. Monitoring

| What | Where to look | Who is alerted |
| --- | --- | --- |
| Errors | TODO | TODO |
| Uptime | TODO | TODO |
| Logs | TODO | |
| Analytics | TODO | |
| Costs and usage | TODO | TODO |

## 12. Known issues and limits

- TODO
- Decisions that may surprise a newcomer: see `ai-docs/project/DECISIONS.md`

## 13. Maintenance

| When | What | Who |
| --- | --- | --- |
| Weekly | Dependency updates, error review | TODO |
| Monthly | Restore test, access review, cost check | TODO |
| Quarterly | Security checklist | TODO |
| Yearly | Domain renewal, legal pages review | TODO |

What is covered by the maintenance agreement and what is not: TODO

## 14. Emergencies

| Situation | First step | Then |
| --- | --- | --- |
| Site is down | Check the host status page and the last deploy; roll back if the deploy caused it | TODO |
| Payments failing | Check the provider dashboard and webhook deliveries | TODO |
| Suspected breach or leaked key | Rotate the affected keys immediately; preserve logs | Follow the incident steps in `ai-docs/guides/18-monitoring-and-maintenance.md` and the notification duties in guide 20 |
| Domain about to expire | Renew at the registrar | TODO |
| Database full or paused | TODO | TODO |

## 15. Contacts

| Role | Name | Contact | Until |
| --- | --- | --- | --- |
| Owner | TODO | | |
| Developer | TODO | | |
| TODO | | | |

## 16. Client admin guide, training and asset licenses

- Short recorded walkthrough link (how to use `/admin`, edit content, handle bookings/orders/refunds): TODO
- Plain-language editing guide (what the client can safely edit vs what needs a developer): TODO
- Asset & license ledger reference (`DESIGN.md`, paid stock receipts, webfont licenses, AI-generated assets disclosed): TODO
- Post-launch warranty end date & maintenance/retainer status: TODO

## 17. Open questions for the owner

- TODO
