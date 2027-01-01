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
.\.venv\Scripts\python -m mypy app
.\.venv\Scripts\python -m pytest -q
```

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
npm run lint        # currently runs tsc --noEmit (ESLint setup in Session 2)
npm run typecheck   # tsc --noEmit
npm run test        # vitest run
npm run build       # tsc -b && vite build
```

## Known scaffold notes (Session 1)

- `npm run lint` currently performs strict TypeScript checking; ESLint/Prettier are scheduled for Session 2.
- Frontend `npm audit` reported 3 dev-dependency vulnerabilities (1 moderate, 2 critical) via vitest/tinypool transitive packages; they affect the local test runner, not production runtime. Revisit dependency versions in Session 2 hardening.
- Starlette test client emits a deprecation warning recommending `httpx2` in this newer dependency set; tests still pass. Track upstream FastAPI/Starlette TestClient compatibility before switching.