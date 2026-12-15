# OpenSkydive · OpenAI Skydive 的开源替代方案（macOS）

[English](README.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)

[![OpenSkydive 主视觉，红衣跳伞者俯冲穿过云层](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/)

**先问「在哪儿改」，再说「帮我改」。** OpenSkydive 是一款为 macOS 设计的开源桌面 AI 助手。我们希望你能一边看着手头的应用，一边用语音或文字指挥 Mac，做到一半也能改口。

**[中文官网](https://ullrai.github.io/OpenSkydive/zh/)** · [在线体验](https://ullrai.github.io/OpenSkydive/#workspace) · [对标调研](docs/skydive.md) · [产品需求](docs/PRD.md) · [界面设计](docs/design.md) · [技术架构](docs/architecture.md)

网页提供三个预设任务，无需账号、API 密钥、麦克风或屏幕权限。原生 Mac 客户端处于设计阶段，暂未发布安装包。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-zh-dark.webp">
  <img src="docs/assets/home-zh.webp" alt="OpenSkydive 在备忘录和邮件窗口上方显示聆听状态，发送前可核对草稿">
</picture>

[浅色界面](docs/assets/home-zh.webp) · [深色界面](docs/assets/home-zh-dark.webp) · [语音和输入状态](docs/assets/overlay-zh.webp)

## 试试在执行途中改口

打开 **Edit a chart**，让助手把折线图改成柱形图，图例放在下方。看到柱形出现，马上选 **Put the legend on the right**。图例会移到右侧，已改好的柱形保留下来。

| 先问图表类型在哪儿改 | 再把图例移到右侧 |
| --- | --- |
| ![助手直接标出图表类型按钮](docs/assets/guide.webp) | ![保留柱形，图例改到右侧](docs/assets/chart.webp) |

- **Find dark mode** 会先圈出深色模式。可以自己点，也可以让助手打开。
- **Draft an email** 把备忘录里的拍摄计划写进邮件。再补一句「只保留时间和器材」，核对草稿。网页不会发信。
- **随时接管**。把鼠标移进工作窗口即可暂停，点 Resume 继续。点停止键结束任务。点悬浮图标可以输入英文短指令，例如 right 或 clear。

下载仓库后，直接用浏览器打开 [docs/index.html](docs/index.html) 即可离线体验，无需构建。

## 和 OpenAI Skydive 有什么联系？

[OpenAI Skydive](https://openai.com/index/meet-skydive/) 支持通过语音或文字操作 Mac，并在执行过程中改变方向。图表和深色模式两个场景取自 [Mac 使用指南](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。[调研笔记](docs/skydive.md)记录了官方交互、实机报道与我们的设计取舍。

| 能力 | 当前网页 | 原生客户端计划 |
| --- | --- | --- |
| 屏幕引导 | 在示例窗口里标出控件 | 识别已授权屏幕上的控件 |
| 语音和文字 | 输入状态切换、英文预设和关键词 | 同一会话中持续接收语音和文字纠正 |
| 应用操作 | 在网页里修改图表、外观和草稿 | 在支持的应用间点击、滚动、键入并核验结果 |
| 模型和隐私 | 不调用模型，不访问其他应用 | 自选模型服务，明确数据范围，对外发送前确认 |

首版计划基于 [SayKuku](https://github.com/UllrAI/SayKuku) 改造悬浮窗、音频采集和快捷键。详见[改造方案](docs/saykuku.md)、[权限设计](docs/privacy.md)和[验收用例](docs/testing.md)。

## 参与贡献

欢迎用虚构数据[提交一个场景](https://github.com/UllrAI/OpenSkydive/issues/new)，写清你会在哪一步打断助手、怎样改口、哪些结果应该保留。[浏览全部文档](docs/README.md)。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive 应用图标">
</picture>

[Apache 2.0 许可证](LICENSE) · [品牌素材](docs/assets/README.md) · 由 [UllrAI](https://github.com/UllrAI) 独立开发，与 OpenAI 无隶属关系。
