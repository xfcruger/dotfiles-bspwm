#!/usr/bin/env bash

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/screenshot_$(date +%Y-%m-%d_%H-%M-%S).png"

case "${1:-}" in
    full)
        if maim "$FILE"; then
            xclip -selection clipboard -t image/png < "$FILE"
            dunstify -a "Screenshot" -i "$FILE" "Fullscreen saved & copied" "$(basename "$FILE")"
        fi
        ;;
    area)
        if maim -o -s "$FILE"; then
            xclip -selection clipboard -t image/png < "$FILE"
            dunstify -a "Screenshot" -i "$FILE" "Area saved & copied" "$(basename "$FILE")"
        else
            rm -f "$FILE"
        fi
        ;;
esac
