#!/usr/bin/env bash

processes=$(ps -eo pid,pcpu,comm --sort=-pcpu | head -n 11 | tail -n 10 | awk '{printf "%-7s %5s%%  %s\n", $1, $2, $3}')

chosen=$(echo "$processes" | rofi -dmenu \
    -p " Top CPU (Enter = Kill)" \
    -theme-str '
        configuration { location: 0; }
        window { width: 420px; padding: 12px; }
        mainbox { children: [ inputbar, listview ]; }
        listview { lines: 10; spacing: 4px; }
        element { padding: 8px 12px; }
    ')

if [ -n "$chosen" ]; then
    pid=$(echo "$chosen" | awk '{print $1}')
    name=$(echo "$chosen" | awk '{print $3}')
    kill -9 "$pid" && dunstify -a "System" "Killed $name (PID: $pid)"
fi
