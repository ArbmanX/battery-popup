#!/usr/bin/env bash
# battery-popup — per-user uninstaller.
set -euo pipefail
BINDIR="$HOME/.local/bin"
UNITDIR="$HOME/.config/systemd/user"

systemctl --user disable --now battery-popup.timer 2>/dev/null || true
rm -f "$UNITDIR/battery-popup.service" "$UNITDIR/battery-popup.timer"
rm -f "$BINDIR/battery-popup"
rm -f "${XDG_RUNTIME_DIR:-/tmp}/battery-popup.last"
systemctl --user daemon-reload 2>/dev/null || true
echo "✓ battery-popup removed."
