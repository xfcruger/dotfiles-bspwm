#!/bin/bash
set -euo pipefail
SECONDS=0

C_RST='\033[0m'
C_INFO='\033[1;34m'
C_OK='\033[1;32m'
C_WARN='\033[1;33m'
C_ERR='\033[1;31m'

info() { printf "${C_INFO}[INFO]${C_RST} %s\n" "$1"; }
ok()   { printf "${C_OK}[OK]${C_RST}   %s\n" "$1"; }
warn() { printf "${C_WARN}[WARN]${C_RST} %s\n" "$1"; }
err()  { printf "${C_ERR}[ERR]${C_RST}  %s\n" "$1" >&2; }

if [ "$EUID" -eq 0 ]; then
    err "Run without sudo: ./install.sh"
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

case "$SCRIPT_DIR" in
    "$HOME/.config"*|"$HOME/.scripts"*|"$HOME/.wallpapers"*)
        err "Do not clone or run install.sh inside ~/.config, ~/.scripts, or ~/.wallpapers!"
        err "Clone into ~/dotfiles-bspwm instead."
        exit 1
        ;;
esac

info "Checking free disk space..."
AVAIL_MB=$(df -Pm / | awk 'NR==2 {print $4}')
if [ "$AVAIL_MB" -lt 3000 ]; then
    warn "Low disk space on /: ${AVAIL_MB} MB available (recommended >= 3000 MB)"
else
    ok "Free disk space: ${AVAIL_MB} MB"
fi

info "Checking internet connection..."
CHECK_HOST="archlinux.org"
if ! ping -c 1 -W 2 "$CHECK_HOST" >/dev/null 2>&1 && ! ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1; then
    err "No internet connection. Connect to network and try again."
    exit 1
fi
ok "Internet connection is active"

sudo -v
while true; do sudo -n true || exit 0; sleep 60; kill -0 "$$" || exit 0; done 2>/dev/null &
SUDO_PID=$!
trap 'kill "$SUDO_PID" 2>/dev/null || true' EXIT

if [ -f /var/lib/pacman/db.lck ]; then
    if pgrep -x pacman >/dev/null 2>&1; then
        err "pacman is currently running. Wait for it to finish and try again."
        exit 1
    else
        warn "Found stale /var/lib/pacman/db.lck without running pacman, removing..."
        sudo rm -f /var/lib/pacman/db.lck
        ok "Stale db.lck removed"
    fi
fi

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
    "fontconfig"
    "ttf-jetbrains-mono-nerd"
    "maim"
    "slop"
    "feh"
    "xclip"
    "fastfetch"
    "pavucontrol"
    "libarchive"
    "file"
    "pacman-contrib"
    "xdg-user-dirs"
    "picom"
    "cpupower"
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
    "i3lock-color"
    "udevil"
)

# Optimize pacman (Color & ParallelDownloads = 10)
info "Optimizing pacman..."
sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
sudo sed -i 's/^#ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf

# Pacman Update & Batch Install
info "Updating system and installing pacman packages..."
sudo pacman -Syu --noconfirm --noprogressbar --disable-download-timeout
if sudo pacman -S --noconfirm --noprogressbar --needed --disable-download-timeout "${PACKAGESPACMAN[@]}"; then
    ok "Pacman packages installed"
else
    warn "Some pacman packages failed to install, continuing..."
fi

# Paru Install (auto-fallback from pacman repo to AUR)
if command -v paru >/dev/null 2>&1; then
    ok "paru is already installed"
else
    info "Installing paru..."
    if sudo pacman -S --noconfirm --noprogressbar --needed --disable-download-timeout paru 2>/dev/null; then
        ok "paru installed from repository"
    else
        info "Building paru from AUR..."
        AUR_HOST="aur.archlinux.org"
        rm -rf /tmp/paru-build
        if git clone "https://${AUR_HOST}/paru.git" /tmp/paru-build && (cd /tmp/paru-build && makepkg -si --noconfirm); then
            rm -rf /tmp/paru-build
            ok "paru built and installed"
        else
            rm -rf /tmp/paru-build
            err "Failed to install paru"
            exit 1
        fi
    fi
fi

# Paru Batch Install
info "Installing AUR packages..."
if paru -S --noconfirm --skipreview --needed "${PACKAGESPARU[@]}"; then
    ok "AUR packages installed"
else
    warn "Some AUR packages failed to install, continuing..."
fi

# Rebuild font cache
if command -v fc-cache >/dev/null 2>&1; then
    info "Rebuilding font cache..."
    fc-cache -f
    ok "Font cache rebuilt"
fi

# Ensure user directories exist
if command -v xdg-user-dirs-update >/dev/null 2>&1; then
    xdg-user-dirs-update
    ok "User directories updated"
fi

# Copy wallpaper
if [ -f "$SCRIPT_DIR/wall.jpg" ]; then
    info "Copying wallpaper..."
    rm -rf "$HOME/.wallpapers"
    mkdir -p "$HOME/.wallpapers/"
    cp -f "$SCRIPT_DIR/wall.jpg" "$HOME/.wallpapers/"
    ok "Wallpaper copied"
else
    warn "wall.jpg not found, skipping"
fi

# Copy .xprofile
if [ -f "$SCRIPT_DIR/.xprofile" ]; then
    info "Copying .xprofile..."
    cp -f "$SCRIPT_DIR/.xprofile" "$HOME/"
    ok ".xprofile copied"
fi

# Copy fish config
if [ -d "$SCRIPT_DIR/usr/share/cachyos-fish-config" ]; then
    info "Copying fish config..."
    sudo rm -rf /usr/share/cachyos-fish-config
    sudo cp -rf "$SCRIPT_DIR/usr/share/cachyos-fish-config" /usr/share/
    ok "Fish config installed"
fi

# Copy scripts
if [ -d "$SCRIPT_DIR/.scripts" ]; then
    info "Copying scripts..."
    rm -rf "$HOME/.scripts"
    mkdir -p "$HOME/.scripts/"
    cp -rf "$SCRIPT_DIR/.scripts/." "$HOME/.scripts/"
    ok "Scripts copied"
fi

# Copy dotfiles
info "Copying dotfiles..."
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
        cp -rf "$SCRIPT_DIR/.config/$dir" "$HOME/.config/"
    else
        warn "Directory .config/$dir not found, skipping"
    fi
done
ok "Dotfiles copied"

# Enable dark theme for GTK-3 dialogs
mkdir -p "$HOME/.config/gtk-3.0"
printf "[Settings]\ngtk-application-prefer-dark-theme=1\n" > "$HOME/.config/gtk-3.0/settings.ini"
ok "GTK-3 dark theme enabled"

# Set permissions
info "Setting executable permissions..."
[ -f "$HOME/.config/bspwm/bspwmrc" ] && chmod +x "$HOME/.config/bspwm/bspwmrc"
[ -d "$HOME/.scripts" ] && find "$HOME/.scripts" -maxdepth 2 -type f -name "*.sh" -exec chmod +x {} +
ok "Permissions set"

# Allow wakeup & cpupower without password
info "Configuring sudoers permissions..."
echo "$USER ALL=(ALL) NOPASSWD: /usr/bin/tee /proc/acpi/wakeup" | sudo tee /etc/sudoers.d/wakeup >/dev/null
sudo chmod 440 /etc/sudoers.d/wakeup
echo "$USER ALL=(ALL) NOPASSWD: /usr/bin/cpupower" | sudo tee /etc/sudoers.d/cpupower >/dev/null
sudo chmod 440 /etc/sudoers.d/cpupower
ok "Sudoers rules configured"

# Limit journald logs & enable automatic paccache cleanup
info "Configuring journald limit and paccache timer..."
sudo mkdir -p /etc/systemd/journald.conf.d
printf "[Journal]\nSystemMaxUse=100M\n" | sudo tee /etc/systemd/journald.conf.d/size.conf >/dev/null
sudo systemctl enable --now paccache.timer 2>/dev/null || true
ok "System cleanup configured"

# Configure X11 IgnoreABI & Performance for NVIDIA
if command -v nvidia-smi >/dev/null 2>&1 || grep -qi "nvidia" /proc/bus/pci/devices 2>/dev/null || lspci 2>/dev/null | grep -qi "nvidia"; then
    info "Configuring X11 for NVIDIA..."
    sudo mkdir -p /etc/X11/xorg.conf.d
    sudo rm -f /etc/X11/xorg.conf.d/10-nvidia-ignoreabi.conf
    cat << 'EOF' | sudo tee /etc/X11/xorg.conf.d/20-nvidia.conf >/dev/null
Section "ServerFlags"
    Option "IgnoreABI" "true"
EndSection

Section "Device"
    Identifier     "NVIDIA Card"
    Driver         "nvidia"
    VendorName     "NVIDIA Corporation"
    Option         "NoLogo" "true"
    Option         "TripleBuffer" "false"
    Option         "Coolbits" "28"
    Option         "RegistryDwords" "PowerMizerEnable=0x1; PerfLevelSrc=0x2222; PowerMizerDefault=0x1; PowerMizerDefaultAC=0x1"
    Option         "GLShaderDiskCache" "true"
    Option         "DamageEvents" "true"
EndSection

Section "Screen"
    Identifier     "Screen0"
    Device         "NVIDIA Card"
    DefaultDepth    24
    Option         "AllowIndirectGLXProtocol" "off"
    Option         "metamodes" "nvidia-auto-select +0+0 {ForceCompositionPipeline=On}"
    SubSection     "Display"
        Depth       24
    EndSubSection
EndSection
EOF
    sudo chmod 644 /etc/X11/xorg.conf.d/20-nvidia.conf
    ok "NVIDIA X11 config installed (20-nvidia.conf)"
fi

# Set default shell to fish
if command -v fish >/dev/null 2>&1 && [[ "$SHELL" != *"fish" ]]; then
    info "Setting fish as default shell..."
    if sudo chsh -s /usr/bin/fish "$USER"; then
        ok "Default shell changed to fish"
    else
        warn "Could not change default shell to fish"
    fi
fi

# Enable ly without tty2 conflict
info "Enabling ly display manager..."
sudo systemctl disable getty@tty2.service 2>/dev/null || true
if sudo systemctl enable ly@tty2.service 2>/dev/null; then
    ok "ly@tty2.service enabled"
else
    warn "Could not enable ly@tty2.service"
fi

ELAPSED=$SECONDS
ok "All set! (done in $((ELAPSED / 60))m $((ELAPSED % 60))s)"

if pgrep -x bspwm >/dev/null 2>&1; then
    bspc wm -r >/dev/null 2>&1 &
    sleep 0.5
    dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Install Script" "✓ All set! ($((ELAPSED / 60))m $((ELAPSED % 60))s)" 2>/dev/null || true
else
    info "Run 'sudo reboot' to start your desktop environment."
fi
