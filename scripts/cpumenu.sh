#!/usr/bin/env bash

pgrep -x rofi >/dev/null && exit 0

processes=$(ps -eo pid,pcpu,comm --sort=-pcpu | tail -n +2 | grep -vE "[[:space:]](ps|rofi|cpumenu\.sh)$" | head -n 10 | awk '{
    pid=$1; cpu=$2;
    $1=""; $2="";
    sub(/^[[:space:]]+/, "");
    printf "%-7s %5s%%  %s\n", pid, cpu, $0
}')

chosen=$(printf "%s\n" "$processes" | rofi -dmenu \
    -p " Top CPU (Enter = Kill)" \
    -theme-str '
        configuration { location: 0; }
        window { width: 440px; padding: 12px; }
        mainbox { children: [ inputbar, listview ]; }
        listview { lines: 10; spacing: 4px; }
        element { padding: 8px 12px; }
    ')

if [ -n "$chosen" ]; then
    pid=$(awk '{print $1}' <<< "$chosen")
    name=$(awk '{$1=""; $2=""; sub(/^[[:space:]]+/, ""); print $0}' <<< "$chosen")

    if [[ "$pid" =~ ^[0-9]+$ ]]; then
        if kill -9 "$pid" 2>/dev/null; then
            dunstify -t 2500 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "System" "Killed $name (PID: $pid)"
        else
            dunstify -u critical -t 3000 -h string:x-dunst-stack-tag:system-notify -h int:transient:1 -a "System" "Failed to kill $name (PID: $pid)"
        fi
    fi
fi
