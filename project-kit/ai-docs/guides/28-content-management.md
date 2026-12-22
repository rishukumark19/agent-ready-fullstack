# 28. Content management (CMS)

Clients almost always ask "can we edit the text and photos ourselves?" after you assume hardcoded pages — or conversely, you over-engineer a complex headless CMS for a 5-page brochure site that changes twice a year. This guide helps you pick the right content model, build safe previews and keep client edits from breaking the layout or introducing XSS.

## Rules for the AI

1. Choose the simplest content editing approach that matches how often the client edits and who edits it. Record the choice and reason in `DECISIONS.md`.
2. Never store unvalidated raw HTML pasted by editors and render it straight with `dangerouslySetInnerHTML` or Angular `[innerHTML]`. Use structured blocks/portable text or sanitize on render with a strict allowlist.
3. Put strict character/item limits and aspect-ratio hints on editable fields so an editor pasting a 40-word headline or a 6 MB portrait photo cannot destroy the layout or Core Web Vitals.
4. Separate `draft` and `published` states cleanly. Draft content must never leak to unauthenticated visitors, public APIs, sitemaps or search engines.
5. Configure cache revalidation (webhook or tag-based) on publish/unpublish/delete so clients do not message you asking "why didn't my edit appear?".
6. Plan redirects when an editor changes a page slug or deletes a published URL (`14-seo-and-content.md`).
7. Include a short plain-language editing guide and live walkthrough for the client in `HANDOVER.md`.

## Choosing the right CMS

| Option | Best for | Trade-off |
| --- | --- | --- |
| Git / Markdown / MDX (or [Keystatic](https://keystatic.com/) / [TinaCMS](https://tina.io/)) | Developer-maintained sites, docs, blogs where edits are rare or PR-reviewed | Lowest cost and attack surface; non-technical clients usually dislike Git workflows |
| [Payload CMS](https://payloadcms.com/) | Next.js + Postgres projects needing a real integrated admin, RBAC, versions and full data ownership | Lives in your app/database (self-hosted); check Next.js version compatibility and upgrade cadence |
| [Sanity](https://www.sanity.io/) | Rich editorial teams, multi-channel structured content, polished visual preview | Managed SaaS with quotas; free tier limits seats/datasets/bandwidth — check commercial terms |
| [Strapi](https://strapi.io/) / [Directus](https://directus.io/) | Standalone API/CMS serving multiple apps (web + mobile) or wrapping an existing SQL database | Separate server to host, patch and back up; review licenses (Directus uses BSL) |
| Custom lightweight tables in your `/admin` panel | Small sites with 3–5 editable sections (FAQ, announcements, gallery, testimonials, pricing list) | Zero extra vendor, single login, simple for clients; do not rebuild WordPress from scratch |

For static brochure/marketing sites, pairing [Astro](https://astro.build/) or statically rendered Next.js with a light CMS keeps hosting cheap and performance high.

## Designing safe content models

- Model content by meaning, not pixels: use structured fields (`eyebrow`, `heading`, `summary`, `ctaLabel`, `ctaHref`, `image`, `imageAlt`), not raw HTML blobs or visual spacing controls that let editors invent 9 fonts and neon colors.
- Require `alt` text on informative images (and a decorative checkbox when empty `alt=""` is intentional) so accessibility does not degrade after handover (`12-accessibility.md`).
- Validate links (`ctaHref`): allow relative paths, `https://`, `mailto:`, `tel:` — block `javascript:` and `data:` URLs.
- Use explicit status + scheduling columns: `status` (`draft`, `in_review`, `published`, `archived`), `published_at`, `unpublish_at` (optional for offers/events), `author_id`, `updated_at`.
- Include per-item SEO fields with sensible fallbacks: `seo_title`, `seo_description`, `og_image`, `noindex` toggle (default false only for public content types).
- Keep global settings in one singleton (`site_settings`): business phone, email, address, WhatsApp number, social links, footer legal blurb, announcement banner.
- Support slug change redirects: store a `redirects` table mapping `old_path` → `new_path` (`301`/`308`) automatically when a published slug changes, and prevent redirect loops.

## Draft preview and cache invalidation

- Next.js [Draft Mode](https://nextjs.org/docs/app/guides/draft-mode): protect the `/api/draft` activation route with a verified secret or authenticated editor session (never leave an open toggle!), validate the redirect path to a relative same-origin URL (prevent open redirects), disable public caching while active, and provide an obvious "Previewing draft — Exit preview" banner.
- Revalidation: trigger on-demand cache/tag revalidation from a signed server webhook on publish/update/delete. Verify the webhook signature in constant time and keep it idempotent.
- Never include `draft` rows in `sitemap.xml`, RSS feeds, search indexes or static generation lists.

## Media library and image hygiene

- Restrict allowed upload formats (JPEG, PNG, WebP, AVIF; PDF for brochures) and size caps; validate real MIME bytes on the server (`19-payments-email-files-jobs.md`).
- Block raw user-uploaded SVGs unless sanitized, since SVGs can execute scripts.
- Auto-generate responsive sizes/WebP via the CMS, image CDN or framework optimizer; strip EXIF/GPS metadata on upload.
- Enforce crop/aspect-ratio guidance in the upload dialog ("16:9 hero image, at least 1600×900 px") and track where images are referenced before letting editors delete an asset in use.
- Store asset license/credit metadata alongside uploaded stock photos (`39-content-assets-and-licensing.md`).

## Rich text and embeds

- Prefer structured rich-text formats (Portable Text, Lexical JSON, TipTap JSON) rendered by React/Angular components you control, rather than storing raw HTML strings.
- Restrict rich-text toolbar options to what `DESIGN.md` supports (headings `h2`–`h4` — reserve `h1` for the page title!, bold, italic, links, lists, blockquote, code, image, callout).
- Embeds (YouTube, Vimeo, Instagram, Google Maps): paste URL only (never raw `<iframe>` HTML!), validate the host against an allowlist, extract the video/map ID, and render a privacy-enhanced click-to-load facade (`13-performance.md`, `20-legal-and-privacy.md`).

## Multi-editor workflows and governance

- Roles: `author` (creates drafts), `editor` (reviews and publishes), `admin` (manages schemas, users, redirects, settings). Not every client staff member needs delete/publish rights.
- Revision history: keep snapshots of published versions (at least last N versions) so accidental edits can be rolled back in one click without restoring the entire database.
- Scheduled publishing: run a UTC cron/job to publish due items and trigger revalidation; clearly display the venue/business timezone in the CMS picker.
- Never seed production with fake client testimonials, fake blog posts or lorem ipsum.

## How to verify

- [ ] A signed-out visitor cannot view draft/unpublished items via page URL, API, sitemap or search.
- [ ] Draft preview requires auth or a verified secret and rejects external redirect targets.
- [ ] Pasting `<script>` or `javascript:` links into rich text or CTA URL fields is stripped or rejected.
- [ ] Publishing, editing and unpublishing updates the live site automatically via revalidation within seconds.
- [ ] Changing a published item's slug creates a permanent redirect from the old URL (no 404).
- [ ] Uploading a huge image or wrong file type is rejected; deleting an in-use asset warns the editor.
- [ ] Extreme-length titles/descriptions truncate or wrap cleanly at 360 px width without overflowing the layout.
- [ ] A non-technical test user can create a draft, preview it, publish it, fix a typo and revert an edit using only the client editing guide.
