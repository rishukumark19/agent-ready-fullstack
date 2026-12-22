# Blueprint: restaurant, cafe and food ordering

Dine-in restaurants, cafes, bakeries, sweet shops, cloud kitchens, catering businesses.

## Interfaces

- Public site: home, mobile-first digital menu (veg/non-veg/vegan/allergen tags, prices inclusive/exclusive clarified), gallery, branch locations/hours/map, table reservation form, optional direct ordering/pickup checkout, catering enquiry, legal pages (with FSSAI number!).
- Kitchen / Front-of-house workspace (`/staff`): live incoming orders board (accept, preparing, ready, out for delivery, completed) or today's table reservations + quick walk-in.
- Admin panel (`/admin`): menu items, categories, modifiers/add-ons, **86 / instant out-of-stock toggle**, opening hours & holidays, delivery zones/radii (PostGIS or pincode list), prep-time ETA, coupons, orders & GST/receipt prints, customer reviews link.

## Roles

- Visitor: browse menu, reserve table, place order.
- Staff / Kitchen: accept/update live orders & table reservations, toggle item sold out.
- Admin (owner): menu, prices, hours, zones, promos, refunds, reports, staff.

## Core tables

- `locations` (address, phone, `timezone`, opening hours, delivery radius, `fssai_license`), `menu_categories`, `menu_items` (`diet_type`, `allergens`, `price_minor`, `gst_rate_bp`, `available`), `modifier_groups` / `modifiers`.
- `orders` (pickup/delivery/dine-in, separate payment & kitchen statuses, prep ETA, delivery address + fee, tip optional & un-ticked, **no hidden service charge!**), `order_items` (price & modifier snapshots).
- `table_reservations` (party size, table capacity, `26-booking-and-scheduling.md`).

## Critical workflows and edge cases

- **Auto-pause orders outside kitchen hours** + emergency "Busy / Pause online orders for 30 min" button in `/staff`!
- **Realtime order alerts** (Supabase Realtime or polling + audio chime with user-gesture unlock) so kitchen never misses a paid order; alert owner if an order stays unaccepted > 3 min.
- **FSSAI & CCPA compliance:** display 14-digit FSSAI license number in footer, digital menu and printed receipts/invoices. No mandatory default service charge (`38-sector-rules-and-regulated-industries.md`).
- **Menu speed on mobile 4G:** fast HTML menu (NEVER force users to download a 15 MB PDF menu just to read prices!).
- **Allergens & food photos:** accurate FSSAI Labelling & Display Regulations 2020 symbols (**green filled circle in green square** for veg; **brown filled triangle in brown square** for non-veg, including **egg**, with optional `"Contains Egg"` text when egg is the only non-veg ingredient — the old 2011 brown circle was replaced for color-blind accessibility!), allergen notices, licensed/real food photos.
- **Third-party links vs direct:** link Swiggy/Zomato honestly if client uses them; direct WhatsApp ordering (`wa.me`) is a great lean v1 alternative before building custom delivery dispatch!

## Key guides to open

`12`, `13`, `14`, `19`, `25`, `26`, `27`, `30`, `31`, `35` (kitchen slip print), `38`.
