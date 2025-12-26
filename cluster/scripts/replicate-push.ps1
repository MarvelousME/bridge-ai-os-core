param([string]$SourcePath)
if (-not $SourcePath) { Write-Host "Usage: replicate-push.ps1 -SourcePath C:\path\to\folder"; exit }

$cfgs = Get-ChildItem -Path "C:\BRIDGE_AI_OS\cluster\configs" -Filter "*.json"
foreach ($c in $cfgs) {
    try {
        $j = Get-Content $c.FullName | ConvertFrom-Json
        $dest = $j.node.path
        if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Force -Path $dest | Out-Null }
        Write-Host "Pushing to: $($j.node.id) -> $dest"
        Copy-Item -Path $SourcePath -Destination $dest -Recurse -Force -ErrorAction Stop
        Add-Content -Path "C:\BRIDGE_AI_OS\cluster\logs\replicate.log" -Value "PUSH: $SourcePath -> $dest : $(Get-Date)"
    } catch {
        Write-Host "Failed to push to $($c.Name): $_"
    }
}
