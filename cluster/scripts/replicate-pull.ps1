param([string]$NodeId, [string]$RemotePath, [string]$LocalDest)
if (-not $NodeId -or -not $RemotePath -or -not $LocalDest) { Write-Host "Usage: replicate-pull.ps1 -NodeId node-01 -RemotePath modules\\bridge-node -LocalDest C:\\tmp"; exit }

$cfgFile = Join-Path "C:\BRIDGE_AI_OS\cluster\configs" ($NodeId + ".json")
if (-not (Test-Path $cfgFile)) { Write-Host "Node config not found: $cfgFile"; exit }
$j = Get-Content $cfgFile | ConvertFrom-Json
$source = Join-Path $j.node.path $RemotePath
if (-not (Test-Path $source)) { Write-Host "Remote path not found: $source"; exit }
New-Item -ItemType Directory -Force -Path $LocalDest | Out-Null
Copy-Item -Path $source -Destination $LocalDest -Recurse -Force
Add-Content -Path "C:\BRIDGE_AI_OS\cluster\logs\replicate.log" -Value "PULL: $source -> $LocalDest : $(Get-Date)"
Write-Host "Pulled from $NodeId: $source -> $LocalDest"
