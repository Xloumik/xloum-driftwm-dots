#!/usr/bin/env bash
set -euo pipefail

# Colors & Formatting
BOLD='\033[1m'
DIM='\033[2m'
GREEN='\033[38;2;167;192;128m'
TEAL='\033[38;2;131;192;146m'
BLUE='\033[38;2;127;187;179m'
YELLOW='\033[38;2;219;188;127m'
RED='\033[38;2;230;126;128m'
RESET='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

step()    { printf "\n${BOLD}${TEAL}[%s]${RESET} ${BOLD}%s${RESET}\n" "$1" "$2"; }
info()    { printf "  ${BLUE}::${RESET} %s\n" "$1"; }
success() { printf "  ${GREEN}✓${RESET}  %s\n" "$1"; }
warn()    { printf "  ${YELLOW}!${RESET}  %s\n" "$1"; }
error()   { printf "  ${RED}✗${RESET}  %s\n" "$1"; exit 1; }

clear || true
printf "${BOLD}${GREEN}"
cat << 'BANNER'
  __  ___                       ____       _  __ _   _    _ __  __
  \ \/ / | ___  _   _ _ __ ___ |  _ \ _ __(_)/ _| | | |  | |  \/  |
   \  /| |/ _ \| | | | '_ ` _ \| | | | '__| | |_| |_| |  | | |\/| |
   /  \| | (_) | |_| | | | | | | |_| | |  | |  _|  _| |/\| | |  | |
  /_/\_\_|\___/ \__,_|_| |_| |_|____/|_|  |_|_| |_|  \____/|_|  |_|
BANNER
printf "${RESET}${DIM}  Arch Linux + DriftWM + Noctalia + Everforest Dotfiles Installer${RESET}\n"

if [ "$EUID" -eq 0 ]; then
  error "Do not run this script as root. Run it as your regular user."
fi

# ------------------------------------------------------------------------------
step "1/5" "Installing Official Arch Packages"
# ------------------------------------------------------------------------------
PACKAGES=(
  git base-devel unzip imagemagick
  noctalia foot kitty fuzzel wofi swaync swayosd
  thunar kvantum kvantum-qt5 easyeffects
  fastfetch grim slurp wl-clipboard
  networkmanager upower smartmontools
  ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
)

info "Synchronizing package databases and installing dependencies..."
sudo pacman -Syu --needed --noconfirm "${PACKAGES[@]}"
success "Official packages installed."

# ------------------------------------------------------------------------------
step "2/5" "Checking AUR Helper & Installing AUR Packages"
# ------------------------------------------------------------------------------
AUR_HELPER=""
if command -v paru >/dev/null 2>&1; then
  AUR_HELPER="paru"
elif command -v yay >/dev/null 2>&1; then
  AUR_HELPER="yay"
else
  warn "No AUR helper found. Building yay-bin from AUR..."
  TMP_DIR="$(mktemp -d)"
  git clone https://aur.archlinux.org/yay-bin.git "$TMP_DIR/yay-bin"
  (cd "$TMP_DIR/yay-bin" && makepkg -si --noconfirm)
  rm -rf "$TMP_DIR"
  AUR_HELPER="yay"
fi
info "Using AUR helper: ${BOLD}$AUR_HELPER${RESET}"

AUR_PACKAGES=(
  driftwm
  oh-my-posh-bin
  easyeffects-digitalone1-presets-git
)

"$AUR_HELPER" -S --needed --noconfirm "${AUR_PACKAGES[@]}"
success "AUR packages installed."

# ------------------------------------------------------------------------------
step "3/5" "Backing Up Existing Configurations"
# ------------------------------------------------------------------------------
mkdir -p "$BACKUP_DIR"
CONFIG_ITEMS=(
  driftwm noctalia matugen foot kitty alacritty fuzzel wofi
  swaync swayosd Kvantum gtk-3.0 gtk-4.0 easyeffects fastfetch oh-my-posh
)

BACKED_UP=0
for item in "${CONFIG_ITEMS[@]}"; do
  if [ -e "$HOME/.config/$item" ]; then
    cp -rL "$HOME/.config/$item" "$BACKUP_DIR/" 2>/dev/null || true
    BACKED_UP=1
  fi
done

if [ "$BACKED_UP" -eq 1 ]; then
  success "Backup saved to ${DIM}$BACKUP_DIR${RESET}"
else
  rmdir "$BACKUP_DIR" 2>/dev/null || true
  info "No existing configs needed backup."
fi

# ------------------------------------------------------------------------------
step "4/5" "Deploying Dotfiles, Themes & Wallpapers"
# ------------------------------------------------------------------------------
mkdir -p "$HOME/.config" "$HOME/.local/share" "$HOME/.local/state" "$HOME/.local/bin" "$HOME/Pictures"

# Remove stale symlinks/directories that block clean overwrites
rm -rf "$HOME/.config/gtk-3.0" \
       "$HOME/.config/gtk-4.0" \
       "$HOME/.config/noctalia" \
       "$HOME/.config/fastfetch" \
       "$HOME/.local/state/noctalia" \
       "$HOME/.cache/noctalia"
rm -f  "$HOME/.local/bin/oh-my-posh"

[ -d "$SCRIPT_DIR/config" ]      && cp -rf "$SCRIPT_DIR/config/."      "$HOME/.config/"
[ -d "$SCRIPT_DIR/local_share" ] && cp -rf "$SCRIPT_DIR/local_share/." "$HOME/.local/share/"
[ -d "$SCRIPT_DIR/local_state" ] && cp -rf "$SCRIPT_DIR/local_state/." "$HOME/.local/state/"
[ -d "$SCRIPT_DIR/home" ]        && cp -rf "$SCRIPT_DIR/home/."        "$HOME/"
[ -d "$SCRIPT_DIR/wallpapers" ]  && cp -rf "$SCRIPT_DIR/wallpapers/."  "$HOME/Pictures/"

success "Configurations, Noctalia Osaka Jade palette, and Fastfetch assets deployed."

# --- Deploy Cursor Theme ---
mkdir -p "$HOME/.icons/default" "$HOME/.local/share/icons/default" "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"

CURSOR_SRC=""
if [ -d "$SCRIPT_DIR/icons/ArchCursorTheme" ]; then
  CURSOR_SRC="$SCRIPT_DIR/icons/ArchCursorTheme"
elif [ -f "$HOME/Downloads/135902-ArchCursorTheme.tar.tar" ]; then
  TMP_CUR="$(mktemp -d)"
  tar -xf "$HOME/Downloads/135902-ArchCursorTheme.tar.tar" -C "$TMP_CUR" 2>/dev/null || true
  if [ -d "$TMP_CUR/ArchCursorTheme" ]; then
    CURSOR_SRC="$TMP_CUR/ArchCursorTheme"
  elif [ -d "$TMP_CUR/cursors" ]; then
    CURSOR_SRC="$TMP_CUR"
  fi
fi

if [ -n "${CURSOR_SRC:-}" ] && [ -d "$CURSOR_SRC" ]; then
  if [ -d "$HOME/.local/share/icons/ArchCursorTheme" ] || [ -d "$HOME/.icons/ArchCursorTheme" ]; then
    mkdir -p "$BACKUP_DIR/icons"
    [ -d "$HOME/.local/share/icons/ArchCursorTheme" ] && cp -rL "$HOME/.local/share/icons/ArchCursorTheme" "$BACKUP_DIR/icons/" 2>/dev/null || true
    [ -d "$HOME/.icons/ArchCursorTheme" ] && cp -rL "$HOME/.icons/ArchCursorTheme" "$BACKUP_DIR/icons/home-icons-ArchCursorTheme" 2>/dev/null || true
  fi
  rm -rf "$HOME/.icons/ArchCursorTheme" "$HOME/.local/share/icons/ArchCursorTheme"
  cp -rL "$CURSOR_SRC" "$HOME/.icons/ArchCursorTheme"
  cp -rL "$CURSOR_SRC" "$HOME/.local/share/icons/ArchCursorTheme"

  for theme_dir in "$HOME/.icons/ArchCursorTheme" "$HOME/.local/share/icons/ArchCursorTheme"; do
    if [ ! -f "$theme_dir/index.theme" ]; then
      cat << 'CURTHEME' > "$theme_dir/index.theme"
[Icon Theme]
Name=ArchCursorTheme
Comment=Arch cursor theme
Inherits=hicolor
CURTHEME
    fi
  done
fi

if [ -n "${TMP_CUR:-}" ] && [ -d "${TMP_CUR:-}" ]; then
  rm -rf "$TMP_CUR"
fi

cat << 'THEME' > "$HOME/.icons/default/index.theme"
[Icon Theme]
Inherits=ArchCursorTheme
THEME
cp -f "$HOME/.icons/default/index.theme" "$HOME/.local/share/icons/default/index.theme"

for gtk_ini in "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"; do
  if [ -f "$gtk_ini" ]; then
    sed -i 's/^gtk-cursor-theme-name=.*/gtk-cursor-theme-name=ArchCursorTheme/' "$gtk_ini"
    sed -i 's/^gtk-cursor-theme-size=.*/gtk-cursor-theme-size=24/' "$gtk_ini"
    grep -q '^gtk-cursor-theme-name=' "$gtk_ini" || echo 'gtk-cursor-theme-name=ArchCursorTheme' >> "$gtk_ini"
    grep -q '^gtk-cursor-theme-size=' "$gtk_ini" || echo 'gtk-cursor-theme-size=24' >> "$gtk_ini"
  else
    cat << 'GTKINI' > "$gtk_ini"
[Settings]
gtk-cursor-theme-name=ArchCursorTheme
gtk-cursor-theme-size=24
GTKINI
  fi
done

find "$HOME/.config" -type f -name '*~[0-9]*~' -delete 2>/dev/null || true

command -v gsettings >/dev/null 2>&1 && gsettings set org.gnome.desktop.interface cursor-theme 'ArchCursorTheme' 2>/dev/null || true
command -v gsettings >/dev/null 2>&1 && gsettings set org.gnome.desktop.interface cursor-size 24 2>/dev/null || true
success "Cursor theme (ArchCursorTheme) deployed."


# ------------------------------------------------------------------------------
step "5/5" "Configuring System Services & Collectors"
# ------------------------------------------------------------------------------
COLLECTOR="$HOME/.local/state/noctalia/plugins/materialized/community/drive-health/packaging/install-system-collector.sh"
if [ -f "$COLLECTOR" ]; then
  info "Installing Noctalia drive-health read-only collector..."
  sudo bash "$COLLECTOR" --interval-minutes 15 >/dev/null 2>&1 || warn "Collector skipped (virtual disk or unsupported hardware)."
  success "Drive-health collector configured."
fi

printf "\n${BOLD}${GREEN}====================================================================${RESET}\n"
printf "${BOLD}${GREEN}  Installation complete!${RESET}\n"
printf "  1. Run ${BOLD}reboot${RESET} to restart your system.\n"
printf "  2. Log in with your user credentials in the TTY.\n"
printf "  3. Run ${BOLD}driftwm${RESET} to launch your desktop session.\n"
printf "${BOLD}${GREEN}====================================================================${RESET}\n\n"
