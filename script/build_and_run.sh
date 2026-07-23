#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-run}"
APP_NAME="PVZManager"
APP_DISPLAY_NAME="Pick-ups database"
BUNDLE_ID="app.pickups.database"
MIN_SYSTEM_VERSION="26.0"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_DISPLAY_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"
APP_BINARY="$APP_MACOS/$APP_NAME"
INFO_PLIST="$APP_CONTENTS/Info.plist"
ICON_SOURCE="$ROOT_DIR/Assets/AppIcon.icon"
DMG_PATH="$DIST_DIR/Pick-ups-database.dmg"

if [[ -d "/Applications/Xcode-beta.app/Contents/Developer" ]]; then
  export DEVELOPER_DIR="/Applications/Xcode-beta.app/Contents/Developer"
fi

pkill -x "$APP_NAME" >/dev/null 2>&1 || true

cd "$ROOT_DIR"
xcrun swift build
BUILD_BINARY="$(xcrun swift build --show-bin-path)/$APP_NAME"

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_MACOS" "$APP_RESOURCES"
cp "$BUILD_BINARY" "$APP_BINARY"
chmod +x "$APP_BINARY"

if [[ -d "$ICON_SOURCE" ]]; then
  ICON_OUTPUT_DIR="$(mktemp -d)"
  trap 'rm -rf "$ICON_OUTPUT_DIR"' EXIT
  xcrun actool \
    --compile "$ICON_OUTPUT_DIR" \
    --platform macosx \
    --minimum-deployment-target "$MIN_SYSTEM_VERSION" \
    --app-icon AppIcon \
    --output-partial-info-plist "$ICON_OUTPUT_DIR/partial.plist" \
    "$ICON_SOURCE" >/dev/null
  cp "$ICON_OUTPUT_DIR/AppIcon.icns" "$APP_RESOURCES/AppIcon.icns"
  cp "$ICON_OUTPUT_DIR/Assets.car" "$APP_RESOURCES/Assets.car"
fi

cat >"$INFO_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>$APP_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleName</key>
  <string>$APP_DISPLAY_NAME</string>
  <key>CFBundleDisplayName</key>
  <string>$APP_DISPLAY_NAME</string>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleLocalizations</key>
  <array>
    <string>en</string>
    <string>ru</string>
  </array>
  <key>CFBundleShortVersionString</key>
  <string>1.2.0</string>
  <key>CFBundleVersion</key>
  <string>3</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIconName</key>
  <string>AppIcon</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>LSMinimumSystemVersion</key>
  <string>$MIN_SYSTEM_VERSION</string>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
PLIST

mkdir -p "$APP_RESOURCES/en.lproj" "$APP_RESOURCES/ru.lproj"
cat >"$APP_RESOURCES/en.lproj/InfoPlist.strings" <<'STRINGS'
"CFBundleDisplayName" = "Pick-ups database";
"CFBundleName" = "Pick-ups database";
STRINGS
cat >"$APP_RESOURCES/ru.lproj/InfoPlist.strings" <<'STRINGS'
"CFBundleDisplayName" = "База данных ПВЗ";
"CFBundleName" = "База данных ПВЗ";
STRINGS

codesign --force --deep --sign - "$APP_BUNDLE" >/dev/null

open_app() {
  /usr/bin/open -n "$APP_BUNDLE"
}

create_dmg() {
  local staging_dir
  staging_dir="$(mktemp -d)"
  cp -R "$APP_BUNDLE" "$staging_dir/"
  ln -s /Applications "$staging_dir/Applications"
  rm -f "$DMG_PATH"
  hdiutil create \
    -volname "$APP_DISPLAY_NAME" \
    -srcfolder "$staging_dir" \
    -ov \
    -format UDZO \
    "$DMG_PATH" >/dev/null
  rm -R "$staging_dir"
  echo "$DMG_PATH"
}

case "$MODE" in
  run)
    open_app
    ;;
  --debug|debug)
    lldb -- "$APP_BINARY"
    ;;
  --logs|logs)
    open_app
    /usr/bin/log stream --info --style compact --predicate "process == \"$APP_NAME\""
    ;;
  --telemetry|telemetry)
    open_app
    /usr/bin/log stream --info --style compact --predicate "subsystem == \"$BUNDLE_ID\""
    ;;
  --verify|verify)
    open_app
    sleep 2
    pgrep -x "$APP_NAME" >/dev/null
    ;;
  --package|package)
    create_dmg
    ;;
  *)
    echo "usage: $0 [run|--debug|--logs|--telemetry|--verify|--package]" >&2
    exit 2
    ;;
esac
