# gateway-health.ps1 - probe gateway health endpoint
try {
    $cfgFile = "C:\BRIDGE_AI_OS\gateway\gateway.json"
    $port = 7777
    if (Test-Path $cfgFile) {
        try { $cfg = Get-Content -Raw $cfgFile | ConvertFrom-Json; if ($cfg.port) { $port = [int]$cfg.port } } catch {}
    }
    $uri = "http://localhost:{0}/health" -f $port
    $hdrs = @{ Authorization = "Bearer BRIDGE_SECRET_TOKEN_REPLACE_ME"; "X-Nonce" = [guid]::NewGuid().Guid; "X-Timestamp" = (Get-Date).ToUniversalTime().ToString("o") }
    $r = Invoke-RestMethod -Uri $uri -Method GET -Headers $hdrs -TimeoutSec 5 -ErrorAction Stop
    Write-Host "[HEALTH] OK: $uri"
} catch {
    $e = $_
    $msg = if ($e -and $e.Exception -and $e.Exception.Message) { $e.Exception.Message } else { $e.ToString() }
    Write-Host "[HEALTH] FAIL: $msg"
}
