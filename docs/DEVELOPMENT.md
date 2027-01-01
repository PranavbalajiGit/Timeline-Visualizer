# Local Development

ChronoRoute is a monorepo with a React/Vite frontend (`frontend/`) and a FastAPI backend (`backend/`). No paid API keys or tokens are required for the default local setup.

## Prerequisites

- **Node.js** (tested with Node 22 / npm 10 on Windows)
- **Python** (tested with Python 3.12 on Windows; `requires-python = ">=3.11"`)
- **FFmpeg** — **required only for video export (Phase 4)**.
  - Currently **not installed on PATH** on the dev machine (`ffmpeg` was not recognized).
  - Install from the official project: <https://ffmpeg.org/download.html>
  - Verify with `ffmpeg -version`. Export is never silently disabled; the UI will show a clear setup message when FFmpeg is missing (implemented in Phase 4).

## Environment variables

Copy `.env.example` to `.env` if you want local overrides:

| Variable | Default | Purpose |
|---|---|---|
| `BACKEND_HOST` | `127.0.0.1` | Local bind host (used by manual uvicorn invocation) |
| `BACKEND_PORT` | `8000` | Local API port |
| `CORS_ORIGINS` | `http://localhost:5173,http://127.0.0.1:5173` | Comma-separated allowed browser origins |
| `VITE_API_TARGET` | `http://localhost:8000` | Vite dev server proxy target for `/api` |

Never commit `.env` or real tokens. Only `.env.example` is tracked.

## Backend (FastAPI)

### Windows (PowerShell)

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -e ".[dev]"
# OR install the exact tested versions from the lockfile, then editable package without deps:
# python -m pip install -r requirements-dev.lock; python -m pip install --no-deps -e .

uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

### Linux / macOS

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -e ".[dev]"
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Health check: `http://localhost:8000/api/health` -> `{"status":"ok"}`

### Backend quality checks (from `backend/`)

Windows PowerShell (using the venv interpreter directly, no activation needed):

```powershell
.\.venv\Scripts\python -m ruff check .
.\.venv\Scripts\python -m ruff format --check .
.\.venv\Scripts\python -m mypy app tests
.\.venv\Scripts\python -m pytest -q
```

## Helper scripts (`scripts/`)

- **Start both servers locally (Windows):** `powershell -ExecutionPolicy Bypass -File scripts\dev.ps1` (opens backend and frontend in separate PowerShell windows; close them to stop).
- **Start both servers locally (Linux/macOS):** `bash scripts/dev.sh` (`Ctrl+C` stops both).
- **Run all quality gates:**
  - Windows: `powershell -ExecutionPolicy Bypass -File scripts\verify.ps1`
  - Linux/macOS: `bash scripts/verify.sh`
- **Generate large synthetic fixture (on demand, gitignored):** `python scripts/generate_large_fixture.py --count 100000` (writes to `tmp/fixtures/`).

## Frontend (React + TypeScript + Vite)

### Install and run (all platforms)

```bash
cd frontend
npm install
npm run dev
```

Open `http://localhost:5173`. In dev mode Vite proxies `/api/*` to `VITE_API_TARGET` (default `http://localhost:8000`).

### Frontend quality checks (from `frontend/`)

```bash
npm run lint          # ESLint (flat config, react-hooks, typescript-eslint)
npm run format:check  # Prettier check (npm run format to auto-format)
npm run typecheck     # tsc --noEmit
npm run test          # vitest run (jsdom + React Testing Library)
npm run build         # tsc -b && vite build
```

## Known scaffold notes (Phase 0)

- Vitest was upgraded to v5 (and `jsdom` + React Testing Library added) in Session 2, which also resolved the earlier dev-dependency `npm audit` findings (`npm audit` now reports 0 vulnerabilities).
- Starlette test client emits a deprecation warning recommending `httpx2` in this newer dependency set; tests still pass. Track upstream FastAPI/Starlette TestClient compatibility before switching.
- `ffmpeg` is only required starting Phase 4; `scripts/dev.ps1` prints an informational reminder when `ffmpeg` is not on PATH.