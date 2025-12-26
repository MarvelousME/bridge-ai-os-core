Write-Host "[Content] launcher starting..." -ForegroundColor Cyan
$MyDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $MyDir

# read manifest if present
$manifest = Join-Path $MyDir "module.json"
$port = 8102
if (Test-Path $manifest) {
    try {
        $m = Get-Content $manifest -Raw | ConvertFrom-Json
        if ($m.port) { $port = [int]$m.port }
    } catch {}
}

Write-Host "[Content] starting uvicorn on port $port"
Start-Process python -ArgumentList "-m uvicorn main:app --host 0.0.0.0 --port $port" -WorkingDirectory $MyDir -WindowStyle Hidden