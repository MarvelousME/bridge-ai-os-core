<#
agent-healer.ps1
- attempts safe remediation for missing managed rules
- by default runs in safe mode (no auto-fix) unless healer.autoFix = true in config
#>

param(
  [switch]$DryRun,
  [switch]$RunFix
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfg = Get-Content -Raw -Path (Join-Path $root "config.json") | ConvertFrom-Json
$logdir = Join-Path $root "logs"
$ts = (Get-Date).ToString("yyyyMMdd-HHmmss")

function Log($m) { Add-Content -Path (Join-Path $logdir "healer.log") -Value ("[$(Get-Date)] " + $m) }

# Find expected managed rules (by prefix and ports)
$expected = @()
foreach ($p in $cfg.managedPorts) {
    $expected += $cfg.rulePrefix + $p
}

# current managed rules
$current = Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -in $expected }

# find missing
$missing = @()
foreach ($e in $expected) {
    if (-not ($current.DisplayName -contains $e)) { $missing += $e }
}

if ($missing.Count -eq 0) {
    Log "No missing rules."
    Write-Host "No missing rules."
    return
}

Log ("Missing rules: " + ($missing -join ", "))

# Dry-run: report
if ($DryRun) {
    Write-Host "DRY-RUN: Would create rules: " + ($missing -join ", ")
    return
}

# Confirm or auto-run
$shouldFix = $cfg.healer.autoFix -and $cfg.healer.enabled -or $RunFix
if (-not $shouldFix) {
    Write-Host "Healer not enabled for auto-fix. To fix, re-run with -RunFix or enable in config.json"
    Log "Healer detected missing rules but did not auto-fix."
    return
}

# Create missing rules (safe defaults: inbound allow TCP on managed port, profile Any)
foreach ($name in $missing) {
    # extract port from name suffix
    $port = ($name -split "_")[-1]
    $backupFile = Join-Path $root ("create-rule-backup-$($name)-$ts.txt")
    # backup existing rules (none, but record intent)
    "$name => creating port $port at $ts" | Out-File -FilePath $backupFile -Encoding UTF8
    # create rule
    try {
        New-NetFirewallRule -DisplayName $name -Direction Inbound -Action Allow -Protocol TCP -LocalPort $port -Profile Any -ErrorAction Stop
        Log "Created rule $name for port $port"
    } catch {
        Log "Failed to create rule $name: $_"
    }
}

