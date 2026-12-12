#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  echo "Error: Do not run install.sh as root. Run it from a regular user with sudo privileges."
  exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
  echo "Error: This installer only supports Arch Linux (pacman not found)."
  exit 1
fi

if ! sudo -v; then
  echo "Error: sudo privileges are required."
  exit 1
fi

AUR_HELPER=""
for helper in paru yay; do
  if command -v "$helper" >/dev/null 2>&1; then
    AUR_HELPER="$helper"
    break
  fi
done

PACMAN_PKGS=(
  foot
  fastfetch
  fuzzel
  wofi
  swaync
  swayosd
  kvantum
  easyeffects
  ttf-jetbrains-mono-nerd
)

echo "==> Updating system and installing official Arch packages..."
sudo pacman -Syu --needed --noconfirm "${PACMAN_PKGS[@]}"

AUR_PKGS=(
  driftwm
  noctalia-shell
  oh-my-posh-bin
)

if [[ -n "$AUR_HELPER" ]]; then
  echo "==> Installing AUR packages via $AUR_HELPER..."
  "$AUR_HELPER" -S --needed --noconfirm "${AUR_PKGS[@]}" || {
    echo "Warning: One or more AUR packages (${AUR_PKGS[*]}) were not found or failed to install. Verify package names in AUR."
  }
else
  echo "Warning: No AUR helper (paru/yay) found. Install these manually if needed: ${AUR_PKGS[*]}"
fi

echo "==> Backing up existing configs and deploying repository files..."
mkdir -p "$HOME/.config" "$HOME/.local/share/icons" "$HOME/.local/state" "$HOME/Pictures/Wallpapers"

if [[ -d "$REPO_DIR/config" ]]; then
  cp -rn "$REPO_DIR/config/." "$HOME/.config/"
fi

if [[ -d "$REPO_DIR/home" ]]; then
  cp -rn "$REPO_DIR/home/." "$HOME/"
fi

if [[ -d "$REPO_DIR/icons/ArchCursorTheme" ]]; then
  rm -rf "$HOME/.local/share/icons/ArchCursorTheme"
  cp -r "$REPO_DIR/icons/ArchCursorTheme" "$HOME/.local/share/icons/"
elif [[ -d "$REPO_DIR/icons" ]]; then
  cp -rn "$REPO_DIR/icons/." "$HOME/.local/share/icons/"
fi

if [[ -d "$REPO_DIR/local_share" ]]; then
  cp -rn "$REPO_DIR/local_share/." "$HOME/.local/share/"
fi

if [[ -d "$REPO_DIR/local_state" ]]; then
  cp -rn "$REPO_DIR/local_state/." "$HOME/.local/state/"
fi

if [[ -d "$REPO_DIR/wallpapers" ]]; then
  cp -rn "$REPO_DIR/wallpapers/." "$HOME/Pictures/Wallpapers/"
fi

echo "==> Done! Reboot your system, log in to a TTY, and run: driftwm"