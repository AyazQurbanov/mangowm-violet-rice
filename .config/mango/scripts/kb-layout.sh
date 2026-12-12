#!/usr/bin/env bash
# Print compact EN / RU layout indicator for Waybar via MangoWM's mmsg
set -euo pipefail

RAW=""
if command -v mmsg >/dev/null 2>&1; then
  RAW="$(mmsg get keyboardlayout 2>/dev/null || mmsg -g -k 2>/dev/null || true)"
fi

case "$RAW" in
  *[Rr]ussian*|*ru*|*RU*) echo "RU" ;;
  *[Ee]nglish*|*us*|*US*|*en*|*EN*) echo "EN" ;;
  "") echo "EN" ;;
  *) printf '%s\n' "${RAW:0:2}" | tr '[:lower:]' '[:upper:]' ;;
esac
