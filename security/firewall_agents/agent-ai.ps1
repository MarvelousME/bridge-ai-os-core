<#
agent-ai.ps1
Scoring heuristics:
 - base suspiciousness for any non-managed inbound-allow rule: +30
 - large port ranges or low-entropy names: +10
 - rules created in last 24h: +15
 - rules with All profile: +10
Outputs JSON added to latest patrol telemetry file: adds "ai_scores" object
#>

param()

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfg = Get-Content -Raw -Path (Join-Path $root "config.json") | ConvertFrom-Json
$logdir = Join-Path $root "logs"

# find last patrol telemetry file
$last = Get-ChildItem -Path $logdir -Filter "patrol-*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $last) { Write-Host "No patrol telemetry found"; exit }

$tele = Get-Content -Raw -Path $last.FullName | ConvertFrom-Json

$rules = Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction SilentlyContinue | Select-Object DisplayName, Name, Enabled, Direction, Action, Profile, CreationTime

$scores = @{}

foreach ($r in $rules) {
    $score = 0
    $reasons = @()

    # skip managed rules (lower priority)
    if ($r.DisplayName -like ($cfg.rulePrefix + "*")) { $score -= 10; $reasons += "managed rule" }

    if ($r.Direction -eq "Inbound" -and $r.Action -eq "Allow" -and ($r.DisplayName -notlike ($cfg.rulePrefix + "*"))) {
        $score += 30; $reasons += "non-managed inbound allow"
    }

    if ($r.Profile -eq "Any") { $score += 10; $reasons += "profile=Any" }

    # created recently?
    try {
        if ($r.CreationTime -and ((Get-Date) - (Get-Date $r.CreationTime)).TotalHours -lt 24) { $score += 15; $reasons += "recently created" }
    } catch {}

    # long port ranges or wildcard names (heuristic)
    if ($r.DisplayName -match "[*]" -or $r.Name -match "Any") { $score += 10; $reasons += "wildcard or broad name" }

    $scores[$r.DisplayName] = @{
        score = $score
        reasons = $reasons
    }
}

# write AI scores into the patrol telemetry file
$tele.ai_scores = $scores
$tele | ConvertTo-Json -Depth 10 | Set-Content -Path $last.FullName -Encoding UTF8

Write-Host "Agent AI scoring appended to $($last.Name)"
