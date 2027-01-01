# Testing Strategy

Tests are required alongside each feature, not added at the end.

## Current test setup (Phase 0 / Session 2)

### Frontend (`frontend/`)

- **Vitest 5** + **jsdom** + **@testing-library/react** + **@testing-library/jest-dom**.
- Setup file: `src/test/setup.ts` (registers jest-dom matchers, cleanup between tests, restores mocks).
- Run:
  - `npm run test` — run once (`vitest run`)
  - `npm run test:watch` — watch mode
  - `npm run lint` — ESLint flat config (`eslint.config.js`)
  - `npm run format:check` — Prettier check (`npm run format` to fix)
  - `npm run typecheck` — `tsc --noEmit`

### Backend (`backend/`)

- **pytest** + **httpx** (`fastapi.testclient.TestClient`), **ruff** (`ruff check` + `ruff format`), **mypy**.
- Run (from `backend/`):
  - `.venv/Scripts/python -m pytest -q` (Linux/macOS: `.venv/bin/python -m pytest -q`)
  - `.venv/Scripts/python -m ruff check .`
  - `.venv/Scripts/python -m ruff format --check .`
  - `.venv/Scripts/python -m mypy app tests`

### One-command verification

- Windows PowerShell: `powershell -ExecutionPolicy Bypass -File scripts\verify.ps1`
- Linux/macOS: `bash scripts/verify.sh`

## Known warning to track

- Starlette `TestClient` currently emits a deprecation warning about `httpx`/`httpx2` in this FastAPI/Starlette version set. Tests pass; revisit when FastAPI updates its test client dependency.

## Upcoming test layers

| Layer | Phase | Scope |
|---|---|---|
| Parser tests | Phase 1 | Fixtures for legacy/current, invalid JSON, nulls, bad coords, duplicates, out-of-order timestamps, offsets, antimeridian, large files |
| Domain tests | Phase 1 | Grouping/splitting thresholds, date filters, haversine estimates, duration, deduplication, provenance |
| Frontend component tests | Phase 2 | Upload/error states, import summary, filters, journey selection, template selection, preview controls, WebGL/provider fallbacks |
| Playwright e2e | Phase 2+ | Upload -> summary -> filter/select -> template -> preview/scrub -> export -> delete session (plus 3D smoke test without brittle pixel diffs) |

## Privacy in tests

- Synthetic fixtures only (`fixtures/`). Never commit real Timeline exports or real personal screenshots.
- Assert that logs do not contain test coordinates (Phase 1+ log-redaction tests).
