#!/bin/sh
# Build, self-test and install to ~/Applications.
set -eu
cd "$(dirname "$0")"
APP=build/QuickVocab.app
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O app/Core.swift app/main.swift -o "$APP/Contents/MacOS/QuickVocab"
"$APP/Contents/MacOS/QuickVocab" --selftest
cp glossary/terms.json "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>QuickVocab</string>
<key>CFBundleIdentifier</key><string>com.idocohen560.quickvocab</string>
<key>CFBundleName</key><string>QuickVocab</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
# shortcut: ad-hoc signature, so macOS may ask for Accessibility again after a rebuild; use a signing identity if that annoys.
codesign --force --sign - "$APP"
mkdir -p "$HOME/Applications"
rm -rf "$HOME/Applications/QuickVocab.app"
cp -R "$APP" "$HOME/Applications/"
echo "installed: $HOME/Applications/QuickVocab.app"
