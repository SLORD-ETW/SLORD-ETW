#!/bin/bash
# Installs a launchd agent that keeps `claude remote-control` running
# (restarts it on exit, starts at login, stops the Mac idle-sleeping).
#
#   ./install.sh ~/Projects
# Remove with:
#   launchctl bootout gui/$(id -u)/com.claude.remote-control
#   rm ~/Library/LaunchAgents/com.claude.remote-control.plist
set -euo pipefail

WORKDIR="${1:?usage: ./install.sh /path/to/folder}"
WORKDIR="$(cd "$WORKDIR" && pwd)"
CLAUDE="$(command -v claude || true)"
[ -n "$CLAUDE" ] || { echo "'claude' not found on PATH. Install Claude Code first."; exit 1; }

LABEL=com.claude.remote-control
DEST="$HOME/Library/LaunchAgents/$LABEL.plist"
SRC="$(dirname "$0")/$LABEL.plist"
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"

sed -e "s|__WORKDIR__|$WORKDIR|g" -e "s|__CLAUDE__|$CLAUDE|g" \
    -e "s|__HOME__|$HOME|g" -e "s|__PATH__|$PATH|g" "$SRC" > "$DEST"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$DEST"
echo "Installed. Log: ~/Library/Logs/claude-rc.log"
