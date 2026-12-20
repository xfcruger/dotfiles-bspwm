#!/usr/bin/env bash

BG="2a0c00cc"        
RING="ab1c0aff"      
ACCENT="f44d0fff"    
TEXT="f7d6c8ff"      
WRONG="ff2a1aff"     
CLEAR="00000000"     

dunstctl set-paused true

i3lock \
  --blur 7 \
  --clock \
  --indicator \
  --time-str="%H:%M:%S" \
  --date-str="%Y-%m-%d" \
  --time-font="JetBrainsMono Nerd Font" \
  --date-font="JetBrainsMono Nerd Font" \
  --layout-font="JetBrainsMono Nerd Font" \
  --verif-font="JetBrainsMono Nerd Font" \
  --wrong-font="JetBrainsMono Nerd Font" \
  --time-size=42 \
  --date-size=16 \
  --radius=110 \
  --ring-width=6 \
  --inside-color=$BG \
  --ring-color=$RING \
  --line-color=$CLEAR \
  --separator-color=$RING \
  --keyhl-color=$ACCENT \
  --bshl-color=$WRONG \
  --insidever-color=$BG \
  --ringver-color=$ACCENT \
  --insidewrong-color=$BG \
  --ringwrong-color=$WRONG \
  --time-color=$ACCENT \
  --date-color=$TEXT \
  --verif-color=$TEXT \
  --wrong-color=$WRONG \
  --verif-text="Проверка..." \
  --wrong-text="Неверный пароль!" \
  --noinput-text="Пусто" \
  --keylayout 1 \
  --layout-color=$TEXT

dunstctl set-paused false
