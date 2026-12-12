#!/usr/bin/env bash
set -euo pipefail

CFG="$HOME/.config/driftwm/config.toml"
ORIG="/tmp/driftwm-vm-passthrough.orig.toml"
STATE="/tmp/driftwm-vm-passthrough.state"

notify() {
command -v notify-send >/dev/null 2>&1 && notify-send -t 1500 "DriftWM VM Mode" "$1" || true
}

reload_wm() {
driftwm msg relaunch >/dev/null 2>&1 || true
}

if [ -f "$STATE" ] && [ "$(cat "$STATE")" = "on" ]; then
if [ -f "$ORIG" ]; then
cp -f "$ORIG" "$CFG"
fi
echo "off" > "$STATE"
reload_wm
notify "OFF — host keybindings restored"
else
cp -f "$CFG" "$ORIG"
python3 -c 'import re, sys; from pathlib import Path; p = Path(sys.argv[1]); text = p.read_text(); repl = "[keybindings]\n\"mod+shift+end\" = \"exec ~/.config/driftwm/scripts/vm-passthrough.sh\"\n\n"; new_text, n = re.subn(r"(?ms)^\[keybindings\]\n.*?(?=^\[|\Z)", repl, text, count=1); p.write_text(new_text if n else text + "\n" + repl)' "$CFG"
echo "on" > "$STATE"
reload_wm
notify "ON — host keybindings disabled (Win+Shift+End to restore)"
fi
