Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File C:\BRIDGE_AI_OS\deception\fake-shell.ps1" -WindowStyle Hidden
Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File C:\BRIDGE_AI_OS\deception\illusion-router.ps1 -Trigger supervisor"
