# Blueprint: real estate listings and developers

Property developers, project microsites, brokers, residential/commercial rental portals, co-living listings.

## Interfaces

- Public site: project/listing directory (search + server filters + map), property detail page (gallery, floor plans, carpet area, amenities, nearby places, RERA number/URL/QR code, EMI calculator, brochure download, visit-booking/enquiry form), neighborhood guides, legal pages.
- Customer/buyer portal (optional): saved/shortlisted properties, scheduled site visits.
- Sales/Agent workspace (`/staff`): assigned leads, follow-up notes, site-visit status.
- Admin/CMS (`/admin`): add/edit projects & units, availability status (`available`, `booked`, `sold`), floor plans/brochure uploads, RERA fields, leads CRM queue + CSV export, agent assignment.

## Roles

- Visitor: browse, filter, view map, submit lead/site-visit request, download brochure (decide if gated or open).
- Registered user (optional): shortlist, track visits.
- Sales Agent: view/update assigned leads ONLY.
- Admin (client): manage listings, pricing ranges, agents, view/export all leads.

## Core tables

- `projects` / `listings`: `slug`, `type`, `status`, `price_min_minor`, `price_max_minor`, `carpet_area_sqft`, `rera_number`, `rera_url`, `rera_qr_asset_id`, `location` (PostGIS `geography(Point, 4326)` — fuzzed for private owner addresses), `amenities`, `seo_*`.
- `units` / `floor_plans` (optional), `listing_media` (aspect ratios, alt text, license note).
- `leads` (`source_page`, `utm_*`, `assigned_agent_id`, `status`, consent timestamp for WhatsApp/call follow-up!).
- `site_visits` (reuse booking patterns from `26-booking-and-scheduling.md` if real-time slots).

## Critical workflows and edge cases

- **RERA compliance (India):** block publishing any Indian project for sale/booking without `rera_number`, state RERA URL and required **RERA QR code** (check state RERA rules — MahaRERA, K-RERA, TNRERA, etc. — and quote RERA **carpet area**, not misleading super built-up only; `38-sector-rules-and-regulated-industries.md`).
- **Lead spam & privacy:** CAPTCHA/Turnstile + rate limits on enquiry forms; explicit consent checkbox before calling/WhatsApping leads; agent isolation so Agent A cannot steal Agent B's leads.
- **Map cost & speed:** lazy-load MapLibre/Google Maps (restrict key + quotas; `31-search-filters-maps-and-location.md`).
- **Heavy galleries:** optimize high-res renders/floor plans into responsive WebP/AVIF; label artistic renders clearly as `"Representative image / Artist's impression"`.
- **EMI calculator:** display `"Indicative estimate only"` disclaimer, never promise bank approval rates.
- CRM webhook integration (LeadSquared, HubSpot, Zoho, Google Sheets) with retries and dead-letter alert.

## Key guides to open

`13`, `14`, `25`, `26`, `28`, `30`, `31`, `33`, `38`, `39`.
