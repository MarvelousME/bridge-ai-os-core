Write-Host "Stopping cluster components..." -ForegroundColor Yellow
Add-Content -Path "C:\BRIDGE_AI_OS\cluster\logs\cluster.log" -Value "CLUSTER STOP: $(Get-Date)"
Write-Host "Cluster stop recorded."
