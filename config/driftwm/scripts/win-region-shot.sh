#!/usr/bin/env bash
set -euo pipefail

pkill -x slurp grim 2>/dev/null || true

out_dir="$HOME/Pictures/Screenshots"
mkdir -p "$out_dir"
file="$out_dir/$(date +%Y-%m-%d-%H%M%S).png"

geom=$(timeout 15s slurp < /dev/null) || exit 0
[ -n "$geom" ] || exit 0

grim -g "$geom" "$file"
[ -s "$file" ] || exit 0

pkill -f "wl-copy -t image/png" 2>/dev/null || true
wl-copy -t image/png < "$file" >/dev/null 2>&1 &
disown || true
