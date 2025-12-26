# engine-watchdog.ps1 - monitors critical modules and auto-restarts with throttling
$StateFile = "C:\BRIDGE_AI_OS\engine\logs\watchdog-state.json"
$EngineLog = "C:\BRIDGE_AI_OS\engine\logs\engine.log"
$SupState  = "C:\BRIDGE_AI_OS\supervisor\supervisor.state.json"
$MaxRestartsPerHour = 5

function Load-State {
    if (Test-Path $StateFile) { try { return Get-Content -Raw $StateFile | ConvertFrom-Json } catch { return @{ restarts = @() } } }
    return @{ restarts = @() }
}

function Save-State($s) { $s | ConvertTo-Json -Depth 10 | Set-Content -Path $StateFile -Encoding UTF8 }

# main loop: single run (intended for scheduled runs or supervisor call)
$state = Load-State

# candidate critical modules to check
$critical = @("BridgeHub","AI","Security","Storage")
foreach ($name in $critical) {
    $modPath = "C:\BRIDGE_AI_OS\modules\$name"
    if (-not (Test-Path $modPath)) { continue }
    # check start.ps1 exists
    $start = Join-Path $modPath "start.ps1"
    if (-not (Test-Path $start)) { Add-Content -Path $EngineLog -Value ("[$((Get-Date).ToString('s'))] MISSING START: $name"); continue }

    # naive check: look for "started" string in module file logs (if any)
    $recent = (Get-Content -Path $EngineLog -ErrorAction SilentlyContinue | Select-String -Pattern "STARTED: $name" -SimpleMatch | Select-Object -Last 1).ToString()
    if (-not $recent) {
        # determine restarts in last hour
        $now = Get-Date
        $hourAgo = $now.AddHours(-1)
        $recentRestarts = ($state.restarts | Where-Object { [DateTime]::Parse($_.when) -gt $hourAgo -and $_.module -eq $name })
        if ($recentRestarts.Count -ge $MaxRestartsPerHour) {
            Add-Content -Path $EngineLog -Value ("[$((Get-Date).ToString('s'))] THROTTLE: $name exceeded restarts/hour")
            continue
        }

        # attempt restart
        try {
            Add-Content -Path $EngineLog -Value ("[$((Get-Date).ToString('s'))] WATCHDOG: Restarting $name")
            & powershell -NoProfile -ExecutionPolicy Bypass -File $start
            $state.restarts += @{ module = $name; when = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss") }
        } catch {
            Add-Content -Path $EngineLog -Value ("[$((Get-Date).ToString('s'))] WATCHDOG-ERR: $name -> $_")
        }
    }
}

# cleanup very old restart entries (>24h)
$state.restarts = $state.restarts | Where-Object {
    try { ([DateTime]::Parse($_.when)) -gt (Get-Date).AddDays(-1) } catch { $true }
}

Save-State $state
Write-Host "[WATCHDOG] Run complete."
