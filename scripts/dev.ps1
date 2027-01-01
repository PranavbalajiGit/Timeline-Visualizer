# Starts frontend and backend dev servers on Windows in separate PowerShell windows.
# Usage: powershell -ExecutionPolicy Bypass -File scripts\dev.ps1
$RepoRoot = Split-Path -Parent $PSScriptRoot
$BackendDir = Join-Path $RepoRoot "backend"
$FrontendDir = Join-Path $RepoRoot "frontend"
$Py = Join-Path $BackendDir ".venv\Scripts\python.exe"

if (-not (Test-Path $Py)) {
    Write-Error "Backend venv not found at $Py. Run: cd backend; python -m venv .venv; .\.venv\Scripts\python -m pip install -e `".[dev]`""
    exit 1
}

if (-not (Test-Path (Join-Path $FrontendDir "node_modules"))) {
    Write-Error "Frontend dependencies not installed. Run: cd frontend; npm install"
    exit 1
}

$ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue
if (-not $ffmpeg) {
    Write-Host "Note: 'ffmpeg' is not on PATH. Video export (Phase 4) requires FFmpeg: https://ffmpeg.org/download.html" -ForegroundColor Yellow
}

Write-Host "Starting backend on http://localhost:8000 ..."
Start-Process powershell -WorkingDirectory $BackendDir -ArgumentList @(
    "-NoExit", "-Command", "& '$Py' -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000"
)

Write-Host "Starting frontend on http://localhost:5173 ..."
Start-Process powershell -WorkingDirectory $FrontendDir -ArgumentList @(
    "-NoExit", "-Command", "npm run dev"
)

Write-Host "Both dev servers launched in separate windows. Close those windows to stop them." -ForegroundColor Green
