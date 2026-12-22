# 18. Monitoring and maintenance

A launched site is a running system. Things will break when nobody is looking: a certificate, a quota, a dependency, a third-party API, a database that fills up. The goal is that you hear about it from a monitor, not from the client.

## Rules for the AI

1. Observability is part of the feature, not an extra: every new server entry point logs its outcome and reports unexpected errors.
2. Never log secrets or personal data. Log ids, not contents.
3. Every scheduled job and webhook handler has a way to tell that it ran and whether it succeeded.
4. When fixing a production bug, first reproduce it with a failing test, then fix, then explain the cause in plain language and add a line to "Lessons learned" in `AGENTS.md` if it was caused by an AI mistake.
5. Do not investigate production by connecting an agent to the production database with write access (`09-security.md`).

## What to monitor

| Question | Tool options | Minimum setup |
| --- | --- | --- |
| Is the site up? | [Uptime Kuma](https://github.com/louislam/uptime-kuma) (self-hosted), or a hosted uptime service | Check the home page and one health endpoint every few minutes from outside; alert by email and phone |
| Are users hitting errors? | [Sentry](https://github.com/getsentry/sentry-javascript) | Client and server error reporting with source maps and release tags; alert on new and spiking errors |
| What happened? | Host logs, structured with [pino](https://github.com/pinojs/pino) | JSON logs with request id, user id, action, outcome, duration |
| Is it fast for real users? | Host speed analytics, [web-vitals](https://github.com/GoogleChrome/web-vitals), Search Console | Field Core Web Vitals per page |
| Is the database healthy? | Supabase dashboard reports and advisors | Size, connections, slow queries, checked monthly |
| Did the jobs run? | Cron monitoring (Sentry includes one cron monitor on the free plan), job platform dashboards | Alert when a scheduled job misses a run |
| Is anyone using it? | [Plausible](https://github.com/plausible/analytics), [Umami](https://github.com/umami-software/umami), [PostHog](https://github.com/PostHog/posthog) | Traffic and conversion events |
| What will it cost? | Billing dashboards | Budget alerts on every usage-based service |

Sentry's free Developer plan covers one user and includes 5,000 errors, one uptime monitor and one cron monitor ([Sentry pricing](https://sentry.io/pricing/)), which is enough to start on a small site. For Next.js, the Sentry wizard configures source map upload during production builds so stack traces are readable ([Sentry source maps](https://docs.sentry.io/platforms/javascript/guides/nextjs/sourcemaps/)).

Privacy note: by default the Sentry Next.js SDK sends the user's IP address and request data such as bodies and query parameters, filtering only values whose keys match a built-in denylist ([Sentry Next.js docs](https://docs.sentry.io/platforms/javascript/guides/nextjs/)). Review the data-scrubbing options, mask inputs in session replay, and mention error tracking in the privacy policy.

## Health endpoint

One route, for the uptime monitor, that returns 200 only if the app can do its basic job (for example, a trivial database query succeeds). It returns no version numbers, secrets or internal details, and is cheap enough to call every minute.

## Alerts that are worth having

Alert on things a human must act on. Too many alerts are ignored, which is the same as none.

- Site or health endpoint down for more than a few minutes.
- New error type in production, or error rate spike.
- Payment webhook failures.
- Scheduled job missed.
- Sign-up or checkout rate drops to zero during business hours.
- Database or storage nearing plan limits.
- Spend exceeding budget.
- Domain or certificate expiring within 30 days.

Send alerts somewhere you actually look: phone notifications, not a mailbox filter.

## Logging rules

- Structured, one event per line, with a level (`error`, `warn`, `info`).
- Always include: timestamp, request id, route or action, user id if signed in, outcome, duration.
- Never include: passwords, tokens, API keys, cookies, card data, OTPs, full request bodies, or personal data beyond an id.
- Sanitize user-controlled strings before they go into logs, so a user cannot forge log lines.
- Security events get their own clear entries: sign-in success and failure, permission denied, role changes, password resets, payment state changes, admin actions.
- Know how long the host keeps logs. If you need longer, ship them to a log service.

An audit log for important business actions (who changed what, when) belongs in the database, not only in the logs.

## Backups and recovery

- Automatic daily database backups on a paid plan; point-in-time recovery when losing a day of data would be unacceptable ([Supabase production checklist](https://supabase.com/docs/guides/deployment/going-into-prod.md)).
- Test a restore before launch and at least twice a year. Write the steps and the time it took into `HANDOVER.md`.
- Uploaded files need a backup plan too; database backups do not include object storage contents.
- Code is backed up by git on the remote. Environment variables are not: keep an encrypted record in a password manager.
- Decide with the client: how much data loss is tolerable, and how long the site may be down. Those two answers decide the plan you need.

## Maintenance calendar

| When | Task |
| --- | --- |
| Continuously | Merge security updates after CI passes; respond to alerts |
| Weekly | Review dependency update pull requests; glance at error tracker and uptime |
| Monthly | Review errors, performance and Search Console; check database size and slow queries; check costs against budget; review who has access to each account |
| Quarterly | Minor and major framework upgrades as planned tasks; run the security checklist again; rotate long-lived secrets; test a backup restore; re-run accessibility and performance audits; check for broken links |
| Yearly | Domain renewal and payment method; review plans and providers; refresh legal pages; remove unused services and features |

Staying current is security work: critical framework vulnerabilities such as CVE-2025-55182 were fixed in patch releases that only help sites that update ([React advisory](https://react.dev/blog/2025/12/03/critical-security-vulnerability-in-react-server-components)). Node.js versions also reach end of life on a published schedule ([Node.js release schedule](https://github.com/nodejs/Release)); plan runtime upgrades before that date.

Supabase is replacing its legacy `anon` and `service_role` keys with publishable and secret keys, with deprecation of the legacy keys planned for early 2027 ([Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)). Projects still on legacy keys should schedule the switch.

## Handling an incident

1. Acknowledge: tell the client you know and are on it.
2. Stabilise first: roll back the last deployment, disable the broken feature, or put up a maintenance message. Diagnosis comes second.
3. Find the cause from the error tracker and logs. Reproduce it.
4. Fix with a test that fails before and passes after.
5. Deploy, verify, confirm with the client.
6. Write five lines: what happened, impact, cause, fix, prevention. Keep them in `ai-docs/project/DECISIONS.md` or an incidents file.

If personal data was exposed, follow the breach steps in `09-security.md` and `20-legal-and-privacy.md`; notification clocks start when you become aware.

## Working with AI on production bugs

Give the agent: the exact error message and stack trace, the release or commit, the steps to reproduce, what changed recently, and the relevant log lines with personal data removed. Ask for the cause and evidence before any fix. An agent that changes code until the symptom disappears has usually hidden the bug rather than fixed it.

## How to verify

- [ ] A deliberate test error appears in the error tracker with a readable stack trace and the right release.
- [ ] Taking the site down (or pointing the monitor at a bad URL) triggers an alert on your phone.
- [ ] Logs for one request can be found by its request id and contain no secrets or personal data.
- [ ] A backup restore has been performed and documented.
- [ ] The maintenance calendar has an owner and dates.
