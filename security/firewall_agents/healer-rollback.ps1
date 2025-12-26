param(
  [int]$Steps = 1
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$actionsFile = Join-Path $root "actions.json"
$log = Join-Path $root "logs\healer-rollback.log"

function Log($m) { Add-Content -Path $log -Value ("[$(Get-Date)] " + $m) }

if (-not (Test-Path $actionsFile)) { Write-Host "No actions log found"; exit }

$actions = Get-Content -Raw -Path $actionsFile | ConvertFrom-Json
if ($actions.Count -eq 0) { Write-Host "No recorded actions to rollback"; exit }

for ($i = 0; $i -lt $Steps; $i++) {
    $last = $actions | Select-Object -Last 1
    if (-not $last) { break }
    # last expected format: { action: "create-rule", name: "BRIDGE_AI_OS_PORT_8081", port: 8081, ts: "..." }
    if ($last.action -eq "create-rule") {
        try {
            Remove-NetFirewallRule -DisplayName $last.name -ErrorAction Stop
            Log("Removed rule " + $last.name)
            Write-Host "Removed rule $($last.name)"
        } catch {
            Log("Failed to remove " + $last.name + " : " + $_)
            Write-Host "Failed to remove $($last.name)"
        }
    } elseif ($last.action -eq "other") {
        # implement other rollback types if necessary
        Log("Encountered non-create-rule action; manual review recommended.")
    }
    # remove last action from array
    $actions = $actions | Select-Object -First ($actions.Count - 1)
    # persist trimmed actions
    $actions | ConvertTo-Json -Depth 6 | Set-Content -Path $actionsFile -Encoding UTF8
}
