Get-Process powershell | Where-Object {$_.Path -match "deception"} | Stop-Process -Force
