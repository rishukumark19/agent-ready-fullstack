# 10. Frontend engineering

The owner knows frontend well. This guide exists so the agent builds it the way a senior engineer would, and so the frontend fits a full-stack app where the server is the source of truth.

Visual design is in `11`, accessibility in `12`, performance in `13`. Angular specifics are in `21`.

## Rules for the AI

1. Server first. Render and fetch on the server by default; add client-side JavaScript only where there is interaction or browser-only state.
2. Every view that loads data has five states designed and implemented: loading, empty, error, success and unauthorized. A screen with only the happy path is not finished.
3. Never duplicate server state in a client store. The server (or its cache) owns it.
4. Reuse existing components and tokens. Search the codebase before creating a new component, hook, utility or colour.
5. Semantic HTML before ARIA, CSS before JavaScript, platform features before libraries.
6. No hard-coded user-facing data, mock arrays or placeholder text ("Lorem ipsum", "John Doe") in production paths.
7. Validate in the browser for experience and on the server for safety, from the same schema.
8. Build mobile first and check at 360 px, 768 px and 1280 px before reporting done.

## Server and client components (Next.js)

| Put it on the server when | Put it on the client when |
| --- | --- |
| It fetches data or reads cookies and headers | It uses state, effects, refs or event handlers |
| It touches secrets or the database | It uses browser APIs (`window`, `localStorage`, media queries) |
| It is static content or layout | It is an interactive widget (form, modal, carousel, chart) |

- Keep `"use client"` at the leaves. A client boundary at the top of a page turns the whole tree into client JavaScript.
- Pass server-fetched data down as props; pass server components into client components as `children`.
- Anything passed to a client component is visible to the user. Never pass full database rows, tokens or internal fields ([Next.js data security guide](https://nextjs.org/docs/app/guides/data-security)).
- Each route segment has `loading`, `error` and `not-found` files where it makes sense, and slow parts are wrapped in `Suspense` so the page shell appears immediately.
- Hydration mismatches come from rendering different output on server and client: dates, random values, `window` checks, locale formatting. Compute them on the server and pass them down, or render them after mount.

## State: use the smallest tool that works

| Kind of state | Where it lives |
| --- | --- |
| Data from the database | Server components, or TanStack Query for interactive client views |
| Filters, tabs, pagination, search, selected item | The URL (search params), so it survives refresh and can be shared |
| Form input | The form library or native form state |
| Open/closed, hover, local toggles | Component state |
| Theme, small cross-page UI preferences | Context or a small store such as Zustand |
| Signed-in user | The session, read on the server and passed down |

Avoid `useEffect` for fetching or for deriving values from props. Derive during render; fetch on the server or with a query library. Most AI-written `useEffect` blocks are unnecessary and several are bugs (missing cleanup, race conditions, infinite loops).

## Data fetching and mutations

- Reads: server components calling the feature's `queries.ts`. For client interactivity (infinite scroll, polling, optimistic lists) use [TanStack Query](https://github.com/TanStack/query).
- Writes: server actions or route handlers returning a typed result (`08-backend-and-api.md`).
- After a write, revalidate or invalidate the affected data so the screen is never stale.
- Disable the trigger and show progress while a write is pending. Show the server's error message on failure and keep the user's input.
- Optimistic updates only where failure is rare and rollback is implemented.
- Handle the slow network: every request can take ten seconds or fail. Test with throttling.

## Forms

- One schema (Zod) shared by client and server. Types are inferred from it, not written twice.
- [React Hook Form](https://github.com/react-hook-form/react-hook-form) with the Zod resolver for complex forms; a native `<form>` with a server action for simple ones. Angular: Signal Forms or Reactive Forms.
- Every input has a visible `<label>`, the right `type`, `name` and `autocomplete`, and `inputmode` for numeric fields on mobile.
- Errors appear next to the field, in words, linked with `aria-describedby`, and the first invalid field receives focus on submit.
- Server-side field errors are mapped back to fields. A generic toast is not enough.
- Prevent double submission. Preserve input on error. Warn before discarding unsaved changes on long forms.
- Never put secrets or trusted values in hidden inputs.

## Components

- Small, single-purpose, typed props. No component over roughly 200 lines without a reason.
- Composition over configuration: prefer `children` and slots to a growing list of boolean props.
- Shared primitives live in `components/ui` (shadcn/ui source or the chosen kit). Feature components live in their feature folder.
- Build interactive primitives (dialog, menu, combobox, tabs, tooltip) on an accessible headless library such as [Base UI](https://github.com/mui/base-ui), [Radix](https://github.com/radix-ui/primitives) or [React Aria](https://github.com/adobe/react-spectrum). Hand-written modals and dropdowns almost always break keyboard and screen-reader use.
- No inline styles and no magic numbers; use tokens (`11-design-ui-fonts-animation.md`).
- Lists render with stable keys from the data, never the array index for dynamic lists.

## Responsive layout

- Mobile first: base styles for small screens, breakpoints add complexity.
- Fluid layout with flexbox and grid, `minmax`, `clamp()` for type and spacing, container queries for components that live in different widths.
- No fixed heights on text containers. Text grows: longer translations, larger user font sizes, real content.
- Touch targets at least 24 by 24 CSS pixels, the WCAG 2.2 AA minimum ([W3C](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)); aim for about 44 on primary mobile controls.
- No horizontal scrolling at 360 px. Use `dvh` units rather than `vh` for full-height mobile sections.
- Test real content: very long names, empty lists, 1 item, 1,000 items, missing images.

## Images and media

- Use the framework image component (`next/image`, Angular `NgOptimizedImage`) so images get sizes, lazy loading and modern formats.
- Always set width and height or an aspect ratio so the layout does not shift.
- The main above-the-fold image loads eagerly with high priority; everything below loads lazily.
- Meaningful `alt` text; empty `alt=""` for decoration.
- Video: no autoplay with sound; provide a poster; lazy-load embeds.

## Error handling in the UI

- Route-level error boundaries with a retry action and a way back.
- A real 404 page and a real 500 page, on brand.
- User-facing messages say what happened and what to do next. Never show raw error text, codes without words, or `undefined`.
- Report client errors to the error tracker.
- Offline or failed-request states are visible, not silent.

## Internationalization and formatting

- Even for a single-language site: no user-facing strings concatenated from fragments; format dates, numbers and currency with `Intl` (`Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR' })`).
- Set `lang` on `<html>`.
- If a second language is likely, use a library from the start: [next-intl](https://github.com/amannn/next-intl), [i18next](https://github.com/i18next/i18next), or [Transloco](https://github.com/jsverse/transloco) for Angular.
- Store times in UTC, display in the user's zone, and say which zone when it matters (bookings).

## Code quality

- TypeScript strict; types inferred from schemas and generated database types rather than hand-written duplicates.
- No `any`, no `as` casts to silence errors, no `// @ts-ignore`.
- Remove unused code, exports and dependencies; [knip](https://github.com/webpro-nl/knip) finds them.
- Names say what things are. No `data2`, `handleClick2`, `utils.ts`.
- Reference for style questions: [clean-code-typescript](https://github.com/labs42io/clean-code-typescript) and Vercel's [web interface guidelines](https://github.com/vercel-labs/web-interface-guidelines).

## How to verify

- [ ] Each data view shows correct loading, empty, error and success states (force each one).
- [ ] Works at 360, 768 and 1280 px; no horizontal scroll; no overlapping or clipped text.
- [ ] Works with keyboard only; focus is always visible.
- [ ] Works on a throttled connection; double-click does not double-submit.
- [ ] No console errors or hydration warnings.
- [ ] No mock data, placeholder text or dead links.
