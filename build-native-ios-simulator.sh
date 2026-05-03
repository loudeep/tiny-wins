#!/bin/sh
set -eu

DEVICE_ID="${1:-A7F2091B-DF57-4F28-9F72-9CAE388BADD4}"
DERIVED_DATA="/private/tmp/tiny-wins-native-ios-derived-data"
APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/TinyWinsNative.app"
BUNDLE_ID="com.local.tinywinsnative"

xcodebuild \
  -project Native/TinyWinsNative.xcodeproj \
  -scheme TinyWinsNative \
  -destination "id=$DEVICE_ID" \
  -derivedDataPath "$DERIVED_DATA" \
  build

xcrun simctl boot "$DEVICE_ID" 2>/dev/null || true
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID"

echo "$APP_PATH"
