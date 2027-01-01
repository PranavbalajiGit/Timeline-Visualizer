# ChronoRoute Progress

Last updated: 2026-03-13 (Session 1 complete)

## Current status

- **Phase:** Phase 0 — Repository and engineering foundation
- **Current session:** Session 1 **complete** (code changes made; not committed yet)
- **Next session:** Session 2 — Phase 0: tooling, tests, docs skeleton, fixtures

## Git / commits

- Per user instruction: **do not commit until the user asks** after completing a session.
- When the user asks, commit on a **new branch** with the **user-specified number of commits** (future sessions target **7–8 commits per session**).
- **Do not create PRs or push unless explicitly asked** — the user opens PRs and merges into `main` manually.
- **Branch naming convention (standard developer style):** use `type/short-kebab-summary` — e.g. `feat/scaffold`, `feat/timeline-parser`, `feat/timeline-explorer`, `feat/video-export`, `fix/<bug>`, `chore/<task>`, `refactor/<topic>`, `docs/<topic>`. No session numbers or phase numbers.
- Session 1 committed on branch `feat/scaffold` as **6 commits**.

## Session checklist

- [x] Session 0 — Discovery & planning artifacts
- [x] Session 1 — Phase 0: scaffold frontend + backend
- [ ] Session 2 — Phase 0: tooling, tests, docs skeleton, fixtures
- [ ] Session 3 — Phase 1: canonical model + importer contracts
- [ ] Session 4 — Phase 1: legacy Google Timeline adapter
- [ ] Session 5 — Phase 1: current Google Timeline adapter + normalizer
- [ ] Session 6 — Phase 1: hardening, stats, and parse report
- [ ] Session 7 — Phase 2: API endpoints + upload UI shell
- [ ] Session 8 — Phase 2: import summary + journey list/filters
- [ ] Session 9 — Phase 2: basic 2D map (MapLibre) + provider abstraction
- [ ] Session 10 — Phase 2: polish + tests
- [ ] Session 11 — Phase 3: animation scene model (pure TS)
- [ ] Session 12 — Phase 3: 2D route animation (MapLibre)
- [ ] Session 13 — Phase 3: preview controls + overlays + tests
- [ ] Session 14 — Phase 4: FFmpeg render job backend
- [ ] Session 15 — Phase 4: frame capture/render integration
- [ ] Session 16 — Phase 4: export UI + e2e smoke
- [ ] Session 17 — Phase 5: Cesium globe no-token fallback
- [ ] Session 18 — Phase 5: 3D routes, marker, camera
- [ ] Session 19 — Phase 6: cinematic templates
- [ ] Session 20 — Phase 6: customization + attribution/credits
- [ ] Session 21 — Phase 7: hardening, privacy, performance
- [ ] Session 22 — Phase 7: final QA + release readiness

## What was done (Session 1)

- Created `frontend/` (React + TypeScript + Vite, lockfile `package-lock.json`).
  - Note: `npm create vite` scaffolded a vanilla TS template unexpectedly; converted cleanly to React + TS (`main.tsx`, `App.tsx`, `vite.config.ts` with `/api` proxy, strict `tsconfig.json`, Vitest config + smoke test).
- Created `backend/` (FastAPI + Pydantic + Uvicorn, `pyproject.toml`, `app/main.py`, `app/api/health.py`).
  - `/api/health` returns `{"status":"ok"}`; CORS restricted to configured local origins (`CORS_ORIGINS`).
  - Added `backend/tests/test_health.py`, `backend/requirements-dev.lock` (pinned from pip freeze).
  - Created local `backend/.venv` (gitignored) and installed dev dependencies including ruff/mypy/pytest/httpx.
- Added root `.gitignore` (covers `.env`, `node_modules/`, `.venv/`, caches, `renders/`, video outputs, `*.tsbuildinfo`) and `.env.example`.
- Added `docs/DEVELOPMENT.md` with Windows/Linux/macOS setup and verify commands.

## Verify results (Session 1)

- Frontend:
  - `npm run lint` (tsc --noEmit) -> passed
  - `npm run typecheck` -> passed
  - `npm run test` (vitest) -> passed (1 test)
  - `npm run build` -> passed
- Backend (via `backend/.venv/Scripts/python`):
  - `ruff check .` -> passed
  - `mypy app` -> passed (0 issues in 4 files)
  - `pytest -q` -> passed (1 test; 1 Starlette TestClient deprecation warning)
  - Live `uvicorn app.main:app --host 127.0.0.1 --port 8000` -> `GET /api/health` returned HTTP 200 `{"status":"ok"}`

## Decisions made

- See `docs/DECISIONS.md` and `docs/DEVELOPMENT.md` (proxy setup, CORS env, lint = tsc for now).
- Commit policy recorded above per user instruction.

## Blockers / open questions

- FFmpeg still **not installed on PATH** (not blocking until Phase 4; documented in `docs/DEVELOPMENT.md`).
- Frontend `npm audit` reports 3 dev-dependency vulnerabilities via vitest/tinypool transitive deps — revisit versions in Session 2.
- ESLint/Prettier not yet installed (currently `npm run lint` = `tsc --noEmit`); scheduled for Session 2.
- Starlette `TestClient` deprecation warning about `httpx` vs `httpx2` — monitor upstream FastAPI/Starlette compatibility.

## Next session (Session 2 — start here)

**Scope:** tooling, tests, docs skeleton, fixtures.
1. Add ESLint + Prettier (frontend) and formalize backend scripts (Makefile or PowerShell scripts in `scripts/`).
2. Expand initial tests (frontend render smoke if jsdom/testing-library chosen, backend health/404 checks).
3. Create docs skeleton files listed in README §12 (`ARCHITECTURE.md`, `DATA_MODEL.md`, `TIMELINE_FORMATS.md`, `ANIMATION_ENGINE.md`, `VIDEO_RENDERING.md`, `DATA_SOURCES_AND_LICENSES.md`, `PRIVACY_AND_SECURITY.md`, `TESTING.md`, `ROADMAP.md`).
4. Add synthetic Timeline fixtures under `fixtures/synthetic/`, `fixtures/legacy/`, `fixtures/current/` (no real personal data).
5. Run all verify commands, update `PROGRESS.md`, and do **not** commit unless instructed.

## Known limitations

- Only health endpoint and placeholder landing page exist.
- Frontend lint currently only type-checks (no ESLint rules yet).
- No Timeline parsing or map/rendering functionality yet.