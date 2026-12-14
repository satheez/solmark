#!/usr/bin/env bash
# Takes the README screenshots of each Solmark section into docs/screenshots.
# Run on a Mac after ./scripts/build-app.sh. It opens Solmark once per section.
set -euo pipefail
cd "$(dirname "$0")/.."

APP="build/Solmark.app"
OUT="docs/screenshots"
mkdir -p "$OUT"
[ -d "$APP" ] || { echo "Build the app first: ./scripts/build-app.sh" >&2; exit 1; }

swiftc -O -o build/window-id scripts/window-id.swift

for section in ${SECTIONS:-myWords setup tryIt about}; do
    pkill -x Solmark 2>/dev/null || true
    sleep 1
    open -n "$APP" --args --section "$section"
    id=""
    for _ in $(seq 1 30); do
        id="$(build/window-id Solmark 2>/dev/null || true)"
        [ -n "$id" ] && break
        sleep 1
    done
    [ -n "$id" ] || { echo "Solmark's window didn't appear" >&2; exit 1; }
    sleep 3   # let the page finish drawing
    screencapture -o -x -l "$id" "$OUT/$section.png"
    [ -n "${DEBUG_SHOTS:-}" ] && screencapture -x "$OUT/screen-$section.png"
    echo "✓ $OUT/$section.png"
done
pkill -x Solmark 2>/dev/null || true
