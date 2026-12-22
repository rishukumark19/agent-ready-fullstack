# 13. Performance

Speed is a feature: it affects conversions, search ranking and whether the site is usable on a mid-range phone on mobile data, which is how a large share of real visitors arrive.

## Targets

Core Web Vitals, measured at the 75th percentile of real page views, on mobile ([web.dev thresholds](https://web.dev/articles/defining-core-web-vitals-thresholds)):

| Metric | What it measures | Good | Poor |
| --- | --- | --- | --- |
| LCP, Largest Contentful Paint | When the main content appears | at or under 2.5 s | over 4.0 s |
| INP, Interaction to Next Paint | How fast the page responds to input | at or under 200 ms | over 500 ms |
| CLS, Cumulative Layout Shift | How much the layout jumps | at or under 0.1 | over 0.25 |

Project budgets (defaults; adjust in `ARCHITECTURE.md`): Lighthouse mobile performance score of 90 or more on key pages, and a JavaScript budget per route agreed in Phase 2 and checked in CI.

## Rules for the AI

1. Measure before and after. No optimisation without a number, and no claim of "faster" without one.
2. Ship less JavaScript. Server-render by default; every client component and every dependency must earn its weight.
3. Before adding a package, check its size and whether the platform or an existing dependency already does the job.
4. Never trade correctness or security for speed. Do not cache personalised or permission-dependent data in a shared cache.
5. Do not optimise prematurely inside code (memoising everything). Fix the big things: images, fonts, JavaScript, queries.

## The big wins, in order

### Images (usually the LCP element)

- Use the framework image component so images are resized, served in modern formats and lazy-loaded.
- Correct `sizes` so phones do not download desktop images.
- The LCP image is not lazy-loaded and gets high priority.
- Width and height or aspect ratio always set.
- Compress originals before upload; nobody needs a 6 MB hero. [sharp](https://github.com/lovell/sharp) for build-time or upload-time processing.
- Prefer CSS and SVG to images for simple shapes and icons.

### Fonts

Self-host, WOFF2, few weights, subset, sensible `font-display`, matched fallback metrics. Details and sources in `11-design-ui-fonts-animation.md`.

### JavaScript

- Keep client boundaries small (`10-frontend-engineering.md`).
- Load heavy, below-the-fold or rarely used pieces on demand: charts, editors, maps, 3D, animation libraries, modals.
- Import only what you use; avoid packages that cannot be tree-shaken.
- Remove unused dependencies ([knip](https://github.com/webpro-nl/knip)).
- Inspect the bundle with the framework's analyzer before launch and after adding any large dependency.
- Long tasks hurt INP: break up heavy work, debounce expensive handlers, virtualise long lists.

### Third-party scripts

Analytics, chat widgets, tag managers, embeds and ad pixels are often the heaviest things on the page.

- Each one needs an owner-approved reason.
- Load after the page is interactive, or on user action (click to load a video or chat).
- Prefer lightweight, privacy-friendly analytics.
- Remove what is no longer used.

### Rendering strategy

| Content | Strategy |
| --- | --- |
| Marketing pages, blog, docs, listings that change rarely | Static generation, revalidated on a schedule or on change |
| Pages personalised per user (dashboard) | Server-rendered per request; static shell with streamed dynamic parts |
| Highly interactive tools behind login | Client-heavy is acceptable; still ship a fast shell |

- Stream slow parts with `Suspense` so the first content paints early.
- Start independent data fetches in parallel, not one after another.
- In Next.js 16, caching through Cache Components is opt-in ([Next.js 16 blog](https://nextjs.org/blog/next-16)); be explicit about what is cached, for how long and what invalidates it.
- A nonce-based CSP forces dynamic rendering and disables CDN caching for those pages ([Next.js CSP guide](https://nextjs.org/docs/app/guides/content-security-policy)); weigh that for marketing pages.

### Layout stability (CLS)

- Reserve space for images, embeds, ads and anything loaded late.
- Skeletons match the final layout.
- Never insert content above existing content after load (banners, cookie bars) without reserved space.
- Animate with `transform`, not layout properties ([web.dev](https://web.dev/articles/animations-guide)).

### Backend and database

- Index the columns you filter and sort by; paginate; select only needed columns; avoid N+1 queries (`06-database.md`).
- Put the app's server region close to the database region. A function in the US calling a database in Mumbai adds a round trip to every query.
- Use the connection pooler from serverless code ([Supabase connection guide](https://supabase.com/docs/guides/database/connecting-to-postgres)).
- Cache expensive, non-personal results; set timeouts on external calls.
- Move slow work (email, image processing, reports) to background jobs.

### Delivery

- Static assets are served from a CDN with long cache lifetimes and hashed file names (the default on modern hosts).
- Compression (Brotli or gzip) and HTTP/2 or HTTP/3 enabled (default on modern hosts).
- `preconnect` only to origins that are really needed early.

## Measuring

| Kind | Tool | When |
| --- | --- | --- |
| Lab | [Lighthouse](https://github.com/GoogleChrome/lighthouse) in Chrome DevTools, mobile profile with throttling | During development |
| Lab in CI | [Lighthouse CI](https://github.com/GoogleChrome/lighthouse-ci) with budgets that fail the build | Every pull request, on the preview URL |
| Field | [web-vitals](https://github.com/GoogleChrome/web-vitals) library, the host's speed analytics, Search Console's Core Web Vitals report | After launch, continuously |
| Deep dive | Chrome DevTools Performance panel; the [Chrome DevTools MCP server](https://github.com/ChromeDevTools/chrome-devtools-mcp) lets an agent record and read traces | When a metric is bad |

Lab scores on a fast laptop flatter the site. Test on a real mid-range Android phone and a throttled connection. Field data is the truth; lab data is for debugging.

Further reading: the [Front-End Performance Checklist](https://github.com/thedaviddias/Front-End-Performance-Checklist).

## How to verify

- [ ] Lighthouse mobile on key pages meets the budget; results recorded in `PROGRESS.md`.
- [ ] LCP element identified per key page and loaded with priority.
- [ ] No layout shift on load, on font swap or when banners appear.
- [ ] Bundle analysis reviewed; no accidental large dependency in the client bundle.
- [ ] Slow queries checked with `explain analyze`; lists paginated.
- [ ] Field monitoring of Web Vitals is active in production.
