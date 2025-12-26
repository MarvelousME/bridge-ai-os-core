Import-Module "C:\BRIDGE_AI_OS\gateway\gateway.psm1" -Force
$mods = GW-GetModules
$mods | ForEach-Object { Write-Host $_.Name }
