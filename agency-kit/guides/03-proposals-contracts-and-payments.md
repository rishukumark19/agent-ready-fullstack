# 03. Proposals, contracts and payments (India + general)

This guide is practical business orientation — **NOT legal or tax advice**. Have a qualified lawyer draft/review your master services agreement (MSA) and a CA verify your GST, TDS and income-tax filings.

## What every written proposal & contract must cover

Even a clean 2–4 page agreement signed electronically (or confirmed clearly by email + deposit invoice — e-contracts are generally valid in India under Section 10A of the IT Act, 2000, though formal e-sign/stamped agreements are safer for large sums) beats a handshake:

1. **Exact scope & deliverables:** reference `SPEC.md` version/date, page list, interfaces (public / customer / staff / admin), device/browser support.
2. **Explicit exclusions (Non-goals):** copywriting, photography, paid fonts/stock, ongoing SEO rankings, DLT/KYC fees, unlimited revisions, post-warranty changes.
3. **Revision rounds & feedback SLA:** e.g. 2 consolidated rounds per milestone; client replies within X business days (delays shift timeline automatically!).
4. **Change requests:** anything outside `SPEC.md` requires a written quote, timeline impact and approval before work starts.
5. **Payment terms & pause clause:** milestone amounts, due date (e.g. 7–15 days, NEVER over 45 days for MSEs!), late-payment interest, right to pause work/staging if overdue.
6. **Client obligations & content deadline:** client supplies accurate text, logos, photos, statutory IDs (RERA/FSSAI/GSTIN/CIN), legal pages and warrants they own rights to supplied assets.
7. **Dormant project / kill fee:** if the client goes silent for 30+ days, milestone invoices remain payable and restart incurs a re-scheduling fee (or project closes cleanly with work delivered to date).
8. **Third-party accounts & running costs:** client creates and pays for domain, hosting, DB, email, SMS, payment gateway, stock and fonts.
9. **IP ownership & assignment (CRITICAL in India!):**
   - Under **Section 17 of the Copyright Act, 1957**, the creator/agency is the **first owner** by default for commissioned work ("contract for service"), NOT the client merely because they paid!
   - Transfer ownership cleanly **upon full and final payment** via a written **Assignment clause** meeting **Section 19** — explicitly naming rights assigned, **territory** (worldwide — if omitted, Indian law defaults to India only!), and **duration** (perpetual — if omitted, Indian law defaults to **5 years**!).
   - **Carve out background IP:** your agency keeps ownership of reusable tools, starter boilerplates, `project-kit/` and internal libraries, granting the client a perpetual license to use them inside their delivered project.
   - Open-source packages remain under their respective licenses (MIT, Apache, etc.).
10. **Warranty, maintenance & limitation of liability:** define warranty (e.g. 30 days bug fixes for agreed scope — NOT new features, NOT client-edited CMS breaks, NOT third-party API changes); cap total agency liability (commonly limited to fees paid under the project, excluding indirect/lost-profit damages, subject to local law); disclaim guarantees on SEO rankings, sales, ad performance or 3rd-party outages.
11. **AI-assisted development disclosure & confidentiality:** disclose that AI coding tools may assist development; promise never to feed client confidential business data/customer PII into training-enabled consumer tools without written consent (`11-running-the-practice.md`).
12. **Termination, portfolio rights & dispute resolution:** kill-fee terms if cancelled mid-way, right to showcase non-confidential screenshots (or NDA opt-out!), governing law & city jurisdiction (e.g. courts of Bengaluru, Karnataka), simple escalation/arbitration path.
13. **Acceptance criteria:** staged preview reviewed against `SPEC.md`; "deemed acceptance" after X business days if no written defects reported (confirm enforceability with lawyer).

## India billing, tax and MSME payment rules (check with your CA!)

### MSMED Act, 2006 (for Udyam-registered Micro & Small agencies)

- **Section 15:** buyers must pay within **45 days** max (if written agreement exists) or **15 days** (without written agreement) from acceptance/deemed acceptance. Contracts stipulating 60/90 days are invalid past 45 days.
- **Section 16:** delayed payments legally attract **compound interest at 3× RBI bank rate** with monthly rests (non-deductible expense for the buyer!).
- **Tax disallowance for buyers:** originally enacted as **Section 43B(h)** of the Income-tax Act, 1961 (and carried into the Income-tax Act, 2025 framework — confirm exact current section reference with CA): unpaid MSE invoices overdue past Section 15 timelines at financial-year-end (31 March) are disallowed as a tax deduction for the buyer until actually paid! Mentioning Udyam status on your invoice + contract gently nudges corporate clients to pay on time.

### GST for web/software agencies

- **Registration threshold:** generally **₹20 lakh** aggregate annual turnover for services (₹10 lakh in special-category states; PAN-India including exports). Voluntary registration is common earlier if serving B2B/export clients.
- **Standard rate & SAC:** IT/web design/software services generally attract **18% GST** (9% CGST + 9% SGST intra-state; 18% IGST inter-state). Common SAC codes: `998313` / `998314` (IT consulting/design & development) — confirm the exact SAC for your work with your CA. 4-digit HSN/SAC up to ₹5 Cr turnover; 6-digit above ₹5 Cr on B2B invoices.
- **Invoice fields (CGST Rule 46):** legal name, address, GSTIN, unique sequential FY serial (max 16 chars), date, buyer details/GSTIN/Place of Supply, SAC, taxable value, tax split, reverse charge flag, signature (`27-ecommerce.md`).
- **Export of services (Section 2(6) IGST Act):** zero-rated (**0% GST**) when supplier is in India, recipient & place of supply are outside India, payment is received in **convertible foreign exchange** (overseas billing address alone != export!), and not distinct establishments of the same entity. File **LUT (FORM GST RFD-11)** annually before exporting without paying 18% IGST upfront. Note on bank realization: confirm **FIRA / bank advice vs physical FIRC** with your payment rail & AD bank, and **do NOT blindly default RBI purpose code `P0802`** for every website/SaaS — `P0802` covers software consultancy/implementation *other than cases covered by SOFTEX*; confirm exact code with your bank + CA.
- **GST e-invoicing (>₹5 Cr) & IRP 30-day rule (≥₹10 Cr):** Notification 10/2023-CT triggers e-invoicing above **₹5 Cr** aggregate turnover; from **1 April 2025**, businesses ≥₹10 Cr face a **30-day IRP reporting cap**. Never confuse an IRP signed QR with a UPI payment QR!
- **Pass-through costs (CGST Rule 33 — Pure Agent):** if you occasionally pay a domain/SaaS vendor strictly on the client's behalf at exact cost with NO markup, itemized separately, with contractual pure-agent authorization and title belonging solely to the client, verify with your CA before excluding it from GST. Better yet: have the client pay vendors directly on their own card!

### TDS and presumptive tax (check Income-tax Act, 2025 §393 with CA!)

Starting **1 April 2026**, verify familiar TDS labels against **Income-tax Act, 2025 §393** alongside legacy 1961 citations:

- **Contractor** (legacy **194C** / §393 row 6(i)): **₹30,000 single / ₹1,00,000 aggregate** (1% Ind/HUF, 2% others).
- **Professional / technical fees** (legacy **194J** / §393 row 6(iii)): threshold **₹50,000/year** (updated Budget 2025); typically **10%** professional / **2%** qualifying technical. Never blanket-label all web invoices "2%" or "1%" — reconcile Form 16A, gross invoice, bank deductions and net receipt separately!
- **E-commerce operator** (legacy **194-O** / §393 row 8(v)): generally **0.1%** (ind/HUF exception up to ₹5L with PAN/Aadhaar).
- **Section 44ADA (eligible individual/partnership professionals):** presumptive taxation allowing 50% deemed profit up to **₹50 lakh** base / **₹75 lakh** enhanced limit (when ≥95% receipts are digital). Confirm eligibility for your exact activity with your CA.
- **International clients:** invoice with bank SWIFT / Wise / Stripe / Razorpay International details; reconcile gross invoice, FX rate, intermediary deductions and net credit with FIRA/remittance proof.

## Red flags in client-supplied contracts

- Unlimited revisions, "satisfaction guaranteed", or subjective acceptance without spec.
- Payment "when the client's funding closes" or "after sales hit ₹X".
- Broad unlimited indemnity / liability ("agency covers ALL losses forever").
- Non-compete clauses preventing you from serving other clients in the same city/industry.
- Transferring ownership of your reusable `project-kit/` or internal boilerplates.
- Assigning copyright before payment clears.
