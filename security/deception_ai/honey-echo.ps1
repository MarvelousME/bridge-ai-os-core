param(
  [string]$q = "info"
)
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ts = Get-Date -Format "o"
$out = @{
  timestamp = $ts
  server = "bridge-deco-01"
  status = "ok"
  hint = "no sensitive data here"
  query = $q
}
$out | ConvertTo-Json -Depth 6
