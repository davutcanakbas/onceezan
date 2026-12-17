#!/bin/bash
# Builds "build/Önce Ezan.app" from the Swift package.
#
#   scripts/build-app.sh            release build
#   CONFIG=debug scripts/build-app.sh
#   SIGN_IDENTITY="Developer ID Application: …" scripts/build-app.sh
#
# Signing: a developer certificate from the keychain when there is one, so that the
# permission the user gives the app survives a rebuild; otherwise an ad-hoc signature.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG="${CONFIG:-release}"
APP="$ROOT/build/Önce Ezan.app"

swift build --package-path "$ROOT" -c "$CONFIG"
BIN="$(swift build --package-path "$ROOT" -c "$CONFIG" --show-bin-path)"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/OnceEzan" "$APP/Contents/MacOS/OnceEzan"
cp "$ROOT/Support/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/places.json" "$ROOT/Resources/KAYNAK.txt" "$APP/Contents/Resources/"
# The permission question macOS shows, in each language the app speaks.
for LPROJ in "$ROOT"/Resources/*.lproj; do
  cp -R "$LPROJ" "$APP/Contents/Resources/"
done
if [ -f "$ROOT/Resources/AppIcon.icns" ]; then
  cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
fi

IDENTITY="${SIGN_IDENTITY:-}"
if [ -z "$IDENTITY" ]; then
  IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null \
    | /usr/bin/awk -F'"' '/Developer ID Application|Apple Development/ {print $2; exit}')"
fi

sign_with_certificate() {
  # The keychain may ask for permission in a dialog; do not wait for it forever.
  codesign --force --sign "$IDENTITY" "$APP" >/dev/null 2>&1 &
  local pid=$!
  local waited=0
  while kill -0 "$pid" 2>/dev/null; do
    if [ "$waited" -ge 30 ]; then
      kill "$pid" 2>/dev/null
      return 1
    fi
    sleep 1
    waited=$((waited + 1))
  done
  wait "$pid"
}

if [ -n "$IDENTITY" ] && sign_with_certificate; then
  echo "signed with a developer certificate"
else
  codesign --force --sign - "$APP"
  echo "signed ad-hoc (the play/pause permission must be given again after each rebuild)"
fi

codesign --verify --strict "$APP"
echo "built: $APP"
