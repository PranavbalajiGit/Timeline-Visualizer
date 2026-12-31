# ChronoRoute Progress

Last updated: 2026-03-13

## Current status

- **Phase:** Planning
- **Current session:** Session 0 (planning artifacts prepared)
- **Next session:** Session 1 — Phase 0 scaffold (frontend + backend)

## Session checklist

- [x] Session 0 — Discovery & planning artifacts
- [ ] Session 1 — Phase 0: scaffold frontend + backend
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

## What was done this session

- Read `README.md` and confirmed repo state (only README + .git).
- Created `docs/IMPLEMENTATION_PLAN.md` with a resumable session-by-session plan.
- Created this `PROGRESS.md` tracker.

## In progress / partial

- None.

## Decisions made

- Follow README §20: discovery/planning before implementation; no animation before Phase 1 data is reliable.
- Use session-based plan with explicit verify/handoff steps to survive token limits.

## Blockers / open questions

- Which real-world Google Timeline export shapes will be used as reference for synthetic fixtures? (Must be documented/syntheticized; no personal data committed.)
- FFmpeg is **not currently on PATH** on this machine (`ffmpeg` command not found). Install before Phase 4; Phase 0/1 should also add a clear setup check/message.
- Choose Cesium no-token fallback imagery/texture strategy during Phase 5.
- Choose deterministic frame-capture strategy for export (Playwright/headless browser) during Phase 4.

## Commands run

- `Get-ChildItem -Force F:\PROJECTS\Timeline-Visualizer` (repo inspection)
- Read `README.md`
- Tool check: Node `v22.13.1`, npm `10.9.2`, Python `3.12.10`, FFmpeg **not found on PATH**

## Next session (start here)

**Session 1 — Phase 0 scaffold**
1. (Already known) Node/npm/Python are installed; FFmpeg still needs install (not blocking until Phase 4, but note it).
2. Scaffold `frontend/` (Vite + React + TS) and `backend/` (FastAPI).
3. Add `/api/health`, `.env.example`, `.gitignore`.
4. Run lint/type/test/health checks.
5. Update this file with results and exact Windows commands.

## Known limitations

- No application code exists yet.
- No fixtures or docs skeleton beyond this plan.