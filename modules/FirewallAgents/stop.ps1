Write-Host "[FirewallAgents] STOP" -ForegroundColor Yellow

$job = Get-Job -Name "FirewallAgents_Worker" -ErrorAction SilentlyContinue
if ($job) {
    try { Stop-Job $job.Id } catch {}
    try { Remove-Job $job.Id } catch {}
    Write-Host "[FirewallAgents] Worker stopped."
}

$flag = Join-Path $PSScriptRoot "firewall.running"
if (Test-Path $flag) { Remove-Item $flag -Force }

Write-Host "[FirewallAgents] STOP complete." -ForegroundColor Red
