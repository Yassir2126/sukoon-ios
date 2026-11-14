#!/bin/bash
# Re-sign and reinstall Sukoon on the iPhone.
# Free Apple developer accounts expire the provisioning profile after 7 days,
# so run this whenever the app stops launching. Progress data is preserved.

set -e
cd "$(dirname "$0")"

DEVICE=$(xcrun devicectl list devices 2>/dev/null | grep -i "iPhone" | awk '{print $3}' | head -1)

if [ -z "$DEVICE" ]; then
  echo "❌ No iPhone found. Plug it in (or make sure it's on the same Wi-Fi) and unlock it."
  exit 1
fi

echo "📱 Device: $DEVICE"
echo "🔨 Building…"
xcodebuild -project Sukoon.xcodeproj -scheme Sukoon \
  -destination "platform=iOS,id=$DEVICE" -allowProvisioningUpdates build \
  2>&1 | grep -E "error:|BUILD" || true

echo "📦 Installing…"
xcrun devicectl device install app --device "$DEVICE" \
  ~/Library/Developer/Xcode/DerivedData/Sukoon-*/Build/Products/Debug-iphoneos/Sukoon.app \
  2>&1 | grep -E "bundleID|ERROR" || true

echo "✅ Done — open Sukoon on your iPhone."
