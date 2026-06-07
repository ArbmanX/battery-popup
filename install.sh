#!/usr/bin/env bash
# battery-popup — per-user installer (no root required).
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/ArbmanX/battery-popup/main/install.sh | bash
# or, from a checkout:
#   ./install.sh
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/ArbmanX/battery-popup/main"
BINDIR="$HOME/.local/bin"
UNITDIR="$HOME/.config/systemd/user"

# Locate a local checkout if we're running from one; otherwise download.
SRC=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "$(dirname "${BASH_SOURCE[0]}")/bin/battery-popup" ]]; then
    SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
fetch() { # $1 = repo-relative path -> stdout
    if [[ -n "$SRC" && -f "$SRC/$1" ]]; then cat "$SRC/$1"
    else curl -fsSL "$REPO_RAW/$1"; fi
}

command -v xterm >/dev/null || echo "! xterm not found — install it (e.g. sudo apt install xterm) for popups to appear."
command -v systemctl >/dev/null || { echo "systemd (systemctl) is required."; exit 1; }

echo "Installing battery-popup for $USER…"
mkdir -p "$BINDIR" "$UNITDIR"

fetch bin/battery-popup > "$BINDIR/battery-popup"
chmod 755 "$BINDIR/battery-popup"

fetch systemd/battery-popup.service.in | sed "s|@BINDIR@|$BINDIR|g" > "$UNITDIR/battery-popup.service"
fetch systemd/battery-popup.timer > "$UNITDIR/battery-popup.timer"

systemctl --user daemon-reload
systemctl --user enable --now battery-popup.timer

echo
echo "✓ Installed: $BINDIR/battery-popup"
echo "✓ Timer enabled (checks battery every minute)."
echo
echo "Test a popup now:"
echo "    echo 79 > \"\${XDG_RUNTIME_DIR:-/tmp}/battery-popup.last\" && \"$BINDIR/battery-popup\""
echo
case ":$PATH:" in *":$BINDIR:"*) ;; *) echo "Note: $BINDIR is not on your PATH (the timer still works regardless).";; esac
