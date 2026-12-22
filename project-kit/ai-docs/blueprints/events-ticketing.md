# Blueprint: events, workshops and ticketing

Conferences, meetups, workshops, concerts, college fests, marathons, theatre shows, ticketed webinars.

## Interfaces

- Public site: event listing/calendar, event detail page (date/time + timezone, venue map, schedule/speakers, ticket tiers, seat/spot availability, refund policy, FAQ), registration/checkout, ticket confirmation with unique QR code + `.ics` calendar invite.
- Attendee portal (`/account/tickets`): view/download PDF tickets, transfer name (if allowed), cancel/request refund, post-event certificate/receipt.
- Check-in staff scanner (`/staff/checkin`): mobile-first camera QR scanner + manual search fallback (works smoothly on flaky venue Wi-Fi/4G!).
- Admin / Organizer panel (`/admin`): events, ticket tiers (early-bird windows, capacity caps, promo codes), attendee list + custom registration questions, manual comp tickets, refunds, gate check-in live count, CSV export, bulk reminder email.

## Roles

- Visitor: view public events, buy/register.
- Attendee: own tickets, receipts, permitted edits.
- Check-in Staff: scan/validate tickets and search attendee names for assigned event ONLY (no refunds, no full CSV email dump!).
- Organizer / Admin: events, tiers, pricing, promos, refunds, broadcasts, exports.

## Core tables

- `events` (slug, venue/online URL, IANA `timezone`, `starts_at`, `ends_at`, status, refund policy snapshot, GST fields).
- `ticket_tiers` (`event_id`, `price_minor`, `currency`, `capacity`, `sold_count`, `reserved_count`, `sale_starts_at`, `sale_ends_at`, `max_per_order`, `check (sold_count + reserved_count <= capacity)`).
- `orders`, `order_items`, `tickets` (`qr_token_hash` unique — NOT sequential ID!, `attendee_name`, `attendee_email`, `tier_id`, `status`: valid/cancelled/refunded, `checked_in_at`, `checked_in_by`).
- `coupons`, `payments`, `refunds`, `checkin_logs` (tracks duplicate/invalid scan attempts!).

## Critical workflows and edge cases

- **High-traffic drop / rush:** atomic seat reservation (`UPDATE ticket_tiers SET reserved_count = reserved_count + $qty WHERE id = $id AND sold_count + reserved_count + $qty <= capacity`), short hold expiry (e.g. 10 min) releasing unpaid seats promptly, idempotent payment webhook converting `reserved` -> `sold` + issuing tickets.
- **Late payment after hold expiry:** never oversell a sold-out room silently — flag `paid_oversell_conflict`, alert organizer immediately, process refund or manual override.
- **Duplicate QR scan prevention:** atomic single-use gate check: `UPDATE tickets SET checked_in_at = now(), checked_in_by = $staff WHERE id = $id AND status = 'valid' AND checked_in_at IS NULL RETURNING *`. Second scan shows big red `"ALREADY SCANNED at 6:14 PM by Gate B"`!
- **Online event links:** hide Zoom/Meet URL until verified ticket/payment; rotate/protect against link leakage.
- **Waitlist** when sold out, **ticket-tier price change** never rewriting issued receipts, and GST tax rules for events/entertainment (confirm HSN/SAC + GST exemption threshold with CA!).
- **Venue fallback:** printable attendee list backup (`@media print` / offline cache) in case venue internet completely dies during check-in!
- **Bulk reminder emails:** 24 h / 2 h reminders via queued batch sender with idempotency keys (`30-notifications-messaging-and-realtime.md`).

## Key guides to open

`19`, `25`, `26`, `27`, `30`, `32`, `35` (QR tickets/PDF/exports), `38`.
