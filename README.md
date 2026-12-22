# Anima Counter

Web app to track Zeon, spells, life points and turns during Anima Beyond Fantasy sessions.

- Turn counter, Zeon pool, accumulation, regeneration and lost Zeon
- Personal grimoire with four levels per spell, a ready-to-cast list and maintained spells with their upkeep
- Several character profiles per account
- Light and dark theme, English and Spanish UI
- Accounts with JWT authentication, everything stored in PostgreSQL

Stack: Vue 3, Vite, Pinia and Vue Router in `frontend/`; Node.js and Express in `backend/`; PostgreSQL 15; nginx serves the build and proxies `/api/` to the backend.

## Production

```bash
cp .env.example .env    # set the passwords and JWT_SECRET
make prod-build         # docker compose up -d --build
```

| Service | Port | Variable |
|---|---|---|
| Frontend (nginx) | 80 | `APP_PORT` |
| Backend API | 3000 | `BACKEND_PORT` |
| PostgreSQL | 5432 | `DB_PORT` |

The compose file refuses to start without `JWT_SECRET`. All services have healthchecks; `docker compose ps` should show them `healthy`.

## Development

```bash
make dev-build          # docker compose -f docker-compose.dev.yml up --build
```

Backend with nodemon on 3000 (Node inspector on 9229), Vite with HMR on http://localhost:5173, PostgreSQL on 5432 and Adminer on http://localhost:8080. The dev compose has defaults for every variable, so no `.env` is needed.

The dev database is seeded with demo accounts `demo` / `demo123` and `testuser` / `test123` from `dev-seed/`. Production never loads them: `init-db/99-dev-seed.sh` only runs the seed when `/dev-seed` is mounted, which only the dev compose does.

`make help` lists every target (logs, shells, `db-shell`, `db-backup` into `backups/`, `db-restore FILE=...`, `db-reset`). Frontend lint: `cd frontend && npm run lint`. There is no test suite.

## Database

`init-db/` runs on the first start of an empty volume: `01-schema.sql`, then the numbered migrations. To apply a new migration to an existing database, run it by hand with `psql`.

On login the backend resets the combat state of every profile of the user (turn, accumulated and lost Zeon, ready-to-cast and maintained spells). Max Zeon, current Zeon, ACT, regeneration, life points and the grimoire persist.

## License

MIT, see [LICENSE.txt](LICENSE.txt). Anima Beyond Fantasy belongs to its publishers.
