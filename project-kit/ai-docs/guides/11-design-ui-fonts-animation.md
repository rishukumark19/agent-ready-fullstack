# 11. Design, UI, fonts and animation

AI builds interfaces that work but look generic: the same purple gradient, the same centred hero, the same three feature cards, emoji as icons, animation on everything. Good design is mostly consistency and restraint, and both can be written down as rules. That is what `ai-docs/project/DESIGN.md` is for.

## Rules for the AI

1. Before building any UI, read `ai-docs/project/DESIGN.md`. If it is missing or incomplete, fill it in with the owner first (template in `ai-docs/templates/DESIGN.md`).
2. Use only the tokens defined there: colours, type scale, spacing, radius, shadows, motion. No one-off hex values, pixel sizes or durations in components.
3. Never invent the brand. If there is no logo, palette or reference, ask for references or propose two or three directions and let the owner choose.
4. Maximum two font families (plus an optional monospace). One accent colour. One icon set. One animation library.
5. Motion must have a purpose (feedback, orientation, continuity). Decoration is used sparingly, and every animation has a reduced-motion alternative.
6. Check your own work visually: take screenshots at mobile and desktop widths and compare them with the reference before reporting done. Anthropic notes that results get much better after two or three such iterations ([Anthropic](https://www.anthropic.com/research/claude-code-best-practices)).
7. Check licenses before adding fonts, icons, images, illustrations or animation files.

## Avoid the "AI-generated" look

| Common AI default | Do instead |
| --- | --- |
| Purple or blue-to-pink gradients everywhere | A palette from the brand or from an agreed reference |
| Emoji as icons | One consistent icon set |
| Every section centred, same card grid repeated | Vary layout with intent; align to a grid; let content decide |
| Everything fades and slides in on scroll | Animate a few key moments; leave the rest still |
| Glassmorphism, glow and heavy shadows on everything | One elevation style, used consistently |
| Generic copy ("Elevate your workflow", "Seamless experience") | Specific words about the real product and customer |
| Stock illustrations and fake testimonials | Real photos, real screenshots, real quotes, or nothing |
| Tiny grey text on white | Contrast that passes WCAG AA |
| Five font sizes within one card | A type scale with clear hierarchy |

## Design tokens

Define once, as CSS variables, and map them into the styling system (Tailwind v4 reads its theme from CSS). Semantic names, not raw colour names, so dark mode and rebranding are a token change.

| Token group | Guidance |
| --- | --- |
| Colour | `background`, `foreground`, `muted`, `border`, `primary`, `primary-foreground`, `destructive`, `success`, `warning`, focus `ring`. Define light and dark values together |
| Typography | Families; a scale of 6 to 8 sizes; weights; line heights (about 1.5 for body, tighter for headings) |
| Spacing | A 4 px based scale: 4, 8, 12, 16, 24, 32, 48, 64, 96 |
| Radius | Two or three values, used consistently |
| Shadow | Two or three elevation levels |
| Layout | Container max width, gutters, breakpoints |
| Motion | Durations (fast, base, slow) and easing curves |
| Z-index | A named scale (dropdown, sticky, modal, toast) |

Contrast is a requirement, not taste: 4.5:1 for normal text and 3:1 for large text at WCAG AA ([W3C](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)). Check every text and background pair, in both themes.

## Layout and hierarchy

- One primary action per screen. Everything else is visually secondary.
- Hierarchy comes from size, weight, colour and space. If everything is bold, nothing is.
- Generous, consistent spacing. Related things close together, unrelated things further apart.
- Line length of roughly 45 to 75 characters for body text.
- Align to a grid. Uneven edges read as sloppy even when the viewer cannot say why.
- Design the empty, loading and error states with the same care as the full state. Skeletons should match the final layout to avoid shifts.
- Dark mode: only if the owner wants it. If yes, design it; do not just invert.

## Fonts

Technical rules:

- Self-host. In Next.js, `next/font` downloads Google Fonts at build time and serves them from your own domain, with no requests to Google and no layout shift ([Next.js fonts](https://nextjs.org/docs/app/getting-started/fonts)). Elsewhere use [Fontsource](https://fontsource.org/docs/getting-started/introduction), which ships open-source fonts as npm packages.
- WOFF2 only, unless legacy browsers must be supported ([web.dev](https://web.dev/articles/font-best-practices)).
- Prefer a variable font when you need several weights; Fontsource publishes them as `@fontsource-variable/<font>` ([Fontsource install docs](https://fontsource.org/docs/getting-started/install)).
- Use as few fonts and weights as possible; the fastest font is one that is not requested ([web.dev](https://web.dev/articles/font-best-practices)).
- Subset to the characters and languages you use ([web.dev](https://web.dev/articles/font-best-practices)).
- Choose `font-display` deliberately: `swap` shows fallback text immediately; `optional` avoids late swaps ([web.dev](https://web.dev/articles/font-best-practices)). Match the fallback font's metrics (`size-adjust`) to limit layout shift.
- Preload only the one or two fonts used above the fold, with `crossorigin` ([web.dev](https://web.dev/learn/performance/optimize-web-fonts)).
- Always declare a fallback stack ending in a generic family.

Licensing: most Google Fonts and Fontsource fonts use the SIL Open Font License, which allows commercial use, but each font has its own license, so check the license file in the font's package or repository. Paid foundry fonts usually need a web license per domain; record the license in `DESIGN.md`.

Choosing:

| Need | Good open-source starting points |
| --- | --- |
| Neutral interface sans | [Inter](https://github.com/rsms/inter), [Geist](https://github.com/vercel/geist-font), Manrope, DM Sans, Plus Jakarta Sans |
| Friendly or geometric | Poppins, Outfit, Space Grotesk |
| Editorial serif for headings | Fraunces, Playfair Display, Instrument Serif, Lora |
| Monospace | [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono), Geist Mono |
| Indian languages | Noto Sans (Devanagari, Tamil, Kannada and others), Hind, Mukta |

Pair by contrast: a serif for headings with a sans for body, or one family at different weights. Browse [Google Fonts](https://github.com/google/fonts) and the [awesome-fonts](https://github.com/brabadu/awesome-fonts) list for more.

## Icons and imagery

- One icon set per project, same stroke width and size grid: [Lucide](https://github.com/lucide-icons/lucide), [Tabler](https://github.com/tabler/tabler-icons), [Heroicons](https://github.com/tailwindlabs/heroicons) or [Phosphor](https://github.com/phosphor-icons/core). Brand logos from [Simple Icons](https://github.com/simple-icons/simple-icons), respecting each brand's guidelines.
- Import icons individually so the bundle contains only what is used.
- Icon-only buttons need an accessible name.
- Photos and illustrations: owned, licensed or generated with rights to use. Record the source. Never hotlink.
- Provide favicon, app icons and a default social sharing image.

## Component libraries

| Library | Use when |
| --- | --- |
| [shadcn/ui](https://github.com/shadcn-ui/ui) | Default for React and Tailwind. Components are copied into your repo so you own and edit them; new projects default to Base UI primitives ([shadcn changelog](https://ui.shadcn.com/docs/changelog)) |
| [Base UI](https://github.com/mui/base-ui), [Radix](https://github.com/radix-ui/primitives), [React Aria](https://github.com/adobe/react-spectrum), [Headless UI](https://github.com/tailwindlabs/headlessui) | Unstyled accessible primitives for a fully custom look |
| [Mantine](https://github.com/mantinedev/mantine), [HeroUI](https://github.com/heroui-inc/heroui), [daisyUI](https://github.com/saadeghi/daisyui) | A complete styled kit, fastest for dashboards |
| [Angular Material](https://github.com/angular/components), [PrimeNG](https://github.com/primefaces/primeng), [spartan](https://github.com/spartan-ng/spartan) | Angular projects |
| [Sonner](https://github.com/emilkowalski/sonner), [Vaul](https://github.com/emilkowalski/vaul), [cmdk](https://github.com/dip/cmdk) | Toasts, drawers, command menu |
| [TanStack Table](https://github.com/TanStack/table), [Recharts](https://github.com/recharts/recharts), [ECharts](https://github.com/apache/echarts) | Data tables and charts |

Animated section collections (copy-paste, built on shadcn conventions): [Magic UI](https://github.com/magicuidesign/magicui), [React Bits](https://github.com/DavidHDev/react-bits), [Motion Primitives](https://github.com/ibelick/motion-primitives), [Animate UI](https://github.com/imskyleen/animate-ui). Use one or two pieces as accents. A page assembled entirely from these looks like every other page assembled from these. More in `24-resource-library.md`.

## Animation

### Principles

- Animate `transform` and `opacity`. They run on the compositor; properties that trigger layout or paint (`top`, `left`, `width`, `height`, `margin`) cause jank ([web.dev](https://web.dev/articles/animations-guide)).
- Use `will-change` sparingly and only for a measured problem ([web.dev](https://web.dev/articles/animations-guide)).
- Rule-of-thumb timings: 100 to 200 ms for small feedback (hover, press), 200 to 400 ms for panels and page elements. Ease out for things entering, ease in for things leaving. Nothing in the interface should make the user wait for an animation.
- Honour `prefers-reduced-motion`: remove, reduce or replace motion for users who ask for less ([MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-reduced-motion)). Replace movement with a simple fade; do not just delete feedback.

```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
}
```

- Never animate in a way that blocks input, hijacks scrolling, or hides content until a script runs. Content must be visible without JavaScript and to search engines.
- Animation libraries need the browser. In Next.js they belong in client components, loaded only where used.
- No autoplaying motion longer than five seconds without a pause control, and nothing that flashes.

### Choosing the tool

Pick the lowest row that does the job.

| Need | Tool | Notes |
| --- | --- | --- |
| Hover, focus, simple transitions, keyframes | Plain CSS | No JavaScript, best performance |
| Page and element transitions between states or routes | View Transitions API | Same-document view transitions are Baseline Newly available since October 2025 ([web.dev](https://web.dev/blog/same-document-view-transitions-are-now-baseline-newly-available)); always works as progressive enhancement |
| Add and remove list items smoothly | [AutoAnimate](https://github.com/formkit/auto-animate) | One line, tiny |
| React component animation, layout animation, gestures, scroll-triggered reveals | [Motion](https://github.com/motiondivision/motion) | Package `motion`, import from `motion/react`; MIT licensed ([Motion docs](https://motion.dev/docs/react), [npm](https://www.npmjs.com/package/motion)) |
| Complex timelines, scroll storytelling, text splitting, SVG morphing | [GSAP](https://github.com/greensock/GSAP) | Free including all plugins for commercial use; the license forbids using it to build tools that compete with Webflow's visual animation builder ([GSAP license](https://gsap.com/community/standard-license/)) |
| Smooth scrolling | [Lenis](https://github.com/darkroomengineering/lenis) | Keeps native scrolling, so sticky positioning and anchors work; disables smoothing under reduced motion by default ([Lenis README](https://github.com/darkroomengineering/lenis)) |
| Designer-made vector animation | [dotLottie](https://github.com/LottieFiles/dotlottie-web), [Lottie](https://github.com/airbnb/lottie-web), [Rive](https://github.com/rive-app/rive-react) | Lazy-load; check file size |
| 3D | [three.js](https://github.com/mrdoob/three.js) with [React Three Fiber](https://github.com/pmndrs/react-three-fiber) | Heavy; load on demand; provide a static fallback |
| Carousels | [Embla](https://github.com/davidjerleke/embla-carousel), [Swiper](https://github.com/nolimits4web/swiper) | Must be keyboard and touch accessible |
| Small celebrations | [canvas-confetti](https://github.com/catdad/canvas-confetti) | On real success moments only |
| Angular | Native CSS with `animate.enter` and `animate.leave`, or GSAP | See `21-angular-profile.md` |

Do not mix Motion and GSAP in one project without a clear reason; each adds weight.

### Scroll effects

- Reveal-on-scroll: subtle (small translate and fade), once, and never for the first screen.
- Scroll-linked animation, pinning and parallax are expensive on phones. Test on a mid-range Android device, not only on a desktop.
- Smooth scrolling libraries change how the page feels; use them for showcase sites, not for dashboards or forms.

## Using AI well for design

- Give references: screenshots, a Figma frame, or two or three sites with a sentence on what to borrow from each. "Make it modern" produces the average of the internet.
- Ask for one section at a time and iterate with screenshots.
- Keep `DESIGN.md` current; it is how a new session keeps the same look. Community examples of design files for agents: [awesome-design-md](https://github.com/VoltAgent/awesome-design-md).
- shadcn provides an MCP server and skills so agents can install real components instead of inventing them ([shadcn changelog](https://ui.shadcn.com/docs/changelog)).

## How to verify

- [ ] Screenshots at 360 px and 1280 px match `DESIGN.md` and the reference.
- [ ] Only tokens are used; no stray colours, sizes or fonts (search the diff for hex values and pixel literals).
- [ ] Text contrast passes AA in every theme.
- [ ] With reduced motion enabled in the OS, the site is fully usable and calm.
- [ ] No layout shift when fonts load; no flash of unstyled or invisible text.
- [ ] Animations hold 60 fps on a throttled CPU and do not delay interaction.
- [ ] Every font, icon, image and animation file has a recorded license.
