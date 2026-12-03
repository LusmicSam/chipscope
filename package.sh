#!/bin/bash
# Package a built .app for other Macs: dist/<Name>-<version>-macos-arm64.{zip,dmg}.
# Usage: package.sh path/to/Name.app   (run.sh --package calls this)
set -euo pipefail
APP=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
cd "$(dirname "$0")"
NAME=$(basename "$APP" .app)
VER=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP/Contents/Info.plist")
OUT=dist/$NAME-$VER-macos-arm64
mkdir -p dist && rm -f "$OUT.zip" "$OUT.dmg"
codesign --verify --deep --strict "$APP"
ditto -c -k --keepParent "$APP" "$OUT.zip"
STAGE=$(mktemp -d) && ditto "$APP" "$STAGE/$NAME.app" && ln -s /Applications "$STAGE/Applications"
hdiutil create -quiet -volname "$NAME" -srcfolder "$STAGE" -fs HFS+ -format UDZO "$OUT.dmg"
rm -rf "$STAGE"
ls -lh "$OUT".zip "$OUT".dmg
