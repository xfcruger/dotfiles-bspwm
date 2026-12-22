#!/usr/bin/env bash

pgrep -x maim >/dev/null && exit 0

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/screenshot_$(date +%Y-%m-%d_%H-%M-%S_%3N).png"

case "${1:-full}" in
    full)
        if maim -u "$FILE" 2>/dev/null; then
            xclip -selection clipboard -t image/png -i "$FILE" >/dev/null 2>&1 &
            dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Screenshot" -i "$FILE" "Fullscreen saved & copied" "$(basename "$FILE")"
        else
            rm -f "$FILE"
        fi
        ;;
    area)
        pgrep -x slop >/dev/null && exit 0
        if maim -u -s "$FILE" 2>/dev/null; then
            xclip -selection clipboard -t image/png -i "$FILE" >/dev/null 2>&1 &
            dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Screenshot" -i "$FILE" "Area saved & copied" "$(basename "$FILE")"
        else
            rm -f "$FILE"
        fi
        ;;
esac
