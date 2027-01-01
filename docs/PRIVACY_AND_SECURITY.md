# Privacy and Security

> Status: baseline policy established; enforcement tests expand through Phases 1–7.

## Core commitments

1. **Local-first processing**: process Timeline files in the browser where practical. Backend processing is local-only by default and does not persist raw uploads.
2. **No telemetry by default**: no analytics scripts, error trackers, or third-party beacons.
3. **No secret-required demo**: default demo works without tokens or API keys.

## Untrusted input handling

- Enforce upload size limit and maximum record count (Phase 1/2). Reject oversize payloads early (`413` / structured error).
- Validate JSON syntax and practical nesting depth; never execute content from uploaded files.
- Do not trust file extensions or MIME types — verify content structure.
- If ZIP import is ever added, extract only in memory or an isolated temp directory after checking member names for path traversal (`..`, absolute paths) and compressed size limits.
- Render/download paths use server-generated random IDs only; never accept user-supplied filesystem paths.

## Logging & error rules

- **Never log** raw coordinates, `latitudeE7`/`longitudeE7`, place names, addresses, full JSON payloads, or uploaded filenames.
- Error responses return stable codes and safe messages; never echo raw payloads or internal filesystem paths to users.
- FFmpeg stderr is captured for local diagnostics in server logs with paths redacted, not exposed verbatim to clients.

## Network & external requests

- CORS restricted to `CORS_ORIGINS` (defaults to local dev origins).
- Map tiles/imagery and any optional geocoding/routing are external requests: default to local/basic sources and disclose external requests clearly.
- Do not send location data to third-party geocoding/routing services without explicit user action and clear disclosure.

## Lifecycle & deletion

- Temporary render directories use random names outside any public web root.
- Cleanup runs on completion, failure, cancellation, and expiry (`renders/` / temp dirs are gitignored).
- App provides a visible **Delete session data** action (clears client state and calls session cleanup API once implemented).

## Privacy notice (for UI, Phase 2)

> Your Timeline file can reveal sensitive places and routines. By default, ChronoRoute processes data locally on your machine and does not store your uploaded file on any external service. Map imagery/tiles may be loaded from a configured provider when a map is shown; check Settings for local/basic modes. Use "Delete session data" to clear your session.
