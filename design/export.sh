#!/bin/bash
# Redraws all images: Resources/AppIcon.icns and Resources/Mascot/*.png
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d); res=../Resources; mkdir -p "$res/Mascot" "$tmp/AppIcon.iconset"
python3 mascot.py "$tmp"
swiftc -O render.swift -o "$tmp/render"
pids=()
for f in "$tmp"/*.html; do
  n=$(basename "$f" .html)
  case $n in icon*) w=1024;; menubar*) w=352;; *) w=320;; esac
  "$tmp/render" "$f" "$tmp/$n.png" $w $w & pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done
for f in "$tmp"/mascot-*.png; do sips -z 256 256 "$f" --out "$res/Mascot/$(basename "$f")" >/dev/null; done
for f in "$tmp"/menubar-*.png; do
  n=$(basename "$f" .png)
  sips -z 22 22 "$f" --out "$res/Mascot/$n.png" >/dev/null
  sips -z 44 44 "$f" --out "$res/Mascot/$n@2x.png" >/dev/null
done
for s in 16 32 128 256 512; do for k in 1 2; do
  px=$((s*k)); src=icon; [ $px -le 64 ] && src=icon-small
  suffix=""; [ $k = 2 ] && suffix="@2x"
  sips -z $px $px "$tmp/$src.png" --out "$tmp/AppIcon.iconset/icon_${s}x${s}$suffix.png" >/dev/null
done; done
iconutil -c icns "$tmp/AppIcon.iconset" -o "$res/AppIcon.icns"
[ -z "${PREVIEW_DIR:-}" ] || cp "$tmp"/*.png "$PREVIEW_DIR"
rm -rf "$tmp"
