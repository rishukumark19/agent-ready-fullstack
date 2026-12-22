# 30. Notifications, messaging and realtime

Products fail silently when notifications break: OTPs blocked by Indian telecom scrubbing, WhatsApp messages rejected for wrong template category, reminder emails flooding spam folders, or live dashboards silently leaking other users' events over WebSockets. This guide covers outbound notifications, India messaging rules, Web Push and realtime updates.

## Rules for the AI

1. Store notification intent in the database (or enqueue via a durable job) instead of firing third-party SMS/WhatsApp/email directly inside the user request with no retry or record.
2. Make every notification idempotent using a deduplication key (`booking_123:reminder_24h:email`) so retries never spam customers.
3. Respect user preferences and legal consent: transactional alerts are distinct from marketing messages; marketing requires explicit opt-in and one-click unsubscribe (`20-legal-and-privacy.md`).
4. Enforce strict rate limits, cooldowns, CAPTCHA/Turnstile and daily spend caps on OTP/SMS/WhatsApp endpoints to stop SMS pumping fraud.
5. Never send real SMS, WhatsApp or emails to real users in local dev or staging — redirect to a test sink or allowlisted test numbers only.
6. Authorize realtime subscriptions and channels on the server/RLS. Never broadcast private rows on public channels.
7. Design every notification to fail gracefully: a failed WhatsApp/email must never roll back a confirmed booking or paid order.

## Channel decision matrix

| Channel | Best for | Cost & setup reality |
| --- | --- | --- |
| Email ([Resend](https://resend.com/pricing), [React Email](https://github.com/resend/react-email), Postmark, SES) | Receipts, invoices, password resets, `.ics` invites, detailed summaries | Cheap; requires SPF, DKIM, DMARC + custom SMTP for Supabase Auth (`17-deployment-and-go-live.md`). Bulk senders must support one-click unsubscribe |
| Click-to-WhatsApp (`https://wa.me/...`) | Small local businesses, lead enquiries, salon/restaurant chats | Zero API cost, zero template approval — opens user's WhatsApp with pre-filled text. Cannot send automated background alerts |
| WhatsApp Business Platform (Cloud API / BSP e.g. Gupshup, Interakt, Wati) | Automated booking confirmations, order updates, reminders in India | Requires Meta Business verification + approved templates. Meta charges per delivered message (INR rates differ sharply between Marketing vs Utility/Authentication/Service; verify current Meta rate card) |
| SMS (MSG91, Gupshup, Exotel, Twilio) | Fallback OTPs, critical alerts without internet | Strict **TRAI DLT** registration mandatory in India; SMS pumping fraud is a major bill risk |
| Web Push (Service Worker + VAPID) | Lightweight browser alerts, installed PWAs | Free; on iOS Safari Web Push works only after the user adds the web app to the Home Screen (iOS 16.4+) and grants permission via a user gesture |
| In-app notification center | Staff alerts, approval requests, mentions, @updates | Lives in your own Postgres table (`notifications`), zero third-party fees, guaranteed history |

## India-specific messaging laws

### TRAI DLT registration for SMS

Any business sending commercial SMS (OTPs, alerts, promos) to Indian numbers (`+91`) must complete **DLT (Distributed Ledger Technology)** compliance on a telecom portal (Jio, Airtel, Vilpower/Vodafone, PingConnect/Videocon), or messages are blocked by operators:

1. **Principal Entity (PE) registration** with PAN, GST/business proof and authorised signatory KYC (typically around ₹5,900 incl. tax on portals; confirm current fee and plan timeline — approval takes days, not minutes!).
2. **Header (Sender ID)** registration (6 characters, e.g. brand code, categorized properly).
3. **Content Template** registration: every exact message word and variable placeholder (`{#var#}`) must match the approved template character-for-character or operators scrub and drop it.
4. **Chain binding / PE-TM binding:** commercial SMS sent on an undeclared or mismatched Principal Entity–Telemarketer (PE–TM) chain has been **rejected by Indian operators since 11 December 2024**, with 2025 traceability rules covering aggregator and delivery telemarketers. The **client** should own the PE registration, headers and templates — test the live failover provider chain before launch!

Warn clients in Phase 0 that DLT + WhatsApp template approvals add 1–2 weeks of lead time before launch!

### WhatsApp Business Platform rules

- Business-initiated messages outside the 24-hour customer service window must use **Meta-approved templates** categorized strictly as `Marketing`, `Utility` or `Authentication` (Meta rejects or reclassifies disguised promotions).
- Pricing model: Meta transitioned from 24-hour conversation windows to **per-delivered message** billing by country and category (re-verify [Meta WhatsApp pricing](https://developers.facebook.com/docs/whatsapp/pricing/) before estimating client budgets — INR Marketing messages cost roughly 7x more than Utility/Auth/Service messages).
- Add a clear opt-in checkbox specifically naming WhatsApp before sending marketing/promotional WhatsApp templates, and honor `"STOP"` / opt-out immediately.
- Note on click-to-chat (`wa.me`): URL-encode the pre-filled text safely and never embed sensitive data (addresses, OTPs, medical info) in the link.

### Email bulk-sender hygiene

- Keep spam complaint rates below 0.1% (never reach 0.3%) per [Google sender guidelines](https://support.google.com/mail/answer/81126?hl=en).
- Include `List-Unsubscribe` + `List-Unsubscribe-Post: List-Unsubscribe=One-Click` headers for marketing/newsletter mail.
- Always handle bounce and complaint webhooks so you suppress dead/complaining addresses automatically.

## Notification table and outbox pattern

```sql
create table public.notification_deliveries (
  id              uuid primary key default gen_random_uuid(),
  idempotency_key text not null unique,
  user_id         uuid references auth.users (id) on delete set null,
  recipient       text not null, -- email, E.164 phone or push endpoint hash
  channel         text not null check (channel in ('email', 'whatsapp', 'sms', 'push', 'in_app')),
  template        text not null,
  payload         jsonb not null default '{}'::jsonb, -- no secrets, no raw OTPs logged long-term
  status          text not null default 'queued'
                  check (status in ('queued', 'sent', 'delivered', 'failed', 'suppressed', 'dead')),
  provider_msg_id text,
  attempts        integer not null default 0,
  last_error      text,
  scheduled_for   timestamptz not null default now(),
  created_at      timestamptz not null default now()
);
create index notification_deliveries_status_idx
  on public.notification_deliveries (status, scheduled_for)
  where status in ('queued', 'failed');
alter table public.notification_deliveries enable row level security;
-- No client insert/update/delete policies; server-only worker reads/updates.
```

Rules:

- Update provider delivery statuses (`delivered`, `read`, `bounced`, `failed`) via verified provider webhooks.
- Scrub sensitive OTP values after send or never persist plaintext OTPs in `payload`.
- Respect quiet hours for non-urgent marketing/reminder notifications (for example avoid sending promo SMS/WhatsApp between 21:00 and 09:00 IST).
- Build a fallback chain only where valuable and budgeted (for example WhatsApp fails → email, not blind double-charging every message).

## Stopping OTP and SMS pumping fraud

International attackers abuse public OTP forms on premium-rate routes to run up huge SMS bills overnight:

- Add invisible CAPTCHA / Turnstile before sending an OTP.
- Allowlist only the countries your business serves (for example `+91` only for a local Bengaluru salon).
- Rate limit by **phone number**, **IP**, and **device/session** (e.g. max 1 send per 60 s, 5 per day per number), plus a global hourly circuit breaker.
- Set a hard wallet/prepaid limit or spend alert inside your SMS/WhatsApp provider account so a bug fails closed instead of burning lakhs overnight.

## Realtime updates (WebSockets, SSE, polling)

| Pattern | When to use |
| --- | --- |
| Simple polling / manual refresh (`revalidatePath` / SWR / TanStack Query `refetchInterval`) | Most admin dashboards, booking status pages checking webhook arrival (cheap, debuggable, no socket limits) |
| Server-Sent Events (SSE) | One-way live streams (AI token streaming, progress logs) |
| [Supabase Realtime](https://supabase.com/docs/guides/realtime) (Postgres Changes / Broadcast / Presence) | Live kitchen/front-desk order boards, chat, collaborative status updates |

Security and scaling rules for realtime:

- Authorize private channels! In Supabase Realtime, prefer **Broadcast from DB / private channels with RLS policies on `realtime.messages`** rather than public broadcast channels.
- Never assume an open WebSocket auto-disconnects when a user loses permission — handle revocation and unsubscribe on logout.
- Always reconnect cleanly and re-fetch authoritative state after reconnect or tab refocus (events can be missed while asleep on mobile!).
- Watch concurrent connection and message quotas on free/pro tiers before turning on Realtime for public visitors.
- Avoid putting Realtime listeners on high-write global tables where every row fires N×clients RLS checks.

## How to verify

- [ ] Sending the same event twice with the same `idempotency_key` creates one notification row and one delivery.
- [ ] Provider failure leaves the primary booking/order intact and marks the notification for retry + admin visibility.
- [ ] Marketing messages cannot be sent to a user who has not opted in or who clicked unsubscribe / replied STOP.
- [ ] OTP endpoint stops rapid repeat calls, blocks disallowed country codes and requires CAPTCHA/Turnstile in production.
- [ ] Local/staging tests never trigger real customer SMS, WhatsApp or email.
- [ ] Realtime test: User B cannot subscribe to User A's private channel or receive User A's events.
- [ ] DLT / Meta template approvals and client lead time are flagged in `PROJECT_BRIEF.md` and `TASKS.md` from Phase 0.
