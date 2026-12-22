# Design

The visual rules for this project. Agents read this before building any UI, so the product looks the same in every session. Copy to `ai-docs/project/DESIGN.md`.

Rules for the AI:

- Use only what is defined here. A colour, size, radius, shadow or duration that is not a token is a bug.
- If something needed is missing, propose an addition and wait for approval. Do not improvise.
- Never invent the brand. Missing logo, palette or references means asking the owner.
- Background reading: `ai-docs/guides/11-design-ui-fonts-animation.md` and `12-accessibility.md`.

Status: `TODO draft / approved on YYYY-MM-DD`

## 1. Direction

- Personality in three words: TODO (for example calm, precise, warm)
- Audience and context of use: TODO
- References and what to take from each:
  - TODO URL or screenshot: TODO what to borrow (spacing, type, tone)
  - TODO
- What it must not look like: TODO
- Light, dark or both: TODO

## 2. Brand assets

| Asset | File | Usage rule |
| --- | --- | --- |
| Logo (full) | TODO path | Minimum size, clear space |
| Logo (mark) | TODO | Favicon, small spaces |
| Social share image | TODO | 1200 x 630 |

## 3. Colour

Semantic tokens as CSS variables. Components use the token name, never the raw value.

| Token | Light | Dark | Used for |
| --- | --- | --- | --- |
| `--background` | TODO | TODO | Page background |
| `--foreground` | TODO | TODO | Body text |
| `--muted` | TODO | TODO | Subtle surfaces |
| `--muted-foreground` | TODO | TODO | Secondary text |
| `--card` | TODO | TODO | Raised surfaces |
| `--border` | TODO | TODO | Dividers, input borders |
| `--primary` | TODO | TODO | Main action, links |
| `--primary-foreground` | TODO | TODO | Text on primary |
| `--destructive` | TODO | TODO | Delete, errors |
| `--success` | TODO | TODO | Confirmation |
| `--warning` | TODO | TODO | Caution |
| `--ring` | TODO | TODO | Focus outline |

Rules:

- One accent colour. Colour is not the only way any information is conveyed.
- Contrast: 4.5:1 for normal text, 3:1 for large text and interface elements. Checked pairs: TODO
- Gradients: TODO none / only where listed here.

## 4. Typography

| Role | Family | Source and license | Weights |
| --- | --- | --- | --- |
| Headings | TODO | TODO | TODO |
| Body | TODO | TODO | TODO |
| Monospace (optional) | TODO | TODO | TODO |

Loading: through the framework's font system or self-hosted; only the weights and subsets used; `font-display: swap`.

Scale:

| Token | Size | Line height | Weight | Used for |
| --- | --- | --- | --- | --- |
| `display` | TODO | TODO | TODO | Hero headline |
| `h1` | TODO | | | Page title |
| `h2` | TODO | | | Section title |
| `h3` | TODO | | | Card title |
| `body` | 16 px | 1.5 | 400 | Text |
| `small` | 14 px | | | Secondary text |
| `caption` | 12 px | | | Labels, meta |

Rules: body text never below 16 px on mobile; line length 45 to 75 characters; one `h1` per page.

## 5. Spacing and layout

- Spacing scale (px): 4, 8, 12, 16, 24, 32, 48, 64, 96. No other values.
- Container max width: TODO. Page gutters: TODO mobile, TODO desktop.
- Breakpoints: TODO
- Grid: TODO columns and gap
- Section vertical rhythm: TODO mobile, TODO desktop
- Minimum touch target: 44 x 44 px

## 6. Shape and depth

| Token | Value | Used for |
| --- | --- | --- |
| `radius-sm` | TODO | Inputs, badges |
| `radius-md` | TODO | Buttons, cards |
| `radius-lg` | TODO | Dialogs, large surfaces |
| `shadow-sm` | TODO | Cards |
| `shadow-md` | TODO | Dropdowns, popovers |
| `shadow-lg` | TODO | Dialogs |

Borders: TODO width and when to use a border instead of a shadow.

## 7. Components

- Library: TODO (and which primitives)
- Icon set: TODO, one only; default size TODO, stroke TODO
- Buttons: variants TODO (primary, secondary, ghost, destructive); sizes TODO; one primary button per view
- Forms: label above the field; helper text below; errors inline below the field in the destructive colour with an icon; required fields marked TODO how
- Feedback: toast for TODO; inline message for TODO; dialog only for TODO
- Tables and lists: TODO density, zebra or dividers, mobile behaviour
- Navigation: TODO desktop pattern, TODO mobile pattern
- Empty states: TODO illustration or icon, one sentence, one action
- Loading: skeletons that match the final layout for content; spinner only inside buttons
- Images: aspect ratios TODO; always with dimensions and alt text; treatment TODO (radius, overlay)

## 8. Motion

- Library: TODO (one only)
- Purpose of motion in this product: TODO (feedback, orientation, a small amount of delight on TODO)

| Token | Value | Used for |
| --- | --- | --- |
| `duration-fast` | TODO 150 ms | Hover, press |
| `duration-base` | TODO 250 ms | Menus, panels |
| `duration-slow` | TODO 400 ms | Page-level transitions |
| `ease-out` | TODO | Entering |
| `ease-in` | TODO | Leaving |

Allowed effects: TODO (for example fade, small translate up to 16 px, scale between 0.96 and 1)
Not allowed: TODO (for example parallax, scroll hijacking, looping background motion, motion on every section)

Where motion is used:

| Place | Effect | Trigger |
| --- | --- | --- |
| TODO | TODO | TODO |

Rules: transform and opacity only; reduced motion replaces movement with a fade or nothing; nothing delays content or blocks input.

## 9. Voice and content

- Tone: TODO
- Person: TODO ("you" and "we")
- Words to use and avoid: TODO
- Buttons say what they do: "Book appointment", not "Submit"
- Error messages say what happened and what to do next
- Dates, numbers, currency format: TODO

## 10. Do and do not

Do:

- TODO

Do not:

- Purple or pink gradients, glass effects, glow, emoji as icons, stock illustrations, invented testimonials, generic marketing phrases (unless this file says otherwise).
- TODO
