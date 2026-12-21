#!/usr/bin/env bash
pkill -x polybar 2>/dev/null
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.05; done
polybar -c "$HOME/.config/polybar/config.ini" bar >/dev/null 2>&1 &
disown
