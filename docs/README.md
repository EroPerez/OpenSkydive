# OpenSkydive documentation

[English](../README.md) · [简体中文](../readme/README.zh-CN.md) · [繁體中文](../readme/README.zh-TW.md) · [日本語](../readme/README.ja.md) · [한국어](../readme/README.ko.md)<br>
[Deutsch](../readme/README.de.md) · [Français](../readme/README.fr.md) · [Español](../readme/README.es.md) · [Português (Brasil)](../readme/README.pt-BR.md) · [Italiano](../readme/README.it.md) · [Nederlands](../readme/README.nl.md)<br>
[Bahasa Indonesia](../readme/README.id.md) · [Tiếng Việt](../readme/README.vi.md) · [Türkçe](../readme/README.tr.md) · [Русский](../readme/README.ru.md) · [العربية](../readme/README.ar.md)

[Interactive demo](https://openskydive.run/demo/)

OpenSkydive is an open-source alternative to OpenAI Skydive in the design phase. Its first macOS client will adapt [SayKuku](https://github.com/UllrAI/SayKuku). The browser prototype covers chart editing, appearance and a Notes to Mail workflow. The native screens are SwiftUI renders.

| Start here | What you will find |
| --- | --- |
| [Skydive research](skydive.md) | Official control states, field reports and design decisions in Chinese |
| [Product requirements](PRD.md) | Users, scope, milestones, measurable targets and open questions |
| [Interaction design](design.md) | English and Chinese Mac screens, browser screenshots, shortcuts and accessibility |
| [SayKuku adaptation](saykuku.md) | Pinned upstream source, reuse decisions, storage isolation and port order |
| [Native architecture](architecture.md) | Component, state and sequence diagrams, model contract and write ordering |
| [Privacy and safety](privacy.md) | Data inventory, permissions, failure cases and reporting |
| [Verification plan](testing.md) | Repeatable demo paths and proposed Mac release gates |
| [Visual assets](assets/README.md) | Icon, banner, social preview, image provenance and SwiftUI rendering |

## 中文导读

先看[中文首页设计](assets/home-zh.webp)和[隐私设置](assets/privacy-zh.webp)，再打开[交互演示](https://openskydive.run/zh/demo/)试试中途改口。网页使用固定示例，原生界面由 SwiftUI 绘制。当前没有可安装的 Mac 客户端。

[调研笔记](skydive.md)逐项对照了官方教程、帮助页和现场报道。首版计划基于 SayKuku 的悬浮窗、快捷键和语音采集改造。用户在当前应用里问路、要求执行，或中途改口。网页可试用图表、深色模式和起草邮件三个场景。详细边界见[改造清单](saykuku.md)和[验收用例](testing.md)。

## Contributing

Use [Issues](https://github.com/UllrAI/OpenSkydive/issues) for design feedback. Name the use case, affected screen or requirement, expected outcome and minimal synthetic example. For a pull request, keep all README versions aligned, update related tests and regenerate affected screenshots. Run the demo locally and check relative links and diagrams on GitHub. Keep proposals labeled until a working build and verification evidence exist.
