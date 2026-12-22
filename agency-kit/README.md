# Agency kit (PRIVATE — never copy into a client repository)

This folder is **strictly for you and your private agency workspace**. It is NOT inside `project-kit/`, and `setup-new-project.ps1` does NOT copy it into client repositories. Keep it on your own machine or in a private agency repo.

Why it is separate: clients should receive the clean engineering kit (`project-kit/`) in their repo, NOT your internal pricing math, risk checklists, negotiation scripts, red-flag guides, late-payment notices or refusal playbooks.

## How to use it

1. Create a private client folder (outside the client's Git repo!) using:

   ```powershell
   powershell -ExecutionPolicy Bypass -File ".\setup-new-client.ps1" -Destination "C:\agency-clients\acme-salon"
   ```

2. Open that private folder in your AI tool to work on discovery, pricing, proposals, change requests, client messages, acceptance, retainers and incident notes.
3. Keep all technical specs, code and `project-kit/` inside the client's **separate** Git repo (`C:\projects\acme-salon-web`).

## What is inside

| Path | Covers |
| --- | --- |
| `AGENTS.md` | Rules for AI helping you run the agency privately |
| `guides/01-leads-and-discovery.md` | Qualifying leads, red flags, discovery calls, writing the fit note |
| `guides/02-estimating-and-pricing.md` | Scoping accurately, buffers, fixed vs milestone vs retainer, passing through tool costs |
| `guides/03-proposals-contracts-and-payments.md` | Proposals, contracts, India laws (MSMED 45-day, Copyright Act Sec 17/19, GST/SAC/LUT/Pure Agent, TDS 194J/194C, Sec 44ADA) |
| `guides/04-onboarding-access-and-content.md` | Kickoff, client-owned accounts, access without password sharing, chasing content without blocking yourself |
| `guides/05-communication-and-change-control.md` | Single channel, preview rhythms, stopping scope creep politely with written change requests |
| `guides/06-acceptance-launch-and-handover.md` | Staging walkthroughs, written sign-off, final payment before repo/domain handover, training |
| `guides/07-maintenance-and-retainers.md` | Warranty vs retainer, SLAs, what's excluded, pricing monthly care plans, declining free forever support |
| `guides/08-difficult-client-situations.md` | Ghosting, late content, non-payment, "my nephew said", haggling, kill fees, hostile clients, chargebacks, unrealistic Lighthouse 100 demands |
| `guides/09-requests-to-refuse-and-ethics.md` | Fake reviews, dark patterns, scraped sites, banned industries, no-2FA/backdoor demands, overlays, spam |
| `guides/10-incidents-and-client-communication.md` | Outages, leaked keys, breaches, CERT-In 6h / DPDP & GDPR 72h clocks, client updates, post-mortems |
| `guides/11-running-the-practice.md` | Subcontractors, NDAs & IP deeds, AI tool confidentiality & disclosure, accounting, capacity, reusable kit boundaries |
| `message-templates.md` | Ready WhatsApp/email scripts for every awkward client moment |
| `prompts/agency-prompts.md` | AI prompts for estimating, proposals, risk audits, change orders and tricky replies |
| `templates/client/` | Private per-client folder skeleton (9 files, copied by `setup-new-client.ps1`, incl. law applicability & deployed-artifact license register) |

## Limits

This kit is practical business guidance from agency experience — **NOT legal, tax or accounting advice**. Have a lawyer review your master contract template and a chartered accountant (CA) confirm GST, TDS, LUT, invoicing and income-tax handling for your entity before scaling.
