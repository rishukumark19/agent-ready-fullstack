# 19. Payments, email, file uploads and background jobs

Four features that nearly every real product needs and that AI most often implements in a way that works in the demo and fails in production. They share one idea: the other system's signed, server-side message is the truth, not what the browser says.

## Rules for the AI

1. Money is decided on the server. The client never supplies an amount, a price, a discount, a currency or a "paid" flag that the server trusts.
2. An order is marked paid only by a verified provider event (webhook), never by the browser's success redirect or callback alone.
3. Every webhook handler: verifies the signature on the raw body, is idempotent, responds quickly, and is safe when events arrive late, twice or out of order.
4. Provider secrets (key secret, webhook secret, email API key) are server-only environment variables. Test keys in development and preview, live keys only in production.
5. Uploaded files are untrusted: validate type and size on the server, generate the stored name, store outside the app, serve private files through short-lived signed URLs.
6. Slow or failure-prone work runs in a background job with retries, and every job is idempotent.
7. Use the provider's official SDK and current documentation. Do not write payment code from memory.
8. Never send real email, SMS or WhatsApp messages, or make live charges, during development or tests.

## Payments

### The correct flow

1. The browser asks the server to start a purchase, sending only what was chosen (product id, quantity).
2. The server authenticates the user, loads the price from the database, computes the amount, creates a pending order row, and creates the payment order with the provider.
3. The browser opens the provider's checkout with the returned order id and the public key id.
4. The provider processes the payment and notifies your server by webhook.
5. The server verifies the webhook signature, finds the order, checks the amount and currency match, and marks it paid inside a transaction. Only then does it grant access, send the receipt or reduce stock.
6. The success page reads the order status from your server. If the webhook has not arrived yet, it shows "confirming payment" and polls.

Store on the order: your order id, the provider's order and payment ids, amount in the smallest unit, currency, status, timestamps. Never store card numbers, CVV or UPI PINs; the provider's checkout exists so that you never touch them.

### Razorpay (India)

From the [Razorpay integration steps](https://razorpay.com/docs/payments/payment-gateway/web-integration/standard/integration-steps/):

- Create each order from your server with the Orders API. Payments made without an `order_id` cannot be captured and are refunded automatically.
- `amount` is an integer in the smallest currency sub-unit: ₹222.25 is `22225` paise.
- Checkout needs the public Key ID and the `order_id`. The `key_secret` stays on the server.
- After checkout, verify `razorpay_signature` on the server: an HMAC-SHA256 hex digest of your stored `order_id`, a `|` character, and `razorpay_payment_id`, keyed with `key_secret`. Use the order id from your own database, not the one sent back by the browser ([Razorpay Node.js steps](https://razorpay.com/docs/payments/server-integration/nodejs/integration-steps)).

Webhooks, from the [Razorpay webhook validation docs](https://razorpay.com/docs/webhooks/validate-test):

- The signature is in the `X-Razorpay-Signature` header: HMAC-SHA256 of the raw request body, keyed with the webhook secret. Do not parse or re-serialize the body before verifying.
- The webhook secret is separate from the API key secret and need not be the same value.
- The `x-razorpay-event-id` header is unique per event; use it to detect duplicates ([Razorpay webhook docs](https://razorpay.com/docs/api/payments/recurring-payments/webhooks)).

```ts
// src/app/api/webhooks/razorpay/route.ts
import crypto from "node:crypto";
import { env } from "@/lib/env";
import { handleRazorpayEvent } from "@/features/payments/webhook";

export async function POST(request: Request) {
  // 1. Raw body, exactly as sent.
  const rawBody = await request.text();
  const signature = request.headers.get("x-razorpay-signature") ?? "";

  // 2. Verify the signature in constant time.
  const expected = crypto
    .createHmac("sha256", env.RAZORPAY_WEBHOOK_SECRET)
    .update(rawBody)
    .digest("hex");
  const a = Buffer.from(expected, "utf8");
  const b = Buffer.from(signature, "utf8");
  if (a.length !== b.length || !crypto.timingSafeEqual(a, b)) {
    return new Response("Invalid signature", { status: 400 });
  }

  // 3. Idempotency: each event id is processed once.
  const eventId = request.headers.get("x-razorpay-event-id");
  if (!eventId) return new Response("Missing event id", { status: 400 });

  // handleRazorpayEvent inserts eventId into a table with a unique constraint.
  // If the insert conflicts, the event was already handled: return 200 and do nothing.
  // Otherwise it updates the order in the same transaction.
  await handleRazorpayEvent(eventId, JSON.parse(rawBody));

  // 4. Acknowledge quickly.
  return new Response("ok", { status: 200 });
}
```

This is a pattern; follow the current Razorpay docs and SDK ([razorpay-node](https://github.com/razorpay/razorpay-node)) for exact payload shapes. The handler has no user session, so it uses a server-only database client with the secret key, and must therefore check everything itself.

### Stripe

From the [Stripe webhook docs](https://docs.stripe.com/webhooks) and [endpoint guide](https://docs.stripe.com/events/manage-webhook-endpoints):

- Verify each event with the exact raw body, the `Stripe-Signature` header and the endpoint's signing secret, using the SDK ([stripe-node](https://github.com/stripe/stripe-node)).
- Return a 2xx response quickly, before slow work; process through a queue where volume is high.
- Record processed event ids and skip repeats.
- In live mode Stripe retries failed deliveries for up to three days.
- Do not assume events arrive in order.

Check that the provider supports the client's country, business type and payment methods (UPI, cards, net banking, international cards) before choosing.

### Things that go wrong

| Mistake | Consequence |
| --- | --- |
| Trusting the amount sent by the browser | Anyone buys anything for ₹1 |
| Marking paid on the client-side success callback | Free products for anyone who calls your endpoint |
| No signature check on the webhook | Anyone can post a fake "payment captured" event |
| Parsing JSON before verifying | Signature fails, or worse, verification gets "fixed" by disabling it |
| No idempotency | Double credits, double emails, double stock reduction |
| Floating-point money | Rounding errors in totals and tax |
| Test keys in production or live keys in preview | No real payments, or real charges from a test |
| No handling for failed, pending, refunded, disputed | Orders stuck forever; refunds not reflected |

Also plan: refunds and cancellations (with a written policy on the site), invoices or receipts, tax (GST for Indian businesses; get the client's accountant to confirm what invoices must show), subscription renewals and failures if recurring, and a reconciliation check that compares your orders with the provider's dashboard.

Test in the provider's test mode: success, failure, user closes the checkout, webhook delayed, the same webhook delivered twice, refund.

## Email

Two kinds, treated differently:

| Kind | Examples | Rules |
| --- | --- | --- |
| Transactional | Verification, password reset, receipt, booking confirmation, enquiry notification | Triggered by a user action; sent immediately; no unsubscribe needed |
| Marketing | Newsletters, offers | Requires consent; visible unsubscribe link; bulk senders must support one-click unsubscribe ([Google sender guidelines](https://support.google.com/mail/answer/81126?hl=en)) |

Implementation:

- Send from the server through a transactional provider. [Resend](https://resend.com/pricing)'s free plan allows 3,000 emails per month with a limit of 100 per day; other providers have similar tiers.
- Authenticate the sending domain with SPF, DKIM and DMARC before launch (`17-deployment-and-go-live.md`).
- Templates as components ([React Email](https://github.com/resend/react-email)) with a plain-text version. Test in Gmail, Outlook and on a phone; email clients support far less CSS than browsers.
- Send from a background job or after the main transaction commits, with retry. A failed email must not fail the user's action, and a retried action must not send twice.
- Contact and enquiry forms: validate, rate limit, add CAPTCHA or a honeypot, never put user input into email headers, set the visitor's address as `Reply-To` rather than `From`, and store the enquiry in the database as well so nothing is lost when email fails.
- Supabase Auth emails need custom SMTP in production; the default sender is limited to 2 emails per hour ([Supabase production checklist](https://supabase.com/docs/guides/deployment/going-into-prod.md)).
- Handle bounces and complaints; stop sending to addresses that bounce. Google asks senders to keep the reported spam rate below 0.1% and never let it reach 0.3% ([Google sender FAQ](https://support.google.com/mail/answer/14229414?hl=en-my)).
- In development, send to a test inbox or log the message. Never email real people from a test.

WhatsApp and SMS follow the same rules (server-side, templates, consent, rate limits, cost alerts), with provider-specific template approval.

## File uploads

Security rules, from the [OWASP file upload cheat sheet](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html):

- Only authenticated, authorized users can upload.
- Allowlist the few extensions the feature needs.
- Do not trust the `Content-Type` sent by the browser; validate the actual file type.
- Set a size limit.
- Generate the stored file name (a UUID). Never use the user's file name in a path.
- Store files away from the application server (object storage).
- Scan for malware where the risk justifies it.

With Supabase Storage:

- Buckets are private by default. Files in a public bucket can be downloaded by anyone with the URL, with no policy check ([Supabase storage buckets](https://supabase.com/docs/guides/storage/buckets/fundamentals)).
- Every operation is denied until a policy on `storage.objects` allows it. A `select` policy that matches a whole bucket also lets clients list every file in it ([Supabase storage access control](https://supabase.com/docs/guides/storage/security/access-control)).
- Put the owner's user id in the path (`<user_id>/<uuid>.jpg`) and write policies against that folder.
- Set the bucket's maximum file size and allowed content types ([Supabase storage buckets](https://supabase.com/docs/guides/storage/buckets/fundamentals)).
- Serve private files with signed URLs. A signed URL works until it expires and skips policy checks once issued, so keep the lifetime short ([Supabase storage access control](https://supabase.com/docs/guides/storage/security/access-control)).

Also:

- Public bucket only for truly public assets (listing photos, avatars). Documents, invoices and identity proofs are private.
- Resize and compress images on upload or through an image service; strip location metadata from photos.
- SVG can contain scripts. Do not accept SVG uploads from users unless sanitized.
- Never render an uploaded HTML or SVG file from your own origin.
- Delete the file when its database row is deleted, and include files in the user-deletion flow.
- Large files upload directly from the browser to storage with a signed upload URL, not through your server function. [UploadThing](https://github.com/pingdotgg/uploadthing) is an alternative for Next.js.

## Background jobs and scheduled tasks

Use a job when work is slow, can fail and be retried, must happen later, or happens on a schedule: sending email, processing images, generating reports, syncing with another system, reminders, cleaning expired data, calling AI models.

| Option | Use |
| --- | --- |
| The host's cron (scheduled function call) | Simple periodic tasks |
| Postgres scheduling inside the database (`pg_cron`) | Data clean-up and maintenance that is pure SQL |
| [Inngest](https://github.com/inngest/inngest) or [Trigger.dev](https://github.com/triggerdotdev/trigger.dev) | Event-driven jobs with retries, delays and multi-step workflows on serverless hosting |
| A queue with a worker process | When you run your own long-lived server |

Rules:

- Serverless functions have time limits (Vercel functions max out at 300 seconds on Hobby ([Vercel plans](https://vercel.com/docs/plans/hobby))). Long work is split into steps or moved to a job platform.
- Jobs are idempotent: running one twice gives the same result as once.
- Retries use backoff and a maximum. After the final failure the job goes somewhere visible and raises an alert.
- Cron endpoints are public URLs. Protect them with a secret header checked on the server, or the platform's built-in verification.
- Each job logs start, end and outcome, and scheduled jobs are monitored for missed runs (`18-monitoring-and-maintenance.md`).
- Schedules are in UTC. Say so in the code, and convert deliberately for "every day at 9 am India time".

## How to verify

- [ ] Changing the amount in the browser request has no effect on what is charged.
- [ ] Calling the success endpoint directly without paying grants nothing.
- [ ] A webhook with a wrong signature is rejected; the same valid webhook sent twice has one effect.
- [ ] Failed and abandoned payments leave the order in a clear state.
- [ ] Email arrives in the inbox from the production domain; retries do not send duplicates.
- [ ] User A cannot fetch user B's private file by guessing or copying its path.
- [ ] Oversized and wrong-type uploads are rejected by the server.
- [ ] A job that throws is retried and then reported.
