#!/usr/bin/env bash
set -euo pipefail

CONFIG="$HOME/.config/driftwm/config.toml"

LIST=$(python3 -c 'import sys, tomllib; d = tomllib.load(open(sys.argv[1], "rb")); mod = d.get("mod_key", "super").capitalize(); rows = [(" + ".join(mod if x.lower() == "mod" else x.capitalize() for x in k.split("+")), v) for k, v in d.get("keybindings", {}).items() if v != "none"]; w = max((len(c) for c, _ in rows), default=18); print("\n".join(f"{c:<{w}}  ›  {a}" for c, a in rows))' "$CONFIG")

[ -n "$LIST" ] || exit 0
printf '%s\n' "$LIST" | fuzzel --dmenu --width=50 --no-run-if-empty --prompt="keybinds › " >/dev/null
