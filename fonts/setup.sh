#!/usr/bin/env bash

set -euo pipefail

fonts_dir="$HOME/.local/share/fonts"
mkdir -p -- "$fonts_dir"

FONT="$(fc-match -f '%{file}\n' 'Noto Sans CJK SC' | head -n1)"
printf '%s\n' "$FONT"

if [[ ! -f "$FONT" ]]; then
  printf 'Font file not found: %s\n' "$FONT" >&2
  exit 1
fi

if [[ ! "$FONT" -ef "$fonts_dir/$(basename -- "$FONT")" ]]; then
  cp -L -- "$FONT" "$fonts_dir/"
fi
fc-cache -f
