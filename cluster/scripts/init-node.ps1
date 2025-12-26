param([string]$NodeId = "node-01")

# Creates node folder and a simple node.config.json inside nodes directory
$root = "C:\BRIDGE_AI_OS\cluster"
$nodePath = Join-Path $root ("nodes\" + $NodeId)
New-Item -ItemType Directory -Force -Path $nodePath | Out-Null
$ts = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
$cfg = '{ "node": { "id": "", "host": "localhost", "path": "", "booted": "2025-11-20 20:20:06" } }'
Set-Content -Encoding UTF8 (Join-Path $root ("configs\" + $NodeId + ".json")) $cfg
Write-Host "Node initialized: $NodeId at $nodePath"
