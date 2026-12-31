# Decisions

Record implementation decisions here so future sessions don't re-litigate them. Keep entries short and dated.

## 2026-03-13 — Planning

- **Follow README phases strictly.** No animation work until Phase 1 normalized data is reliable (per README §20).
- **Session-based execution.** Work is split into small sessions with explicit verify/handoff steps to handle token/context limits. See `docs/IMPLEMENTATION_PLAN.md`.
- **Progress tracking.** `PROGRESS.md` is the source of truth for status, blockers, and the next session.
- **Safety defaults.** Synthetic fixtures only; no raw coordinates in logs; no paid/required third-party APIs for core features; provider logic behind adapters.

<!-- Add new decisions below this line. Format:
## YYYY-MM-DD — Short title
- **Decision:** ...
- **Why:** ...
- **Impact:** ...
-->