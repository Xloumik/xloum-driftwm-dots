#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="$HOME/.local/state/driftwm/nightlight-always-on"
mkdir -p "$(dirname "$STATE_FILE")"

get_state() {
  if [ -f "$STATE_FILE" ]; then
    tr -d '[:space:]' < "$STATE_FILE" 2>/dev/null || echo "0"
  else
    echo "0"
  fi
}

wait_for_noctalia() {
  local i=0
  while [ "$i" -lt 40 ]; do
    if pgrep -x noctalia >/dev/null 2>&1 && noctalia msg status >/dev/null 2>&1; then
      return 0
    fi
    sleep 0.25
    i=$((i + 1))
  done
  return 1
}

case "${1:-toggle}" in
  toggle)
    if [ "$(get_state)" = "1" ]; then
      noctalia msg nightlight-force-toggle >/dev/null 2>&1 || true
      echo "0" > "$STATE_FILE"
    else
      noctalia msg nightlight-force-toggle >/dev/null 2>&1 || true
      echo "1" > "$STATE_FILE"
    fi
    ;;
  on)
    if [ "$(get_state)" != "1" ]; then
      noctalia msg nightlight-force-toggle >/dev/null 2>&1 || true
      echo "1" > "$STATE_FILE"
    fi
    ;;
  off)
    if [ "$(get_state)" = "1" ]; then
      noctalia msg nightlight-force-toggle >/dev/null 2>&1 || true
      echo "0" > "$STATE_FILE"
    fi
    ;;
  restore)
    if [ "$(get_state)" = "1" ] && wait_for_noctalia; then
      sleep 0.5
      noctalia msg nightlight-force-toggle >/dev/null 2>&1 || true
    fi
    ;;
  *)
    echo "Usage: $0 {toggle|on|off|restore}" >&2
    exit 1
    ;;
esac
