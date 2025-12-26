# health.ps1 - Engine health probe
$stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$log = "C:\BRIDGE_AI_OS\engine\logs\health.log"
$stateFile = "C:\BRIDGE_AI_OS\engine\logs\engine-state.json"

# basic checks
$mods = @{}
$modDirs = Get-ChildItem -Path "C:\BRIDGE_AI_OS\modules" -Directory -ErrorAction SilentlyContinue
foreach ($d in $modDirs) {
    $name = $d.Name
    $start = Join-Path $d.FullName "start.ps1"
    $stop  = Join-Path $d.FullName "stop.ps1"
    $mods[$name] = @{
        start = (Test-Path $start)
        stop  = (Test-Path $stop)
    }
}

# health summary
$summary = @{
    timestamp = $stamp
    modules = $mods
    engine_log_exists = (Test-Path "C:\BRIDGE_AI_OS\engine\logs\engine.log")
}

$summary | ConvertTo-Json -Depth 6 | Set-Content -Path $stateFile -Encoding UTF8
Set-Content -Path $log -Value ("HEARTBEAT: " + $stamp) -Encoding UTF8 -Force
Write-Host "[HEALTH] $stamp"
