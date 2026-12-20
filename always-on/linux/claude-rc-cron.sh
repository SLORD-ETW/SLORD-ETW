#!/bin/bash
# Cron watchdog for systems without systemd (e.g. MX Linux on sysvinit).
# Runs from cron every 5 minutes and at boot. If the tmux session
# "claude-rc" isn't running, it starts `claude remote-control` inside it.
# See what it's doing:  tmux attach -t claude-rc   (detach: Ctrl+B then D)
#
# Usage: claude-rc-cron.sh /path/to/workdir
set -u
WORKDIR="${1:?usage: claude-rc-cron.sh /path/to/workdir}"
export PATH="$HOME/.local/bin:$HOME/.npm-global/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
LOG="$HOME/.cache/claude-rc.log"
mkdir -p "$(dirname "$LOG")"

# Keep the log small
[ -f "$LOG" ] && [ "$(wc -c <"$LOG")" -gt 1000000 ] && tail -n 500 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"

if tmux has-session -t claude-rc 2>/dev/null; then
    exit 0
fi

CLAUDE="$(command -v claude || true)"
if [ -z "$CLAUDE" ]; then
    echo "$(date '+%F %T') ERROR: claude not found on PATH" >>"$LOG"
    exit 1
fi

echo "$(date '+%F %T') starting claude remote-control in $WORKDIR" >>"$LOG"
# Inner loop restarts it quickly if it exits; cron restarts the whole session if tmux dies.
tmux new-session -d -s claude-rc -c "$WORKDIR" \
    "while true; do '$CLAUDE' remote-control; echo \"\$(date '+%F %T') exited (\$?), restarting\" >>'$LOG'; sleep 15; done"
