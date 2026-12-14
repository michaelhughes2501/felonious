# Felonious

Resource and community platform for people coming home ("For those fresh out. Link up. Get your kit. Stay up.").
React + Vite frontend, Node/Express API (active) and a Flask API (scaffold), over one MySQL schema in `database/schema.sql`.
See `CLAUDE.md` for the full layout and conventions.

## Quick start (Docker)

```bash
docker compose up --build   # MySQL (schema + sample rows) + API serving the built app on http://localhost:5001
```

Optional settings (`ANTHROPIC_API_KEY` for The Clerk, Google OAuth for `/integrations`) go in `backend-node/.env`.
Behind a TLS-intercepting proxy or antivirus, add `--secret id=ca,src=/path/to/ca.crt` to `docker build`.

## Without Docker

```bash
mysql -u root -p < database/schema.sql        # safe to re-run
npm install
cp backend-node/.env.example backend-node/.env  # DB_*, JWT_SECRET
npm run dev:node                              # API on :5001
npm run dev:frontend                          # Vite on :5173, proxies /api to :5001
```

MySQL 8+ connects with `caching_sha2_password`: set `DB_SSL=true` for a managed host, or
`DB_ALLOW_PUBLIC_KEY_RETRIEVAL=true` on a trusted local network.

## Release readiness

| Check | Status |
|---|---|
| Shared authentication and permissions | ✅ Live on MySQL 8.4: signed out / forged JWT 401, wrong password 401. Items had no ownership at all (any member could edit or delete any item); they now record `created_by` and other members get 403, like kits and connects. |
| Database migrations applied and tested | ✅ `schema.sql` failed on MySQL at line 57 (`ADD COLUMN IF NOT EXISTS` is MariaDB-only), so the sample rows never loaded. It now applies twice cleanly, upgrades an older database (adds `created_by` + foreign keys), and doesn't duplicate sample rows. |
| AI gateway and provider fallback | ✅ The Clerk answers from its built-in replies with no key and with a rejected key (401 from Anthropic is caught). The chat route had no rate limit; it now allows 20 requests/min per IP (429 after). |
| Agent tool permissions | ✅ The Clerk only drafts text and reminders; it calls no tools. |
| Project-specific workflows | ✅ Register/login, kits, connects, items, Clerk; Flask `/api/health` and `/api/items` on the same database. |
| Required CI checks | ✅ locally — `node.js.yml`: lint + build, schema applied twice on MySQL, Compose HTTP 200 checks. GitHub Actions can't start while the account is billing-locked. |
| Security and dependency scans | ✅ Production dependencies: 0 vulnerabilities. One moderate advisory remains in `nodemon` (dev only, via `minimatch` 10; the fix is a major version nodemon doesn't accept). Flask ran with `debug=True` (Werkzeug debugger = remote code execution if reachable); now off unless `FLASK_DEBUG=1`. |
| Docker images build | ✅ Image runs as `node` with a healthcheck; `docker compose up` returns 200 on `/`, `/kits`, `/api/health`, `/api/kits` (5 sample kits) and registers a member. |
| Backups and restoration | ➖ Use `mysqldump` against your MySQL host; not exercised here. |
| Production deployment health checks | ➖ No deployment target is configured in this repo. |
| No unresolved critical/high defects | ✅ None open after the fixes above. |
| Documentation | ✅ This README, `CLAUDE.md`, `backend-node/.env.example`. |
