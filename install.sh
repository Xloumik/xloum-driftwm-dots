#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

PACMAN_PKGS=(
    git base-devel
    noctalia
    foot kitty fuzzel wofi
    swaync swayosd thunar
    kvantum kvantum-qt5
    easyeffects fastfetch 
    grim slurp wl-clipboard unzip unzip
    networkmanager upower smartmontools
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
)

AUR_PKGS=(
    driftwm
    easyeffects-digitalone1-presets-git
)

echo "==> [1/4] Оновлення системи та встановлення пакетів з офіційних репозиторіїв..."
sudo pacman -Syu --needed --noconfirm "${PACMAN_PKGS[@]}"

echo "==> [2/4] Перевірка AUR-хелпера (paru / yay)..."
if ! command -v paru &>/dev/null && ! command -v yay &>/dev/null; then
    echo "Встановлюю paru-bin..."
    TMP_AUR=$(mktemp -d)
    git clone https://aur.archlinux.org/paru-bin.git "$TMP_AUR/paru-bin"
    (cd "$TMP_AUR/paru-bin" && makepkg -si --noconfirm)
    rm -rf "$TMP_AUR"
fi

AUR_HELPER=$(command -v paru || command -v yay)

echo "==> [3/4] Встановлення AUR-пакетів (driftwm та пресети EasyEffects)..."
"$AUR_HELPER" -S --needed --noconfirm "${AUR_PKGS[@]}"

echo "==> [4/4] Резервне копіювання старих конфігів та встановлення дотфайлів..."
mkdir -p "$HOME/.config"
for dir in "$REPO_DIR/.config/"*; do
    name=$(basename "$dir")
    if [ -e "$HOME/.config/$name" ]; then
        mkdir -p "$BACKUP_DIR"
        echo "Бекап ~/.config/$name -> $BACKUP_DIR/$name"
        mv "$HOME/.config/$name" "$BACKUP_DIR/$name"
    fi
    cp -r "$dir" "$HOME/.config/$name"
done

chmod +x "$HOME/.config/driftwm/scripts/"*.sh 2>/dev/null || true

echo "==> Готово!"
if [ -d "$BACKUP_DIR" ]; then
    echo "Старі конфіги збережено в: $BACKUP_DIR"
fi
echo "Перезавантаж сесію або запусти driftwm."



# --- Sync all configs, Noctalia state/palette, Fastfetch logo & AUR oh-my-posh ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$HOME/.config" "$HOME/.local/share" "$HOME/.local/state" "$HOME/Pictures"
rm -rf "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0" "$HOME/.config/noctalia" "$HOME/.local/state/noctalia" "$HOME/.cache/noctalia"
[ -d "$SCRIPT_DIR/config" ] && cp -rf "$SCRIPT_DIR/config/." "$HOME/.config/"
[ -d "$SCRIPT_DIR/local_share" ] && cp -rf "$SCRIPT_DIR/local_share/." "$HOME/.local/share/"
[ -d "$SCRIPT_DIR/local_state" ] && cp -rf "$SCRIPT_DIR/local_state/." "$HOME/.local/state/"
[ -d "$SCRIPT_DIR/home" ] && cp -rf "$SCRIPT_DIR/home/." "$HOME/"
[ -d "$SCRIPT_DIR/wallpapers" ] && cp -rf "$SCRIPT_DIR/wallpapers/." "$HOME/Pictures/"
rm -f "$HOME/.local/bin/oh-my-posh"
if ! command -v oh-my-posh >/dev/null 2>&1; then
  if command -v paru >/dev/null 2>&1; then
    paru -S --noconfirm oh-my-posh-bin
  elif command -v yay >/dev/null 2>&1; then
    yay -S --noconfirm oh-my-posh-bin
  fi
fi
COLLECTOR="$HOME/.local/state/noctalia/plugins/materialized/community/drive-health/packaging/install-system-collector.sh"
[ -f "$COLLECTOR" ] && sudo bash "$COLLECTOR" --interval-minutes 15 || true
