// next-security-headers.ts
// Baseline HTTP security headers for Next.js. Same code as ai-docs/guides/09-security.md.
//
// How to use:
//   Merge this into the project's next.config.ts (do not keep it as a separate file).
//   After deploying, confirm the headers in the browser's network tab.
//   This is a pattern. Check the current Next.js documentation for the headers() option.
//
// Not included on purpose: Content-Security-Policy. It needs a per-project decision
// (strict nonce-based policy versus static policy); see "Content Security Policy" in guide 09.
//
// Notes:
//   - Add "preload" to Strict-Transport-Security only when every subdomain will stay on HTTPS permanently.
//   - If the site must be embedded in an iframe, replace X-Frame-Options with a CSP frame-ancestors list.
//   - Loosen Permissions-Policy only for features the app really uses.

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
