#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build

xcodebuild -project QuietScreen.xcodeproj \
  -scheme QuietScreen \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath build/QuietScreen.xcarchive \
  clean archive

xcodebuild -exportArchive \
  -archivePath build/QuietScreen.xcarchive \
  -exportOptionsPlist exportOptions.plist \
  -exportPath build/export
