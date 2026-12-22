# Security review checklist

Run in Phase 6, before every launch, and after any change to auth, permissions, payments or data model. Run it in a fresh agent session that did not write the code, then repeat the tests marked "by hand" yourself.

Rules for the reviewing AI:

1. Verify by reading the code and by attempting the abuse against a local or preview environment. Never test against production data and never use real user accounts.
2. For each line report: pass with the evidence, fail with file and line and a fix, or not applicable with the reason.
3. Rank findings: critical (data exposure, account takeover, payment bypass, remote code execution), high, medium, low.
4. Do not fix during the review. Do not print secrets you find; report the location only.

Reference standards: [OWASP Top 10:2025](https://owasp.org/Top10/2025/), [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/), [OWASP Cheat Sheet Series](https://github.com/OWASP/CheatSheetSeries). Detail for every section is in `ai-docs/guides/09-security.md`.

## 1. Secrets

- [ ] No secret in the repository or its history (run a secret scanner over the full history).
- [ ] No secret in the client bundle: search the build output for key prefixes and the names of server variables.
- [ ] Public environment variables contain only values meant to be public.
- [ ] `.env*` files are ignored by git; `.env.example` has names only.
- [ ] Production secrets exist only in the host and service dashboards; development and production use different keys.
- [ ] Agent tools are denied read access to `.env` files.
- [ ] Any secret that was ever exposed has been rotated.

## 2. Authentication

- [ ] Sign-up, sign-in, sign-out, password reset and email verification all work and fail safely.
- [ ] Error messages do not reveal whether an email is registered.
- [ ] Password rules follow current guidance (length over composition, breached-password check where the provider offers it).
- [ ] Rate limits on sign-in, sign-up, password reset and OTP.
- [ ] Sessions are validated on the server on every protected request, using the method the auth provider documents as verified.
- [ ] Session cookies are `HttpOnly`, `Secure` and `SameSite`.
- [ ] Sign-out invalidates the session; password change signs out other sessions where supported.
- [ ] OAuth redirect URLs are an exact allowlist; no open redirect after login.
- [ ] Admin accounts use multi-factor authentication.

## 3. Authorization (most important section)

- [ ] By hand: with two test users, user B cannot read, update or delete user A's records through the UI.
- [ ] By hand: the same, calling the API and the database API directly with user B's token and user A's ids.
- [ ] By hand: every protected endpoint, server action and page rejects a signed-out request.
- [ ] A normal user cannot perform staff or admin actions by calling them directly.
- [ ] A user cannot change their own role, plan, credits, verified status or the owner of a record.
- [ ] Every row of the permission matrix in `SPEC.md` has a matching policy or server check and a test.
- [ ] Authorization does not depend on anything the user can edit (user metadata, a hidden form field, local storage).
- [ ] Protection does not rely on middleware or route guards alone.

## 4. Database

- [ ] RLS is enabled on every table in exposed schemas. List any table without it and why.
- [ ] No policy uses `true` on private data; every policy names its role.
- [ ] Update policies have both `using` and `with check`.
- [ ] Views, functions and storage buckets do not bypass RLS unintentionally (security definer functions, views without invoker rights, public buckets).
- [ ] The privileged key is used only on the server and only where required.
- [ ] The platform's security advisor or linter reports no open issue.
- [ ] Database functions that run with elevated rights set a fixed `search_path` and check the caller.

## 5. Input, output and injection

- [ ] Every server entry point validates body, params, query and headers with a schema, with size limits.
- [ ] No query, command, path, HTML or redirect is built from user input by concatenation.
- [ ] User content is escaped on output; any raw HTML rendering is sanitized with an allowlist.
- [ ] Server-side fetches of user-supplied URLs are restricted (scheme, host allowlist, no internal addresses).
- [ ] Error responses are generic; stack traces and internal messages never reach the client.
- [ ] API responses contain no fields the caller should not see.

## 6. Files

- [ ] Type is checked by content and extension allowlist, size is capped, names are generated on the server.
- [ ] Private files are in private storage, served through short-lived signed URLs after an authorization check.
- [ ] Uploaded files cannot be executed or served as HTML from the app's origin.

## 7. Payments

- [ ] Amounts and prices are computed on the server from the database.
- [ ] Payment success is recorded only from a verified signature or webhook, never from a client callback alone.
- [ ] Webhook handlers verify the signature on the raw body, reject old or repeated events, and are idempotent.
- [ ] By hand: replaying a webhook does not grant twice; tampering with the amount in the browser does not change the charge or the entitlement.
- [ ] Test and live keys are separate; no card data touches the server.

## 8. Browser and transport

- [ ] HTTPS everywhere, with redirect from HTTP and HSTS.
- [ ] Security headers present on the deployed site (check with the browser's network tab or a header scanner).
- [ ] A Content Security Policy is enforced or in report-only with a plan.
- [ ] CORS allows only known origins; never a wildcard with credentials.
- [ ] State-changing requests are protected against CSRF; `GET` never changes state.
- [ ] Third-party scripts are few, deliberate and listed.

## 9. Abuse and cost

- [ ] Rate limits on auth, forms, search, uploads, email sending and any endpoint that costs money.
- [ ] Bot protection on public forms.
- [ ] Pagination and maximum page size on every list.
- [ ] Spend caps and billing alerts on every paid service.
- [ ] By hand: a script calling the most expensive endpoint a thousand times is stopped.

## 10. Dependencies and pipeline

- [ ] The dependency audit shows no unresolved high or critical advisory.
- [ ] The framework is on a patched version; security advisories are subscribed to.
- [ ] Every dependency is one the project needs; unused ones are removed; licenses are compatible.
- [ ] The lockfile is committed and CI installs from it.
- [ ] CI actions are pinned to commit SHAs with minimal permissions; secrets are not available to untrusted pull requests.
- [ ] Branch protection, secret scanning and push protection are on.

## 11. Logging, monitoring and recovery

- [ ] Auth events, permission denials, payment events and admin actions are logged without secrets or sensitive personal data.
- [ ] Error monitoring is live and alerts reach a person.
- [ ] Backups run and a restore has been tested.
- [ ] There is a written plan for a suspected breach: who is told, what is rotated, what is preserved.

## 12. AI features and agent access (if any)

- [ ] Model API keys are server-only, with usage limits per user.
- [ ] Model output is treated as untrusted: validated before use, never executed, never rendered as raw HTML.
- [ ] User-supplied text cannot make the model reveal other users' data or call tools without server-side permission checks.
- [ ] Development agents and MCP servers have no access to production data or keys.

## Sign-off

| Date | Reviewer | Commit | Critical | High | Accepted risks (with owner approval) |
| --- | --- | --- | --- | --- | --- |
| | | | | | |
