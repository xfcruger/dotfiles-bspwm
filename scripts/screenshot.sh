#!/usr/bin/env bash

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/screenshot_$(date +%Y-%m-%d_%H-%M-%S_%3N).png"

case "${1:-full}" in
    full)
        if maim -u "$FILE"; then
            xclip -selection clipboard -t image/png < "$FILE" >/dev/null 2>&1 &
            dunstify -a "Screenshot" -i "$FILE" "Fullscreen saved & copied" "$(basename "$FILE")"
        else
            rm -f "$FILE"
        fi
        ;;
    area)
        pgrep -x slop >/dev/null && exit 0
        if maim -u -o -s "$FILE"; then
            xclip -selection clipboard -t image/png < "$FILE" >/dev/null 2>&1 &
            dunstify -a "Screenshot" -i "$FILE" "Area saved & copied" "$(basename "$FILE")"
        else
            rm -f "$FILE"
        fi
        ;;
esac
