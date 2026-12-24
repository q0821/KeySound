#!/bin/bash
# Convert the 1024 px transparent artwork to macOS icon representations.
set -euo pipefail
cd "$(dirname "$0")/.."
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
icons="$dir/AppIcon.iconset"
mkdir "$icons"
for points in 16 32 128 256 512; do
  for scale in 1 2; do
    size=$((points * scale))
    suffix=""
    if [[ "$scale" == 2 ]]; then suffix="@2x"; fi
    sips -z "$size" "$size" Artwork/KeySound.png --out "$icons/icon_${points}x${points}${suffix}.png" >/dev/null
  done
done
# Wrap the PNGs directly so a headless build does not need IconServices.
perl - "$icons" "$1" <<'PERL'
use strict;
use warnings;
my ($dir, $out) = @ARGV;
my $body = '';
for my $pair ([16,'icp4','ic11'],[32,'icp5','ic12'],[128,'ic07','ic13'],[256,'ic08','ic14'],[512,'ic09','ic10']) {
    my ($size, @types) = @$pair;
    for my $i (0,1) {
        my $suffix = $i ? '@2x' : '';
        open my $fh, '<:raw', "$dir/icon_${size}x${size}$suffix.png" or die $!;
        local $/;
        my $png = <$fh>;
        $body .= pack('a4N', $types[$i], length($png)+8) . $png;
    }
}
open my $dst, '>:raw', $out or die $!;
print $dst pack('a4N','icns',length($body)+8), $body;
close $dst or die $!;
PERL
