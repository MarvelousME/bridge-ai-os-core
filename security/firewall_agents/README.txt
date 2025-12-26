BRIDGE AI OS — Firewall Agent Fleet
Location: C:\BRIDGE_AI_OS\security\firewall_agents

Files:
- config.json         : configure managedPorts, rulePrefix, alerts
- agent-patrol.ps1    : periodic patrol scanner (detects suspicious rules/ports)
- agent-audit.ps1     : snapshot + audit for drift detection
- agent-healer.ps1    : safe remediation agent (create missing managed rules)
- send-alert.ps1      : helper to send Slack or SMTP alerts (configure in config.json)
- register-firewall-agents-task.ps1 : create a scheduled task to run patrol every X minutes

Usage examples:
- Run a one-off patrol (dry-run): powershell -File agent-patrol.ps1 -DryRun
- Run audit: powershell -File agent-audit.ps1
- Check healer (dry-run): powershell -File agent-healer.ps1 -DryRun
- Register scheduled patrol: powershell -File register-firewall-agents-task.ps1 -IntervalMinutes 5 -Force

Notes:
- The healer will not auto-fix unless healer.autoFix = true AND healer.enabled = true in config.json,
  or you call agent-healer.ps1 -RunFix explicitly.
- All changes are backed up and logged under logs/ and backups/
- Configure alerts in config.json to enable Slack or SMTP notifications.
