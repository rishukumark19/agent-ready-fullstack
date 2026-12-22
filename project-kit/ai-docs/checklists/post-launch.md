# Post-launch checklist

Phase 8 smoke test and Phase 9 follow-up. Launch is the start of the product's life, not the end of the work.

Rule for the AI: you may prepare, check and report. Changes to production (deploys, rollbacks, environment variables, DNS) need the owner's explicit approval each time.

## Within the first 15 minutes: smoke test on the real domain

- [ ] The home page loads over HTTPS on the canonical domain; the other form (`www` or apex) redirects.
- [ ] Sign up with a new real email; the verification email arrives; sign in and sign out work.
- [ ] The single most important journey works end to end.
- [ ] A payment in live mode succeeds and is recorded, when the product takes payments. Refund it.
- [ ] A form submission arrives where it should.
- [ ] A missing URL shows the 404 page.
- [ ] The site works on a phone on mobile data.
- [ ] No errors in the browser console on the key pages.

If the main journey is broken: roll back first, investigate second.

## Within the first hour

- [ ] Error monitoring shows no new unhandled errors.
- [ ] Server and database logs show no repeated failures or permission errors.
- [ ] Webhooks are being received and return success.
- [ ] Scheduled jobs ran, or are scheduled correctly.
- [ ] Response times and database load look normal.

## Within the first day

- [ ] Sitemap submitted in Google Search Console and Bing Webmaster Tools; domain ownership verified.
- [ ] Old domain or old URLs redirect correctly; no crawl errors from the redirects.
- [ ] Link previews tested in the messaging apps the audience uses.
- [ ] Business listings and social profiles point to the new site.
- [ ] A release tag marks the launched commit.
- [ ] The owner and client know how to report a problem and who responds.

## Daily for the first week

- [ ] Errors: new issues triaged; anything touching auth, payments or data fixed first.
- [ ] Uptime and response time.
- [ ] Sign-ups and form submissions: look for spam and abuse patterns.
- [ ] Costs: usage on every paid service against the expected numbers.
- [ ] Email deliverability: bounces and spam complaints.
- [ ] Real-user performance data once enough visits exist.
- [ ] User feedback collected in one place and turned into tasks.

## Before the engagement or the launch phase is closed

- [ ] `HANDOVER.md` complete and accepted.
- [ ] Access reviewed: remove accounts and keys that are no longer needed; rotate anything shared during the build.
- [ ] Temporary launch settings removed (verbose logging, test users, feature flags left on).
- [ ] Maintenance rhythm agreed and in a calendar: weekly dependency updates, monthly restore test and access review, renewals.
- [ ] Lessons written into `AGENTS.md` "Lessons learned" and the master copy of the kit.

## Ongoing calendar

| When | What |
| --- | --- |
| Weekly | Review and merge dependency update pull requests after CI; check error monitoring |
| Monthly | Test a backup restore; review who has access; check costs; run Lighthouse on key pages |
| Quarterly | Run `checklists/security.md` again; review third-party scripts; check framework support status |
| Yearly | Domain and certificate renewals; review privacy policy and terms; review whether each paid service is still needed |
| On every security advisory for the framework or host | Patch within a day when it is critical |
