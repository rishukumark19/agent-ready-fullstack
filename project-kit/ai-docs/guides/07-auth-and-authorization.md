# 07. Auth and authorization

Two different questions:

- Authentication: who are you? (sign-up, sign-in, sessions)
- Authorization: are you allowed to do this, to this specific record? (roles, ownership, policies)

Broken access control is the number one risk in the [OWASP Top 10:2025](https://owasp.org/Top10/2025/). AI-generated apps usually get authentication roughly right, because a library does it, and authorization wrong, because nobody wrote it down. The permission matrix in `SPEC.md` is the source of truth.

## Rules for the AI

1. Never build authentication from scratch: no custom password hashing, token signing, session storage or reset flow. Use the platform's auth (Supabase Auth) or a maintained library. The Next.js docs recommend an auth library for the same reason ([Next.js authentication guide](https://nextjs.org/docs/app/guides/authentication)).
2. Identity is read from the verified session on the server, every time. Never from a request body, query string, header set by the client, or local storage.
3. Check authorization at the data, in every server entry point, for the specific resource. A check in the page, layout, proxy or route guard does not protect the action behind it.
4. Deny by default. A new route, table or action is private until the spec says otherwise.
5. Roles and permissions live where the user cannot edit them.
6. Implement every row of the permission matrix as a policy or server check, and as a test.
7. Any change to auth flow, roles or policies needs owner approval first.

## Supabase Auth with Next.js

From the [Supabase server-side auth guide](https://supabase.com/docs/guides/auth/server-side/creating-a-client):

- Use `@supabase/ssr`. It stores the session in cookies so the server can read it.
- Create two clients: a browser client for Client Components and a server client for Server Components, Server Actions and Route Handlers.
- Server Components cannot write cookies, so a Proxy (`proxy.ts` on Next.js 16, `middleware.ts` on 15 and earlier) refreshes expired tokens.
- On the server, do not trust `supabase.auth.getSession()` for identity: it reads the cookie without revalidating it. Use `getClaims()`, which verifies the token signature. `getUser()` asks the Auth server for the latest user record when you need it.
- Use the publishable key (`sb_publishable_...`) in both clients. The secret key is for rare admin tasks in server-only code ([Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)).

One helper that every server entry point calls:

```ts
// src/lib/auth.ts
import "server-only";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export async function requireUser() {
  const supabase = await createClient();
  const { data, error } = await supabase.auth.getClaims();
  if (error || !data?.claims) redirect("/sign-in");
  return { supabase, userId: data.claims.sub };
}
```

Treat this as the pattern; copy the exact client setup from the current Supabase guide for your Next.js version.

The Proxy is a convenience (refresh tokens, redirect signed-out users early), not the security boundary. Next.js says Proxy should not be the only defence and that checks belong as close to the data as possible ([Next.js authentication guide](https://nextjs.org/docs/app/guides/authentication)). This is not theoretical: CVE-2025-29927 let attackers skip Next.js middleware entirely, bypassing any authorization done only there ([NVD](https://nvd.nist.gov/vuln/detail/cve-2025-29927)).

## Three layers of authorization

| Layer | Purpose | Trust level |
| --- | --- | --- |
| UI (hide buttons, route guards, redirects) | Good experience | None. Anyone can call your API directly |
| Server entry point (`requireUser`, role and ownership checks) | Business rules, clear errors | Required |
| Database (RLS, constraints, column privileges) | Last line of defence, holds even if server code has a bug | Required for client-reachable tables |

## Where roles live

| Option | Use | Warning |
| --- | --- | --- |
| A `user_roles` or `memberships` table, checked by a `private` helper function | Default. See `06-database.md` | Clients must not be able to write it |
| `app_metadata` on the auth user | Simple global roles, set only from the server with the secret key | Changes appear after the token refreshes |
| `user_metadata` | Display preferences only | Never for authorization: users can edit it ([Supabase RLS guide](https://supabase.com/docs/guides/database/postgres/row-level-security)) |

Multi-tenant apps (organisations, teams): every tenant-owned table has an `org_id`, a `memberships` table links users to orgs with a role, and every policy checks membership. Never take `org_id` from the client without checking the user belongs to it.

## The IDOR check

Insecure direct object reference is the most common AI-code flaw: `GET /api/invoices/123` returns the invoice to any signed-in user. For every read, update and delete that takes an id, the query must also require ownership or membership:

```ts
// Wrong: any signed-in user can read any invoice.
.from("invoices").select("*").eq("id", id)

// Right with RLS: the policy filters; a foreign id returns no row -> 404.
// Right without RLS (ORM as privileged role): add the owner filter yourself.
.where(and(eq(invoices.id, id), eq(invoices.userId, userId)))
```

Return 404, not 403, for resources the user should not know exist.

## Account flows to implement and test

| Flow | Requirements |
| --- | --- |
| Sign up | Email verification before access to anything sensitive; CAPTCHA or rate limit against bots; same response whether or not the email exists |
| Sign in | Generic error ("Invalid email or password"); rate limited; no user enumeration |
| Password reset | Single-use, short-lived token sent to the address on file; same response for unknown emails; all sessions invalidated after change |
| Email change | Confirm the new address before switching |
| OAuth (Google and others) | Exact redirect URLs allowlisted in the provider and in Supabase; separate OAuth apps for development and production |
| Redirect after login (`?next=`) | Accept only relative paths on your own site. An unchecked redirect is an open-redirect vulnerability |
| Sign out | Invalidates the session on the server, not just the cookie in the browser ([OWASP session management](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html)) |
| Delete account | Removes or anonymizes personal data; documented in the privacy policy |
| Admin access | Role checked on the server and in policies; multi-factor authentication for admin accounts; admin actions written to an audit log |

## Sessions and cookies

- Session cookies: `HttpOnly`, `Secure`, `SameSite=Lax` or `Strict`. Never store session tokens in `localStorage` in an app with SSR ([OWASP session management](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html)).
- The session identifier changes on sign-in and on privilege change; sessions expire on the server ([OWASP session management](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html)).
- If you ever must store passwords yourself (you should not), OWASP's current recommendation is Argon2id with at least 19 MiB memory, 2 iterations, parallelism 1 ([OWASP password storage](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html)).

## Production settings for Supabase Auth

From the [Supabase production checklist](https://supabase.com/docs/guides/deployment/going-into-prod.md):

- Configure custom SMTP. The built-in email service is limited to 2 auth emails per hour, which breaks real sign-ups.
- Turn on CAPTCHA for sign-up, sign-in and password reset.
- Review the auth rate limits and OTP settings.

Also, as general practice:

- Set the Site URL and redirect allowlist to the production domain only; remove localhost from the production project.
- Enable multi-factor authentication on the dashboard accounts of everyone with access to the project, and remove people who no longer need access.

## Angular note

Route guards (`canActivate`) and hidden menu items are UX. In an Angular app talking to Supabase from the browser, RLS is the authorization layer, so policies must be complete and tested. Anything needing the secret key runs in an Edge Function or API. See `21-angular-profile.md`.

## How to verify

Write these as automated tests and run them before every release:

- [ ] Signed out: every protected page redirects; every protected action and API returns 401 or redirects; no private data in the response.
- [ ] User A cannot read, change or delete user B's data by changing an id in the URL, body or query.
- [ ] A normal user cannot perform staff or admin actions by calling the action directly.
- [ ] A user cannot change their own role, another row's owner, a price or a status they do not control.
- [ ] Expired or tampered sessions are rejected.
- [ ] Sign-up, sign-in and reset reveal nothing about whether an email is registered.
