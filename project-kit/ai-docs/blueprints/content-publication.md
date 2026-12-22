# Blueprint: content publication, blog and docs

Magazines, niche blogs, news sites, documentation hubs, research archives, multi-author editorial sites.

## Interfaces

- Public site: home/feed, category/tag archives, article page (`/blog/[slug]`), author profile, search, RSS/Atom feed, newsletter signup, legal pages.
- Editorial / CMS studio (`/admin` or headless CMS): draft, preview, review, publish, schedule, media library, redirect manager, author management.

## Roles

- Visitor: read, search, share, subscribe to newsletter, optionally submit comments.
- Author: create/edit own drafts, upload media, submit for review.
- Editor: review, edit all posts, publish/unpublish, manage tags/featured slots.
- Admin: users, roles, redirects, site settings, ad/analytics config.

## Core tables

- `articles`: `id`, `slug` (unique), `title`, `excerpt`, `body_json` (structured rich text, never raw untrusted HTML), `cover_image`, `cover_alt`, `author_id`, `category_id`, `status`, `published_at`, `seo_*`, `updated_at`.
- `categories`, `tags`, `article_tags`, `authors`, `redirects` (`old_path` unique -> `new_path`), `newsletter_subscribers` (with `confirmed_at`, `unsubscribed_at`, consent timestamp).
- `article_revisions` (rollback accidental edits).
- Optional `comments` (if enabled: moderation status, spam filter, report button -> IT Rules 2021 grievance officer!).

## Critical workflows and edge cases

- Draft isolation: unpublished posts never leak via URL, API, RSS, sitemap or search.
- Authenticated draft preview + on-demand cache revalidation on publish/update/unpublish.
- Automatic `301`/`308` redirect when a published slug changes.
- Search with Postgres FTS + trigram (`31-search-filters-maps-and-location.md`).
- Newsletter double opt-in + one-click `List-Unsubscribe` header + bounce suppression.
- Disclose AI-generated public-interest text / synthetic media where EU AI Act Art. 50 or India IT Rules 2026 apply (`34-ai-features-in-the-product.md`).
- Image/font licensing ledger (`39-content-assets-and-licensing.md`) and JSON-LD `Article` + `BreadcrumbList` schema.

## Common v1 non-goals

- Paywalls/subscriptions (add `membership-community.md` if needed), public user profiles, real-time collaborative Google-Docs editing.

## Key guides to open

`14`, `25`, `28`, `30`, `31`, `33`, `38`, `39`.
