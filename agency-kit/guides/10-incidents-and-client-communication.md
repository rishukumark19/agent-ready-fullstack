# 10. Incidents and client communication

When a live site goes down, a payment breaks or a key leaks, **how fast and honestly you handle the first 2 hours** matters more than perfection. Silence makes clients assume the worst; guessing root causes publicly destroys trust.

## First-response sequence

1. **Triage severity:**
   - **SEV-1 (Critical):** site completely down, payments failing/double-charging, suspected data breach/leaked key, active defacement. Drop non-urgent work immediately.
   - **SEV-2 (Major):** key secondary flow broken (e.g. emails delayed, booking calendar glitch) with workaround.
   - **SEV-3 (Minor):** visual typo, small admin bug. Fix in normal cycle.
2. **Stabilize BEFORE investigating:** roll back the last deploy if it correlates (`17-deployment-and-go-live.md`). If a key leaked, **rotate it immediately** (before rewriting git history!). Preserve logs — do NOT wipe evidence!
3. **Know the legal clocks (flag to client + lawyer immediately for real breaches!):**
   - **CERT-In Directions, 2022 (India):** specified cyber incidents must be reported to CERT-In within **6 hours** of noticing or being brought to notice (client's designated PoC/lawyer handles filing with your factual timeline).
   - **DPDP Rules 2025 (India) — Rule 7:** notify affected users without delay and submit detailed report to Data Protection Board within **72 hours** of becoming aware.
   - **GDPR Article 33 (EU/UK):** notify supervisory authority within **72 hours** where risk exists.
   *(Your job as agency: alert the client in writing immediately, preserve logs, never conceal a breach, and provide exact technical facts without speculating on legal liability!)*
4. **Update the client clearly (every 30–60 min during SEV-1):**
   - What is affected,
   - What you are doing right now,
   - Whether customer data or payments appear affected ("investigating" — NEVER promise "nothing leaked" until verified!),
   - Next update time.
5. **Post-incident note (within 48 hours):**
   - Timeline (UTC + IST), root cause in plain language, exact impact, permanent fix deployed, and the guardrail added so it won't happen again (test, alert, quota, rollback step).

## Boundary reminders

- Never touch production databases destructively during panic debugging without a fresh backup and explicit client approval.
- Never blame the hosting provider or client casually before confirming logs.
- Check whether the incident is covered by your retainer/warranty or is caused by third-party outage / unauthorized client edit (billable investigation if outside warranty — handle compassionately during the outage, clarify billing calmly *after* service is restored!).
- Consider **cyber / professional indemnity (E&O) insurance** once handling larger e-commerce, clinic, SaaS or enterprise retainers.
