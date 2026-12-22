# Blueprint: marketing site and lead generation

Brochure websites, company profiles, agencies, local service businesses, portfolios, product landing pages. Do NOT build a heavy SaaS stack for a 6-page website.

## Interfaces

- Public site: `/`, `/about`, `/services`, `/services/[slug]`, `/work` or `/case-studies`, `/pricing` (if shown), `/contact`, legal pages, `404`.
- Lightweight admin / CMS (optional): edit hero, services, FAQs, testimonials, contact info, view submitted enquiries (`/admin/enquiries`).

## Roles

- Visitor: browse pages, click call/WhatsApp, submit enquiry form.
- Admin/Editor (optional): view/export enquiries, update status (`new`, `contacted`, `won`, `spam`), edit content.

## Core tables (only if storing enquiries or CMS in DB)

- `enquiries`: `id`, `name`, `email`, `phone`, `service_interest`, `message`, `source_page`, `utm_*`, `status`, `created_at` (RLS: `anon` insert via validated server endpoint ONLY — never direct public `select`!).
- `site_settings` / `pages` / `faqs` (if client self-edits instead of Git/MDX).

## Critical workflows and edge cases

- Form submission: validate with Zod, rate limit + honeypot/Turnstile CAPTCHA, save to DB first, send email notification to owner (`Reply-To` = visitor, never `From`!), send confirmation to visitor if appropriate, handle email outage without losing the lead.
- WhatsApp (`https://wa.me/...`) and click-to-call (`tel:`) buttons with UTM/event tracking (`whatsapp_click`, `phone_click`).
- WhatsApp/LinkedIn link preview (`og:image` 1200x630 tested on real mobile share!).
- Redirects from every old URL if redesigning an existing site (`36-migrations-redesigns-and-takeovers.md`).
- Legal/business details in footer: legal entity name, registered address, CIN if Indian company (Companies Act Rule 26), privacy, terms, cookie notice if trackers used.

## Common v1 non-goals

- Full user login/accounts, online checkout, custom page-builder drag-and-drop, multi-language (unless requested).

## Key guides to open

`04`, `11`, `12`, `13`, `14`, `28` (if client edits), `33`, `36` (if redesign), `38`, `39`.
