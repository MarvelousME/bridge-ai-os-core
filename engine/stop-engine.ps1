# stop-engine.ps1 - stops engine modules (best-effort)
Import-Module "C:\BRIDGE_AI_OS\engine\engine.psm1" -Force

Write-Host "[ENGINE] Stopping BRIDGE AI OS engine..." -ForegroundColor Yellow

$mods = Get-Modules
foreach ($m in $mods) {
    try {
        Stop-Module -Name $m
    } catch {
        Write-Host "[ENGINE] Failed to stop module: $m -> $_" -ForegroundColor Yellow
    }
}

Write-Host "[ENGINE] Engine stopped." -ForegroundColor Green
