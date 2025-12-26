Write-Host "[Payments] launcher starting..." -ForegroundColor Cyan
$MyDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $MyDir

# read module json
$manifestPath = Join-Path $MyDir "module.json"
$port = 8100
if (Test-Path $manifestPath) {
    try {
        $m = Get-Content $manifestPath -Raw | ConvertFrom-Json
        if ($m.port) { $port = [int]$m.port }
    } catch {}
}

# ensure logs
$root = (Split-Path -Parent $MyDir)
$unified = Join-Path $root "bridge_os.log"
if (-not (Test-Path $unified)) { "" | Out-File -FilePath $unified -Encoding utf8 }

Write-Host "[Payments] starting uvicorn on port $port"
# start uvicorn as detached process
$args = "-m uvicorn main:app --host 0.0.0.0 --port $port"
Start-Process -FilePath python -ArgumentList $args -WorkingDirectory $MyDir -WindowStyle Hidden