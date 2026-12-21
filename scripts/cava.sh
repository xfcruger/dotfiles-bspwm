#!/usr/bin/env bash

if pgrep -f "kitty --class cava-viz" >/dev/null 2>&1; then
    pkill -f "kitty --class cava-viz"
else
    kitty --class cava-viz \
          -o background=#2a0c00 \
          -o background_opacity=0.92 \
          -o window_padding_width=12 \
          -o initial_window_width=820 \
          -o initial_window_height=320 \
          -o remember_window_size=no \
          -e cava >/dev/null 2>&1 &
fi
