Write-Host "[FirewallAgents] HEALER RUN" -ForegroundColor Green

$here = $PSScriptRoot
$flag = Join-Path $here "firewall.running"

if (!(Test-Path $flag)) {
    Set-Content $flag (Get-Date).ToString("s")
}

$stateFile = Join-Path $here "..\..\gateway\state.json"
if (Test-Path $stateFile) {
    try {
        $state = Get-Content $stateFile -Raw | ConvertFrom-Json
        if (-not ($state.modules.PSObject.Properties.Name -contains "FirewallAgents")) {
            $state.modules | Add-Member -MemberType NoteProperty -Name FirewallAgents -Value (
                [pscustomobject]@{ status="healed"; pid=0; lastStart=(Get-Date).ToString("s") }
            )
            $state | ConvertTo-Json -Depth 10 | Set-Content $stateFile
        }
    } catch {}
}

Write-Host "[Healer] Done." -ForegroundColor DarkGray
