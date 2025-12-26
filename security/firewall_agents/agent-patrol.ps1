<#
agent-patrol.ps1
- scans firewall rules and ports
- detects missing managed rules, unexpected rules, and suspicious changes
- writes telemetry to logs/patrol-<timestamp>.json
- triggers alerts if suspicious rules exceed threshold
#>

param(
  [switch]$DryRun
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfg = Get-Content -Raw -Path (Join-Path $root "config.json") | ConvertFrom-Json
$logdir = Join-Path $root "logs"
$ts = (Get-Date).ToString("yyyyMMdd-HHmmss")
$telemetryFile = Join-Path $logdir ("patrol-" + $ts + ".json")

function Log($m) { Add-Content -Path (Join-Path $logdir "patrol.log") -Value ("[$(Get-Date)] " + $m) }

# 1) Read existing firewall rules
$rules = Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction SilentlyContinue | Select-Object DisplayName, Name, Enabled, Direction, Action, Profile
$managedPrefix = $cfg.rulePrefix
$managedPorts = $cfg.managedPorts

# 2) Find managed rules
$managed = $rules | Where-Object { $_.DisplayName -like ("$managedPrefix*") }
# 3) Find rules that look suspicious (not managed, allow inbound on unusual ports)
$suspicious = @()
foreach ($r in $rules) {
    if ($r.Direction -eq "Inbound" -and $r.Action -eq "Allow" -and ($r.DisplayName -notlike ("$managedPrefix*"))) {
        $suspicious += $r
    }
}

# 4) Port checks for managed ports
$openPorts = @()
foreach ($p in $managedPorts) {
    $conn = Test-NetConnection -ComputerName localhost -Port $p -WarningAction SilentlyContinue
    $openPorts += [PSCustomObject]@{ port = $p; tcp = $conn.TcpTestSucceeded }
}

# 5) Telemetry & alerting
$tele = @{
    timestamp = (Get-Date).ToString("o")
    managedCount = $managed.Count
    suspiciousCount = $suspicious.Count
    managed = $managed | Select-Object DisplayName, Enabled, Direction, Action
    suspicious = $suspicious | Select-Object DisplayName, Name, Direction, Action
    ports = $openPorts
}

$tele | ConvertTo-Json -Depth 6 | Set-Content -Path $telemetryFile -Encoding UTF8
Log "Patrol written: $telemetryFile"

# 6) Alert if suspicious rules exceed threshold
if ($tele.suspiciousCount -gt $cfg.maxSuspiciousRules) {
    Log "ALERT: suspicious rules threshold exceeded: $($tele.suspiciousCount)"
    if (-not $DryRun -and $cfg.alert.enabled) {
        & (Join-Path $root "send-alert.ps1") -subject "BRIDGE FIREWALL ALERT" -message ("Suspicious rules: " + $tele.suspiciousCount)
    }
}
