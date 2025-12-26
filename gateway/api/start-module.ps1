param([string]$name)
Import-Module "C:\BRIDGE_AI_OS\gateway\gateway.psm1" -Force
Write-Host "Starting module: $name"
GW-StartModule -Name $name
