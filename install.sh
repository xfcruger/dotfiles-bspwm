#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

PACKAGESPACMAN=(
    "bspwm"
    "sxhkd"
    "rofi"
    "yazi"
    "btop"
    "libnotify"
    "polybar"
    "dunst"
    "kitty"
    "fish"
    "firefox"
    "ttf-jetbrains-mono-nerd"
    "maim"
    "feh"
    "clipmenu"
    "xclip"
    "fastfetch"
    "xorg-xset"
    "xorg-xsetroot"
    "xorg-xrandr"
    "xorg-xinit"
    "xorg-server"
    "base-devel"
    "ly"
)

PACKAGESPARU=(
    "picom-ftlabs-git"
    "i3lock-color"
    "udevil"
)

# Pacman Update
echo "Update pacman..."
sudo pacman -Syu --noconfirm

# Pacman Install
echo "Installing utilities..."
for package in "${PACKAGESPACMAN[@]}"; do
    echo "Installing $package..."
    if sudo pacman -S --noconfirm --needed "$package"; then
        echo "✓ $package installed"
    else
        echo "✗ Error while installing $package"
    fi
done

# Paru Install
if command -v paru >/dev/null 2>&1; then
    echo "✓ paru already installed"
else
    echo "Paru helper needed"
    echo "Install from git or pacman"
    echo "p = pacman g = git"
    read -r -p "Continue? (p/g): " ans

    if [[ "$ans" == "g" ]]; then
        echo "Installing paru from git..."
        sudo pacman -S --needed --noconfirm base-devel git
        rm -rf "$SCRIPT_DIR/paru"
        git clone https://archlinux.org/paru.git "$SCRIPT_DIR/paru"
        (cd "$SCRIPT_DIR/paru" && makepkg -si)
        rm -rf "$SCRIPT_DIR/paru"
    elif [[ "$ans" == "p" ]]; then
        echo "Installing paru from pacman..."
        sudo pacman -S --noconfirm --needed paru
    else
        echo "Invalid option: $ans"
        exit 1
    fi
fi

# Paru Packages
echo "Installing AUR packages..."
for package in "${PACKAGESPARU[@]}"; do
    echo "Installing $package..."
    if paru -S --noconfirm --needed "$package"; then
        echo "✓ $package installed"
    else
        echo "✗ Error while installing $package"
    fi
done

# Copy wallpaper
echo "Copy wallpaper..."
rm -rf "$HOME/.wallpapers"
mkdir -p "$HOME/.wallpapers/"
cp -rf -v "$SCRIPT_DIR/wall.jpg" "$HOME/.wallpapers/"

# Copy fish config
echo "Copy fish config..."
sudo cp -rf -v "$SCRIPT_DIR/cachyos-fish-config" /usr/share/

# Copy scripts
echo "Copy scripts..."
rm -rf "$HOME/.scripts"
mkdir -p "$HOME/.scripts/"
cp -rf -v "$SCRIPT_DIR/scripts/"* "$HOME/.scripts/"

# Copy dotfiles
echo "Copy dotfiles..."
mkdir -p "$HOME/.config/"
rm -rf \
    "$HOME/.config/bspwm" \
    "$HOME/.config/dunst" \
    "$HOME/.config/kitty" \
    "$HOME/.config/picom" \
    "$HOME/.config/polybar" \
    "$HOME/.config/rofi" \
    "$HOME/.config/sxhkd" \
    "$HOME/.config/fastfetch" \
    "$HOME/.config/yazi" \
    "$HOME/.config/btop"

cp -rf -v \
    "$SCRIPT_DIR/bspwm" \
    "$SCRIPT_DIR/dunst" \
    "$SCRIPT_DIR/kitty" \
    "$SCRIPT_DIR/picom" \
    "$SCRIPT_DIR/polybar" \
    "$SCRIPT_DIR/rofi" \
    "$SCRIPT_DIR/sxhkd" \
    "$SCRIPT_DIR/fastfetch" \
    "$SCRIPT_DIR/yazi" \
    "$SCRIPT_DIR/btop" \
    "$HOME/.config/"

# Set permissions
echo "Set +x permissions..."
chmod -v +x "$HOME/.config/bspwm/bspwmrc"
chmod -v +x "$HOME/.config/sxhkd/sxhkdrc"
chmod -v +x "$HOME/.scripts/"*.sh

# Enable ly & show status
echo "Enable ly and check status..."
sudo systemctl enable --now ly@tty2.service && sudo systemctl status ly@tty2.service --no-pager
# Allow wakeup toggle without password for suspend
echo "Configure wakeup permissions..."
echo "$USER ALL=(ALL) NOPASSWD: /usr/bin/tee /proc/acpi/wakeup" | sudo tee /etc/sudoers.d/wakeup >/dev/null
sudo chmod 440 /etc/sudoers.d/wakeup

echo "✓ All set!"

if pgrep -x bspwm >/dev/null 2>&1; then
    bspc wm -r
    dunstify -u normal -a "Install Script" "✓ All set!"
else
    echo "-> Run 'sudo reboot' to start your desktop environment."
fi

