# Blueprint: e-commerce store

D2C physical brands, boutiques, local retail delivery, digital downloads, curated catalogs. First evaluate Shopify India / Medusa vs custom build in Phase 2 (`27-ecommerce.md`).

## Interfaces

- Public storefront: home, collection/category pages (server filters/sort/country-of-origin filter), search, product detail (variants, MRP, unit price, stock, reviews), cart, checkout, order confirmation/tracking, policy pages (shipping, return/refund, cancellation, privacy, terms, grievance officer).
- Customer portal (`/account`): orders, live tracking, download GST invoice PDF, request return/cancel, saved addresses, review purchased items.
- Admin panel (`/admin`): products & variants (SKU, stock, HSN, GST, Legal Metrology fields), inventory adjustment ledger, order fulfillment queue (pack/ship/AWB), coupons, returns/credit notes/refunds, review moderation, grievance tickets, customer directory, reconciliation export.

## Roles

- Visitor: browse, search, guest cart/checkout (if allowed).
- Customer: own orders, addresses, returns, invoices, verified reviews.
- Operations/Staff: pack/ship orders, update tracking, handle support tickets (no refunds above threshold or catalog pricing/roles).
- Admin (client): pricing, stock, coupons, refunds, invoices, staff, settings, exports.

## Core tables

- `products`, `product_variants` (`sku` unique, `price_minor`, `mrp_minor`, `stock check >= 0`, `hsn_code`, `gst_rate_bp`, `country_of_origin`, manufacturer/importer fields).
- `carts`, `cart_items`, `coupons` (atomic usage count), `addresses`.
- `orders` (financial-year sequential invoice number, separate `payment_status` and `fulfillment_status`, address snapshots, tax breakdown), `order_items` (full snapshots).
- `inventory_movements` (immutable ledger), `payments`, `refunds`, `credit_notes`, `shipments`, `reviews` (`verified_purchase` FK to delivered order), `grievance_tickets`, `audit_logs`.

## Critical workflows and edge cases

- Server computes ALL prices, discounts, shipping, GST (CGST+SGST vs IGST) and total.
- Atomic stock deduction / hold TTL release (`UPDATE ... WHERE stock >= qty`).
- Payment captured via verified idempotent webhook only (never client redirect).
- COD controls (phone/OTP check, pincode serviceability, max cap, RTO tracking).
- Partial cancellations & refunds generate credit notes (never mutate issued GST invoices).
- Chargeback/dispute evidence retention (acceptance log, AWB, delivery proof).
- CCPA Dark Patterns audit (zero fake urgency, zero basket sneaking, zero drip pricing).
- Razorpay live activation site-requirements checklist complete.

## Key guides to open

`19`, `25`, `27`, `30`, `31`, `32`, `33`, `35`, `38`.
