#!/bin/bash
# Builds "build/Gembil.dmg" for sharing, together with its checksum.
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/build-app.sh
stage=$(mktemp -d); trap 'rm -rf "$stage"' EXIT
ditto build/Gembil.app "$stage/Gembil.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname Gembil -srcfolder "$stage" -format UDZO -ov build/Gembil.dmg >/dev/null
(cd build && shasum -a 256 Gembil.dmg | tee Gembil.dmg.sha256)
