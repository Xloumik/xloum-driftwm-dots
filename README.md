<div align="center">

# xloum-driftwm-dots

**A clean, dark Everforest & Osaka Jade Wayland desktop setup built specifically for DriftWM on Arch Linux.**

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)](https://archlinux.org)
[![Wayland](https://img.shields.io/badge/Wayland-FFBC00?style=for-the-badge&logo=wayland&logoColor=black)](https://wayland.freedesktop.org)
[![DriftWM](https://img.shields.io/badge/WM-DriftWM-549e6a?style=for-the-badge)](#)
[![Noctalia](https://img.shields.io/badge/Shell-Noctalia-509475?style=for-the-badge)](#)
[![Telegram](https://img.shields.io/badge/Telegram-@rlyfreak-26A4E2?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/rlyfreak)

</div>

---

## Showcase

<div align="center">

![Showcase 1](assets/showcase1.jpg)

</div>

---

## Disclaimer & Support

> [!IMPORTANT]
> - **Built for DriftWM:** These dotfiles are specifically configured for **DriftWM** with **Noctalia** on Wayland.
> - **Tested Only on Arch Linux:** This setup has **only been tested on Arch Linux**. Other distributions or Arch derivatives are not officially supported.
> - **Work in Progress:** Minor bugs or visual quirks may still appear depending on your hardware or display setup.
> - **Found a bug?** Message me on Telegram: **[@rlyfreak](https://t.me/rlyfreak)** — I will do my best to fix issues and keep everything clean and polished.

---

## System Requirements & Dependencies

- **OS:** Pure **Arch Linux** (`pacman` + `sudo` from a non-root user).
- **AUR Helper:** Recommended (`paru` or `yay`) for packages not in official Arch repos (`driftwm`, `noctalia-shell`, `oh-my-posh-bin` — verify exact AUR package names if needed).
- **Core Packages Installed by `install.sh`:**
  - `foot` (terminal), `fastfetch` (system info), `fuzzel` / `wofi` (launchers), `swaync` / `swayosd` (notifications & OSD)
  - `kvantum` (Qt styling), `easyeffects` (audio presets), `ttf-jetbrains-mono-nerd` (Nerd Font)
- **GPU / Drivers:** Graphics drivers (`mesa`, Vulkan/Wayland drivers for your GPU) are **not** installed automatically by `install.sh` and should already be configured for Wayland.

---

## Desktop Stack

| Component | Tool / Theme | Details |
| :--- | :--- | :--- |
| **Window Manager** | `driftwm` | Wayland compositor (`us,ua` keyboard layouts) |
| **Desktop Shell** | `noctalia` | Bar, widgets, plugins & `Osaka jade` palette (adapted from [nixxoq/dotfiles](https://github.com/nixxoq/dotfiles)) |
| **Terminal** | `foot` | `Everforest-Green-Dark` & `JetBrainsMono Nerd Font` |
| **Prompt & Fetch** | `oh-my-posh` & `fastfetch` | `everforest.omp.json` + fastfetch setup inspired by [LierB/fastfetch](https://github.com/LierB/fastfetch/tree/master) |
| **Launcher & OSD** | `fuzzel`, `wofi`, `swaync`, `swayosd` | App launcher, notifications & volume/brightness OSD |
| **GTK / Qt & Audio** | `Kvantum`, `EasyEffects` | Everforest GTK styling & audio presets |
| **Cursor & Wallpaper** | `ArchCursorTheme` | Custom blue Arch cursor + wallpaper from [maxhu08/dotfiles-old](https://github.com/maxhu08/dotfiles-old/tree/master) |

---

## Keybindings

> Check `~/.config/driftwm/` to confirm or customize bindings for your exact `driftwm` build.

| Action | Shortcut | Notes |
| :--- | :--- | :--- |
| **Terminal (`foot`)** | `Super + Return` *(verify in `driftwm` config)* | Opens `foot` with Everforest theme |
| **App Launcher (`fuzzel` / `wofi`)** | `Super + D` *(verify in `driftwm` config)* | Launch installed applications |
| **Close Focused Window** | `Super + Q` *(verify in `driftwm` config)* | Closes active window |
| **Switch Keyboard Layout** | `Alt + Shift` / `Super + Space` *(verify in config)* | Configured `us,ua` layouts |
| **Notifications Center** | `swaync` shortcut *(verify in config)* | Opens notification panel |

---

## Installation Guide

> [!NOTE]
> Do **not** run `install.sh` as `root`. Run it from a regular user account with `sudo` privileges.

### 1. Clone the Repository
```bash
git clone https://github.com/Xloumik/xloum-driftwm-dots.git
cd xloum-driftwm-dots
```

### 2. Run the Installer
```bash
chmod +x install.sh
./install.sh
```

### 3. Reboot & Launch Session
1. Restart your system:
   ```bash
   reboot
   ```
2. Log in with your username and password in the TTY.
3. Start the desktop session:
   ```bash
   driftwm
   ```

---

## Credits

- **Noctalia Shell Config:** [nixxoq/dotfiles](https://github.com/nixxoq/dotfiles)
- **Fastfetch Config:** [LierB/fastfetch](https://github.com/LierB/fastfetch/tree/master)
- **Wallpapers:** [maxhu08/dotfiles-old](https://github.com/maxhu08/dotfiles-old/tree/master)

---

## Repository Structure

```text
xloum-driftwm-dots/
├── assets/        # Showcase media (showcase1.jpg)
├── config/        # ~/.config files (driftwm, noctalia, foot, fastfetch, oh-my-posh, etc.)
├── home/          # Home dotfiles (.bashrc, etc.)
├── icons/         # Custom ArchCursorTheme -> ~/.local/share/icons/
├── local_state/   # Noctalia state, plugins & Osaka jade palette data -> ~/.local/state/
├── wallpapers/    # Desktop wallpapers
├── install.sh     # Automated Arch Linux deployment script
└── README.md
```

---

<div align="center">

<sub>Built for DriftWM on Arch Linux · Bugs & feedback on Telegram: <a href="https://t.me/rlyfreak">@rlyfreak</a></sub>

</div>