Write-Host "[FirewallAgents] START" -ForegroundColor Cyan

# Resolve module directory
if ($PSScriptRoot -and $PSScriptRoot.Trim() -ne "") { $here = $PSScriptRoot } else { $here = Get-Location }

# Ensure logs
$logDir = Join-Path $here "logs"
if (!(Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }

# Load state
$stateFile = Join-Path $here "..\..\gateway\state.json"
$state = $null
if (Test-Path $stateFile) {
    try { $state = Get-Content $stateFile -Raw | ConvertFrom-Json } catch {}
}

# Repair structure
if ($state) {
    if (-not ($state.PSObject.Properties.Name -contains "modules")) {
        $state | Add-Member -MemberType NoteProperty -Name modules -Value ([pscustomobject]@{})
    }
    if ($state.modules -isnot [pscustomobject]) { $state.modules = [pscustomobject]@{} }

    if (-not ($state.modules.PSObject.Properties.Name -contains "FirewallAgents")) {
        $state.modules | Add-Member -MemberType NoteProperty -Name FirewallAgents -Value (
            [pscustomobject]@{
                status    = "starting"
                pid       = 0
                lastStart = (Get-Date).ToString("s")
            }
        )
    }

    try { $state | ConvertTo-Json -Depth 10 | Set-Content $stateFile } catch {}
}

# running flag
Set-Content (Join-Path $here "firewall.running") (Get-Date).ToString("s")

# kill old
$old = Get-Job -Name "FirewallAgents_Worker" -ErrorAction SilentlyContinue
if ($old) {
    try { Stop-Job $old.Id } catch {}
    try { Remove-Job $old.Id } catch {}
}

# Start worker
Start-Job -Name "FirewallAgents_Worker" -ScriptBlock {
    param($path)
    while ($true) {
        Start-Sleep 5
        Add-Content "$path\logs\worker.log" "$(Get-Date) — Worker alive"
    }
} -ArgumentList $here | Out-Null

Write-Host "[FirewallAgents] started." -ForegroundColor Green
