#!/bin/bash
set -e

systemctl --user disable --now zm-desktop-clock.service 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/zm-desktop-clock.service"
systemctl --user daemon-reload

echo "✓ zm-desktop-clock service removed and stopped"
echo "  Config remains at ~/.config/zm-desktop-clock/config.json"
