# Registers a Task Scheduler task that runs the watchdog at every logon,
# and restarts it if it stops. Run in a normal (non-admin) PowerShell:
#
#   powershell -ExecutionPolicy Bypass -File install.ps1 -WorkDir "C:\Users\you\Projects"
#
# Add -NoSleep to also stop the laptop sleeping while plugged in.
# Remove with:  Unregister-ScheduledTask -TaskName "Claude Remote Control" -Confirm:$false

param(
    [Parameter(Mandatory = $true)][string]$WorkDir,
    [switch]$NoSleep
)

$taskName = "Claude Remote Control"
$script = Join-Path $PSScriptRoot "claude-rc-watchdog.ps1"

$action = New-ScheduledTaskAction -Execute "powershell.exe" `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$script`" -WorkDir `"$WorkDir`""

$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME

$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) `
    -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -MultipleInstances IgnoreNew

$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Limited

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger `
    -Settings $settings -Principal $principal -Force | Out-Null

Write-Host "Installed task '$taskName'. Starting it now..."
Start-ScheduledTask -TaskName $taskName

if ($NoSleep) {
    powercfg /change standby-timeout-ac 0
    powercfg /change hibernate-timeout-ac 0
    Write-Host "Sleep and hibernate disabled while on mains power."
}

Write-Host "Log: $env:LOCALAPPDATA\claude-rc\watchdog.log"
