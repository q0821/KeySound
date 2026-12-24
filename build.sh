#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
# Stage outside synced folders. Finder metadata added by file providers can break signing.
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
app="$stage/KeySound.app"
mkdir -p "$app/Contents/MacOS" .build/cache
export CLANG_MODULE_CACHE_PATH="$PWD/.build/cache"
mkdir -p "$app/Contents/Resources"
res="$app/Contents/Resources"
cp Resources/*.deflate "$res/"
./Tools/icon.sh "$res/AppIcon.icns"
cp LICENSE "$res/LICENSE.txt"
cp -R Resources/en.lproj Resources/zh-Hant.lproj "$res/"
cp Resources/CREDITS.txt "$res/zh-Hant.lproj/CREDITS.txt"
plutil -lint "$res"/*.lproj/*.strings
cp Info.plist "$app/Contents/"
plutil -lint Info.plist
embedded="$stage/Embedded.swift"
if [[ -f .build/creatures.wav ]]; then
  python3 Tools/embed.py .build/creatures.wav "$embedded"
else
  echo 'enum Embedded { static let data = "" }' > "$embedded"
fi
bins=()
for arch in ${ARCHS:-$(uname -m)}; do
  xcrun swiftc -swift-version 5 -O -target "$arch-apple-macos13.0" Sources/*.swift "$embedded" -o ".build/KeySound-$arch"
  bins+=(".build/KeySound-$arch")
done
xcrun lipo -create "${bins[@]}" -output "$app/Contents/MacOS/KeySound"
codesign --force --options runtime --sign "${CODE_SIGN_IDENTITY:--}" "$app"
codesign --verify --strict "$app"
"$app/Contents/MacOS/KeySound" --self-test
ditto -c -k --keepParent --norsrc "$app" .build/KeySound.zip
# Replace the generated bundle instead of merging stale resources from earlier builds.
if [[ -e .build/KeySound.app ]]; then
  mv .build/KeySound.app "$stage/previous.app"
fi
ditto --norsrc "$app" .build/KeySound.app
xattr -d com.apple.FinderInfo .build/KeySound.app 2>/dev/null || true
echo "Built .build/KeySound.app and .build/KeySound.zip"
