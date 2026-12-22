# Blueprint: education, courses and coaching

Online course creators, cohort academies, tuition/test-prep coaching institutes, corporate training portals, lightweight LMS.

## Interfaces

- Public site: course catalog (syllabus, faculty, duration, clear fees, start dates), free preview lesson, verified results/testimonials (compliant!), enquiry/scholarship form, policy pages (refund/withdrawal, privacy, terms).
- Student portal (`/learn`): enrolled courses, video/reading lessons, progress tracking, downloadable notes (signed URLs), quizzes/assignments, certificates (verifiable public URL + QR), invoices/receipts.
- Instructor workspace (`/instructor`): manage modules/lessons, grade assignments, view cohort attendance/doubts.
- Admin panel (`/admin`): courses & pricing, batches/cohorts, enrollments (manual grant/revoke for offline fees!), coupons, payouts/refunds, student roster CSV import/export, moderation, results disclosures.

## Roles

- Visitor: browse catalog, preview free lessons, enquire/buy.
- Student: ONLY enrolled courses and own progress/certificates/invoices.
- Instructor: manage assigned courses/batches and student submissions.
- Admin: courses, pricing, enrollments, billing, staff, results compliance.

## Core tables

- `courses`, `modules`, `lessons` (`is_free_preview`, `video_provider_id`, `attachment_path`, `position`), `batches` (optional cohort dates + `capacity`), `enrollments` (`unique (user_id, course_id)`, `source`: payment/manual/coupon, `expires_at`).
- `lesson_progress` (`primary key (user_id, lesson_id)`), `assignments` / `submissions`, `certificates` (`code` unique, student name snapshot, issued_at, revoked_at), `orders` / `payments`.

## Critical workflows and edge cases

- **Video piracy & cost:** NEVER serve raw course MP4 files from a public bucket! Use signed HLS streaming (Bunny Stream, Cloudflare Stream, Mux, Vimeo private domain-locked) with short-lived tokens and no public download URL. Watch bandwidth pricing on large video catalogs!
- **Under-18 / children's data:** coaching/EdTech frequently serves minors! Under India's **DPDP Rules 2025 (Rule 10)**, anyone under **18** requires **verifiable parental consent** before processing personal data — raise this immediately in Phase 0 (`20-legal-and-privacy.md`)!
- **CCPA Coaching Guidelines (2024):** for Indian test-prep/coaching with 50+ students, prohibit `"100% guaranteed selection/rank"` claims, verify student result disclosures accurately (exam stage, course enrolled, free vs paid), and get explicit written consent before publishing student photos/names (`38-sector-rules-and-regulated-industries.md`).
- **Offline fee / cash enrollments:** admin must be able to enroll a student manually with receipt note & audit log entry.
- **Certificate integrity:** verify certificate codes via `/verify/[code]` public lookup showing minimal fields (name, course, issue date, valid/revoked) — no personal email/phone exposed!
- **Refund & revoke:** refunding an enrollment revokes access automatically (or per policy) and logs the reason.

## Key guides to open

`19`, `20`, `25`, `27` (payments/GST), `30`, `32`, `35` (certificates/CSV imports), `38`, `39`.
