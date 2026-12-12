#!/usr/bin/env bash
# Launch floating Yazi inside Kitty sized to 75% of the active monitor
set -euo pipefail

WIDTH=1440
HEIGHT=810

if command -v wlr-randr >/dev/null 2>&1; then
  RES="$(wlr-randr 2>/dev/null | awk '/current/ {print $1; exit}')"
  if [[ "$RES" =~ ^([0-9]+)x([0-9]+)$ ]]; then
    MON_W="${BASH_REMATCH[1]}"
    MON_H="${BASH_REMATCH[2]}"
    WIDTH=$(( MON_W * 75 / 100 ))
    HEIGHT=$(( MON_H * 75 / 100 ))
  fi
fi

exec kitty \
  --class yazi-float \
  -o remember_window_size=no \
  -o initial_window_width="${WIDTH}" \
  -o initial_window_height="${HEIGHT}" \
  -e yazi
