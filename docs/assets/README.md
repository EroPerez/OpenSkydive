# OpenSkydive visual assets

[Design guide](../design.md) · [Source repository](https://github.com/UllrAI/OpenSkydive)

<img src="icon.webp" alt="Dark wing on ivory" width="96"> <img src="icon-dark.webp" alt="Ivory wing on midnight" width="96">

The two long strokes echo the diver’s trails on the banner. The shorter orange stroke holds its color in both appearances. Preserve the gaps at small sizes. The app and compact control share the same silhouette.

| File | Use |
| --- | --- |
| [Adaptive SVG](icon.svg) | Web header and favicon, follows the system appearance |
| [Light](icon.png) · [Dark](icon-dark.png) | 1024 px square artwork before platform masks |
| [Light small](icon.webp) · [Dark small](icon-dark.webp) | 128 px, for the compact control and README |
| [Banner](openskydive.webp) · [Social preview](openskydive-social.jpg) | Panoramic README illustration and 1280 × 640 share card |
| [Wallpaper](ridge.webp) · [Pier](harbor.webp) | Desktop background and Notes photograph |
| [English](home.webp) · [中文](home-zh.webp) · [Dark](home-dark.webp) · [深色](home-zh-dark.webp) | Notes and Mail, 2240 × 1384 |
| [English](overlay.webp) · [中文](overlay-zh.webp) · [Dark](overlay-dark.webp) · [深色](overlay-zh-dark.webp) | Three control states, 1000 × 820 |
| [English](privacy.webp) · [中文](privacy-zh.webp) · [Dark](privacy-dark.webp) · [深色](privacy-zh-dark.webp) | Permissions, 2240 × 1384 |
| [Guide](guide.webp) · [Chart](chart.webp) · [Appearance](appearance.webp) · [Mail](mail.webp) | Website demo captures at 2× |

The four browser captures use the [website sky](../../site/public/sky.webp), generated from the project banner with OpenAI ImageGen. The icon is a custom vector drawing. The banner, social artwork, wallpaper and pier were created with OpenAI image generation. The SwiftUI studies use fictional material. They do not represent a released app.

## Reproduce the screens

From the repository root, export the icon using librsvg and cwebp. On macOS with Swift and cwebp, regenerate the twelve [SwiftUI studies](../screens/Render.swift). The live preview follows the Mac appearance unless overridden by `--light` or `--dark`.

```sh
sh docs/screens/export-icon.sh
sh docs/screens/export.sh
work=$(mktemp -d)
swiftc -parse-as-library docs/screens/Render.swift -o "$work/render"
"$work/render" --preview --overlay --zh
rm "$work/render"
rmdir "$work"
```

Omit `--overlay` for Notes and Mail or replace it with `--privacy` for permissions. Omit `--zh` for English. Live glass requires macOS 26 or later. Exports use translucent fills and a fine rim.

For [browser screenshots](https://openskydive.run/demo/), use a 1120 × 640 desktop surface at 2× with square outer corners. Capture the initial chart, the revised legend on the right, dark appearance after the request and the shortened email at review. Use the light appearance for the other three scenes.
