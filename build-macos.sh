#!/bin/sh
set -eu

APP_NAME="Tiny Wins"
EXECUTABLE_NAME="TinyWins"
BUILD_DIR="${TMPDIR:-/private/tmp}/tiny-wins-macos-build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
ZIP_PATH="$PWD/Tiny Wins-macOS.zip"

rm -rf "$APP_DIR"
rm -f "$ZIP_PATH"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

swiftc \
  macos/TinyWinsApp.swift \
  -o "$MACOS_DIR/$EXECUTABLE_NAME" \
  -target arm64-apple-macosx12.0 \
  -module-cache-path "$BUILD_DIR/ModuleCache" \
  -framework AppKit \
  -framework WebKit

cp -X macos/Info.plist "$CONTENTS_DIR/Info.plist"
cp -X index.html styles.css app.js manifest.webmanifest service-worker.js icon.svg "$RESOURCES_DIR/"

chmod +x "$MACOS_DIR/$EXECUTABLE_NAME"

codesign --force --deep --sign - "$APP_DIR" >/dev/null
codesign --verify --deep --strict "$APP_DIR"
ditto -c -k --norsrc --keepParent "$APP_DIR" "$ZIP_PATH"

echo "$APP_DIR"
echo "$ZIP_PATH"
