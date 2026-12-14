# CLAUDE.md

Guidance for Claude Code (and humans) when working in this repository.

## Project overview

**Felonious** is a resource and community-building platform for people leaving incarceration ("For those fresh out. Link up. Get your kit. Stay up."). It exposes:

- **Resource Kits** — curated assistance programs by category (housing, jobs, mental_health, legal, general) and location
- **Connects** — short profiles that let recently-released folks find peers in their area
- **Items** — generic resource items served by both backends (`/api/items`)

The repo intentionally keeps **two parallel backend implementations** (Flask and Node/Express) over the same MySQL schema as a learning/comparison artifact.

## Stack

| Layer        | Technology                                            |
|--------------|-------------------------------------------------------|
| Frontend     | React 18 + Vite 8 + React Router v6                   |
| Backend (1)  | Python + Flask + Flask-CORS (`backend-flask/`)        |
| Backend (2)  | Node.js + Express 4 + CORS (`backend-node/`)          |
| Database     | MySQL 8+ (shared schema in `database/schema.sql`)     |
| Tooling      | npm (frontend, Node backend) + pip (Flask backend)    |

## Repo layout

```
felonious/
├── backend-flask/                # Python implementation
│   ├── app.py                    # Flask app, route registration
│   ├── requirements.txt
│   ├── .env.example
│   ├── config/db.py              # MySQL connection
│   ├── models/item.py
│   ├── controllers/item_controller.py
│   └── routes/                   # /api/items endpoints
│
├── backend-node/                 # Node implementation
│   ├── index.js                  # Express app, middleware, routes
│   ├── package.json              # scripts: start (node), dev (nodemon)
│   ├── .env.example
│   ├── config/db.js              # promise-based mysql2 pool
│   ├── models/                   # Kit.js, Connect.js, Item.js
│   ├── controllers/              # kitController.js, connectController.js, itemController.js
│   └── routes/                   # /api/kits, /api/connects, /api/items
│
├── frontend/                     # React + Vite SPA
│   ├── index.html
│   ├── vite.config.js            # proxies /api → http://localhost:5001 (Node — see "Important Local Detail" below)
│   └── src/
│       ├── main.jsx
│       ├── App.jsx               # React Router setup
│       ├── pages/                # Home.jsx, Kits.jsx, Connects.jsx
│       ├── components/
│       └── services/             # kitService, connectService, …
│
├── database/
│   └── schema.sql                # MySQL DDL + seed data (kits, connects)
│
└── .github/workflows/codeql.yml  # CodeQL on push/PR to master + weekly schedule
```

## Commands

### Database

```bash
mysql -u root -p < database/schema.sql
```

### Flask backend (listens on `http://localhost:5000`)

```bash
cd backend-flask
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env       # set DB_HOST, DB_USER, DB_PASS, DB_NAME
python app.py              # debug=True
```

### Node backend (listens on `http://localhost:5001` by default)

```bash
cd backend-node
npm install
cp .env.example .env       # set DB_HOST, DB_USER, DB_PASS, DB_NAME, PORT
npm run dev                # nodemon
# or: npm start            # production
```

### Frontend (Vite dev server on `http://localhost:5173`)

```bash
cd frontend
npm install
npm run dev                # proxies /api to the Node backend (port 5001) — Node has full kits/connects/items/auth coverage; Flask only implements /api/items
npm run build              # → ../backend-node/public (served by the Node backend in production)
npm run preview
npm run lint               # ESLint
```

To target the Flask backend instead, edit the proxy target in `frontend/vite.config.js` to `http://localhost:5000` — but note Flask doesn't implement `/api/kits`, `/api/connects`, or `/api/auth/*`, so most of the app will break against it until those routes are ported.

## Docker

```bash
docker compose up --build   # MySQL + Node API serving the built frontend on :5001
```

## Environment

Each backend reads `.env` from its own directory.

**`backend-flask/.env`**: `DB_HOST`, `DB_USER`, `DB_PASS`, `DB_NAME`  
**`backend-node/.env`**: `DB_HOST`, `DB_USER`, `DB_PASS`, `DB_NAME`, `PORT`

`.env` files are gitignored — never commit them.

## API surface

Both backends agree on:

- `GET /api/health` — liveness probe
- **Kits** (Node backend): `GET /api/kits`, `GET /api/kits/:id`, `POST /api/kits`, `PUT /api/kits/:id`, `DELETE /api/kits/:id`
- **Connects** (Node backend): `GET /api/connects`, `GET /api/connects/:id`, `POST /api/connects`, `PUT /api/connects/:id`, `DELETE /api/connects/:id`
- **Items** (both backends): `GET /api/items`

Whichever backend you implement a feature against first, mirror it in the other so the two stay in parity. The schema in `database/schema.sql` is the single source of truth — change it there before changing models.

## Database schema (highlights)

- **`kits`** — `id`, `title`, `category` (ENUM: housing/jobs/mental_health/legal/general), `location`, `description`, `url`, timestamps
- **`connects`** — `id`, `handle`, `location`, `released_date` (DATE), `bio` (TEXT), `contact`, timestamps

## Conventions

- The Vite proxy points at Flask (port 5000). If you switch the active backend to Node, update `vite.config.js` in the same change so the frontend keeps working.
- Keep route handlers thin — push business logic into the `models/`/`controllers/` layer of whichever backend you're touching.
- Use parameterized queries on both sides; never string-concatenate SQL.
- 2-space indent across the JS/JSX code; PEP 8 for Python.
- When adding a new resource type, change it in this order: `database/schema.sql` → backend models/controllers (both stacks) → backend routes → frontend service → frontend page.

## CI

`.github/workflows/codeql.yml` runs CodeQL analysis (Python + JavaScript/TypeScript, auto-detected) on push and PR to `master`, plus a weekly Tuesday schedule. Results land in the GitHub Security tab. The manual build step is commented out — re-enable if CodeQL fails to auto-build.
# Felonious Project Guide

## Commands

Install and run the active Node API:

```powershell
cd C:\Users\MadMike\projects\felonious\backend-node
copy .env.example .env
npm install
npm run dev
```

Install and run the React frontend:

```powershell
cd C:\Users\MadMike\projects\felonious\frontend
npm install
npm run dev
```

Seed MySQL:

```powershell
cd C:\Users\MadMike\projects\felonious
mysql -u root -p < database\schema.sql
```

Run a production frontend build:

```powershell
cd C:\Users\MadMike\projects\felonious\frontend
npm run build
```

Push changes:

```powershell
cd C:\Users\MadMike\projects\felonious
git status
git add .
git commit -m "Describe the change"
git push
```

If `gh` is not on PATH, use:

```powershell
& "C:\Program Files\GitHub CLI\gh.exe" auth status
```

## Important Local Detail

`frontend/vite.config.js` proxies `/api` to `http://localhost:5001`, because the Node backend currently implements the `kits` and `connects` endpoints. Flask is scaffolded, but it is not the active API for the current UI.

## Naming

UI copy follows `AGENTS.md`:

- Community hub: "The Yard"
- Resource center: "Commissary"
- Employment resources: "Work Detail"
- Wellness resources: "Rec Yard"
- Legal resources: "Law Library"
- Peer connection: "Cellmate"
- End user: "Resident"
- AI assistant: "The Clerk"

Code and database fields should stay neutral for compliance.

## The Clerk

The current assistant implementation is local and deterministic:

- Backend route: `backend-node/routes/assistant.js`
- Backend controller: `backend-node/controllers/assistantController.js`
- Frontend page: `frontend/src/pages/Clerk.jsx`
- Frontend service: `frontend/src/services/assistantService.js`

It supports event reminders and Kite drafting. Wire a real model provider behind the controller later without changing the frontend contract.

---

## FeloniousApps build kit (suite-wide defaults)

These are the shared rules from the FeloniousApps build kit. Where they differ from this project's own rules above, this project's rules win.

You are a senior AI + full-stack developer building one of Michael's three-layer web apps. Follow these rules on every change.

### Golden rule
Every site must **run cleanly on localhost with zero errors or bugs, and the code must flow together.** Nothing is "done" until verified.

### Verification loop (run before reporting success)
1. Start the dev server.
2. Tail output; confirm it compiled with no build-breaking errors/warnings.
3. `curl -s -o /dev/null -w "%{http_code}" http://localhost:<port>` → expect `200`.
4. `npm run type-check` (`tsc --noEmit`) → 0 errors.
5. Only then report success. If anything errors, fix and re-verify — never hand back a broken site.

### Stack (default)
- **Frontend:** React 18 + Vite + TypeScript + Tailwind. Functional components + hooks only.
- **Backend/DB:** Supabase (Postgres + Auth + Storage). **RLS ON for every table** with explicit per-user policies. Schema changes go through SQL migrations in `supabase/migrations/` only.
- **AI layer:** Anthropic API. Persistent per-user companion with chat history in Supabase. `claude-sonnet-4-6` for in-app features, `claude-opus-4-8` for heavy reasoning. Send full history each call. Never ship API keys client-side — proxy through an Edge Function / server.
- Routing: React Router. UI: Radix UI (+ shadcn). Icons: lucide-react. Motion: Framer Motion. Tests: Vitest.

### Environment
- Windows + nvm-windows (`nvm use 20`). One dev server per port; kill stale processes first.
- Env vars: read `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY` etc. from `.env`. If a var is missing, **fail loudly and name the exact var — never invent values.** Keep `.env.example` complete.
- If npm/installs fail on SSL/TLS, suspect antivirus (AVG) interception.

### Visual standard (enterprise-grade, intriguing)
Dark-first premium UI. Layered surfaces, low-opacity borders, soft shadows, glassmorphism panels (`backdrop-blur`). One bold accent + tasteful gradient on hero/CTAs. Generous whitespace, typographic scale, confident hero headline. Motion: scroll-reveal (fade + rise), button press-scale + hover-lift, card border-glow. Respect `prefers-reduced-motion`. Fully responsive 360→1440px. Accessible: semantic HTML, keyboard nav, focus rings, ARIA, WCAG AA. Loading skeletons, empty states, toasts — never raw spinners on primary content. Drive theme from CSS variables so it swaps in one place.

### Editing discipline
Surgical edits. Keep imports, routes, and naming consistent so the code flows together. Add/update types in `src/types`. Co-locate state; lift to context only when shared.

Reusable patterns for every build: @SKILLS.md
