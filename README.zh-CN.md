# OpenSkydive · 面向 macOS 的 OpenAI Skydive 开源替代方案

[English](README.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md)

[![OpenSkydive 主视觉，红衣跳伞者俯冲穿过云层](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/)

**跟 Mac 说一声，做到一半也能改口。** OpenSkydive 是一个开源桌面 AI 助手项目。我们希望你能用语音或文字操作 Mac 上的应用，自己决定把哪些内容交给哪个模型，并在写入前看清具体改动。

**[在线体验原型](https://ullrai.github.io/OpenSkydive/)** · [产品需求](docs/PRD.md) · [界面设计](docs/design.md) · [技术架构](docs/architecture.md)

> **目前处于设计阶段。** 浏览器里可以试用预设的编辑流程，暂时没有可安装的 macOS 客户端。演示只使用示例文本，不读取屏幕、不打开麦克风，也不需要账号或 API 密钥。

## Mac 客户端界面预览

首版会基于 UllrAI 的开源语音应用 [SayKuku](https://github.com/UllrAI/SayKuku) 改造，保留 **Fn**、**Fn Fn** 和试写区。按住 Fn 说出指令，连按两次 Fn 让助手修改选中的文字。两种方式都能在写入前检查结果。

[![OpenSkydive 中文首页设计，包含语音输入、语音助手和试写区](docs/assets/home-zh.png)](docs/design.md)

*图为 SwiftUI 渲染的客户端设计预览。* [隐私设置](docs/assets/privacy-zh.png) · [SayKuku 改造方案](docs/saykuku.md) · [可编辑的 SwiftUI 源码](docs/screens/Render.swift)

## “等一下，只改最后两行。”

明早要去码头拍日出。你选中笔记里的三行字，让助手把它们改成待办清单。预览出现后你才发现，第一行写的是集合时间，应该保留原样。

[![OpenSkydive 交互原型，左边是选中的三行笔记，右边的预览只给后两行加了复选框](docs/assets/revision.webp)](https://ullrai.github.io/OpenSkydive/)

1. 打开[在线演示](https://ullrai.github.io/OpenSkydive/)，点 **Only the last two**（只改最后两行）。右侧预览会更新，左侧原文保持不变。
2. 点 **Apply edit**（应用修改）更新示例笔记，或按 **Esc** 放弃修改。
3. 点 **Try again**（再试一次），再点 **Simulate window switch**（模拟切换窗口）。旧预览随即失效，不能带到另一个窗口执行。

也可以把仓库下载到本地，用浏览器直接打开 [docs/index.html](docs/index.html)，离线体验，无需编译。

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## OpenSkydive 和 OpenAI Skydive 有什么区别？

[OpenAI 发布的 Skydive](https://openai.com/index/meet-skydive/) 让你在 Mac 版 ChatGPT 里用语音或文字操作应用，也可以[中途调整指令或停止任务](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。OpenSkydive 想把这种交互方式带到开源社区。第一步先解决一个具体问题。即使你中途改口、换了窗口，助手还能保证只改你刚刚确认的那段文字吗？

| 你关心的事 | Mac 客户端设计目标 | 当前浏览器原型 |
| --- | --- | --- |
| 它能看到什么？ | 你的指令，以及受支持编辑器里的选中文本 | 示例笔记里的三行字 |
| 怎么改口？ | 打字或按住说话，新指令会让旧预览失效 | 在两条预设指令之间切换 |
| 用哪个模型？ | 可选本地模型，或用自己的密钥接入云端服务 | 不调用模型 |
| 谁决定是否写入？ | 你确认一次替换，客户端写入前再次核对目标 | 应用、停止或模拟切换窗口 |

## 接下来做什么？

- **原生文本编辑**。先在测试编辑器里跑通文字指令、预览、单次替换和结果核对。选区变化时停止写入。
- **语音与模型选择**。增加本机语音转写、中途改口和可选的云端推理。云服务商可能按用量收费。
- **屏幕引导**。探索在指定窗口里标出控件的位置。扩大桌面操作范围之前，单独评审权限和隐私。

## 一起参与

从[文档导航](docs/README.md)、[隐私边界](docs/privacy.md)或[验收用例](docs/testing.md)开始。我们尤其想知道哪些情况下助手应该停下来。欢迎用虚构数据写出场景和期望结果，[提交 Issue](https://github.com/UllrAI/OpenSkydive/issues/new)。请勿附带真实屏幕截图、录音或密钥。

<img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive 应用图标">

[Apache 2.0 许可证](LICENSE) · [品牌素材](docs/assets/README.md) · [UllrAI](https://github.com/UllrAI) 独立开源项目，与 OpenAI 无隶属或合作关系。
