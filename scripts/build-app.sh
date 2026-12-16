#!/usr/bin/env bash
# Builds Solmark.app from the Swift package.
#
#   ./scripts/build-app.sh              release build → build/Solmark.app
#   ./scripts/build-app.sh --install    …and copy it to /Applications, then open it
#   ./scripts/build-app.sh --universal  Apple silicon + Intel binary
#   ./scripts/build-app.sh --zip        …and zip it into dist/Solmark-<version>-mac.zip
#
# SOLMARK_VERSION=1.2.3 sets the version shown in the app (the release build uses the tag).
set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="Solmark"
INSTALL=0
ZIP=0
ARCH_ARGS=()

for arg in "$@"; do
    case "$arg" in
        --install) INSTALL=1 ;;
        --zip) ZIP=1 ;;
        --universal) ARCH_ARGS=(--arch arm64 --arch x86_64) ;;
        -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
        *) echo "Unknown option: $arg" >&2; exit 64 ;;
    esac
done

for f in ta.aff ta.dic VERSION; do
    if [ ! -f "Resources/Dictionaries/ta/$f" ]; then
        echo "Resources/Dictionaries/ta/$f is missing. See Resources/Dictionaries/ta/README.md." >&2
        exit 1
    fi
done

echo "▸ Building ${APP_NAME}…"
swift build -c release --product "$APP_NAME" ${ARCH_ARGS[@]+"${ARCH_ARGS[@]}"}
BIN_DIR="$(swift build -c release ${ARCH_ARGS[@]+"${ARCH_ARGS[@]}"} --show-bin-path)"

APP="build/$APP_NAME.app"
echo "▸ Assembling ${APP}…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/Dictionaries/ta"
cp "$BIN_DIR/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"
cp Resources/Info.plist "$APP/Contents/Info.plist"
if [ -n "${SOLMARK_VERSION:-}" ]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $SOLMARK_VERSION" "$APP/Contents/Info.plist"
fi
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")"
if [ -f Resources/AppIcon.icns ]; then
    cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
else
    echo "▸ No Resources/AppIcon.icns yet (run ./scripts/make-icon.py); using the default icon"
    /usr/libexec/PlistBuddy -c "Delete :CFBundleIconFile" "$APP/Contents/Info.plist"
fi
for f in ta.aff ta.dic VERSION LICENSE-MPL-1.1.txt README.md; do
    cp "Resources/Dictionaries/ta/$f" "$APP/Contents/Resources/Dictionaries/ta/$f"
done
# English word lists, added to the Tamil dictionary when English is ticked (see
# scripts/prepare-english.py).
for code in en_US en_GB; do
    mkdir -p "$APP/Contents/Resources/Dictionaries/$code"
    for f in words.txt VERSION LICENSE.txt; do
        cp "Resources/Dictionaries/$code/$f" "$APP/Contents/Resources/Dictionaries/$code/$f"
    done
done
printf 'APPL????' > "$APP/Contents/PkgInfo"
xattr -cr "$APP"

echo "▸ Signing ad hoc"
codesign --force --sign "${SIGN_IDENTITY:--}" "$APP"

if [ "$ZIP" -eq 1 ]; then
    mkdir -p dist
    ZIP_FILE="dist/$APP_NAME-$VERSION-mac.zip"
    rm -f "$ZIP_FILE"
    ditto -c -k --sequesterRsrc --keepParent "$APP" "$ZIP_FILE"
    echo "▸ Zipped $ZIP_FILE"
fi

if [ "$INSTALL" -eq 1 ]; then
    echo "▸ Installing to /Applications…"
    if pgrep -x "$APP_NAME" >/dev/null; then
        osascript -e "quit app \"$APP_NAME\"" || true
        sleep 1
    fi
    rm -rf "/Applications/$APP_NAME.app"
    ditto "$APP" "/Applications/$APP_NAME.app"
    open "/Applications/$APP_NAME.app"
    echo "✓ Installed /Applications/$APP_NAME.app"
else
    echo "✓ Built $APP  (run with: open \"$APP\")"
fi
