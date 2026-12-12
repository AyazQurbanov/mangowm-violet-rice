#!/usr/bin/env bash
# Screenshot helper for MangoWM (slurp + grim + wl-copy + satty)
# Usage: screenshot.sh [area-save | area-copy | area-satty]
set -euo pipefail

MODE="${1:-area-copy}"
OUT_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$OUT_DIR"

# Dark-purple sharp selection rectangle matching the rice
SLURP_ARGS=(-b "#120f1a88" -c "#8a63d2ff" -B "#2c244055" -w 2)

REGION="$(slurp "${SLURP_ARGS[@]}")" || exit 0
[ -z "$REGION" ] && exit 0

TIMESTAMP="$(date +%Y-%m-%d_%H-%M-%S)"

case "$MODE" in
  area-save)
    FILE="$OUT_DIR/screenshot_${TIMESTAMP}.png"
    grim -g "$REGION" "$FILE"
    wl-copy < "$FILE"
    notify-send -i "$FILE" "Screenshot saved" "$(basename "$FILE") (copied)"
    ;;
  area-copy)
    grim -g "$REGION" - | wl-copy
    notify-send "Screenshot" "Область скопирована в буфер обмена"
    ;;
  area-satty)
    FILE="$OUT_DIR/satty_${TIMESTAMP}.png"
    grim -g "$REGION" - | satty \
      --filename - \
      --output-filename "$FILE" \
      --copy-command wl-copy
    ;;
  *)
    echo "Unknown mode: $MODE" >&2
    exit 1
    ;;
esac
