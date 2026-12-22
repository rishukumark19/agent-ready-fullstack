# Blueprint: clinic, healthcare and diagnostics

Clinics, dental practices, physio centers, salons offering clinical treatments, mental health therapists, diagnostic labs, telemedicine practices. **High privacy sensitivity — treat patient records as strictly confidential.**

## Interfaces

- Public site: doctors/practitioners (qualifications & medical council registration numbers), treatments/services, branches/hours/map, appointment booking (in-person or video), emergency disclaimer (`"For medical emergencies call 108/112"`), patient FAQ, legal/privacy pages.
- Patient portal (`/account`): upcoming/past visits, reschedule/cancel, download prescriptions/lab reports (via **short-lived signed URLs**!), invoices, consent withdrawal, account deletion request.
- Doctor / Clinician workspace (`/staff`): today's queue, patient intake summary, private clinical notes (locked to authorized clinicians), upload prescription/report PDF, mark completed.
- Reception / Admin panel (`/admin`): manage doctors, rooms, shifts, holidays, walk-in booking, billing/receipts, refund/no-show handling, audit log viewer.

## Roles

- Visitor: browse, book appointment (do NOT accept medical history uploads before consent & auth/verification!).
- Patient: ONLY own appointments, own invoices, own reports — never staff clinical notes if flagged internal, never another patient's data.
- Receptionist: scheduling, check-in, billing — **cannot read doctors' confidential clinical notes or unrelated lab PDFs** (least privilege!).
- Doctor / Clinician: view assigned patients, notes, upload reports/prescriptions.
- Admin: clinic operations, doctors, schedules, roles, audit logs (consider separating admin IT access from sensitive clinical records where appropriate).

## Core tables

- Inherits booking core (`26-booking-and-scheduling.md`): `locations`, `practitioners` (`registration_number`, qualifications), `services`, `weekly_schedules`, `schedule_overrides`, `bookings`.
- `patient_profiles` (minimal fields — no unnecessary Aadhaar!), `clinical_notes` (separate restricted table with strict clinician RLS + audit read/write logs!), `patient_documents` (private storage `<patient_id>/<uuid>.pdf`, signed URLs expiring in minutes!).
- `consents` (explicit timestamped policy/telemedicine/WhatsApp consent versions), `audit_logs` (log **reads** of sensitive clinical files too, not just edits!).

## Critical workflows and edge cases

- **Zero sensitive data in emails/WhatsApp/URLs:** reminders say `"Reminder: appointment tomorrow at 10:30 AM at <Clinic>"` — never include diagnosis, test results or medication names in SMS/WhatsApp/email subject lines!
- **Private storage only:** prescriptions/lab reports NEVER sit in a public bucket and NEVER get cached on a shared CDN.
- **Sector compliance (India):** Telemedicine Practice Guidelines (doctor registration number, informed consent, restricted drug rules), Drugs and Magic Remedies Act / NMC ethics (no "guaranteed cure" claims, careful before/after photo consents), DPDP Act sensitive data safeguards + minor/under-18 verifiable parental consent (`20-legal-and-privacy.md`, `38-sector-rules-and-regulated-industries.md`).
- **AI safety:** never deploy an unreviewed AI chatbot to diagnose, triage emergencies or prescribe.
- **Accessibility:** high contrast, clear font sizes (elderly patients!), simple booking flow on phones.
- **Strict dev hygiene:** NEVER use real patient names or lab PDFs in staging, screenshots or AI prompts.

## Key guides to open

`06`, `07`, `09`, `12`, `19`, `20`, `25`, `26`, `30`, `35`, `38`.
