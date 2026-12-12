#!/usr/bin/env bash
# Wallpaper picker with thumbnails (Rofi + hyprpaper on MangoWM)
set -euo pipefail

WALL_DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
HYPRPAPER_CONF="$HOME/.config/hypr/hyprpaper.conf"

if pgrep -x rofi >/dev/null 2>&1; then
  pkill -x rofi
  exit 0
fi

mkdir -p "$WALL_DIR" "$(dirname "$HYPRPAPER_CONF")"

mapfile -t IMAGES < <(
  find "$WALL_DIR" -maxdepth 2 -type f \
    \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
    | sort
)

if [ "${#IMAGES[@]}" -eq 0 ]; then
  notify-send "Wallpaper Picker" "Положите обои в $WALL_DIR"
  exit 0
fi

CHOICE="$(
  for img in "${IMAGES[@]}"; do
    name="$(basename "$img")"
    printf '%s\0icon\x1f%s\n' "$name" "$img"
  done | rofi -dmenu -i -show-icons -p "wall" -theme "$HOME/.config/rofi/wallpaper.rasi"
)" || exit 0

[ -z "$CHOICE" ] && exit 0

SELECTED=""
for img in "${IMAGES[@]}"; do
  if [ "$(basename "$img")" = "$CHOICE" ]; then
    SELECTED="$img"
    break
  fi
done

[ -z "$SELECTED" ] && exit 0

cat > "$HYPRPAPER_CONF" <<EOF
splash = false
ipc = off
preload = $SELECTED
wallpaper = ,$SELECTED
EOF

# On wlroots/MangoWM without hyprctl, restart hyprpaper cleanly to apply changes
pkill -x hyprpaper 2>/dev/null || true
sleep 0.1
nohup hyprpaper >/dev/null 2>&1 &

notify-send -i "$SELECTED" "Wallpaper" "$CHOICE"
