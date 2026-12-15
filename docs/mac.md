# OpenSkydive for Mac · 0.1.0

[中文使用说明](#中文使用说明) · [Privacy](privacy.md) · [Tests](testing.md) · [Source](../Sources/OpenSkydive)

## Native macOS preview

[Download the Apple silicon preview](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1) for macOS 14+. The ZIP contains a native SwiftUI and AppKit app. Speech transcription runs on your Mac. Real-window visual assistance uses OpenRouter. The app is ad hoc signed and has not been notarized by Apple. If macOS blocks the downloaded app, build from source below.

## Build and launch

Use macOS 14 or later and Xcode 26 or later with its Swift 6 toolchain. From the repository root run

```sh
swift test
Scripts/package-app.sh
open Build/OpenSkydive.app
```

This builds a local, ad hoc signed app. There is no notarized installer or automatic updater. Use `Scripts/package-app.sh debug` for a separate development identity. Both commands replace the generated bundle at the same path. Quit the old build first. To use an existing signing identity set `CODESIGN_IDENTITY` when packaging. Rebuilding with an ad hoc signature may require granting permissions again. Use the packaged app for permissions and voice.

## First session

1. **Try offline** opens an editable sample chart. Choose **Bars, legend below**, then **Put it on the right** before the delay finishes. Type “where” to highlight the picker. The chart uses local commands. Voice is optional. No key, screen capture or model is involved.
2. In Settings enter your own [OpenRouter key](https://openrouter.ai/keys). New installs default to DeepSeek V4.1 Flash 1214. Pick a preset or use **Custom** for an OpenRouter [model ID](https://openrouter.ai/models) such as `openai/gpt-6.3-astra`. To follow a model family as it updates, enter a rolling alias such as `~openai/gpt-astra-latest`. The model and price behind an alias can change. Models need image input and text output. Saved IDs that leave the preset list remain available under **Custom**. **Test model** submits the app icon and a short prompt. This can cost credits. Save to store the key in Keychain.
3. Return to the work app. Close sensitive content. Click the wing to type and press Return. Allow Screen Recording for visual help. To enable actions allow Accessibility in System Settings → Privacy & Security. Add the packaged app if missing, then reopen it if prompted. Voice needs Microphone, Speech Recognition and an installed on-device dictation language. English (US) and Mandarin are selectable. Typing works without voice.
4. Try “Where do I switch to Dark in Appearance?” with the Appearance pane open. Ask “Turn it on for me” to request a change. For a multi-step task try “Open Calculator and calculate 12 + 3.” For text, put a caret in an empty TextEdit document, request an insertion and check the preview. In Notes, show the source lines, request a draft, revise it, enter one address, then open the compose window. Check the account, recipient and content there. Only you can send.

## Try it on a real window

- Enable **Guide only** in Settings or the wing’s menu. Ask “Turn on dark mode” in Appearance. The assistant can explain and point but cannot open apps, click, scroll, insert text or hand off a draft. The current window still goes to OpenRouter and requests can cost credits. Changing modes cancels pending work. Turn the switch off and give a new instruction to act.
- In **Excluded apps**, choose one or more applications. The exclusion applies immediately and survives restart. It prevents capturing those windows and opening those apps through navigation. Removing an entry leaves the built-in protections intact.
- **Permissions** shows the current grants. Return from System Settings to refresh. You can request microphone and speech access here before trying the shortcut.
- Enable **Hold shortcut to talk** and disconnect continuous voice. Tap the shortcut to show or hide the control. Hold for 0.35 seconds, wait for “Release to submit”, then speak. Pauses do not submit. Releasing stops the microphone and waits up to three seconds for a final transcript. Stop cancels the recording. The 60-second limit discards the request.

## Control and correction

| Control | Behavior |
| --- | --- |
| Dock, menu bar, ⌃Space | Show or hide. If macOS reserves the shortcut, choose ⌃⇧Space or ⌃⌘J. Drag the wing to a top corner or the center. |
| Mic or ⌘D in the control | Connect or disconnect local speech. While listening, a pause of about 1.25 s submits the transcript. A stable explicit request to open a supported app can start navigation earlier. |
| A correction | Starts a new instruction from the observed state. Use “clear” to remove guidance, or × by the mark. Stop clears task context. |
| Mouse or keyboard activity in the target | Pauses pending work. Resume takes a new observation. If an action is already in flight, check the result first. |
| Stop or double Esc in one second | Cancels pending work. The first Esc clears unsent input. Global key monitoring requires Accessibility. Voice stays connected until disconnected or hidden. |
| Settings | Customize instructions, drawing color, keyboard focus, action speed and request checkpoint. Action speed changes pacing independently of model latency. |

## Scope and limits

The Mac client uses a local ScreenCaptureKit stream for one front window at a time. At each decision it sends one current image and scoped text via OpenRouter. A task can make several paid calls. Idle listening is local. The menu shows calls since the last checkpoint and reported costs when available. At the checkpoint the task pauses and voice disconnects. Continue explicitly. This is a request counter. For a dollar limit, use an OpenRouter key with a spending cap.

| Capability | 0.1 behavior |
| --- | --- |
| Guidance | Ring, arrow, outline or note on a capturable front window. Move the window or change applications to invalidate the mark. |
| Actions | Accessibility-based vertical scrolling and a bounded set of named controls in Appearance, Calculator, Notes, TextEdit, Keynote, Numbers, Preview, Finder and Safari. See [the exact list](../Sources/OpenSkydive/Actions.swift). Results depend on the app version, language and exposed controls. |
| Editing | Review plain text before inserting at an empty selection in TextEdit or Notes. Chart controls are experimental. Custom canvases, dragging a legend and separate pop-up windows may require manual input. The full chart exercise is reproducible in offline practice. |
| App changes | Open named supported apps or the Appearance pane. Unplanned changes invalidate the task. A maximum of 12 steps applies to each instruction. |
| Email | Edit the preview, then hand off a single-recipient draft to the system mail service. No attachments, automatic send or send retries. The mail app may save or sync the draft. |

This source preview does not implement unrestricted desktop automation or a continuous cloud audio/video stream. Expect latency between model decisions. Inspect each change. For a missing control, bring it into view and ask again. If permissions or a target change, start from the current window. OpenRouter and its downstream providers have their own processing and retention policies.

## 中文使用说明

在 macOS 14 及以上系统使用 Xcode 26 或更新版本，按页首命令构建并打开应用。也可[下载 Apple 芯片版预览包](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)。客户端基于 SwiftUI 和 AppKit 原生开发，采用本地签名，尚未通过 Apple 公证。如果 macOS 拦截下载的应用，请从源码构建。首次打开可点「离线体验」，用图表练习提问、改口和暂停。离线图表用本地指令处理，不调用模型。

真实任务需要自己的 [OpenRouter 密钥](https://openrouter.ai/keys)。首次使用默认选择 DeepSeek V4.1 Flash 1214。在「设置」中可切换视觉模型，或选「自定义」输入支持图片输入和文字输出的模型 ID，如 `openai/gpt-6.3-astra`。想跟随系列更新，可填 `~openai/gpt-astra-latest` 这样的别名，实际模型和价格可能随之变化。已保存的旧型号会保留在「自定义」中。「测试模型」会用应用图标发起一次可能计费的请求。保存后切回工作窗口。屏幕引导需要录屏权限，实际操作还要允许辅助功能。语音需要麦克风、语音识别权限和可用的本机听写语言。

- 想先在真实窗口试用，可从设置或悬浮窗的「…」开启「只引导，不操作」。即使说「打开深色模式」，助手也只解释和标注。截图仍会发往 OpenRouter，可能计费。切换模式会取消当前任务，关闭后需重新下达指令。
- 「排除的应用」支持多选，立即生效并自动保存。助手不会截取这些应用的窗口，也不会主动导航到这些应用。移除后内置的敏感应用保护仍然有效。
- 「权限」会显示授权状态，从系统设置切回后刷新。首次使用按住说话，可先在这里申请麦克风和语音识别权限。
- 开启「按住快捷键说话，松开提交」并断开持续聆听。轻按仍可显示或隐藏悬浮窗。按住约 0.35 秒，看到「松开提交」后说话，中途停顿不会提交。松手即关闭麦克风，最多等 3 秒完成转写。点击停止或录音达到 60 秒会取消本次输入。
- 在「系统设置 → 外观」里问「深色模式在哪儿」，再说「帮我打开」。可以要求标注、清除标注，或点击标注旁的 ×。
- 在「文本编辑」空白文档中放好光标，请助手写一段文字。核对内容后插入。切到备忘录，显示拍摄计划，要求起草邮件，再补充「只保留时间和器材」。核对收件人、主题和正文后打开邮件草稿，最后在邮件应用里自行发送。
- 点麦克风或在输入框按 ⌘D 切换语音。停顿约 1.25 秒会提交转写文字。输入纠正或再次说话会撤销等待中的步骤。移动鼠标接管后点「继续」。停止任务会保留语音连接，隐藏控件会断开语音。
- ⌃Space 显示或隐藏悬浮窗。如果和输入法冲突，可在设置里改为 ⌃⇧Space 或 ⌃⌘J。也可使用菜单栏图标。连按两次 Esc 停止，输入框有草稿时第一下先清空草稿。

应用按步骤把前台窗口图像、当前指令和相关上下文发给 OpenRouter。同一任务可能计费多次，空闲聆听不发起模型请求。默认每 10 次请求暂停确认一次，金额上限请在 OpenRouter 设定。操作依赖应用公开的辅助功能控件。Keynote 和 Numbers 的图表操作仍属实验功能，无法核对的操作会停下，需手动完成。
