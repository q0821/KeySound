#!/bin/bash
# Prepare an Xcode Organizer archive for Developer ID direct distribution.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodegen >/dev/null || { echo "Install XcodeGen first." >&2; exit 1; }
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
plist=/usr/libexec/PlistBuddy
name=$("$plist" -c "Print :CFBundleExecutable" Info.plist)
version=$("$plist" -c "Print :CFBundleShortVersionString" Info.plist)
bundle=$("$plist" -c "Print :CFBundleIdentifier" Info.plist)
mkdir -p .build "$stage/Assets/zh-Hant.lproj"
out=${ARCHIVE_PATH:-"$PWD/.build/$name-$version.xcarchive"}
[[ ! -e "$out" ]] || { echo "Archive already exists: $out" >&2; exit 1; }
cp -R Sources Info.plist "$stage/"
cp -R Resources/*.lproj "$stage/Assets/"
cp Resources/*.deflate "$stage/Assets/"
./Tools/icon.sh "$stage/Assets/AppIcon.icns"
cp Resources/CREDITS.txt "$stage/Assets/zh-Hant.lproj/"
cp LICENSE "$stage/Assets/LICENSE.txt"
if [[ -f .build/creatures.wav ]]; then
  python3 Tools/embed.py .build/creatures.wav "$stage/Sources/Embedded.swift"
else
  echo 'enum Embedded { static let data = "" }' > "$stage/Sources/Embedded.swift"
fi
cat > "$stage/project.yml" <<YAML
name: $name
options:
  developmentLanguage: en
targets:
  $name:
    type: application
    platform: macOS
    deploymentTarget: "13.0"
    sources:
      - Sources
      - Assets
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: $bundle
        INFOPLIST_FILE: Info.plist
        SWIFT_VERSION: "5.0"
        ENABLE_HARDENED_RUNTIME: YES
        ENABLE_APP_SANDBOX: NO
        CODE_SIGN_IDENTITY: "-"
        CODE_SIGN_STYLE: Manual
        SKIP_INSTALL: NO
        ONLY_ACTIVE_ARCH: NO
        ARCHS: "arm64 x86_64"
    scheme:
      configVariants: []
YAML
(
  cd "$stage"
  xcodegen generate
  xcodebuild -quiet -project "$name.xcodeproj" -scheme "$name" -configuration Release \
    -destination 'generic/platform=macOS' -derivedDataPath "$stage/Derived" \
    -archivePath "$stage/$name.xcarchive" archive
  app="$stage/$name.xcarchive/Products/Applications/$name.app"
  codesign --verify --strict --all-architectures "$app"
  codesign -dv --verbose=4 "$app" 2>&1 | grep 'flags=.*runtime'
  xcrun lipo "$app/Contents/MacOS/$name" -verify_arch arm64
  xcrun lipo "$app/Contents/MacOS/$name" -verify_arch x86_64
  for language in en zh-Hant; do
    "$app/Contents/MacOS/$name" --self-test -AppleLanguages "($language)"
  done
)
# Keep a metadata-free copy for synced folders that reattach FinderInfo.
ditto -c -k --keepParent --norsrc "$stage/$name.xcarchive" "$out.zip"
ditto --norsrc "$stage/$name.xcarchive" "$out"
# A synced destination can add Finder metadata to the new bundle.
dest="$out/Products/Applications/$name.app"
xattr -d com.apple.FinderInfo "$dest" 2>/dev/null || true
codesign --verify --strict --all-architectures "$dest"
echo "Prepared for Xcode Organizer (not yet notarized): $out"
