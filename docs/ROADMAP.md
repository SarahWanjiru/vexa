# VEXA build roadmap: PR checklist

One box = one PR. Tick it when merged. Each PR should leave the app running.

**Phase 1 rule:** a page PR is only ticked when it matches its design page in `../vexa-prototype/` side by side (light + dark, phone + desktop), including every interaction.

**Tracing:** `Covers:` lists the IDs each PR delivers. `D-xx` decisions, `R-xx` requirements, `W-xx` porting risks and `Q-xx` questions are all in [ANALYSIS.md](./ANALYSIS.md). Put the same IDs in the PR description and the commit body so any commit can be traced back.

---

## Phase 0: Foundation

- [x] **PR 1: Repo scaffold.** `git init`, pnpm workspaces (`frontend/`, `backend/`, `shared/`), root `tsconfig.base.json`, ESLint + Prettier, `.editorconfig`, `.gitignore`, `.nvmrc`, root README with how to run, PR template (design-match checkbox + IDs covered), branch and commit conventions. Covers: D-02, D-03, D-17, D-18, D-20, D-21, R-05.
- [ ] **PR 2: Shared package.** `shared/` with types + zod schemas + `errors.ts` (`ApiErrorBody`, error codes), plus shared rules for Kenyan phone numbers and Nairobi time, imported by frontend and backend. Vitest set up. Covers: D-12, D-13, R-01, R-03, R-04.
- [ ] **PR 3: Next.js app.** `frontend/` with App Router + TypeScript + Tailwind, Zustand + Axios installed, `lib/api.ts` client with `api.health()` and the error interceptor (`ApiError`), `error.tsx` + `not-found.tsx`, one placeholder page that shows the API status, Vitest set up, `pnpm dev` runs it. Covers: D-04, D-07, D-10, D-11, D-13, R-01.
- [ ] **PR 4: Express API.** `backend/` with TypeScript, `GET /health`, env config checked with zod, error format from ANALYSIS section 5 (`AppError`, `validate()` middleware, one error middleware, 404 catch-all), CORS for the web app, Helmet headers, `pino` request logging, Supertest set up with a `/health` test. Covers: D-05, D-13, R-01, R-09, R-10.
- [ ] **PR 5: Local services.** `docker-compose.yml` with Postgres + MinIO, `.env.example` for frontend and backend. Covers: D-06, D-14.
- [ ] **PR 6: Database.** Prisma in `backend/`, first schema (departments, categories, products, options, images), first migration, `GET /health` checks DB. Tables as in [ERD.md](./ERD.md) section 1. Covers: D-06, D-22, D-23.
- [ ] **PR 7: CI.** GitHub Actions: install, lint, typecheck, test, build on every PR. Covers: R-01.

## Phase 1: Port the design to Next.js (static data first)

- [ ] **PR 8: Design foundations.** Fonts (Outfit via `next/font`), logo, VEXA colours as CSS variables in the Tailwind theme, glass/sweep utility classes, light/dark with `next-themes`. Covers: D-01, D-07, D-09, W-02.
- [ ] **PR 9: Shell.** Root layout: top bar, menu, footer, help panel, floating WhatsApp, sign-in panel (UI only), all exactly as in the design. Shop details in one config file. Covers: D-01.
- [ ] **PR 10: Room.** `<Room>` canvas component with day/night. Covers: D-01, W-01.
- [ ] **PR 11: Fitting room engine.** `<FittingRoom>`: rail physics, cards, product bar, sizes, size guide, search. Same config shape as `VEXA.fittingRoom`. The address updates to the item on the rail, and opening an item's link puts it on. Covers: D-01, D-10, W-01, R-02.
- [ ] **PR 12: Jerseys page** (`/`) with mannequin stage and light sweep, one URL per jersey. Covers: D-01, R-02.
- [ ] **PR 13: Bag.** Client bag (localStorage), counter, bag drawer, "Order on WhatsApp" (Zustand store). Covers: D-01, D-10.
- [ ] **PR 14: Female wear page** with WebGL model and live recolour (+ fallback without WebGL, tested on a low-end Android). Covers: D-01, W-01, R-11, Q-05.
- [ ] **PR 15: Display counter + Cosmetics page.** Plinth, shelves, "See all", shades and sizes. Covers: D-01.
- [ ] **PR 16: Nail spa page + booking panel** (exactly as designed; still sends to WhatsApp; phone number checked with the shared rule). Covers: D-01, D-12, R-04.
- [ ] **PR 17: Design QA.** Run the acceptance checklist from `SPEC-female-wear.md` on all pages, 12 screen sizes, light + dark. Playwright click-through tests and screenshot comparison against each design page; page weight check on phone. Fix the empty `nails/card-01.webp`. Covers: D-01, R-01, R-11, W-04.

## Phase 2: Real data from the backend

- [ ] **PR 18: Full schema.** Colours, size guides, nail designs/shapes, opening hours, settings, delivery zones, stock per size/shade, times stored in UTC. Tables as in ERD.md section 2. Covers: D-22, R-03, R-06, Q-06.
- [ ] **PR 19: Seed.** Load today's placeholder data (JERSEYS, PIECES, PRODUCTS, DESIGNS, SHOP) into the DB. Covers: D-06.
- [ ] **PR 20: Catalogue API.** `GET /departments/:slug/products`, `GET /products/:slug`, `GET /settings`, all added to `lib/api.ts`. Covers: D-11.
- [ ] **PR 21: Frontend reads the API.** Pages fetch on the server (with caching/revalidation); static data files removed; each product link gets its share preview (title, price, image). Covers: D-11, R-02.

## Phase 3: Photo storage

- [ ] **PR 22: Storage service.** S3 client (MinIO locally, R2 in production), upload + public URL helpers. Covers: D-14.
- [ ] **PR 23: Image pipeline.** Upload endpoint with `sharp`: validate type/size, convert to webp, make stage/card/tile sizes, save `product_image` rows. Covers: D-14, R-09, W-03, W-05, Q-08.
- [ ] **PR 24: Move existing pictures** into storage via a script; frontend uses storage URLs. Covers: D-14, W-03.

## Phase 4: Admin (Mary)

- [ ] **PR 25: Admin auth.** shadcn/ui initialised for the admin. Login, session cookie, `admin` role, protected `/admin` routes on web and API, argon2 passwords, CSRF protection, login rate limit. `users` and `sessions` tables. Covers: D-08, D-15, D-22, R-09, Q-01.
- [ ] **PR 26: Products admin.** List, create, edit, stock per size, reorder, upload pictures; the shop pages refresh on save. Covers: D-08, R-06, R-08.
- [ ] **PR 27: Shop settings admin.** Shop details, help text, delivery prices, opening hours; the shop pages refresh on save. Covers: D-08, R-08.

## Phase 5: Nail bookings

- [ ] **PR 28: Availability API.** Free slots from opening hours, design duration and existing bookings, in Nairobi time. Covers: R-03.
- [ ] **PR 29: Create booking.** Saved in DB (no double booking), Mary notified, then WhatsApp handoff. `bookings` and `notifications` tables. Covers: D-22, R-04, R-07, Q-09.
- [ ] **PR 30: Bookings admin.** Calendar/list, confirm, cancel, move. Covers: D-08.

## Phase 6: Orders and customer accounts

- [ ] **PR 31: Orders saved.** The bag is sent to `POST /orders` (prices checked on the server), Mary notified, then handed off to WhatsApp with the order number. `orders` and `order_items` tables. Covers: D-22, R-07, Q-02, Q-09.
- [ ] **PR 32: Orders admin.** List, status (new, confirmed, paid, delivered). Covers: D-08.
- [ ] **PR 33: Customer accounts.** Sign up / sign in, Google sign-in. Covers: D-15, Q-04.
- [ ] **PR 34: Saved bag, sizes and order/booking history** for signed-in customers. `carts` and `cart_items` tables. Covers: D-10, D-15, D-22.

## Phase 7: Payments (optional, decide first)

- [ ] **PR 35: M-Pesa Daraja STK push** for orders and the KES 500 nail deposit, with callback handling. `payments` table. Covers: D-16, D-22, Q-03.

## Phase 8: Launch

- [ ] **PR 36: Production setup.** Hosting (web, API, DB, R2), env secrets, custom domain `vexa.co.ke`, HTTPS, `hello@` inbox. Covers: R-15, Q-07.
- [ ] **PR 37: Quality.** SEO metadata, sitemap, error tracking, rate limiting, DB backups, analytics, final page weight check. Covers: R-11, R-14.
- [ ] **PR 38: Real content.** Mary's prices, shop details, help text, Till number and photos replace every placeholder. Privacy policy, terms and returns pages (Kenya Data Protection Act). Covers: R-12, R-13.
