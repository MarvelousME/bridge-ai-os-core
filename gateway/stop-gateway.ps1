# stop-gateway.ps1 - write stop flag that start-gateway checks
$flag = "C:\BRIDGE_AI_OS\gateway\stop.flag"
try { New-Item -Path $flag -ItemType File -Force | Out-Null; Write-Host "[GATEWAY] Stop flag written." } catch { Write-Host "[GATEWAY] Stop flag write failed: $_" -ForegroundColor Yellow }
