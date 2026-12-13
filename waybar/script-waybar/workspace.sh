#!/bin/bash
# kalo dipanggil tanpa argumen = buat display, kalo ada argumen = buat pindah
if [ -z "$1" ]; then
  ACTIVE=$(hyprctl activeworkspace -j | jq -r '.id')
  # $2 adalah ID workspace module ini
  exit 0
fi

# Kalo ada argumen = pindah workspace
ID=$1
hyprctl dispatch "hl.dsp.focus({ workspace = \"$ID\" })"
# Langsung suruh Waybar refresh semua ws
pkill -RTMIN+8 waybar
