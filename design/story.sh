#!/bin/bash
# Records the themes from the app's own code: whole chapters for the website, and docs/images/story.webp for the README.
# Needs ffmpeg and img2webp (brew install ffmpeg webp).
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/frames" docs/images
SCENERY_MOVIE=$(command -v ffmpeg) SCENERY_DIR="$tmp" swift test --filter SceneryPictures
# Five seconds of every chapter below each other. Theme, first second and left edge in points:
clips=(winter:6:440 ocean:24:950 forest:12.2:750 fight:56.6:960 space:4.6:200 nightShift:14.3:230)
inputs=(); filter=""; rows=""; n=0
for clip in "${clips[@]}"; do
  IFS=: read -r theme from left <<< "$clip"
  inputs+=(-ss "$from" -t 5 -i "$tmp/$theme.mp4")
  filter+="[$n]crop=1000:66:$((left * 2)):0,fps=10,format=rgba,pad=1000:76:0:5:color=black@0[r$n];"; rows+="[r$n]"; n=$((n + 1))
done
ffmpeg -loglevel error "${inputs[@]}" -filter_complex "$filter${rows}vstack=inputs=$n" "$tmp/frames/%03d.png"
img2webp -loop 0 -lossy -q 72 -m 5 -d 100 "$tmp"/frames/*.png -o docs/images/story.webp >/dev/null
# For people who prefer less motion.
cp "$tmp/frames/021.png" docs/images/story.png
# The Molabi Lab website has its own repository, two folders up from this one.
site=../../website/public/apps/gembil
if [ -d "$site" ]; then mkdir -p "$site/themes"; cp "$tmp"/*.mp4 "$site/themes/"; fi
