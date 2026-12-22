# 11. Running the practice

A checklist for the business side behind your builds — so growth doesn't collapse into chaos, IP disputes or tax surprises.

## Reusable kit vs client IP

- Keep **this master folder** (`working with AI docs`) clean and free of client names, data, screenshots or secrets.
- Put your private client notes in a separate folder (`C:\agency-clients\<client>\`) via `setup-new-client.ps1`.
- Put each client's code and copy of `project-kit/` in its own dedicated Git repository — **never share databases, Supabase projects, API keys, buckets or env vars between clients!**
- After every project, spend 15 minutes feeding reusable lessons (bugs caught, better prompts, edge cases) back into the master `project-kit/` or `agency-kit/` — without copying client-specific code/data!

## Hiring freelancers or subcontractors

Before giving any contractor repo or staging access:

1. Signed **Contractor Agreement** containing: confidentiality (NDA), **written Copyright Assignment (Section 19, Copyright Act 1957 — worldwide, perpetual!)** so *you* legally own the work you assign to the client, and prohibition on reusing client code/data publicly.
2. Least-privilege access ONLY (dev branch + staging env — **never** production DB, live Razorpay, client domain registrar or billing!).
3. Disable/revoke access and rotate shared dev keys the day the task ends.
4. Review every contractor PR with the same `code-review.md` and `security.md` standards — you remain accountable to the client!
5. Track GST/TDS obligations if paying Indian contractors (`Section 194C` / `194J`, confirm with CA).

## AI tool confidentiality & policies

- Use paid commercial/business API or coding-tool tiers with **training opt-out** enabled for client work whenever possible — check each vendor's privacy policy before enabling!
- Disclose AI-assisted development clearly in proposals/contracts (`03-proposals-contracts-and-payments.md`).
- **Hard rule:** NEVER paste client production DB rows, customer emails/phones, Aadhaar/PAN, clinic notes, signed contracts, passwords or live `.env` values into AI chats or coding agents.
- Be honest about AI-generated images/copy copyright limits (`project-kit/ai-docs/guides/39-content-assets-and-licensing.md`).
- Check your insurance/client enterprise MSAs — some regulated enterprise clients explicitly prohibit specific AI coding tools!

## Finances, accounting and risk hygiene

- **Separate business bank account** from personal spending (makes GST, TDS, profit and audits 10x easier!).
- Maintain a **tax reserve** (e.g. set aside GST collected immediately in a separate account — GST is NOT your income! — plus advance income-tax buffer).
- Keep clean records for every invoice, vendor bill, bank statement, **FIRC/FIRA** (international exports!), **annual GST LUT filing** (before 1 April), and **Udyam registration** if eligible.
- Reconcile TDS deducted by clients against **Form 26AS / AIS** every quarter.
- Keep **off-site backups** of your own agency records, contracts, signed `ACCEPTANCE_SIGN_OFF.md` PDFs and invoices (at least 6–8 years per Indian tax/statutory rules — confirm retention period with your CA!).
- **Capacity cap:** never overbook overlapping launches in the same week; schedule 20% buffer for surprises, illnesses and retainers.
- **Professional review:** pay a lawyer once for a reusable MSA + Contractor Agreement + Privacy Policy checklist, and build a relationship with a tech-literate CA before crossing ₹20 lakh turnover or accepting foreign clients.

## Portfolio & growth ethics

- Ask permission in writing before showing a client's logo, screenshot or metrics in your portfolio or case study (respect NDAs!).
- Only publish truthful, verified metrics ("Reduced mobile LCP from 5.2 s to 1.8 s", not fabricated "Boosted revenue 400%").
- Keep a clean off-boarding relationship even when a project ends — polite ex-clients send referrals and come back for Phase 2!
