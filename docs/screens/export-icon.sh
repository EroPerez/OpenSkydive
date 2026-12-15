#!/bin/sh
# Run from the repository root with librsvg and cwebp installed.
set -eu
work=$(mktemp -d)
trap 'rm -f "$work/theme.css" "$work/small.png"; rmdir "$work"' EXIT
source=docs/assets/icon.svg
for suffix in '' '-dark'; do
    if [ -n "$suffix" ]; then
        sed -n '/@media (prefers-color-scheme: dark)/,/^    }/ { /fill:/p; }' "$source" > "$work/theme.css"
    else
        : > "$work/theme.css"
    fi
    rsvg-convert -s "$work/theme.css" -w 1024 "$source" -o "docs/assets/icon$suffix.png"
    rsvg-convert -s "$work/theme.css" -w 128 "$source" -o "$work/small.png"
    cwebp -quiet -lossless "$work/small.png" -o "docs/assets/icon$suffix.webp"
done
