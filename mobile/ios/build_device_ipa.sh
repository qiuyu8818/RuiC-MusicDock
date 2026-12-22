#!/usr/bin/env bash
# 在 macOS（Xcode 16+）上手动编译未签名真机 IPA。
# 用法：仓库根目录执行：bash mobile/ios/build_device_ipa.sh
# 产物：mobile/ios/build/MusicDock-ios-unsigned.ipa（未签名，需在 Sideloadly / AltStore / SideStore 中用 Apple ID 签名后装机）。

set -euo pipefail
cd "$(dirname "$0")/../.."

DERIVED="mobile/ios/build/DerivedData"
rm -rf mobile/ios/build/Payload mobile/ios/build/MusicDock-ios-unsigned.ipa

xcodebuild -project mobile/ios/MusicDock.xcodeproj \
  -scheme MusicDock \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$DERIVED" \
  CODE_SIGNING_ALLOWED=NO \
  SWIFT_COMPILATION_MODE=wholemodule \
  build

APP=$(find "$DERIVED/Build/Products" -path "*Release-iphoneos/MusicDock.app" -type d | head -1)
test -n "$APP" || { echo "未找到 MusicDock.app 构建产物"; exit 1; }

mkdir -p mobile/ios/build/Payload
cp -R "$APP" mobile/ios/build/Payload/
( cd mobile/ios/build && zip -r -q MusicDock-ios-unsigned.ipa Payload )

echo "完成：mobile/ios/build/MusicDock-ios-unsigned.ipa"
