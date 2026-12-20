# Always-on Claude Remote Control

Keeps `claude remote-control` running on your PC so a Claude session in the
cloud or on your phone can always reach it, even if the desktop app won't open.

- Starts automatically when you log in
- Restarts within about 15 seconds if it crashes or exits
- Keeps a log so you can see what happened after a freeze

## Before you install (all systems)

1. Install Claude Code so `claude` works in a terminal.
2. Pick the folder Claude should work in (not your home folder itself), e.g. `C:\Users\you\Projects` or `~/Projects`.
3. In that folder, run `claude remote-control` once by hand. Sign in and accept
   any prompts, then press Ctrl+C. The service can't answer those prompts for you.

## Windows

In PowerShell, from the `always-on\windows` folder:

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -WorkDir "C:\Users\you\Projects" -NoSleep
```

`-NoSleep` stops the laptop sleeping while it's plugged in. Leave it out if you don't want that.

- Check it's running: Task Scheduler → **Claude Remote Control**, or open the log at `%LOCALAPPDATA%\claude-rc\watchdog.log`
- Remove: `Unregister-ScheduledTask -TaskName "Claude Remote Control" -Confirm:$false`

## macOS

```bash
cd always-on/macos && chmod +x install.sh && ./install.sh ~/Projects
```

Log: `~/Library/Logs/claude-rc.log`. `caffeinate` stops the Mac sleeping while the service runs.

## Linux (MX Linux / no systemd): cron + tmux

MX Linux boots with sysvinit by default, so use cron:

```bash
sudo apt install tmux
cd always-on/linux && chmod +x *.sh && ./install-cron.sh ~/Projects
```

Every 5 minutes, and at boot, cron checks that `claude remote-control` is running in a tmux session and starts it if not.
Watch it with `tmux attach -t claude-rc` (detach with Ctrl+B then D). Log: `~/.cache/claude-rc.log`.

## Linux with systemd

```bash
cd always-on/linux && chmod +x install.sh && ./install.sh ~/Projects
```

Logs: `journalctl --user -u claude-remote-control -f`

## If the laptop itself freezes

The watchdog restarts Claude, but it can't recover a laptop that has hung. If that happens:

- **Windows:** make it restart by itself after a crash: System Properties → Advanced → Startup and Recovery → tick **Automatically restart**. Also set **automatic sign-in** (e.g. `netplwiz`), because the task only starts after you log in.
- Check free disk space and RAM. A full disk often makes the Claude app fail to start.
- Clearing the Claude desktop app's cache can fix a UI that won't start:
  Windows `%APPDATA%\Claude\Cache`, macOS `~/Library/Application Support/Claude/Cache`.
