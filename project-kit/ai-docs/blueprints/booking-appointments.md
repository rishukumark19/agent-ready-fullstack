# Blueprint: booking and appointments

Salons, spas, barbers, consultants, lawyers, photographers, gyms, sports courts/turfs, studios, repair visits, garages. (For doctors/clinics, combine with `clinic-healthcare.md`.)

## Interfaces

- Public site: services & prices, staff/branch pages, live date/slot picker, guest or signed-in checkout, booking confirmation with reference + `.ics` download.
- Customer portal (`/account/bookings` or signed token link): upcoming/past bookings, reschedule, cancel (showing refund rule), download receipt.
- Staff workspace (`/staff`): today/week schedule list + calendar view, quick walk-in/phone booking, check-in, complete, mark no-show, internal note, block personal break.
- Admin panel (`/admin`): services & pricing, staff & resource assignment, weekly working hours (split shifts), holidays/blackout dates, all bookings with filters/export, manual refunds/overrides, revenue/utilization summary, GST/business settings.

## Roles

- Visitor: view services and availability, book (if guest booking allowed).
- Customer: manage ONLY own bookings (never internal notes).
- Staff: view/update assigned schedule, create walk-ins, mark status/notes (cannot change prices, roles, payouts).
- Admin (client): full control over branches, services, staff, hours, holidays, bookings, payments, reports, settings.

## Core tables

- `locations` (optional multi-branch, includes IANA `timezone` e.g. `Asia/Kolkata`).
- `services`: `id`, `name`, `duration_min`, `buffer_before_min`, `buffer_after_min`, `price_minor`, `currency`, `gst_rate_bp`, `deposit_minor`, `max_capacity`, `cancel_cutoff_hours`, `active`.
- `resources` (staff/rooms/courts), `resource_services` (many-to-many).
- `weekly_schedules` (local wall-clock times, weekday, split shifts supported).
- `schedule_overrides` (holidays, leaves, maintenance blackouts).
- `bookings`: `resource_id`, `service_id`, `customer_id` nullable, `starts_at`, `ends_at`, `blocked_range` (`tstzrange`), `status`, `hold_expires_at`, `price_minor` + name/policy snapshots, `reference_code`, **`EXCLUDE USING GIST (resource_id WITH =, blocked_range WITH &&)`**.
- `payments`, `refunds`, `audit_logs`, `notification_deliveries`.

## Critical workflows and edge cases

- Double-booking prevented by DB exclusion constraint (and capacity counter for group classes).
- Expired hold cleanup + late payment webhook conflict handling (`paid_slot_conflict` -> alert + refund).
- Atomic reschedule transaction (new slot overlap never deletes the original booking).
- Walk-in / phone bookings created by staff without online checkout.
- Reminders (24 h / 2 h) with idempotency keys + `.ics` calendar invite (`SEQUENCE` incremented on reschedule, `METHOD:CANCEL` on cancel).
- Cancellation/no-show cutoff enforced on server; price/duration computed strictly on server.
- Public guest booking protected with Turnstile/rate limits so bots cannot lock all slots.

## Key guides to open

`19`, `25`, `26`, `30`, `32`, `35` (receipts/PDF), `38`.
