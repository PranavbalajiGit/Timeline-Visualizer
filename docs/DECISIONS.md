# Decisions

Record implementation decisions here so future sessions don't re-litigate them. Keep entries short and dated.

## 2026-03-13 — Planning

- **Follow README phases strictly.** No animation work until Phase 1 normalized data is reliable (per README §20).
- **Session-based execution.** Work is split into small sessions with explicit verify/handoff steps to handle token/context limits. See `docs/IMPLEMENTATION_PLAN.md`.
- **Progress tracking.** `PROGRESS.md` is the source of truth for status, blockers, and the next session.
- **Safety defaults.** Synthetic fixtures only; no raw coordinates in logs; no paid/required third-party APIs for core features; provider logic behind adapters.

## 2026-03-13 — Session 1 scaffold choices
- **Decision:** Frontend dev uses Vite proxy (`/api` -> `VITE_API_TARGET`, default `http://localhost:8000`); backend CORS restricted via `CORS_ORIGINS` env to localhost origins by default.
- **Why:** Avoid hardcoding API URLs in components; keep local dev and production paths aligned without CORS surprises.
- **Impact:** Frontend components can call relative `/api/...` paths in dev.

- **Decision:** `frontend` `npm run lint` runs `tsc --noEmit` for now; ESLint/Prettier added in Session 2.
- **Why:** Keep Phase 0 scaffold small while ensuring type safety; avoid rushing linter config in Session 1.
- **Impact:** Type errors fail lint until ESLint lands in Session 2.

- **Decision:** Backend dev lockfile generated via `pip freeze` into `backend/requirements-dev.lock` (excludes editable project itself).
- **Why:** Provide a reproducible pin set without adding new packaging tooling yet.
- **Impact:** `pyproject.toml` uses bounded ranges; lockfile records exact resolved versions.

- **Decision:** Commits happen only when requested, on a new branch, in the user's requested count (future target: 7–8 commits per session); no PRs opened by the agent.
- **Why:** User prefers reviewing and merging PRs into `main` manually.
- **Impact:** Agent creates logical, individually coherent commits on feature branches and stops there.

## 2026-03-13 — Branch naming convention
- **Decision:** Use conventional, professional branch names in `type/short-kebab-summary` format (`feat/...`, `fix/...`, `chore/...`, `refactor/...`, `test/...`, `docs/...`). Examples: `feat/scaffold`, `feat/timeline-parser`, `feat/timeline-explorer`, `feat/video-export`. Never include session or phase numbers.
- **Why:** User requested standard developer-style branch naming (e.g., `feat/scaffold`).
- **Impact:** Current branch renamed to `feat/scaffold`; future branches follow this format.

## 2027-01-01 — Session 2 tooling, testing, and fixtures
- **Decision:** Use ESLint 9 flat config (`typescript-eslint`, `react-hooks`, `react-refresh`) plus Prettier (`eslint-config-prettier` last to disable style conflicts). Backend uses `ruff check`, `ruff format --check`, `mypy app tests`, `pytest`.
- **Why:** Standard, maintainable quality gates runnable via one command (`scripts/verify.ps1` / `scripts/verify.sh`).
- **Impact:** `npm run lint` now runs real ESLint (not `tsc`); `npm run format:check` gates formatting.

- **Decision:** Upgrade Vitest to `^5` (`5.1.2`) with `jsdom` + React Testing Library + `@testing-library/jest-dom`.
- **Why:** `@testing-library/jest-dom@8` requires `vitest >=5 <6`; upgrading also eliminated the dev-dependency `npm audit` findings (0 vulnerabilities).
- **Impact:** `src/smoke.test.ts` replaced with real component tests in `src/App.test.tsx`.

- **Decision:** Demo dataset fixture (`fixtures/synthetic/demo_locations.json`) uses the legacy `locations` shape and routes through the real upload/parse path.
- **Why:** Prevents special-case demo parsing logic in production code (README §16.2).
- **Impact:** Demo button in Phase 2 will load the same upload flow as real files.

- **Decision:** Treat `fixtures/legacy/*` and `fixtures/current/*` as candidate format approximations until verified against legally obtained sample structures.
- **Why:** README forbids assuming undocumented Timeline schemas; committing real personal exports is forbidden.
- **Impact:** `docs/TIMELINE_FORMATS.md` tracks open verification items; parser code stays adapter-based and schema-tolerant.

<!-- Add new decisions below this line. Format:
## YYYY-MM-DD — Short title
- **Decision:** ...
- **Why:** ...
- **Impact:** ...
-->