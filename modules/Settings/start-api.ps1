Write-Host "[Settings] launcher starting..." -ForegroundColor Cyan
$MyDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $MyDir
# read manifest optional
$manifest = Join-Path $MyDir "module.json"
$port = 8108
if (Test-Path $manifest) {
    try {
        $m = Get-Content $manifest -Raw | ConvertFrom-Json
        if ($m.port) { $port = [int]$m.port }
    } catch {}
}
Write-Host "[Settings] starting uvicorn on port $port"
Start-Process python -ArgumentList "-m uvicorn main:app --host 0.0.0.0 --port $port" -WorkingDirectory $MyDir -WindowStyle Hidden