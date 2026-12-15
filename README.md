# OpenSkydive · An open-source alternative to OpenAI Skydive

**English** · [简体中文](readme/README.zh-CN.md) · [繁體中文](readme/README.zh-TW.md) · [日本語](readme/README.ja.md) · [한국어](readme/README.ko.md)<br>
[Deutsch](readme/README.de.md) · [Français](readme/README.fr.md) · [Español](readme/README.es.md) · [Português (Brasil)](readme/README.pt-BR.md) · [Italiano](readme/README.it.md) · [Nederlands](readme/README.nl.md)<br>
[Bahasa Indonesia](readme/README.id.md) · [Tiếng Việt](readme/README.vi.md) · [Türkçe](readme/README.tr.md) · [Русский](readme/README.ru.md) · [العربية](readme/README.ar.md)

[![OpenSkydive — a skydiver above the clouds](docs/assets/openskydive.webp)](https://openskydive.run/)

**“Where do I change this chart?”** OpenSkydive points to the control. Ask for a bar chart, then change your mind about where the legend belongs. Only the unfinished step changes.

OpenSkydive is an independent, open-source alternative to OpenAI Skydive for macOS. The project explores how you can guide a Mac by voice or text while staying in the app you’re using.

**[Try the browser demo](https://openskydive.run/demo/)** · [Product requirements](docs/PRD.md) · [Comparison](https://openskydive.run/openai-skydive/) · [Mac interface](docs/design.md) · [Architecture](docs/architecture.md)

Build the [Mac preview](docs/mac.md) from source on macOS 14+. Try the offline chart, then add your OpenRouter key for voice, screen guidance and interruptible actions.

```sh
Scripts/package-app.sh
open Build/OpenSkydive.app
```

The browser prototype runs three built-in tasks. No account, API key, microphone or screen access is needed.

## Try changing your mind halfway through

1. Open [Edit a chart](https://openskydive.run/demo/?task=chart#workspace) and set **Action speed** to **Deliberate**.
2. Select **Use bars and move the legend below**. As soon as the bars appear, choose **Put the legend on the right**.
3. Wait six seconds. The legend should still be on the right. The earlier request to put it below has been cancelled.

| Point to the chart type | Keep the bars and move the legend |
| --- | --- |
| ![Point to the chart type](docs/assets/guide.webp) | ![Keep the bars and move the legend](docs/assets/chart.webp) |
| **Find dark mode** | **Draft an email** |
| ![Find dark mode](docs/assets/appearance.webp) | ![Draft an email](docs/assets/mail.webp) |

### Two more ways to try it

- [Find dark mode](https://openskydive.run/demo/?task=theme#workspace). Notice that the pointer alone leaves the setting untouched. Click **Dark** yourself or choose **Turn on dark mode**. Only the demo desktop changes.
- [Draft an email](https://openskydive.run/demo/?task=mail#workspace). Select **Draft in Mail**, then **Just the time and gear**. Check the recipient and shortened draft. **Keep draft** and **Send** both finish the simulation without sending mail.

### Interrupt a task

Click the wing and enter a keyword for the current task. Try `bars` then `right` for the chart, `dark` for appearance, or `draft` then `gear` for email. The browser recognizes these English commands and simulates voice input.

Move into the work window during an edit to take over. Choose **Resume** to continue, or **Stop** to end the task. With the input empty, pressing **Esc** twice within a second also stops it.

## Run the demo offline

To run offline, download the repository and open [docs/index.html](docs/index.html) in a browser. No build step is required.

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## How does it compare with OpenAI Skydive?

[OpenAI Skydive](https://openai.com/index/meet-skydive/) lets people guide a Mac by voice or text and redirect actions in progress. We used its [Mac guide](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) to design the chart and appearance tasks. [Our research](docs/skydive.md) separates observed behavior from OpenSkydive design choices.

| Capability | Browser today | Mac preview |
| --- | --- | --- |
| Screen guidance | Pointers over sample windows | Point to controls in the front window |
| Voice and text | Input states, English presets and typed keywords | Streaming speech and typed corrections in one session |
| App control | Local changes to a chart, appearance and a draft | Check named controls, scroll, review text insertions and open mail drafts |
| Model and privacy | No inference or access to other apps | Choose a vision model on OpenRouter. Send mail manually. |

The first native version adapts [SayKuku](https://github.com/UllrAI/SayKuku) for its floating panel, audio capture and shortcuts. See the [adaptation notes](docs/saykuku.md), [permission design](docs/privacy.md) and [release checks](docs/testing.md).

## What stays on your device?

The demo runs a [local state machine](docs/prototype.js). It uses sample windows, timers and preset replies. Typed instructions and drafts stay in the page. The [hosted site records pageviews](docs/privacy.md) with Umami. Opening the downloaded HTML file skips analytics entirely.

## Roadmap

| Stage | What to look for |
| --- | --- |
| Available now | Three offline browser tasks, [SwiftUI interface studies](docs/design.md) and reproducible [interaction checks](docs/testing.md) |
| Mac source preview | Window guidance, on-device speech, typed corrections and checked app actions |
| Private alpha | Verify app compatibility, interruption timing and draft handoff with a test mailbox |

See the [release criteria](docs/PRD.md#milestones-and-release-gates) for the checks required at each stage.

## Project map

[Browser logic](docs/prototype.js) · [SwiftUI renderer](docs/screens/Render.swift) · [Build the website](site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/)

## Contribute

[Open an issue](https://github.com/UllrAI/OpenSkydive/issues/new) with an example of a task you would interrupt, the exact correction and what should stay unchanged. Use fictional data. [Browse all documentation](docs/README.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive app icon">
</picture>

[Apache License 2.0](LICENSE) · [Brand assets](docs/assets/README.md) · Independent project by [UllrAI](https://github.com/UllrAI). OpenSkydive is unaffiliated with OpenAI.
