#!/usr/bin/env bash

pgrep -x i3lock >/dev/null && exit 0

BG="020202cc"
RING="414141ff"
ACCENT="ffffffff"
TEXT="fefefeff"
MUTED="8a8a8aff"
WRONG="cf6679ff"
CLEAR="00000000"

was_paused=$(dunstctl is-paused 2>/dev/null)
[ "$was_paused" = "false" ] && dunstctl set-paused true 2>/dev/null

was_playing=0
if command -v playerctl >/dev/null 2>&1 && [ "$(playerctl status 2>/dev/null)" = "Playing" ]; then
    playerctl pause 2>/dev/null
    was_playing=1
fi

prev_group=""
if command -v xkblayout-state >/dev/null 2>&1; then
    prev_group=$(xkblayout-state print "%c" 2>/dev/null)
    xkblayout-state set 0 2>/dev/null
fi

cleanup() {
    [ -n "$prev_group" ] && command -v xkblayout-state >/dev/null 2>&1 && xkblayout-state set "$prev_group" 2>/dev/null
    [ "$was_playing" -eq 1 ] && command -v playerctl >/dev/null 2>&1 && playerctl play 2>/dev/null
    [ "$was_paused" = "false" ] && dunstctl set-paused false 2>/dev/null
}
trap cleanup EXIT INT TERM

i3lock \
  --nofork \
  --blur 8 \
  --clock \
  --force-clock \
  --indicator \
  --radius=130 \
  --ring-width=6 \
  --time-str="%H:%M:%S" \
  --date-str="%Y-%m-%d" \
  --time-font="JetBrainsMono Nerd Font" \
  --date-font="JetBrainsMono Nerd Font" \
  --layout-font="JetBrainsMono Nerd Font" \
  --verif-font="JetBrainsMono Nerd Font" \
  --wrong-font="JetBrainsMono Nerd Font" \
  --time-size=38 \
  --date-size=15 \
  --verif-size=16 \
  --wrong-size=16 \
  --layout-size=14 \
  --time-pos="ix:iy-22" \
  --date-pos="ix:iy+8" \
  --layout-pos="ix:iy+32" \
  --verif-pos="ix:iy+62" \
  --wrong-pos="ix:iy+62" \
  --inside-color="$BG" \
  --ring-color="$RING" \
  --line-color="$CLEAR" \
  --separator-color="$RING" \
  --keyhl-color="$ACCENT" \
  --bshl-color="$WRONG" \
  --insidever-color="$BG" \
  --ringver-color="$ACCENT" \
  --insidewrong-color="$BG" \
  --ringwrong-color="$WRONG" \
  --time-color="$ACCENT" \
  --date-color="$MUTED" \
  --verif-color="$TEXT" \
  --wrong-color="$WRONG" \
  --verif-text="Checking..." \
  --wrong-text="Wrong password!" \
  --noinput-text="" \
  --keylayout 1 \
  --layout-color="$MUTED"
