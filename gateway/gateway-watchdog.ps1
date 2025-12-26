# gateway-watchdog.ps1 - single-run: probe health and try restart if unhealthy
$log = "C:\BRIDGE_AI_OS\gateway\logs\gateway-watchdog.log"
try {
    $ok = $false
    try { & powershell -NoProfile -ExecutionPolicy Bypass -File "C:\BRIDGE_AI_OS\gateway\gateway-health.ps1"; $ok = $LASTEXITCODE -eq 0 } catch { $ok = $false }
    if (-not $ok) {
        Add-Content -Path $log -Value ("[{0}] WATCHDOG: gateway unhealthy, attempting restart" -f (Get-Date -Format "s"))
        & powershell -NoProfile -ExecutionPolicy Bypass -File "C:\BRIDGE_AI_OS\gateway\stop-gateway.ps1"
        Start-Sleep -Seconds 2
        Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `""C:\BRIDGE_AI_OS\gateway\start-gateway.ps1`"" -WindowStyle Hidden"
    } else {
        Add-Content -Path $log -Value ("[{0}] WATCHDOG: gateway healthy" -f (Get-Date -Format "s"))
    }
} catch { Add-Content -Path $log -Value ("[{0}] WATCHDOG-ERR: {1}" -f (Get-Date -Format "s"), $_) }
