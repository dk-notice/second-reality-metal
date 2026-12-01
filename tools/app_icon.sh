#!/bin/sh
# Makes Data/AppIcon/AppIcon.icns, the app's icon, from Play Demo's end picture (see
# Data/AppIcon/README.md). Needs a built app (./build.sh) and Apple's Command Line Tools only.
# Development tool: build.sh copies the finished file and never runs this.
set -e
cd "$(dirname "$0")/.."

APP=build/SRMetal.app/Contents/MacOS/SRMetal
[ -x "$APP" ] || { echo "Build the app first: ./build.sh" >&2; exit 1; }

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# Picture 32,310 of the video export (8:58.5 into the demo): the end picture fully shown.
"$APP" --export-video stills "$WORK" 32310 >/dev/null
swift tools/app_icon.swift "$WORK/frame-032310.png" "$WORK/icon-1024.png"

# The sizes macOS asks an icon file for: 16, 32, 128, 256 and 512 points, each also at twice the size.
ICONSET="$WORK/AppIcon.iconset"
mkdir "$ICONSET"
for points in 16 32 128 256 512; do
    sips -z $points $points "$WORK/icon-1024.png" --out "$ICONSET/icon_${points}x${points}.png" >/dev/null
    double=$((points * 2))
    sips -z $double $double "$WORK/icon-1024.png" --out "$ICONSET/icon_${points}x${points}@2x.png" >/dev/null
done
mkdir -p Data/AppIcon
iconutil -c icns "$ICONSET" -o Data/AppIcon/AppIcon.icns
echo "Wrote Data/AppIcon/AppIcon.icns"
