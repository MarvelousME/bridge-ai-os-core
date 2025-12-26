Write-Host "[FirewallAgents] WORKER LOOP START" -ForegroundColor DarkCyan

while ($true) {
    Start-Sleep 5
    Add-Content "logs/worker.log" "$(Get-Date) — Worker alive"
}
