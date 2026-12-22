# 20. Legal and privacy

This guide is an engineering checklist, not legal advice. Laws differ by country and by business. For anything involving health, finance, children's data or users in several countries, the client should have a lawyer review the policies. The job here is to build the product so that complying is possible, and to never let an AI invent legal text and present it as final.

## Rules for the AI

1. Collect the minimum personal data the feature needs. Every personal data field must have a stated purpose in `ARCHITECTURE.md`.
2. Never write a privacy policy or terms from imagination and present them as complete. Draft from the project's real data inventory, mark it as a draft for owner and legal review, and never claim compliance or certifications the project does not have.
3. Non-essential cookies and trackers load only after consent, where the law requires consent.
4. Build deletion and export paths for user data from the start.
5. Never put real personal data in seeds, tests, logs, screenshots, prompts or AI tools.
6. Check the license of every dependency, font, image, icon and code snippet before using it in a client product.

## Data inventory

Keep this table in `ARCHITECTURE.md`. It is the basis for the privacy policy and for answering any user or regulator question.

| Data | Why collected | Where stored | Shared with | Kept for |
| --- | --- | --- | --- | --- |
| Email, name | Account, communication | Supabase (region) | Email provider | Until account deletion |
| Phone | Booking confirmations | Supabase | SMS or WhatsApp provider | Until account deletion |
| Payment ids, amounts | Orders, accounting | Supabase | Payment provider | As tax law requires |
| IP address, device data | Security, error tracking | Host logs, error tracker | Hosting, error tracker | Log retention period |

List every third party that receives personal data (hosting, database, email, payments, analytics, error tracking, AI APIs). These are the "processors" the policy must name.

## India: Digital Personal Data Protection Act and Rules

The DPDP Act was enacted in August 2023 and the DPDP Rules 2025 were notified in the Gazette on **13 November 2025** (MeitY publications 14 November + December corrigendum), with phased commencement: institutional provisions and Rules 1, 2, 17–21 took effect on publication; Act §6(9), §27(1)(d) and Rule 4 fall in the **1-year tranche (November 2026)**; and most substantive processing rules (Rules 3, 5–16, 22–23) take effect at **18 months (May 2027)** ([MeitY DPDP Rules 2025](https://www.meity.gov.in/documents/act-and-policies/digital-personal-data-protection-rules-2025-gDOxUjMtQWa?pageTitle=Digital-Personal-Data-Protection-Rules-2025), [PIB backgrounder](https://pib.gov.in/PressReleasePage.aspx?PRID=2190655)). Build to them now. Do **not** assume blanket India-only data localization or falsely claim "all data stays in India" when CDN logs, backups, email, error trackers or AI APIs cross borders, and map clearly who is Data Fiduciary (usually the client) versus Data Processor (the agency or SaaS vendor).

What the Rules require, in engineering terms, from the [DPDP Rules 2025 text](https://upload.indiacode.nic.in/showfile?actid=AC_CEN_45_0_00003_2023-22_1763464807080&type=rule&filename=dpdprules2025.pdf):

| Requirement | What to build |
| --- | --- |
| Notice (Rule 3): standalone, clear, plain language, itemising the personal data and the specific purposes, and explaining how to withdraw consent as easily as it was given | A consent notice at the point of collection, separate from the general terms; a settings screen where consent can be withdrawn |
| Reasonable security safeguards (Rule 6): encryption or masking, access controls, logs and monitoring, backups, processor contract terms | The security baseline in `09`, access control in `07`, logging and backups in `18` |
| Breach notification (Rule 7): inform affected people without delay; inform the Data Protection Board without delay and give detailed information within 72 hours of becoming aware | An incident plan (`09`), a way to contact all users, and logs good enough to tell what was affected |
| Erasure (Rule 8): erase personal data when the purpose is served unless law requires retention | Account deletion, retention periods, scheduled clean-up jobs |
| Children (Rule 10): a child is anyone under 18; verifiable parental consent is required before processing a child's data | If the product may be used by under-18s, raise this with the owner before building sign-up |
| Grievance redressal (Rule 14): publish how complaints are handled, resolved within a period no longer than 90 days | A named contact and an email address on the site; a process behind it |

Penalties under the Act reach ₹250 crore for failing to maintain reasonable security safeguards and ₹200 crore for breach-notification failures ([PIB backgrounder](https://pib.gov.in/PressReleasePage.aspx?PRID=2190655)).

## Users in the EU or UK: GDPR and cookie rules

Applies if the site offers goods or services to people there or monitors their behaviour.

- Privacy notice content ([GDPR Article 13](https://gdpr-info.eu/art-13-gdpr/)): who the controller is and how to contact them, purposes and legal basis, recipients, international transfers, retention period, the rights to access, correct, erase, restrict, object and port data, the right to withdraw consent, and the right to complain to a supervisory authority.
- Breach notification ([GDPR Article 33](https://gdpr-info.eu/art-33-gdpr/)): the supervisory authority must be told without undue delay and, where feasible, within 72 hours of becoming aware, unless the breach is unlikely to result in a risk to people.
- Cookies and similar technologies, per the [UK ICO guidance](https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guide-to-pecr/cookies-and-similar-technologies): consent is required before storing or reading anything on the device that is not strictly necessary for a service the user asked for. Non-essential cookies cannot be set before consent. Consent needs a clear positive action; continuing to browse does not count.
- Refusing must be as easy as accepting, and withdrawing as easy as giving ([ICO consent guidance](https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guidance-on-the-use-of-storage-and-access-technologies/how-do-we-manage-consent-in-practice)).

## Cookies and consent in practice

| Category | Examples | Consent |
| --- | --- | --- |
| Strictly necessary | Session cookie, CSRF token, load balancing, remembering the consent choice | Not required; still disclose |
| Preferences | Theme, language | Often treated as non-essential; check the target market |
| Analytics | Google Analytics, session replay, heatmaps | Required under EU and UK rules |
| Marketing | Ad pixels, remarketing | Required |

Engineering rules:

- Scripts in the last two categories are not loaded at all until the user accepts. Hiding the banner while the script already runs is not consent.
- "Reject" is as prominent as "Accept". No pre-ticked boxes.
- Store the choice and its date; provide a link in the footer to change it.
- The simplest compliant setup for small sites: cookieless, privacy-friendly analytics and no marketing pixels, which can remove the need for a banner in many cases. Confirm for the target market.
- Embedded third-party content (YouTube, maps, social widgets) sets its own cookies. Load it on click, or use privacy modes.

## Pages a real site needs

| Page | Notes |
| --- | --- |
| Privacy policy | Generated from the data inventory; names processors; says how to delete data and whom to contact |
| Terms of service | Rules of use, liability, governing law. Client and lawyer own the content |
| Refund and cancellation policy | Required in practice for any site taking payments; payment providers review these pages during account activation |
| Shipping or delivery policy | For physical or delivered goods |
| Contact | Business name, address, email, phone; grievance contact |
| Cookie information | What is set and why, with the consent control |

Link all of them in the footer. Show the consent notice at sign-up, with a link to the policy. Record the policy version and timestamp a user agreed to.

For Indian businesses, also show legally required business details where applicable (for example GSTIN on invoices, and RERA registration numbers on real-estate project pages). Ask the client which registrations apply; do not guess them.

## User rights to build

- View and correct profile data.
- Delete account: removes or anonymizes personal data across database, storage, analytics and email lists, except what law requires keeping (for example invoices). Document what is retained and why.
- Export data on request (a JSON or CSV export job is enough for small products).
- Withdraw consent for marketing and optional tracking.
- A contact address that someone actually reads.

## Sending data to AI services

- If the product sends user content to an AI API, say so in the privacy policy, send the minimum, and check the provider's data-use and retention terms.
- During development, do not paste real customer data, production database rows or client confidential documents into AI chats or agents. Use fake or anonymized data.

## Licenses and ownership

- Dependencies: MIT, Apache-2.0, BSD and ISC are generally fine in commercial products. GPL and AGPL have conditions that can affect proprietary code and hosted services; raise them with the owner before use. Some packages use custom or "source-available" licenses; read them.
- GSAP is free for commercial use but its license prohibits using it in tools that compete with Webflow's visual animation builder ([GSAP license](https://gsap.com/community/standard-license/)).
- Fonts, icons, photos, illustrations, music and video each need a license that covers commercial web use. Record the source and license in `DESIGN.md`.
- Do not copy code, text or designs from other sites. A reference is inspiration, not a source.
- AI-generated code can reproduce licensed code. Do not ask an agent to "copy" a specific product, and review unusual large blocks.
- Client contracts should say who owns the code, content and accounts (`22-client-work-and-handover.md`).

## Accessibility as a legal matter

Many jurisdictions treat inaccessible websites as discrimination or require accessibility by law for certain sectors. Meeting WCAG 2.2 AA (`12-accessibility.md`) is the practical way to meet these expectations.

## How to verify

- [ ] The data inventory is complete and matches the database schema and third-party list.
- [ ] With a fresh browser profile, no analytics or marketing request is sent before consent (check the network tab).
- [ ] Rejecting cookies is one click and is respected on later visits.
- [ ] Deleting an account removes the personal data from every store listed in the inventory.
- [ ] Privacy, terms, refund and contact pages exist, are linked in the footer, and were approved by the owner or client.
- [ ] Every third-party asset has a recorded license.
