# engine.psm1 - BRIDGE AI OS engine module (strong hardening helpers)

function Get-Modules {
    param()
    $modDir = "C:\BRIDGE_AI_OS\modules"
    if (-not (Test-Path $modDir)) { return @() }
    return Get-ChildItem -Path $modDir -Directory | Select-Object -ExpandProperty Name
}

function Start-Module {
    param([string]$Name)
    $m = Join-Path "C:\BRIDGE_AI_OS\modules\$Name" "start.ps1"
    if (Test-Path $m) {
        try {
            & powershell -NoProfile -ExecutionPolicy Bypass -File $m
            Add-Content -Path "C:\BRIDGE_AI_OS\engine\logs\engine.log" -Value ("[$((Get-Date).ToString('s'))] STARTED: $Name")
        } catch {
            Add-Content -Path "C:\BRIDGE_AI_OS\engine\logs\engine.log" -Value ("[$((Get-Date).ToString('s'))] START-ERR: $Name -> $_")
            throw
        }
    } else {
        throw "Start script missing for $Name"
    }
}

function Stop-Module {
    param([string]$Name)
    $m = Join-Path "C:\BRIDGE_AI_OS\modules\$Name" "stop.ps1"
    if (Test-Path $m) {
        try {
            & powershell -NoProfile -ExecutionPolicy Bypass -File $m
            Add-Content -Path "C:\BRIDGE_AI_OS\engine\logs\engine.log" -Value ("[$((Get-Date).ToString('s'))] STOPPED: $Name")
        } catch {
            Add-Content -Path "C:\BRIDGE_AI_OS\engine\logs\engine.log" -Value ("[$((Get-Date).ToString('s'))] STOP-ERR: $Name -> $_")
            throw
        }
    } else {
        throw "Stop script missing for $Name"
    }
}

Export-ModuleMember -Function Get-Modules, Start-Module, Stop-Module
