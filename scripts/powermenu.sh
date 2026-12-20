#!/usr/bin/env bash

lock="  Lock"
shutdown="  Shutdown"
reboot="  Reboot"
suspend="  Suspend"
logout="  Logout"

chosen=$(printf "%s\n%s\n%s\n%s\n%s\n" "$lock" "$shutdown" "$reboot" "$suspend" "$logout" | \
    rofi -dmenu \
         -p "Power" \
         -theme-str '
            configuration { location: 0; }
            window { width: 260px; padding: 12px; }
            mainbox { children: [ listview ]; }
            listview { lines: 5; spacing: 6px; }
            element { padding: 10px 14px; }
         ')

case "$chosen" in
    "$lock")     bash ~/.config/bspwm/lock.sh ;;
    "$shutdown") systemctl poweroff ;;
    "$reboot")   systemctl reboot ;;
    "$suspend")  bash ~/.config/bspwm/lock.sh & systemctl suspend ;;
    "$logout")   bspc quit ;;
esac
