#!/usr/bin/env bash
choice=$(printf "Shutdown\nReboot\nHibernate" | fuzzel --dmenu --lines=3 --width=16 --border-radius=12 --border-width=1 --horizontal-pad=16 --vertical-pad=10 --inner-pad=6 --background=2e3440f5 --text-color=d8dee9ff --selection-color=bf616aff --selection-text-color=eceff4ff --border-color=4c566aff --prompt="" --placeholder="")

case "$choice" in
Shutdown) systemctl poweroff ;;
Reboot) systemctl reboot ;;
Hibernate) systemctl hibernate ;;
esac
