#!/bin/bash
set -euo pipefail

if [ "$EUID" -eq 0 ]; then
    echo "Run without sudo: ./install.sh"
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

sudo -v
while true; do sudo -n true || exit 0; sleep 60; kill -0 "$$" || exit 0; done 2>/dev/null &
SUDO_PID=$!
trap 'kill "$SUDO_PID" 2>/dev/null || true' EXIT

PACKAGESPACMAN=(
    "bspwm"
    "sxhkd"
    "rofi"
    "btop"
    "libnotify"
    "polybar"
    "dunst"
    "kitty"
    "fish"
    "ttf-jetbrains-mono-nerd"
    "maim"
    "slop"
    "feh"
    "xclip"
    "fastfetch"
    "pavucontrol"
    "libarchive"
    "file"
    "xorg-xset"
    "xorg-xsetroot"
    "xorg-xrandr"
    "xorg-xinit"
    "xorg-server"
    "base-devel"
    "git"
    "ly"
)

PACKAGESPARU=(
    "picom-ftlabs-git"
    "i3lock-color"
    "udevil"
)

# Pacman Update
echo "Update pacman..."
sudo pacman -Syu --noconfirm --noprogressbar --disable-download-timeout

# Pacman Install
echo "Installing utilities..."
for package in "${PACKAGESPACMAN[@]}"; do
    echo "Installing $package..."
    if sudo pacman -S --noconfirm --noprogressbar --needed --disable-download-timeout "$package"; then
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
    echo "p = pacman | g = git"
    read -r -p "Continue? (p/g): " ans

    if [[ "$ans" == "g" ]]; then
        echo "Installing paru from git..."
        rm -rf /tmp/paru-build
        git clone https://aur.archlinux.org/paru.git /tmp/paru-build
        (cd /tmp/paru-build && makepkg -si --noconfirm)
        rm -rf /tmp/paru-build
    elif [[ "$ans" == "p" ]]; then
        echo "Installing paru from pacman..."
        sudo pacman -S --noconfirm --noprogressbar --needed --disable-download-timeout paru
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
if [ -f "$SCRIPT_DIR/wall.jpg" ]; then
    echo "Copy wallpaper..."
    rm -rf "$HOME/.wallpapers"
    mkdir -p "$HOME/.wallpapers/"
    cp -f -v "$SCRIPT_DIR/wall.jpg" "$HOME/.wallpapers/"
fi

# Copy fish config
if [ -d "$SCRIPT_DIR/usr/share/cachyos-fish-config" ]; then
    echo "Copy fish config..."
    sudo rm -rf /usr/share/cachyos-fish-config
    sudo cp -rf -v "$SCRIPT_DIR/usr/share/cachyos-fish-config" /usr/share/
fi

# Copy scripts
if [ -d "$SCRIPT_DIR/.scripts" ]; then
    echo "Copy scripts..."
    rm -rf "$HOME/.scripts"
    mkdir -p "$HOME/.scripts/"
    cp -rf -v "$SCRIPT_DIR/.scripts/." "$HOME/.scripts/"
fi

# Copy dotfiles
echo "Copy dotfiles..."
mkdir -p "$HOME/.config/"
CONFIG_DIRS=(
    "bspwm"
    "dunst"
    "kitty"
    "picom"
    "polybar"
    "rofi"
    "sxhkd"
    "fastfetch"
)

for dir in "${CONFIG_DIRS[@]}"; do
    if [ -d "$SCRIPT_DIR/.config/$dir" ]; then
        rm -rf "$HOME/.config/$dir"
        cp -rf -v "$SCRIPT_DIR/.config/$dir" "$HOME/.config/"
    fi
done

# Set permissions
echo "Set +x permissions..."
[ -f "$HOME/.config/bspwm/bspwmrc" ] && chmod -v +x "$HOME/.config/bspwm/bspwmrc"
[ -d "$HOME/.scripts" ] && find "$HOME/.scripts" -maxdepth 2 -type f -name "*.sh" -exec chmod -v +x {} +

# Allow wakeup toggle without password for suspend
echo "Configure wakeup permissions..."
echo "$USER ALL=(ALL) NOPASSWD: /usr/bin/tee /proc/acpi/wakeup" | sudo tee /etc/sudoers.d/wakeup >/dev/null
sudo chmod 440 /etc/sudoers.d/wakeup

# Configure X11 IgnoreABI for NVIDIA (needed for xorg-server 26.1+)
if command -v nvidia-smi >/dev/null 2>&1 || grep -qi "nvidia" /proc/bus/pci/devices 2>/dev/null || lspci 2>/dev/null | grep -qi "nvidia"; then
    echo "Configure X11 IgnoreABI for NVIDIA..."
    sudo mkdir -p /etc/X11/xorg.conf.d
    cat << 'EOF' | sudo tee /etc/X11/xorg.conf.d/10-nvidia-ignoreabi.conf >/dev/null
Section "ServerFlags"
    Option "IgnoreABI" "true"
EndSection
EOF
    sudo chmod 644 /etc/X11/xorg.conf.d/10-nvidia-ignoreabi.conf
fi

# Set default shell to fish
if command -v fish >/dev/null 2>&1 && [[ "$SHELL" != *"fish" ]]; then
    echo "Set fish as default shell..."
    sudo chsh -s /usr/bin/fish "$USER" || true
fi

# Enable ly without tty2 conflict
echo "Enable ly..."
sudo systemctl disable getty@tty2.service 2>/dev/null || true
sudo systemctl enable ly@tty2.service || true

echo "✓ All set!"

if pgrep -x bspwm >/dev/null 2>&1; then
    bspc wm -r >/dev/null 2>&1 &
    sleep 0.5
    dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Install Script" "✓ All set!" 2>/dev/null || true
else
    echo "-> Run 'sudo reboot' to start your desktop environment."
fi
