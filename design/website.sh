#!/bin/bash
# Rebuilds Gembil's pictures in the Molabi Lab website, which has its own repository in ../../website. The themes come from story.sh. Needs cwebp (brew install webp).
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
out=../../website/public/apps/gembil
[ -d "$out" ] || { echo "The website repository is not in ../../website" >&2; exit 1; }
README_DIR="$tmp" swift test --filter ReadmePictures
python3 design/mascot.py "$tmp"
swiftc -O design/render.swift -o "$tmp/render"
cat > "$tmp/share.html" <<'HTML'
<!doctype html><meta charset="utf-8"><body style="margin:0;overflow:hidden;font-family:ui-rounded,-apple-system,sans-serif;color:#fff">
<div style="position:relative;width:1200px;height:630px;overflow:hidden;background:linear-gradient(#4632c8,#5a48e4)">
<div style="position:absolute;inset:0 0 auto;height:46px;background:#2b1d8f"></div>
<div style="position:absolute;left:28px;top:9px;font-size:20px;font-weight:800">Gembil</div>
<img src="MINI" style="position:absolute;right:28px;top:8px;width:30px">
<div style="position:absolute;left:70px;top:150px;width:600px;font-size:80px;line-height:1;font-weight:800;letter-spacing:-.03em">Tidy menu bar, chubby cheeks</div>
<div style="position:absolute;left:72px;top:516px;font-size:27px;font-weight:500">Free for Mac. No permissions needed.</div>
<img src="FULL" style="position:absolute;right:-60px;top:52px;width:690px"></div>
HTML
pids=()
for mood in full open asleep blink; do "$tmp/render" "$tmp/mascot-$mood.html" "$tmp/$mood.png" 500 500 & pids+=($!); done
for pid in "${pids[@]}"; do wait "$pid"; done
mkdir -p "$out/img"
for mood in full open asleep blink; do cwebp -quiet -q 88 -alpha_q 95 -resize 1000 1000 "$tmp/$mood.png" -o "$out/img/$mood.webp"; done
for mood in full open asleep; do cwebp -quiet -lossless "Resources/Mascot/menubar-$mood@2x.png" -o "$out/img/mini-$mood.webp"; done
for name in compact modes separators background; do cwebp -quiet -q 88 "$tmp/$name.png" -o "$out/img/$name.webp"; done
python3 - "$tmp" <<'PY'
import base64, sys
tmp = sys.argv[1]; path = f"{tmp}/share.html"; page = open(path).read()
for key, file in (("MINI", "Resources/Mascot/menubar-full@2x.png"), ("FULL", f"{tmp}/full.png")):
    page = page.replace(key, "data:image/png;base64," + base64.b64encode(open(file, "rb").read()).decode())
open(path, "w").write(page)
PY
"$tmp/render" "$tmp/share.html" "$tmp/share.png" 1200 630
sips -z 630 1200 -s format jpeg -s formatOptions 85 "$tmp/share.png" --out "$out/share.jpg" >/dev/null
iconutil -c iconset Resources/AppIcon.icns -o "$tmp/icon.iconset"
sips -z 192 192 "$tmp/icon.iconset/icon_256x256.png" --out "$out/icon.png" >/dev/null
