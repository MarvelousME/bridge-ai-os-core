function GW-GetModules {
    Get-ChildItem -Directory "C:\BRIDGE_AI_OS\modules" | Select-Object Name
}

function GW-StartModule {
    param([string]$Name)
    $p = "C:\BRIDGE_AI_OS\modules\" + $Name + "\start.ps1"
    if (Test-Path $p) { powershell -File $p }
}

function GW-StopModule {
    param([string]$Name)
    $p = "C:\BRIDGE_AI_OS\modules\" + $Name + "\stop.ps1"
    if (Test-Path $p) { powershell -File $p }
}

function GW-EngineHealth {
    if (Test-Path "C:\BRIDGE_AI_OS\engine\logs\health.log") {
        Get-Content "C:\BRIDGE_AI_OS\engine\logs\health.log" | Select-Object -Last 1
    } else {
        "No heartbeat yet"
    }
}

Export-ModuleMember -Function *
