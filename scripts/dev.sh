#!/usr/bin/env bash
# Starts backend and frontend dev servers on Linux/macOS (Ctrl+C stops both).
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PY="$REPO_ROOT/backend/.venv/bin/python"

if [ ! -x "$PY" ]; then
  echo "Backend virtualenv not found at $PY." >&2
  exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "Note: ffmpeg is not on PATH. Video export (Phase 4) requires FFmpeg: https://ffmpeg.org/download.html"
fi

cleanup() {
  jobs -p | xargs -r kill
}
trap cleanup EXIT INT TERM

(cd "$REPO_ROOT/backend" && exec "$PY" -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000) &
(cd "$REPO_ROOT/frontend" && exec npm run dev) &

echo "Backend:  http://localhost:8000"
echo "Frontend: http://localhost:5173"
wait
