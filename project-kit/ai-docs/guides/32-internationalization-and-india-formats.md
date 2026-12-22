# 32. Internationalization and India formats

Apps built with hardcoded US assumptions break immediately for Indian and international users: `$100,000` instead of `₹1,00,000`, `MM/DD/YYYY` read backwards as DD/MM, UTC dates shifting a 1 AM IST order into yesterday's report, names/addresses rejected by US-only regexes, or Indian scripts rendering as tofu boxes in PDFs. This guide covers `Intl`, Indian formats, identity validation, multilingual apps and localized SEO.

## Rules for the AI

1. Never hand-roll number, currency, date, relative-time or plural formatting. Use the built-in JavaScript `Intl` API with an explicit locale and timezone.
2. Always store timestamps in UTC (`timestamptz`), money in integer minor units (paise/cents) with an ISO 4217 currency code (`INR`, `USD`), and business dates (holidays, DOB, invoice date) as `date` (not UTC timestamp!).
3. Never use US-style regexes on names, phone numbers or postal codes. Accept Unicode names, spaces, single-letter names and hyphens; normalize phone numbers to E.164 (`+91...`).
4. Never collect Aadhaar numbers unless legally required and explicitly approved by a lawyer — never store raw Aadhaar in ordinary web apps.
5. Make every user-facing string translatable from day one if the spec lists more than one language (do not concatenate sentence fragments like `"Found " + n + " items"`).
6. Keep Indian financial year (`1 Apr – 31 Mar`) distinct from calendar year (`1 Jan – 31 Dec`) in all GST invoice series and accounting reports.

## Using `Intl` safely (avoid hydration mismatches!)

When server-rendering React/Next.js or Angular, always pass **both** an explicit `locale` and an explicit `timeZone` so server output (often UTC) matches the browser output and avoids hydration mismatches:

```ts
// INR formatted in Indian lakh/crore grouping: "₹1,23,456.50"
export function formatInr(minorUnits: number): string {
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    minimumFractionDigits: minorUnits % 100 === 0 ? 0 : 2,
    maximumFractionDigits: 2,
  }).format(minorUnits / 100);
}

// Date+time explicitly pinned to Asia/Kolkata: "22 Dec 2026, 9:30 pm"
export function formatIst(isoUtc: string | Date): string {
  return new Intl.DateTimeFormat("en-IN", {
    dateStyle: "medium",
    timeStyle: "short",
    timeZone: "Asia/Kolkata",
  }).format(new Date(isoUtc));
}
```

Watch the subtle boundary bug:
- For **daily revenue reports** in India, "today" runs from `00:00:00+05:30` to `23:59:59.999+05:30` — NOT UTC midnight! Query using `(created_at at time zone 'Asia/Kolkata')::date` or explicit UTC range bounds computed from the business timezone.
- Format numbers inside invoice/admin tables with CSS `tabular-nums` so decimal digits align vertically.

## India formats and validation rules

| Field | Format & realistic validation | Gotchas |
| --- | --- | --- |
| Phone number | Store E.164 (`+919876543210`). Accept spaces/dashes/`0`/`+91` on input, then strip and normalize with `libphonenumber-js` | Indian mobile numbers start with 6–9 (10 digits), landlines have STD codes. International visitors may have 7–15 digits |
| PIN code | 6 digits, first digit `1–9` (`/^[1-9]\d{5}$/`) | Store as `text` (never integer, though Indian PINs don't start with 0, US/UK postal codes do and contain letters!) |
| GSTIN | 15 alphanumeric chars: 2-digit state code (`01`–`38` + special) + 10-char PAN + entity char + `Z` + mod-36 check char | Format check catches typos only — it does NOT verify the business is registered or active! Verify via authorized GST API if B2B invoicing depends on it |
| PAN | 10 chars: 5 letters + 4 digits + 1 letter (`/^[A-Z]{5}\d{4}[A-Z]$/`); 4th char indicates entity type (`P` individual, `C` company, `F` firm, etc.) | Uppercase/trim before validating. Treat PAN as sensitive personal data; mask in UI (`AB******1F`) |
| IFSC | 11 chars: 4 letters + `0` + 6 alphanumeric (`/^[A-Z]{4}0[A-Z0-9]{6}$/`) | Verify bank branch lookup cleanly if collecting payout accounts |
| Address | Address line 1, line 2, landmark (very helpful in India!), city, state (dropdown of 28 states + 8 UTs with GST state code!), PIN code | Do not force street number formats or US ZIP labels |
| Financial year | `FY 2026-27` runs `2026-04-01` to `2027-03-31` | Reset GST invoice sequence each 1 April (max 16 chars per Rule 46) |
| Names | Allow Unicode letters, spaces, dots (`S. Kumar`), single names (common in South India — never force a mandatory "Last name"!) | Never split `full_name` assuming `"first last"` |

### Aadhaar warning (UIDAI Circular No. 14 of 2025)

Do NOT build casual "upload Aadhaar photo" or "enter 12-digit Aadhaar number" fields on booking, KYC, rental or job forms unless a client's lawyer confirms statutory authority and UIDAI rules apply. Under **UIDAI Circular No. 14 of 2025 (dated 4 November 2025)** ([UIDAI Circular 14/2025](https://uidai.gov.in/images/Circular-No.14_of_2025.pdf)), a dedicated **Aadhaar Data Vault (ADV)** is the only permitted storage for Aadhaar numbers/connected data; storing raw Aadhaar numbers from authentication/e-KYC inputs is prohibited, and business applications must use **Reference Keys** (with encrypted UID Tokens/masked copies where authorized). Collect the minimum ID proof the business legally needs, store privately with encryption/signed URLs, and schedule automatic deletion (`20-legal-and-privacy.md`).

## Multilingual apps (i18n)

| Stack | Recommended tool | Notes |
| --- | --- | --- |
| Next.js App Router | [next-intl](https://next-intl.dev/) | Supports locale segments (`/en`, `/hi`, `/kn`), server components, ICU plurals, typed message keys |
| Angular | Built-in [@angular/localize](https://angular.dev/guide/i18n) or Transloco | `@angular/localize` compiles one ultra-fast bundle per locale; Transloco allows runtime switching |

Architecture rules:

- URL strategy: use path prefixes (`/en/pricing`, `/hi/pricing`) or subdomains — NOT query params (`?lang=hi`) or client-only state, so search engines can index each language separately.
- Set `<html lang="kn">` (exact BCP 47 code) and `dir="rtl"` for Arabic, Urdu, Hebrew, Persian, etc. Use CSS logical properties (`ms-4`, `ps-4`, `text-start`, `border-e`) instead of `ml-4`/`text-left` so RTL mirrors cleanly!
- Localized SEO: add `hreflang` `<link rel="alternate">` tags (including `x-default`) mutually linking every translated version of a page, plus canonical pointing to itself ([Google localized versions guide](https://developers.google.com/search/docs/specialty/international/localized-versions)).
- Never auto-redirect search engine bots by IP/GeoIP away from `/` — offer a non-intrusive language banner instead.
- Never hardcode English strings inside Zod error messages, emails, PDFs or status badges if the app is multilingual; pass translation keys.
- Leave 30–40% horizontal breathing room in buttons and nav links — translated strings (German, Hindi, Kannada, Tamil) are often much longer or taller than English.
- Fonts for Indian scripts: load matching Google/Fontsource subsets (`Noto Sans Devanagari`, `Noto Sans Kannada`, `Noto Sans Tamil`, etc.) with proper `line-height` so vowel signs/matras never clip vertically (`11-design-ui-fonts-animation.md`).
- Machine translation caveat: AI/machine drafts are acceptable starting points ONLY when reviewed by a fluent speaker before launch — mistranslated legal, medical or price text creates liability.

## Multi-currency rules

- Store `currency` (ISO 4217 uppercase 3 letters) alongside EVERY `amount_minor` integer. Never add INR and USD integers together!
- Note zero-decimal currencies (JPY, KRW: minor = 1) vs two-decimal (INR, USD, EUR: minor = 0.01) vs three-decimal (KWD, BHD: minor = 0.001) — never hardcode `/ 100` in multi-currency apps; use a currency exponent map or `Intl.NumberFormat(...).resolvedOptions()`.
- Never invent live FX rates; store the exact charged currency, amount and exchange rate snapshot at transaction time.

## How to verify

- [ ] Formatting tests pass for `en-IN` lakh/crore grouping (`123456700` paise → `₹12,34,567`) and `Asia/Kolkata` timezone conversion (specifically testing `2026-12-22T20:00:00Z` → `23 Dec 2026` in IST!).
- [ ] Single-name users, names with dots/Unicode, `+91` phones with spaces, and valid/invalid GSTIN/PAN/PIN/IFSC inputs all validate accurately.
- [ ] No hydration warnings occur when rendering dates/numbers across UTC server and IST browser.
- [ ] Daily admin reports align with business timezone midnight, and GST invoice series align with Apr–Mar financial year.
- [ ] If multilingual: switching locale translates UI, form errors, emails, `<html lang>`, `<title>`, and emits reciprocal `hreflang` tags; Indian script characters render without clipping or tofu boxes.
- [ ] No Aadhaar number field exists unless explicitly justified and legally approved.
