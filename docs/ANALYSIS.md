# VEXA: analysis of the design and plan for the real build

Source design: `../vexa-prototype/` (static HTML/CSS/JS, no build step).
Target: Next.js + React + TypeScript frontend, Node.js + Express + TypeScript backend, PostgreSQL, object storage for photos.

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
|---|---|---|---|---|
| Jerseys | `index.html` | Mannequin; jersey swaps in with a sweep of light | Add to bag | `JERSEYS` (10 items) |
| Female wear | `female-wear.html` | Model drawn with **WebGL**; garment recoloured live (garments are green in the photos) | Add to bag (with colour + size) | `PIECES` (18), `COLOURS` (6) |
| Cosmetics | `cosmetics.html` | Product on a glass plinth; shelves (Perfume, Body, Skincare, Makeup) + "See all" | Add to bag (size in ml/g or shade) | `PRODUCTS` (15), `SHELVES` |
| Nail spa | `nail-spa.html` | Hand on the plinth; shelves (French, Gel, Chrome, Art, Acrylic) | **Book** (day, time, name, phone, sent on WhatsApp) | `DESIGNS` (12), `SHAPES`, `HOURS` |

### Shared modules (`shared/`)

| Module | Job | In the real build becomes |
|---|---|---|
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
|---|---|---|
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

## 4. Data model (first draft)

- **department**: jerseys, female-wear, cosmetics, nail-spa
- **category** (the "shelves"): belongs to a department (Perfume, Body, French, Gel...)
- **product**: name, slug, price (KES, integer), description/tag, department, category, sold_out, sort_order, active
- **product_option**: label (Size / Shade / Volume) + values (S to XL, 30/50/100 ml, Ruby/Berry...), optional colour hex per value
- **product_image**: product, role (`stage` / `card` / `tile`), optional variant (shape or colour), storage key, width, height
- **colour** (female wear recolour palette)
- **size_guide**: per department, columns and rows
- **nail_design**: extends product with duration (minutes) and default shape; **nail_shape**
- **opening_hours** + **closed_dates** (public holidays)
- **booking**: design, shape, start time, end time, customer name, phone, status (requested / confirmed / cancelled), deposit paid
- **user**: customer or admin, name, phone, email, password hash / Google id
- **order** + **order_item**: snapshot of name, option, price, qty; status; delivery zone
- **delivery_zone**: CBD / rest of Nairobi / outside Nairobi, price
- **settings**: shop details and help text (what `SHOP` holds today), so Mary can edit them without a deploy

---

## 5. Things to watch in the port

1. **Canvas and WebGL are browser-only.** `room.js`, the rail physics and the female-wear shader must run in `"use client"` components inside `useEffect`. Plan: port the existing JS almost as-is first (it works), then tidy into hooks. Don't rewrite the physics from scratch.
2. **Theme flash.** `next-themes` sets the theme on `<html>` before paint. Canvas/WebGL parts read the current theme from its `useTheme()` hook to switch day/night.
3. **Images.** Use `next/image` for rail cards and tiles; serve from R2 through a CDN domain.
4. **Accessibility already done well** in the design (dialogs, focus return, Escape, 44 px targets). Keep the acceptance checklist in `SPEC-female-wear.md` as test cases.
5. **Admin uploads need cut-outs.** Every product picture is a transparent cut-out. When Mary uploads a phone photo, something has to remove the background (a service like remove.bg / Cloudinary, or a manual step). Decide before building the admin.

---

## 6. Open questions for Mary / you

1. Who adds products after launch: Mary through an admin page, or you?
2. At launch, do orders stay **WhatsApp only**, or should orders also be saved in the DB (recommended: save, then hand off to WhatsApp)?
3. Online payment (M-Pesa STK push) at launch or later?
4. Customer accounts at launch, or admin-only first?
5. Female wear live recolour: keep it (needs specially prepared photos) or show real photos per colour?
6. Nail shapes: one photo per shape per design (the README lists this as a known gap)?
7. Hosting budget per month.
