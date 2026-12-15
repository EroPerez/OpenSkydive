#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode=${1:-release}
case "$mode" in
  debug) identifier=run.openskydive.dev ;;
  release) identifier=run.openskydive.app ;;
  *) echo "Usage: $0 [debug|release]" >&2; exit 1 ;;
esac

swift build -c "$mode"
binary="$(swift build -c "$mode" --show-bin-path)/OpenSkydive"
app="Build/OpenSkydive.app"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/App.app/Contents/"{MacOS,Resources} "$work/App.iconset" Build
contents="$work/App.app/Contents"
cp "$binary" "$contents/MacOS/"
cp LICENSE NOTICE docs/assets/icon{,-dark}.png "$contents/Resources/"
for size in 16 32 128 256 512; do
  for scale in 1 2; do
    suffix=""
    if [[ "$scale" == 2 ]]; then suffix="@2x"; fi
    sips -z "$((size*scale))" "$((size*scale))" docs/assets/icon.png \
      --out "$work/App.iconset/icon_${size}x${size}${suffix}.png" >/dev/null
  done
done
iconutil -c icns "$work/App.iconset" -o "$contents/Resources/App.icns"
cat > "$contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>$identifier</string>
  <key>CFBundleName</key><string>OpenSkydive</string>
  <key>CFBundleExecutable</key><string>OpenSkydive</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleIconFile</key><string>App</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSMicrophoneUsageDescription</key><string>Capture spoken requests only while voice input is connected.</string>
  <key>NSSpeechRecognitionUsageDescription</key><string>Transcribe spoken requests on this Mac for OpenSkydive.</string>
</dict></plist>
PLIST
codesign --force --sign "${CODESIGN_IDENTITY:--}" "$work/App.app"
codesign --verify --strict "$work/App.app"
rm -rf "$app"
mv "$work/App.app" "$app"
echo "$app"
