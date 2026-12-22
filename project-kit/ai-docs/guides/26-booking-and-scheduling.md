# 26. Booking and scheduling

Booking systems look simple ("pick a date and time") until two users book the same slot, a clinic changes working hours, daylight saving shifts a reminder by an hour, a customer cancels 10 minutes before the slot, or a payment succeeds after the temporary hold expired. This guide covers the full lifecycle from availability rules to calendar sync and no-show handling.

## Rules for the AI

1. Prevent double booking in the database using an exclusion constraint or locked slot rows — never by "check availability in code, then insert".
2. Store every booked instant as `timestamptz` (UTC) and store the business's IANA timezone (for example `Asia/Kolkata`, `America/New_York`) explicitly. Never store naive timestamps or hardcoded UTC offsets.
3. Generate available slots from rules (working hours, breaks, holidays, buffer times, lead time, booking horizon, existing bookings, capacity), not by pre-populating millions of rows unless a business explicitly needs discrete seat/class inventory.
4. Keep price, duration, tax rate and cancellation policy snapshotted on each booking row so later edits to a service never rewrite confirmed bookings.
5. Enforce all booking state transitions on the server inside a transaction (hold, pending payment, confirmed, checked-in, completed, cancelled, no-show, rescheduled).
6. For paid bookings, tie slot confirmation to verified payment webhooks or an explicit short-lived hold with expiry cleanup (`19-payments-email-files-jobs.md`).
7. Cover every role interface from `25-admin-panels-and-dashboards.md`: public booking flow, customer self-service, staff schedule and admin setup.

## Core concepts and data model

| Concept | What it models |
| --- | --- |
| Location / branch | Optional multi-branch businesses with their own address and timezone |
| Resource / staff | A person, room, court, chair, table or vehicle that can be booked |
| Service / event type | Name, duration, price (integer paise/cents), buffer before/after, max capacity, deposit or full payment, cancellation window |
| Weekly schedule | Recurring open intervals per resource/location (supports split shifts like 09:00–13:00 and 16:00–20:00) |
| Schedule override / blackout | Holidays, leave, maintenance blocks, special festival hours |
| Booking | Customer (or guest), resource, service, `starts_at`, `ends_at`, blocked range (including buffers), status, payment status, policy snapshot, hold expiry |
| Waitlist (optional) | Queue notified when a cancelled slot opens up |

### Preventing double booking in Postgres

Half-open ranges `[starts_at, ends_at)` allow back-to-back bookings (10:00–10:30 followed by 10:30–11:00) without falsely colliding. If you have buffer times, store `blocked_range` covering `[starts_at - buffer_before, ends_at + buffer_after)`. Pattern to adapt (see [PostgreSQL exclusion constraints](https://www.postgresql.org/docs/current/ddl-constraints.html#DDL-CONSTRAINTS-EXCLUSION) and [btree_gist](https://www.postgresql.org/docs/current/btree-gist.html)):

```sql
create extension if not exists btree_gist with schema extensions;

create table public.bookings (
  id             uuid primary key default gen_random_uuid(),
  resource_id    uuid not null references public.resources (id) on delete restrict,
  service_id     uuid not null references public.services (id) on delete restrict,
  customer_id    uuid references auth.users (id) on delete set null,
  customer_name  text not null check (char_length(customer_name) between 1 and 120),
  customer_email text not null,
  customer_phone text,
  starts_at      timestamptz not null,
  ends_at        timestamptz not null,
  blocked_range  tstzrange not null,
  status         text not null default 'hold'
                 check (status in ('hold', 'pending_payment', 'confirmed', 'checked_in', 'completed', 'cancelled', 'no_show', 'expired')),
  hold_expires_at timestamptz,
  price_minor    integer not null check (price_minor >= 0),
  currency       text not null default 'INR',
  service_name_snapshot text not null,
  cancellation_policy_snapshot text,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint bookings_time_order check (ends_at > starts_at),
  constraint bookings_no_overlap
    exclude using gist (
      resource_id with =,
      blocked_range with &&
    )
    where (status in ('hold', 'pending_payment', 'confirmed', 'checked_in'))
);
```

Important edge cases to handle:

- Expired holds: a scheduled job (`pg_cron` or host cron) flips rows with `status in ('hold', 'pending_payment') and hold_expires_at < now()` to `expired` so slots reopen promptly. Even better: during checkout initiation, expire stale holds for that resource before attempting insert.
- Late payment after hold expiry: if a payment webhook arrives for an `expired` booking, do NOT silently confirm over a new customer's booking. Re-check inside a transaction: if free, promote back to `confirmed`; if taken, mark `paid_slot_conflict`, alert admin immediately, and trigger/queue a refund flow.
- Group / capacity bookings (classes, tours, workshops): do NOT use the single-resource exclusion constraint above on participant rows. Create a `sessions` table for the class instance (`capacity`, `booked_count`) and atomically increment `where booked_count + seats <= capacity` inside a transaction with a `check (booked_count >= 0 and booked_count <= capacity)`.
- Rescheduling: perform "release old slot + claim new slot" inside a single Postgres function/transaction so if the new slot fails due to overlap, the customer does NOT lose their original booking.
- Multi-staff / "any available staff": assign the chosen available resource inside the transaction; if the first hits an exclusion conflict (`23P01`), try the next candidate before returning "slot just taken".
- Buffers and slot step: distinguish slot duration (e.g. 45 min), buffer (e.g. 15 min cleanup) and slot start interval (e.g. every 30 min).

## Timezones, dates and DST rules

- Store business hours as local wall-clock time (`09:00`–`18:00`) plus weekday and the location's IANA timezone string (`Asia/Kolkata`). Never pre-convert recurring rules to UTC — countries with DST shift by an hour twice a year.
- When generating slots for a date in a DST-observing zone, handle skipped local times (spring forward) and ambiguous local times (fall back) carefully using a well-tested library (or [Temporal](https://tc39.es/proposal-temporal/docs/) where supported, or `date-fns-tz` / Luxon).
- India (`Asia/Kolkata`) is UTC+05:30 with no DST, which simplifies local Indian bookings — still store IANA zone names so international customers see their own local time next to the venue time (`10:00 AM IST / 05:30 AM BST`).
- Enforce minimum notice / lead time (for example cannot book less than 2 hours ahead) and maximum horizon (for example up to 60 days ahead) on the server.
- Put an `id` or token-based booking reference (e.g. `BK-2026-00482`) on confirmations so staff can read it over the phone.

## Cancellation, rescheduling, deposits and no-shows

Define every policy in `SPEC.md` before coding:

| Policy item | Decide up front |
| --- | --- |
| Guest checkout vs forced account | Guest booking with signed single-use manage/cancel link often converts much better than forced registration |
| Payment model | Free booking, pay at venue, partial deposit, or full prepayment |
| Cancel / reschedule cutoff | e.g. free up to 24 h before; partial/no refund inside 24 h |
| Max reschedules | Prevent indefinite slot hopping |
| Manual approval mode | Auto-confirm vs "request to book" pending staff approval (with auto-expiry so requests do not hang) |
| Walk-ins & phone bookings | Staff must be able to add bookings manually from `/staff` or `/admin` without going through online payment |
| No-show tracking | Mark `no_show`, optional deposit forfeit, optional customer flag |
| Refunds | Trigger through provider API with server validation and idempotency (`19-payments-email-files-jobs.md`) |

## Build vs embed vs open-source scheduling

| Option | Use when | Watch out for |
| --- | --- | --- |
| Custom (rules + exclusion constraint + [FullCalendar](https://fullcalendar.io/) v7.x MIT core or simple slot grid) | Booking is core to the brand, custom pricing/packages/GST/Razorpay, tight integration with customer records | UI only — you still own DB constraints/availability; note FullCalendar Premium resource/Scheduler views require a separate paid license |
| Self-host `calcom/cal.diy` (formerly `calcom/cal.com`) or managed Cal.com Cloud | Standard 1:1 consultation or discovery calls with minimal custom business logic | **Warning (verified 22 Dec 2026):** `calcom/cal.com` redirects to `calcom/cal.diy` (enterprise features removed; README states **"strictly recommended for personal, non-production use"**). Do NOT sell a self-hosted `cal.diy` deployment as turnkey production SaaS without verifying licensing, workers, DST and upgrades |
| Google Calendar two-way sync | Staff already live in Google Calendar and must block personal events | Requires Google OAuth verification for public apps requesting sensitive calendar scopes ([Google OAuth verification](https://support.google.com/cloud/answer/9110914)); handle webhook channel renewal, rate limits and conflict precedence |

Always attach a standards-compliant `.ics` calendar invite (UID, sequence number incremented on reschedule, `METHOD:CANCEL` on cancel) to confirmation emails so customers can add it to Google, Apple or Outlook calendars with one tap (`30-notifications-messaging-and-realtime.md`).

## Notifications and reminders

- Instant confirmation to customer + staff/admin on create (and on payment confirmation).
- Reminder schedule (e.g. 24 h before and 2 h before) driven by a scheduled job querying upcoming `confirmed` bookings with an idempotency flag (`reminder_24h_sent_at`) so reminders never send twice.
- Cancel reminder jobs / skip rows whose status changed or whose `starts_at` moved.
- For India, decide email vs WhatsApp vs SMS early (TRAI DLT and Meta template rules apply; see `30-notifications-messaging-and-realtime.md`).

## Screens to include in the plan

- Public: service list, resource/staff picker (optional "any"), live date/slot picker (with clear "no slots left today — next available is Thu" empty state), checkout/details form, confirmation page with booking ref and `.ics` download.
- Customer (`/account/bookings` or signed token link): upcoming and past bookings, reschedule, cancel (showing exact refund eligibility before confirming), receipt download.
- Staff (`/staff`): today/week schedule list + calendar view, quick walk-in create, check-in, complete, mark no-show, add internal note, block personal break.
- Admin (`/admin`): services & pricing, staff & assignments, weekly schedules, holidays/blackout dates, all bookings with filters/search/export, manual refunds/overrides, revenue/utilisation summary.

## Security and abuse checks

- Never let a client send a `price_minor`, `ends_at` (compute from service duration on server!), `status='confirmed'` or `resource_id` outside active services.
- Rate limit slot-hold creation per IP/user so bots cannot hold every slot on the calendar for free (add CAPTCHA/Turnstile on guest bookings).
- Guest manage links use unguessable signed tokens (not sequential IDs like `/bookings/42`).
- Scope customer reads to their own rows; scope staff reads to assigned locations/resources where applicable.

## How to verify

- [ ] Concurrency test: fire two simultaneous requests for the exact same resource and time slot; exactly one succeeds and the other gets a clean conflict error ("slot just taken").
- [ ] Back-to-back bookings (10:00–10:30 and 10:30–11:00) succeed when buffer is 0, and are rejected when buffer is > 0.
- [ ] Rescheduling to an already-taken slot fails atomically and leaves the original booking intact.
- [ ] Expired hold automatically stops blocking the slot; late webhook payment after hold expiry handles conflict safely without double-booking.
- [ ] Holiday/blackout override and split-shift breaks remove slots from availability and reject direct API attempts to book them.
- [ ] Minimum notice, maximum horizon and service duration are enforced on the server (tampering with `ends_at` or `price` in the request fails or is ignored).
- [ ] Confirm, reschedule and cancel update `.ics` sequence and never send duplicate reminders.
- [ ] Guest booking link cannot be guessed and cannot view another customer's booking.
- [ ] Tested on mobile at 360 px width: picking a date, slot and completing checkout requires no horizontal scroll.
