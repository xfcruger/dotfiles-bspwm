# Bspwm Dotfiles

## Installation

To install these dotfiles and required packages, run the following commands in your terminal:

```bash
git clone https://github.com/xfcruger/bspwm-dotfiles.git
cd bspwm-dotfiles
chmod +x install.sh
./install.sh
```

> **Note:** Intended for [CachyOS](https://cachyos.org) or other Arch-based distributions.
> 
> Special thanks to **@litebiter** for support.

---

# Usage

## Fastfetch
To launch Fastfetch with the custom configuration, run:
```bash
fastfetch --config ~/.config/fastfetch/fastfetch.jsonc
```

---

# Keybinds

## Applications
- `Super + Return` — Open Kitty (terminal)
- `Super + D` — Open Rofi (application launcher)
- `Super + T` — Open Thunar (file manager)
- `Super + H` — Open Helium (browser)

## Window Management
- `Super + Q` — Close focused window
- `Super + {T, F, S}` — Change window state (`Tiled`, `Fullscreen`, or `Floating`)

## Focus & Navigation
- `Super + {Left, Down, Up, Right}` — Move focus to the neighboring window
- `Super + Shift + {Left, Down, Up, Right}` — Swap focused window with the neighboring window
- `Super + {1-9, 0}` — Switch to workspace (1–10)
- `Super + Shift + {1-9, 0}` — Send focused window to workspace (1–10)

## System & Media
- `Super + R` — Reload `bspwm` configuration and restart `sxhkd`
- `Super + P` — Quit the `bspwm` session
- `XF86AudioRaiseVolume` or `Fn + F3` — Increase volume by 10%
- `XF86AudioLowerVolume` or `Fn + F2` — Decrease volume by 10%
- `XF86AudioMute` or `Fn + F4` — Mute/unmute default audio device

## Screenshots
- `Super + Shift + D` — Capture full screen and copy to clipboard
- `Super + Shift + S` — Select an area or window to capture and copy to clipboard

---

# Packages List

## Installed via `pacman`:
- **bspwm** — X11 window manager
- **sxhkd** — Simple X hotkey daemon
- **rofi** — Application launcher
- **udiskie** — Automounter for removable media
- **udisks2** — Disk management service
- **polybar** — Customizable status bar
- **dunst** — Notification daemon
- **kitty** — Fast, GPU-accelerated terminal emulator
- **maim** — Command-line screenshot utility
- **feh** — Lightweight image viewer and wallpaper setter
- **xclip** — Command-line clipboard utility
- **fastfetch** — System information tool
- **xorg-xsetroot** — Utility to customize the X11 root window and cursor
- **xorg-xrandr** — Utility to manage screen resolutions and refresh rates
- **xorg-xinit** — Tool to manually start the Xorg display server
- **xorg-server** — Xorg display server
- **base-devel** — Basic tools for building Arch Linux packages
- **ly** — Lightweight TUI display manager

## Installed via `git`:
- **paru** — Feature-packed AUR helper and pacman wrapper

## Installed via `paru`:
- **picom-ftlabs-git** — Picom fork with window animations

---

# Wallpaper Preview
![Wallpaper](wall.jpg)
