# Runs all local lint, format, type-check, test, and build checks on Windows.
# Usage: powershell -ExecutionPolicy Bypass -File scripts\verify.ps1
$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Py = Join-Path $RepoRoot "backend\.venv\Scripts\python.exe"

if (-not (Test-Path $Py)) {
    Write-Error "Backend virtualenv not found at $Py. Create it with: cd backend; python -m venv .venv; .\.venv\Scripts\python -m pip install -e `".[dev]`""
    exit 1
}

function Invoke-Step {
    param([string]$Name, [string]$WorkingDir, [scriptblock]$Command)
    Write-Host "`n==> $Name" -ForegroundColor Cyan
    Push-Location $WorkingDir
    try {
        & $Command
        if ($LASTEXITCODE -ne 0) {
            throw "$Name failed with exit code $LASTEXITCODE"
        }
    } finally {
        Pop-Location
    }
}

$BackendDir = Join-Path $RepoRoot "backend"
$FrontendDir = Join-Path $RepoRoot "frontend"

Invoke-Step "Backend: ruff check" $BackendDir { & $Py -m ruff check . }
Invoke-Step "Backend: ruff format check" $BackendDir { & $Py -m ruff format --check . }
Invoke-Step "Backend: mypy" $BackendDir { & $Py -m mypy app tests }
Invoke-Step "Backend: pytest" $BackendDir { & $Py -m pytest -q }

Invoke-Step "Frontend: prettier check" $FrontendDir { npm run format:check }
Invoke-Step "Frontend: eslint" $FrontendDir { npm run lint }
Invoke-Step "Frontend: typecheck" $FrontendDir { npm run typecheck }
Invoke-Step "Frontend: vitest" $FrontendDir { npm run test }
Invoke-Step "Frontend: build" $FrontendDir { npm run build }

Write-Host "`nAll checks passed." -ForegroundColor Green
