# VEXA: analysis of the design and plan for the real build

Source design: `../vexa-prototype/` (static HTML/CSS/JS, no build step).
Target: Next.js + React + TypeScript frontend, Node.js + Express + TypeScript backend, PostgreSQL, object storage for photos.

**How to trace anything:** every decision has an ID `D-xx` (section 8), every requirement or gap an ID `R-xx` (section 9), every open question `Q-xx` (section 7) and every porting risk `W-xx` (section 6). Each PR in [ROADMAP.md](./ROADMAP.md) lists the IDs it delivers, and each ID here lists its PRs. To change a decision, do not delete it: mark it `Replaced by D-yy` and add the new one with its date.

---

## 0. Golden rule

**The website must look and behave exactly like the designs in `../vexa-prototype/`.** Same layout, colours, glass, light sweeps, rail physics, drag/wheel/keys, panels and wording, in light and dark, on phone, tablet and desktop.

How we keep to it:

- The interactive parts (room, rail, try-on sweep, WebGL recolour, plinth, shelves, bag, booking, help, sign-in) are **ported from the design's own JS and CSS**, keeping the same numbers (sizes, timings, easing, colours). We change the language (TypeScript + React), not the behaviour.
- Every Phase 1 PR is checked **side by side** with the design page before it is ticked.
- Tailwind and shadcn are tools to rebuild it, never a reason to change how it looks.

---

## 1. What the design is

VEXA is Mary's shop in Nairobi with four departments. Every page is a "virtual fitting room": a painted loft in the background, a model or a glass plinth in the middle, and a glass rail of cards you drag to "try on" items.

| Page | File | What stands in the middle | Main action | Data block |
| --- | --- | --- | --- | --- |
| Jerseys | `index.html` | Mannequin; jersey swaps in with a sweep of light | Add to bag | `JERSEYS` (10 items) |
| Female wear | `female-wear.html` | Model drawn with **WebGL**; garment recoloured live (garments are green in the photos) | Add to bag (with colour + size) | `PIECES` (18), `COLOURS` (6) |
| Cosmetics | `cosmetics.html` | Product on a glass plinth; shelves (Perfume, Body, Skincare, Makeup) + "See all" | Add to bag (size in ml/g or shade) | `PRODUCTS` (15), `SHELVES` |
| Nail spa | `nail-spa.html` | Hand on the plinth; shelves (French, Gel, Chrome, Art, Acrylic) | **Book** (day, time, name, phone, sent on WhatsApp) | `DESIGNS` (12), `SHAPES`, `HOURS` |

### Shared modules (`shared/`)

| Module | Job | In the real build becomes |
| --- | --- | --- |
| `shell.js/.css` | Top bar, footer, sign-in panel (not wired), bag, help panel, light/dark, `SHOP` details | Root layout + `<Header>`, `<Footer>`, `<HelpPanel>`, `<Bag>`, `<SignIn>`, theme provider; `SHOP` moves to the DB `settings` table |
| `fitting.js/.css` | Menu, rail physics, cards, product bar, sizes, size guide, search, add to bag. Clean config API (`VEXA.fittingRoom({...})`) | `<FittingRoom>` client component, with a `stage` prop per department |
| `room.js` | Painted room on a `<canvas>`, day/night palettes | `<Room>` client component |
| `display.js/.css` | Glass plinth, category shelves, "See all" panel | `<DisplayCounter>` client component |
| `logo.js/.svg` | Generated wordmark | Static SVG in `public/` or a React component |

**Good news:** the design is already split the way React wants it: one shared engine plus thin pages that pass in items and a "stage". That makes the port much easier.

### How the shop works today (no backend)
- **Bag** lives in `localStorage` (`vexa-bag`). "Order" opens WhatsApp with the list pre-filled.
- **Nail booking** builds a WhatsApp message; no slots are checked, so double booking is possible.
- **Sign-in** is a UI only ("opens when the shop goes live").
- **Theme** is stored in localStorage / `window.name` / `?theme=` (that triple fallback was only needed for the artifact viewer; in Next.js `next-themes` handles it).
- **Payments**: M-Pesa Till, arranged by Mary on WhatsApp.
- All prices, shop details, help text and pictures are **placeholders**.

### Pictures
- `img/` jerseys (`-lg` on mannequin, `-sm` on rail), `fw/` model + hanger cards, `cos/` cut-out products, `nails/` hands + fingertip cards. All `.webp`, cut out on transparent backgrounds.
- `tools/*.py` do the cutting, trimming, centring and enlarging by hand.
- **Bug found:** `nails/card-01.webp` is 0 bytes (empty file).
- Female wear depends on garments being **pure green** in the photo so the shader can recolour them. Mary's real stock photos will not be like that; this needs a decision (see Open questions).

---

## 2. Repo structure: one repo or two?

**Recommendation: one repo (a monorepo) with workspaces.**

Why it suits this project:
- You are one developer. One repo = one place to clone, one checklist, one PR history.
- Frontend and backend share **TypeScript types** (Product, Booking, Order). In a monorepo they live in one `shared/` folder and both sides import them, so the API and the UI can never disagree silently.
- A feature like "book a nail slot" touches DB + API + UI. In one repo that is **one PR**, which matches the checklist way of working.
- You can still **deploy them separately** (frontend to Vercel, API to Render/Railway/Fly). Monorepo is about code, not hosting.

Two repos only pays off when separate teams own each side or they ship on different schedules. Not the case here. Easy to split later if ever needed.

### Proposed layout

```
vexa-design/
|-- frontend/                # Next.js (App Router) + React + TypeScript + Tailwind
|   |-- app/                 # routes: / (jerseys), /female-wear, /cosmetics, /nail-spa, /admin/...
|   |-- components/          # shell/, fitting/, room/, display/, bag/, booking/
|   |-- lib/                 # api client, formatting (KES)
|   `-- public/              # fonts, logo, static images
|-- backend/                 # Express + TypeScript
|   |-- src/
|   |   |-- routes/          # products, bookings, orders, auth, uploads, settings
|   |   |-- services/        # business logic (availability, orders, storage)
|   |   |-- db/              # Prisma client
|   |   |-- middleware/      # auth, errors, validation
|   |   `-- index.ts
|   `-- prisma/              # schema.prisma, migrations, seed.ts
|-- shared/                  # types + zod schemas used by frontend and backend
|-- docs/                    # ANALYSIS.md (this file), ROADMAP.md (PR checklist)
|-- docker-compose.yml       # Postgres + MinIO (local S3) for development
|-- package.json             # workspaces + root scripts (dev, build, lint, typecheck)
|-- pnpm-workspace.yaml
`-- .github/workflows/ci.yml
```

---

## 3. Stack decisions (recommended defaults)

| Area | Choice | Reason |
| --- | --- | --- |
| Package manager | **pnpm** workspaces | Fast, strict, best monorepo support. (npm workspaces also fine.) |
| Frontend | Next.js (App Router), TypeScript | As requested. Pages are server-rendered for SEO; the fitting room parts are client components. |
| Styling | **Tailwind CSS** | Design colours, fonts and radii go into the Tailwind theme as CSS variables (light + dark). The few hand-tuned effects (glass blur, light sweep, beam gradient) stay as small custom classes in `globals.css`, since they are awkward to express as utilities. |
| UI components | **shadcn/ui** for the **admin pages** | The shop pages already have their own designed panels (bag, help, sign-in, booking), so they are ported exactly as designed. shadcn is used where there is no design yet: Mary's admin (tables, forms, calendar, dialogs). |
| Icons | **lucide-react** | Comes with shadcn. |
| Theme | **next-themes** | Light/dark on `<html>` with no flash; works with shadcn out of the box. Replaces the localStorage / `window.name` / `?theme=` logic. |
| State | **Zustand: the one state library for the whole project** | Every piece of shared client state is a Zustand store in `frontend/stores/` (bag, user session, admin lists), with `persist` where it must survive a reload (bag). Data from the backend is loaded by Server Components, or by actions inside a store, always through the API client (below). No Redux, no TanStack Query. Exception by design: the rail physics runs in `useRef` inside the fitting room, because 60 fps motion must not go through any store. |
| API client | **Axios**, one client in `frontend/lib/api.ts` | The only way the frontend talks to the backend. One Axios instance (base URL from `NEXT_PUBLIC_API_URL`, `withCredentials` for the session cookie, one error handler) and typed functions grouped by resource: `api.products.list()`, `api.bookings.create()`, `api.orders.create()`, `api.auth.login()`. Types come from `shared/`. Components and stores never call Axios or URLs directly. |
| Forms | **react-hook-form + zod** | shadcn's Form is built on them, and the zod schemas are shared with the API. |
| Backend | Express + TypeScript (`tsx` for dev) | As requested. |
| Validation | **zod** (schemas in `shared/`) | Same rules on client and server. |
| Database | PostgreSQL 16 | As requested. Docker locally. |
| ORM | **Prisma** | Easiest migrations, generated types, good docs. |
| Photo storage | **S3-compatible**: MinIO locally, **Cloudflare R2** in production | R2 has no download (egress) fees, which matters for an image-heavy shop. Cloudinary is the alternative if you want resizing/background removal as a service. |
| Image processing | `sharp` in the API on upload | Convert to webp, make `-lg` / `-sm` / card sizes, like the Python tools do now. |
| Auth | Sessions in an httpOnly cookie (e.g. `express-session` + Postgres store, or Lucia-style). Google sign-in later | Simple and secure for a shop. Admin (Mary) first, customers later. |
| Payments | WhatsApp + M-Pesa Till at launch; **M-Pesa Daraja (STK push)** as a later phase | Matches how the shop works today. |
| Hosting (later) | Web: Vercel. API: Render / Railway / Fly. DB: Neon or Supabase Postgres. Storage: R2 | All have free/cheap tiers. |

---

## 4. Data model

The full database design is in **[ERD.md](./ERD.md)**: diagrams, every column, the rules each table follows, and which PR builds which table (D-22, D-23).

In short:

- **Catalogue:** departments, categories (shelves and jersey clubs), products, options (Size, Shade, Colour, Shape), option values, variants (one per size or shade, each with its own stock, R-06), product images (a photo per shape or colour is possible, Q-06), size guides.
- **Shop settings:** opening hours, closed dates, delivery zones, settings (what `SHOP` holds in the design).
- **People and sales:** users, sessions, carts, orders and order items (prices copied at the time of sale), bookings, payments (M-Pesa), notifications to Mary (R-07).

---

## 5. Error handling (one format everywhere)

Every error the backend sends has the same shape, so the frontend handles all of them the same way.

### The format

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Please check the highlighted fields.",
    "fields": { "phone": "Enter a Kenyan phone number, e.g. 0712 345 678" }
  }
}
```

- `code`: fixed text the code can check (never changes wording).
- `message`: plain sentence that is safe to show the customer, in the same friendly tone as the design.
- `fields`: only for form errors; one message per field name.
- The type `ApiErrorBody` and the list of codes live in `shared/errors.ts`, used by both sides.

### Codes and status

| Code | HTTP | When |
| --- | --- | --- |
| `VALIDATION_ERROR` | 400 | Input failed the zod schema (fills `fields`) |
| `UNAUTHENTICATED` | 401 | Not signed in |
| `FORBIDDEN` | 403 | Signed in but not allowed (e.g. not admin) |
| `NOT_FOUND` | 404 | Product, booking or order does not exist |
| `CONFLICT` | 409 | Slot already booked, item sold out, email already used |
| `RATE_LIMITED` | 429 | Too many requests |
| `UPLOAD_INVALID` | 400 | Photo too big or wrong type |
| `INTERNAL_ERROR` | 500 | Anything unexpected (message is always generic) |

### Backend (Express)

- `AppError` class: `throw new AppError('CONFLICT', 'That time was just booked. Please pick another.')`.
- `validate(schema)` middleware: runs the zod schema and turns its issues into `VALIDATION_ERROR` with `fields`.
- One error middleware at the end of `index.ts` turns every error into the format above.
  Unknown errors become `INTERNAL_ERROR`; the real error and stack are **logged on the server only**, never sent to the browser.
- Async route errors reach the middleware automatically (Express 5, or a small `asyncHandler` wrapper).
- A `404` catch-all for unknown routes.

### Frontend

- The Axios client (`lib/api.ts`) has one response interceptor that turns any failed request into an `ApiError` (`code`, `message`, `fields`, `status`). No network or server down becomes `NETWORK_ERROR` with "Can't reach VEXA right now. Check your connection and try again."
- **Forms** (booking, sign-in, admin): `fields` are put on the inputs with react-hook-form `setError`, shown in the design's own error style.
- **Other errors** are shown with the design's existing message line in the panel (the `tell()` messages in the design), so no new UI is invented.
- **Pages**: Next.js `error.tsx` (something went wrong, with a Try again button) and `not-found.tsx`, both styled like the shell.
- Same zod schema checks the form in the browser first, so most mistakes never reach the server.

---

## 6. Things to watch in the port

- **W-01:** **Canvas and WebGL are browser-only.** `room.js`, the rail physics and the female-wear shader must run in `"use client"` components inside `useEffect`. Plan: port the existing JS almost as-is first (it works), then tidy into hooks. Don't rewrite the physics from scratch.
- **W-02:** **Theme flash.** `next-themes` sets the theme on `<html>` before paint. Canvas/WebGL parts read the current theme from its `useTheme()` hook to switch day/night.
- **W-03:** **Images.** Use `next/image` for rail cards and tiles; serve from R2 through a CDN domain.
- **W-04:** **Accessibility already done well** in the design (dialogs, focus return, Escape, 44 px targets). Keep the acceptance checklist in `SPEC-female-wear.md` as test cases.
- **W-05:** **Admin uploads need cut-outs.** Every product picture is a transparent cut-out. When Mary uploads a phone photo, something has to remove the background (a service like remove.bg / Cloudinary, or a manual step). Decide before building the admin.

---

## 7. Open questions for Mary / you

- **Q-01:** Who adds products after launch: Mary through an admin page, or you?
- **Q-02:** At launch, do orders stay **WhatsApp only**, or should orders also be saved in the DB (recommended: save, then hand off to WhatsApp)?
- **Q-03:** Online payment (M-Pesa STK push) at launch or later?
- **Q-04:** Customer accounts at launch, or admin-only first?
- **Q-05:** Female wear live recolour: keep it (needs specially prepared photos) or show real photos per colour?
- **Q-06:** Nail shapes: one photo per shape per design (the README lists this as a known gap)?
- **Q-07:** Hosting budget per month.
- **Q-08:** Background removal for Mary's uploads: paid service (remove.bg / Cloudinary) or a manual step? (see W-05)
- **Q-09:** How should Mary be notified of new orders and bookings: SMS, email or both? (see R-07)

---

## 8. Decision log

Status: **Agreed** = decided, **Proposed** = recommended, waiting for your yes. Never delete a row; replace it.

| ID | Date | Decision | Why | Status | PRs |
| --- | --- | --- | --- | --- | --- |
| D-01 | 2026-12-10 | The site looks and behaves exactly like the designs (section 0) | It is an interactive shop; the design is the spec | Agreed | 8-17, every page PR |
| D-02 | 2026-12-10 | One repo with `frontend/`, `backend/`, `shared/` folders | One developer, shared types, one PR per feature | Agreed | 1 |
| D-03 | 2026-12-10 | pnpm workspaces | Simple monorepo tooling | Proposed | 1 |
| D-04 | 2026-12-10 | Next.js (App Router) + React + TypeScript | Your chosen stack | Agreed | 3 |
| D-05 | 2026-12-10 | Node.js + Express + TypeScript backend | Your chosen stack | Agreed | 4 |
| D-06 | 2026-12-10 | PostgreSQL with Prisma | Your chosen DB; Prisma for easy migrations and types | Agreed (DB), Proposed (Prisma) | 5, 6 |
| D-07 | 2026-12-10 | Tailwind CSS for styling; glass and sweep effects as small custom classes | Your choice; must not change the look (D-01) | Agreed | 3, 8 |
| D-08 | 2026-12-10 | shadcn/ui only for admin pages; shop panels ported from the design | Shop panels are already designed (D-01) | Agreed | 25 |
| D-09 | 2026-12-10 | next-themes for light/dark | No flash, replaces the design's 3-way storage | Proposed | 8 |
| D-10 | 2026-12-10 | Zustand is the one state library; rail physics stays in `useRef` | One pattern; 60 fps motion must not re-render | Agreed | 3, 13 |
| D-11 | 2026-12-10 | Axios API client: every endpoint goes through `frontend/lib/api.ts` | One place to change routes and handle errors | Agreed | 3, and every API PR |
| D-12 | 2026-12-10 | react-hook-form + zod for forms; zod schemas shared with the backend | Same rules on both sides | Proposed | 2, 16 |
| D-13 | 2026-12-11 | One error format everywhere (section 5) | Frontend handles every error the same way | Agreed | 2, 3, 4 |
| D-14 | 2026-12-10 | Photos: MinIO locally, Cloudflare R2 in production, `sharp` for sizes | S3-compatible, no download fees | Proposed | 5, 22, 23 |
| D-15 | 2026-12-10 | Auth with session cookies; admin first, customers later | Simple and secure | Proposed | 25, 33 |
| D-16 | 2026-12-10 | At launch: WhatsApp + M-Pesa Till; Daraja STK push later | Matches how the shop works today | Proposed (see Q-03) | 35 |
| D-17 | 2026-12-10 | Personal project: commits as Sarah Wanjiru with personal email (repo-local git config); code repo `SarahWanjiru/vexa`; designs in their own private repo | Keep work and personal separate | Agreed | 1 |
| D-18 | 2026-12-11 | You run all git and GitHub actions yourself | Your control over the repo | Agreed | all |
| D-19 | 2026-12-11 | Docs use plain characters only (no em dashes or special symbols) | Your preference | Agreed | docs |
| D-20 | 2026-12-14 | Node.js 24 (`.nvmrc`), pnpm 11.8.0 pinned in `package.json`; TypeScript pinned to `~6.0` | Current Next.js needs Node 20+; typescript-eslint supports TypeScript up to 6.0 only (not 7) | Agreed | 1 |
| D-21 | 2026-12-14 | Prettier formats code only, not markdown | Table padding in the docs made very long lines and noisy diffs | Agreed | 1 |
| D-22 | 2026-12-14 | Database design lives in `docs/ERD.md` (Mermaid); the Prisma schema must match it, and both change in the same PR | One place to see the whole database | Agreed | 6, 18, 25, 29, 31, 34, 35 |
| D-23 | 2026-12-14 | Table rules: plural snake_case names, uuid ids, slugs for URLs, money as whole KES `int`, UTC `timestamptz`, phones as `+2547...`, prices copied into orders and bookings | Safe, traceable data (see ERD.md, Rules) | Proposed | 6 and every schema PR |
| D-24 | 2026-12-15 | Build `shared/` as PR 2, before the frontend and backend; it compiles to `dist/` so Next.js and Node can both import it | Frontend and backend use the error format and rules from day one | Agreed | 2 |
| D-25 | 2026-12-15 | Branch names are `<type>/<short-name>` (`feature/`, `fix/`, `chore/`, `docs/`), e.g. `feature/shared-package`; replaces the `pr-01-...` style in R-05 | Your preference | Agreed | all |

---

## 9. Requirements and gaps

Found after the first plan. Status: **Planned** = has a PR, **Open** = needs a decision first.

### Settle now (shape PR 1 to PR 4)

| ID | What | Approach | Status | PRs |
| --- | --- | --- | --- | --- |
| R-01 | Testing | Vitest for logic, Supertest for API routes, **Playwright** for clicking through pages and screenshot comparison against the design pages (automates D-01) | Planned | 2, 3, 4, 7, 17 |
| R-02 | A link per product | Each item gets its own URL (e.g. `/female-wear/satin-slip-dress`) that opens the rail on it, with a preview image when shared on WhatsApp/Instagram | Planned | 11, 12, 21 |
| R-03 | Time zone | Store times in UTC, always show Nairobi time (`Africa/Nairobi`) | Planned | 2, 18, 28 |
| R-04 | Phone numbers | Accept `07...`, `+254...`, `7...`; store as `+2547...` (needed for WhatsApp and SMS); one zod rule in `shared/` | Planned | 2, 16, 29 |
| R-05 | PR workflow | Branch names `feature/shared-package` (type folder + short name), one commit style, PR template with the design-match checkbox and the IDs it delivers | Planned | 1 |

### Backend phases

| ID | What | Approach | Status | PRs |
| --- | --- | --- | --- | --- |
| R-06 | Stock per size / shade | Stock count per option value, not only "sold out" per product | Planned | 18, 26 |
| R-07 | Mary gets notified | SMS (e.g. Africa's Talking) or email when an order or booking is saved, not only the WhatsApp handoff | Open (which channel?) | 29, 31 |
| R-08 | Site updates after admin edits | Next.js on-demand revalidation when Mary saves a change | Planned | 26, 27 |
| R-09 | Security basics | Helmet headers, CSRF protection for cookies, argon2 passwords, login rate limits, upload checks | Planned | 4, 23, 25 |
| R-10 | Logging | `pino` logger with request ids | Planned | 4 |

### Before launch

| ID | What | Approach | Status | PRs |
| --- | --- | --- | --- | --- |
| R-11 | Phones and mobile data | Page weight budget, phone-sized images, WebGL fallback tested on a low-end Android | Planned | 14, 17, 37 |
| R-12 | Kenya Data Protection Act 2019 | Privacy policy, collect only what is needed, a way to ask for deletion | Planned | 38 |
| R-13 | Legal pages | Terms, privacy, returns (returns text exists in the help panel) | Planned | 38 |
| R-14 | Analytics | Try-ons, add to bag, bookings, orders | Planned | 37 |
| R-15 | Domain and email | `vexa.co.ke`, a real `hello@` inbox | Planned | 36 |
