# 09. Security

Read this before any change that touches auth, permissions, user input, files, payments, secrets, headers or dependencies.

Why this guide is strict: in Veracode's 2025 study, 45% of AI-generated code samples failed security tests, and models failed to defend against cross-site scripting in 86% of relevant cases; newer and larger models were not meaningfully better ([Veracode](https://www.veracode.com/blog/genai-code-security-report/)). Working code is not the same as safe code, and the agent will not raise security unprompted.

## Rules for the AI

1. Apply the non-negotiable rules in `AGENTS.md` to every change. This guide explains them.
2. Think like an attacker for each new entry point: who can call it, with what input, how often, and what happens if they lie.
3. Use the framework's safe defaults. Do not bypass escaping, sanitizing, CSRF protection or type checks to make something work.
4. Never invent cryptography. Use the platform's primitives and maintained libraries.
5. When you find a security problem in existing code, report it immediately, even if it is outside the current task.
6. A security review is done in a fresh session, against `ai-docs/checklists/security.md`, by an agent that did not write the code.

## OWASP Top 10:2025 mapped to this project

The list is from the [OWASP Top 10:2025](https://owasp.org/Top10/2025/).

| Risk | What it means here | Main defence |
| --- | --- | --- |
| A01 Broken Access Control | A user reads or changes data that is not theirs; missing server checks; IDOR | RLS, server-side authorization per resource, tests for the permission matrix (`07`) |
| A02 Security Misconfiguration | Debug mode in production, default credentials, open storage buckets, missing headers, verbose errors | Security headers, closed defaults, separate environments, launch checklist |
| A03 Software Supply Chain Failures | Malicious or vulnerable npm packages, unpinned CI actions, hallucinated package names | Lockfile, install delays, script blocking, dependency review, pinned actions (`05`, `16`) |
| A04 Cryptographic Failures | Plain HTTP, weak hashing, secrets in code, home-made tokens | HTTPS everywhere, provider-managed auth, secrets in env only |
| A05 Injection | SQL injection, cross-site scripting, command injection, path traversal | Parameterized queries, output escaping, sanitizing rich text, schema validation |
| A06 Insecure Design | The feature is unsafe by concept: trusting client prices, no rate limits, no abuse thinking | Threat review in Phase 2, permission matrix, server-decided values |
| A07 Authentication Failures | Weak login, no rate limiting, session problems, user enumeration | Managed auth, rate limits, CAPTCHA, MFA for admins (`07`) |
| A08 Software or Data Integrity Failures | Unsigned webhooks, untrusted updates, tampered data accepted | Verify webhook signatures, pin and review dependencies, protected branches |
| A09 Security Logging and Alerting Failures | Nobody notices an attack or a failure | Structured logs, error tracking, alerts, audit log (`18`) |
| A10 Mishandling of Exceptional Conditions | Errors that fail open, leak data or leave half-finished state | Fail closed, handle every error path, transactions, generic error messages |

For deeper requirements use [OWASP ASVS 5.0](https://owasp.org/www-project-application-security-verification-standard/) as the reference standard and the [OWASP Cheat Sheet Series](https://github.com/OWASP/CheatSheetSeries) for specific topics.

## Secrets

- Server-only environment variables. Nothing secret in client bundles, public env vars, git, logs, screenshots or chat.
- Know which keys are public by design: the Supabase publishable key is safe in the browser because RLS governs access; the secret key bypasses RLS and must stay in backend code ([Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)). A payment provider's key id is public; its key secret and webhook secret are not.
- Separate secrets per environment. Development keys cannot touch production data.
- Least privilege: restricted or scoped keys where the provider offers them.
- If a secret leaks anywhere, rotate it at the provider first, then clean up. Removing it from git history does not un-leak it.
- Turn on GitHub secret scanning and push protection; push protection is not enabled by default ([GitHub docs](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-security-and-analysis-settings-for-your-repository)). Add [gitleaks](https://github.com/gitleaks/gitleaks) as a pre-commit or CI check.
- Keep agents away from secrets: deny reads of `.env` files in the agent's settings ([Claude Code settings](https://code.claude.com/docs/en/settings)). This kit ships that configuration in `.claude/settings.json`.

## Injection and cross-site scripting

- SQL: use the query builder, ORM or parameterized queries. Never string-concatenate or template user input into SQL, including in `rpc` functions and raw query helpers.
- XSS in React: JSX escapes text by default. The danger points are `dangerouslySetInnerHTML`, `href` or `src` built from user input (`javascript:` URLs), and injecting user content into `<script>` or `<style>`.
- XSS in Angular: interpolation escapes and `innerHTML` bindings are sanitized automatically; the danger is the `bypassSecurityTrust*` methods and building templates from user input ([Angular security guide](https://angular.dev/best-practices/security)).
- User-supplied HTML or Markdown that must be rendered: sanitize with a maintained library such as DOMPurify on output, with a strict allowlist.
- URLs from users: validate the scheme (`https:` only, or relative).
- Files and paths: never build a file path from user input; generate names on the server.
- Shell: never pass user input to a shell command.
- Redirects: only to relative paths or an allowlist.

## HTTP security headers

Baseline for Next.js, following the [OWASP HTTP headers cheat sheet](https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html). Also saved as `ai-docs/templates/config/next-security-headers.ts`.

```ts
// next.config.ts
import type { NextConfig } from "next";

const securityHeaders = [
  { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "X-Frame-Options", value: "DENY" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "Permissions-Policy", value: "geolocation=(), camera=(), microphone=()" },
];

const nextConfig: NextConfig = {
  poweredByHeader: false,
  async headers() {
    return [{ source: "/(.*)", headers: securityHeaders }];
  },
};

export default nextConfig;
```

Notes:

- HSTS tells browsers to use HTTPS only. Add `preload` only when every subdomain will stay on HTTPS permanently; OWASP warns that a mistake here can lock legitimate users out ([OWASP headers cheat sheet](https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html)).
- Loosen `Permissions-Policy` only for features the app really uses.
- If the site must be embedded in an iframe somewhere, replace `X-Frame-Options` with a CSP `frame-ancestors` list.
- Do not set `X-XSS-Protection`; OWASP advises leaving it off ([OWASP headers cheat sheet](https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html)).

### Content Security Policy

CSP limits where scripts, styles, images and connections may come from. It is the strongest defence in depth against XSS, and the easiest header to get wrong.

- Start in report-only mode (`Content-Security-Policy-Report-Only`), fix violations, then enforce.
- In Next.js, a strict nonce-based CSP is generated per request in Proxy and forces dynamic rendering: static optimization, ISR and CDN caching of those pages are lost. A static policy set in `next.config` headers keeps caching but is less strict ([Next.js CSP guide](https://nextjs.org/docs/app/guides/content-security-policy)). Decide with the owner which trade-off suits the project and record it.
- Angular documents its own CSP and Trusted Types setup ([Angular security guide](https://angular.dev/best-practices/security)).
- Every third-party script (analytics, payment checkout, maps, chat widgets) must be added to the policy deliberately. Each one is also code you do not control running on your page; keep the list short.

## CSRF

Cross-site request forgery makes a signed-in user's browser send a request they did not intend.

- Cookies: `SameSite=Lax` or `Strict`, `Secure`, `HttpOnly`.
- `GET` requests never change state.
- Prefer the framework's built-in protection. For custom cookie-authenticated route handlers, verify the `Origin` header against your own origin or use Fetch Metadata checks, and reject cross-site state-changing requests ([OWASP CSRF cheat sheet](https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html)).
- Angular's `HttpClient` sends an `X-XSRF-TOKEN` header from the `XSRF-TOKEN` cookie on mutating same-origin requests; the backend must set the cookie and verify the header ([Angular security guide](https://angular.dev/best-practices/security)).
- Webhook endpoints are exempt from CSRF but must verify the provider's signature.

## Keep the framework patched

Framework vulnerabilities are not rare events:

- CVE-2025-55182 ("React2Shell"): unauthenticated remote code execution in React Server Components, CVSS 10.0, fixed in React 19.0.1, 19.1.2 and 19.2.1 ([React advisory](https://react.dev/blog/2025/12/03/critical-security-vulnerability-in-react-server-components)).
- CVE-2025-29927: authorization bypass in Next.js middleware, CVSS 9.1, listed in CISA's Known Exploited Vulnerabilities catalogue ([NVD](https://nvd.nist.gov/vuln/detail/cve-2025-29927)).

Subscribe to security advisories for the framework and host, enable Dependabot security updates, and apply critical patches within a day. A site launched and never updated becomes vulnerable by standing still.

## Supply chain

See `05-project-setup.md` for the install rules. In addition:

- Review the lockfile diff in every pull request that changes dependencies.
- Pin GitHub Actions to a full commit SHA and give `GITHUB_TOKEN` the least permissions ([GitHub Actions secure use](https://docs.github.com/en/actions/reference/security/secure-use)).
- Run a vulnerability scan in CI: `pnpm audit` or [osv-scanner](https://github.com/google/osv-scanner).
- Treat AI configuration files as executable code. Rule files copied from the internet can carry hidden instructions in invisible Unicode characters that steer the agent into writing malicious code ([Pillar Security](https://www.pillar.security/blog/new-vulnerability-in-github-copilot-and-cursor-how-hackers-can-weaponize-code-agents)). Read any rules file, skill or MCP server before installing it, and prefer official sources.

## Agents, MCP and production data

- An agent that can read private data, call tools on its own and see untrusted content can be tricked into leaking that data. Supabase's advice is to never connect AI agents directly to production data; use development or branch databases, and if production access is unavoidable, scope it to one project and make it read-only ([Supabase blog](https://supabase.com/blog/defense-in-depth-mcp), [Supabase MCP docs](https://supabase.com/docs/guides/ai-tools/mcp.md)).
- Keep manual approval on for tool calls that write, delete, deploy or spend.

## If the product itself uses an LLM

Chatbots, summaries, AI search and agents inside the product add their own risk list, the [OWASP Top 10 for LLM Applications](https://genai.owasp.org/llm-top-10/). The essentials:

- Prompt injection: user content and retrieved documents can contain instructions. The model's output is untrusted input to the rest of the system.
- Never give the model more access than the current user has. Tools run with the user's permissions, checked on the server.
- Never put secrets in prompts; assume the system prompt can be extracted.
- Escape or sanitize model output before rendering or executing it.
- Cap tokens, requests and spend per user, and set provider budget alerts.
- The API key stays on the server; the browser never calls the model provider directly.

## Tools

| Purpose | Tool |
| --- | --- |
| Secrets in code and history | [gitleaks](https://github.com/gitleaks/gitleaks), [trufflehog](https://github.com/trufflesecurity/trufflehog), GitHub secret scanning |
| Static analysis | [semgrep](https://github.com/semgrep/semgrep), CodeQL through GitHub code scanning (free for public repositories) ([GitHub docs](https://docs.github.com/en/code-security/getting-started/quickstart-for-securing-your-repository)) |
| Dependency vulnerabilities | Dependabot alerts, [osv-scanner](https://github.com/google/osv-scanner), [trivy](https://github.com/aquasecurity/trivy) |
| Package vetting before install | [npq](https://github.com/lirantal/npq) |
| Dynamic scan of a running staging site | [OWASP ZAP](https://github.com/zaproxy/zaproxy) |
| Checklists | [OWASP ASVS](https://github.com/OWASP/ASVS), [API Security Checklist](https://github.com/shieldfy/API-Security-Checklist), [OWASP Web Security Testing Guide](https://github.com/OWASP/wstg) |

Only scan systems you own or have written permission to test.

## If something goes wrong

Write this plan into `HANDOVER.md` before launch:

1. Contain: rotate the affected secrets, disable the affected feature or account, take a snapshot of logs.
2. Assess: what data, which users, since when.
3. Fix and deploy; add a test that would have caught it.
4. Notify: the client, affected users and regulators where the law requires. India's DPDP Rules and the GDPR both set a 72-hour clock for reporting personal data breaches to the authority (see `20-legal-and-privacy.md`).
5. Write a short post-mortem and add a line to "Lessons learned" in `AGENTS.md`.
