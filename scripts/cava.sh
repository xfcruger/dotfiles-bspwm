#!/usr/bin/env bash

if pgrep -f "kitty --class cava-viz" >/dev/null 2>&1; then
    pkill -f "kitty --class cava-viz"
else
    kitty --class cava-viz \
          -o background=#2a0c00 \
          -o background_opacity=0.85 \
          -o window_padding_width=4 \
          -e cava >/dev/null 2>&1 &
fi
