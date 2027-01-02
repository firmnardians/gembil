#!/bin/bash
# Builds "build/Gembil.app" with only the Command Line Tools. Apple silicon only, like macOS 27 itself.
# macOS 27 hides Gembil's own icon unless it runs from /Applications, so copy it there to use it.
set -euo pipefail
cd "$(dirname "$0")/.."
options=(-c release --product Gembil -Xlinker -rpath -Xlinker @executable_path/../Frameworks)
swift build "${options[@]}"
bin=$(swift build "${options[@]}" --show-bin-path)
app=build/Gembil.app
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/Frameworks"
cp "$bin/Gembil" "$app/Contents/MacOS/"
cp Resources/Info.plist "$app/Contents/"
# Sparkle compares build numbers, so they come from the version: 1.2.3 becomes 10203.
version=$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)
IFS=. read -r major minor patch <<< "$version"
plutil -replace CFBundleVersion -string "$((major * 10000 + minor * 100 + patch))" "$app/Contents/Info.plist"
cp Resources/AppIcon.icns LICENSE THIRD-PARTY-LICENSES.txt "$app/Contents/Resources/"
cp -R Resources/Mascot "$app/Contents/Resources/"
# Sparkle installs updates. Its XPC services are only for sandboxed apps, and the headers only for building.
sparkle="$app/Contents/Frameworks/Sparkle.framework"
ditto "$bin/Sparkle.framework" "$sparkle"
rm -rf "$sparkle"/{XPCServices,Headers,PrivateHeaders,Modules} "$sparkle"/Versions/B/{XPCServices,Headers,PrivateHeaders,Modules}
# Sign from the inside out.
for part in "$sparkle/Versions/B/Autoupdate" "$sparkle/Versions/B/Updater.app" "$sparkle"; do codesign --force --sign - "$part"; done
# Without a paid certificate, macOS recognizes an app by the fingerprint of one exact build. Every update then counts as
# another app, which can lose settings that macOS keeps, such as opening at login. So let macOS recognize it by its identifier.
identity="identifier \"$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")\""
codesign --force --sign - --requirements "=designated => $identity" "$app"
codesign --verify --deep --strict "$app"
codesign --display --requirements - "$app" 2>&1 | grep -qxF "designated => $identity" || { echo "The app has no lasting identity" >&2; exit 1; }
echo "Done: $app"
