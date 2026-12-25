#!/usr/bin/env bash

trap 'exit 0' PIPE TERM INT

case "$1" in
    toggle)
        dunstctl set-paused toggle 2>/dev/null
        ;;
    clear)
        dunstctl close-all 2>/dev/null
        dunstctl history-clear 2>/dev/null
        if [ "$(dunstctl is-paused 2>/dev/null)" = "false" ]; then
            sleep 0.1
            dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "Dunst" "History cleared"
        fi
        ;;
    pop)
        [ "$(dunstctl is-paused 2>/dev/null)" = "true" ] && dunstctl set-paused false 2>/dev/null
        c=$(dunstctl count history 2>/dev/null)
        [[ "$c" =~ ^[0-9]+$ ]] || c=0
        [ "$c" -gt 10 ] && c=10
        for ((i = 0; i < c; i++)); do
            dunstctl history-pop 2>/dev/null
        done
        ;;
    *)
        while read -r pid cmd; do
            if [[ "$cmd" =~ (^|[[:space:]/])dunst\.sh[[:space:]]*$ ]] && [ "$pid" != "$$" ] && [ "$pid" != "$PPID" ]; then
                kill "$pid" 2>/dev/null
            fi
        done < <(pgrep -af "dunst\.sh" 2>/dev/null)

        last=""
        while true; do
            paused=$(dunstctl is-paused 2>/dev/null)
            if [ -z "$paused" ]; then
                cur="%{F#ffffff}%{F-}"
            elif [ "$paused" = "true" ]; then
                cur="%{F#414141}%{F-}"
            else
                c=$(dunstctl count history 2>/dev/null)
                [[ "$c" =~ ^[0-9]+$ ]] || c=0
                if [ "$c" -gt 0 ]; then
                    cur="%{F#ffffff} $c%{F-}"
                else
                    cur="%{F#ffffff}%{F-}"
                fi
            fi

            if [ "$cur" != "$last" ]; then
                echo "$cur" || exit 0
                last="$cur"
            fi
            sleep 0.25
        done
        ;;
esac
