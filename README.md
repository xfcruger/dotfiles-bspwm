# Bspwm Dotfiles

## Installation

To install these dotfiles and required packages, run the following commands in your terminal:

```bash
git clone https://github.com/xfcruger/dotfiles-bspwm.git
cd dotfiles-bspwm
chmod +x install.sh
./install.sh
```

> **Note:** Intended for [CachyOS](https://cachyos.org) or other Arch-based distributions.

---

# Usage

## Fastfetch
To launch Fastfetch with the custom configuration, run:
```bash
fastfetch --config ~/.config/fastfetch/fastfetch.jsonc
```

## Polybar & Custom Menus
- **Left-click on `/` (`filesystem`)** — Open custom Rofi file manager (`filemanager.sh`)
- **Middle-click on `VOL` (`pulseaudio`)** — Toggle centered floating `cava` audio visualizer (`cava.sh`)
- **Right-click on `VOL` (`pulseaudio`)** — Open `pavucontrol`
- **Left-click on `CPU` / `RAM`** — Open top CPU/RAM processes menu in Rofi (`cpumenu.sh` / `rammenu.sh`)
- **Right-click on `CPU` / `RAM`** — Open `btop`

---

# Keybinds

## Applications
- `Super + Return` — Open Kitty (terminal)
- `Super + D` — Open Rofi (application launcher)
- `Super + B` — Open Firefox (browser)
- `Super + E` — Open custom Rofi File Manager (`filemanager.sh`)
- `Super + Escape` — Open Btop (system monitor)

## Window Management
- `Alt + Tab` — Open Rofi Window Switcher (`windowswitch.sh`)
- `Super + Q` — Close focused window
- `Super + {T, F, S}` — Change window state (`Tiled`, `Fullscreen`, or `Floating`)
- `Super + Shift + T` — Change window state to `Pseudo Tiled`
- `Super + M` — Toggle `Monocle` layout

## Focus, Navigation & Resize
- `Super + {Left, Down, Up, Right}` — Move focus to the neighboring window
- `Super + Shift + {Left, Down, Up, Right}` — Swap focused window with the neighboring window
- `Super + Ctrl + {Left, Down, Up, Right}` — Resize focused window
- `Super + {1-9, 0}` — Switch to workspace (1–10)
- `Super + Shift + {1-9, 0}` — Send focused window to workspace (1–10)

## System, Menus & Media
- `Super + R` — Reload `bspwm`, `sxhkd`, and `dunst`
- `Super + L` — Lock screen (`i3lock-color`)
- `Super + X` — Open Power Menu (`Lock`, `Shutdown`, `Reboot`, `Suspend`, `Logout`)
- `Super + Shift + Q` — Quit the `bspwm` session
- `Super + Shift + C` — Open Top CPU processes menu (kill on Enter)
- `Super + Shift + R` — Open Top RAM processes menu (kill on Enter)
- `XF86AudioRaiseVolume` — Increase volume by 5%
- `XF86AudioLowerVolume` — Decrease volume by 5%
- `XF86AudioMute` — Mute/unmute default audio device

## Clipboard, Notifications & Screenshots
- `Super + V` — Open clipboard history (`clipmenu`)
- `Super + Shift + V` — Clear clipboard history
- `Super + N` — Pop last notification from history (`dunst`)
- `Super + Shift + N` — Close all notifications and clear history
- `Print` / `Super + Shift + D` — Capture full screen and copy to clipboard
- `Shift + Print` / `Super + Shift + S` — Select an area or window to capture and copy to clipboard

---

# Packages List

## Installed via `pacman`:
- **bspwm** — X11 window manager
- **sxhkd** — Simple X hotkey daemon
- **rofi** — Application launcher, custom file manager, and system menus
- **polybar** — Customizable status bar
- **dunst** — Notification daemon
- **kitty** — Fast, GPU-accelerated terminal emulator
- **fish** — User-friendly command line shell
- **cava** & **iniparser** — Console-based audio visualizer
- **btop** — Resource monitor
- **firefox** — Web browser
- **ttf-jetbrains-mono-nerd** — Patched Nerd Font with icons
- **maim** & **slop** — Command-line screenshot and region selection utilities
- **feh** — Lightweight image viewer and wallpaper setter
- **clipmenu** & **xclip** — Clipboard manager and X11 clipboard utility
- **fastfetch** — System information tool
- **pavucontrol** & **libnotify** — Audio volume control and desktop notification library
- **libarchive** & **file** — Archive handling (`bsdtar`) and MIME type detection for the Rofi file manager
- **xorg-server**, **xorg-xinit**, **xorg-xrandr**, **xorg-xset**, **xorg-xsetroot** — Xorg display server and utilities
- **base-devel** & **git** — Basic tools for building Arch Linux packages
- **ly** — Lightweight TUI display manager

## Installed via `git`:
- **paru** — Feature-packed AUR helper and pacman wrapper

## Installed via `paru`:
- **picom-ftlabs-git** — Picom fork with window animations
- **i3lock-color** — Modern screen locker with custom colors and blur
- **udevil** — Removable media automounter (`devmon`)

---

# Wallpaper Preview
![Wallpaper](wall.jpg)
