#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backups/xloum-driftwm-$(date +%Y%m%d-%H%M%S)"

cat << 'BANNER'
 __  ___ _                   ____       _  __ _ __        ____  __
 \ \/ / | | ___  _   _ _ __ ___ |  _ \ _ __(_)/ _| |_ __      / /  \/  |
  \  /| | |/ _ \| | | | '_ ` _ \| | | | '__| | |_| __\ \ /\ / /| |\/| |
  /  \| | | (_) | |_| | | | | | | |_| | |  | |  _| |_ \ V  V / | |  | |
 /_/\_\_|_|\___/ \__,_|_| |_| |_|____/|_|  |_|_|  \__| \_/\_/  |_|  |_|

                 Arch Linux Wayland Dotfiles Installer
BANNER
echo ""

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  echo "[ERROR] Do not run install.sh as root. Run it from a regular user account with sudo privileges."
  exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
  echo "[ERROR] This installer only supports Arch Linux (pacman not found)."
  exit 1
fi

if ! sudo -v; then
  echo "[ERROR] sudo privileges are required."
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
  alacritty
  kitty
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

echo "[1/3] Updating system and installing official Arch packages..."
sudo pacman -Syu --needed --noconfirm "${PACMAN_PKGS[@]}"

AUR_PKGS=(
  driftwm
  noctalia-shell
  oh-my-posh-bin
)

echo "[2/3] Checking AUR packages..."
if [[ -n "$AUR_HELPER" ]]; then
  echo "      Installing AUR packages via $AUR_HELPER..."
  "$AUR_HELPER" -S --needed --noconfirm "${AUR_PKGS[@]}" || {
    echo "[WARN] One or more AUR packages (${AUR_PKGS[*]}) were not found or failed to install. Check package names in AUR."
  }
else
  echo "[WARN] No AUR helper (paru/yay) found. Install these manually if needed: ${AUR_PKGS[*]}"
fi

echo "[3/3] Backing up existing configs and deploying repository files..."
mkdir -p "$BACKUP_DIR" "$HOME/.config" "$HOME/.local/share/icons" "$HOME/.local/state" "$HOME/Pictures/Wallpapers"

backup_and_copy_dir() {
  local src="$1"
  local dst="$2"
  local name="$3"

  [[ -d "$src" ]] || return 0

  if [[ -e "$dst" && -n "$(ls -A "$dst" 2>/dev/null || true)" ]]; then
    mkdir -p "$BACKUP_DIR/$name"
    cp -a "$dst/." "$BACKUP_DIR/$name/" 2>/dev/null || true
  fi

  mkdir -p "$dst"
  cp -a "$src/." "$dst/"
}

# Deploy main repository folders matching repo layout
backup_and_copy_dir "$REPO_DIR/config" "$HOME/.config" "config"
backup_and_copy_dir "$REPO_DIR/home" "$HOME" "home"
backup_and_copy_dir "$REPO_DIR/local_share" "$HOME/.local/share" "local_share"
backup_and_copy_dir "$REPO_DIR/local_state" "$HOME/.local/state" "local_state"
backup_and_copy_dir "$REPO_DIR/wallpapers" "$HOME/Pictures/Wallpapers" "wallpapers"

if [[ -d "$REPO_DIR/icons/ArchCursorTheme" ]]; then
  if [[ -d "$HOME/.local/share/icons/ArchCursorTheme" ]]; then
    mkdir -p "$BACKUP_DIR/icons"
    cp -a "$HOME/.local/share/icons/ArchCursorTheme" "$BACKUP_DIR/icons/" 2>/dev/null || true
  fi
  rm -rf "$HOME/.local/share/icons/ArchCursorTheme"
  cp -a "$REPO_DIR/icons/ArchCursorTheme" "$HOME/.local/share/icons/"
elif [[ -d "$REPO_DIR/icons" ]]; then
  backup_and_copy_dir "$REPO_DIR/icons" "$HOME/.local/share/icons" "icons"
fi

# Make driftwm helper scripts executable if deployed
if [[ -d "$HOME/.config/driftwm/scripts" ]]; then
  chmod +x "$HOME/.config/driftwm/scripts/"*.sh 2>/dev/null || true
fi

# Clean up editor tilde backup files (~1~, ~2~) inside ~/.config if any came over
find "$HOME/.config" -type f -name '*~[0-9]*~' -delete 2>/dev/null || true

echo ""
echo "=========================================="
echo " Done! Backups saved to:"
echo " $BACKUP_DIR"
echo " Reboot, log in to a TTY, and run: driftwm"
echo "=========================================="
