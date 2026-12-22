# Release evidence checklist (the 10 high-value proof gates)

Reading code or getting a green build is not release evidence. Before launching any client app that handles accounts, bookings, money or private data, prove each gate below with a real run on an isolated staging/preview environment.

## The single highest-value release gate

Run **one end-to-end rehearsal** using:
- A client-owned **test** merchant account (never live keys, never agency keys!)
- **Two** separate test tenants / users
- **One** duplicate payment webhook event
- **One** revoked staff account (session still open!)
- **One** timed restore onto clean infrastructure

## 10 release-evidence acceptance gates

- [ ] **1. Feature flags and kill switches:** Flip checkout/booking/AI off in staging — verify the server rejects new writes, existing order/booking status stays readable, the toggle writes an audit log entry, and recovery steps are documented (hiding a button in the UI is NOT a kill switch).
- [ ] **2. Currency, tax, partial refunds and reconciliation:** Test integer minor-unit math across discount allocation, tax rounding, **two partial refunds**, gateway fees (note Razorpay does NOT reverse payment fees!), settlement FX, and credit notes. Verify daily reconciliation catches an artificial mismatch.
- [ ] **3. Real email deliverability and inbox owner:** Confirm who owns the destination inbox for contact/enquiry forms (a classic silent failure!). Send real auth + order emails to Gmail and Outlook; verify aligned SPF/DKIM/DMARC reporting and separate transactional vs marketing sender streams.
- [ ] **4. Windows / WSL2 clean-clone parity:** Test clean clone inside WSL2 Linux filesystem (or Docker) — check case-sensitive import paths, LF line endings on shell scripts, and local DB start matching CI.
- [ ] **5. Angular zoneless/signals (if Angular) or Next.js Server Action boundary (if Next.js):**
  - *Next.js:* verify auth + tenant checks inside every Server Action directly (layout guards don't protect actions!), test unexpected `Origin`/host rejection, and test **two sequential users** on deployed preview to prove zero RSC/cache/`Set-Cookie` leaks.
  - *Angular SSR:* inspect raw SSR HTML for `TransferState` leaks across requests, verify no process-global mutable singletons, test zoneless change detection with 3rd-party widgets and hydration.
- [ ] **6. Supabase Auth, SMTP and redirect lockdown:** Exercise sign-up/reset rate limits behind the real proxy; verify redirect URL allowlist rejects external domains; confirm template/SMTP changes require review and alert on unexpected edits.
- [ ] **7. Telemetry allowlist (no PII/secret leaks):** Verify logs, error tracking, session replays and analytics log from a **field allowlist** — NOT a secret-name denylist — so OTPs, cookies, payment payloads, health notes and raw AI prompts are never captured.
- [ ] **8. Recovery, portability and erasure replay:** Restore an off-site backup onto a clean environment (Postgres + Storage objects + auth config + redirects + provider settings + jobs). Measure actual RPO/RTO. Keep minimal erasure tombstones so deleted users do NOT silently reappear after restore. Have a **second operator** execute the runbook.
- [ ] **9. Booking concurrency & calendar math (if booking):** Two simultaneous requests for the last slot (only one commits); test reschedule conflict rollback, expired hold + late payment webhook, local wall-clock display, recurring events and DST boundary.
- [ ] **10. Tenant boundaries outside SQL:** Repeat the two-tenant test against **Storage objects & signed URLs** (remember signed URLs stay usable until expiry!), CSV/PDF exports, queues/background jobs, scheduled tasks, caches and search indexes. Verify a removed/suspended member's **next** mutation/file request fails immediately even with an open JWT.

## Clean-clone CI command contract (adapt scripts to your repo)

```bash
corepack enable && pnpm install --frozen-lockfile && pnpm exec supabase start && pnpm exec supabase db reset --local && pnpm exec supabase test db && pnpm run test:integration && pnpm exec playwright install --with-deps chromium && pnpm run test:e2e && pnpm run build
```

## Record evidence

| Gate | Date | Commit / env | Result (pass / fail / n/a) | Evidence link or command output |
| --- | --- | --- | --- | --- |
| 1–10 | | | | |
