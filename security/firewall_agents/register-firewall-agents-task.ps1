# Creates scheduled task to run agent-patrol every X minutes (uses task scheduler)
param(
  [int]$IntervalMinutes = 5,
  [switch]$Force
)
$taskName = "BRIDGE_AI_FIREWALL_PATROL"
$script = "C:\BRIDGE_AI_OS\security\firewall_agents\agent-patrol.ps1"
$cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"" + $script + "`""

if ($Force) { schtasks /Delete /TN $taskName /F > $null 2>&1 }

# Create trigger using /SC MINUTE
schtasks /Create /SC MINUTE /MO $IntervalMinutes /TN $taskName /TR $cmd /RL HIGHEST /F
if ($LASTEXITCODE -eq 0) { Write-Host "[TASK] Patrol registered." } else { Write-Host "[TASK] Could not create task or it already exists." }
