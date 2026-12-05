#!/usr/bin/env bash

DIR="${1:-photoz}"
QUALITY="${2:-80}"

if command -v magick >/dev/null 2>&1; then
  IM="magick"
elif command -v convert >/dev/null 2>&1; then
  IM="convert"
else
  echo "no magick" >&2
  exit 1
fi

shopt -s nullglob nocaseglob

for f in "$DIR"/*.jpg "$DIR"/*.jpeg "$DIR"/*.png; do
  out="${f%.*}.webp"

  if [[ -f "$out" ]]; then
    echo "skip (exists): $out"
    continue
  fi

  if $IM "$f" -auto-orient -quality "$QUALITY" "$out"; then
    echo "ok: $f -> $out ($(du -h "$f" | cut -f1) -> $(du -h "$out" | cut -f1))"
  else
    echo "FAILED: $f" >&2
    rm -f "$out"
  fi
done

echo "done!"
