# Data Model

> Status: draft contract for Phase 1. Pydantic models (`backend/app/domain/models.py`) are scheduled in Session 3 and will be refined against validated fixtures.

## Canonical normalized timeline (`schema_version = "1.0"`)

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
  "journeys": [],
  "stops": [],
  "warnings": []
}
```

## Path provenance (mandatory on every path)

Every path carries a provenance `type` so estimates are never presented as historical ground truth:

- `observed_points` — coordinates explicitly present in the Timeline export.
- `source_polyline` — geometry encoded/provided by the source export.
- `interpolated_visual` — visual continuity line only (not the exact route travelled).
- `routed_estimate` — geometry from an optional routing engine (never called by default).

## Coordinate & time rules

- Internal canonical coordinate order for path geometry is GeoJSON **`[longitude, latitude]`**.
- Point objects (`start`, `end`, stops) use named `{"latitude": ..., "longitude": ...}` fields to avoid ambiguity.
- Validate `latitude` in `[-90, 90]` and `longitude` in `[-180, 180]`.
- Timestamps normalized to **UTC ISO-8601** (`...Z`); retain original offset/timezone string when present.

## Journey fields (initial)

`id`, `start_time`, `end_time`, `travel_mode` (nullable/unknown allowed), `start`, `end`, `path` (`type` + `coordinates`), `distance_meters` (nullable; straight-line estimates labelled as estimates), `duration_seconds` (nullable), `confidence` (nullable), `source_segment_ids` (`string[]`), internal `source_metadata` (non-public/raw preservation where safe, never logged).

## Grouping and statistics rules (planned)

- Grouping and gap-splitting thresholds must be configurable constants with unit tests (no magic numbers inline).
- Overlapping segments must not double-count distance/duration.
- Distance computed via great-circle (haversine) or Turf.js distance is always labelled an **estimate**.
