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
    easyeffects fastfetch oh-my-posh
    grim slurp wl-clipboard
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
