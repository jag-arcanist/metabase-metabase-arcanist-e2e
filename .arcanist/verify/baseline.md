# Metabase Arcanist Baseline

- Boot with `docker compose -f docker-compose.arcanist.yml up --build`.
- Wait for `GET /api/health` to return 200.
- Authenticate by running `node scripts/arcanist-auth.mjs`; it creates the first admin on a fresh instance via `/api/setup`, or logs in via `/api/session` if setup is already complete.
- Use `/browse/databases` as the authenticated smoke route.
- DB-backed smoke evidence: `GET /api/user/current` and `GET /api/database` after auth.
