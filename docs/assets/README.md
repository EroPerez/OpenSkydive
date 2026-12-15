# OpenSkydive visual assets

[Design guide](../design.md) · [Source repository](https://github.com/UllrAI/OpenSkydive)

<img src="icon.webp" alt="Red-suited skydiver against an ultramarine sky" width="96">

| File | Use |
| --- | --- |
| [App artwork](icon.png) · [small icon](icon.webp) | 1024 px square master and 128 px web version. Use the square source for platform masks. |
| [README banner](openskydive.webp) | Panoramic wordmark, 3:1. Preserve the space between the name and the diver. |
| [Social preview](openskydive-social.jpg) | 1280 × 640 GitHub and Open Graph card |
| [Home](home.png) · [首页](home-zh.png) | SwiftUI Quick Start studies, 2000 × 1360 |
| [Privacy](privacy.png) · [隐私](privacy-zh.png) | SwiftUI Privacy studies, 2000 × 1360 |
| [Review](review.webp) · [Correction](revision.webp) · [Applied](applied.webp) · [Blocked](blocked.webp) | 2× captures of the browser prototype |

The banner, icon and share artwork were created with OpenAI image generation for this project. The design studies use the layout of [SayKuku](../saykuku.md) as a reference. No screenshot represents a released native client. All examples use fictional text.

## Reproduce the screens

From the repository root on a Mac with SwiftUI and the Swift compiler, run the following. This overwrites the four native preview PNGs with renders of the [design source](../screens/Render.swift). Font rasterization may vary across macOS versions.

```sh
work=$(mktemp -d)
swiftc -parse-as-library docs/screens/Render.swift -o "$work/render" && "$work/render"
rm -f "$work/render"
rmdir "$work"
```

For the browser captures, open [the local prototype](../index.html) at a 1120 px viewport width and 2× display scale. Capture the scene only, with square outer corners. Use the initial state, then **Only the last two**, then **Apply edit**. Reset and choose **Simulate window switch** for the blocked state. Keep the prototype label visible.
