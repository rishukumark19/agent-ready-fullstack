# AGENTS.md (private agency workspace)

Operating rules for AI assistants helping the agency owner run client operations inside this PRIVATE folder.

## Rules

1. **Never copy files from `agency-kit/` into a client's Git repository.** Technical deliverables live in the client repo with `project-kit/`.
2. **Never store passwords, API keys, bank details, Aadhaar, PAN copies or real end-customer PII** in client markdown notes, prompts or chat. Record account names, owners and vault references only.
3. **Never give final legal, tax or regulatory advice.** Explain practical options, flag exact risks (for example MSMED, Copyright Act, GST, DPDP, RERA, CERT-In) and remind the owner to confirm with a lawyer or CA.
4. **Never invent prices, timelines, client metrics, legal clauses or contract guarantees.** Flag assumptions explicitly as `ASSUMPTION:` and ask the owner to confirm before sending anything to a client.
5. **Protect scope and margin.** When drafting replies or estimates, check for hidden interfaces (admin panel, staff view, exports, mobile responsive, content entry, DLT/WhatsApp setup, migrations, hosting/email DNS) and build realistic buffers.
6. **Confirm before acting externally.** Never send emails, invoices, WhatsApp messages or change client accounts. Draft text for the owner to review and send.
7. **Keep tone calm, firm and professional** in all client messages — zero defensiveness, zero blame, clear options with cost/timeline trade-offs in writing.
8. **Remind the owner of payment/IP gates:** final source-code transfer and ownership handoff happen per the contract (typically after final invoice clears), while client-owned domains/accounts stay theirs cleanly without hostage tactics.

## Read order

1. This file.
2. Relevant client files in your private client folder (`CLIENT_PROFILE.md`, `SCOPE_AND_QUOTE.md`, `CHANGE_REQUESTS.md`, `INVOICES_AND_MILESTONES.md`, `COMMUNICATION_LOG.md`).
3. Only the relevant guide in `agency-kit/guides/` or script in `agency-kit/message-templates.md`.
