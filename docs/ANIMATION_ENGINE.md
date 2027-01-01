# Animation Engine

> Status: planned (Phase 3+). No animation code exists yet; normalized data must be reliable first.

## Design goal

Separate the **animation timeline** (pure, renderer-independent math) from **renderers** (MapLibre 2D, Cesium 3D, DOM/Canvas overlays) so browser preview and video export are deterministic.

## Planned scene contract

- `AnimationScene`: `durationMs`, `fps` (`24 | 30`), `aspectRatio` (`"16:9" | "9:16" | "1:1"`), `journeys[]`, `overlays[]`, `camera[]` (`CameraKeyframe[]`), `theme`.
- `AnimationJourney`: `journeyId`, `startMs`, `endMs`, `coordinates: [number, number][]` (GeoJSON `[lng, lat]`), `pathType`, optional `travelMode`.
- `CameraKeyframe`: `timeMs`, `longitude`, `latitude`, `altitudeOrZoom`, optional `heading`, `pitch`.

## Planned module layout (`frontend/src/animation/`)

- `scene/` — scene builder from normalized journeys + template config; validation of keyframes.
- `timeline/` — pure functions mapping `timeMs` -> journey progress, marker position/orientation, active chapter/overlays.
- `easing/` — easing functions (linear, ease-in-out cubic, etc.).
- `camera/` — camera path interpolation, wide-intro / zoom-to-start / follow-route / pull-back-between-journeys transitions.

## Rules

- Given `(scene, timeMs)`, evaluation is pure and deterministic (no wall-clock `Date.now()` inside scene math).
- Marker orientation derives from segment bearing where defined.
- Empty or single-point journeys produce safe static frames, never crashes.
- Antimeridian crossing and large journey jumps are handled explicitly (globe-scale transition for distant jumps where applicable).
- Reduced-motion respected in editor preview (not in explicit user-triggered video export, which follows chosen settings).
