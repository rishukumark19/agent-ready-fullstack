# 17. Deployment and go-live

Getting from "works on my machine" to "live on the client's domain, and it stays up". Deployment is not one event at the end: the preview pipeline is set up in Phase 3 and used for every change.

Prices, limits and plan terms below were checked on 22 December 2026. They change. Re-check the linked pages before committing a client to a plan.

## Rules for the AI

1. Never deploy to production, change DNS, change production environment variables or run production migrations without explicit approval in the current session.
2. Production secrets are entered by the owner in the host's dashboard. You never see them, ask for them or put them in files.
3. Before any production deploy, state the rollback plan in one or two sentences.
4. Migrations must be backward compatible with the code that is currently live (expand, migrate, contract; see `06-database.md`).
5. Verify after deploying. A green build is not a working site; run the smoke test on the live URL.
6. Check plan terms and limits for the project's real use (commercial or not, expected traffic) and tell the owner about costs before they occur.

## Choosing hosting

| Option | Good for | Know before choosing |
| --- | --- | --- |
| [Vercel](https://vercel.com/docs/plans/hobby) | Next.js with the least friction; preview deployments per pull request | The Terms restrict the Hobby plan to personal or non-commercial use ([Vercel terms, section 4](https://vercel.com/legal/terms)). Client and business sites need Pro, at $20 per developer seat per month ([Vercel plans](https://vercel.com/docs/plans/hobby)). Hobby has no spend management ([Vercel plans](https://vercel.com/docs/plans/hobby)) |
| [Cloudflare Workers](https://developers.cloudflare.com/workers/platform/limits/) | Low cost at scale, global edge, static sites, Astro, Angular | Free tier allows 100,000 requests per day ([Cloudflare limits](https://developers.cloudflare.com/workers/platform/limits/)). Next.js runs through an adapter: Cloudflare now recommends vinext for new Next.js apps, with OpenNext as the established adapter ([Cloudflare docs](https://developers.cloudflare.com/workers/framework-guides/web-apps/opennext/), [OpenNext](https://opennext.js.org/cloudflare)). Not every Node.js API behaves the same as on a Node server; test early |
| Netlify, Render, Railway, Fly.io | Alternatives with similar git-based deploys; long-running Node servers on the latter three | Check current pricing and cold-start behaviour |
| A VPS with [Coolify](https://github.com/coollabsio/coolify) or [Dokploy](https://github.com/Dokploy/dokploy) | Fixed monthly cost, full control, several client sites on one server | You own patching, backups, firewall, TLS and uptime. Only choose this if someone will maintain it |
| Supabase | Database, auth, storage, edge functions | Free projects pause after a week of inactivity and have no automatic backups; Pro is $25 per month with daily backups ([Supabase pricing](https://supabase.com/pricing)). A real business should be on Pro before launch |

Guidance:

- For paying clients, use a paid plan and pass the cost on. A free tier that pauses, has no backups or forbids commercial use is a risk to the client and to your reputation.
- Put the app's server region near the database region and near the users.
- The accounts (domain, hosting, database, payment, email) should belong to the client, with you added as a member. See `22-client-work-and-handover.md`.

## Environments

| Environment | Purpose | Data | Keys |
| --- | --- | --- | --- |
| Local | Development on your machine | Local database with seed data | Development and test keys in `.env.local` |
| Preview | One per pull request, for review | Development or staging project, never production | Preview-scoped variables |
| Staging (optional) | Final check on a stable URL; client approval | Separate project with realistic fake data | Staging keys; payment provider in test mode |
| Production | Real users | Real data | Live keys, set only in the host's dashboard |

Vercel provides Local, Preview and Production by default, lets a variable target one or more environments, and offers custom environments such as staging on paid plans ([Vercel environments](https://vercel.com/docs/deployments/environments), [Vercel environment variables](https://vercel.com/docs/environment-variables)).

Environment variable rules:

- Each environment has its own values. A preview must never be able to charge real cards, email real customers or write production data.
- Changes to variables take effect on the next deployment; redeploy after changing one ([Vercel environment variables](https://vercel.com/docs/environment-variables)).
- Mark secrets as sensitive so they cannot be read back ([Vercel sensitive variables](https://vercel.com/docs/environment-variables/sensitive-environment-variables)).
- Keep `.env.example` and the host's variable list in step; a missing variable should fail the build through env validation (`05-project-setup.md`).
- Previews should be protected from the public and from search engines. Vercel requires sign-in for previews by default and marks them `noindex` ([Vercel environments](https://vercel.com/docs/deployments/environments)).

## Deploying a change that includes a migration

Order matters, because for a short time old code and new schema (or the reverse) run together.

1. Write the migration so the currently live code keeps working with it (add, do not rename or drop).
2. Back up or confirm a recent backup if the migration changes existing data.
3. Apply the migration to staging; run the tests there.
4. Apply the migration to production (`supabase db push` from CI or a deliberate manual step).
5. Deploy the new code.
6. Smoke-test.
7. In a later release, remove what the old code needed.

Rollback: code rolls back by promoting the previous deployment in the host's dashboard. Schema rolls back only if you prepared a reverse migration or designed the change to be backward compatible, which is why step 1 matters. Data deleted by a migration comes back only from a backup.

## Domain and DNS

Explained simply:

- The registrar is where the domain is bought and renewed. DNS is the phone book that says where the domain points. They can be the same company or different ones.
- Records you will meet: `A` and `AAAA` (domain to IP address), `CNAME` (name to another name), `MX` (where email for the domain goes), `TXT` (verification and email authentication).

Steps:

1. Confirm who owns the domain. It should be registered in the client's name, with auto-renew on and a working payment method. Lost domains are a real and avoidable disaster.
2. Before changing anything, export or screenshot the existing DNS records. Existing email (`MX`, `TXT`) must keep working.
3. Add the domain in the host's dashboard and create the records it asks for.
4. Choose one canonical host (`example.com` or `www.example.com`) and redirect the other to it permanently.
5. Wait for DNS to propagate; it can take from minutes to a day or two. Lower the TTL a day ahead if you are moving an existing site.
6. HTTPS certificates are issued automatically by modern hosts. Confirm the padlock on both hosts and that `http` redirects to `https`.
7. Update every place that stores the site URL: `NEXT_PUBLIC_SITE_URL`, auth Site URL and redirect allowlist, OAuth provider consoles, payment webhook URLs, email links, sitemap, canonical tags.

## Email deliverability

If the site sends email (sign-up confirmation, enquiries, receipts), set this up before launch or messages land in spam:

- Send from the client's domain through a transactional provider, not from a personal mailbox.
- Add the provider's SPF and DKIM records, and a DMARC record. Gmail requires SPF or DKIM for all senders, and SPF, DKIM and DMARC for bulk senders; a DMARC policy of `p=none` is accepted to start ([Google sender guidelines](https://support.google.com/mail/answer/81126?hl=en)).
- The From domain must align with the SPF or DKIM domain ([Google sender FAQ](https://support.google.com/mail/answer/14229414?hl=en-my)).
- Configure custom SMTP for Supabase Auth; the built-in sender is capped at 2 emails per hour ([Supabase production checklist](https://supabase.com/docs/guides/deployment/going-into-prod.md)).
- Send real test messages to Gmail and Outlook addresses and check they arrive in the inbox.

## Launch sequence

Do the full `ai-docs/checklists/pre-launch.md` first. Then, on launch day:

1. Announce a freeze: nothing merges except launch fixes.
2. Confirm production environment variables, live payment keys and webhook endpoints are in place.
3. Confirm the production database has all migrations and no test data.
4. Confirm backups exist and a restore has been tested.
5. Deploy the release commit to production.
6. Point the domain (or switch it from the old site).
7. Smoke-test on the real domain, on a phone and a desktop:
   - Home page and key pages load over HTTPS with correct titles.
   - Sign up, sign in, sign out with a real email address.
   - The main action end to end, including a real low-value payment and its refund if payments exist.
   - A contact or enquiry form delivers its email.
   - A 404 page appears for a bad URL.
   - Error tracking receives a deliberate test error.
8. Submit the sitemap in Search Console. Turn on uptime monitoring and alerts.
9. Watch errors, logs and performance for the first hours and check again the next morning.
10. Tag the release in git and note it in `PROGRESS.md`.

Then go to `ai-docs/checklists/post-launch.md`.

Launch early in the week and early in the day, when you and the client can respond.

## Replacing an existing site

- List every existing URL (from the old sitemap and Search Console) and map each to a new URL with a permanent redirect. Lost URLs lose search ranking and break bookmarks.
- Keep the old site available at a private address for a few weeks.
- Move analytics and Search Console properties rather than starting new ones.
- Tell the client what will look different on day one.

## Cost control

- Set spend limits or alerts on every paid service where offered: hosting, database, email, SMS, AI APIs, maps.
- Know which limits fail closed (service stops) and which fail open (bill grows).
- Add rate limiting and bot protection before a public launch; scraping and abuse generate real bills on usage-based plans.
- Record every service, plan, monthly cost and renewal date in `HANDOVER.md`.

## How to verify

- [ ] Production, preview and local each use separate data and keys.
- [ ] The production URL passes the launch smoke test.
- [ ] `http` and the non-canonical host redirect to the canonical HTTPS host.
- [ ] Security headers are present on production responses (check with browser dev tools or `curl -I`).
- [ ] Email from the domain passes SPF, DKIM and DMARC (visible in the message's original headers).
- [ ] A rollback has been rehearsed once on staging or a preview.
- [ ] The client owns the domain and the accounts.
