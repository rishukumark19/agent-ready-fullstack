# 38. Sector rules and regulated industries

This guide is practical orientation for engineers and agencies — **NOT legal advice**. Many client verticals have specific mandatory website disclosures, advertising bans, accessibility laws or incident-reporting clocks that an AI will completely miss unless asked. Check which sectors apply during Phase 0, flag requirements in `SPEC.md`, and have the client's lawyer/CA confirm exact wording before launch.

## Rules for the AI

1. Identify the client's industry sector in Phase 0. Whenever a project touches real estate, food, healthcare, coaching/education, law, accounting, finance, NGOs, online gaming, e-commerce or EU/US/India public services, open this guide before finalizing `SPEC.md`.
2. Never invent registration numbers (RERA, FSSAI, GSTIN, CIN, 80G, MCI/NMC, Bar Council enrolment), testimonials, rank/success claims or legal disclaimers. Mark missing fields as client-supplied tasks.
3. Refuse features that facilitate prohibited or deceptive practices (fake reviews, real-money gaming barred by law, misleading medical/financial guarantees, fake urgency overlays). Flag the issue in writing (`20-legal-and-privacy.md`).
4. Never install an automated accessibility "overlay" widget and claim the website is legally WCAG/ADA/EAA/RPwD compliant — fix the actual markup, contrast and keyboard flows (`12-accessibility.md`).

## India sector-specific website rules

Verify current state-specific circulars with the client's legal advisor.

| Sector | Key mandate to build / display | Traps to avoid |
| --- | --- | --- |
| Real estate (RERA, 2016) | Section 3 bars advertising/booking unregistered projects. Section 11(2) requires **RERA registration number** and state RERA website URL prominently on project pages/ads. Many state RERAs (e.g. MahaRERA, TNRERA, UP, Gujarat, Kerala) mandate scannable **RERA QR codes** linking to the registration page. Quote **RERA carpet area** | Pre-launch teaser pages selling unregistered projects; misleading "super built-up" price comparisons; AI-edited renders passed off as actual photos without disclaimers |
| Food / restaurants / cloud kitchens (FSSAI) | Display **14-digit FSSAI license/registration number** on website footer, online menus and receipts/invoices. Follow **CCPA service charge guidelines** (no mandatory/default auto-added service charge disguised as tax) | Missing allergen/veg-non-veg badges where required; hidden packaging/service fees revealed only at checkout (drip pricing) |
| Coaching & test prep (CCPA 2024 Guidelines) | Applies to institutes teaching 50+ students (online or offline). Require truthful, verified disclosures (e.g. prelims vs final selection, course type, duration, whether enrolled free/paid) | Ban on "100% guaranteed selection/rank", exaggerated success percentages, or unauthorized student photos/endorsements without verifiable basis |
| Healthcare, clinics & telemedicine | Sensitive personal health data requires extra security/privacy safeguards (`09-security.md`, `20-legal-and-privacy.md`). Telemedicine consultations follow **Telemedicine Practice Guidelines** (doctor registration number, consent, limits on prescribing restricted drugs). Medical ads face strict rules under Drugs and Magic Remedies Act & NMC ethics | "Guaranteed cure" claims; storing patient reports in public buckets; collecting Aadhaar unnecessarily; letting AI chatbots diagnose or prescribe |
| Advocates & law firms (Bar Council of India Rule 36) | Advertising/soliciting is prohibited; websites are restricted to basic factual details permitted by the BCI Rule 36 proviso (name, contact, enrolment number, qualifications, practice areas) | Logos/taglines, client lists/testimonials, "best lawyer" claims, paid ads, aggressive lead-gen popups, fee promotions (confirm exact rule scope with client) |
| Chartered Accountants (ICAI Guidelines) | Website allowed in "pull" format with factual firm info per ICAI Code of Ethics | Prohibits publishing client names/logos, testimonials, fee structures, banner ads or solicitation slogans |
| Finance, lending, crypto & investments | SEBI/RBI registration disclosures where applicable; mandatory risk warnings; never guarantee returns; strict KYC via authorized providers only | Building "quick loan" / unregistered investment tips / wallet apps without client's licensed legal sign-off |
| Online gaming | **Promotion and Regulation of Online Gaming Act, 2025** prohibits **Online Money Games** (stakes in expectation of monetary returns, skill or chance), advertising them and facilitating payments; permits compliant e-sports and social/educational games | Building fantasy/betting/real-money wagering mechanics or promoting them |
| Restricted / regulated goods | Tobacco, alcohol, prescription drugs, weapons, fireworks etc. have strict online sale, age-gating and advertising bans across India | Selling regulated items without confirming license + payment gateway acceptable-use rules |
| NGOs, trusts & donations | Display registered trust/society/Section 8 details, PAN, valid **12A / 80G** certificate numbers (only if verified!) and purpose of funds. Foreign donations require **FCRA** compliance — never accept international cards on a domestic-only donation gateway! | Expiring/fake 80G tax-exemption claims; accepting foreign currency donations without FCRA account clearance |
| Registered Indian companies (Companies Act, 2013 — Rule 26) | Display company name, registered office address, **CIN** (Corporate Identity Number), telephone, email, fax (if any) and contact person for grievance/queries on the website | Leaving footer with only a Gmail address and mobile number |
| General consumer ads & reviews | **CCPA Misleading Ads Guidelines, 2022** (substantiated claims, clear disclaimers, influencer disclosures) + **BIS IS 19000:2022** online review integrity + **Dark Patterns Guidelines, 2023** (`27-ecommerce.md`) | Fake testimonials, cherry-picked reviews hiding 1-star ratings, hidden affiliate links, fake countdown timers |

## Cross-sector IT, cybersecurity and payment rules

### IT Rules, 2021 (platforms with user-generated content / intermediaries)

If the app lets users post content, listings, comments or reviews (intermediary):
- Publish Privacy Policy, User Agreement and Rules/Regulations.
- Appoint and publish an India-resident **Grievance Officer** (name + contact): acknowledge complaints within **24 hours**, resolve within **15 days** (and note separate **48h / 30d** consumer-complaint timelines under E-Commerce Rules 2020; check with counsel).
- Build a working "Report / Flag content" button and admin moderation queue (`25-admin-panels-and-dashboards.md`).
- Note 2026 amendment duties on Synthetically Generated Information (SGI) labelling (`34-ai-features-in-the-product.md`).

### CERT-In Directions, 2022 (India)

Under Section 70B(6) of the IT Act, 2000 ([CERT-In Directions 28.04.2022](https://www.cert-in.org.in/PDF/CERT-In_Directions_70B_28.04.2022.pdf)):
- Report Annexure I cybersecurity incidents (data breaches, ransomware, defacements, unauthorized access, etc.) to CERT-In **within 6 hours** of noticing or being brought to notice — **NOT** after finishing root-cause analysis or waiting for client approval!
- Retain rolling **180 days of ICT system logs** securely within Indian jurisdiction. Verify hosting defaults — standard Vercel, Supabase or third-party error-tracker logs do **not** automatically satisfy India log residency!
- Synchronize system clocks via NTP (NPL/NIC-compatible accurate time sources).
- Designate a Point of Contact for CERT-In communications.

### PCI DSS SAQ A (card payments)

- Never receive, transmit, process or store raw card numbers/CVVs on your own servers or logs — use the payment provider's hosted Checkout / embedded iframe / SDK (Razorpay Checkout, Stripe Elements/Checkout).
- Keep front-end scripts minimal and locked down with CSP + integrity monitoring so checkout pages cannot be tampered with (e-skimming / Magecart). Confirm exact SAQ A eligibility with your payment provider.

## Digital accessibility laws worldwide

Accessibility is not just UX — it is enforceable law in major markets:

| Region | Law / standard | Key point |
| --- | --- | --- |
| India | **RPwD Act, 2016**, **GIGW 3.0** & **IS 17802** (2023 amendment) | Government/MeitY material references GIGW 3.0 (WCAG 2.1 AA) and IS 17802; the Supreme Court *Rajive Raturi* ruling held Rule 15(1) ultra vires and directed mandatory accessibility standards (verify status of replacement rules!). Target **WCAG 2.2 AA** as the engineering benchmark, never as a blanket legal certification |
| European Union | **European Accessibility Act (EAA, Directive 2019/882)** — enforceable **28 June 2025** | Covers e-commerce, banking, transport, e-books and digital services sold to EU consumers (aligned with EN 301 549 / WCAG 2.1 AA+); national penalties apply |
| United States | **ADA** (Title II/III) & state accessibility laws | Frequent demand letters/lawsuits targeting inaccessible e-commerce, hospitality and restaurant sites |

**Critical overlay warning:** Automated "accessibility overlay" widgets/plugins do **not** guarantee legal compliance. In 2025, the U.S. FTC issued a final consent order with a **$1 million payment** against overlay vendor **accessiBe** barring unsubstantiated claims that its widget automatically makes sites WCAG-compliant ([FTC press release](https://www.ftc.gov/)). Build real accessibility (`12-accessibility.md`) and publish an honest Accessibility Statement with a contact method and known limitations.

## How to verify

- [ ] Applicable sector row(s) are noted in `PROJECT_BRIEF.md` and `SPEC.md`, with a written note confirming legal/CA review is assigned to the client.
- [ ] All statutory IDs (RERA, FSSAI, GSTIN, CIN, registration numbers, Grievance Officer details) are real, client-confirmed and visibly displayed where required.
- [ ] No fake reviews, misleading "guaranteed" claims, illegal wagering/restricted goods, or unconsented health/finance AI advice appear on the site.
- [ ] If user-generated content exists: Terms, Report button, moderation queue and Grievance Officer workflow are built.
- [ ] For Indian businesses facing CERT-In / DPDP duties: 180-day log retention, NTP sync, region choice and 6h/72h incident contacts are documented in `HANDOVER.md`.
- [ ] No third-party accessibility overlay widget is pitched or installed as a compliance shortcut.
