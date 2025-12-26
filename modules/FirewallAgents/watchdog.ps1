Write-Host "[FirewallAgents] WATCHDOG RUNNING" -ForegroundColor DarkCyan

$here = $PSScriptRoot
$flag = Join-Path $here "firewall.running"
$dashboard = Join-Path $here "..\..\gateway\dashboard.json"

while ($true) {

    # Running flag missing ? restart
    if (!(Test-Path $flag)) {
        Write-Host "[Watchdog] Flag missing - restarting"
        & (Join-Path $here "start.ps1")
    }

    # Worker missing ? restart
    $job = Get-Job -Name "FirewallAgents_Worker" -ErrorAction SilentlyContinue
    if (!$job) {
        Write-Host "[Watchdog] Worker missing - restarting"
        & (Join-Path $here "start.ps1")
    }

    # Run healer
    & (Join-Path $here "healer.ps1")

    # Build dashboard data
    $status = @{
        module      = "FirewallAgents"
        timestamp   = (Get-Date).ToString("s")
        running     = Test-Path $flag
        workerJob   = [bool](Get-Job -Name "FirewallAgents_Worker" -ErrorAction SilentlyContinue)
        lastLogLine = (Get-Content (Join-Path $here "logs\worker.log") -Tail 1 -ErrorAction SilentlyContinue)
        uptime      = (Get-Date) - (Get-Item $flag).LastWriteTime
        pid         = if ($job) { $job.Id } else { 0 }
        cpuPercent  = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples.CookedValue
        ramMB       = [math]::Round((Get-Counter '\Memory\Available MBytes').CounterSamples.CookedValue)
    }

    # Write dash JSON
    $status | ConvertTo-Json -Depth 5 | Set-Content $dashboard -Encoding UTF8

    # Also store local status file
    $status | ConvertTo-Json | Set-Content (Join-Path $here "firewall-status.json")

    Start-Sleep 10
}
