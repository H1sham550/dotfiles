#!/usr/bin/env bash
# ocr.sh — Select any screen region and copy recognized text to clipboard (SUPER + SHIFT + O)

set -euo pipefail

region="$(slurp 2>/dev/null || true)"
[[ -n "$region" ]] || exit 0

text="$(grim -g "$region" - | tesseract stdin stdout -l eng 2>/dev/null | sed 's/[[:space:]]*$//')"

if [[ -z "${text//[[:space:]]/}" ]]; then
  notify-send -t 2500 "OCR" "No text detected in selected region"
  exit 0
fi

printf '%s' "$text" | wl-copy
preview="$(printf '%s' "$text" | tr '\n' ' ' | cut -c1-80)"
notify-send -t 3000 "OCR Copied" "$preview"
