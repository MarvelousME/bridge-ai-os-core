param(
    [Parameter(Mandatory=$true)]
    [string]$Name
)

Write-Host "=== FASTAPI MODULE GENERATOR ===" -ForegroundColor Cyan

# Clean module name
$ModuleName = ($Name -replace "[^A-Za-z0-9_\-]","")

# Script and project paths
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent (Split-Path -Parent $ScriptRoot)

# Module directory
$ModulePath = Join-Path $ProjectRoot ("modules\" + $ModuleName)

Write-Host "Creating FastAPI module: $ModuleName" -ForegroundColor Green

# Create required folders
foreach ($d in @("", "api", "workers", "models", "tests", "docs")) {
    $path = Join-Path $ModulePath $d
    if (-not (Test-Path $path)) {
        New-Item -Path $path -ItemType Directory -Force | Out-Null
        Write-Host "[DIR] $path"
    }
}

# ---- Auto free port ----
function Get-FreePort {
    for ($p = 8100; $p -lt 8999; $p++) {
        try {
            $listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $p)
            $listener.Start()
            $listener.Stop()
            return $p
        } catch {}
    }
}
$Port = Get-FreePort

# ---- routes.py ----
$routes = @"
from fastapi import APIRouter
router = APIRouter()

@router.get("/")
def root():
    return {"module": "$ModuleName", "status": "online"}

@router.get("/health")
def health():
    return {"module": "$ModuleName", "health": "ok"}
"@

Set-Content -Path (Join-Path $ModulePath "api\routes.py") -Value $routes -Encoding UTF8

# ---- main.py ----
$main = @"
from fastapi import FastAPI
from api.routes import router

app = FastAPI(title="$ModuleName Module API")
app.include_router(router, prefix="/$ModuleName")
"@

Set-Content -Path (Join-Path $ModulePath "main.py") -Value $main -Encoding UTF8

# ---- start-api.ps1 ----
$start = @"
Write-Host '[API:$ModuleName] Starting...' -ForegroundColor Yellow
python -m uvicorn main:app --reload --port $Port
"@

Set-Content -Path (Join-Path $ModulePath "start-api.ps1") -Value $start -Encoding UTF8

# ---- Register module ----
$RegFile = Join-Path $ProjectRoot "modules.json"

if (-not (Test-Path $RegFile)) {
    '{"modules":[]}' | Set-Content -Path $RegFile -Encoding UTF8
}

$reg = Get-Content $RegFile -Raw | ConvertFrom-Json

if (-not ($reg.modules -contains $ModuleName)) {
    $reg.modules += $ModuleName
    $reg | ConvertTo-Json -Depth 5 | Set-Content -Path $RegFile -Encoding UTF8
}

Write-Host "FastAPI module '$ModuleName' created at: $ModulePath (port $Port)" -ForegroundColor Green