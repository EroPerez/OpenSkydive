# OpenSkydive · An open-source alternative to OpenAI Skydive for macOS

**English** · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)

[![OpenSkydive — a skydiver above the clouds](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/)

**Ask where to click. Then ask your Mac to do it.** OpenSkydive is an independent, open-source computer-use agent project for macOS. The goal is to let you speak or type while you watch a task unfold in the app you already have open.

**[Try OpenSkydive](https://ullrai.github.io/OpenSkydive/)** · [Product requirements](docs/PRD.md) · [Mac interface](docs/design.md) · [Architecture](docs/architecture.md)

The browser prototype runs three built-in tasks. No account, API key, microphone or screen access is needed. The native Mac app is in design. There is no installer yet.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-dark.webp">
  <img src="docs/assets/home.webp" alt="OpenSkydive above Notes and Mail on Mac, with a short draft ready for review">
</picture>

[Light appearance](docs/assets/home.webp) · [Dark appearance](docs/assets/home-dark.webp) · [Voice and typing controls](docs/assets/overlay.webp)

## Try changing your mind halfway through

Choose **Edit a chart** and ask for bars with the legend below. While the chart changes, choose **Put the legend on the right**. The bars stay put and the new instruction replaces just the pending step.

| Find the control | Redirect the edit |
| --- | --- |
| ![A pointer shows where to change the chart type](docs/assets/guide.webp) | ![A bar chart with its legend moved to the right](docs/assets/chart.webp) |

- **Find dark mode** points to the setting. Ask to turn it on or click it yourself.
- **Draft an email** takes a shoot plan from Notes into Mail. Ask for just the time and gear, then review the result. Nothing leaves the page.
- **Take over** by moving into the work window. Resume when ready. Stop ends the task. Click the floating icon to type a follow-up such as “right” or “clear”.

To run offline, download the repository and open [docs/index.html](docs/index.html) in a browser. No build step is required.

## How does it compare with OpenAI Skydive?

[OpenAI Skydive](https://openai.com/index/meet-skydive/) lets people guide a Mac by voice or text and redirect actions in progress. We used its [Mac guide](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) to design the chart and appearance tasks. [Our research](docs/skydive.md) separates observed behavior from OpenSkydive design choices.

| Capability | Browser today | Planned Mac client |
| --- | --- | --- |
| Screen guidance | Pointers over sample windows | Identify controls on a permitted display |
| Voice and text | Input states, English presets and typed keywords | Streaming speech and typed corrections in one session |
| App control | Local changes to a chart, appearance and a draft | Observe, click, scroll, type and verify across supported apps |
| Model and privacy | No inference or access to other apps | Choose a provider, review its data scope and confirm external actions |

The first native version will adapt [SayKuku](https://github.com/UllrAI/SayKuku) for its floating panel, audio capture and shortcuts. See the [port plan](docs/saykuku.md), [permission design](docs/privacy.md) and [release checks](docs/testing.md).

## Contribute

[Open an issue](https://github.com/UllrAI/OpenSkydive/issues/new) with an example of a task you would interrupt, the exact correction and what should stay unchanged. Use fictional data. [Browse all documentation](docs/README.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive app icon">
</picture>

[Apache License 2.0](LICENSE) · [Brand assets](docs/assets/README.md) · Independent project by [UllrAI](https://github.com/UllrAI). OpenSkydive is unaffiliated with OpenAI.
