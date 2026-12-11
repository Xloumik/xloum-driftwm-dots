#!/usr/bin/env bash
out="/tmp/driftwm-keybinds.txt"
python3 - <<'PY' > "$out" 2>&1
import tomllib

cfg = os.path.expanduser("~/.config/driftwm/config.toml")
with open(cfg, "rb") as f:
    data = tomllib.load(f)

binds = data.get("keybindings", {})

def describe(action: str) -> str:
    a = action.strip()
    if "move-to-snap up" in a:
        return "Snap window up"
    if "move-to-snap left" in a:
        return "Snap window left"
    if "move-to-snap down" in a:
        return "Snap window down"
    if "move-to-snap right" in a:
        return "Snap window right"
    if "focus-nearest up" in a:
        return "Focus window above"
    if "focus-nearest left" in a:
        return "Focus window left"
    if "focus-nearest down" in a:
        return "Focus window below"
    if "focus-nearest right" in a:
        return "Focus window right"
    if "screenshot-region" in a:
        return "Region screenshot"
    if "relaunch" in a:
        return "Reload / restart DriftWM"
    if "thunar" in a:
        return "Open file manager (Thunar)"
    if "theme-picker" in a:
        return "Open theme picker"
    if "footclient" in a:
        return "Open terminal (Foot)"
    if "ptyxis" in a:
        return "Open terminal (Ptyxis)"
    if "panel-toggle launcher" in a:
        return "Toggle app launcher"
    if "spotlight" in a:
        return "Open search / spotlight"
    if "show-keybinds.sh" in a:
        return "Show this keybinds window"
    return a

def category_of(key: str, action: str) -> str:
    k = key.lower()
    a = action.lower()
    if "move-to-snap" in a or "focus-nearest" in a:
        return "Focus & Snapping"
    if "launcher" in a or "spotlight" in a or "thunar" in a or "footclient" in a or "ptyxis" in a:
        return "Apps & Launcher"
    if "relaunch" in a or "theme-picker" in a or "show-keybinds" in a:
        return "System & Theme"
    return "Utilities"

groups = {
    "Focus & Snapping": [],
    "Apps & Launcher": [],
    "System & Theme": [],
    "Utilities": [],
}

for key, action in binds.items():
    groups[category_of(key, action)].append((key, describe(action)))

for cat, items in groups.items():
    if not items:
        continue
    print(f"── {cat} {'─' * max(2, 46 - len(cat))}")
    for key, desc in items:
        print(f"  {key:<20}  {desc}")
    print()
PY
setsid -f foot --window-size-chars=56x28 --title="DriftWM Keybindings" -e sh -c "cat '$out'; echo ''; echo 'Press Enter to close...'; read -r _" >/dev/null 2>&1
