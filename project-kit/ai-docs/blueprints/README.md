# Blueprints: site-type starter maps

Pick the blueprint closest to your project during **Phase 0**. Copy its relevant rows into `PROJECT_BRIEF.md`, `SPEC.md` and `ARCHITECTURE.md` instead of designing interfaces, tables, edge cases and compliance checks from a blank page. Combine two blueprints when a business is hybrid (for example a clinic with bookings + health rules, or a restaurant with menu + online ordering).

## Rules for the AI

1. A blueprint is a **starting checklist**, not mandatory scope. Cut anything the client does not need in version 1 and record cuts under "Non-goals" in `SPEC.md`.
2. Never invent business rules (refund windows, taxes, registration numbers, cancellation cutoffs) from a blueprint — ask the owner to confirm each one.
3. Always open the linked guides listed at the bottom of the chosen blueprint before planning `ARCHITECTURE.md`.

## Choose a blueprint

| Project type | Blueprint | Default stack profile (`04`) |
| --- | --- | --- |
| Brochure, company site, portfolio, landing page, lead-gen | [marketing-site.md](marketing-site.md) | Profile C (Astro / static Next.js) |
| Blog, magazine, news portal, docs, knowledge base | [content-publication.md](content-publication.md) | Profile C or A + CMS |
| Salon, spa, gym, consultant, studio, turf/court booking | [booking-appointments.md](booking-appointments.md) | Profile A or B |
| Online store, D2C brand, digital products | [ecommerce-store.md](ecommerce-store.md) | Shopify/Medusa or Profile A |
| Property developer, broker, rentals, real-estate portal | [real-estate-listings.md](real-estate-listings.md) | Profile A or C + CMS |
| Restaurant, cafe, bakery, cloud kitchen | [restaurant-food.md](restaurant-food.md) | Profile C or A |
| Clinic, dentist, diagnostic lab, therapist, doctor | [clinic-healthcare.md](clinic-healthcare.md) | Profile A (strict privacy) |
| Online courses, coaching institute, academy, cohort LMS | [education-courses.md](education-courses.md) | Profile A |
| B2B/B2C SaaS, team workspace, subscriptions | [saas-web-app.md](saas-web-app.md) | Profile A or D |
| Two-sided marketplace, local directory, listings + reviews | [marketplace-directory.md](marketplace-directory.md) | Profile A |
| Events, conferences, workshops, concerts, ticketing | [events-ticketing.md](events-ticketing.md) | Profile A |
| Membership club, paid community, gated library | [membership-community.md](membership-community.md) | Profile A |
| NGO, charity, trust, temple/community donations | [ngo-donations.md](ngo-donations.md) | Profile C or A |
| Internal dashboard, CRM, ops tool, client portal | [internal-tool-portal.md](internal-tool-portal.md) | Profile A or B (Angular) |
