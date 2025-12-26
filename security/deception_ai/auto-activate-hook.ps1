param()
# Safe hook: examine most recent patrol telemetry and decide whether to activate deception
$patrolDir = "C:\BRIDGE_AI_OS\security\firewall_agents\logs"
$decRoot = "C:\BRIDGE_AI_OS\security\deception_ai"
$cfg = Get-Content -Raw -Path (Join-Path $decRoot "config.json") | ConvertFrom-Json
$threshold = $cfg.suspiciousThreshold

if (-not (Test-Path $patrolDir)) { Write-Host "No patrol logs available"; exit }

$last = Get-ChildItem -Path $patrolDir -Filter "patrol-*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $last) { Write-Host "No patrol telemetry found"; exit }

$tele = Get-Content -Raw -Path $last.FullName | ConvertFrom-Json
$suspicious = 0
try { $suspicious = $tele.suspiciousCount } catch {}
Write-Host "Latest suspiciousCount: $suspicious (threshold: $threshold)"

if ($suspicious -ge $threshold) {
    Write-Host "Threshold reached — activating deception (safe mode)..."
    & (Join-Path $decRoot "illusion-router.ps1") -source "auto-hook" -reason "suspiciousCount"
    # optional: create a supervisor state entry
    $sup = "C:\BRIDGE_AI_OS\supervisor\supervisor.state.json"
    if (Test-Path $sup) {
        $state = Get-Content -Raw -Path $sup | ConvertFrom-Json
        if (-not $state.modules.DeceptionAI) {
            $state.modules.DeceptionAI = @{ activated = (Get-Date).ToString("o"); reason = "auto-hook" }
        } else {
            $state.modules.DeceptionAI.activated = (Get-Date).ToString("o")
            $state.modules.DeceptionAI.reason = "auto-hook"
        }
        $state | ConvertTo-Json -Depth 10 | Set-Content -Path $sup -Encoding UTF8
    }
}
