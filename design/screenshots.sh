#!/bin/bash
# Rebuilds the README images in docs/images from the real app interface. The moving one comes from story.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p docs/images
README_DIR="$tmp" swift test --filter ReadmePictures
python3 design/screenshots.py "$tmp" "$tmp"
swiftc -O design/render.swift -o "$tmp/render"
shot() { "$tmp/render" "$tmp/$1.html" "docs/images/$1.png" "$2" "$3"; sips -Z "$4" "docs/images/$1.png" >/dev/null; }
pids=()
shot hero 1200 760 1800 & pids+=($!)
shot before-after 940 330 1880 & pids+=($!)
for name in modes separators background; do shot $name 660 684 1320 & pids+=($!); done
shot download 260 64 520 & pids+=($!)
for pid in "${pids[@]}"; do wait "$pid"; done
