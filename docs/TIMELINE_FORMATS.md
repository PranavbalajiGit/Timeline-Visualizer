# Timeline Formats

> Status: candidate format catalog for Phase 1. Fixtures are synthetic approximations of documented structures; **verify against legally obtained sample exports before claiming format support** (README §20).

## Why schema tolerance matters

Google Timeline exports vary by:
- Takeout legacy location history vs semantic location history exports.
- Newer on-device / Google Account location history formats.
- Device OS, Android/iOS settings, and export date.

Filename alone (`Timeline.json`, `Records.json`, `Location History.json`) is never sufficient — detection must inspect structure (`can_parse`).

## Candidate format families (to verify in Phase 1)

| Family | Top-level structure | Key fields (candidate) | Fixture |
|---|---|---|---|
| Legacy Location History | `{ "locations": [...] }` | `latitudeE7`, `longitudeE7`, `timestampMs` (string ms), `accuracy` | `fixtures/legacy/location_history_e7.json` |
| Semantic Location History | `{ "timelineObjects": [...] }` | `placeVisit` (`location`, `duration`) and `activitySegment` (`startLocation`, `endLocation`, `duration`, `activityType`, `distance`) | `fixtures/legacy/semantic_location_history.json` |
| Records-style export | `{ "records": [...] }` | `lat`, `lng` (string decimals), ISO `timestamp` | `fixtures/current/records_format.json` |
| Semantic segments export | `{ "semanticSegments": [...] }` | `startTime`, `endTime`, `visit` / `activity` / `timelinePath` | `fixtures/current/semantic_segments.json` |

## Open verification items (README §20 item 1)

1. Obtain or locate legally obtained real sample excerpts and **convert them to synthetic equivalents** before committing (never commit real personal exports).
2. Confirm how current exports encode `latLng` (string `"lat,lng"`, `{"latitude":..., "longitude":...}`, or E7 integers) and timestamps (ISO string vs epoch ms).
3. Confirm whether activity segments include encoded polylines in target formats and decode only verified encodings.
4. Document unsupported shapes explicitly so detector failures return actionable error codes.

## Import error & warning policy

- Malformed JSON -> structured parse error with clear message (no raw payload echoed).
- Unknown top-level structure -> `UNSUPPORTED_TIMELINE_FORMAT` with hints.
- Partially invalid rows -> rejected rows counted in `import_summary.rejected_records`, with categorized warning codes; never silently dropped.
- Raw field names like place names or coordinates must not appear in logs.
