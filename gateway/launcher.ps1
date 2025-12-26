Write-Host '[Gateway] launcher starting...'
Set-Location '"C:\Users\ryan\OneDrive\BRIDGE_AI_OS\gateway"'
# if start-gateway.ps1 exists, run it; else inform
if (Test-Path '.\start-gateway.ps1') {
    Start-Process -FilePath powershell -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File ".\start-gateway.ps1"' -WindowStyle Hidden
} else {
    Write-Host '[Gateway] start-gateway.ps1 not present. Create your gateway in' '"C:\Users\ryan\OneDrive\BRIDGE_AI_OS\gateway"'
}