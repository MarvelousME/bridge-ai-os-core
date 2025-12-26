# agent-healer.ps1 — simple health check + healer
param()
$here = (Get-Location).Path
Write-Host "[FirewallAgents][Healer] running check..." -ForegroundColor Cyan
$flag = Join-Path $here "firewall.running"
if (-not (Test-Path $flag)) {
    Write-Host "[FirewallAgents][Healer] not running — invoking start.ps1" -ForegroundColor Magenta
    $s = Join-Path $here "start.ps1"
    if (Test-Path $s) { & powershell -ExecutionPolicy Bypass -File $s }
} else {
    Write-Host "[FirewallAgents][Healer] healthy." -ForegroundColor Green
}
