# start-engine.ps1 - starts engine services and basic watchdog registration
Import-Module "C:\BRIDGE_AI_OS\engine\engine.psm1" -Force

Write-Host "[ENGINE] Starting BRIDGE AI OS engine..." -ForegroundColor Cyan

# Start minimal required modules in safe order
$mods = Get-Modules
foreach ($m in $mods) {
    try {
        Start-Module -Name $m
    } catch {
        Write-Host "[ENGINE] Failed to start module: $m -> $_" -ForegroundColor Yellow
    }
}

Write-Host "[ENGINE] Engine start complete." -ForegroundColor Green
