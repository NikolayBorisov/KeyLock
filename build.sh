#!/bin/bash
set -e

APP_NAME="KeyLock"
BUNDLE_ID="com.local.keylock"
# Code signing certificate to use if it's in the keychain; otherwise the app is signed ad hoc.
# With a certificate, the macOS privacy permission survives rebuilds.
SIGN_IDENTITY="${SIGN_IDENTITY:-win.conn.apps}"

echo "=== 1. Generating Master Icon ==="
swift render_icon.swift

echo "=== 2. Creating Icon Set ==="
mkdir -p ${APP_NAME}.iconset
sips -z 16 16     base.png --out ${APP_NAME}.iconset/icon_16x16.png > /dev/null
sips -z 32 32     base.png --out ${APP_NAME}.iconset/icon_16x16@2x.png > /dev/null
sips -z 32 32     base.png --out ${APP_NAME}.iconset/icon_32x32.png > /dev/null
sips -z 64 64     base.png --out ${APP_NAME}.iconset/icon_32x32@2x.png > /dev/null
sips -z 128 128   base.png --out ${APP_NAME}.iconset/icon_128x128.png > /dev/null
sips -z 256 256   base.png --out ${APP_NAME}.iconset/icon_128x128@2x.png > /dev/null
sips -z 256 256   base.png --out ${APP_NAME}.iconset/icon_256x256.png > /dev/null
sips -z 512 512   base.png --out ${APP_NAME}.iconset/icon_256x256@2x.png > /dev/null
sips -z 512 512   base.png --out ${APP_NAME}.iconset/icon_512x512.png > /dev/null
cp base.png ${APP_NAME}.iconset/icon_512x512@2x.png

iconutil -c icns ${APP_NAME}.iconset -o AppIcon.icns
rm -rf ${APP_NAME}.iconset base.png

echo "=== 3. Compiling Binary ==="
swiftc -O main.swift -o ${APP_NAME}

echo "=== 4. Packaging Application Bundle ==="
rm -rf ${APP_NAME}.app
mkdir -p ${APP_NAME}.app/Contents/MacOS
mkdir -p ${APP_NAME}.app/Contents/Resources

mv ${APP_NAME} ${APP_NAME}.app/Contents/MacOS/
mv AppIcon.icns ${APP_NAME}.app/Contents/Resources/

echo "=== 5. Creating Info.plist ==="
cat <<EOF > ${APP_NAME}.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleName</key>
    <string>KeyLock</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>CFBundleIconFile</key>
    <string>AppIcon.icns</string>
</dict>
</plist>
EOF

echo "=== 6. Signing Application Bundle ==="
touch ${APP_NAME}.app
if security find-identity -p codesigning | grep -qF "\"${SIGN_IDENTITY}\""; then
    echo "Signing with certificate: ${SIGN_IDENTITY}"
    codesign --force --deep --sign "${SIGN_IDENTITY}" ${APP_NAME}.app
else
    echo "Certificate '${SIGN_IDENTITY}' not found, signing ad hoc (macOS will need the permission granted again)"
    codesign --force --deep --sign - ${APP_NAME}.app
fi

echo "=== 7. Registering App Services ==="
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -r ${APP_NAME}.app

echo "=== Done! Launching KeyLock.app (locks the keyboard; use the menu bar icon to unlock) ==="
open ${APP_NAME}.app
