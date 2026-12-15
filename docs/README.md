# OpenSkydive documentation

[English](../README.md) · [简体中文](../README.zh-CN.md) · [繁體中文](../README.zh-TW.md) · [日本語](../README.ja.md) · [Interactive demo](https://ullrai.github.io/OpenSkydive/)

OpenSkydive is an open-source alternative to OpenAI Skydive in the design phase. Its first macOS client will adapt [SayKuku](https://github.com/UllrAI/SayKuku). The browser demo works with a fictional note. The native screens are SwiftUI renders.

| Start here | What you will find |
| --- | --- |
| [Product requirements](PRD.md) | Users, scope, milestones, measurable targets and open questions |
| [Interaction design](design.md) | English and Chinese Mac screens, browser screenshots, shortcuts and accessibility |
| [SayKuku adaptation](saykuku.md) | Pinned upstream source, reuse decisions, storage isolation and port order |
| [Native architecture](architecture.md) | Component, state and sequence diagrams, model contract and write ordering |
| [Privacy and safety](privacy.md) | Data inventory, permissions, failure cases and reporting |
| [Verification plan](testing.md) | Repeatable demo paths and proposed Mac release gates |
| [Visual assets](assets/README.md) | Icon, banner, social preview, image provenance and SwiftUI rendering |

## 中文导读

先看[中文首页设计](assets/home-zh.png)和[隐私设置](assets/privacy-zh.png)，再打开[交互演示](https://ullrai.github.io/OpenSkydive/)试试中途改口。网页使用固定示例，原生界面由 SwiftUI 绘制。当前没有可安装的 Mac 客户端。

首版计划基于 SayKuku 改造，保留快捷键、悬浮窗和试写区。用户选择一段文字，再用语音或键盘提出修改。助手先显示预览，用户确认后才允许替换一次。切换窗口、修改选区或重新发出指令都会让旧预览失效。详细边界见[改造清单](saykuku.md)和[验收用例](testing.md)。

## Contributing

Use [Issues](https://github.com/UllrAI/OpenSkydive/issues) for design feedback. Name the use case, affected screen or requirement, expected outcome and minimal synthetic example. For a pull request, keep the four README versions aligned, update related tests and regenerate affected screenshots. Run the demo locally and check relative links and diagrams on GitHub. Keep proposals labeled until a working build and verification evidence exist.
