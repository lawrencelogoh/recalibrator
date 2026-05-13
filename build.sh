#!/bin/bash
set -euo pipefail

PRODUCT="Recalibrator"
APP_NAME="$PRODUCT.app"

echo "Building $PRODUCT..."

swift build -c release

BIN_PATH=$(swift build -c release --show-bin-path)
EXECUTABLE="$BIN_PATH/$PRODUCT"

if [ ! -f "$EXECUTABLE" ]; then
    echo "Error: Binary not found at $EXECUTABLE"
    exit 1
fi

rm -rf "$APP_NAME"
mkdir -p "$APP_NAME/Contents/MacOS" "$APP_NAME/Contents/Resources"

cp "$EXECUTABLE" "$APP_NAME/Contents/MacOS/$PRODUCT"
cp Resources/Info.plist "$APP_NAME/Contents/Info.plist"

if command -v codesign &>/dev/null; then
    codesign --force --deep --sign - "$APP_NAME"
fi

echo "============================================"
echo "  $APP_NAME created successfully"
echo "============================================"
echo ""
echo "Run manually:"
echo "  open $APP_NAME"
echo ""
echo "Install LaunchAgent (auto-start at login):"
echo "  cp LaunchAgent/com.recalibrator.app.plist ~/Library/LaunchAgents/"
echo "  launchctl load ~/Library/LaunchAgents/com.recalibrator.app.plist"
