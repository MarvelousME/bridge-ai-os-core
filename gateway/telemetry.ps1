while (\True) {
    \ = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples.CookedValue
    \ = Get-WmiObject Win32_OperatingSystem
    \ = [math]::Round((\.TotalVisibleMemorySize - \.FreePhysicalMemory) / 1MB,2)
    \ = [math]::Round((\.TotalVisibleMemorySize) / 1MB,2)

    @{
        timestamp = (Get-Date).ToString("s")
        cpu = [math]::Round(\,2)
        ramUsed = \
        ramTotal = \
    } | ConvertTo-Json | Set-Content (Join-Path 'C:\BRIDGE_AI_OS\gateway' 'system-telemetry.json')

    Start-Sleep -Seconds 2
}
