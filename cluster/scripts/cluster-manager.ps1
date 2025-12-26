# Simple cluster manager - lists nodes and lastSeen
Get-ChildItem -Path "C:\BRIDGE_AI_OS\cluster\configs" -Filter "*.json" | ForEach-Object {
    try {
        $j = Get-Content $_.FullName | ConvertFrom-Json
        $id = $j.node.id
        $path = $j.node.path
        $last = $j.node.lastSeen
        if (-not $last) { $last = "unknown" }
        $exists = Test-Path $path
        Write-Host "$id -> path: $path    exists: $exists    lastSeen: $last"
    } catch { Write-Host "bad config: $($_.FullName)" }
}
