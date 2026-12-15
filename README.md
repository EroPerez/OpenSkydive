# OpenSkydive · An open-source alternative to OpenAI Skydive for macOS

**English** · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md)

[![OpenSkydive — a skydiver above the clouds](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/)

**Tell your Mac what to do. Change your mind halfway through.** OpenSkydive is an independent, open-source desktop AI agent project. The goal is to control Mac apps by voice or text, choose which model sees your request and review exactly what will change.

**[Try the interactive prototype](https://ullrai.github.io/OpenSkydive/)** · [Product requirements](docs/PRD.md) · [UI designs](docs/design.md) · [Architecture](docs/architecture.md)

> **Design stage.** You can try a scripted edit in your browser today. There’s no macOS app to install yet. The demo uses sample text, never opens your microphone or reads your screen, and needs no account or API key.

## A first look at the Mac app

We plan to build the first native version on [SayKuku](https://github.com/UllrAI/SayKuku), UllrAI’s open-source Mac voice app. The design keeps its **Fn** and **Fn Fn** shortcuts and practice area. In OpenSkydive, speech becomes an instruction you can check, and edits wait for your approval.

[![OpenSkydive Quick Start for macOS with Voice Input, Voice Agent and a practice note](docs/assets/home.png)](docs/design.md)

*SwiftUI design preview for the proposed client.* [Privacy settings](docs/assets/privacy.png) · [SayKuku adaptation plan](docs/saykuku.md) · [Editable SwiftUI source](docs/screens/Render.swift)

## “Actually, only the last two.”

You’re getting ready for a sunrise shoot. You select three lines in a note and ask for a checklist. Then you notice the first line is a meeting time. You want to leave it alone.

[![OpenSkydive prototype showing the original note and a revised preview with checkboxes on only the last two lines](docs/assets/revision.webp)](https://ullrai.github.io/OpenSkydive/)

1. In the [demo](https://ullrai.github.io/OpenSkydive/), choose **Only the last two**. The preview changes. The note stays put.
2. Choose **Apply edit** to change the sample note, or press **Esc** to leave it untouched.
3. Choose **Try again**, then **Simulate window switch**. The old preview expires. You can’t apply it to another window.

To run the same demo offline, clone the repository and open [docs/index.html](docs/index.html) in a browser. No build step.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## How does OpenSkydive compare with OpenAI Skydive?

[Skydive in ChatGPT](https://openai.com/index/meet-skydive/) lets you speak or type while it works across Mac apps. [OpenAI’s Mac guide](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) describes how to guide a task or stop it. OpenSkydive takes that interaction as a starting point. Our first design focuses on a smaller, testable question. Can a model edit just what you selected, even if you interrupt it?

| Decision | OpenSkydive’s proposed Mac app | Browser prototype today |
| --- | --- | --- |
| What can it see? | Your instruction and the selected text in a supported editor | Three fixed lines in a sample note |
| How do you steer it? | Type or use push-to-talk. A correction replaces the pending edit. | Choose between two preset instructions |
| Which model runs? | Choose a local model or a hosted provider with your own key | No model or inference calls |
| Who can make a change? | The Mac client checks the target again after you approve one replacement | Apply, stop or simulate a window change |

## What comes next?

- **First native milestone** — type a request, compare the proposed text and approve one replacement in a test editor. Verify the result and stop safely if the selection moves.
- **Voice and model choice** — add on-device transcription, mid-task corrections and opt-in hosted inference. Provider fees may apply.
- **Screen guidance** — explore pointing out a control in a chosen window before considering broader desktop automation. This needs a separate permission and privacy review.

## Contribute

Start with the [documentation map](docs/README.md), [privacy boundaries](docs/privacy.md) or [acceptance tests](docs/testing.md). We’d particularly like examples where an edit should be blocked. [Open an issue](https://github.com/UllrAI/OpenSkydive/issues/new) with a synthetic example and the outcome you expect. Please leave private screenshots, recordings and keys out of reports.

<img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive app icon">

[Apache License 2.0](LICENSE) · [Brand assets](docs/assets/README.md) · An independent project by [UllrAI](https://github.com/UllrAI). OpenSkydive is unaffiliated with OpenAI.
