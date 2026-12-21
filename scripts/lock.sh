#!/usr/bin/env bash

pgrep -x i3lock >/dev/null && exit 0

BG="2a0c00cc"
RING="ab1c0aff"
ACCENT="f44d0fff"
TEXT="f7d6c8ff"
WRONG="ff2a1aff"
CLEAR="00000000"

was_paused=$(dunstctl is-paused 2>/dev/null)
[ "$was_paused" = "false" ] && dunstctl set-paused true 2>/dev/null

cleanup() {
    [ "$was_paused" = "false" ] && dunstctl set-paused false 2>/dev/null
}
trap cleanup EXIT INT TERM

i3lock \
  --nofork \
  --blur 6 \
  --clock \
  --force-clock \
  --indicator \
  --radius=130 \
  --ring-width=8 \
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
  --date-color="$TEXT" \
  --verif-color="$TEXT" \
  --wrong-color="$WRONG" \
  --verif-text="Checking..." \
  --wrong-text="Wrong password!" \
  --noinput-text="Empty" \
  --keylayout 1 \
  --layout-color="$TEXT"
