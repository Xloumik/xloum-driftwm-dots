#!/usr/bin/env bash
CSS="$HOME/.config/waybar/topbar.css"
STATE_FILE="/tmp/waybar_hidden"

if [ -f "$STATE_FILE" ]; then
rm -f "$STATE_FILE"
sed -i 's/opacity: 0;/opacity: 1;/; s/margin-top: -40px;/margin-top: 0px;/' "$CSS"
pkill -SIGUSR2 waybar || true
else
touch "$STATE_FILE"
sed -i 's/opacity: 1;/opacity: 0;/; s/margin-top: 0px;/margin-top: -40px;/' "$CSS"
pkill -SIGUSR2 waybar || true
sleep 0.25
fi
