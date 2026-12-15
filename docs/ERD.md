# VEXA database design (ERD)

PostgreSQL, built with Prisma in `backend/prisma/schema.prisma`. This file is the design; the Prisma schema must match it. If they differ, update this file in the same PR.

Diagrams are Mermaid: GitHub draws them, and so does the VS Code markdown preview.

**Visual diagram in the ERD Editor extension:** the same tables are in [erd/vexa-schema.sql](./erd/vexa-schema.sql). To draw them:

1. In VS Code, create a new file `docs/erd/vexa.erd.json` and open it (ERD Editor opens it).
2. Right-click the empty canvas, choose **Import**, then **schema.sql**, and pick `docs/erd/vexa-schema.sql`.
3. In the editor's settings, set the database to **PostgreSQL**. Arrange the tables, and the layout is saved in `vexa.erd.json`.

ERD.md, `vexa-schema.sql` and the Prisma schema must always agree (D-22). If you change a table in the ERD Editor, update the other two in the same PR.
IDs (`D-xx`, `R-xx`, `Q-xx`) are explained in [ANALYSIS.md](./ANALYSIS.md). Decision: D-22, D-23.

---

## Rules for every table (D-23)

| Rule | Why |
| --- | --- |
| Table names are plural snake_case (`products`, `order_items`) | `order` and `user` are reserved words in SQL |
| Primary key `id` is a `uuid` | Safe to show in URLs and logs, no guessing of counts |
| Anything in a URL also has a unique `slug` | Readable product links (R-02) |
| Money is an `int` in whole KES (`price_kes`) | No rounding errors; KES has no cents in practice |
| Times are `timestamptz`, stored in UTC, shown in Nairobi time | R-03 |
| Phone numbers stored as `+2547...` (E.164) | WhatsApp and SMS need it (R-04) |
| Every table has `created_at`; editable tables also `updated_at` | Tracing who changed what, and when |
| Orders and bookings copy names and prices at the time of sale | A later price change never rewrites history |

---

## 1. Catalogue (what is on the rail)

```mermaid
erDiagram
    departments ||--o{ categories : "has shelves"
    departments ||--o{ products : "sells"
    categories |o--o{ products : "groups"
    products ||--o{ options : "has"
    options ||--o{ option_values : "has"
    products ||--o{ variants : "sold as"
    variants ||--o{ variant_option_values : "is made of"
    option_values ||--o{ variant_option_values : "used in"
    products ||--o{ product_images : "shown with"
    option_values |o--o{ product_images : "photo for one value"
    departments ||--o| size_guides : "has"
    size_guides ||--o{ size_guide_rows : "has"

    departments {
        uuid id PK
        text slug UK "jerseys, female-wear, cosmetics, nail-spa"
        text name
        text noun "jersey, piece, product, design"
        int sort_order
    }
    categories {
        uuid id PK
        uuid department_id FK
        text slug "perfume, french, arsenal"
        text label
        int sort_order
    }
    products {
        uuid id PK
        uuid department_id FK
        uuid category_id FK "null when no shelf"
        text slug UK "used in the product URL"
        text name
        text description "notes or tag line"
        text alt_text "for the picture"
        int price_kes
        int duration_min "nail spa only"
        numeric stand_height "plinth items, 0 to 1"
        text swatch_hex "jersey kit colour"
        bool active
        int sort_order
        timestamptz created_at
        timestamptz updated_at
    }
    options {
        uuid id PK
        uuid product_id FK
        text label "Size, Shade, Volume, Colour, Shape"
        bool recolours "female wear live colour"
        int sort_order
    }
    option_values {
        uuid id PK
        uuid option_id FK
        text label "M, 50 ml, Ruby, Almond"
        text colour_hex "shades and colours"
        bool is_default
        int sort_order
    }
    variants {
        uuid id PK
        uuid product_id FK
        text sku UK
        int price_kes "null means product price"
        int stock_qty "null means not counted"
        bool active
    }
    variant_option_values {
        uuid variant_id PK, FK
        uuid option_value_id PK, FK
    }
    product_images {
        uuid id PK
        uuid product_id FK
        uuid option_value_id FK "null means all values"
        text role "stage, card, tile"
        text storage_key "path in R2 or MinIO"
        int width
        int height
        int sort_order
    }
    size_guides {
        uuid id PK
        uuid department_id FK, UK
        text_array columns "Chest, Length"
        text note
    }
    size_guide_rows {
        uuid id PK
        uuid size_guide_id FK
        text size "S, M, L"
        numeric_array measurements "one per column"
        int sort_order
    }
```

How the design data fits:

| Design | Stored as |
| --- | --- |
| Jersey clubs (Arsenal, Chelsea...) | `categories` of the jerseys department, so "the club's other kits" is the same category |
| Sizes S to XL | an option `Size` with values; one `variant` per size, each with its own `stock_qty` (R-06) |
| Female wear colours (Black, Cream, Gold...) | an option `Colour` with `recolours = true`; values carry `colour_hex` (Q-05) |
| Cosmetics ml / g and shades | an option `Volume` or `Shade`; a variant per value, price can differ per variant |
| Nail shapes (Almond, Square...) | an option `Shape`; `product_images.option_value_id` gives a photo per shape (Q-06) |
| `soldOut` in the design | no column: a product is sold out when all its active variants have `stock_qty = 0` |
| `h` (height on the plinth) | `products.stand_height` |

---

## 2. Shop settings (what Mary edits in admin)

```mermaid
erDiagram
    opening_hours {
        uuid id PK
        text scope "shop or nail_spa"
        int weekday "0 Sunday to 6 Saturday"
        time opens_at "Nairobi time"
        time closes_at "Nairobi time"
        bool closed
    }
    closed_dates {
        uuid id PK
        date day
        text scope "shop, nail_spa or both"
        text reason "public holiday"
    }
    delivery_zones {
        uuid id PK
        text name "Pick up, Nairobi CBD, Rest of Nairobi, Outside Nairobi"
        int price_kes
        text eta_text "same day, 1 to 3 days"
        int free_over_kes "null means never free"
        bool active
        int sort_order
    }
    settings {
        text key PK "shop, help, booking"
        jsonb value
        timestamptz updated_at
    }
```

`settings` holds what `SHOP` holds in the design, one row per key:

| key | value |
| --- | --- |
| `shop` | WhatsApp, phone, email, address, map link, socials, Till number |
| `help` | the help panel sections (ordering, delivery, paying, returns, hours) |
| `booking` | deposit amount (KES 500), number of nail chairs, slot length, how far ahead customers can book |

These tables stand alone on purpose: they are read by the booking and order logic, not joined.

---

## 3. People, orders and bookings

```mermaid
erDiagram
    users ||--o{ sessions : "signs in with"
    users ||--o| carts : "keeps"
    carts ||--o{ cart_items : "holds"
    variants ||--o{ cart_items : "in"
    users |o--o{ orders : "places"
    delivery_zones ||--o{ orders : "delivered to"
    orders ||--|{ order_items : "contains"
    variants |o--o{ order_items : "was"
    users |o--o{ bookings : "makes"
    products ||--o{ bookings : "design booked"
    option_values |o--o{ bookings : "shape chosen"
    orders ||--o{ payments : "paid by"
    bookings ||--o{ payments : "deposit paid by"
    orders ||--o{ notifications : "tells Mary"
    bookings ||--o{ notifications : "tells Mary"

    users {
        uuid id PK
        text role "customer or admin"
        text name
        text email UK "null allowed"
        text phone UK "+2547..., null allowed"
        text password_hash "argon2, null for Google only"
        text google_id UK
        jsonb preferences "saved sizes per department"
        timestamptz created_at
        timestamptz updated_at
    }
    sessions {
        text id PK
        uuid user_id FK
        jsonb data
        timestamptz expires_at
    }
    carts {
        uuid id PK
        uuid user_id FK, UK
        timestamptz updated_at
    }
    cart_items {
        uuid id PK
        uuid cart_id FK
        uuid variant_id FK
        int qty
    }
    orders {
        uuid id PK
        text number UK "VX-000123, shown to customer"
        uuid user_id FK "null for guests"
        text customer_name
        text phone "+2547..."
        uuid delivery_zone_id FK
        text delivery_address
        int subtotal_kes
        int delivery_kes
        int total_kes
        text status "new, confirmed, paid, out_for_delivery, delivered, cancelled"
        text payment_method "mpesa_till, cash, card, mpesa_stk"
        text notes
        timestamptz created_at
        timestamptz updated_at
    }
    order_items {
        uuid id PK
        uuid order_id FK
        uuid variant_id FK "null if variant later deleted"
        text product_name "copied at time of order"
        text option_text "Size M, Ruby"
        int unit_price_kes "copied at time of order"
        int qty
        int line_total_kes
    }
    bookings {
        uuid id PK
        text number UK "NB-000045"
        uuid product_id FK "the nail design"
        uuid shape_value_id FK "chosen shape"
        uuid user_id FK "null for guests"
        text customer_name
        text phone "+2547..."
        text design_name "copied at time of booking"
        int price_kes "copied at time of booking"
        timestamptz starts_at "UTC"
        timestamptz ends_at "UTC"
        text status "requested, confirmed, completed, cancelled, no_show"
        int deposit_kes
        bool deposit_paid
        text notes
        timestamptz created_at
        timestamptz updated_at
    }
    payments {
        uuid id PK
        uuid order_id FK "one of order or booking"
        uuid booking_id FK "one of order or booking"
        text provider "mpesa"
        text phone
        int amount_kes
        text status "pending, paid, failed"
        text checkout_request_id UK "from Daraja"
        text mpesa_receipt UK
        jsonb raw_callback
        timestamptz created_at
    }
    notifications {
        uuid id PK
        uuid order_id FK
        uuid booking_id FK
        text channel "sms or email"
        text recipient
        text template "new_order, new_booking"
        text status "queued, sent, failed"
        text error
        timestamptz sent_at
        timestamptz created_at
    }
```

Rules that the code (not only the diagram) must enforce:

- **No double booking (PR 29):** a new booking is saved inside a transaction that counts overlapping `requested` or `confirmed` bookings and refuses (`CONFLICT`) if the count reaches the number of nail chairs in `settings.booking`. Times must fall inside `opening_hours` and not on a `closed_dates` day.
- **Prices checked on the server (PR 31):** the order total is worked out from `variants` and `delivery_zones` in the database, never taken from the browser.
- **A payment belongs to exactly one** order or booking: a check constraint `(order_id is null) <> (booking_id is null)`. Same for `notifications`.
- **Stock (R-06):** placing an order lowers `variants.stock_qty` in the same transaction; it never goes below 0.

---

## 4. Which PR builds which table

| PR | Tables | IDs |
| --- | --- | --- |
| PR 5 | `departments`, `categories`, `products`, `options`, `option_values`, `variants`, `variant_option_values`, `product_images` | D-06, D-22, D-23 |
| PR 18 | `size_guides`, `size_guide_rows`, `opening_hours`, `closed_dates`, `delivery_zones`, `settings` | R-03, R-06 |
| PR 23 | fills `product_images.storage_key`, `width`, `height` from uploads | D-14 |
| PR 25 | `users`, `sessions` | D-15, R-09 |
| PR 29 | `bookings`, `notifications` | R-03, R-04, R-07 |
| PR 31 | `orders`, `order_items` | R-07, Q-02 |
| PR 34 | `carts`, `cart_items` | D-15 |
| PR 35 | `payments` | D-16, Q-03 |
