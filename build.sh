#!/bin/sh
# Builds the program and wraps it as a double-clickable Mac app in build/SRMetal.app.
set -e
cd "$(dirname "$0")"

APP="build/SRMetal.app"
# Remove the last build's app BEFORE compiling, and remove a half-made one if any later step fails
# (the compile, a copy, the credits' pictures, the signing): the script stops (set -e) and there is
# then no app at all, rather than an old or unfinished one that looks like the result of this build.
rm -rf "$APP"
trap 'if [ $? -ne 0 ]; then rm -rf "$APP"; echo "Build failed: no app was left in build/." >&2; fi' EXIT

# libopenmpt, the tracker-music library (ThirdParty/libopenmpt; see ThirdParty/README.md), built
# as a STATIC library with every optional format switched off, so it ends up inside the program
# and needs nothing but macOS. It is built in a copy under build/, so the source folder stays as
# released. make only recompiles what changed: the first build takes about 15 seconds, later
# ones almost nothing. A different libopenmpt version wipes the copy and starts again.
LIBOPENMPT=build/libopenmpt/src
if ! cmp -s ThirdParty/libopenmpt/libopenmpt/libopenmpt_version.h "$LIBOPENMPT/libopenmpt/libopenmpt_version.h"; then
    rm -rf build/libopenmpt
fi
mkdir -p "$LIBOPENMPT"
rsync -a ThirdParty/libopenmpt/ "$LIBOPENMPT/"
mkdir -p "$LIBOPENMPT/bin"
if ! make -C "$LIBOPENMPT" -j"$(sysctl -n hw.ncpu)" CONFIG=macos MACOSX_VERSION_MIN=15.0 \
        STATIC_LIB=1 SHARED_LIB=0 EXAMPLES=0 OPENMPT123=0 TEST=0 \
        NO_ZLIB=1 NO_MPG123=1 NO_OGG=1 NO_VORBIS=1 NO_VORBISFILE=1 \
        NO_MINIZ=1 NO_MINIMP3=1 NO_STBVORBIS=1 \
        NO_PORTAUDIO=1 NO_PORTAUDIOCPP=1 NO_SDL2=1 NO_FLAC=1 NO_SNDFILE=1 \
        > build/libopenmpt/make.log 2>&1; then
    tail -20 build/libopenmpt/make.log
    echo "libopenmpt failed to build (full log: build/libopenmpt/make.log)"
    exit 1
fi

swift build -c release

mkdir -p "$APP/Contents/MacOS"
cp .build/release/SRMetal "$APP/Contents/MacOS/SRMetal"

# Original 3D data (models and animation) for the VISU engine: see Data/Visu/README.md.
mkdir -p "$APP/Contents/Resources/Visu"
cp Data/Visu/U2* "$APP/Contents/Resources/Visu/"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Second Reality - Metal</string>
    <key>CFBundleDisplayName</key><string>Second Reality - Metal</string>
    <key>CFBundleIdentifier</key><string>io.github.dk-notice.srmetal</string>
    <key>CFBundleExecutable</key><string>SRMetal</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
EOF

# The app's icon, made from the end picture by tools/app_icon.sh (see Data/AppIcon/README.md).
mkdir -p "$APP/Contents/Resources"
cp Data/AppIcon/AppIcon.icns "$APP/Contents/Resources/"

# The licences: this project's, and the two that must travel with every copy of the program.
mkdir -p "$APP/Contents/Resources/Licences"
cp UNLICENSE "$APP/Contents/Resources/Licences/UNLICENSE.txt"
cp ThirdParty/libopenmpt/LICENSE "$APP/Contents/Resources/Licences/libopenmpt-LICENSE.txt"
cp ThirdParty/xBR-LICENSE.txt "$APP/Contents/Resources/Licences/"

# The original tracker songs (scrambled as shipped; the program unscrambles them): see Data/Music/README.md.
mkdir -p "$APP/Contents/Resources/Music"
cp Data/Music/MUSIC*.S3M "$APP/Contents/Resources/Music/"

# Pictures for Play Demo: the original pictures at their own size (see artwork/README.md). About 1 MB.
mkdir -p "$APP/Contents/Resources/Artwork"
cp artwork/original/rgb/*.png "$APP/Contents/Resources/Artwork/"
cp -R artwork/original/rgb/explosion "$APP/Contents/Resources/Artwork/"

# The opening credits' horizon and font, as released (see Data/OpeningCredits/README.md).
mkdir -p "$APP/Contents/Resources/OpeningCredits"
cp Data/OpeningCredits/HORIZON.BIN Data/OpeningCredits/FONT.BIN "$APP/Contents/Resources/OpeningCredits/"

# The credits' pictures and font, as released (see Data/Credits/README.md).
mkdir -p "$APP/Contents/Resources/Credits"
cp Data/Credits/CREDPICS.BIN Data/Credits/CREDFONT.BIN "$APP/Contents/Resources/Credits/"

# The end scroller's text and font, as released (see Data/EndScroller/README.md).
mkdir -p "$APP/Contents/Resources/EndScroller"
cp Data/EndScroller/ENDSCROL.TXT Data/EndScroller/ENDFONT.BIN "$APP/Contents/Resources/EndScroller/"

# The lens's wiping ring, the one lens table that cannot be calculated (see Data/Lens/README.md).
mkdir -p "$APP/Contents/Resources/Lens"
cp Data/Lens/LENS.EX4 "$APP/Contents/Resources/Lens/"

# The mountain scroller's background (with its colour numbers), text picture and the three position
# tables that cannot be calculated (see Data/Mountain/README.md).
mkdir -p "$APP/Contents/Resources/Mountain"
cp Data/Mountain/HILLBACK.CLX Data/Mountain/O2.SCI Data/Mountain/POS?.DAT "$APP/Contents/Resources/Mountain/"

# The water scroller's background (with its colour numbers), sword picture and the three position
# tables that cannot be calculated, and the Modern look's background (ray-traced beforehand by
# tools/water_background.py; POV-Ray is not needed here). See Data/Water/README.md.
mkdir -p "$APP/Contents/Resources/Water"
cp Data/Water/BKG.CLX Data/Water/MIEKKA.SCI Data/Water/WAT?.DAT Data/Water/BACKGROUND-POVRAY.png "$APP/Contents/Resources/Water/"

# The credits' Modern-look pictures, captured from the scenes themselves (Modern look), at the moments
# in CreditsModel.captures. Made here, not kept in git: they always match the scenes as built.
"$APP/Contents/MacOS/SRMetal" --credits-captures "$APP/Contents/Resources/Credits/Modern"

# Sign for this Mac only ("ad-hoc"), so macOS will run it without complaint.
# codesign refuses a folder carrying Finder information. When the project sits in a synced folder
# (Documents with iCloud, say), the sync can tag the app folder, sometimes again right after the tags
# are cleared; so clear them and try a few times before giving up.
signed=no
for attempt in 1 2 3 4 5; do
  xattr -cr "$APP"
  if codesign --force --sign - "$APP" >/dev/null 2>&1; then signed=yes; break; fi
  sleep 1
done
if [ "$signed" != yes ]; then
  echo "Could not sign $APP (Finder information keeps coming back: is the folder being synced?)" >&2
  codesign --force --sign - "$APP"
fi

echo "Built $APP"

# ---------------------------------------------------------------------------------------------------
# ./build.sh release: also makes the copy to give to other people, build/SecondReality-Metal-<version>.zip.
# The app is signed with the Developer ID certificate and the hardened runtime, sent to Apple's notary
# service (it scans the app; usually a few minutes), and Apple's approval is stapled to it, so other
# Macs open it without a warning, even offline. Needs, in this Mac's keychain: the certificate (with its
# private key) and the notary password stored by `xcrun notarytool store-credentials` under the
# profile name below. The certificate is found in the keychain; SIGN_IDENTITY names another one, and
# NOTARY_PROFILE another profile. The work is done in a temporary folder outside the project, which a
# synced folder cannot re-tag.
[ "${1:-}" = release ] || exit 0
trap - EXIT          # from here a failure must not delete the app just built

IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning |
    sed -n 's/.*"\(Developer ID Application: [^"]*\)".*/\1/p' | head -1)}"
if [ -z "$IDENTITY" ]; then
    echo "No \"Developer ID Application\" certificate in the keychain (or set SIGN_IDENTITY)." >&2
    exit 1
fi
echo "Signing with: $IDENTITY"
PROFILE="${NOTARY_PROFILE:-srmetal-notary}"
NAME="Second Reality - Metal"
VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" "$APP/Contents/Info.plist")
ZIP="build/SecondReality-Metal-$VERSION.zip"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
rm -f "$ZIP"

ditto "$APP" "$WORK/$NAME.app"
xattr -cr "$WORK/$NAME.app"
codesign --force --options runtime --timestamp --sign "$IDENTITY" "$WORK/$NAME.app"
codesign --verify --strict --verbose=1 "$WORK/$NAME.app"

echo "Sending to Apple's notary service and waiting for its answer..."
ditto -c -k --keepParent "$WORK/$NAME.app" "$WORK/upload.zip"
xcrun notarytool submit "$WORK/upload.zip" --keychain-profile "$PROFILE" --wait | tee "$WORK/notary.txt"
if ! grep -q "status: Accepted" "$WORK/notary.txt"; then
    id=$(sed -n 's/^ *id: //p' "$WORK/notary.txt" | head -1)
    echo "Apple did not accept the app. Its report: xcrun notarytool log $id --keychain-profile $PROFILE" >&2
    exit 1
fi

xcrun stapler staple "$WORK/$NAME.app"
xcrun stapler validate "$WORK/$NAME.app"
spctl --assess --type execute --verbose=2 "$WORK/$NAME.app"
ditto -c -k --keepParent "$WORK/$NAME.app" "$ZIP"
echo "Made $ZIP: signed, notarised and stapled. This is the file to give to other people."
