# Video Rendering

> Status: planned (Phase 4). FFmpeg is **not yet installed** on the dev machine; Phase 4 code will check for it and show a clear install message.

## Deterministic frame pipeline (target)

1. Build an immutable render job specification (journeys, scene settings, fps, dimensions, template).
2. Validate resolution/aspect ratio (`16:9`, `9:16`, `1:1`) and frame count bounds.
3. Render frame `i` at exact timestamp `t_ms = i * 1000 / fps` using the same scene model as preview.
4. Capture frames via headless browser (Playwright) — not `MediaRecorder` tab capture, which is non-deterministic.
5. Encode with FFmpeg using safe argument arrays (never shell-concatenate user strings).
6. Optionally mux user-provided audio (re-encoded/trimmed cleanly to video length).
7. Include required attribution/credits slate.
8. Validate output (container, codec, fps, dimensions) and return file with a meaningful filename.
9. Delete temporary frames and intermediates on success, failure, and cancellation.

## Planned FFmpeg command shape (verify in Phase 4)

```bash
ffmpeg -framerate 30 -i frame-%06d.png \
  -c:v libx264 -pix_fmt yuv420p -crf 18 \
  -movflags +faststart output.mp4
```

## Job lifecycle & safety

- States: `queued -> validating -> rendering -> encoding -> completed` (or `failed` / `cancelled`).
- In-memory job manager acceptable for local single-user MVP.
- Enforce max concurrent renders (default 1–2), render timeouts, max output sizes, generated random job IDs, and session-scoped download access.
- Do not log user coordinates or expose internal filesystem paths in API errors.
