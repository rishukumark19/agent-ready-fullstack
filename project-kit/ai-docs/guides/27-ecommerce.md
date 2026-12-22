# 27. E-commerce

An online store combines almost every risky web feature at once: inventory races, money, tax invoices, refunds, chargebacks, shipping, fraud and strict consumer-protection laws. Before custom-building a store from scratch, confirm whether a hosted platform is safer and cheaper for the client.

## Rules for the AI

1. Evaluate build vs hosted first in Phase 2 (`Shopify` / hosted commerce vs headless vs custom). Custom-build only when the client's workflow genuinely cannot fit a maintained platform.
2. Compute every price, discount, coupon, shipping fee, tax and grand total on the server from database records. Never trust totals, discounts or `is_paid` flags sent by the browser.
3. Enforce stock with database constraints (`check (stock >= 0)`) and atomic conditional updates inside a transaction. Never read stock, check in JS, then update.
4. Snapshot product name, variant, SKU, HSN/SAC, unit price, tax breakdown and billing/shipping addresses onto order items so catalog edits never rewrite past orders or invoices.
5. Never launch without verified policy pages (shipping, return/refund, cancellation, privacy, terms, grievance officer) required by Indian e-commerce law and payment gateways.
6. Avoid all banned dark patterns: no fake countdown timers, no pre-ticked add-ons, no hidden fees revealed only at the last checkout step.
7. Separate test and live payment/shipping credentials completely; run one real low-value live order, invoice check and refund before handover.

## Build vs buy decision

| Approach | Best for | Trade-off |
| --- | --- | --- |
| Hosted platform (for example [Shopify](https://www.shopify.com/in)) | Standard D2C retail, physical goods, fast launch, client wants mature mobile app + POS + tax/discounts | Monthly fee + transaction fees; template/app limits |
| Headless commerce ([Medusa](https://medusajs.com/) v2 core or Shopify Storefront API) | Custom storefront UX with battle-tested cart, checkout, fulfillment and admin engine | Two systems to run. Watch license traps (verified 22 Dec 2026): `medusajs/medusa` is MIT **except `ENTERPRISE-LICENSE.md` folders** (`nextjs-starter-medusa` & `vercel/commerce` are archived); `vendurehq/vendure` is dual GPLv3/commercial; `saleor/storefront` is FSL-1.1-ALv2 (core BSD-3-Clause); `evershop` & `woocommerce` are GPL |
| Custom (Next.js + Postgres/Supabase + Razorpay/Stripe) | Digital goods, bespoke bundles, custom B2B quotes, tightly integrated booking+product apps | You own tax math, refunds, GST invoicing, disputes, fulfillment edge cases and security |

## Data model essentials

| Table | Key columns and rules |
| --- | --- |
| `products` | `id`, `slug` (unique), `status` (`draft`, `active`, `archived`), `hsn_code`, `gst_rate_bp` (basis points), `country_of_origin`, manufacturer/importer/packer info, `seo_*` |
| `product_variants` | `id`, `product_id`, `sku` (unique), attributes (`size`, `color`), `price_minor` (integer paise/cents), `mrp_minor`, `stock`, `weight_grams`, `dimensions`, `check (stock >= 0)` |
| `carts` / `cart_items` | Owner (`user_id` or hashed guest token), `variant_id`, `qty > 0`, `unique (cart_id, variant_id)` — never store authoritative prices here |
| `coupons` | `code` (unique, case-insensitive), type (flat/percent), min order value, max discount cap, validity window, global limit, per-user limit, `used_count` incremented atomically |
| `orders` | `order_number` (gapless/sequential per financial year for tax invoice series), `user_id` nullable, status state machine, payment status, `subtotal_minor`, `discount_minor`, `shipping_minor`, `tax_minor`, `total_minor`, `currency`, address snapshots |
| `order_items` | `order_id`, `variant_id` (`on delete set null`), SKU/title/HSN/unit-price/MRPs/tax-rate snapshots, `qty`, line totals |
| `inventory_movements` | Immutable ledger (`+restock`, `-sale`, `+cancel_restock`, `-damage`, `order_id`, `actor_id`) so stock discrepancies are debuggable |
| `payments` / `refunds` | Provider ids, unique webhook event id, amount, status, failure reason, refund reference |
| `shipments` | Courier, AWB/tracking number, label URL (private storage), dispatch/delivery/RTO events |

## Checkout, stock and failure states

### Stock reservation strategy

- Subtract at order confirmation (simple, risks oversell on slow UPI/netbanking payments) OR reserve with a short TTL (10–15 min `reserved_qty`) and release expired reservations via a scheduled job.
- Atomic update pattern:

```sql
update public.product_variants
set stock = stock - $1
where id = $2
  and stock >= $1
returning stock;
-- If 0 rows returned, roll back the transaction and tell the user item is out of stock.
```

### Order and payment state machines

Keep payment status (`unpaid`, `pending`, `authorized`, `captured`, `failed`, `partially_refunded`, `refunded`, `disputed`) separate from fulfillment status (`unfulfilled`, `packed`, `shipped`, `delivered`, `return_requested`, `returned`, `rto`, `cancelled`).

Handle every unhappy path explicitly:

- Payment capture mode: confirm whether Razorpay auto-capture or manual capture is used; uncaptured authorizations auto-refund after the provider window ([Razorpay payments docs](https://razorpay.com/docs/payments/)).
- Cash on Delivery (COD): adds Return-to-Origin (RTO) risk and fake-order spam. Add phone/OTP verification, pincode serviceability check, max COD order cap, optional small confirmation fee, and mark COD orders clearly until courier remittance arrives.
- Partial cancellation and partial refund: calculate exact line-level tax reversal and issue a credit note rather than mutating the original issued GST invoice.
- Chargebacks and disputes: Razorpay/Stripe temporarily holds disputed funds with a short window (often ~7–10 days) to submit evidence. Store proof of order acceptance (timestamp, IP, policy version), shipment AWB and delivery confirmation so the client can contest disputes promptly.

## Shipping and Indian logistics

- Aggregators such as [Shiprocket](https://www.shiprocket.in/) (or Delhivery/Blue Dart directly) handle pincode serviceability, COD availability, AWB label generation, manifest and tracking webhooks.
- Compute shipping rules on the server: weight/volumetric weight, zone (local/metro/rest of India/international), free-shipping threshold (after discounts!).
- Verify tracking webhook signatures/tokens and keep shipment updates idempotent.
- Never show fabricated delivery dates — base estimates on courier API responses or conservative admin-configured ranges.

## GST invoices and India e-commerce laws

This section is engineering orientation, not legal or tax advice. Always confirm tax treatment and invoice layout with the client's chartered accountant (CA).

### GST invoice fields (CGST Rule 46)

For Indian taxable supplies, invoices generated by the store must support ([CBIC CGST Rules](https://cbic-gst.gov.in/)):

- Supplier name, address, 15-digit GSTIN.
- Sequential invoice number per financial year (maximum 16 characters, letters/digits/`-`/`/` only).
- Date of issue.
- Recipient name, billing/delivery address, GSTIN (for B2B), and state name + state code (for Place of Supply). For unregistered B2C invoices of ₹50,000 or more, capture recipient name, address, state name and state code.
- HSN (goods) / SAC (services) code (4-digit or 6-digit depending on annual turnover threshold).
- Description, quantity, unit, taxable value (after discounts), GST rate and split into CGST+SGST (intra-state) or IGST (inter-state).
- Reverse charge declaration (yes/no) and authorized signature / digital signature.
- Credit notes for returns/refunds — never overwrite or delete a finalized tax invoice.
- **GST e-invoicing & IRP 30-day rule:** Notification 10/2023-CT requires e-invoicing for aggregate PAN-level turnover above **₹5 crore** (from FY 2017–18 onward). From **1 April 2025**, businesses with annual aggregate turnover of **₹10 crore or more** face a **30-day IRP reporting window** ([e-Invoice Advisory](https://einvoice1.gst.gov.in/Documents/advisory270325.pdf)). Never confuse a GST IRP signed QR code with a UPI payment QR!
- **Separate 4 money state streams (never one enum!):** track `payment`, `refund`, `dispute` and `settlement` independently (see starter pattern in `ai-docs/templates/config/billing-inbox-outbox.sql`).
- **RBI Payment Aggregator Master Direction (2025, updated 11 Nov 2026):** actual funds flow governs compliance, not naming. Never collect buyer funds into an agency bank account or a normal marketplace account to pay sellers later, and never build a pooled wallet/escrow from a database balance column.

### Consumer Protection (E-Commerce) Rules, 2020

Key product requirements ([Department of Consumer Affairs](https://consumeraffairs.nic.in/)):

- Display legal entity name, registered address, email, phone, and a named **Grievance Officer** with contact details.
- Acknowledge consumer complaints within 48 hours and resolve within 30 days (build a simple ticket/reference log so the client can prove timestamps).
- Show total price including taxes and compulsory charges upfront, plus transparent return, refund, exchange, warranty, shipping and payment terms.
- No pre-ticked consent boxes or automatic add-ons (affirmative explicit consent only).
- Disclose seller details on marketplaces and country of origin.

### Legal Metrology (Packaged Commodities) Rules — Rule 6(10) and 6(10A)

Pre-packaged goods sold online must display on the product page:

- Manufacturer/packer/importer name and complete address.
- Country of origin (plus ability to search/filter imported goods by country of origin under Rule 6(10A)).
- Common/generic name, net quantity, MRP inclusive of all taxes, unit sale price (e.g. ₹/100g), and consumer care contact details.

### CCPA Dark Patterns Guidelines, 2023

Avoid all 13 prohibited patterns (considered unfair trade practices under the Consumer Protection Act, 2019), including:

- False urgency (fake "Only 2 left!" or looping countdown timers).
- Basket sneaking (silently adding insurance, charity donations or accessories to the cart).
- Confirmshaming (guilt-tripping "No, I hate saving money").
- Drip pricing (revealing mandatory platform/convenience/handling fees only at final payment).
- Forced action, subscription traps (making cancelling harder than subscribing), nagging, disguised ads, bait-and-switch, trick questions, interface interference, obstruction and SaaS billing traps.

### Reviews (BIS IS 19000:2022)

If the store displays customer reviews, follow transparent collection and moderation: tie "Verified buyer" badges only to delivered orders, publish both positive and negative genuine reviews without selective hiding, never generate fake seed reviews, and document moderation rules.

### Razorpay / payment gateway website activation and refund rules

Verified against Razorpay docs on 22 December 2026 ([business website details](https://razorpay.com/docs/payments/dashboard/account-settings/business-website-details/), [refunds](https://razorpay.com/docs/payments/refunds/)):

- Without approved live website/app details, Razorpay does not issue live API keys for site/app checkout (Dashboard Payment Links/Invoices work separately). It supports **1 main website + 5 additional websites**.
- Required links/uploads during KYC activation: live URL, **About us**, **Contact us**, **Pricing details** (in target currency), **Terms & conditions**, **Privacy policy**, **Refunds/Cancellation policy** (plus Shipping policy for goods), a **sample invoice** (PNG/JPG/PDF), and **test login credentials** if checkout sits behind login. Zero "Coming soon" pages.
- Refund realities: normal refunds take **5–7 working days** and **cannot be issued via API after 6 months**; instant refunds carry an extra fee and can fail at banks; **Razorpay does NOT reverse payment gateway fees or taxes on refunds**. Track refund states (`pending`, `processed`, `failed`) via `refund.processed` webhook + API response.
- **Test-environment hygiene:** never place live credentials, real funds or real customer data in test/staging environments.

## Admin panel features for a store

- Catalog & variant manager (SKU, stock, HSN, GST rate, MRP, sale price, images, country of origin, legal metrology fields, SEO).
- Low-stock alerts and inventory adjustment log (with reason).
- Order processing queue: filter by payment/fulfillment status, pack/ship/AWB label, invoice PDF download, credit note, partial/full refund.
- Coupon/discount manager with safety caps (prevent stacking if unintended, max discount cap).
- Customer directory with order history and data export/deletion support.
- Grievance/return ticket queue with timestamps.
- Payout & gateway reconciliation export (compare orders vs Razorpay/Stripe settlements and fees).

## How to verify

- [ ] Tampering with unit price, discount, shipping, GST or total in the checkout request has zero effect on the charged amount.
- [ ] Applying a coupon twice, past expiry, below minimum order, or past usage limit is rejected atomically.
- [ ] Concurrency test: two buyers ordering the last item (`stock = 1`) — exactly one order commits and stock never goes negative.
- [ ] Cancelling or refunding a paid order updates status, logs inventory movement and generates a credit note without mutating the original invoice.
- [ ] Duplicate or forged payment/shipping webhooks are ignored/rejected safely.
- [ ] GST invoice PDF contains all Rule 46 fields; intra-state splits CGST/SGST and inter-state shows IGST.
- [ ] Product page displays MRP, unit sale price, net quantity, country of origin and manufacturer/importer info where selling packaged goods.
- [ ] Checkout shows full all-inclusive price early (no drip pricing, no pre-ticked add-ons, no fake urgency timers).
- [ ] Required policy pages and Grievance Officer details are visible in the footer and working on mobile at 360 px.
