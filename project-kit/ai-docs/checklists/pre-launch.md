# Pre-launch checklist

Phase 7 gate. Every line is ticked, or waived by the owner in writing with the reason recorded in `ai-docs/project/DECISIONS.md`. Do it on the staging or preview deployment first, then repeat the production-specific lines on the real domain.

Rule for the AI: do not tick a line from memory. Each tick needs something you looked at today: a command output, a URL you loaded, a dashboard setting the owner confirmed. Lines only the owner can check (dashboards, billing, legal approval) are listed as questions for the owner.

## Scope and content

- [ ] Every feature in `SPEC.md` version 1 is built, or moved out of scope with the owner's agreement.
- [ ] All text is final and approved; no lorem ipsum, placeholder images, test names, sample prices or invented facts.
- [ ] Contact details, addresses, prices, registration and tax numbers are correct and confirmed by the owner or client.
- [ ] Spelling and grammar checked on every page.
- [ ] Favicon, app icons and social share image are in place.
- [ ] Custom 404 and error pages exist and look right.
- [ ] Every link and button goes somewhere real; no dead links.

## Quality

- [ ] CI is green on the commit being launched.
- [ ] End-to-end tests for the main journeys pass against the preview deployment.
- [ ] Manual test on a real phone and a laptop: Chrome, Safari, Firefox, Edge.
- [ ] Forms tested with valid, invalid and empty input; success and failure messages are clear.
- [ ] Tested on a slow connection and with JavaScript errors watched in the console.

## Security

- [ ] `checklists/security.md` completed in a fresh session; no open critical or high finding.
- [ ] Two-user permission test passes against the production configuration.
- [ ] Security headers verified on the deployed site.
- [ ] No test accounts, seed users or default passwords in production.
- [ ] Debug routes, test pages and verbose errors are removed or disabled.

## Accessibility, performance and SEO

- [ ] Keyboard-only pass on the main journeys; automated accessibility scan shows no serious issue.
- [ ] Lighthouse on mobile for the key pages; Core Web Vitals targets from the spec are met.
- [ ] Images are optimized and sized; fonts are self-hosted or loaded through the framework.
- [ ] Each page has a unique title and description, one `h1`, and a canonical URL on the production domain.
- [ ] `sitemap.xml` and `robots.txt` are correct for production; preview and staging are not indexable.
- [ ] Open Graph and Twitter card previews look right when a link is shared.
- [ ] Structured data validates where used.
- [ ] Redirects from every old URL are in place when replacing an existing site.

## Production environment

- [ ] Production services are separate from development: database, auth, storage, email, payments.
- [ ] All production environment variables are set, and none is a test or development value.
- [ ] The plan for each service allows commercial use and covers expected load.
- [ ] Database migrations are applied to production through the pipeline; schema matches the repository.
- [ ] Auth settings: site URL and redirect URLs point to the production domain; email templates are branded; unused providers are off.
- [ ] Database and app are in the same or a nearby region, close to the users.
- [ ] Scheduled jobs and webhooks are registered against production URLs.

## Domain and email

- [ ] The domain is registered in the owner's or client's account with auto-renew and correct contact email.
- [ ] DNS records point to the host; HTTPS certificate is valid; `www` and apex redirect to one canonical form.
- [ ] Sending domain has SPF, DKIM and DMARC; a test email reaches Gmail and Outlook inboxes, not spam.
- [ ] Every transactional email was triggered and read: correct links, sender name, reply-to.
- [ ] Contact/enquiry form destination inbox has a **named owner** who actually checks it (verified test submission received!).
- [ ] Cutover verified email records (`MX`, SPF/DKIM/DMARC), OAuth redirect URLs and provider webhooks together.
- [ ] Telemetry, logs and replays log from a **field allowlist** (no OTPs, cookies, payment payloads, health notes or raw AI prompts).
- [ ] `checklists/release-evidence.md` completed (including two-tenant test outside SQL, duplicate webhook, revoked live staff session, and timed restore onto clean infrastructure).

## Payments (if any)

- [ ] Account verification with the provider is complete and live mode is enabled.
- [ ] Live keys and the live webhook secret are set in production only.
- [ ] One real low-value payment and one refund completed end to end, including the confirmation email and the database record.
- [ ] Failed and cancelled payment paths behave correctly.
- [ ] Invoices or receipts carry the required business and tax details.

## Legal and privacy

- [ ] Privacy policy and terms are published, linked in the footer, and approved by the owner or client.
- [ ] Consent is collected where required before non-essential cookies or trackers load.
- [ ] Users can request or perform account and data deletion.
- [ ] Refund, cancellation, shipping and contact pages exist when payments are taken.
- [ ] Licenses of fonts, images, icons and libraries allow this use.

## Monitoring and recovery

- [ ] Error monitoring receives a test error from production and alerts the owner.
- [ ] Uptime monitoring is watching the home page and a health endpoint.
- [ ] Analytics records a test visit and respects consent.
- [ ] Automatic backups are on, and one restore was tested into a separate project.
- [ ] Billing alerts and spend caps are set on every paid service.
- [ ] The rollback steps are written down and were tried once on a preview.

## Handover readiness

- [ ] `README.md` lets a new developer run, test and deploy the project.
- [ ] `HANDOVER.md` is drafted: accounts, costs, environment variable names, runbooks.
- [ ] All accounts are owned by the right person, with two-factor authentication on.
- [ ] The owner (and client) gave explicit go for launch, with date and time agreed.
