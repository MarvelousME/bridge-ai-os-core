param(
  [int]$fileCount = 60,
  [int]$procCount = 18,
  [string]$level = "medium"
)

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$FakeRoot = Join-Path $root "fake_os"
$Log = Join-Path $root "logs"
New-Item -ItemType Directory -Force -Path $FakeRoot,$Log | Out-Null

# small safe set of directories to create as decoy
$dirs = @(
 "Windows\\System32",
 "Windows\\SysWOW64",
 "Users\\Administrator",
 "Users\\Public",
 "Program Files\\BridgeOS",
 "ProgramData\\Microsoft",
 "Bridge_AI_OS\\engine",
 "Bridge_AI_OS\\modules",
 "Bridge_AI_OS\\data"
)

foreach ($d in $dirs) {
    New-Item -ItemType Directory -Force -Path (Join-Path $FakeRoot $d) | Out-Null
}

# generate fake files
for ($i=1; $i -le $fileCount; $i++) {
    $name = "log_$((Get-Random -Minimum 1000 -Maximum 9999)).txt"
    $path = Join-Path $FakeRoot ("Users\\Administrator\\" + $name)
    $content = "Decoy log entry - " + (Get-Date).ToString("o") + " - marker: DECOY"
    Set-Content -Path $path -Value $content -Encoding UTF8
}

# generate fake process list (just files that look like processes)
for ($i=1; $i -le $procCount; $i++) {
    $pname = "svc_" + (Get-Random -Minimum 100 -Maximum 999) + ".svc"
    Set-Content -Path (Join-Path $FakeRoot ("Windows\\System32\\" + $pname)) -Value "dummy service file" -Encoding UTF8
}

Write-Host "[DeceptionAI] Fake OS created at: $FakeRoot"
