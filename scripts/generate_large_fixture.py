"""Generate a large SYNTHETIC legacy-format fixture for bounded-size/performance tests.

Never commits real personal data. Writes to tmp/fixtures/ (gitignored by default).

Usage:
    python scripts/generate_large_fixture.py --count 100000
"""

import argparse
import json
from pathlib import Path

BASE_LAT_E7 = 130_827_000
BASE_LNG_E7 = 802_707_000
BASE_TS_MS = 1_700_000_000_000


def build_payload(count: int) -> dict[str, list[dict[str, object]]]:
    locations: list[dict[str, object]] = []
    for i in range(count):
        # Small deterministic synthetic walk; includes a periodic duplicate to mimic real data.
        step = i // 2 if i % 97 == 0 else i
        locations.append(
            {
                "latitudeE7": BASE_LAT_E7 + (step % 5000),
                "longitudeE7": BASE_LNG_E7 + (step % 7000),
                "accuracy": 15,
                "timestampMs": str(BASE_TS_MS + i * 60_000),
                "synthetic": True,
            }
        )
    return {"locations": locations}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--count", type=int, default=100_000, help="Number of synthetic points.")
    parser.add_argument(
        "--output",
        type=Path,
        default=Path("tmp/fixtures/large_synthetic_locations.json"),
        help="Output path (default: tmp/fixtures/large_synthetic_locations.json).",
    )
    args = parser.parse_args()

    if args.count <= 0:
        parser.error("--count must be positive")

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", encoding="utf-8") as fh:
        json.dump(build_payload(args.count), fh)

    print(f"Wrote {args.count} synthetic points to {args.output} ({args.output.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
