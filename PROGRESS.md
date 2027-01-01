# ChronoRoute Progress

Last updated: 2027-01-01 (Session 2 complete)

## Current status

- **Phase:** Phase 0 — Repository and engineering foundation (**all Phase 0 acceptance criteria met**)
- **Current session:** Session 2 **complete** (changes made in working tree; not committed yet)
- **Next session:** Session 3 — Phase 1: canonical model + importer contracts

## Git / commits

- Per user instruction: **do not commit until the user asks** after completing a session.
- When the user asks, commit on a **new branch** with the **user-specified number of commits** (future sessions target **7–8 commits per session**).
- **Do not create PRs or push unless explicitly asked** — the user opens PRs and merges into `main` manually.
- **Branch naming convention (standard developer style):** `type/short-kebab-summary` (`feat/...`, `fix/...`, `chore/...`, `refactor/...`, `test/...`, `docs/...`). No session numbers or phase numbers.
- Session 1 is on branch `feat/scaffold` (6 commits; pushed to `origin/feat/scaffold` by user; `main` is still at `225b35b` as of end of Session 2).
- **Important for Session 2 commit:** Session 2 changes currently sit on top of `feat/scaffold` in the working tree. When the user asks to commit Session 2, create the new branch (e.g., `chore/tooling-and-fixtures`) from current HEAD (`feat/scaffold`) if `main` still lacks Session 1; if Session 1 was merged into `main` by then, switch to `main` (fast-forward) before branching.

## Session checklist

- [x] Session 0 — Discovery & planning artifacts
- [x] Session 1 — Phase 0: scaffold frontend + backend
- [x] Session 2 — Phase 0: tooling, tests, docs skeleton, fixtures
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

## What was done (Session 2)

### Tooling (frontend + backend)
- Added ESLint 9 flat config (`frontend/eslint.config.js` with `typescript-eslint`, `react-hooks`, `react-refresh`, `eslint-config-prettier`) and Prettier (`.prettierrc.json`, `.prettierignore`).
- Updated `frontend/package.json` scripts: `lint` (`eslint .`), `lint:fix`, `format`, `format:check`, `typecheck`, `test` (`vitest run`), `test:watch`.
- Upgraded `vitest` to v5 (`5.1.2`) and added `jsdom`, `@testing-library/react`, `@testing-library/jest-dom`. **This also resolved all `npm audit` findings (`found 0 vulnerabilities`)**.
- Backend already used ruff, ruff format, mypy, pytest; verified all four via `mypy app tests` and added `ruff format --check` to quality gates.

### Tests
- Frontend: replaced placeholder `smoke.test.ts` with `src/App.test.tsx` (3 tests: health success -> Connected, HTTP error -> Unavailable, network failure -> Unavailable) and `src/test/setup.ts` (jest-dom matchers, cleanup, mock restore).
- Backend: added `backend/tests/test_api_contract.py` (4 tests: health content-type/fields, 404 detail, CORS allow localhost, CORS reject arbitrary origin) and `backend/tests/test_fixture_integrity.py` (verifies all valid fixture JSON parses, `invalid_json.json` fails, and large fixture generator produces requested count).

### Synthetic fixtures (`fixtures/`)
- `fixtures/README.md` explaining synthetic-only rule and candidate-schema verification caveat.
- `legacy/`: `location_history_e7.json` (includes out-of-order, duplicate, invalid latE7=910000000, missing timestampMs), `semantic_location_history.json` (`placeVisit` + `activitySegment`).
- `current/`: `records_format.json` (ISO offsets + invalid lat 200), `semantic_segments.json` (visit, activity with `latLng` strings + `timelinePath`, unknown segment kind).
- `synthetic/`: `demo_locations.json` (clean multi-journey legacy-format data for demo button), `empty_locations.json`, `empty_object.json`, `invalid_json.json`, `missing_and_null_fields.json`, `antimeridian.json`.

### Scripts (`scripts/`)
- `scripts/dev.ps1` (Windows: opens backend uvicorn and frontend Vite in separate PowerShell windows, warns if FFmpeg missing) and `scripts/dev.sh` (Linux/macOS: runs both in foreground jobs, cleans up on exit).
- `scripts/verify.ps1` and `scripts/verify.sh` — run all backend and frontend quality gates with clear failure exits.
- `scripts/generate_large_fixture.py` — stdlib Python generator for large synthetic `locations` payloads into gitignored `tmp/fixtures/`.

### Documentation
- Created all README §12 docs skeletons with substantive starter content (clearly marking planned vs implemented items):
  - `docs/ARCHITECTURE.md`, `docs/DATA_MODEL.md`, `docs/TIMELINE_FORMATS.md`, `docs/ANIMATION_ENGINE.md`, `docs/VIDEO_RENDERING.md`, `docs/DATA_SOURCES_AND_LICENSES.md`, `docs/PRIVACY_AND_SECURITY.md`, `docs/TESTING.md`, `docs/ROADMAP.md`.
- Updated `docs/DEVELOPMENT.md` (helper scripts, new lint/format commands, updated scaffold notes) and added a Local developer quickstart section near the top of `README.md` (preserving numbered section structure).

## Verify results (Session 2 — `scripts/verify.ps1`)

All steps passed:
- Backend `ruff check .` -> passed
- Backend `ruff format --check .` -> passed (8 files formatted)
- Backend `mypy app tests` -> passed (0 issues in 8 source files)
- Backend `pytest -q` -> passed (**16 tests**, 1 Starlette TestClient deprecation warning)
- Frontend `npm run format:check` -> passed
- Frontend `npm run lint` (ESLint) -> passed
- Frontend `npm run typecheck` -> passed
- Frontend `npm run test` (Vitest 5) -> passed (**3 tests**)
- Frontend `npm run build` -> passed

Additional checks:
- PowerShell syntax parse of `scripts/dev.ps1` and `scripts/verify.ps1` -> 0 errors.
- `vite` dev server started directly on port 5173 and served ChronoRoute HTML (`200 OK`), then stopped cleanly.
- `python scripts/generate_large_fixture.py --count 500` -> generated valid 60 KB synthetic JSON into `tmp/fixtures/` (cleaned up afterwards; `tmp/` gitignored).

## Phase 0 acceptance checklist (README §15)

- [x] One documented command starts frontend and backend (`scripts/dev.ps1` on Windows / `scripts/dev.sh` on Unix; also documented manual `npm run dev` and `uvicorn` commands in `docs/DEVELOPMENT.md`).
- [x] Lint, type-check, and test commands run successfully (`scripts/verify.ps1` / `scripts/verify.sh`).
- [x] `.env.example` present and no secrets committed.
- [x] Documentation skeleton and synthetic fixtures present.

## Decisions made

- See `docs/DECISIONS.md` for Vitest 5 upgrade, ESLint flat config, demo fixture in legacy format, and candidate-schema caveat.

## Blockers / open questions

- FFmpeg still **not installed on PATH** (needed starting Phase 4; clear messages documented and in dev script).
- Starlette `TestClient` deprecation warning (`httpx` vs `httpx2`) remains (upstream FastAPI/Starlette compatibility; tests pass).
- **Open README §20 verification item:** confirm exact Google export structures using legally obtained real sample excerpts (converted to synthetic before committing). Fixture schemas in `fixtures/legacy` and `fixtures/current` are candidate shapes documented in `docs/TIMELINE_FORMATS.md`.

## Next session (Session 3 — start here)

**Scope:** canonical model + importer contracts (`backend/app/domain/`, `backend/app/importers/`, `backend/app/schemas/`).
1. Implement Pydantic/domain models (`schema_version="1.0"`, `import_summary`, `journeys`, `stops`, `warnings`, provenance enum `observed_points` / `source_polyline` / `interpolated_visual` / `routed_estimate`).
2. Implement `TimelineImporter` ABC (`can_parse`, `parse`), `detector.py`, `normalizer.py` skeleton, `validators.py` (lat/lon range, timestamp normalization to UTC).
3. Define structured error/warning codes (`UNSUPPORTED_TIMELINE_FORMAT`, `INVALID_JSON`, `INVALID_COORDINATE`, `INVALID_TIMESTAMP`, etc.) — never echo raw payload/coords in error strings.
4. Add unit tests for models, provenance, coordinate validation, timestamp offset -> UTC conversion.
5. Run `scripts/verify.ps1`, update `PROGRESS.md`, and **do not commit unless asked**. Branch naming should follow `type/short-kebab` (e.g., `feat/timeline-model`).

## Known limitations

- No real parser, UI upload, map, or render code yet (Session 3+).
- Only `/api/health` exists on backend.