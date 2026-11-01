#!/bin/bash
# Clean toggle for zm-desktop-clock
if systemctl --user is-active --quiet zm-desktop-clock.service; then
    systemctl --user stop zm-desktop-clock.service
    echo "zm-desktop-clock disabled (stopped)"
else
    systemctl --user start zm-desktop-clock.service
    echo "zm-desktop-clock enabled (started)"
fi
