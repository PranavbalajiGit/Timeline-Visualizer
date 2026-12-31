# ChronoRoute — Day-by-Day Implementation Plan

This plan breaks the project in `README.md` into small, resumable sessions so work can continue across token/context limits. It follows the README phases and the "first task" rule in **README §20** (discovery first, then Phase 0, then Phase 1; no animation until normalized data is reliable).

## Current state (2026-03-13)

- Repo contains only `README.md` and `.git`.
- No application code, fixtures, docs skeleton, or tooling yet.
- Target product: ChronoRoute (privacy-first, free-first Timeline-to-video web app).

## How to work across sessions (token-limit workflow)

Use this routine every session so context can be rebuilt quickly.

### Start of session (5 minutes)
1. Read `PROGRESS.md` (source of truth for what is done/next).
2. Read the relevant README section for the current phase.
3. Read only the files listed in the current session's "Scope" below.
4. State the session goal and confirm the acceptance check before coding.

### During session
- Work on **one vertical slice** only.
- Prefer small commits/checkpoints (even locally) after each green test run.
- Keep changes aligned with README constraints (no paid required APIs, no raw coordinate logging, no fake routes).
- If a decision is ambiguous, choose the safest privacy-preserving option and record it in `docs/DECISIONS.md`.

### End of session (handoff)
1. Run the session's verify commands.
2. Update `PROGRESS.md`: done, in progress, next, blockers, commands run, known limitations.
3. Note any new decisions in `docs/DECISIONS.md`.
4. Leave the repo in a runnable state (no half-applied migrations/scaffolds).

### Suggested prompt to resume next day
> Read `PROGRESS.md`, `docs/IMPLEMENTATION_PLAN.md`, and the README section for the current phase. Continue with the next unchecked session. Work only on that session's scope, run its verify commands, and update `PROGRESS.md` before finishing.

## Ground rules (do not break)

- **Accuracy before decoration**: preserve source coords/timestamps; mark interpolated/routed paths as non-historical.
- **Privacy by default**: no raw Timeline logs, no third-party geo calls by default, temp files cleaned up, delete-session action.
- **Free-first**: core import/map/preview/export works without paid API keys/tokens. Provider-specific code behind adapters.
- **No big-bang implementation**: finish phase acceptance criteria before moving on.
- **Synthetic fixtures only**: never commit real personal Timeline data.

## Phase map (from README)

| Phase | Goal | Exit condition |
|---|---|---|
| 0 | Repo + engineering foundation | Frontend/backend start, lint/type/test run, docs skeleton exists |
| 1 | Timeline import + normalization | Supported fixtures parse to canonical model with warnings; no personal-data logs |
| 2 | Timeline explorer | Upload, import summary, filters, selection, basic 2D map |
| 3 | Classic 2D animation | Deterministic preview with play/pause/seek, no paid key |
| 4 | Video export | Playable MP4 export via FFmpeg, job lifecycle + cleanup |
| 5 | 3D globe | Cesium works with no-token fallback, provider abstraction |
| 6 | Cinematic templates | All templates use same scene contract; preview+export tests |
| 7 | Hardening & polish | Perf, accessibility, privacy/license review, clean-machine setup |

## Session plan

Each session is sized to fit in one agent context window. If a session runs long, stop after a green checkpoint and split the remainder.

### Session 0 — Discovery & planning artifacts (no product code)
**Goal:** Complete README §20 discovery items and lock the execution plan.
**Scope:** read README; inspect environment; create planning/docs files.
**Tasks:**
- Confirm local tool availability (Node/npm, Python, FFmpeg) and record versions.
- Draft `PROGRESS.md`, `docs/DECISIONS.md`, `docs/ARCHITECTURE.md` (skeleton), `docs/DATA_MODEL.md` (draft), `docs/TIMELINE_FORMATS.md` (draft).
- Draft `docs/DATA_SOURCES_AND_LICENSES.md` with candidate sources and "verify before enabling" notes.
- Define canonical normalized schema v1 (journeys/stops/warnings/provenance) based on README §6.3.
- Record open questions (actual Timeline fixture shapes to support first, Cesium no-token strategy, render capture strategy).
**Deliverables:** `docs/IMPLEMENTATION_PLAN.md` (this file), `PROGRESS.md`, initial docs skeleton.
**Verify:** files exist; decisions/questions are written down.
**Handoff:** clear "next session = Phase 0 scaffold".

### Session 1 — Phase 0: scaffold frontend + backend
**Goal:** Create runnable frontend and backend skeletons.
**Scope:** `frontend/`, `backend/`, root config files.
**Tasks:**
- Scaffold Vite + React + TypeScript frontend (pin versions, commit lockfile).
- Scaffold FastAPI backend (`pyproject.toml`, app package, `uvicorn` entry).
- Add `/api/health` endpoint.
- Add `.env.example`, `.gitignore` (include `renders/`, `.venv/`, `node_modules/`, env files).
- Add basic README/dev commands section update only if needed (keep aligned with README).
**Deliverables:** frontend dev server runs; backend health endpoint responds.
**Verify:**
- `cd frontend && npm run lint && npm run typecheck && npm run test -- --run` (or configured equivalents)
- `cd backend && .venv\Scripts\python -m pytest` (after venv/setup)
- `GET /api/health` returns ok.
**Handoff:** note exact commands that worked on Windows.

### Session 2 — Phase 0: tooling, tests, docs skeleton, fixtures
**Goal:** Make the foundation testable and documented.
**Scope:** tooling config, `docs/`, `fixtures/`, scripts.
**Tasks:**
- Configure ESLint/Prettier/TS strictness (frontend) and Ruff/pytest/mypy or pyright (backend) as chosen.
- Add initial tests (frontend smoke + backend health/importer placeholder).
- Create docs skeleton files listed in README §12.
- Add synthetic Timeline fixtures (`fixtures/synthetic/`, `legacy/`, `current/`) with README notes; no real personal data.
- Add `scripts/` helpers for dev/test (Windows-friendly).
**Deliverables:** one-command-per-side dev flow; green lint/type/test; fixture corpus started.
**Verify:** documented lint/type/test commands pass.
**Handoff:** Phase 0 acceptance checklist updated.

### Session 3 — Phase 1: canonical model + importer contracts
**Goal:** Define the internal schema and parser interfaces.
**Scope:** `backend/app/domain/`, `backend/app/importers/`, `backend/app/schemas/`.
**Tasks:**
- Implement Pydantic/domain models for normalized timeline (schema_version, import_summary, journeys, stops, warnings).
- Implement `TimelineImporter` base interface, detector, and normalizer skeleton.
- Define error/warning codes and structured parse result.
- Add unit tests for model validation (lat/lon range, timestamp parsing, provenance enum).
**Deliverables:** canonical model + contracts with tests.
**Verify:** `pytest` for domain/importer unit tests.
**Handoff:** ready to implement real adapters against fixtures.

### Session 4 — Phase 1: legacy Google Timeline adapter
**Goal:** Parse a supported legacy fixture into the canonical model.
**Scope:** `backend/app/importers/google_timeline_legacy.py`, fixtures, tests.
**Tasks:**
- Add/confirm a synthetic legacy-format fixture based on documented structure.
- Implement `can_parse`/`parse` for legacy format.
- Preserve source metadata where useful; normalize timestamps to UTC.
- Handle missing/null/malformed records with warnings (no silent drops).
**Deliverables:** legacy adapter + tests.
**Verify:** fixture parses; invalid rows reported; no logs contain coordinates.
**Handoff:** document supported legacy shape in `docs/TIMELINE_FORMATS.md`.

### Session 5 — Phase 1: current Google Timeline adapter + normalizer
**Goal:** Parse a supported current-format fixture and unify outputs.
**Scope:** `backend/app/importers/google_timeline_current.py`, `normalizer.py`, tests.
**Tasks:**
- Add/confirm synthetic current-format fixture.
- Implement current adapter.
- Ensure detector picks correct adapter; unknown format returns actionable error.
- Normalize both adapters to identical canonical schema/provenance rules.
**Deliverables:** current adapter + detector tests + normalization tests.
**Verify:** both fixture families parse; mixed/unknown cases handled safely.
**Handoff:** Phase 1 mostly complete; edge cases next.

### Session 6 — Phase 1: hardening, stats, and parse report
**Goal:** Make parsing reliable and transparent.
**Scope:** validators, journey builder/statistics, tests.
**Tasks:**
- Handle duplicates, out-of-order timestamps, timezone offsets, no-route segments, large file bounds.
- Implement pure functions for distance (estimate), duration, grouping/splitting thresholds (configurable).
- Produce import summary (accepted/rejected/warnings).
- Add logging redaction rules (no raw coords/payloads/filenames).
**Deliverables:** robust Phase 1 parser with tests.
**Verify:** full backend test suite passes; Phase 1 acceptance criteria checked off.
**Handoff:** safe to build UI on normalized data.

### Session 7 — Phase 2: API endpoints + upload UI shell
**Goal:** User can upload a file and see validation/parse result.
**Scope:** backend parse/validate endpoints, frontend upload screen.
**Tasks:**
- Add `POST /api/timeline/validate` and `POST /api/timeline/parse` (size/type checks, structured errors).
- Build landing/upload screen with drag-drop, file picker, size/type notice, privacy note, demo-data button.
- Wire upload to API (or local in-browser parse if chosen; document decision).
- Show actionable errors.
**Deliverables:** upload flow works end-to-end locally.
**Verify:** frontend tests for upload/error states; backend API tests.
**Handoff:** next session focuses on import summary + explorer.

### Session 8 — Phase 2: import summary + journey list/filters
**Goal:** User can understand what was imported and filter it.
**Scope:** import review UI, timeline explorer state.
**Tasks:**
- Build import summary (journeys/stops/date range/accepted/rejected/warnings).
- Build chronological journey list with selection.
- Add date range and travel-mode filters; derive year/month/day grouping.
- Show summary stats for current selection (label estimates clearly).
**Deliverables:** review + explorer screens with state management.
**Verify:** component tests for filtering/selection/stats.
**Handoff:** map comes next.

### Session 9 — Phase 2: basic 2D map (MapLibre) + provider abstraction
**Goal:** Show selected journeys on a real 2D map using permitted config.
**Scope:** `frontend/src/map/2d/`, providers, explorer integration.
**Tasks:**
- Implement `MapStyleProvider` abstraction and a local/configured open-map mode.
- Render selected journey paths/points with MapLibre; fit bounds.
- Display attribution visibly.
- Handle empty/single-point/antimeridian cases gracefully.
- Mark path provenance (observed/interpolated) in UI.
**Deliverables:** explorer map view.
**Verify:** map renders for synthetic fixture; provider failure fallback shown.
**Handoff:** Phase 2 polish/testing.

### Session 10 — Phase 2: polish + tests
**Goal:** Lock Phase 2 behavior.
**Scope:** tests, UX cleanup, docs.
**Tasks:**
- Add Playwright/e2e smoke for upload -> summary -> filter -> select.
- Fix responsive/layout issues.
- Ensure "delete upload/start again" clears state.
- Update docs (`DATA_MODEL.md`, `TIMELINE_FORMATS.md`, `PRIVACY_AND_SECURITY.md`).
**Deliverables:** Phase 2 acceptance met.
**Verify:** frontend+backend tests green; e2e smoke passes.
**Handoff:** animation can start (normalized data is reliable).

### Session 11 — Phase 3: animation scene model (pure TS)
**Goal:** Build deterministic renderer-independent animation data.
**Scope:** `frontend/src/animation/scene|timeline|easing`.
**Tasks:**
- Define `AnimationScene`/journey/camera keyframe types (adapt as needed).
- Implement pure functions: scene duration, frame timestamps, progress interpolation, marker position/orientation.
- Handle edge cases: empty, single-point, large gap, long routes.
- Unit tests for determinism.
**Deliverables:** tested animation engine core.
**Verify:** Vitest unit tests pass.
**Handoff:** plug into 2D renderer.

### Session 12 — Phase 3: 2D route animation (MapLibre)
**Goal:** Animate route reveal and marker in Classic 2D.
**Scope:** 2D renderer, animation controller.
**Tasks:**
- Render route GeoJSON and progressive reveal.
- Animate marker along path.
- Camera follow/fixed modes with easing.
- Keep attribution visible.
**Deliverables:** working Classic 2D preview.
**Verify:** manual preview with synthetic fixture; unit tests for controller math.
**Handoff:** add overlays/controls.

### Session 13 — Phase 3: preview controls + overlays + tests
**Goal:** Complete Phase 3 acceptance.
**Scope:** preview UI, overlays, tests.
**Tasks:**
- Add play/pause/restart/scrub, speed/duration control.
- Add date/time/distance labels (clearly marked as estimates where applicable).
- Respect reduced-motion in editor preview.
- Add tests for controls and deterministic scene behavior.
**Deliverables:** Phase 3 done.
**Verify:** frontend tests green; no console errors in preview.
**Handoff:** start export pipeline.

### Session 14 — Phase 4: FFmpeg render job backend
**Goal:** Deterministic server-side encode pipeline.
**Scope:** `backend/app/rendering/`, job API.
**Tasks:**
- Define render job spec (immutable) and job states.
- Implement job manager (in-memory for MVP) with progress/cancel.
- Integrate FFmpeg via safe argument arrays (no shell concatenation).
- Enforce timeouts, output limits, temp dirs, cleanup.
**Deliverables:** backend can encode a frame sequence to MP4.
**Verify:** pytest with tiny synthetic frame set produces playable MP4 metadata.
**Handoff:** connect frame source.

### Session 15 — Phase 4: frame capture/render integration
**Goal:** Connect scene model to frame rendering.
**Scope:** renderer capture path, backend/frontend integration.
**Tasks:**
- Implement deterministic frame rendering path (browser-based renderer + Playwright capture or equivalent decided in docs).
- Ensure preview and export use same scene/camera settings.
- Add download endpoint and meaningful filenames.
- Cleanup temp frames on success/failure/cancel.
**Deliverables:** end-to-end export for Classic 2D.
**Verify:** export 720p short MP4; validate fps/dimensions/aspect.
**Handoff:** UI polish.

### Session 16 — Phase 4: export UI + e2e smoke
**Goal:** User-facing export flow complete.
**Scope:** export screen, progress UI, tests.
**Tasks:**
- Add export settings (aspect ratio, 720p/1080p, 24/30fps, duration/speed).
- Show progress, cancel, errors; clear FFmpeg-missing message.
- Add e2e: upload -> select -> export short video -> verify file exists.
**Deliverables:** Phase 4 acceptance met.
**Verify:** e2e export smoke passes locally.
**Handoff:** 3D globe.

### Session 17 — Phase 5: Cesium globe no-token fallback
**Goal:** Globe renders without Cesium ion token.
**Scope:** `frontend/src/map/3d/`, providers.
**Tasks:**
- Integrate CesiumJS with local/basic imagery/texture fallback.
- Implement `GlobeImageryProvider` abstraction.
- Show attribution; handle WebGL unavailable.
**Deliverables:** globe loads in fallback mode.
**Verify:** smoke test initializes globe; no token required.
**Handoff:** animate routes on globe.

### Session 18 — Phase 5: 3D routes, marker, camera
**Goal:** 3D template parity for core animation.
**Scope:** 3D renderer + scene adapter.
**Tasks:**
- Draw routes/arcs and moving marker.
- Camera keyframes (heading/pitch/altitude) with smooth transitions.
- Provider failure fallback to safe mode.
**Deliverables:** 3D Globe template preview works.
**Verify:** smoke test creates entities; manual preview.
**Handoff:** template packaging.

### Session 19 — Phase 6: cinematic templates
**Goal:** Implement remaining templates on shared scene contract.
**Scope:** templates, overlays, camera presets.
**Tasks:**
- Implement Minimal Documentary, Cinematic Flyover, Year in Review.
- Add title cards/stats/credits.
- Ensure templates do not parse source JSON.
**Deliverables:** template gallery with working previews.
**Verify:** template-specific preview tests.
**Handoff:** customization/export parity.

### Session 20 — Phase 6: customization + attribution/credits
**Goal:** User can configure and export all supported templates.
**Scope:** customization UI, export pipeline.
**Tasks:**
- Aspect ratios (16:9/9:16/1:1), style toggles, intro/outro, optional audio mux.
- Required attribution/credits slate in exports.
- Ensure export uses same settings as preview.
**Deliverables:** Phase 6 acceptance met.
**Verify:** preview+export tests per template.
**Handoff:** hardening.

### Session 21 — Phase 7: hardening, privacy, performance
**Goal:** Make MVP safe and robust.
**Scope:** perf, security, privacy, accessibility.
**Tasks:**
- Large-file bounds/simplification; avoid huge layers.
- Privacy review: logs, temp cleanup, delete-session action, no third-party calls by default.
- Accessibility pass (keyboard, labels, contrast, reduced motion).
- WebGL/FFmpeg troubleshooting UX.
**Deliverables:** hardening fixes + tests.
**Verify:** test suite green; manual privacy checklist.
**Handoff:** final QA/docs.

### Session 22 — Phase 7: final QA + release readiness
**Goal:** Clean-machine MVP readiness.
**Scope:** docs, packaging, final checks.
**Tasks:**
- Verify setup on Windows (and document Linux/macOS commands).
- Confirm `docs/DATA_SOURCES_AND_LICENSES.md` is complete and attribution is visible.
- Run full test/lint/type/e2e suite.
- Finalize `PROGRESS.md` and known limitations.
**Deliverables:** MVP meets README §18 definition of done.
**Verify:** clean-machine run-through using synthetic fixture.

## Minimum viable milestone (if time is tight)

If you need the smallest honest MVP first, prioritize: **Sessions 0-6, 7-10, 11-13, 14-16, 17-18 (basic), 21-22**. Defer Phase 6 extras (Year in Review polish, optional audio) until after the MVP is stable.

## Suggested repo artifacts to maintain

- `PROGRESS.md` — session checklist, current status, next action.
- `docs/DECISIONS.md` — dated decisions and tradeoffs.
- `docs/DATA_SOURCES_AND_LICENSES.md` — provider/license/attribution/last-verified.
- `docs/TIMELINE_FORMATS.md` — supported fixture shapes and parsing notes.

## Session sizing rule

A session is "done" only when:
- the scoped deliverable works,
- its verify command(s) ran,
- `PROGRESS.md` was updated,
- and no raw location data was added to logs/tests/fixtures.
