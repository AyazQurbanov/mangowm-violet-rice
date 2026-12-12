#!/usr/bin/env bash
# Clipboard history picker (cliphist + Rofi)
set -euo pipefail

if pgrep -x rofi >/dev/null 2>&1; then
  pkill -x rofi
  exit 0
fi

SELECTED="$(cliphist list | rofi -dmenu -i -p "clip" -theme "$HOME/.config/rofi/theme.rasi")" || exit 0
[ -z "$SELECTED" ] && exit 0

printf '%s' "$SELECTED" | cliphist decode | wl-copy
