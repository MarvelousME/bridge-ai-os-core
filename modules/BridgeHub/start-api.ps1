Write-Host "[BridgeHub] launcher starting..."
$MyDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $MyDir

$manifest = Get-Content (Join-Path $MyDir "module.json") -Raw | ConvertFrom-Json
$port = $manifest.port

Write-Host "[BridgeHub] starting uvicorn on port $port"
Start-Process python -ArgumentList "-m uvicorn main:app --host 0.0.0.0 --port $port" -WorkingDirectory $MyDir -WindowStyle Hidden