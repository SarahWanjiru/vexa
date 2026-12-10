# VEXA build roadmap: PR checklist

One box = one PR. Tick it when merged. Each PR should leave the app running.

**Phase 1 rule:** a page PR is only ticked when it matches its design page in `../vexa/` side by side (light + dark, phone + desktop), including every interaction.
Details and reasons are in [ANALYSIS.md](./ANALYSIS.md).

---

## Phase 0: Foundation

- [ ] **PR 1: Repo scaffold.** `git init`, pnpm workspaces (`frontend/`, `backend/`, `shared/`), root `tsconfig.base.json`, ESLint + Prettier, `.editorconfig`, `.gitignore`, `.nvmrc`, root README with how to run.
- [ ] **PR 2: Next.js app.** `frontend/` with App Router + TypeScript + Tailwind, Zustand + Axios installed, `lib/api.ts` client with `api.health()`, one placeholder page that shows the API status, `pnpm dev` runs it.
- [ ] **PR 3: Express API.** `backend/` with TypeScript, `GET /health`, env config checked with zod, error handler, CORS for the web app, request logging.
- [ ] **PR 4: Local services.** `docker-compose.yml` with Postgres + MinIO, `.env.example` for frontend and backend.
- [ ] **PR 5: Database.** Prisma in `backend/`, first schema (departments, categories, products, options, images), first migration, `GET /health` checks DB.
- [ ] **PR 6: Shared package.** `shared/` with types + zod schemas, imported by frontend and backend.
- [ ] **PR 7: CI.** GitHub Actions: install, lint, typecheck, build on every PR.

## Phase 1: Port the design to Next.js (static data first)

- [ ] **PR 8: Design foundations.** Fonts (Outfit via `next/font`), logo, VEXA colours as CSS variables in the Tailwind theme, glass/sweep utility classes, light/dark with `next-themes`.
- [ ] **PR 9: Shell.** Root layout: top bar, menu, footer, help panel, floating WhatsApp, sign-in panel (UI only), all exactly as in the design. Shop details in one config file.
- [ ] **PR 10: Room.** `<Room>` canvas component with day/night.
- [ ] **PR 11: Fitting room engine.** `<FittingRoom>`: rail physics, cards, product bar, sizes, size guide, search. Same config shape as `VEXA.fittingRoom`.
- [ ] **PR 12: Jerseys page** (`/`) with mannequin stage and light sweep.
- [ ] **PR 13: Bag.** Client bag (localStorage), counter, bag drawer, "Order on WhatsApp".
- [ ] **PR 14: Female wear page** with WebGL model and live recolour (+ fallback without WebGL).
- [ ] **PR 15: Display counter + Cosmetics page.** Plinth, shelves, "See all", shades and sizes.
- [ ] **PR 16: Nail spa page + booking panel** (exactly as designed; still sends to WhatsApp).
- [ ] **PR 17: Design QA.** Run the acceptance checklist from `SPEC-female-wear.md` on all pages, 12 screen sizes, light + dark. Fix the empty `nails/card-01.webp`.

## Phase 2: Real data from the backend

- [ ] **PR 18: Full schema.** Colours, size guides, nail designs/shapes, opening hours, settings, delivery zones.
- [ ] **PR 19: Seed.** Load today's placeholder data (JERSEYS, PIECES, PRODUCTS, DESIGNS, SHOP) into the DB.
- [ ] **PR 20: Catalogue API.** `GET /departments/:slug/products`, `GET /products/:slug`, `GET /settings`.
- [ ] **PR 21: Frontend reads the API.** Pages fetch on the server (with caching/revalidation); static data files removed.

## Phase 3: Photo storage

- [ ] **PR 22: Storage service.** S3 client (MinIO locally, R2 in production), upload + public URL helpers.
- [ ] **PR 23: Image pipeline.** Upload endpoint with `sharp`: validate type/size, convert to webp, make stage/card/tile sizes, save `product_image` rows.
- [ ] **PR 24: Move existing pictures** into storage via a script; frontend uses storage URLs.

## Phase 4: Admin (Mary)

- [ ] **PR 25: Admin auth.** shadcn/ui initialised for the admin. Login, session cookie, `admin` role, protected `/admin` routes on web and API.
- [ ] **PR 26: Products admin.** List, create, edit, sold out, reorder, upload pictures.
- [ ] **PR 27: Shop settings admin.** Shop details, help text, delivery prices, opening hours.

## Phase 5: Nail bookings

- [ ] **PR 28: Availability API.** Free slots from opening hours, design duration and existing bookings.
- [ ] **PR 29: Create booking.** Saved in DB (no double booking), then WhatsApp handoff to Mary.
- [ ] **PR 30: Bookings admin.** Calendar/list, confirm, cancel, move.

## Phase 6: Orders and customer accounts

- [ ] **PR 31: Orders saved.** The bag is sent to `POST /orders` (prices checked on the server), then handed off to WhatsApp with the order number.
- [ ] **PR 32: Orders admin.** List, status (new, confirmed, paid, delivered).
- [ ] **PR 33: Customer accounts.** Sign up / sign in, Google sign-in.
- [ ] **PR 34: Saved bag, sizes and order/booking history** for signed-in customers.

## Phase 7: Payments (optional, decide first)

- [ ] **PR 35: M-Pesa Daraja STK push** for orders and the KES 500 nail deposit, with callback handling.

## Phase 8: Launch

- [ ] **PR 36: Production setup.** Hosting (web, API, DB, R2), env secrets, custom domain, HTTPS.
- [ ] **PR 37: Quality.** SEO metadata, sitemap, error tracking, rate limiting, DB backups.
- [ ] **PR 38: Real content.** Mary's prices, shop details, help text, Till number and photos replace every placeholder.
