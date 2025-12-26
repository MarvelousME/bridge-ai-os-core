# engine-report.ps1 - produce a quick diagnostic summary to STDOUT and logs
$log = "C:\BRIDGE_AI_OS\engine\logs\engine-report.txt"
$state = @{
    timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    engine_log_last = ( if (Test-Path "C:\BRIDGE_AI_OS\engine\logs\engine.log") { Get-Content "C:\BRIDGE_AI_OS\engine\logs\engine.log" -Tail 20 -ErrorAction SilentlyContinue } else { @("no engine.log") } )
    health = ( if (Test-Path "C:\BRIDGE_AI_OS\engine\logs\engine-state.json") { Get-Content -Raw "C:\BRIDGE_AI_OS\engine\logs\engine-state.json" } else { "no health state" } )
}
$state | ConvertTo-Json -Depth 6 | Set-Content -Path $log -Encoding UTF8
Write-Output "Engine diagnostic written to $log"
