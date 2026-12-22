# 08. Backend and API

"Backend" means every piece of code that runs on a server you control: route handlers, server actions, RPC functions, webhooks, scheduled jobs and edge functions. Each one is a door into the system. The owner cannot review this code as confidently as frontend code, so it must follow one predictable shape.

## Rules for the AI

1. Every server entry point follows the same five steps, in order: authenticate, validate, authorize, act, respond with the minimum.
2. Treat every input as hostile: body, query, params, headers, cookies, form data, uploaded files, webhook payloads and responses from third-party APIs. Parse with a schema; reject what does not match.
3. Server Actions are public HTTP endpoints. Next.js says to treat them as reachable by direct POST and to check authentication and authorization inside each one, because a page-level check does not cover them ([Next.js data security guide](https://nextjs.org/docs/app/guides/data-security)).
4. Never return database rows or third-party responses directly. Map to an explicit shape with only the fields the screen needs.
5. Never leak internals: no stack traces, SQL errors, file paths or provider messages in responses. Log the detail on the server; return a safe message and a stable error code.
6. Every external call has a timeout and a handled failure path.
7. Keep handlers thin. Business rules live in feature modules that can be tested without HTTP.
8. Anything that changes money, permissions or data ownership needs an idempotency plan and an audit trail.

## The five steps

```ts
// src/features/bookings/actions.ts
"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { requireUser } from "@/lib/auth";
import { logger } from "@/lib/logger";

const CreateBookingInput = z.object({
  resourceId: z.uuid(),
  startsAt: z.iso.datetime(),
  endsAt: z.iso.datetime(),
  note: z.string().trim().max(2000).optional(),
});

export type ActionResult<T> =
  | { ok: true; data: T }
  | { ok: false; code: string; message: string; fieldErrors?: Record<string, string[]> };

export async function createBooking(input: unknown): Promise<ActionResult<{ id: string }>> {
  // 1. Authenticate: identity comes from the verified session.
  const { supabase, userId } = await requireUser();

  // 2. Validate: never trust the shape or the values.
  const parsed = CreateBookingInput.safeParse(input);
  if (!parsed.success) {
    return {
      ok: false,
      code: "invalid_input",
      message: "Please check the form.",
      fieldErrors: z.flattenError(parsed.error).fieldErrors,
    };
  }

  // 3. Authorize: RLS limits rows to this user; add explicit business checks here.
  // 4. Act: owner comes from the session, never from the input.
  const { data, error } = await supabase
    .from("bookings")
    .insert({
      user_id: userId,
      resource_id: parsed.data.resourceId,
      starts_at: parsed.data.startsAt,
      ends_at: parsed.data.endsAt,
      note: parsed.data.note ?? null,
    })
    .select("id")
    .single();

  if (error) {
    // 23P01 = exclusion constraint violated: the slot is already taken.
    if (error.code === "23P01") {
      return { ok: false, code: "slot_taken", message: "That time is no longer available." };
    }
    logger.error({ err: error, userId }, "createBooking failed");
    return { ok: false, code: "internal", message: "Something went wrong. Please try again." };
  }

  // 5. Respond with the minimum.
  revalidatePath("/bookings");
  return { ok: true, data: { id: data.id } };
}
```

This is a pattern. Check the Zod and Supabase docs for the installed versions before copying API names.

Points to notice:

- `input: unknown`. The TypeScript type of an argument is a wish, not a guarantee, because the caller is the internet.
- Price, status, role and owner are never accepted from the client. The server looks them up.
- The double-booking rule is enforced by the database constraint (see `06-database.md`); the action only translates the error.
- Expected failures are returned as values. Unexpected ones are logged and turned into a generic message.

## Reads: a data access layer

Next.js recommends a server-only Data Access Layer that does the authorization check and returns minimal data transfer objects ([Next.js data security guide](https://nextjs.org/docs/app/guides/data-security)).

```ts
// src/features/bookings/queries.ts
import "server-only";
import { requireUser } from "@/lib/auth";

export type BookingListItem = { id: string; startsAt: string; status: string };

export async function listMyBookings(): Promise<BookingListItem[]> {
  const { supabase } = await requireUser();
  const { data, error } = await supabase
    .from("bookings")
    .select("id, starts_at, status")
    .order("starts_at", { ascending: false })
    .limit(50);
  if (error) throw new Error("Could not load bookings");
  return data.map((row) => ({ id: row.id, startsAt: row.starts_at, status: row.status }));
}
```

`import "server-only"` makes the build fail if this module is ever imported into client code ([Next.js data security guide](https://nextjs.org/docs/app/guides/data-security)).

## Next.js 16 specifics that agents get wrong

From the [Next.js 16 upgrade guide](https://nextjs.org/docs/app/guides/upgrading/version-16):

- `cookies()`, `headers()`, `draftMode()`, `params` and `searchParams` must be awaited. Synchronous access was removed.
- `proxy.ts` replaces `middleware.ts`.
- Caching with the `"use cache"` directive (Cache Components) is opt-in ([Next.js 16 blog](https://nextjs.org/blog/next-16)). Never cache per-user or permission-dependent data in a shared cache. When unsure, do not cache.

## API design

Use route handlers (or a separate API) when something outside your own UI calls you: webhooks, mobile apps, third parties, cron.

| Topic | Convention |
| --- | --- |
| URLs | Nouns, plural, lowercase: `/api/bookings`, `/api/bookings/{id}` |
| Methods | `GET` reads and never changes state; `POST` creates; `PATCH` partial update; `DELETE` removes |
| Success codes | 200 OK, 201 Created, 204 No Content |
| Client error codes | 400 invalid input, 401 not signed in, 403 not allowed, 404 not found, 409 conflict, 422 failed validation, 429 too many requests |
| Server error | 500 with a generic body and a request id; details in logs only |
| Error body | One shape everywhere: `{ "error": { "code": "slot_taken", "message": "..." } }` |
| Lists | Always paginated with an enforced maximum page size; cursor pagination for large or changing sets |
| Versioning | Only for public APIs. Then prefix with `/v1` and follow [SemVer](https://semver.org/) thinking: breaking change means new version |
| Dates | ISO 8601 in UTC |
| Ids | Opaque strings (uuid). Do not expose sequential ids for private resources |

## Idempotency

Networks retry. Users double-click. Webhook providers deliver the same event more than once.

- Every operation that must happen once (create order, charge, send email, grant credits) needs a key that makes a repeat harmless.
- Store the key with a `unique` constraint; on conflict, return the original result instead of repeating the work.
- For webhooks, the key is the provider's event id (see `19-payments-email-files-jobs.md`).
- Disable the submit button while pending, but never rely on that alone.

## Rate limiting and abuse

Any endpoint that is public, costs money or sends messages needs a limit: sign-in, sign-up, password reset, contact forms, OTP, search, file upload, AI calls.

- Limit per user id when signed in, per IP otherwise, and add a global cap for expensive operations.
- Serverless functions do not share memory, so an in-memory counter does not work. Use a shared store such as [Upstash Ratelimit](https://github.com/upstash/ratelimit-js), a platform firewall, or a tool like [Arcjet](https://github.com/arcjet/arcjet-js).
- Add CAPTCHA to public forms that trigger email.
- Set maximum sizes for request bodies, arrays, strings and uploads in the schema.
- Put spend limits and alerts on every paid API. An unprotected AI or SMS endpoint is a blank cheque.

## Calling other services

- Timeout on every call (`AbortSignal.timeout(ms)` with `fetch`). The default is to wait forever.
- Retry only idempotent operations, a small number of times, with backoff.
- Validate the response with a schema. Third-party data is also untrusted input.
- If the server fetches a URL supplied by a user (link previews, image import, webhooks to customer URLs), that is server-side request forgery risk: allowlist hosts and block private and metadata IP ranges.
- Slow or failure-prone work goes to a background job so the user's request returns quickly.
- Secrets for these services are read from validated env on the server only.

## Errors and logging

- One error-handling path. Do not sprinkle `try/catch` that swallows errors; catch where you can do something useful.
- Log structured JSON with a request id, user id, action name and outcome ([pino](https://github.com/pinojs/pino) or the platform logger).
- Never log passwords, tokens, API keys, session cookies, full card numbers or whole request bodies. AI models are especially weak here: Veracode measured about an 88% failure rate on log injection in AI-generated code ([Veracode report](https://www.veracode.com/wp-content/uploads/2025_GenAI_Code_Security_Report_Final.pdf)).
- Record security-relevant events: sign-ins, failed sign-ins, permission denials, role changes, payment state changes, admin actions.
- Report unexpected errors to an error tracker (see `18-monitoring-and-maintenance.md`).

## CORS

- Same-origin apps (frontend and API on one domain) need no CORS configuration. Do not add any.
- If a different origin must call the API, allow that exact origin. Never `*` together with credentials, and never reflect the request's `Origin` header back unchecked.

## How to verify

- [ ] Each entry point has tests for: success, invalid input, signed out, signed in as the wrong user.
- [ ] Calling an action or endpoint directly (curl or a script) without the UI is rejected correctly.
- [ ] Sending extra fields (`role`, `user_id`, `price`) has no effect.
- [ ] Repeating the same request does not duplicate the effect.
- [ ] Error responses contain no stack trace, SQL or secret.
- [ ] Rate limits trigger and return 429.
