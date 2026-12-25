#!/usr/bin/env bash

if command -v xrandr >/dev/null 2>&1; then
    OUTPUT=$(xrandr | awk '/ connected/{print $1; exit}')
    [ -n "$OUTPUT" ] && xrandr --output "$OUTPUT" --mode 1920x1080 --rate 144 2>/dev/null &
fi

if command -v nvidia-settings >/dev/null 2>&1; then
    nvidia-settings -a "[gpu:0]/GpuPowerMizerMode=1" -a "[opengl]/SyncToVBlank=0" >/dev/null 2>&1 &
fi

if command -v cpupower >/dev/null 2>&1; then
    sudo -n cpupower frequency-set -g performance >/dev/null 2>&1 &
fi
