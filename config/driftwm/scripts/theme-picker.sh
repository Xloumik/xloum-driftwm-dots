#!/usr/bin/env bash
set -euo pipefail

THEMES_DIR="$HOME/.config/driftwm/themes"
[ -d "$THEMES_DIR" ] || exit 0

chosen=$(find "$THEMES_DIR" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort | fuzzel --dmenu --width=40 --prompt="theme › ")
[ -n "$chosen" ] || exit 0

THEME_PATH="$THEMES_DIR/$chosen"
[ -f "$THEME_PATH/apply.sh" ] && bash "$THEME_PATH/apply.sh"
driftwm msg action reload-config
