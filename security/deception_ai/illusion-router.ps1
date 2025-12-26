param(
  [string]$source = "unknown",
  [string]$reason = "manual"
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$logdir = Join-Path $root "logs"
New-Item -ItemType Directory -Force -Path $logdir | Out-Null

$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$log = @{
  timestamp = (Get-Date).ToString("o")
  source = $source
  reason = $reason
  action = "activate_deception"
}

$log | ConvertTo-Json -Depth 6 | Set-Content -Path (Join-Path $logdir ("activation-" + $ts + ".json") )

# generate a fake OS snapshot and start fake shell session log marker
& (Join-Path $root "generate-fake-os.ps1") -fileCount 30 -procCount 6 -level "low"

# record activation
Write-Host "[DeceptionAI] Illusion router activated for source: $source. See logs."
