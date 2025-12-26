param()
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$snapDir = Join-Path $root "snapshots"
New-Item -ItemType Directory -Force -Path $snapDir | Out-Null
$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$fakeRoot = Join-Path $root "fake_os"
$dest = Join-Path $snapDir ("fakeos-snap-" + $ts)
Copy-Item -Recurse -Force -Path $fakeRoot -Destination $dest
Write-Host "[DeceptionAI] Snapshot saved: $dest"
