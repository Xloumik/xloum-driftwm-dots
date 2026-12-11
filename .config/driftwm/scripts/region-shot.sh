#!/usr/bin/env bash
set -euo pipefail
file="$HOME/Pictures/Screenshots/$(date +%Y-%m-%d-%H%M%S).png"
geom="$(slurp)" || exit 0
driftwm msg screenshot region --from-screen "$geom" -o "$file" && wl-copy -t image/png < "$file"
