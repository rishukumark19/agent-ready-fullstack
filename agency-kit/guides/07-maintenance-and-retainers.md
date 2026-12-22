# 07. Maintenance and retainers

A launched website is not a painted wall — frameworks ship critical security patches (like Next.js/React CVEs), SSL/domains/API keys expire, dependencies break, payment APIs change, and backups quietly stop working. Clients assume "I bought it once, so it's your problem forever for free" unless you separate **warranty** from **retainer** in writing.

## Warranty vs Retainer vs New Work

| Category | Duration / Cost | Covers | Does NOT cover |
| --- | --- | --- | --- |
| Launch warranty | e.g. 30 days post-launch, included | Fixing bugs in the **agreed v1 scope** caused by your code | New features, redesigns, third-party API/pricing changes, bugs caused by client editing code/CMS |
| Monthly care / retainer | Recurring monthly fee (billed in advance!) | Dependency & security patches, uptime/error checks, backup verification & quarterly restore drill, minor copy/image tweaks up to X hrs/mo | Major features, redesigns, unused hours rolling over indefinitely, paid SaaS bills |
| Ad-hoc support (no retainer) | Hourly/day rate, best-effort turnaround (NO guaranteed SLA!) | Occasional fixes/tweaks queued behind active retainer/build clients | Priority 2 AM emergencies |

## What happens if a client declines a retainer

Do NOT pressure them — simply send a **2-paragraph written decline acknowledgment** on handover day explaining neutrally:

- The site is handed over healthy and backed up.
- Without periodic security updates, dependency patches, renewal checks and restore drills, vulnerabilities and breakage accumulate over time.
- Ad-hoc fixes later are billed at your standard hourly rate with best-effort scheduling (no guaranteed response SLA).
- This protects you cleanly if they call 11 months later angry that an expired card paused their Supabase DB or a new browser broke something!

## Retainer tiers (structure template)

| Tier | Typical scope | Response target (business hours!) |
| --- | --- | --- |
| Essential Care | Security/dependency updates, uptime & error watch, monthly backup restore check, small content tweaks (up to 1–2 h/mo) | 2 business days |
| Growth Care | Essential + 5–8 h/mo improvements, monthly analytics/CWV/SEO snapshot, priority staging deploys | 1 business day |
| Critical App Support | Agreed SLA window, after-hours on-call fee **priced explicitly**, dedicated staging checks, quarterly security review | Per SLA |

Rules:
- Never promise `"24/7 response"` unless you actually have a paid on-call rotation!
- Explicitly exclude **rollover of unused hours** (or cap at 1 month max) so a client doesn't bank 24 hours and demand a free redesign in month 12.
- Run a short **monthly care report** (uptime %, patches merged, backup test date, 1–2 practical suggestions) — visible value keeps retainers renewed year after year!
- Raise retainer rates transparently on annual renewal with 30 days' notice.
