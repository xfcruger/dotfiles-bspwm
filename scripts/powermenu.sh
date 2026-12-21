#!/usr/bin/env bash

pgrep -x rofi >/dev/null && exit 0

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
    "$lock")     bash ~/.scripts/lock.sh ;;
    "$shutdown") systemctl poweroff ;;
    "$reboot")   systemctl reboot ;;
    "$suspend")
        for dev in GPP0 GPP8 GP12 GP13 XHC0 GPP2 PTXH; do
            grep -qE "^${dev}[[:space:]].*enabled" /proc/acpi/wakeup && echo "$dev" | sudo tee /proc/acpi/wakeup >/dev/null
        done
        bash ~/.scripts/lock.sh &
        sleep 1
        systemctl suspend
        ;;
    "$logout")   pkill -x clipmenud 2>/dev/null; bspc quit ;;
esac
