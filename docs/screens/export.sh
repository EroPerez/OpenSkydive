#!/bin/sh
# Run from the repository root on macOS with Swift and cwebp installed.
set -eu
work=$(mktemp -d)
trap 'rm "$work"/*.png "$work/render" 2>/dev/null || true; rmdir "$work"' EXIT
swiftc -parse-as-library docs/screens/Render.swift -o "$work/render"
"$work/render" "$work"
for image in "$work"/*.png; do
    cwebp -quiet -q 93 -sharp_yuv "$image" -o "docs/assets/$(basename "$image" .png).webp"
done
