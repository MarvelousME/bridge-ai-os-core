param([int]$Port)

# read config if no explicit param
$configFile = "C:\BRIDGE_AI_OS\gateway\gateway.json"
if (Test-Path $configFile) {
    try { $cfg = Get-Content -Raw $configFile | ConvertFrom-Json } catch { $cfg = $null }
    if (-not $Port -and $cfg -and $cfg.port) { $Port = [int]$cfg.port }
}
if (-not $Port) { $Port = 7777 }

$logFile = "C:\BRIDGE_AI_OS\gateway\logs\gateway.log"
function Log($m){ Add-Content -Path $logFile -Value ("[{0}] {1}" -f (Get-Date -Format s), $m) }

try {
    $listener = New-Object System.Net.HttpListener
    $prefix = "http://+:{0}/" -f $Port
    $listener.Prefixes.Add($prefix)
    $listener.Start()
    Log "Gateway listening on port $Port"
} catch {
    Log "FAILED to start listener: $($_)"
    exit 1
}

$stopFile = "C:\BRIDGE_AI_OS\gateway\stop.flag"

# non-blocking wait loop using BeginGetContext
while ($listener.IsListening) {
    if (Test-Path $stopFile) { Log "Stop flag detected"; Remove-Item -Path $stopFile -ErrorAction SilentlyContinue; break }
    try {
        $async = $listener.BeginGetContext($null,$null)
        $wait = $async.AsyncWaitHandle.WaitOne(800)
        if (-not $wait) { continue }
        $ctx = $listener.EndGetContext($async)
        Start-Job -ArgumentList $ctx -ScriptBlock {
            param($ctx)
            try {
                $req = $ctx.Request
                $path = $req.RawUrl
                if ($path -eq "/health") {
                    $resp = @{ status="ok"; port = $req.LocalEndPoint.Port } | ConvertTo-Json
                    $bytes = [System.Text.Encoding]::UTF8.GetBytes($resp)
                    $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length)
                    $ctx.Response.StatusCode = 200
                    $ctx.Response.Close()
                    return
                }
                $msg = "BRIDGE GATEWAY RUNNING"
                $b = [System.Text.Encoding]::UTF8.GetBytes($msg)
                $ctx.Response.OutputStream.Write($b,0,$b.Length)
                $ctx.Response.StatusCode = 200
                $ctx.Response.Close()
            } catch {
                try { $ctx.Response.StatusCode = 500; $ctx.Response.Close() } catch {}
            }
        } | Out-Null
    } catch {
        Log "JOB ERR: $($_)"
        Start-Sleep -Milliseconds 200
    }
}

try { $listener.Stop(); $listener.Close() } catch {}
Log "Gateway stopped."
