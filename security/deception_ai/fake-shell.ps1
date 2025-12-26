<# fake-shell.ps1
   Presents a simple prompt, records commands to logs/commands-<ts>.log
   DOES NOT execute commands; it's purely an interaction trap.
#>
param()

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$logdir = Join-Path $root "logs"
New-Item -ItemType Directory -Force -Path $logdir | Out-Null
$ts = (Get-Date).ToString("yyyyMMdd-HHmmss")
$logFile = Join-Path $logdir ("commands-" + $ts + ".log")

Write-Host "Fake Shell (honeypot). Type 'exit' to quit."
while ($true) {
    $cmd = Read-Host -Prompt "C:\> "
    if ($null -eq $cmd) { break }
    if ($cmd.Trim().ToLower() -eq "exit") { break }
    # log the typed command and metadata
    $entry = @{ timestamp = (Get-Date).ToString("o"); input = $cmd; source = "fake-shell" }
    $entry | ConvertTo-Json -Depth 4 | Add-Content -Path $logFile
    Write-Host "Command logged."
}
Write-Host "Fake shell session saved: $logFile"
