# 31. Search, filters, maps and location

Search and maps look trivial in demos ("filter an array in React", "paste a Google Maps key") and break badly in production: client-side filtering downloads the whole table, typo-unfriendly `ILIKE '%q%'` crawls at 50k rows, and unrestricted Google Maps keys produce surprise five-figure bills after Google retired its $200 monthly credit. This guide covers full-text search, URL-synced filters, pagination, PostGIS, Google Maps cost control and open-source map alternatives.

## Rules for the AI

1. Never fetch an entire database table into the browser just to search, filter or sort it. Filter, sort and paginate on the server with an enforced maximum page size.
2. Put search query, filters, sort order and page/cursor in the URL query string so results are shareable, bookmarkable, survive refresh and work with the browser Back button.
3. Parameterize every search term and allowlist sort columns and filter keys. Never concatenate a column name or `ILIKE` string directly into SQL (`09-security.md`).
4. Never use an unrestricted Google Maps API key. Restrict browser keys by HTTP referrer + exact APIs, restrict server keys by IP + APIs, and set hard daily/monthly quotas and billing alerts.
5. Respect privacy and performance on embedded maps: load interactive map SDKs lazily on scroll/click, or render a lightweight static map / click-to-load facade on public pages (`13-performance.md`, `20-legal-and-privacy.md`).
6. Always design zero-results states ("No clinics match 'orthodntist' in Whitefield — Clear filters or try broader area").

## Choosing search technology

| Option | Best for | Trade-off |
| --- | --- | --- |
| Postgres Full-Text Search (`tsvector` + GIN) + `pg_trgm` | Almost all apps up to hundreds of thousands of rows (listings, blogs, products, admin tables) | Free, zero sync bugs, obeys RLS automatically; weaker typo tolerance and multi-language stemming than dedicated engines |
| [Meilisearch](https://www.meilisearch.com/) or [Typesense](https://typesense.org/) | Fast typo-tolerant faceted storefront/directory search | Extra service to host, keep in sync on writes, and carefully mirror RLS/tenant filters so private rows never leak! |
| Algolia | Large catalogs needing polished SaaS merchandising/analytics | Usage-based cost scales quickly; watch free tier limits and commercial terms |

### Postgres search + trigram pattern

Pattern to adapt (see [PostgreSQL Full-Text Search docs](https://www.postgresql.org/docs/current/textsearch.html) and [pg_trgm](https://www.postgresql.org/docs/current/pgtrgm.html)):

```sql
create extension if not exists pg_trgm with schema extensions;

alter table public.listings
  add column search_vec tsvector
  generated always as (
    setweight(to_tsvector('english', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('english', coalesce(neighborhood, '')), 'B') ||
    setweight(to_tsvector('english', coalesce(description, '')), 'C')
  ) stored;

create index listings_search_vec_idx on public.listings using gin (search_vec);
create index listings_title_trgm_idx on public.listings using gin (title extensions.gin_trgm_ops);
```

Notes:

- Use `websearch_to_tsquery('english', $1)` (safe against syntax errors from raw user quotes/operators) instead of raw `to_tsquery`.
- Keep English vs non-English content in mind: use the `'simple'` dictionary for Indian place names, SKUs, brand names, phone numbers or multilingual text so stemming does not mangle them.
- Escape `%`, `_` and `\` when running `ILIKE` queries so users typing `_` do not trigger unintended wildcards.
- Add rate limiting and input length caps (e.g. max 100 chars) on public search endpoints to stop scraping and expensive query storms.
- `noindex` internal search result pages (`/search?q=...`) unless they are curated, high-value static landing pages (`14-seo-and-content.md`).

## Filters, facets and pagination

- URL state: use search params directly or a typed helper such as [nuqs](https://nuqs.dev/). Debounce text search input (250–350 ms) and reset page to `1` whenever a filter changes!
- Allowlisted sorting: map client strings (`newest`, `price_asc`) through a strict `switch` / lookup table to column + direction — never interpolate user input into `ORDER BY`.
- Offset vs cursor pagination:
  - Offset (`LIMIT 20 OFFSET 40`) is fine for small admin tables where jumping to page 7 matters.
  - Keyset / cursor pagination (`WHERE (created_at, id) < ($1, $2) ORDER BY created_at DESC, id DESC LIMIT 20`) stays fast on large feeds and never skips/duplicates rows when new items arrive.
- Facet counts: compute counts carefully — each facet should reflect other active filters, not hide all sibling choices once one is clicked.
- Legal Metrology filter: for Indian e-commerce selling imported packaged goods, include a "Country of Origin" filter/sort (`27-ecommerce.md`).
- Mobile UX: put multi-facet filters inside a slide-over drawer/sheet on 360 px width with a clear "Apply (24 results)" and "Reset all" button.

## Geo queries with PostGIS

When you need "within 5 km", "nearest branch", delivery radius checks or map bounding-box queries, enable [PostGIS](https://postgis.net/) (supported on Supabase):

```sql
create extension if not exists postgis with schema extensions;

alter table public.branches
  add column location extensions.geography(Point, 4326);

create index branches_location_idx on public.branches using gist (location);

-- Example query: branches within 5,000 meters (ST_MakePoint takes LONGITUDE first, then LATITUDE!)
select id, name,
       extensions.st_distance(location, extensions.st_setsrid(extensions.st_makepoint($lon, $lat), 4326)::extensions.geography) as distance_m
from public.branches
where extensions.st_dwithin(location, extensions.st_setsrid(extensions.st_makepoint($lon, $lat), 4326)::extensions.geography, 5000)
order by distance_m asc
limit 20;
```

Watch the classic bug: `ST_MakePoint(longitude, latitude)` takes **longitude first, latitude second** — opposite of how humans say "lat, lng"! Always write a test using two known real coordinates (for example Bengaluru MG Road and Indiranagar, ~4 km apart).

Privacy note: never expose exact residential addresses or live personal user coordinates publicly — round/fuzz coordinates for public listing maps (e.g. neighborhood center) and disclose exact address only after booking/approval.

## Maps: Google Maps Platform vs open alternatives

### Google Maps Platform pricing reality (changed March 2025)

On **1 March 2025**, Google Maps Platform replaced its old pooled **$200 monthly credit** with **per-SKU free monthly usage caps** ([Google Maps Platform pricing](https://mapsplatform.google.com/pricing/)):

- **Essentials** (e.g. Dynamic Maps, Static Maps, Geocoding, Routes Basic): typically **10,000 free events/month per SKU** (Map Tiles Essentials is higher).
- **Pro** (e.g. Places Details / Text Search / Nearby Search Pro, Address Validation, Routes Advanced): **5,000 free events/month per SKU**.
- **Enterprise**: **1,000 free events/month per SKU**.
- Caps do NOT pool across SKUs! A store locator using Dynamic Maps + Places Autocomplete + Geocoding burns three separate buckets and starts billing immediately once any single SKU crosses its cap.

Google Maps cost and security controls:

- Always restrict the browser key by exact HTTP referrer (`https://example.com/*`, separate dev key for `localhost`), and enable ONLY the specific APIs you use.
- For Places Autocomplete, always use **session tokens** so typing 10 characters bills as one session instead of 10 separate requests.
- Set per-API daily quotas + budget alerts in Google Cloud Console before launch (note: budget alerts email you, they do NOT stop traffic unless you configure quotas!).
- Never call Geocoding or Places API in a tight loop over thousands of rows; geocode once when saving an address in the database and respect Google's caching/terms of service.

### Lower-cost and open alternatives

| Option | Use when | Trade-off |
| --- | --- | --- |
| Google Maps Embed iframe / plain link (`https://maps.google.com/?q=...`) | Contact page showing one shop/office pin | Free, zero JS SDK bill; limited styling; embed sets third-party cookies — use click-to-load or privacy notice |
| [MapLibre GL JS](https://maplibre.org/) + OpenFreeMap / Protomaps / MapTiler / Stadia | Interactive multi-pin maps, real estate, delivery areas | Free/cheap at scale; always display required `© OpenStreetMap contributors` attribution and check tile provider commercial limits |
| Nominatim / Photon / Mapbox / LocationIQ | Geocoding / autocomplete | Public Nominatim rate-limits strictly (~1 req/s, no heavy commercial autocomplete) — use a paid/self-hosted tier for production |

## How to verify

- [ ] Searching special characters (`'`, `%`, `_`, `&`, very long strings) never crashes or returns unintended rows.
- [ ] Search, filters, sort and pagination execute on the server, obey RLS, cap `limit`, and persist in the URL across refresh and Back.
- [ ] Sorting by an unknown column string falls back or returns 400 (no SQL error).
- [ ] Distance query test with known coordinates confirms `longitude, latitude` order is correct.
- [ ] If using Google Maps: key is referrer-restricted, limited to required APIs, Places uses session tokens, and hard quotas + budget alerts are set in Google Cloud Console.
- [ ] Map embeds load lazily or on click without tanking mobile LCP or leaking cookies before consent where required.
- [ ] Zero-result states and mobile filter drawer work cleanly at 360 px width.
