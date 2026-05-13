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

# Generate app icon
ICONBUILD=".iconbuild"
ICONSET="$ICONBUILD/AppIcon.iconset"
ICONDIR="$APP_NAME/Contents/Resources"

mkdir -p "$ICONSET"

cat > "$ICONBUILD/gen.swift" << 'SWIFT'
import AppKit
let url = URL(fileURLWithPath: CommandLine.arguments[1])
let size = CGSize(width: 1024, height: 1024)
let img = NSImage(size: size)
img.lockFocus()
NSColor.white.setFill()
NSRect(origin: .zero, size: size).fill()
let a: [NSAttributedString.Key: Any] = [
    .font: NSFont.systemFont(ofSize: 640, weight: .bold),
    .foregroundColor: NSColor.black,
]
let as_ = NSAttributedString(string: "R", attributes: a)
let ts = as_.size()
as_.draw(at: NSPoint(x: (size.width - ts.width) / 2, y: (size.height - ts.height) / 2))
img.unlockFocus()
guard let t = img.tiffRepresentation, let b = NSBitmapImageRep(data: t), let p = b.representation(using: .png, properties: [:]) else { exit(1) }
try p.write(to: url)
SWIFT

xcrun swiftc "$ICONBUILD/gen.swift" -o "$ICONBUILD/genicon"
"$ICONBUILD/genicon" "$ICONSET/icon_1024.png"

for s in 16 32 64 128 256 512; do
    sips -z "$s" "$s" "$ICONSET/icon_1024.png" --out "$ICONSET/icon_${s}x${s}.png" &>/dev/null
done

cat > "$ICONSET/Contents.json" << 'JSON'
{"images":[{"size":"16x16","idiom":"mac","filename":"icon_16x16.png"},{"size":"16x16","idiom":"mac","scale":"2x","filename":"icon_32x32.png"},{"size":"32x32","idiom":"mac","filename":"icon_32x32.png"},{"size":"32x32","idiom":"mac","scale":"2x","filename":"icon_64x64.png"},{"size":"128x128","idiom":"mac","filename":"icon_128x128.png"},{"size":"128x128","idiom":"mac","scale":"2x","filename":"icon_256x256.png"},{"size":"256x256","idiom":"mac","filename":"icon_256x256.png"},{"size":"256x256","idiom":"mac","scale":"2x","filename":"icon_512x512.png"},{"size":"512x512","idiom":"mac","filename":"icon_512x512.png"},{"size":"512x512","idiom":"mac","scale":"2x","filename":"icon_1024.png"}],"info":{"author":"xcode","version":1}}
JSON

iconutil -c icns "$ICONSET" -o "$ICONDIR/AppIcon.icns" 2>/dev/null
rm -rf "$ICONBUILD"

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
