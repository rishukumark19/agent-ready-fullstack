# 04. Onboarding, access and content

Most project delays happen in week 1 because accounts are missing, passwords arrive in plaintext WhatsApp messages, or the client has zero copy/photos ready. Run this structured onboarding immediately after the deposit clears.

## Kickoff checklist (Day 1)

1. Confirm deposit received and send welcome email (`message-templates.md`).
2. Create the private client folder (`setup-new-client.ps1`) and fill `CLIENT_PROFILE.md`, `SCOPE_AND_QUOTE.md`, `INVOICES_AND_MILESTONES.md`.
3. Create the **separate** client Git repository with `project-kit/` copied in via `setup-new-project.ps1`.
4. Set ONE communication channel (email + weekly summary) and confirm response-time expectations (e.g. business hours Mon–Fri, 24–48 h replies).
5. Book the kickoff call and share `ACCESS_AND_ACCOUNTS.md` + `CONTENT_TRACKER.md`.

## Account creation and access (never take ownership!)

The client registers and pays for every account on their own company email and card, turns on **2FA**, and **invites you as a member/developer** (see `project-kit/ai-docs/guides/22-client-work-and-handover.md`):

- Domain registrar & DNS (Cloudflare)
- Hosting (Vercel Pro / Cloudflare / VPS)
- Database and auth (Supabase Pro)
- Payment gateway (Razorpay / Stripe — warn KYC takes days to weeks!)
- Transactional email (Resend / Postmark) & SMS/WhatsApp (TRAI DLT + Meta verification — warn 1–2 weeks lead time!)
- Google Analytics, Tag Manager, Search Console, Google Business Profile
- Stock photo / paid font accounts (if any)

**Never ask for or accept plaintext passwords over WhatsApp/email!** If a legacy vendor has zero role-invite feature, use a password manager one-time share link and tell the client to rotate it immediately after handover.

## Content collection (stop the "waiting for text" trap!)

Content bottlenecks kill timelines and profitability. Set clear rules:

- Give a **simple checklist** (`CONTENT_TRACKER.md`) with exact slots: headline lengths, service names/prices, high-res photos (min widths), team bios, testimonials (real only!), legal registration IDs (GSTIN/RERA/FSSAI/CIN), contact/hours.
- Set a **hard content freeze date** (e.g. Day 10). Clarify in writing: *"Design and development continue using temporary marked drafts until Day X; if final content arrives late, launch moves day-for-day or extra re-layout charges apply."*
- Confirm **asset rights in writing**: ask the client to confirm they own/licensed every photo, logo, font and text they upload.
- Never publish lorem ipsum or invented prices/reviews to staging links where a client might mistake them for real facts — mark drafts visibly `[CLIENT TO CONFIRM]`.
- If the client is clearly stuck writing copy, offer **copywriting as a paid add-on** (or a structured 30-min interview converted into draft copy for their approval).
