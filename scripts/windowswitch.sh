#!/usr/bin/env bash

pgrep -x rofi >/dev/null && exit 0

rofi -modes "window" \
    -show window \
    -display-window "  " \
    -window-format "{w}  {c}  {t}" \
    -theme-str '
        configuration {
            location: 0;
            show-icons: true;
        }
        window { width: 650px; padding: 12px; }
        mainbox { children: [ inputbar, listview ]; }
        listview { lines: 10; spacing: 4px; }
        element { padding: 8px 12px; }
    ' >/dev/null 2>&1
