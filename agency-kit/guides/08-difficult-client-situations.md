# 08. Difficult client situations

Every agency hits these eventually. Staying calm, documenting everything in writing and following a pre-decided rule turns emotional fights into simple business decisions.

| Situation | What goes wrong | Calm, firm move |
| --- | --- | --- |
| **Client ghosts mid-project** | Work stalls, calendar blocked, final milestone unpaid | Send polite 7-day nudge → 14-day nudge → **30-day pause notice** (`message-templates.md`). Bill completed milestones; charge a restart fee when they return months later |
| **Late content / assets** | Launch slips, client blames *you* for the missed date | Show `CONTENT_TRACKER.md` dates politely in writing; adjust launch date day-for-day for late inputs; never rush security/testing overnight to cover their delay |
| **Scope creep ("just one quick tweak")** | Margin vanishes, resentment grows | Use the 3-option Change Request reply (`05-communication-and-change-control.md`). Quote cost + days before coding |
| **"My nephew / ChatGPT says it should take 2 hours and cost ₹5,000"** | Value undermined, trust breaks | Stay polite, never mock. Explain calmly the difference between a demo snippet and a secure production app (DB, RLS, payments, mobile, backups, testing, legal). Offer a trimmed v1 or wish them well |
| **Price haggling after sending quote** | Giving silent 40% discounts destroys profit & attracts worst clients | Never drop price for identical scope! Adjust **scope** instead (drop Cloud API for `wa.me`, phase admin reports to v2, use Shopify instead of custom store) |
| **Late or unpaid invoice** | Cash-flow stress; doing free work while owed money | Day +1 polite reminder → Day +7 firm reminder → Day +15 **work/staging pause notice** per contract. For Udyam-registered MSEs, politely cite MSMED Act Section 15/16 (45-day cap & interest; `03-proposals-contracts-and-payments.md`). Never delete their existing data or domain! |
| **Hostage domain / previous agency vanished** | Can't launch, client blames you | Check WHOIS / registrar email early in Phase 0. Walk the client through registrar recovery/dispute process (`ICANN` / `.IN` dispute rules); keep project paused on staging until domain control is confirmed |
| **Contradictory feedback from 3 bosses** | Endless loops and wasted revisions | Pause edits until the client appoints **one single decision-maker** who sends one consolidated approved list |
| **Hostile / abusive language or midnight calls** | Burnout and unhealthy relationship | Reply calmly once moving everything to email and business hours. If abuse continues, invoke termination clause cleanly, refund/bill fairly per contract, and walk away |
| **Client demands "100/100 Lighthouse" even after adding 6 marketing pixels + chat widget** | Impossible target caused by their scripts | Measure Lighthouse **before** and **after** each client-requested script/pixel (`33-analytics-and-marketing-integrations.md`). Show the exact impact table and offer lazy-loading/consent trade-offs |
| **Client edits CMS and breaks layout/deletes page** | Blames "your buggy site" | Restore from revision history / backup (`28-content-management.md`); show audit log neutrally; fix under retainer or billable tweak |
| **Payment chargeback / refund threat on finished work** | Financial loss despite delivery | Keep timestamped signed `SPEC.md`, weekly preview emails, `ACCEPTANCE_SIGN_OFF.md`, commit/deploy history and invoice receipts. Respond calmly within the bank/gateway deadline |
| **"Kill the project" / pivot mid-way** | Wasted weeks if no kill fee | Charge for completed milestones + work in progress up to termination notice per contract; hand over paid-for completed deliverables cleanly and close access |
| **Wants you to "hack / inspect / log into" ex-dev's account illegally** | Criminal/IT Act risk (Sec 43/66!) | Flat refusal! Only access accounts through legal owner-verified recovery flows |

## 12 nightmare scenarios with starter contract clauses

*(Practical starting points — have Indian counsel/CA review final wording; day counts are contract settings, not statutory defaults.)*

| # | Nightmare scenario | Starter contract clause / first move |
| --- | --- | --- |
| 1 | WhatsApp voice-note scope creep | *"Chat and voice notes may raise requests. A change alters scope, dates or fees only once the named approver accepts a written change order."* First move: reply with a 4-line transcript tagging each item `defect` / `clarification` / `change` |
| 2 | Content stalls 3–6 months | *"Missing client dependencies move affected dates. After 15 business days of inactivity, agency may pause; after 60 calendar days, restart requires a new schedule and agreed remobilization fee. Termination reconciles delivered work, committed costs and unused prepaid amounts."* |
| 3 | Relative / cheaper freelancer breaks prod during warranty | *"Warranty covers reproducible defects in the accepted agency deliverable. Third-party changes exclude affected components only to the extent they caused the issue; unrelated warranty remains."* First move: preserve logs, check deployed SHA, snapshot DB, quote recovery |
| 4 | Gateway rejects or freezes merchant mid-launch | *"Client owns merchant onboarding, KYC, reserves and settlement. Live acceptance is a launch dependency, not an agency guarantee."* Disable new checkout starts without hiding order status; **never** switch to the agency's merchant account! |
| 5 | AI copyright dispute / mid-project AI ban | *"AI-use schedule lists approved tools, prohibited inputs and review requirements. Later policy changes apply prospectively; replacing or auditing already accepted work requires a written scope decision."* |
| 6 | Repo & passwords demanded before final payment | *"Client owns domain, tenant, merchant and production accounts from day one. Bespoke-code transfer and final handover follow agreed payment or escrow terms."* Offer tagged acceptance evidence + simultaneous handover; **never** seize client accounts or shut off live prod |
| 7 | Vendor price hike, deprecation or free-tier cutoff | *"Pass-through subscriptions and vendor changes are client costs unless expressly included. Agency presents options + migration estimate before exceeding approved spend caps."* |
| 8 | Surprise TDS, GST refusal or wire/FIRA shortfall | *"Fees state whether GST is extra. Lawful withholding is credited upon supporting documentation (Form 16A). Currency, FX reference and bank deductions agreed in writing."* Never misclassify documented TDS as unpaid balance |
| 9 | Copyright, trademark or accessibility legal notice | *"Forward notices immediately. Neither party admits liability or destroys evidence. Agency takes agreed reversible mitigation and cooperates with counsel."* Preserve provenance, snapshots and timestamps |
| 10 | Former agency / ex-employee holds accounts hostage | *"Client legal entity is registrant/billing owner; two named client admins, MFA and vendor-independent recovery contacts are acceptance conditions."* Official recovery only; export DNS before touching NS |
| 11 | Client staff leaks API key / login via WhatsApp/Excel | *"Named accounts, MFA and approved secret sharing. Suspected compromise is escalated immediately regardless of fault; containment does not wait for billing disputes."* Rotate, invalidate sessions, preserve logs, assess **CERT-In 6h clock** |
| 12 | Client demands dark patterns, fake reviews, scraping or sector bypass | *"Agency may decline unlawful, deceptive or non-compliant instructions and suspend affected work. Client approval does not override this clause."* Decline in writing and offer the compliant substitute |

## General de-escalation rule

1. Never reply while angry. Wait at least 2 hours (overnight for hostile emails).
2. Restate facts, dates and agreed terms — zero sarcasm, zero personal insults.
3. End every tough message with **clear concrete next steps and options** ("Reply A to pause, B to proceed with the change request, or C to launch v1 as specced").
4. Save every message and call recap in `COMMUNICATION_LOG.md`.
