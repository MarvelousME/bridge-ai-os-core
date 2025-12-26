param([string]$name)
Import-Module "C:\BRIDGE_AI_OS\gateway\gateway.psm1" -Force
Write-Host "Stopping module: $name"
GW-StopModule -Name $name
