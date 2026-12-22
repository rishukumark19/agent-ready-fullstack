# Agency prompts (PRIVATE)

Use these inside your **private client folder** (created with `setup-new-client.ps1`), NOT inside a client's Git repo.

## 1. Qualify a lead & list missing questions

```
Read agency-kit/AGENTS.md and agency-kit/guides/01-leads-and-discovery.md.
Here are raw notes from a potential client (no secrets or real customer PII):
<paste notes>

Give me:
1. Recommended blueprint(s) from project-kit/ai-docs/blueprints/.
2. Every interface likely needed (public, customer, staff, admin, super-admin).
3. Red flags or sector/legal traps (India + global).
4. The exact 8–12 discovery questions I must ask BEFORE quoting.
5. Good / Better / Best scope options to protect budget without dropping security.
```

## 2. Sanity-check an estimate before quoting

```
Read agency-kit/guides/02-estimating-and-pricing.md and project-kit/ai-docs/checklists/completeness.md.
Review this draft scope and estimate:
<paste scope & my hours/price>

Tell me every hidden task, edge case, lead-time bottleneck (KYC, DLT, WhatsApp templates, DNS, migrations, content entry) or admin-panel task I forgot to price, and suggest realistic contingency buffers and milestones.
```

## 3. Draft a calm Change Request reply

```
Read agency-kit/guides/05-communication-and-change-control.md and agency-kit/message-templates.md.
Client asked: "<paste request>"
Original agreed scope summary: <paste relevant SPEC lines>
My rough effort to add it: <X hours/days, Y amount>

Draft the 3-option Change Request reply (add / swap / Phase 2), neutral and friendly, plus the entry to add to CHANGE_REQUESTS.md.
```

## 4. Audit a client-supplied contract / brief for traps

```
Read agency-kit/guides/03-proposals-contracts-and-payments.md and agency-kit/guides/09-requests-to-refuse-and-ethics.md.
Flag practical business/delivery risks in this text (remember: orientation only, I will have a lawyer review final terms):
<paste anonymized terms>

Look specifically for: IP/Section 17-19 issues, background kit ownership, unlimited revisions/liability, >45-day payment terms, vague acceptance, guarantees I can't control, AI confidentiality conflicts, and unethical/unlawful requests.
```

## 5. Turn rough call notes into a written recap

```
Read agency-kit/AGENTS.md. Turn these rough call notes into:
1. A 6-line client confirmation email ("reply YES if accurate").
2. Action items split into "Client owes" vs "Agency owes" with dates.
3. Entries to append to COMMUNICATION_LOG.md and CHANGE_REQUESTS.md (if new scope appeared).
Mark any ambiguity explicitly as ASSUMPTION.

Notes: <paste>
```

## 6. Draft a difficult client reply

```
Read agency-kit/guides/08-difficult-client-situations.md and agency-kit/message-templates.md.
Situation: <ghosting / late content / haggling / unpaid invoice / hostile message / Lighthouse 100 complaint / chargeback>
Facts & dates: <paste verified timeline>

Draft two calm, firm, non-defensive reply options (short WhatsApp + formal email), protecting my boundaries and offering clear next steps. Do not escalate emotionally or invent legal threats.
```

## 7. Prepare an incident update & post-mortem

```
Read agency-kit/guides/10-incidents-and-client-communication.md.
Incident facts (no secrets or PII): <timestamps IST/UTC, what broke, what was done, known vs unknown data impact>

Draft:
1. Immediate client status update (honest, no false reassurances).
2. Checklist of legal clocks to flag to client/lawyer (CERT-In 6h, DPDP/GDPR 72h if applicable).
3. Draft 48-hour post-incident note once confirmed resolved.
```
