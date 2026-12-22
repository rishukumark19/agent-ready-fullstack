# 33. Analytics and marketing integrations

Clients care about leads, bookings and sales — not Lighthouse scores alone. At the same time, careless marketing scripts destroy page speed, leak personal data before consent, double-count conversions, or break privacy law. This guide covers analytics choices, consent mode, conversion tracking, Meta Conversions API, Google Business Profile and honest SEO/analytics expectations.

## Rules for the AI

1. Never install Google Analytics, Meta Pixel, Microsoft Clarity, Hotjar or Google Tag Manager without consent/privacy review and recording the processor in `ARCHITECTURE.md` and the privacy policy (`20-legal-and-privacy.md`).
2. Fire non-essential analytics and ad scripts ONLY after explicit consent in jurisdictions that require it (EU/UK/where specified). Hiding a cookie banner while the script already ran is non-compliant.
3. Track real business outcomes (enquiry submitted, booking confirmed, order paid — from the **server** where money is involved!), not meaningless clicks.
4. Exclude local dev, preview/staging deployments, internal staff IPs and obvious bots from production analytics so numbers stay clean.
5. Never put personal data (email, phone, name, full address) in URLs, query strings or plain GA4 event parameters. Hash where server-side ad matching requires it and consent permits it.
6. Never build fake star ratings, fake review markup or self-serving `AggregateRating` structured data that violates Google's policies.
7. Never guarantee "#1 on Google" or exact traffic numbers in copy, metadata or client commitments.

## Choosing analytics

| Tool | Cookies / consent impact | Best for |
| --- | --- | --- |
| [Plausible](https://plausible.io/) / [Umami](https://umami.is/) | Cookieless, lightweight (~1–2 KB), privacy-friendly | Most client websites, marketing sites and small apps needing clean traffic + goal stats |
| [PostHog](https://posthog.com/) | Product analytics, funnels, session replay, feature flags (can run cookieless or consented) | SaaS apps, onboarding funnel analysis, product experiments |
| Google Analytics 4 (GA4) | Sets cookies, heavier script, requires consent gating in EU/UK and clear disclosure elsewhere | Clients running Google Ads or requiring GA4 inside their agency workflow |
| Microsoft Clarity / Hotjar | Records user interactions — ALWAYS mask sensitive inputs (`password`, `card`, `phone`, `email`, health/address!) and require consent | Temporary UX debugging only; turn off once issues are fixed |

Load GA4/GTM cleanly using [@next/third-parties](https://nextjs.org/docs/app/guides/third-party-libraries) in Next.js (or lazy script injection after consent) so third-party tags do not block the main thread or wreck LCP/INP.

## Consent Mode and tag governance

- Google Consent Mode v2 (when GA4/Google Ads is used for EU/UK visitors): set default states (`ad_storage`, `ad_user_data`, `ad_personalization`, `analytics_storage`) to `denied` BEFORE loading tags, and call `update` to `granted` only after the user clicks Accept ([Google Consent Mode docs](https://developers.google.com/tag-platform/security/guides/consent)).
- Google Tag Manager (GTM) risk: GTM lets anyone with publish access inject arbitrary JavaScript onto the site (stealing passwords/form data, bypassing CSP!). Treat GTM Publish access like production code deploy access: client owns the container, MFA mandatory, limit publishers, review tags quarterly, and document every tag in `ARCHITECTURE.md`.
- Maintain a third-party script budget: measure Lighthouse mobile BEFORE and AFTER adding client marketing pixels so you have evidence if a heavy chat widget or pixel slows the site down.

## Conversion events and deduplication

Define a small, typed event catalog in `SPEC.md`:

| Event name | Trigger | Source of truth | Key parameters (no PII!) |
| --- | --- | --- | --- |
| `lead_submitted` | Contact/enquiry form saved to DB | Server response / client after 200 | `form_type`, `source_page` |
| `booking_confirmed` | Booking confirmed (or paid webhook) | Server | `service_id`, `value`, `currency` |
| `purchase` | Payment captured webhook | Server (and browser with same `event_id`) | `transaction_id`, `value`, `currency`, `items` |
| `begin_checkout` | Checkout started | Client | `value`, `currency` |
| `whatsapp_click` / `phone_click` | Tap on `wa.me` or `tel:` | Client | `location` (`header`, `sticky_bar`, `footer`) |

### Attribution (UTMs)

- Capture `utm_source`, `utm_medium`, `utm_campaign`, `utm_content`, `utm_term`, `gclid`/`fbclid` (when consented) on first landing page into a first-party session/storage record and save alongside leads, bookings and orders so the client can see which ad actually generated paying customers (not just clicks!).
- Never overwrite attribution on internal navigation within the same visit.

### Meta Pixel + Conversions API (CAPI)

When a client runs Meta/Instagram ads:

- Browser pixels alone miss 20–40% of conversions due to ad blockers and iOS tracking limits.
- Pair browser Pixel with server-side **Meta Conversions API (CAPI)** ([Meta CAPI docs](https://developers.facebook.com/docs/marketing-api/conversions-api)) sent from your verified order/lead handler (only when tracking consent allows!).
- **Deduplicate** by sending the exact same `event_id` (e.g. order UUID) and `event_name` from both browser and server so Meta counts one purchase, not two.
- Normalize + SHA-256 hash email/phone before sending CAPI user-match parameters, keep the Meta access token server-only, and verify in Events Manager Test Events.

## Google Business Profile and Review Schema

- Claim and verify the client's Google Business Profile under the **client's** Google account (you are invited as Manager).
- Keep Name, Address, Phone (NAP) and opening hours identical across the site footer, Contact page, `LocalBusiness` JSON-LD and Google Business Profile.
- **Review snippet trap:** Google does NOT display rich review stars in search results for "self-serving" `LocalBusiness` or `Organization` reviews hosted on your own site ([Google review snippet guidelines](https://developers.google.com/search/docs/appearance/structured-data/review-snippet)). Do not add fake `AggregateRating` markup expecting gold stars — it violates spam policy and can trigger a manual penalty.
- Never fabricate testimonials or gate reviews illegally ("only leave a review if 5 stars")! Link directly to the real Google review URL after completed visits.

## Client-facing reporting

- Do not hand clients a raw GA4 dashboard they will never understand. Pin or email a 1-page monthly snapshot: enquiries/leads, bookings/orders, revenue by channel (UTM), top landing pages, form conversion rate, Google Search Console clicks/queries and Core Web Vitals status.
- Clearly distinguish **test/preview** events from production using separate Measurement IDs / API tokens (or disabling analytics entirely outside `NODE_ENV=production` + exact canonical hostname check!).

## How to verify

- [ ] On staging/preview and localhost, zero analytics/pixel requests fire to the production property.
- [ ] In a fresh browser profile before clicking Accept (where consent is required), network tab shows zero calls to GA4/Meta/Clarity.
- [ ] Refreshing the thank-you page after checkout does NOT double-count `purchase` (`transaction_id` / `event_id` deduplication verified).
- [ ] Searching URLs and analytics event payloads shows no raw email, phone, name or payment secrets.
- [ ] Structured data passes Google Rich Results Test without self-serving/fake review errors.
- [ ] Client owns GA4, GTM, Search Console, Meta Business Manager and Google Business Profile; you are an invited user.
- [ ] Third-party scripts and GTM tags are listed in `ARCHITECTURE.md` and the privacy policy.
