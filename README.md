# VEXA

Online shop for VEXA (Nairobi): jerseys, female wear, cosmetics and a nail spa, built as an interactive virtual fitting room.

| Folder | What it is |
| --- | --- |
| `frontend/` | Next.js + React + TypeScript + Tailwind (the website) |
| `backend/` | Node.js + Express + TypeScript + Prisma (the API) |
| `shared/` | Types and zod schemas used by both |
| `docs/` | [Analysis](docs/ANALYSIS.md) and [roadmap](docs/ROADMAP.md) |

The site is a port of the static design prototype and must look and behave exactly like it (D-01).

## Requirements

- Node.js 24 (`nvm use` reads `.nvmrc`)
- pnpm 11 (the version is pinned in `package.json`)
- Docker, for PostgreSQL and photo storage (from PR 5)

## Getting started

```bash
nvm use
pnpm install
pnpm dev
```

## Scripts (run from the root)

| Command | What it does |
| --- | --- |
| `pnpm dev` | Runs frontend and backend together |
| `pnpm build` | Builds every package |
| `pnpm typecheck` | TypeScript checks in every package |
| `pnpm test` | Tests in every package |
| `pnpm lint` | ESLint over the repo |
| `pnpm lint:fix` | ESLint, fixing what it can |
| `pnpm format` | Prettier, rewriting files |
| `pnpm format:check` | Prettier, check only |

## How we work

See [CONTRIBUTING.md](CONTRIBUTING.md): one PR per roadmap box, branch names like `feature/shared-package`, and the IDs each PR covers.
