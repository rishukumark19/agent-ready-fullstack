# 06. Acceptance, launch and handover

The final 10% of an agency project is where payment disputes, broken live demos and "wait, why can't I edit that?" emergencies happen. Never treat launch as an informal WhatsApp message.

## Staging acceptance walkthrough

Before requesting final payment or pointing the live domain:

1. Finish `project-kit/ai-docs/checklists/pre-launch.md` on the staging URL.
2. Run a 30–45 minute live walkthrough with the client against `SPEC.md`:
   - Every page & flow on **their actual phone** and laptop.
   - Real prices, addresses, phone numbers, GSTIN/RERA/FSSAI/CIN and legal pages read aloud/confirmed.
   - One live-style end-to-end journey (enquiry / booking / test order + emails received).
   - Client performs common admin tasks **themselves** while you watch (add a holiday, edit a price, cancel a test booking, export CSV).
3. Collect all defects into ONE list. Separate true scope bugs (fix before launch) from brand-new wishes (Phase 2 list).
4. Record signed/emailed confirmation in `ACCEPTANCE_SIGN_OFF.md` (`"Approved for launch on YYYY-MM-DD"`).

## Payment gate before launch & repo handover

- Send the final milestone invoice upon staging acceptance.
- Wait for the payment to **clear in your bank** before:
  - Assigning final production custom domain / live cutover (if contract stipulates payment-before-launch),
  - Transferring the GitHub repository ownership,
  - Issuing the signed copyright assignment confirmation / handover release.
- **Never take a client's domain or live business hostage** if they already paid their deposits and only dispute a minor item — follow your contract's clean dispute/pause process (`08-difficult-client-situations.md`).

## Clean handover checklist

- Deliver `HANDOVER.md` (no passwords, names/owners/costs/rollback/restore steps only!).
- Share a short recorded screen walkthrough (5–10 min Loom/MP4) showing how to run the admin panel / CMS — saves 20 future support calls!
- Transfer Git repo ownership cleanly (`36-migrations-redesigns-and-takeovers.md`) or keep agreed developer seat.
- Rotate any temporary keys/tokens shared during development; remove yourself from accounts no longer covered by a retainer (log date in `ACCESS_AND_ACCOUNTS.md`).
- Confirm written warranty end date (e.g. 30 days bug fixes) and present the optional monthly maintenance retainer (`07-maintenance-and-retainers.md`).
- Ask for a genuine honest review + portfolio permission (only if contract allows & client is thrilled!).
