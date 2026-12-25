#!/bin/sh
# Builds the iPhone-framed Mac preview. Needs only the Xcode Command Line Tools (macOS 15+).
# Usage: ios/MacPreview/build.sh [--open]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
stage="$here/.build/stage"
app="$here/.build/SplitConcept-Mac.app"

rm -rf "$stage/Sources"
mkdir -p "$stage/Sources/SplitConcept"
cp "$here"/PhoneKit.swift "$here"/PhoneFrame.swift "$stage/Sources/SplitConcept/"
python3 "$here/adapt.py" "$here/../SplitConcept" "$stage/Sources/SplitConcept"

cat > "$stage/Package.swift" <<'SWIFT'
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SplitConcept",
    platforms: [.macOS(.v15)],
    dependencies: [.package(path: "../../../TripLedger")],
    targets: [.executableTarget(name: "SplitConcept", dependencies: ["TripLedger"])]
)
SWIFT
swift build -c release --package-path "$stage"

rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$stage/.build/release/SplitConcept" "$app/Contents/MacOS/"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>SplitConcept</string>
<key>CFBundleIdentifier</key><string>com.example.splitconcept.macpreview</string>
<key>CFBundleName</key><string>Split Concept</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
xattr -cr "$app"
codesign --force -s - "$app"
echo "Built $app"
if [ "${1:-}" = "--open" ]; then open "$app"; fi
