param(
  [string]$subject,
  [string]$message
)

$cfg = Get-Content -Raw -Path "$PSScriptRoot\config.json" | ConvertFrom-Json

# Slack
if ($cfg.alert.slackWebhook -and $cfg.alert.enabled) {
    try {
        $payload = @{ text = ($subject + "`n" + $message) } | ConvertTo-Json
        Invoke-RestMethod -Uri $cfg.alert.slackWebhook -Method Post -Body $payload -ContentType "application/json" -ErrorAction Stop
        Write-Host "[ALERT] Slack message sent."
    } catch {
        Write-Host "[ALERT] Slack send failed: $_"
    }
}

# SMTP (optional)
if ($cfg.alert.smtp.enabled -and $cfg.alert.enabled) {
    try {
        $smtp = $cfg.alert.smtp
        $mail = New-Object system.net.mail.mailmessage
        $mail.from = $smtp.from
        $mail.To.add($smtp.to)
        $mail.Subject = $subject
        $mail.Body = $message
        $smtpclient = New-Object Net.Mail.SmtpClient($smtp.server, $smtp.port)
        $smtpclient.EnableSsl = $true
        if ($smtp.username) {
            $smtpclient.Credentials = New-Object System.Net.NetworkCredential($smtp.username, $smtp.password)
        }
        $smtpclient.Send($mail)
        Write-Host "[ALERT] SMTP message sent."
    } catch {
        Write-Host "[ALERT] SMTP send failed: $_"
    }
}
