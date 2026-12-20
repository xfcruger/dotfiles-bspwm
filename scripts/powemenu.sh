#!/usr/bin/env bash

shutdown="  Shutdown"
reboot="  Reboot"
suspend="  Suspend"
logout="  Logout"

chosen=$(printf "%s\n%s\n%s\n%s\n" "$shutdown" "$reboot" "$suspend" "$logout" | \
    rofi -dmenu \
         -p "Power" \
         -theme-str '
            configuration { location: 0; }
            window { width: 260px; padding: 12px; }
            mainbox { children: [ listview ]; }
            listview { lines: 4; spacing: 6px; }
            element { padding: 10px 14px; }
         ')

case "$chosen" in
    "$shutdown") systemctl poweroff ;;
    "$reboot")   systemctl reboot ;;
    "$suspend")  systemctl suspend ;;
    "$logout")   bspc quit ;;
esac
