#!/usr/bin/env bash
# note: bash compress_videos.sh [folder] [crf] [short side]

DIR="${1:-photoz}"
CRF="${2:-30}"        
MAXSIDE="${3:-720}"
OUTDIR="$DIR/optimised"

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "no ffmpeg vro" >&2
  exit 1
fi

mkdir -p "$OUTDIR"
shopt -s nullglob nocaseglob

for f in "$DIR"/*.mp4; do
  name="$(basename "$f")"
  out="$OUTDIR/$name"

  if [[ -f "$out" ]]; then
    echo "skip (exists): $out"
    continue
  fi

  vf="scale='if(gt(iw,ih),-2,min($MAXSIDE,iw))':'if(gt(iw,ih),min($MAXSIDE,ih),-2)'"

  if ffmpeg -nostdin -loglevel error -y -i "$f" \
      -vf "$vf" \
      -c:v libx264 -preset slow -crf "$CRF" -pix_fmt yuv420p \
      -c:a aac -b:a 96k \
      -movflags +faststart \
      "$out"; then

    old=$(stat -c%s "$f")
    new=$(stat -c%s "$out")

    if (( new >= old )); then
      cp "$f" "$out"
      echo "kept original (no gain): $name"
    else
      echo "ok: $name ($(du -h "$f" | cut -f1) -> $(du -h "$out" | cut -f1))"
    fi
  else
    echo "failed: $f" >&2
    rm -f "$out"
  fi
done

echo "done!"
