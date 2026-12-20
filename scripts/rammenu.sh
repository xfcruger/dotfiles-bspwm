#!/usr/bin/env bash

processes=$(ps -eo pid,pmem,rss,comm --sort=-rss | head -n 11 | tail -n 10 | awk '{printf "%-7s %5s%%  %6.0f MB  %s\n", $1, $2, $3/1024, $4}')

chosen=$(echo "$processes" | rofi -dmenu \
    -p " Top RAM (Enter = Kill)" \
    -theme-str '
        configuration { location: 0; }
        window { width: 480px; padding: 12px; }
        mainbox { children: [ inputbar, listview ]; }
        listview { lines: 10; spacing: 4px; }
        element { padding: 8px 12px; }
    ')

if [ -n "$chosen" ]; then
    pid=$(echo "$chosen" | awk '{print $1}')
    name=$(echo "$chosen" | awk '{print $4}')
    kill -9 "$pid" && dunstify -a "System" "Killed $name (PID: $pid)"
fi
