#!/bin/bash
# Writes "build/appcast.xml", which tells installed copies of Gembil about the version in "build/Gembil.dmg".
# Usage: SPARKLE_PRIVATE_KEY=... ./scripts/appcast.sh <address where Gembil.dmg will be published>
set -euo pipefail
cd "$(dirname "$0")/.."
url="$1"
: "${SPARKLE_PRIVATE_KEY:?The private key is missing. Add it as the repository secret SPARKLE_PRIVATE_KEY.}"
plist="build/Gembil.app/Contents/Info.plist"
info() { plutil -extract "$1" raw "$plist"; }
sign=$(find .build -path '*/artifacts/sparkle/Sparkle/bin/sign_update' -print -quit)
[ -n "$sign" ] || { echo "Build the app first: ./scripts/package.sh" >&2; exit 1; }
# Prints: sparkle:edSignature="..." length="..."
signature=$(printf '%s' "$SPARKLE_PRIVATE_KEY" | "$sign" --ed-key-file - build/Gembil.dmg)
cat > build/appcast.xml <<XML
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Gembil</title>
    <sparkle:bundleIdentifier>$(info CFBundleIdentifier)</sparkle:bundleIdentifier>
    <item>
      <title>Gembil $(info CFBundleShortVersionString)</title>
      <pubDate>$(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S +0000')</pubDate>
      <sparkle:version>$(info CFBundleVersion)</sparkle:version>
      <sparkle:shortVersionString>$(info CFBundleShortVersionString)</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>$(info LSMinimumSystemVersion)</sparkle:minimumSystemVersion>
      <enclosure url="$url" type="application/octet-stream" $signature />
    </item>
  </channel>
</rss>
XML
printf '%s' "$SPARKLE_PRIVATE_KEY" | "$sign" --ed-key-file - build/appcast.xml
# A wrong private key would leave everybody stuck on their version, so check against the public key in the app.
swift scripts/verify-update.swift build/Gembil.dmg "$(info SUPublicEDKey)" "$(sed -n 's/.*sparkle:edSignature="\([^"]*\)".*/\1/p' build/appcast.xml | head -1)"
echo "Done: build/appcast.xml"
