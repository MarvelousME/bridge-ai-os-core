# run-engine-selftest.ps1 - basic engine self-test
Write-Host "[SELFTEST] Running engine self-test..." -ForegroundColor Cyan
# run health probe
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\BRIDGE_AI_OS\engine\health.ps1"
# run watchdog (single-run)
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\BRIDGE_AI_OS\engine\engine-watchdog.ps1"
# run diagnostic
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\BRIDGE_AI_OS\engine\engine-report.ps1"
Write-Host "[SELFTEST] Complete." -ForegroundColor Green
