#!/bin/sh
set -eu

xcodebuild \
  -project Native/TinyWinsNative.xcodeproj \
  -scheme TinyWinsNative \
  -destination platform=macOS \
  -derivedDataPath /private/tmp/tiny-wins-native-derived-data \
  build

echo "/private/tmp/tiny-wins-native-derived-data/Build/Products/Debug/TinyWinsNative.app"
