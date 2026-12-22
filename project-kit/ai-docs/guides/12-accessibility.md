# 12. Accessibility

Accessibility means people can use the site with a keyboard, a screen reader, zoom, low vision, a tremor, a slow phone in sunlight. It is also a legal requirement in many markets and a strong signal of overall quality.

Target: WCAG 2.2 level AA, the current published version of the W3C guidelines ([W3C](https://www.w3.org/WAI/standards-guidelines/wcag/)).

## Rules for the AI

1. Use the correct HTML element first. A `<button>` for actions, an `<a href>` for navigation, `<label>` for inputs, headings in order, lists as lists, tables for tabular data. Never a clickable `<div>`.
2. Everything that works with a mouse works with a keyboard, in a logical order, with a visible focus indicator. Never remove outlines without a replacement.
3. Use tested primitives for complex widgets (dialog, menu, combobox, tabs). Do not hand-roll them.
4. ARIA is a last resort. No ARIA is better than wrong ARIA.
5. Never convey information by colour alone.
6. Automated checks are necessary and not sufficient; also do the manual keyboard pass below.

## Requirements

### Structure

- One `<h1>` per page; heading levels do not skip.
- Landmarks: `<header>`, `<nav>`, `<main>`, `<footer>`. A "Skip to content" link as the first focusable element.
- `lang` attribute on `<html>`; a unique, descriptive `<title>` per page.
- After client-side navigation, move focus to the new page's heading or main region and update the title.

### Keyboard and focus

- All controls reachable with Tab, operable with Enter or Space, dismissible with Escape where relevant.
- Focus order follows the visual order. No positive `tabindex`.
- Modals trap focus while open, close on Escape and return focus to the trigger.
- Focus is never hidden behind sticky headers or overlays.
- Pointer targets at least 24 by 24 CSS pixels ([W3C target size](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)).
- Anything done by dragging has a non-drag alternative.

### Text and colour

- Contrast: at least 4.5:1 for text, 3:1 for large text ([W3C contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)), and 3:1 for interface components and focus indicators.
- Text can be zoomed to 200% without loss of content; the layout reflows at 320 px width without horizontal scrolling.
- Sizes in `rem`, not fixed pixels, so user font settings are respected.
- Links are distinguishable from surrounding text by more than colour.

### Images and media

- Informative images have `alt` text describing their purpose; decorative images have `alt=""`.
- Icon-only buttons have an accessible name (`aria-label` or visually hidden text).
- Video has captions; audio has a transcript.
- No autoplaying sound. Motion respects `prefers-reduced-motion` (`11-design-ui-fonts-animation.md`).

### Forms

- Every field has a programmatically associated label. Placeholders are not labels.
- Required fields and formats are stated in text.
- Errors are described in words next to the field, associated with `aria-describedby`, and announced; focus moves to the first error.
- Use `autocomplete` attributes for personal data fields.
- Do not block paste in password or OTP fields.
- Timeouts warn the user and can be extended.

### Dynamic content

- Status messages (saved, error, loading) are announced through a live region (`role="status"` or `aria-live`).
- Loading states are communicated to assistive technology, not only shown as a spinner.
- Toasts do not disappear before they can be read, and are not the only place an error appears.

## Testing

Automated (catches only the mechanical part of the problems; the rest needs a person):

- [axe-core](https://github.com/dequelabs/axe-core) through `@axe-core/playwright` in end-to-end tests, on every key page and state.
- ESLint accessibility rules (`eslint-plugin-jsx-a11y`, or Angular ESLint template accessibility rules).
- [Lighthouse](https://github.com/GoogleChrome/lighthouse) accessibility audit, and [pa11y](https://github.com/pa11y/pa11y) for CI.

Manual, ten minutes per key journey:

1. Put the mouse away. Complete the journey with Tab, Shift+Tab, Enter, Space, Escape and arrow keys.
2. At every step you can see where focus is.
3. Zoom the browser to 200%. Nothing overlaps or disappears.
4. Turn on a screen reader (NVDA on Windows is free; VoiceOver on Mac and iPhone; TalkBack on Android) and listen to the page: headings, labels, button names and errors make sense.
5. Turn on reduced motion in the operating system and repeat.
6. View in greyscale or with a colour-blindness simulator in browser dev tools.

Reference checklist: [The A11Y Project](https://github.com/a11yproject/a11yproject.com).

## How to verify

- [ ] axe reports no violations on key pages and states.
- [ ] The main journeys complete with keyboard only.
- [ ] Focus is always visible and never trapped except inside open modals.
- [ ] All images, icons and form fields have correct names.
- [ ] Contrast passes in every theme.
