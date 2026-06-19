# Arcanist Notes

## Build and run

- Runtime entry: `docker compose -f docker-compose.arcanist.yml up --build`
- App URL: `http://127.0.0.1:3100`
- Auth for screenshots/runtime validation: `node scripts/arcanist-auth.mjs`
- Ready check: `GET /api/health`

## Verification

- Onboarding/config verification: `bash .arcanist/verify/validate-onboarding.sh`
- Frontend CI uses Bun. Common commands from repo docs:
  - `bun run lint-eslint-pure`
  - `bun run type-check-pure`
  - `bun run test-unit`
- Backend tests: use `./bin/test-agent`, not `clj -X:dev:test`
- Backend CI also runs `./bin/mage kondo`, `./bin/mage cljfmt-all --force-check`, `clojure -M:ee:drivers:check`, and the backend workflow matrix in `.github/workflows/backend.yml`

## Repo gotchas

- `scripts/arcanist-runtime-start.sh` runs `bun run dev-ee`, so the first boot is much slower than steady-state boots.
- First boot also needs Maven access to the OpenSAML repository at `https://build.shibboleth.net/nexus/content/repositories/releases/`; if that host is blocked, backend and CLJS startup fail before Metabase serves traffic.
- The Arcanist runtime uses an H2 app DB at `/tmp/metabase-arcanist/metabase`; the first authenticated session must create the initial admin through `/api/setup`.
- `docker-compose.arcanist.yml` maps host `3100` to container `3000` to avoid the repo's default local dev port.
- This repo's PR template already exists at `.github/PULL_REQUEST_TEMPLATE.md`; Arcanist points to it directly.

## Instruction index

- `CLAUDE.md` — "Metabase Development Guide": repo-wide guidance, especially Clojure test runner preferences and tool selection.
- `frontend/CLAUDE.md` — "Working in /frontend": frontend stack, styling, TypeScript, and test expectations.
- `frontend/src/metabase/documents/CLAUDE.md` — document editor subtree guidance for custom Tiptap nodes, resize wrappers, and drag-and-drop constraints.
