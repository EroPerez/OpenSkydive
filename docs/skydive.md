# Skydive 的界面与交互调研

2026 年 12 月 15 日 · [交互原型](https://ullrai.github.io/OpenSkydive/) · [设计稿](design.md) · [需求](PRD.md)

**用户一直在看自己的工作。** [发布文章](https://openai.com/index/meet-skydive/)把语音、键盘、屏幕反馈和执行放在同一个循环里。把它画成「任务侧栏 + 内容 + 对话」有三个问题。用户要在两处核对同一份内容，聊天记录抢走操作空间，而且很难看出助手此刻究竟在听、在做，还是在等确认。

## 从打开到停止

下表按[官方交互教程](https://learn.chatgpt.com/docs/features/skydive)逐步观察界面，再用 [Mac 使用指南](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)核对按键和边界。右栏是 OpenSkydive 的设计决定。下方图片均为本项目制作。

| 时刻 | Skydive 的表现 | OpenSkydive 的处理 |
| --- | --- | --- |
| 唤起 | 首次从 ChatGPT 头像旁进入，也能从 Dock 或快捷键打开。顶端居中，可拖到两角。 | 独立 Mac 客户端从菜单栏或 Dock 进入。网页支持拖动圆球，⌃Space 收起或恢复，系统可能先拦截快捷键。 |
| 准备输入 | 浮动输入条右侧有麦克风，连接后能边听边打字。 | 语音接通时点圆球可展开输入。点波形断开语音，保留输入框，麦克风可以重新连接。 |
| 聆听与工作 | 小球下方有独立状态条和停止键。动作可以在话说完前开始。 | 仅显示图标、状态和方形停止键。执行图表改动期间仍可更改第二步。网页的时序由本地计时器驱动。 |
| 问路 | 可在当前应用上画圈、画箭头、写字，也能按要求改标注颜色或清除。 | 在图表按钮或深色选项旁直接标注。× 或输入 clear 清除。自定义绘图和颜色留给原生实现。 |
| 指挥 | 说话或输入可以更改进行中的任务，⌘D 切换输入方式。 | 改图例时保留已改好的柱形。切换到打字不重置进度。 |
| 接管 | 移动鼠标或在其他应用输入可暂停，停手后可能继续。 | 网页移入工作窗口时暂停，需点 Resume。原生版恢复前还要核对目标。 |
| 停止 | 帮助页区分停止任务、断开语音、收起窗口和退出。输入框中 Esc 可能先清空草稿。 | Stop 或一秒内双击 Esc 取消后续动作。断开语音单独操作。收起时暂停，待发送的确认失效。 |

![OpenSkydive 的紧凑聆听、展开输入、断开语音三种状态](assets/overlay-zh.webp)

## 三个预设怎么验收

1. **在幻灯片里改图。** 采用[帮助页中的图表例子](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。先指出图表类型。接着改成柱形，把图例放下方。执行中改口要求靠右。等待旧动作的截止时间，图例应仍在右边。这能分辨系统是否真的接受了新的指令。
2. **在系统设置中找深色模式。** 同一帮助页把「在哪」和「帮我打开」分成两次请求。第一句只能改变屏幕标注，第二句才改变外观。可以直接点击被圈出的控件。
3. **从备忘录起草邮件。** [MacStories 的现场报道](https://www.macstories.net/stories/openais-skydive-redefines-computer-use-again/)记录了说到一半已进入撰写窗口的例子。这里的拍摄计划、Maya、保留草稿和发送确认都是本项目的设计。真实客户端须再次核对收件人及正文，网页不会发信。

| 指出控件 | 保留柱形，只改图例 |
| --- | --- |
| ![标记图表类型](assets/guide.webp) | ![修改后的图例](assets/chart.webp) |

## 其他证据和差异

- [MacStories](https://www.macstories.net/stories/openais-skydive-redefines-computer-use-again/)还记录了在 Photo Booth 画面上实时记分，以及口述尚未结束就打开快捷指令编辑器。这要求标注能跟随目标移动，也要求执行与收音能并行。摄像头记分和任意应用自动化目前没有在网页中实现。
- [实机分帧记录](https://www.ayautomate.com/blog/openai-skydive)中，状态先从聆听切到工作，内容随后逐步出现。这个观察用于决定反馈顺序，无法据此推定稳定延迟。[Axios 的报道](https://www.axios.com/2026/12/14/openai-skydive-speech-computing)也讨论了说话过程中改变方向的体验。
- [官方教程的设置面板](https://learn.chatgpt.com/docs/features/skydive)还涉及自定义指令、键盘焦点、记忆重置和模型速度。[帮助页](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)将操作速度与模型速度分开，也说明了静默聆听的用量、过半时的确认和额度耗尽的处理。网页只调动作间隔。原生版使用所选模型服务自己的用量与计费规则。
- [MailX](https://github.com/GuqierMcl/MailX)提供材质和明暗层次参考。[SayKuku](saykuku.md)提供悬浮窗、快捷键和音频生命周期的实现起点。两个项目的导航结构都不进入工作桌面。
- [发布文章](https://openai.com/index/meet-skydive/)对停止和退出做了概括。按键细节采用更具体的 Mac 帮助页。官方功能范围、订阅、速度和数据处理承诺不能直接套用到 OpenSkydive。当前核对基于公开材料与交互教程，尚未在本机登录 Skydive 做逐项对测。
