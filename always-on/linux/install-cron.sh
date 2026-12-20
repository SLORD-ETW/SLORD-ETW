#!/bin/bash
# Installs the cron watchdog (for Linux without systemd, e.g. MX Linux).
#   ./install-cron.sh ~/Projects
# Remove: crontab -l | grep -v claude-rc-cron | crontab -
set -euo pipefail
WORKDIR="$(cd "${1:?usage: ./install-cron.sh /path/to/folder}" && pwd)"
command -v tmux >/dev/null || { echo "Install tmux first:  sudo apt install tmux"; exit 1; }

DEST="$HOME/.local/bin/claude-rc-cron.sh"
mkdir -p "$(dirname "$DEST")"
cp "$(dirname "$0")/claude-rc-cron.sh" "$DEST"
chmod +x "$DEST"

( crontab -l 2>/dev/null | grep -v claude-rc-cron || true
  echo "@reboot sleep 60 && $DEST \"$WORKDIR\""
  echo "*/5 * * * * $DEST \"$WORKDIR\""
) | crontab -

"$DEST" "$WORKDIR"
echo "Installed. Running now in tmux session 'claude-rc'."
echo "Watch it: tmux attach -t claude-rc   Log: ~/.cache/claude-rc.log"
