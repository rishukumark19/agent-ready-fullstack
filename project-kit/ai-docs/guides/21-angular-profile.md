# 21. Angular profile

Use this guide when the frontend is Angular (stack Profile B in `04-stack-and-architecture.md`). Everything else in the kit still applies; this guide replaces the React and Next.js specifics.

Angular moves quickly and most AI training data describes old Angular: NgModules, `*ngIf`, constructor injection, `@Input()` decorators, zone.js. Agents will write that style unless told otherwise.

## Current state (verified 22 December 2026)

- Angular 22 was released on 3 June 2026 ([Angular releases](https://angular.dev/reference/releases)); `@angular/core` on npm is 22.3.
- Zoneless change detection is the default from v21; nothing needs enabling ([Angular zoneless guide](https://angular.dev/guide/zoneless)).
- Signal Forms, asynchronous signals and Angular Aria are stable in v22 ([Angular v22](https://angular.dev/events/v22)).
- Angular publishes instruction files for AI tools (a `best-practices.md` and rule files for common editors) plus `llms.txt` resources ([Angular AI guide](https://angular.dev/ai/develop-with-ai)).
- The Angular CLI includes an MCP server, started with `npx @angular/cli mcp`, with tools such as `get_best_practices`, `search_documentation` and `list_projects`; it is marked experimental ([Angular MCP docs](https://angular.dev/ai/mcp)).

## Rules for the AI

1. Check the installed Angular version in `package.json` and write code for that version. When unsure of an API, look it up on angular.dev or through the Angular MCP server; do not answer from memory.
2. Download Angular's official `best-practices.md` from the [Angular AI guide](https://angular.dev/ai/develop-with-ai) into `ai-docs/project/` and follow it. Where it conflicts with this kit on Angular style, the official file wins; on security and process, this kit wins.
3. Modern Angular only:
   - Standalone components, directives and pipes. No NgModules for new code.
   - Signals for state: `signal()`, `computed()`, `linkedSignal()`; `input()`, `output()` and `model()` functions instead of decorators.
   - Built-in control flow `@if`, `@for` (with `track`), `@switch`. No `*ngIf`, `*ngFor`, `*ngSwitch`.
   - `inject()` for dependency injection.
   - `ChangeDetectionStrategy.OnPush` on every component.
   - Class and style bindings instead of `ngClass` and `ngStyle`.
   - `host` metadata instead of `@HostBinding` and `@HostListener`.
   - `NgOptimizedImage` for static images.
   - Lazy-load feature routes; use `@defer` for heavy, below-the-fold UI.
4. Zoneless means the view updates only when Angular is told something changed. Keep state in signals; do not mutate objects in place; use the `async` pipe or `toSignal()` for observables. Code that relied on zone.js to notice a `setTimeout` or a third-party callback will silently not update.
5. No logic in templates beyond simple expressions. No function calls in templates that do real work; use `computed()`.
6. No manual `subscribe()` without cleanup. Prefer signals, `toSignal()`, the `async` pipe, or `takeUntilDestroyed()`.
7. Everything in `environment*.ts` and anywhere in the bundle is public. No secrets in an Angular app, ever.
8. Route guards and hidden UI are user experience, not security.

## Architecture with Supabase

```
src/app/
  core/               singletons: supabase client service, auth service, interceptors, guards
  shared/             reusable UI components, pipes, directives
  features/
    bookings/
      bookings.routes.ts
      data/           services that talk to Supabase; types
      ui/             presentational components
      pages/          routed components
  app.routes.ts
  app.config.ts
supabase/
  migrations/
  functions/          Edge Functions for anything that needs a secret
```

- One Supabase client, created in a root service with the project URL and the publishable key. The publishable key is designed to be public; access is governed by RLS ([Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)).
- Because the browser talks to the database API directly, RLS is the authorization layer. Policies, column privileges and constraints must be complete and tested (`06-database.md`, `07-auth-and-authorization.md`). Assume every user can open dev tools and send any query the publishable key allows.
- Anything that needs a secret or must not be tampered with runs on a server: creating payment orders, verifying payments, webhooks, sending email, admin operations, calling AI APIs. Use Supabase Edge Functions or a small API, with the same five steps as `08-backend-and-api.md`.
- Multi-step writes that must be atomic go into a Postgres function called through `rpc`, not several client calls.
- Generate database types with the Supabase CLI and use them in services.
- Validate forms with Signal Forms or Reactive Forms for experience; the database constraints and policies are the real validation. Share Zod schemas with Edge Functions where both sides are TypeScript.

Auth in a client-rendered Angular app:

- The Supabase client keeps the session in browser storage and refreshes it. That makes XSS the main threat, so keep a strict Content Security Policy and never bypass Angular's sanitization.
- An auth service exposes the session as a signal; a functional guard redirects signed-out users; an initial "session loading" state prevents a flash of the wrong screen.
- With SSR, the server needs the session too, which means cookie-based storage through `@supabase/ssr` and extra care. If pages behind login do not need SEO, render them on the client (`RenderMode.Client`) and keep SSR for public pages.

## Rendering

From the [Angular SSR guide](https://angular.dev/guide/ssr):

- Create with `ng new --ssr`, or add to an existing project with `ng add @angular/ssr`.
- Choose per route: `RenderMode.Prerender` (static HTML at build time), `RenderMode.Server` (rendered per request), `RenderMode.Client` (browser only).
- During SSR, `HttpClient` requests are cached and transferred to the browser so they are not repeated.

Guidance:

- Public, SEO-relevant pages (home, services, listings, blog): prerender when content is known at build time, server-render when it changes often.
- Dashboards and anything behind login: client rendering is fine.
- SSR code runs without `window`, `document` or `localStorage`. Guard browser-only code with `afterNextRender()` or platform checks.
- A purely client-rendered Angular app is a poor choice for a marketing site that depends on search traffic. For content-heavy public sites consider prerendering every page, or [Analog](https://github.com/analogjs/analog), the Angular meta-framework.

## Security

From the [Angular security guide](https://angular.dev/best-practices/security):

- Angular treats values as untrusted by default: interpolation is escaped and `[innerHTML]` is sanitized.
- Avoid the `bypassSecurityTrust*` methods of `DomSanitizer`. Marking attacker-controlled content as trusted creates an XSS hole.
- Never build templates by concatenating user input.
- Use the default ahead-of-time compiler for production builds.
- `HttpClient` supports XSRF protection: it reads an `XSRF-TOKEN` cookie and sends an `X-XSRF-TOKEN` header on mutating same-origin requests; the backend must set the cookie and verify the header.
- Set a Content Security Policy, and consider Trusted Types enforcement.
- Keep Angular updated; releases include security fixes.

## UI, styling and animation

| Need | Options |
| --- | --- |
| Component library | [Angular Material and CDK](https://github.com/angular/components); [PrimeNG](https://github.com/primefaces/primeng); [spartan](https://github.com/spartan-ng/spartan), a shadcn-style kit for Angular |
| Accessible headless primitives | Angular CDK and Angular Aria |
| Styling | SCSS with design tokens as CSS variables, or Tailwind CSS. Pick one approach per project |
| State beyond signals | Signals and services first; [NgRx](https://github.com/ngrx/platform) SignalStore when shared state becomes complex |
| i18n | Angular's built-in i18n, or [Transloco](https://github.com/jsverse/transloco) for runtime switching |
| Animation | CSS transitions and keyframes with Angular's `animate.enter` and `animate.leave` for enter and leave effects; GSAP for complex timelines; the View Transitions API through the router's `withViewTransitions()` |

Notes:

- The legacy `@angular/animations` package is deprecated in recent versions in favour of native CSS animations; confirm on angular.dev for the installed version before choosing.
- Initialise animation libraries that touch the DOM inside `afterNextRender()` and clean them up on destroy.
- SCSS architecture: tokens, base, layout and utilities in global partials; component styles stay with the component and consume tokens. No deep `::ng-deep` overrides of library internals; use the library's theming API.

## Tooling

- Scaffold and generate with the Angular CLI (`ng new`, `ng generate`, `ng add`) so files follow current conventions.
- Upgrade with `ng update`, one major version at a time, following the update guide on angular.dev.
- Keep the bundle budgets in `angular.json` and treat a budget error as a failing check.
- Linting with `angular-eslint`, including the template accessibility rules.
- Tests with the runner the CLI configures for the project's version, plus Playwright for end-to-end (`15-testing.md`).
- Standard scripts in `package.json` use the same names as `05-project-setup.md`: `dev`, `build`, `typecheck`, `lint`, `test`, `test:e2e`, `check`.

## Deployment

- A client-rendered or fully prerendered build is static files: any static host or CDN works. Configure the host to serve `index.html` for unknown paths so deep links and refreshes work, and make sure real missing pages still show a 404 view.
- SSR needs a Node-compatible server or a platform adapter. Check the host's Angular SSR support before choosing it.
- Environment values are baked in at build time. Use build configurations per environment and remember they are public.
- Set security headers at the host or CDN, since there is no framework config file for them in a static deployment (`09-security.md`).
- Cache hashed assets for a long time; do not cache `index.html`.

## Resources

- [angular/angular](https://github.com/angular/angular) and [angular.dev](https://angular.dev/) for the source of truth.
- [awesome-angular](https://github.com/PatrickJS/awesome-angular) for libraries and learning material.
- More in `24-resource-library.md`.

## How to verify

- [ ] `ng build` passes with budgets; no NgModules, `*ngIf` or decorator inputs in new code.
- [ ] No secret in the built output (search the `dist` folder for key prefixes).
- [ ] With dev tools, a signed-in user cannot read or change another user's rows through the Supabase API.
- [ ] Deep links and refresh work on the deployed site.
- [ ] Public pages contain their content in the HTML source when SSR or prerendering is used.
- [ ] The app behaves correctly without zone.js: UI updates after async work everywhere.
