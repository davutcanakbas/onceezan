#!/bin/bash
# Draws Resources/AppIcon.icns again. Only needed when scripts/make-icon.swift changes.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
ICONSET="$WORK/AppIcon.iconset"

swift "$ROOT/scripts/make-icon.swift" "$ICONSET"
iconutil -c icns "$ICONSET" -o "$ROOT/Resources/AppIcon.icns"
cp "$ICONSET/icon_512x512.png" "$ROOT/Resources/AppIcon-preview.png"
rm -r "$ICONSET"
rmdir "$WORK"
echo "wrote Resources/AppIcon.icns"
