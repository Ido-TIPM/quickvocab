#!/bin/sh
# Make the downloadable release zips in dist/. Does not install or touch your own build.
# Universal (Apple Silicon + Intel), macOS 14+, ad-hoc signed so no personal certificate ships.
set -eu
cd "$(dirname "$0")"
VERSION=${1:?usage: ./package.sh 1.0.0}
OUT=dist/mac/QuickVocab.app
rm -rf dist
mkdir -p "$OUT/Contents/MacOS" "$OUT/Contents/Resources"
for A in arm64 x86_64; do
  swiftc -O -target "$A-apple-macos14.0" app/Core.swift app/Ocr.swift app/main.swift -o "dist/$A"
done
lipo -create dist/arm64 dist/x86_64 -output "$OUT/Contents/MacOS/QuickVocab"
"$OUT/Contents/MacOS/QuickVocab" --selftest
cp glossary/terms.json glossary/concepts.json "$OUT/Contents/Resources/"
cat > "$OUT/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>QuickVocab</string>
<key>CFBundleIdentifier</key><string>com.idocohen560.quickvocab</string>
<key>CFBundleName</key><string>QuickVocab</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
</dict></plist>
P
codesign --force --sign - "$OUT"
ditto -c -k --keepParent "$OUT" "dist/QuickVocab-$VERSION-mac.zip"
zip -qr "dist/QuickVocab-$VERSION-windows.zip" windows glossary LICENSE
echo "packaged: $(ls dist/*.zip)"
