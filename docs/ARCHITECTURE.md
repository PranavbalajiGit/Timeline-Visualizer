# Architecture

> Status: foundation documented in Phase 0; modules marked *planned* are not yet implemented.

## Overview

ChronoRoute is a local-first monorepo with two applications:

- `frontend/` — React + TypeScript + Vite UI, map renderers, shared animation engine, and preview/export controls.
- `backend/` — Python + FastAPI service for Timeline parsing/validation and deterministic video render jobs.

## Component boundaries

| Layer | Location | Responsibility | Status |
|---|---|---|---|
| Domain models & statistics | `backend/app/domain/` | Canonical journeys, stops, warnings, pure stats/grouping functions | *Planned (Phase 1)* |
| Importers | `backend/app/importers/` | Format detection, legacy/current adapters, normalization, validation | *Planned (Phase 1)* |
| API routes | `backend/app/api/` | Thin HTTP handlers, size/type limits, structured errors | Health only (`app/main.py`, `app/api/health.py`) |
| Rendering & storage | `backend/app/rendering/`, `backend/app/storage/` | Job lifecycle, FFmpeg encoding, temp file cleanup | *Planned (Phase 4)* |
| Client state | `frontend/src/stores/` | Upload, filters, selection, template config | *Planned (Phase 2)* |
| Map providers & renderers | `frontend/src/map/` | `MapStyleProvider` / `GlobeImageryProvider` adapters, MapLibre 2D, Cesium 3D | *Planned (Phases 2 & 5)* |
| Animation engine | `frontend/src/animation/` | Renderer-independent `AnimationScene`, easing, camera keyframes | *Planned (Phase 3)* |
| Templates & features | `frontend/src/features/` | Upload, explorer, templates, preview, export UI | *Planned* |

## Key design invariants

1. **One canonical journey model** (`schema_version: "1.0"`). UI components and templates never parse raw Timeline JSON.
2. **Shared scene contract**: browser preview and video export consume the same immutable `AnimationScene` at exact timestamps.
3. **Provider abstraction**: map style and globe imagery URLs live only inside provider adapters (never hardcoded in components).
4. **Privacy by default**: no persistence of raw uploads on the server, no logging of coordinates/place names/filenames, temp files deleted after render or expiry.

## Local dev topology

- Browser -> Vite dev server (`localhost:5173`) -> proxy `/api/*` -> FastAPI (`127.0.0.1:8000`).
- CORS allows only configured `CORS_ORIGINS` (defaults to localhost dev origins).
