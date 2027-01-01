# Roadmap

Tracks phase completion against README §15 acceptance criteria. Detailed day-by-day breakdown is in `docs/IMPLEMENTATION_PLAN.md`; live session state is in `PROGRESS.md`.

## Phase 0 — Repository and engineering foundation — IN PROGRESS

- [x] Frontend (React + TS + Vite) and backend (FastAPI) applications scaffolded
- [x] `.env.example` and `.gitignore` added; no secrets committed
- [x] Basic `/api/health` endpoint implemented and tested
- [x] Documentation skeleton added
- [x] Synthetic Timeline fixtures added (candidate formats to verify)
- [x] Linting, formatting, type checking, and unit tests configured
- [x] Documented commands to start frontend and backend (`scripts/dev.ps1`, `scripts/dev.sh`, manual commands)
- [x] Phase 0 acceptance verified (see `PROGRESS.md`)

## Phase 1 — Timeline import and normalization — NOT STARTED

- Verify candidate export formats against documented/legal samples (no real personal data committed).
- Format detection + legacy/current adapters + canonical Pydantic models.
- Validation, UTC normalization (retain offsets), import summary with warnings.
- Pure statistics/grouping functions with tests.

## Phase 2 — Timeline explorer — NOT STARTED

- Landing/upload screen, demo dataset button (using synthetic fixture).
- Import summary with visible warnings and delete/start-over action.
- Journey list, date/mode filters, selection, summary stats, basic MapLibre 2D map.

## Phase 3 — Classic 2D animation — NOT STARTED

- Renderer-independent `AnimationScene` + deterministic timeline/camera math.
- Route reveal, moving marker, camera follow/easing, date/location overlays.
- Play/pause/restart/scrub controls.

## Phase 4 — Video export — NOT STARTED

- Deterministic frame capture (Playwright/headless browser) + FFmpeg H.264 MP4 (`yuv420p`).
- Job lifecycle (queued -> validating -> rendering -> encoding -> completed/failed/cancelled).
- Progress, cancellation, temp cleanup, 720p and 1080p support, aspect ratios.
- Clear FFmpeg-missing setup message.

## Phase 5 — 3D globe — NOT STARTED

- CesiumJS integration with no-token local/basic imagery/texture fallback.
- Route arcs/polylines, moving marker, camera keyframes, `GlobeImageryProvider` abstraction, attribution.

## Phase 6 — Cinematic templates — NOT STARTED

- Minimal Documentary, Cinematic Flyover, Year in Review (on shared scene contract).
- Title cards, credits slate, aspect ratios, customization options, per-template preview/export tests.

## Phase 7 — Hardening and polish — NOT STARTED

- Performance & large-file bounds, accessibility, responsive/mobile behavior.
- Privacy & license/attribution audit, README §18 definition-of-done check, clean-machine setup verification.

## Non-goals (MVP — do not add)

- Accounts/social/sharing/cloud storage, real-time GPS, bundled copyrighted music, automatic road routing as truth, 3D building reconstruction, paid API dependencies, automatic home/work inference.
