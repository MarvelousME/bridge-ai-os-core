<#
agent-audit.ps1
- performs an audit snapshot of firewall rules and stores a signed JSON snapshot
- compares with previous snapshot and reports drift
#>

param(
  [switch]$DryRun
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfg = Get-Content -Raw -Path (Join-Path $root "config.json") | ConvertFrom-Json
$logdir = Join-Path $root "logs"
$snapDir = Join-Path $root "snapshots"
New-Item -ItemType Directory -Force -Path $snapDir | Out-Null
$ts = (Get-Date).ToString("yyyyMMdd-HHmmss")
$snapFile = Join-Path $snapDir ("snapshot-" + $ts + ".json")

$rules = Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction SilentlyContinue | Select-Object DisplayName, Name, Enabled, Direction, Action, Profile
$ports = Get-NetTCPConnection -ErrorAction SilentlyContinue | Select-Object -Property LocalPort, OwningProcess, State -Unique

$out = @{
    timestamp = (Get-Date).ToString("o")
    rules = $rules
    ports = $ports
}

$out | ConvertTo-Json -Depth 8 | Set-Content -Path $snapFile -Encoding UTF8

# compute simple hash
$hash = (Get-FileHash -Path $snapFile -Algorithm SHA256).Hash
Add-Content -Path (Join-Path $logdir "audit.log") -Value ("[$(Get-Date)] Snapshot created: $snapFile hash:$hash")
Write-Host "Snapshot: $snapFile hash:$hash"

# compare to last snapshot
$last = Get-ChildItem -Path $snapDir -Filter "snapshot-*.json" | Sort-Object LastWriteTime -Descending | Select-Object -Skip 1 -First 1
if ($last) {
    $prev = Get-Content -Raw -Path $last.FullName
    $curr = Get-Content -Raw -Path $snapFile
    if ($prev -ne $curr) {
        Add-Content -Path (Join-Path $logdir "audit.log") -Value ("[$(Get-Date)] DRIFT detected between $($last.Name) and $($snapFile)")
        if ($cfg.alert.enabled -and -not $DryRun) {
            & (Join-Path $root "send-alert.ps1") -subject "BRIDGE FIREWALL DRIFT" -message ("Drift detected between snapshots.")
        }
    }
}
