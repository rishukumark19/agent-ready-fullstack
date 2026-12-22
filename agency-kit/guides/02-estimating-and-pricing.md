# 02. Estimating and pricing

AI makes writing individual components faster — it does **NOT** make discovery, client feedback loops, waiting for logos, DNS/KYC/DLT setups, testing on real phones, payment webhooks, security hardening, fixing edge cases or handover disappear. Price the **total delivery effort and risk**, not just coding hours.

## Hidden work checklist (always include in your estimate!)

| Often forgotten item | Realistic extra effort |
| --- | --- |
| Admin panel / staff view / settings / holidays / roles | Often 40–100% as big as the public site! |
| Authentication, password reset, MFA, email verification, SMTP | Always budget separately |
| Payments (Razorpay KYC review pages, webhooks, refunds, disputes, GST PDF invoices, test→live switch) | Major hidden block |
| Notification lead times & setup (Resend DNS, TRAI DLT SMS, Meta WhatsApp templates) | Setup + back-and-forth with client docs |
| Content entry & image cropping (if client gives a messy Drive folder or Word doc) | Explicitly cap or charge extra! |
| Migrations (WordPress export, 301 redirect map, DNS export, old user imports) | Never "free with redesign" |
| Hardening (security review, 2-user RLS test, 360 px mobile, a11y, CWV, SEO, legal pages check) | 15–25% of build time |
| Client communication, revision rounds, staging walkthrough & training session | 15–20% overhead |
| Buffer for unknowns & third-party bugs | 20–30% on fixed-price custom builds |

## Pricing models

| Model | Best for | Protect yourself with |
| --- | --- | --- |
| Fixed price (milestone-based) | Well-defined brochure sites, clearly specced v1 builds | Locked `SPEC.md`, exact revision count (e.g. 2 rounds), written change-request clause, kill fee |
| Phased fixed price (v1 → v2) | Big custom platforms (booking, e-commerce, marketplace) | Quote Phase 1 (public + core MVP) firmly; give ballpark range for Phase 2 |
| Time & materials / weekly sprint | Evolving products, inherited messy codebases, unclear specs | Weekly cap, written timesheet/demo every Friday, pre-paid weekly/bi-weekly block |
| Productized package | Repeatable niches (e.g. salon booking starter, clinic site) | Strict included list + paid add-ons menu |
| Retainer (`07-maintenance-and-retainers.md`) | Post-launch updates, patching, backups, minor tweaks | Monthly hours cap (no unlimited rollover!), separate billing for big new features |

## Rules for safe pricing

1. **Separate your build fee from third-party running costs.** Domain, Vercel Pro, Supabase Pro, Resend, WhatsApp/SMS balance, Google Maps, stock photos, paid fonts and gateway transaction fees are paid **directly by the client** on the client's card/account.
2. **Never give a binding quote on a WhatsApp call.** Give a wide ballpark verbally if pushed ("₹X to ₹Y depending on admin/payments"), then send a written itemized quote after reviewing `SPEC.md`.
3. **Never quote AI-tool savings away as a 70% discount.** Clients pay for working, secure, maintainable outcomes and accountability — not keystrokes.
4. **Offer Good / Better / Best options** when a client has budget tension: cut features (e.g. WhatsApp `wa.me` link instead of full Cloud API in v1; Shopify instead of custom e-commerce), **never** cut security, backups, RLS, testing or legal basics!
5. **Quote validity window:** every proposal expires in 14–30 days so old quotes can't be revived 8 months later at outdated rates/scope.
6. **Price add-ons clearly:** extra language, extra revision round, copywriting, photography, data entry beyond N products/items, rush/weekend delivery (+25–50% fee!).

## Standard milestone schedule (example)

- Small site (< 3 weeks): **50% advance** to reserve slot & start, **50% before live launch / repo handover**.
- Medium/large build (4–12 weeks): **40% advance**, **30% at Phase 4/5 staging milestone** (core working flow on preview), **30% at acceptance before final launch & code transfer**.
- Rule: never start work before the advance clears, and never push to production / transfer final source repo before the final milestone clears (unless contract specifies otherwise with trusted enterprise PO terms).
