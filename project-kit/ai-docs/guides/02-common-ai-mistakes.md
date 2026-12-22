# 02. Common AI mistakes

A catalogue of the ways AI-written full-stack code goes wrong, how to spot each one, and the fix. The agent uses this as a self-check before reporting done. The owner uses it as a review lens.

Why this list is weighted toward security: the 2025 OWASP Top 10 puts Broken Access Control first, Security Misconfiguration second and Software Supply Chain Failures third ([OWASP Top 10:2025](https://owasp.org/Top10/2025/)). Those are exactly the areas where generated code is weakest.

## A. Security

| # | Mistake | How to spot it | Fix |
| --- | --- | --- | --- |
| A1 | Permission check only in the UI (hidden button, route guard, `if (isAdmin)` in a component) | Call the endpoint directly with curl or the browser console as a normal user | Check on the server or in the database for every request |
| A2 | Authenticated but not authorized: any signed-in user can read or change any record by changing an id | Sign in as user B, request user A's record id | Filter by owner from the session; RLS policy per operation |
| A3 | Secret in client bundle via `NEXT_PUBLIC_`, `VITE_`, Angular `environment.ts`, or hardcoded | Search the built JS for `sk_`, `secret`, `service_role`, `sb_secret_`, `key_secret` | Move the call to the server; rotate the leaked key |
| A4 | RLS not enabled, or enabled with `using (true)` | Database advisor; query as the anonymous role | Enable RLS; write real policies; test with two users |
| A5 | One broad policy "for all" or no `to` role, so it applies to anonymous users | Read the policy SQL | Separate select, insert, update, delete policies with `to authenticated` |
| A6 | Roles stored in user-editable metadata | Search for `user_metadata` or `raw_user_meta_data` in authorization logic | Store roles in a table users cannot write, or in app metadata set by the server |
| A7 | Trusting client-sent `userId`, `role`, `price`, `amount`, `isPaid` | Read the request schema: are these fields accepted? | Derive from session and database on the server |
| A8 | Server action or route handler without its own auth check ("the page is protected") | Open each action; look for the auth call inside it | Authenticate and authorize inside every action |
| A9 | Auth only in middleware or proxy | Remove the middleware mentally: is data still protected? | Check again next to the data access |
| A10 | Missing input validation, or validation only in the form | Send malformed JSON, huge strings, wrong types directly | Schema validation on the server for every input |
| A11 | Webhook without signature verification, or verified against parsed JSON | Read the handler: is the raw body used? | Verify the signature on the raw body, then parse |
| A12 | No rate limit on login, sign-up, password reset, OTP, contact form, AI or email endpoints | Send 50 requests in a loop | Rate limit by IP and by account; add CAPTCHA to public forms |
| A13 | Verbose errors returned to the client (stack traces, SQL, internal ids) | Trigger an error and read the response | Log details on the server; return a generic message and an error id |
| A14 | Rendering user content as HTML | Search for `dangerouslySetInnerHTML`, `innerHTML`, `bypassSecurityTrust`, `v-html` | Render as text, or sanitize with a maintained sanitizer |
| A15 | CORS set to `*`, or reflecting any origin with credentials | Read the CORS config | Allowlist exact origins |
| A16 | Uploads accepted without type, size or ownership checks, stored in a public bucket | Upload a 1 GB file or an `.html` file | Allowlist types, limit size, private bucket, random names, signed URLs |
| A17 | Open redirect: `?next=` or `?redirect=` used without checks | Try `?next=https://evil.example` | Allow only relative paths or an allowlist |
| A18 | Password or token handling written by hand | Search for `bcrypt`, `jwt.sign`, custom session code | Use the auth provider or library |
| A19 | Secrets or personal data written to logs | Read log statements near auth and payments | Log ids and event names, not payloads |
| A20 | Security headers missing | Check response headers in the browser network tab | Add the baseline headers in `09-security.md` |

## B. Data and backend

| # | Mistake | How to spot it | Fix |
| --- | --- | --- | --- |
| B1 | Schema changed in the dashboard, not in a migration | Compare the database with the migrations folder | Generate a migration from the diff; commit it |
| B2 | No constraints: missing `not null`, unique, foreign keys, checks | Read the table definitions | Enforce rules in the database, not only in code |
| B3 | Missing indexes on foreign keys and filter columns | Slow queries; query plan shows sequential scans | Add indexes; PostgreSQL does not create them for foreign keys automatically |
| B4 | N+1 queries (a query inside a loop) | Count queries per request in logs | Join, batch or use `in` |
| B5 | No pagination; `select *` on a growing table | Seed 10,000 rows and load the page | Paginate with a limit; select needed columns |
| B6 | Race conditions: check then write in two steps | Double-click submit; run two requests at once | Unique constraints, transactions, atomic updates, idempotency keys |
| B7 | Money as floating point | Search for `parseFloat` or `number` near prices | Integer minor units (paise, cents) or `numeric` |
| B8 | Time stored without zone, or formatted on the server in server time | Check column types and date formatting | `timestamptz` in UTC; format in the user's zone at the edge |
| B9 | Multi-step write without a transaction | Kill the request halfway: is data half-written? | Wrap in a transaction or a single database function |
| B10 | Destructive migration on a live table | Read the migration for `drop`, type changes, `not null` without default | Expand, migrate data, then contract in separate deploys |
| B11 | External calls without timeout or retry, inside the request path | Make the third party slow | Timeouts, retries with backoff, move to a background job |
| B12 | Email, payment or webhook side effects not idempotent | Deliver the same webhook twice | Store processed event ids; unique constraint |

## C. Code quality

| # | Mistake | How to spot it | Fix |
| --- | --- | --- | --- |
| C1 | Invented API, option or package | Typecheck fails, or it "works" only because of `any` | Read current docs; confirm the package on the registry |
| C2 | Outdated patterns from training data (old router, old config format, deprecated helpers) | Compare with the framework's current upgrade guide | Follow the docs for the installed version |
| C3 | `any`, `as` casts, `@ts-ignore`, `!` to silence errors | Search the diff | Fix the types; validate unknown data |
| C4 | Happy path only | Ask: what if this is empty, null, slow, offline, denied, duplicated? | Add the states and the tests |
| C5 | Empty `catch`, swallowed errors, `console.log` as error handling | Search for `catch` | Handle, log with context, show a useful message |
| C6 | Duplicate code: a new helper that already exists | Search the codebase before writing | Reuse; delete the duplicate |
| C7 | Over-engineering: layers, factories, config for one use | Could a junior read it in a minute? | Delete the abstraction |
| C8 | Unrequested changes: reformatting, renames, "improvements" in unrelated files | Diff is larger than the task | Revert unrelated changes |
| C9 | Tests that test nothing: assert the mock, snapshot everything, or were edited to pass | Break the feature on purpose: does a test fail? | Assert behaviour a user would notice |
| C10 | Placeholder left in: `TODO`, mock data, fake success, hardcoded ids | Search the diff | Implement or track as a task |
| C11 | Everything marked as a client component; data fetched in the browser that could be fetched on the server | Count `"use client"` at the top of pages | Keep client components small and at the leaves |
| C12 | Unused dependencies and files left behind | Run an unused-code tool such as [Knip](https://github.com/webpro-nl/knip) | Remove them |
| C13 | "Done" claimed without running anything | No command output in the report | Ask for the commands and results |

## D. Frontend and UX

| # | Mistake | How to spot it | Fix |
| --- | --- | --- | --- |
| D1 | Generic "AI look": purple gradient, centred hero, three cards, emoji icons | Compare with `DESIGN.md` | Follow the design file; use real content |
| D2 | No loading, empty or error state | Throttle the network; use an empty account | Add all three for every async view |
| D3 | Not responsive below 400 px; horizontal scroll | Test at 360 px | Fix layout; avoid fixed widths |
| D4 | Div buttons, missing labels, no focus style, keyboard traps | Tab through the page | Semantic HTML and accessible primitives |
| D5 | Layout shift from images and fonts | Lighthouse CLS | Width and height on images; font loading strategy |
| D6 | Heavy animation, no reduced-motion handling | Enable "reduce motion" in the OS | Respect `prefers-reduced-motion`; animate transform and opacity |
| D7 | Giant client bundle: whole icon packs, charts and editors on first load | Bundle analyser | Import per icon; lazy-load heavy parts |
| D8 | Forms without server validation errors, double submit possible | Submit twice quickly; submit invalid data with JS disabled | Disable while pending; show server errors per field |

## E. Process

| # | Mistake | Fix |
| --- | --- | --- |
| E1 | Building before the spec and data model are agreed | Follow the playbook gates |
| E2 | One giant prompt, one giant diff | Slice the work |
| E3 | Long session that has forgotten its early decisions | New session; rely on project files |
| E4 | Fixing symptoms repeatedly ("try again") | Stop, find the root cause, or revert and re-plan |
| E5 | Testing only in development | Test the production build and the preview deployment |
| E6 | First deployment on launch day | Deploy in Phase 3 |
| E7 | No staging data and no backups before launch | Phase 7 |

## Self-check before reporting done

1. Did I run typecheck, lint, tests and build, and paste the results?
2. Did I check every item in sections A and B that applies to this diff?
3. Is every new package real, needed and approved?
4. Did I verify framework APIs against current docs, not memory?
5. Is the diff limited to the task?
6. Would this still be safe if a user called my endpoints directly, skipping the UI?
