# OpenSkydive · OpenAI Skydive 的开源替代方案（macOS）

[English](../README.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ 在 GitHub 上给 OpenSkydive 点个 Star，支持项目！](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive 主视觉，红衣跳伞者俯冲穿过云层](../docs/assets/openskydive.webp)](https://openskydive.run/zh/)

**[NATIVE macOS · Mac 预览版 ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
预览版采用本地签名，尚未通过 Apple 公证。

**先问「在哪儿改」，再说「帮我改」。** OpenSkydive 是面向 macOS 的 OpenAI Skydive 开源替代方案。原生 SwiftUI 客户端让你留在当前窗口，用语音或文字指挥 Mac，做到一半也能改口。

**[中文官网](https://openskydive.run/zh/)** · [在线体验](https://openskydive.run/zh/demo/) · [对标调研](../docs/skydive.md) · [产品需求](../docs/PRD.md) · [功能对比](https://openskydive.run/zh/openai-skydive/) · [查看源码](https://openskydive.run/zh/openai-skydive/#source) · [界面设计](../docs/design.md) · [技术架构](../docs/architecture.md)

网页提供三个预设任务，无需账号、API 密钥、麦克风或屏幕权限。

在 macOS 14 及以上系统可从源码[构建 Mac 预览版](../docs/mac.md#中文使用说明)。先离线练习改图，再配置 OpenRouter 密钥，用语音或文字请求屏幕引导，操作途中也能改口。

```sh
Scripts/package-app.sh
open Build/OpenSkydive.app
```

## 试试在执行途中改口

1. 打开[图表演示](https://openskydive.run/zh/demo/?task=chart#workspace)，把 **Action speed** 调到 **Deliberate**，给自己留出改口的时间。
2. 选择 **Use bars and move the legend below**。柱形一出现，马上选 **Put the legend on the right**。
3. 等六秒再看。柱形保留下来，图例仍在右侧。原先把图例移到下方的指令已经取消。

| 先找到图表类型按钮 | 保留柱形，只把图例移到右侧 |
| --- | --- |
| ![先找到图表类型按钮](../docs/assets/guide.webp) | ![保留柱形，只把图例移到右侧](../docs/assets/chart.webp) |
| **找到深色模式** | **起草邮件** |
| ![找到深色模式](../docs/assets/appearance.webp) | ![起草邮件](../docs/assets/mail.webp) |

### 再试两个场景

- [找到深色模式](https://openskydive.run/zh/demo/?task=theme#workspace)。助手先标出位置，设置保持原样。自己点 **Dark** 或选择 **Turn on dark mode**，只有网页里的桌面会变暗。
- [起草邮件](https://openskydive.run/zh/demo/?task=mail#workspace)。选择 **Draft in Mail**，再选 **Just the time and gear**，核对收件人和精简后的正文。点 **Keep draft** 或 **Send** 都只会结束演示，不会发信。

### 中途接管

点击羽翼图标，用英文关键词操作当前示例。图表里先输入 `bars`，再输入 `right`，外观用 `dark`，邮件先用 `draft` 再用 `gear`。语音状态为模拟，网页不会录音。

执行中把指针移进工作窗口即可接管。点 **Resume** 继续，点 **Stop** 结束。输入框为空时，一秒内连按两次 **Esc** 也能停止。

## 离线运行

下载仓库后，直接用浏览器打开 [docs/index.html](../docs/index.html) 即可离线体验，无需构建。

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## 和 OpenAI Skydive 有什么联系？

[OpenAI Skydive](https://openai.com/index/meet-skydive/) 支持通过语音或文字操作 Mac，并在执行过程中改变方向。图表和深色模式两个场景取自 [Mac 使用指南](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。[调研笔记](../docs/skydive.md)记录了官方交互、实机报道与我们的设计取舍。

| 能力 | 当前网页 | Mac 预览版 |
| --- | --- | --- |
| 屏幕引导 | 在示例窗口里标出控件 | 开启「只引导」，在当前窗口标出控件，由你决定是否点击。 |
| 语音和文字 | 输入状态切换、英文预设和关键词 | 按住快捷键说话，松开提交，也可打字纠正。语音在本机转写。 |
| 应用操作 | 在网页里修改图表、外观和草稿 | 随时暂停，继续前重新检查窗口，再执行支持的操作。 |
| 模型和隐私 | 不调用模型，不访问其他应用 | 可排除指定应用。视觉请求会把当前窗口截图发给 OpenRouter。 |

首版基于 [SayKuku](https://github.com/UllrAI/SayKuku) 改造悬浮窗、音频采集和快捷键。详见[改造方案](../docs/saykuku.md)、[权限设计](../docs/privacy.md)和[验收用例](../docs/testing.md)。

## 哪些数据会离开设备？

演示使用[本地状态机](../docs/prototype.js)、计时器和预设回复。输入的指令和邮件草稿只在当前页面处理。官网用 Umami [统计页面访问](../docs/privacy.md)，直接打开下载的 HTML 文件不会加载统计脚本。

## 开发进度

| 阶段 | 内容 |
| --- | --- |
| 已可体验 | 三个可离线运行的网页任务、[SwiftUI 界面设计](../docs/design.md)和[可复现的交互用例](../docs/testing.md) |
| 原生 Mac 预览版 | 窗口引导、本地语音识别、文字纠正和连续操作 |
| 内测计划 | 验证不同应用的兼容性、中途改口和测试邮箱的草稿交接 |

各阶段的发布条件见[里程碑与验收标准](../docs/PRD.md#milestones-and-release-gates)。

## 项目导航

[演示逻辑](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [验收用例](../docs/testing.md) · [官网开发](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/zh/)

## 参与贡献

欢迎用虚构数据[提交一个场景](https://github.com/UllrAI/OpenSkydive/issues/new)，写清你会在哪一步打断助手、怎样改口、哪些结果应该保留。[浏览全部文档](../docs/README.md)。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive 应用图标">
</picture>

[Apache 2.0 许可证](../LICENSE) · [品牌素材](../docs/assets/README.md) · 由 [UllrAI](https://github.com/UllrAI) 独立开发，与 OpenAI 无隶属关系。

想在 Mac 上用语音打字？试试 [SayKuku](https://github.com/UllrAI/SayKuku)。
