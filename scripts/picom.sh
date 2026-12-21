#!/usr/bin/env bash
pkill -x picom 2>/dev/null
while pgrep -u "$UID" -x picom >/dev/null; do sleep 0.05; done
picom --config "$HOME/.config/picom/picom.conf" -b
