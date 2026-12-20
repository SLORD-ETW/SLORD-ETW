#!/bin/bash
# Installs a systemd user service that keeps `claude remote-control` running,
# and lets it keep running after you log out (linger).
#
#   ./install.sh ~/Projects
# Logs:   journalctl --user -u claude-remote-control -f
# Remove: systemctl --user disable --now claude-remote-control
set -euo pipefail

WORKDIR="${1:?usage: ./install.sh /path/to/folder}"
WORKDIR="$(cd "$WORKDIR" && pwd)"
CLAUDE="$(command -v claude || true)"
[ -n "$CLAUDE" ] || { echo "'claude' not found on PATH. Install Claude Code first."; exit 1; }

DEST="$HOME/.config/systemd/user/claude-remote-control.service"
mkdir -p "$(dirname "$DEST")"
sed -e "s|__WORKDIR__|$WORKDIR|g" -e "s|__CLAUDE__|$CLAUDE|g" \
    "$(dirname "$0")/claude-remote-control.service" > "$DEST"

systemctl --user daemon-reload
systemctl --user enable --now claude-remote-control
loginctl enable-linger "$USER" 2>/dev/null || echo "(could not enable linger; service runs only while logged in)"
echo "Installed. Logs: journalctl --user -u claude-remote-control -f"
