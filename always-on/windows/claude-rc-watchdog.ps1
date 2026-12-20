# Keeps `claude remote-control` running. If it exits or crashes, it restarts
# after a short delay. Logs go to %LOCALAPPDATA%\claude-rc\watchdog.log
#
# Usage (normally started by Task Scheduler, see install.ps1):
#   powershell -ExecutionPolicy Bypass -File claude-rc-watchdog.ps1 -WorkDir "C:\Users\you\Projects"

param(
    [Parameter(Mandatory = $true)][string]$WorkDir,
    [int]$RestartDelaySeconds = 15
)

$logDir = Join-Path $env:LOCALAPPDATA "claude-rc"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log = Join-Path $logDir "watchdog.log"

function Write-Log($msg) {
    $line = "{0}  {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $msg
    Add-Content -Path $log -Value $line
    Write-Host $line
}

# Keep the log from growing forever (trim at ~1 MB)
if ((Test-Path $log) -and ((Get-Item $log).Length -gt 1MB)) {
    Get-Content $log -Tail 500 | Set-Content $log
}

$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
if (-not $claude) {
    Write-Log "ERROR: 'claude' not found on PATH. Install Claude Code, then re-run."
    exit 1
}
if (-not (Test-Path $WorkDir)) {
    Write-Log "ERROR: work folder '$WorkDir' does not exist."
    exit 1
}

Write-Log "Watchdog started. claude=$claude folder=$WorkDir"
Set-Location $WorkDir

while ($true) {
    Write-Log "Starting claude remote-control"
    & $claude remote-control
    $code = $LASTEXITCODE
    Write-Log "claude remote-control exited (code $code). Restarting in $RestartDelaySeconds s"
    Start-Sleep -Seconds $RestartDelaySeconds
}
