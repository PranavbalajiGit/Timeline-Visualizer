# ChronoRoute — Timeline to Animated Travel Videos

> **Project brief for OpenCode coding agents**
>
> Build a polished web application where a user uploads a Google Maps Timeline export (`Timeline.json` or a supported archive), reviews and filters their travel history, chooses an animation template, previews the result, and exports a high-quality MP4 video.
>
> The product must be **free-first, privacy-conscious, modular, testable, and honest about data and imagery limitations**. Prefer open-source software and public-domain/openly licensed geographic data. Do not introduce paid APIs or services as mandatory dependencies.

---

## Local developer quickstart

- **Run all lint/format/type/test checks:** `powershell -ExecutionPolicy Bypass -File scripts\verify.ps1` (Windows) or `bash scripts/verify.sh` (Linux/macOS).
- **Start frontend + backend together:** `powershell -ExecutionPolicy Bypass -File scripts\dev.ps1` (Windows) or `bash scripts/dev.sh` (Linux/macOS).
- **Manual commands, prerequisites (Node, Python, FFmpeg for export), and environment variables:** see [`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) and [`docs/TESTING.md`](docs/TESTING.md).
- **Current implementation status and next work session:** see [`PROGRESS.md`](PROGRESS.md).

---

## 1. Product vision

ChronoRoute turns a user's location history into cinematic route animations.

The primary workflow is:

1. Upload a Timeline export.
2. Parse and validate it without losing the original timestamps or coordinates.
3. Normalize supported export formats into one internal journey model.
4. Show a map and timeline so the user can inspect what was imported.
5. Let the user select a date range, individual journeys, travel modes, and a visual template.
6. Preview the animation in the browser.
7. Render and download an MP4 video.

The experience should offer multiple visual styles:

- **Classic 2D route** — flat map, route progressively drawn, moving marker.
- **3D globe** — globe view, animated arcs, moving vehicle/aircraft marker, camera transitions.
- **Cinematic flyover** — start wide, travel to a location, follow a route, then transition to the next journey.
- **Satellite-style view** — imagery-backed map when a compliant imagery source is configured; otherwise provide a clearly labelled non-satellite fallback.
- **Minimal documentary** — restrained dark map, labels, date cards, route lines and statistics.
- **Year in review** — chronological recap with yearly/monthly chapters and summary statistics.

Do not copy Google Earth branding, UI, proprietary imagery, or assets. The goal is to create an original experience with a similar cinematic feeling using permitted data sources.

---

## 2. Non-goals for the first release

Do not attempt these in the MVP:

- User accounts, social feeds, public sharing, or cloud storage.
- Real-time GPS tracking.
- Background music licensing or bundled copyrighted tracks.
- Automatic inference of exact road paths from sparse Timeline points.
- Exact 3D city/building reconstruction.
- A dependency on Google Earth Studio, Google Maps Platform, Mapbox paid APIs, or a paid rendering service.
- Claiming that every Timeline export has the same schema.
- Claiming that straight-line interpolation is the actual route travelled.

The MVP should work locally on a developer machine and be usable without creating an account with a paid provider.

---

## 3. Core product principles

### 3.1 Accuracy before decoration

- Preserve source coordinates, timestamps, and source metadata.
- Distinguish observed location points from inferred or interpolated paths.
- A line between two recorded points is a **visual connection**, not proof of the exact path travelled.
- Do not invent missing stops, travel modes, routes, addresses, or durations.
- Show uncertainty and data gaps in the UI.
- Do not silently discard malformed records. Report counts and reasons.

### 3.2 Privacy by default

Timeline data is sensitive personal data. It can reveal home, workplace, routines, religious or medical visits, and other private places.

- Process files locally in the browser where practical.
- For the MVP, do not persist raw uploaded Timeline files on the server.
- If backend processing is needed for rendering, use temporary files with random names and delete them after completion or expiry.
- Do not log raw coordinates, place names, full JSON payloads, or uploaded filenames.
- Do not add analytics or telemetry by default.
- Never expose uploaded data through public URLs.
- Provide a clear **Delete session data** action.
- Add an option to exclude selected places or hide the first/last portion of a journey.
- Do not transmit location data to third-party geocoding or routing services without explicit user action and clear disclosure.

### 3.3 Free-first, not “free-tier dependent”

A free tier can change, require an API key, impose quotas, or disallow a particular use case. Therefore:

- Core parsing, map animation, preview, and rendering must not require a paid API key.
- Optional providers must be behind adapters and configurable.
- No provider-specific code should leak into the domain layer.
- Document attribution, license, rate-limit, and usage requirements.
- Do not use public demo tile servers as production infrastructure.

---

## 4. Recommended technology stack

Use stable, mutually compatible releases at implementation time. Pin dependencies and commit lockfiles. Do not blindly install `latest`.

| Layer | Recommended technology | Responsibility |
|---|---|---|
| Frontend | React + TypeScript + Vite | Application UI |
| UI styling | Tailwind CSS | Responsive interface |
| Client state | Zustand or React Context | Upload, filters, preview settings |
| 2D map | MapLibre GL JS | Flat map and route layers |
| 3D globe | CesiumJS | Globe, camera, route arcs, markers |
| Geographic utilities | Turf.js | Distance, bounds, simplification, line interpolation |
| Backend | Python + FastAPI | Optional parsing/render job API |
| Data validation | Pydantic | API and normalized data validation |
| JSON processing | Python standard library | Timeline parsing |
| Video output | FFmpeg | Encode frames/video and mux audio |
| Optional video composition | Remotion | React-based composition if license terms fit the deployment |
| Tests | Pytest + Vitest + Playwright | Unit, integration, browser tests |
| Local orchestration | Docker Compose (optional) | Repeatable local development |

### Why this stack?

- **MapLibre GL JS** is an open-source browser map renderer. It is suitable for the 2D route experience. The library is not the same thing as a free tile service; map styles and tiles still need a permitted provider or self-hosted data.
- **CesiumJS** is an Apache-2.0 open-source 3D globe engine. The engine is free, but imagery, terrain, 3D buildings, and hosted content have their own data-source terms. The application must work with a local/basic globe configuration and must not assume a Cesium ion token exists.
- **Turf.js** provides common geospatial operations in JavaScript.
- **FFmpeg** is the dependable video encoding tool. It can encode image sequences to MP4 without requiring a paid rendering API.
- **Remotion** may be used for React-driven video compositions, but its current licensing distinguishes eligible individuals/small teams from larger organizations and automated rendering products. Review the current terms before using it in a deployed product. FFmpeg must remain the fallback.

---

## 5. Free geographic data and imagery strategy

This is a critical architectural area. A free JavaScript library does not mean its map imagery or tiles are free for unlimited production use.

### 5.1 Required fallback modes

The app must offer these modes:

1. **Local/basic globe mode** — a globe with a simple, locally bundled or locally generated visual texture. It must work without a token.
2. **Open map mode** — MapLibre with a configured, permitted style/tile provider.
3. **Optional imagery mode** — imagery provider configured by the operator, with its terms and attribution displayed.

### 5.2 Candidate sources

Investigate and document the exact license and usage conditions before enabling each source:

- **Natural Earth** — public-domain geographic datasets suitable for country boundaries and small-scale world maps.
- **NASA Blue Marble / NASA Earth Observatory imagery** — potentially useful for a global visual texture; verify the specific asset's usage notes and attribution requirements.
- **OpenStreetMap data** — ODbL data, with attribution requirements. The standard OSM tile servers have a separate usage policy and must not be treated as an unlimited free production tile API.
- **Self-hosted vector/raster tiles** — preferred for predictable production use if the operator has suitable infrastructure and data licensing.
- **Cesium ion** — optional only. It is not a required dependency; usage limits and terms must be checked for the selected plan and content.

### 5.3 Mandatory provider abstraction

Create interfaces such as:

```ts
export interface MapStyleProvider {
  id: string;
  getStyleUrl(): string;
  getAttribution(): string;
  isAvailable(): Promise<boolean>;
}

export interface GlobeImageryProvider {
  id: string;
  createProvider(): unknown;
  getAttribution(): string;
  isAvailable(): Promise<boolean>;
}
```

Adapt the actual return types to the installed library versions. Never hard-code a provider URL across multiple UI components.

If a configured provider fails, show a helpful fallback rather than a blank map.

### 5.4 Attribution

- Display required map/data attribution visibly in the map and in exported video credits when required by the source license.
- Include a configurable end-credit slate for exported videos.
- Maintain `docs/DATA_SOURCES_AND_LICENSES.md` with provider, source URL, license, attribution text, restrictions, and last verification date.
- Do not remove attribution from a map screenshot or exported video.

---

## 6. Timeline import and compatibility

Google Timeline exports can change over time and may differ between devices, export methods, and legacy/new formats. The parser must be schema-tolerant and fixture-driven.

### 6.1 Import requirements

- Accept `.json`.
- Optionally accept a ZIP archive only after a secure archive-handling implementation is tested.
- Enforce a configurable file-size limit.
- Validate JSON syntax and return useful errors.
- Detect supported schema variants using structure, not just filename.
- Support legacy and newer Google Timeline export structures through separate parser adapters.
- Preserve original source fields in a non-public/internal metadata field where useful.
- Normalize timestamps to UTC internally while retaining the original timezone/offset if present.
- Handle coordinates in different encodings only when the format is recognized and tested.
- Handle missing, null, malformed, duplicate, and out-of-order records safely.
- Do not assume every segment has a route polyline.
- Do not assume every point is a stop.
- Do not assume every journey has a known travel mode.

### 6.2 Parser architecture

Suggested structure:

```text
backend/
  app/
    importers/
      base.py
      google_timeline_legacy.py
      google_timeline_current.py
      detector.py
      normalizer.py
      validators.py
    domain/
      models.py
      journey_builder.py
      statistics.py
```

Each parser adapter should implement a shared interface:

```python
class TimelineImporter:
    def can_parse(self, payload: dict) -> bool:
        raise NotImplementedError

    def parse(self, payload: dict) -> "NormalizedTimeline":
        raise NotImplementedError
```

The detector chooses an adapter. The normalizer produces one canonical model. Keep parser-specific logic out of API routes and UI components.

### 6.3 Canonical internal data model

Use a versioned normalized schema. The following is an illustrative contract; refine it with validated fixtures rather than assuming it matches Google's raw export.

```json
{
  "schema_version": "1.0",
  "source_format": "google_timeline",
  "import_summary": {
    "total_records": 0,
    "accepted_records": 0,
    "rejected_records": 0,
    "warnings": []
  },
  "journeys": [
    {
      "id": "journey_0001",
      "start_time": "2026-12-20T08:00:00Z",
      "end_time": "2026-12-20T10:30:00Z",
      "travel_mode": "IN_PASSENGER_VEHICLE",
      "start": {
        "latitude": 13.0827,
        "longitude": 80.2707
      },
      "end": {
        "latitude": 11.0168,
        "longitude": 76.9558
      },
      "path": {
        "type": "observed_points",
        "coordinates": [
          [80.2707, 13.0827],
          [79.5, 12.2],
          [76.9558, 11.0168]
        ]
      },
      "distance_meters": null,
      "duration_seconds": 9000,
      "confidence": null,
      "source_segment_ids": []
    }
  ],
  "stops": [],
  "warnings": []
}
```

GeoJSON coordinates use `[longitude, latitude]` order. Validate latitude and longitude ranges. Never accidentally reverse them.

### 6.4 Route semantics

Every path must carry a provenance/type value, for example:

- `observed_points` — points supplied by the Timeline export.
- `source_polyline` — route geometry supplied by the source.
- `interpolated_visual` — a line created only for visual continuity.
- `routed_estimate` — a path returned by an optional routing engine.

The UI and exported video must not present `interpolated_visual` or `routed_estimate` as the exact historical path.

For the first release, prefer displaying the actual supplied points connected by a simple line. Do not call a routing API automatically.

---

## 7. Journey processing and statistics

Implement pure, independently testable functions for:

- Timestamp parsing and normalization.
- Coordinate validation.
- Duplicate point detection.
- Sorting records chronologically.
- Grouping related segments into journeys.
- Splitting journeys across large time gaps.
- Calculating straight-line distance when route distance is unavailable.
- Calculating duration only when valid start/end timestamps exist.
- Deriving date, week, month, and year filters.
- Calculating unique approximate places only when a defensible clustering rule is defined.

### Important rules

- Label calculated straight-line distance as an estimate.
- Avoid double-counting overlapping segments.
- Preserve separate journeys if there is insufficient evidence to merge them.
- Make journey grouping thresholds configurable and test them.
- Do not infer home/work labels automatically in the MVP.
- Do not geocode every point by default.
- If reverse geocoding is later introduced, make it optional and disclose the external request.

---

## 8. User experience and screens

### 8.1 Landing / upload screen

- Product name and short explanation.
- Drag-and-drop upload area.
- File picker.
- Supported file types and size limit.
- Privacy explanation: where data is processed and whether it is stored.
- Sample/demo dataset button using synthetic data only.

### 8.2 Import review screen

After parsing, show:

- Import success or failure.
- Number of journeys and stops.
- Date range.
- Accepted/rejected record counts.
- Warnings and unsupported records.
- A preview map.
- Ability to remove the upload and start again.

Do not hide warnings behind a generic “success” state.

### 8.3 Timeline explorer

- Chronological journey list.
- Date range filter.
- Year/month/day grouping.
- Travel mode filter when known.
- Select/deselect journeys.
- Map showing selected journeys.
- Summary statistics for the current selection.

### 8.4 Template gallery

Provide template cards with a small animated or static preview:

1. Classic 2D.
2. 3D Globe.
3. Cinematic Flyover.
4. Satellite Style (only when an imagery source is configured).
5. Minimal Documentary.
6. Year in Review.

Every template should use the same normalized journey input and a common render configuration. Templates must not parse Timeline JSON themselves.

### 8.5 Video customization

Allow the user to configure:

- Aspect ratio: 16:9, 9:16, 1:1.
- Output resolution: 720p and 1080p initially; 4K only if hardware and render limits allow it.
- Frame rate: 24 or 30 fps.
- Playback duration or speed.
- Route line style and marker style.
- Camera behavior: fixed, follow route, cinematic transitions.
- Show/hide date, time, distance, labels, and statistics.
- Intro and outro title.
- Optional user-provided audio file.
- Attribution/credits slate where required.

Use sensible defaults. Do not overload the first-time user with advanced controls.

### 8.6 Preview and export

- Browser preview should use the same timeline, camera path, and template settings as the final render.
- Provide play, pause, restart, and scrub controls.
- Show estimated render duration only as an estimate.
- Export progress must be visible.
- Provide clear error messages for failed rendering.
- Allow the user to cancel a render.
- Ensure the downloaded file has a meaningful filename.
- Clean up temporary files after successful or failed renders.

---

## 9. Animation engine design

Separate the animation timeline from the map renderer.

### 9.1 Shared animation model

Create a renderer-independent animation specification:

```ts
export interface AnimationScene {
  durationMs: number;
  fps: 24 | 30;
  aspectRatio: "16:9" | "9:16" | "1:1";
  journeys: AnimationJourney[];
  overlays: OverlayConfig[];
  camera: CameraKeyframe[];
  theme: ThemeConfig;
}

export interface AnimationJourney {
  journeyId: string;
  startMs: number;
  endMs: number;
  coordinates: [number, number][];
  pathType: "observed_points" | "source_polyline" | "interpolated_visual" | "routed_estimate";
  travelMode?: string;
}

export interface CameraKeyframe {
  timeMs: number;
  longitude: number;
  latitude: number;
  altitudeOrZoom: number;
  heading?: number;
  pitch?: number;
}
```

This is a design contract, not a requirement to use these exact names if implementation findings suggest a better model.

### 9.2 Animation capabilities

- Reveal route progressively based on playback time.
- Move a marker along the path.
- Interpolate marker position smoothly between known points.
- Keep marker orientation consistent with route direction where practical.
- Animate camera position and zoom using easing functions.
- Transition between selected journeys.
- Show date/location labels at the appropriate time.
- Support pause, resume, seek, and restart.
- Respect reduced-motion settings in the editor preview.
- Handle long journeys without creating huge numbers of DOM elements.

### 9.3 2D renderer

Use MapLibre GL JS:

- Route as GeoJSON source and line layer.
- Animate line progress by updating the rendered geometry or a progress property.
- Use a symbol/circle layer for the moving marker.
- Use camera easing for fly-to and follow modes.
- Support world wrap and antimeridian-crossing routes.
- Keep attribution visible.

### 9.4 3D renderer

Use CesiumJS:

- Render a WGS84 globe.
- Draw routes as polylines or geodesic arcs.
- Animate a moving point along the route.
- Animate camera position, heading, pitch, and altitude.
- Use a restrained visual theme with clear route contrast.
- Add a globe texture/imagery provider through the provider abstraction.
- Provide a no-token fallback.
- Do not assume photorealistic terrain, 3D buildings, or Google Earth imagery are available for free.

### 9.5 Cinematic camera movement

Create reusable camera path utilities:

- Wide globe introduction.
- Zoom to start point.
- Follow route.
- Pull back between distant journeys.
- Focus on destination.
- Smoothly transition to the next chapter.

Avoid abrupt camera jumps. Use easing and validate camera keyframes. For very distant points, use a globe-scale transition rather than a flat-map pan across the entire world.

---

## 10. Video rendering architecture

### 10.1 Rendering strategy

Use a deterministic frame-based render pipeline.

1. Build an immutable render job specification.
2. Resolve the selected journeys and template.
3. Calculate animation duration and frame count.
4. Render each frame at a known timestamp.
5. Encode frames using FFmpeg.
6. Optionally mux user-provided audio.
7. Add required attribution/credits.
8. Validate output file and metadata.
9. Return the file to the user.
10. Delete temporary frames and intermediate files.

### 10.2 Preferred implementation

Start with a browser-based renderer that can render frames from the same scene model used by preview. Use Playwright or a dedicated headless browser process to capture frames if required. Use FFmpeg to encode them.

Do not assume that recording a live browser tab with `MediaRecorder` will produce deterministic, high-quality output. It can be offered as a quick preview capture later, but it should not be the primary export path.

### 10.3 FFmpeg requirements

- Use a constant frame rate.
- Produce H.264 MP4 with broadly compatible pixel format (`yuv420p`).
- Set sensible bitrate/quality defaults.
- Preserve the requested aspect ratio.
- Validate frame dimensions.
- Handle missing audio gracefully.
- Do not shell-concatenate untrusted user input into command strings. Use safe subprocess argument arrays.
- Set render timeouts, cancellation, and maximum output limits.
- Capture FFmpeg stderr for diagnostics, but do not expose sensitive file paths to end users.

Example command shape (adapt after testing):

```bash
ffmpeg -framerate 30 -i frame-%06d.png \
  -c:v libx264 -pix_fmt yuv420p -crf 18 \
  -movflags +faststart output.mp4
```

### 10.4 Rendering limitations

A 3D globe with high-resolution imagery can be GPU-intensive. The app must:

- Detect and communicate unsupported WebGL/GPU conditions.
- Provide a lower-resolution preview mode.
- Allow 720p export on modest hardware.
- Avoid loading an entire huge Timeline into a single render layer.
- Simplify geometry for rendering while preserving the original source data.
- Offer progress and cancellation.

---

## 11. Backend API proposal

The first version may process files entirely in the browser. Add backend endpoints only where they provide a clear benefit, especially for video rendering.

Suggested API:

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Health check |
| POST | `/api/timeline/validate` | Validate an uploaded file |
| POST | `/api/timeline/parse` | Parse and normalize a Timeline export |
| POST | `/api/render-jobs` | Create a render job |
| GET | `/api/render-jobs/{job_id}` | Get job status/progress |
| POST | `/api/render-jobs/{job_id}/cancel` | Cancel a render |
| GET | `/api/render-jobs/{job_id}/download` | Download completed MP4 |
| DELETE | `/api/sessions/{session_id}` | Delete temporary session data |

API design requirements:

- Use Pydantic request/response models.
- Enforce upload size limits.
- Validate MIME type and actual file contents.
- Use generated IDs, not user-provided filesystem paths.
- Restrict download access to the session that created the job.
- Do not expose arbitrary filesystem access.
- Add render concurrency limits.
- Return structured errors with stable error codes.
- Do not store user Timeline data in PostgreSQL for the MVP unless a feature requires it.

Suggested render job states:

```text
queued -> validating -> rendering -> encoding -> completed
                                  \-> failed
                                  \-> cancelled
```

For the MVP, an in-memory job manager may be enough for local single-user use. If persistence or multi-user deployment is later required, introduce a queue such as Redis + RQ/Celery only after documenting the operational cost and security implications.

---

## 12. Suggested repository structure

Use a monorepo:

```text
chronoroute/
├── README.md
├── LICENSE
├── .gitignore
├── .env.example
├── docker-compose.yml
├── docs/
│   ├── ARCHITECTURE.md
│   ├── DATA_MODEL.md
│   ├── TIMELINE_FORMATS.md
│   ├── ANIMATION_ENGINE.md
│   ├── VIDEO_RENDERING.md
│   ├── DATA_SOURCES_AND_LICENSES.md
│   ├── PRIVACY_AND_SECURITY.md
│   ├── TESTING.md
│   └── ROADMAP.md
├── frontend/
│   ├── package.json
│   ├── src/
│   │   ├── app/
│   │   ├── components/
│   │   ├── features/
│   │   │   ├── upload/
│   │   │   ├── timeline/
│   │   │   ├── map/
│   │   │   ├── templates/
│   │   │   ├── preview/
│   │   │   └── export/
│   │   ├── map/
│   │   │   ├── providers/
│   │   │   ├── 2d/
│   │   │   └── 3d/
│   │   ├── animation/
│   │   │   ├── scene/
│   │   │   ├── timeline/
│   │   │   ├── camera/
│   │   │   └── easing/
│   │   ├── services/
│   │   ├── stores/
│   │   ├── types/
│   │   └── utils/
│   └── tests/
├── backend/
│   ├── pyproject.toml
│   ├── app/
│   │   ├── main.py
│   │   ├── api/
│   │   ├── core/
│   │   ├── importers/
│   │   ├── domain/
│   │   ├── schemas/
│   │   ├── services/
│   │   ├── rendering/
│   │   └── storage/
│   └── tests/
├── fixtures/
│   ├── synthetic/
│   ├── legacy/
│   └── current/
├── scripts/
└── renders/                 # ignored by git
```

The exact structure can evolve, but preserve clear boundaries between parsing, domain logic, map rendering, animation, and video encoding.

---

## 13. Security and privacy requirements

Treat every uploaded file as untrusted input.

- Enforce maximum upload size and maximum record count.
- Validate JSON nesting/depth where practical.
- Protect against ZIP path traversal if ZIP import is supported.
- Never execute content from uploaded files.
- Never trust filenames or file extensions.
- Use random temporary filenames.
- Keep temporary files outside the web root.
- Delete files on completion, failure, cancellation, and expiry.
- Avoid logging coordinates, place labels, or raw payloads.
- Avoid sending location data to external services by default.
- Apply request timeouts and render resource limits.
- Prevent path traversal in render/download endpoints.
- Restrict CORS to configured origins.
- Keep secrets in environment variables; commit only `.env.example`.
- Do not place API tokens in frontend source code unless the provider explicitly documents that token as public and restrictable.
- Add a privacy notice explaining local versus server-side processing.

---

## 14. Testing strategy

Tests are a required part of implementation, not a final optional task.

### 14.1 Parser tests

Create synthetic fixtures for:

- Empty JSON.
- Invalid JSON.
- Legacy format.
- Current format.
- Missing fields.
- Null values.
- Invalid coordinates.
- Duplicate points.
- Out-of-order timestamps.
- Timezone offsets.
- Segments with no route geometry.
- Very large files.
- Mixed valid and invalid records.

Do not commit real personal Timeline exports. Use synthetic data only.

### 14.2 Domain tests

Test:

- Journey grouping.
- Gap-based journey splitting.
- Date filtering.
- Distance calculations.
- Duration calculations.
- Duplicate handling.
- Antimeridian routes.
- Empty and single-point journeys.
- Large route simplification.
- Provenance preservation.

### 14.3 Frontend tests

Test:

- Upload and error states.
- Import summary.
- Date filtering.
- Journey selection.
- Template selection.
- Preview controls.
- Responsive layouts.
- WebGL unavailable fallback.
- Provider failure fallback.
- Export progress and cancellation.

### 14.4 End-to-end tests

Use Playwright with synthetic fixtures:

1. Open app.
2. Upload synthetic Timeline JSON.
3. Confirm import summary.
4. Select a date range.
5. Select a journey.
6. Choose Classic 2D.
7. Preview and scrub.
8. Export a short low-resolution video.
9. Verify the MP4 exists and has valid metadata.
10. Delete the session and verify temporary data is removed.

For the 3D template, add a smoke test that checks the globe initializes and route entities are created. Avoid brittle pixel-perfect tests across different GPUs.

---

## 15. Development phases and acceptance criteria

Implement sequentially. Do not start the next phase until the current phase works and has tests.

### Phase 0 — Repository and engineering foundation

Tasks:
- Create frontend and backend applications.
- Configure linting, formatting, type checking, and tests.
- Add `.env.example`.
- Add a basic health endpoint.
- Add documentation skeleton.
- Add synthetic Timeline fixtures.

Acceptance:
- One documented command starts the frontend and backend.
- Lint, type-check, and test commands run successfully.
- No secrets are committed.

### Phase 1 — Timeline import and normalization

Tasks:
- Inspect representative, legally obtained export examples.
- Build format detection.
- Implement legacy/current parser adapters based on actual fixtures.
- Build canonical models.
- Validate coordinates and timestamps.
- Produce an import report with warnings.

Acceptance:
- Supported fixtures parse correctly.
- Unsupported formats fail with actionable messages.
- Invalid rows are reported rather than silently ignored.
- No personal data is written to application logs.

### Phase 2 — Timeline explorer

Tasks:
- Build upload screen.
- Build import summary.
- Build journey list and filters.
- Build statistics.
- Build a basic 2D map view.

Acceptance:
- User can upload a fixture, inspect journeys, filter dates, and select journeys.
- Map uses actual normalized coordinates.
- UI identifies approximate/derived paths.

### Phase 3 — Classic 2D animation

Tasks:
- Create shared animation scene model.
- Animate route reveal.
- Animate moving marker.
- Add camera follow and easing.
- Add date/location overlays.
- Add play/pause/restart/scrub.

Acceptance:
- Animation is deterministic for the same scene configuration.
- Preview works without a paid API key.
- Empty and single-point journeys do not crash.

### Phase 4 — Video export

Tasks:
- Build frame renderer.
- Integrate FFmpeg.
- Add render job lifecycle.
- Add progress, cancellation, and cleanup.
- Export 720p and 1080p MP4.

Acceptance:
- A synthetic journey can be exported to a playable MP4.
- Output frame rate, aspect ratio, and dimensions are correct.
- Failed/cancelled jobs clean up temporary files.
- Export does not require a paid rendering service.

### Phase 5 — 3D globe

Tasks:
- Integrate CesiumJS.
- Build no-token globe fallback.
- Add route polylines/arcs and moving marker.
- Add camera keyframes and smooth transitions.
- Add provider abstraction and attribution.

Acceptance:
- Globe works without a Cesium ion token using the fallback configuration.
- Route and marker animation work.
- Imagery provider failure does not break the rest of the app.
- The UI does not imply that optional paid imagery is included for free.

### Phase 6 — Cinematic templates

Tasks:
- Implement Minimal Documentary.
- Implement Cinematic Flyover.
- Implement Year in Review.
- Add title cards and credits.
- Add aspect ratios and customization.

Acceptance:
- All templates use the same normalized data and animation scene contract.
- Template-specific code does not parse source JSON.
- Each template has a preview and export test.

### Phase 7 — Hardening and polish

Tasks:
- Performance profiling.
- Large-file testing.
- Accessibility.
- Mobile/responsive behavior.
- Privacy review.
- License and attribution review.
- Documentation and local deployment guide.

Acceptance:
- No critical console errors in supported browsers.
- Large imports fail gracefully or process in bounded chunks.
- All third-party data sources are documented.
- Privacy and deletion behavior are tested.
- README setup instructions work on a clean machine.

---

## 16. OpenCode agent instructions

The coding agent must follow these instructions throughout development.

### 16.1 Work incrementally

- Read this README and all relevant docs before changing code.
- Start by inspecting the existing repository. Do not overwrite existing work blindly.
- Create a concise implementation plan for the current phase.
- Implement one vertical slice at a time.
- Run relevant tests after each meaningful change.
- Fix regressions before continuing.
- Update documentation when architecture or behavior changes.
- Do not mark a phase complete unless its acceptance criteria are satisfied.

### 16.2 Engineering quality

- Use small, cohesive modules and clear class/function responsibilities.
- Prefer pure functions for parsing, normalization, statistics, and animation calculations.
- Keep API routes thin; business logic belongs in services/domain modules.
- Use explicit types and validation.
- Avoid giant components, giant utility files, global mutable state, and duplicated logic.
- Do not hide errors with broad exception handlers.
- Do not return fake success responses or placeholder data in production paths.
- Use dependency injection for external providers.
- Add comments for non-obvious geospatial and timing logic, not for every line.
- Avoid premature microservices and unnecessary infrastructure.

### 16.3 Dependency and resource rules

- Prefer actively maintained open-source packages.
- Check license, maintenance status, browser support, and security advisories before adding dependencies.
- Pin versions and commit lockfiles.
- No paid API may be required for core functionality.
- No secret/token may be required for the default local demo.
- Never use Google Earth imagery or scrape Google Maps.
- Never use the public OpenStreetMap standard tile server as an unlimited production backend.
- Do not bundle copyrighted music, photos, or video assets.
- Keep an explicit list of external services and their terms.

### 16.4 Agent workflow

For every task:

1. State the phase and objective.
2. Inspect relevant files.
3. List the files to create/change.
4. Implement the smallest complete solution.
5. Add or update tests.
6. Run tests, lint, and type checks.
7. Summarize changed files, commands run, results, and known limitations.
8. Update the project checklist.

If a requirement is ambiguous, choose the safest implementation that preserves source data and avoids external services. Record the decision in the relevant documentation.

### 16.5 Do not

- Implement all phases in one huge code generation pass.
- Invent Timeline fields or assume an undocumented schema.
- Fake route geometry or label estimates as exact history.
- Introduce a paid dependency to make a demo work.
- store raw Timeline exports indefinitely.
- expose private coordinates in logs, URLs, screenshots, or test reports.
- claim that 4K rendering works before measuring it on target hardware.
- use a provider's free tier without checking its current terms.

---

## 17. Local development expectations

Provide a straightforward local developer experience.

Expected commands should be documented once the repository is created. A target interface could look like:

```bash
# Frontend
cd frontend
npm install
npm run dev

# Backend
cd backend
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -e ".[dev]"
uvicorn app.main:app --reload
```

If FFmpeg is not installed, show a clear setup message and link to its official installation instructions. Do not silently disable export.

The project should include:
- `.env.example`
- `.gitignore`
- reproducible dependency lockfiles
- synthetic demo data
- setup instructions for Windows, Linux, and macOS
- troubleshooting for WebGL and FFmpeg

---

## 18. Definition of done

The first production-quality MVP is complete only when a user can:

- Upload a supported Timeline JSON file.
- Receive a clear import report.
- Explore journeys on a 2D map.
- Filter and select journeys.
- Choose at least the Classic 2D and 3D Globe templates.
- Preview route animation with play/pause/seek.
- Export a valid MP4 without a paid API or rendering service.
- See attribution where required.
- Delete their session data.
- Use the app without exposing their raw location history to third parties by default.

The application must be honest about unsupported export formats, missing route geometry, approximate distances, and imagery limitations.

---

## 19. Official documentation and license references

Use these as starting points. Re-check current terms before deployment because provider policies can change.

- [MapLibre GL JS documentation](https://maplibre.org/maplibre-gl-js/docs/)
- [MapLibre GL JS source and license](https://github.com/maplibre/maplibre-gl-js)
- [CesiumJS documentation](https://cesium.com/learn/cesiumjs-learn/)
- [CesiumJS license and content-source notes](https://github.com/CesiumGS/cesium)
- [Turf.js documentation](https://turfjs.org/docs/)
- [FFmpeg documentation](https://ffmpeg.org/documentation.html)
- [Remotion license and pricing](https://www.remotion.dev/docs/license/pricing)
- [OpenStreetMap tile usage policy](https://operations.osmfoundation.org/policies/tiles/)
- [Natural Earth data](https://www.naturalearthdata.com/)
- [NASA Earth Observatory](https://earthobservatory.nasa.gov/)
- [FastAPI documentation](https://fastapi.tiangolo.com/)
- [Pydantic documentation](https://docs.pydantic.dev/)
- [Playwright documentation](https://playwright.dev/docs/intro)

---

## 20. First task for the OpenCode agent

**Do not start implementing the entire product immediately.**

Begin with repository inspection and a technical discovery report:

1. Confirm the exact Timeline export formats that can be supported using real sample fixtures or documented examples.
2. Propose the canonical normalized data model.
3. Verify the selected frontend/backend package versions and licenses.
4. Verify a no-token 2D map and no-token 3D globe approach.
5. Verify a local FFmpeg export proof of concept.
6. Identify any imagery/tile source limitations.
7. Present the Phase 0 and Phase 1 implementation plan.

After approval, implement **Phase 0**, then **Phase 1**. Do not proceed to animation until the normalized journey data is reliable.

**Product success criterion:** a user should be able to upload their own Timeline export and see an accurate, understandable representation of their journeys before any cinematic effects are added.
