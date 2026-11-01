#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Create config directory if not present
mkdir -p "$HOME/.config/zm-desktop-clock"

# Install systemd user service
mkdir -p "$HOME/.config/systemd/user"
cp "$SCRIPT_DIR/zm-desktop-clock.service" "$HOME/.config/systemd/user/"

systemctl --user daemon-reload
systemctl --user enable --now zm-desktop-clock.service

echo "✓ zm-desktop-clock installed and started successfully"
echo "  Status:  systemctl --user status zm-desktop-clock"
echo "  Stop:    systemctl --user stop zm-desktop-clock"
echo "  Start:   systemctl --user start zm-desktop-clock"
echo "  Toggle:  $SCRIPT_DIR/toggle.sh"
echo "  Config:  ~/.config/zm-desktop-clock/config.json"
