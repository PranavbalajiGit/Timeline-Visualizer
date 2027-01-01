#!/usr/bin/env bash
# Runs all local lint, format, type-check, test, and build checks on Linux/macOS.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PY="$REPO_ROOT/backend/.venv/bin/python"

if [ ! -x "$PY" ]; then
  echo "Backend virtualenv not found at $PY. Create it with:" >&2
  echo "  cd backend && python3 -m venv .venv && .venv/bin/python -m pip install -e '.[dev]'" >&2
  exit 1
fi

echo "==> Backend checks"
cd "$REPO_ROOT/backend"
"$PY" -m ruff check .
"$PY" -m ruff format --check .
"$PY" -m mypy app tests
"$PY" -m pytest -q

echo "==> Frontend checks"
cd "$REPO_ROOT/frontend"
npm run format:check
npm run lint
npm run typecheck
npm run test
npm run build

echo "All checks passed."
