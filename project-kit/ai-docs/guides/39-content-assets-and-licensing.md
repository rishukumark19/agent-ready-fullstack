# 39. Content, assets and licensing

Copyright lawsuits over a single carelessly grabbed Google image, an unlicensed commercial font, a GPL library accidentally bundled into proprietary client code, or a client who hands you copyrighted photos without rights happen far more often than server hacks. This guide covers asset provenance, font/icon/stock/open-source licenses, embeds, and AI-generated content copyright limits.

## Rules for the AI

1. Never download random images from Google Images, Pinterest, Behance, Dribbble or competitor websites. Use only client-supplied assets (with written confirmation they hold rights), properly licensed stock, or original assets recorded in an asset ledger.
2. Never ship watermarked stock images (`Shutterstock`, `Getty`, `iStock`, etc.) on staging or production.
3. Never invent fake client photos, logos, partner brand walls ("Trusted by Google/Tata") or team portraits.
4. Check and record the license of every font, icon pack, photo, illustration, video, audio clip and npm package in `DESIGN.md` / `ARCHITECTURE.md` before launch.
5. Never copy another website's layout verbatim, brand identity, trademarked name, copy or CSS/JS source. Inspiration is fine; cloning creates legal exposure.
6. Disclose AI-generated images/copy and warn clients about copyright limitations (no guaranteed exclusive copyright in several jurisdictions!).

## Asset ledger (keep in `DESIGN.md` or `HANDOVER.md`)

| Asset | Source / URL | License | Commercial use OK | Attribution required | Notes / proof saved |
| --- | --- | --- | --- | --- | --- |
| Logo & brand photos | Client supplied | Client warranty in contract | yes | no | Confirmed via email YYYY-MM-DD |
| Hero font (`Inter`) | Fontsource / Google Fonts | SIL OFL 1.1 | yes | no | Self-hosted |
| Icons (`lucide-react`) | npm | ISC | yes | no | |
| Stock photo `office-1.jpg` | Unsplash / Pexels / paid license | License name + invoice # | yes | no / credit | Receipt archived |

## Licenses by asset type

### Stock photos and videos

- **Free commercial stock (Unsplash, Pexels, Pixabay):** usually free for commercial web use without attribution, **BUT** check carefully for **identifiable people (model release)**, **recognizable trademarks/brands/buildings (property release)**, and **ban on redistributing/reselling raw files** or using photos in defamatory/sensitive contexts (e.g. placing a real stock model on a clinic "before/after" or loan-defaulter page!).
- **Paid stock (Shutterstock, Adobe Stock, Getty):** purchase under the **client's** account so the license belongs to them! Standard web licenses often exclude resale templates/merchandise or high print runs; keep the invoice PDF.
- **CC-BY / CC-BY-SA:** require exact author/license attribution link; ShareAlike (`SA`) forces adaptations to share the same license.

### Fonts

- **Open-source (SIL OFL 1.1, Apache 2.0):** Google Fonts / [Fontsource](https://fontsource.org/). Safe for commercial web apps and self-hosting; usually cannot resell the font file alone. Self-host through `next/font` or Fontsource for performance and EU privacy (`11-design-ui-fonts-animation.md`, `20-legal-and-privacy.md`).
- **Commercial / foundry fonts (Adobe Fonts, paid desktop fonts):** a **Desktop license** does NOT cover uploading `.woff2` files to a website! Webfonts often require a separate license capped by monthly pageviews or domains, bought in the **client's** name.
- **Verify Indian script glyph coverage** (`₹` symbol + Hindi/Kannada/Tamil/Malayalam matras) before locking a font choice.

### Icons, illustrations and 3D assets

- Verify licenses on icon libraries (`Lucide` ISC, `Heroicons` MIT, `Phosphor` MIT, `Tabler` MIT) — watch packs that require visible attribution on the free tier (`Flaticon`, `Freepik` free tiers typically require credit!).
- Lottie / Rive / 3D models (Sketchfab, Poly Pizza): check individual creator licenses (`CC-BY` vs editorial-only).

### Video and audio embeds

- Prefer privacy-enhanced embeds (for example `youtube-nocookie.com`) loaded via a click-to-load poster thumbnail facade (`13-performance.md`, `20-legal-and-privacy.md`).
- Never strip player branding or download/re-host YouTube/Instagram videos without the copyright owner's permission.
- Background music/sound effects on client sites require explicit web-sync/commercial licensing (never use trending copyrighted songs!).

## Open-source software licenses

Quick engineering triage (flag non-permissive licenses to the owner/lawyer before installing!):

| License | Typical commercial client use | Action |
| --- | --- | --- |
| MIT, ISC, BSD-2/3, Apache-2.0, Unlicense | Generally safe for proprietary commercial apps | Keep required copyright notices where distributed; Apache-2.0 includes patent grant |
| LGPL | Linking usually OK; static bundling/modifying library needs care | Review before bundling in frontend |
| GPL-2.0 / GPL-3.0 | Copyleft: distributing derivative works requires releasing source under GPL | Stop and ask owner before embedding |
| AGPL-3.0 | Strong network copyleft: serving modified software over the web triggers source-disclosure obligations | Stop and ask owner before embedding (running unmodified as an external tool/DB differs from embedding code) |
| BSL / SSPL / ELv2 / Custom ("source-available") | Often bans offering as a competing SaaS or commercial use above a threshold | Read the exact license text! (e.g. GSAP standard license bans competing visual animation builders) |
| No license detected | **All rights reserved by default!** NOT free to copy or use in production | Do not use |

Run a license check (e.g. `pnpm licenses list` or license-checker tooling) before client handover. **CRITICAL:** Approve third-party software at the **deployed artifact / tag level** — never rely solely on a repository's top-level GitHub license badge! Check nested `ENTERPRISE-LICENSE.md` directories, paid add-ons/plugins, Docker base images, and fonts. On GitHub, `NOASSERTION` means **NOT cleared**. Record this procurement line per deployed component: `canonical repo -> archived flag -> tag/commit or image digest -> root + nested license files -> paid features used -> distribution/SaaS model -> notices & renewal owner`.

## AI-generated images, video and copy

- **Copyright uncertainty:** in the United States, the Copyright Office maintains that **purely AI-generated output without sufficient human authorship is not copyrightable**; in India and other countries, AI authorship and infringement liability remain unsettled and actively litigated. Never promise a client "you own exclusive copyright on these AI-generated hero images/articles"!
- **Trademark & likeness traps:** AI image generators can accidentally reproduce trademarked logos, celebrity faces or artist styles. Inspect generated assets manually before publishing; never generate fake employee headshots or fake customer photos.
- **Labeling duties:** check synthetic content labelling rules in `34-ai-features-in-the-product.md` (EU AI Act Art. 50, India IT Rules Amendment 2026).
- **Client tool policy & rights:** confirm your AI tool's paid commercial-use terms grant you rights to use generated outputs for clients, and do not feed client confidential/copyrighted brand materials into tools that train on inputs.

## Trademark, competitor copying and user-generated content

- Remind clients to verify their business name/logo doesn't infringe existing trademarks (you build the site; the client warrants trademark clearance).
- Do NOT embed competitor logos in "comparison" tables without honest fair-use legal review, and never scrape competitor product photos, descriptions or reviews.
- If users upload photos/posts (marketplaces, directories, forums): require uploaders to confirm they hold rights in Terms, add a clear Copyright/Takedown contact (and grievance workflow per `38-sector-rules-and-regulated-industries.md`), and build a quick admin unpublish button.

## Client-supplied asset rule

Ask clients to confirm in writing (covered in your contract / `CONTENT_TRACKER.md`): "You own or hold valid commercial web licenses for all text, photos, logos, videos and fonts you supply." That protects your agency when a client emails a random photo they pulled from Google!

## How to verify

- [ ] Zero watermarked images, placeholder stock or Google-scraped competitor assets exist anywhere in `public/` or the CMS.
- [ ] Every external font, icon set, stock photo, video and illustration is recorded in `DESIGN.md` with source, license and proof of purchase (if paid).
- [ ] `pnpm licenses list` reviewed: no surprise GPL, AGPL, unlicensed or restricted commercial packages embedded without explicit sign-off.
- [ ] YouTube/video embeds use privacy-enhanced click-to-load facades; no unlicensed background audio.
- [ ] No fake logos, partner badges, fake team headshots or unverified AI-generated testimonials appear anywhere.
- [ ] AI-generated images/copy used on the site (if any) are reviewed for likeness/trademarks and flagged to the client with copyright limits noted.
