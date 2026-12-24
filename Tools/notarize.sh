#!/bin/bash
# Submit a fresh local archive with Developer ID, or verify an Xcode-notarized export.
set -euo pipefail
cd "$(dirname "$0")/.."
plist=/usr/libexec/PlistBuddy
name=$("$plist" -c "Print :CFBundleExecutable" Info.plist)
version=$("$plist" -c "Print :CFBundleShortVersionString" Info.plist)
id=$("$plist" -c "Print :CFBundleIdentifier" Info.plist)
dir="$PWD/.build/distribution"
out="$dir/$name-$version-notarized.zip"
mkdir -p "$dir"
[[ ! -e "$out" ]] || { echo "Output already exists: $out" >&2; exit 1; }
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
app="$stage/$name.app"
verify() {
  local target=$1
  [[ $("$plist" -c "Print :CFBundleIdentifier" "$target/Contents/Info.plist") == "$id" ]]
  [[ $("$plist" -c "Print :CFBundleShortVersionString" "$target/Contents/Info.plist") == "$version" ]]
  xcrun lipo "$target/Contents/MacOS/$name" -verify_arch arm64
  xcrun lipo "$target/Contents/MacOS/$name" -verify_arch x86_64
  codesign --verify --strict --all-architectures "$target"
  local arch signing
  for arch in arm64 x86_64; do
    signing=$(codesign -d --arch "$arch" --verbose=4 "$target" 2>&1)
    grep -q '^Authority=Developer ID Application:' <<<"$signing" || { echo "Developer ID Application signature required" >&2; return 1; }
    grep -q '^Timestamp=' <<<"$signing" || { echo "Secure timestamp missing" >&2; return 1; }
    grep -q 'flags=.*runtime' <<<"$signing" || { echo "Hardened Runtime missing" >&2; return 1; }
  done
}
case "${1:-}" in
  --export)
    [[ $# == 2 && -d "$2/Contents" ]] || { echo "Supply the notarized .app path" >&2; exit 1; }
    ditto --norsrc "$2" "$app"
    verify "$app"
    ;;
  --submit)
    profile=${NOTARY_PROFILE:-$name}
    identity=${CODE_SIGN_IDENTITY:-}
    [[ -n "$identity" && "$identity" != "-" ]] || { echo "Select a Developer ID Application certificate in CODE_SIGN_IDENTITY" >&2; exit 1; }
    archive=${ARCHIVE_PATH:-"$PWD/.build/$name-$version.xcarchive"}
    src="$archive/Products/Applications/$name.app"
    [[ -d "$src" ]] || { echo "Run Tools/archive.sh first" >&2; exit 1; }
    ditto --norsrc "$src" "$app"
    codesign --force --options runtime --timestamp --sign "$identity" "$app"
    verify "$app"
    ditto -c -k --keepParent --sequesterRsrc "$app" "$stage/submission.zip"
    receipt="$dir/submission-$(date +%Y%m%d-%H%M%S).json"
    xcrun notarytool submit "$stage/submission.zip" --keychain-profile "$profile" --wait --output-format json > "$receipt"
    submission=$(plutil -extract id raw "$receipt")
    if [[ $(plutil -extract status raw "$receipt") != Accepted ]]; then
      xcrun notarytool log "$submission" --keychain-profile "$profile" "$dir/$submission.json"
      echo "Not accepted. Review $dir/$submission.json" >&2
      exit 1
    fi
    xcrun stapler staple "$app"
    ;;
  *) echo "Usage: Tools/notarize.sh --submit | --export /absolute/path/to/$name.app" >&2; exit 2 ;;
esac
ditto -c -k --keepParent --sequesterRsrc "$app" "$stage/final.zip"
ditto -x -k "$stage/final.zip" "$stage/check"
final="$stage/check/$name.app"
verify "$final"
xcrun stapler validate "$final"
spctl --assess --type execute --verbose=4 "$final"
if command -v syspolicy_check >/dev/null; then syspolicy_check distribution "$final"; fi
for language in en zh-Hant; do
  "$final/Contents/MacOS/$name" --self-test -AppleLanguages "($language)"
done
mv "$stage/final.zip" "$out"
shasum -a 256 "$out"
