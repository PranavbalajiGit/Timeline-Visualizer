# Data Sources and Licenses

> Status: candidate registry. **Nothing here grants usage rights by itself** — verify exact terms, quotas, and attribution requirements before enabling any source beyond local/no-token defaults.

Last verification date for this registry entry set: **not verified against live terms yet** (Phase 0 skeleton). Update the date in each row when checked against the linked official page.

## Required fallback modes (README §5.1)

1. **Local/basic globe mode** — locally bundled or locally generated texture/boundaries (public domain / permissive license). Must work without a token.
2. **Open map mode** — MapLibre GL JS with a configured, permitted style/tile provider.
3. **Optional imagery mode** — operator-configured imagery source with visible attribution and terms.

## Candidate sources registry

| Source | URL | Library / Data license | Attribution (draft — confirm before use) | Key restrictions & notes | Verified date |
|---|---|---|---|---|---|
| MapLibre GL JS | https://github.com/maplibre/maplibre-gl-js | Library: BSD-3-Clause | Library BSD notice (bundled); map attribution comes from style/tile source | Library is not a tile service; do not assume tile rights. | Pending verification |
| CesiumJS | https://github.com/CesiumGS/cesium | Library: Apache-2.0 | Library copyright notice as required by Apache-2.0 | Works without Cesium ion token if imagery/terrain providers are local/basic. Ion content has separate terms. | Pending verification |
| Natural Earth | https://www.naturalearthdata.com/ | Public domain | "Made with Natural Earth" (appreciated, confirm requirements) | Suitable for small-scale boundaries / globe vector texture generation. | Pending verification |
| NASA Blue Marble / Earth Observatory | https://earthobservatory.nasa.gov/ | NASA imagery usage policy (generally free, verify specific asset) | Credit specific NASA source as stated on asset page | Verify exact asset page terms, logo restrictions, and credit text before bundling. | Pending verification |
| OpenStreetMap data (self-hosted tiles) | https://www.openstreetmap.org/copyright | ODbL 1.0 (data) | "© OpenStreetMap contributors" | ODbL attribution required on map and in video credits where required. | Pending verification |
| OpenStreetMap standard tile servers | https://operations.osmfoundation.org/policies/tiles/ | Separate tile usage policy | "© OpenStreetMap contributors" | **Must not be used as an unlimited production tile backend.** Heavy/video tile fetching from standard tile servers is inappropriate. | Policy known — never use as bulk tile API |
| Self-hosted vector/raster tiles | Operator-defined | Depends on underlying data (e.g., ODbL for OSM-derived) | Must pass through provider attribution | Preferred for predictable local/production use when operator hosts tiles. | Operator-configured |
| Cesium ion (optional only) | https://cesium.com/ | Proprietary service terms | Per Cesium ion terms | Optional adapter only; never required for core features. Check plan quotas/terms. | Pending verification |

## Attribution rules

- Keep map attribution visible on screen and include provider attribution in exported video credits where license requires it.
- Do not remove attribution from screenshots or videos.
- Never scrape or use Google Earth / Google Maps proprietary imagery or UI.
- Do not bundle copyrighted music, photos, or video; only public-domain / properly licensed local assets.
