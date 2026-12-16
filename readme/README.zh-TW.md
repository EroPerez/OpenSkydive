# OpenSkydive · 專為 macOS 設計的 OpenAI Skydive 開源替代方案

[English](../README.md) · [简体中文](README.zh-CN.md) · **繁體中文** · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ 到 GitHub 為 OpenSkydive 點顆星，支持這個專案！](https://github.com/UllrAI/OpenSkydive)**

[![OpenSkydive 主視覺，身穿紅色飛行服的跳傘者飛越雲海](../docs/assets/openskydive.webp)](https://openskydive.run/zh-tw/)

**[NATIVE macOS · Mac 預覽版 ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
預覽版採用本機簽署，尚未通過 Apple 公證。

**先問「在哪裡改」，再說「幫我改」。** OpenSkydive 是一款為 macOS 設計的開源桌面 AI 助理。我們希望你能一邊看著手上的 App，一邊用語音或文字操作 Mac，做到一半也能改口。

[官方網站](https://openskydive.run/zh-tw/) · **[線上體驗](https://openskydive.run/zh-tw/demo/)** · [互動研究](../docs/skydive.md) · [產品需求](../docs/PRD.md) · [功能比較](https://openskydive.run/zh-tw/openai-skydive/) · [檢視原始碼](https://openskydive.run/zh-tw/openai-skydive/#source) · [介面設計](../docs/design.md) · [技術架構](../docs/architecture.md)

網頁提供三個預設任務，不需要帳號、API 金鑰、麥克風或螢幕錄製權限。

在 macOS 14 以上可從原始碼[建置 Mac 預覽版](../docs/mac.md)。先離線練習修改圖表，再設定 OpenRouter 金鑰，用語音或文字詢問操作方式，執行中也能改口。

```sh
Scripts/package-app.sh
open Build/OpenSkydive.app
```

## 試著在操作途中改口

打開 **Edit a chart**，請助理把折線圖改成直條圖，圖例放下方。直條一出現，馬上選 **Put the legend on the right**。圖例會移到右邊，已經改好的直條圖則會保留。

| 找到圖表類型按鈕 | 保留直條圖，將圖例移到右側 |
| --- | --- |
| ![找到圖表類型按鈕](../docs/assets/guide.webp) | ![保留直條圖，將圖例移到右側](../docs/assets/chart.webp) |
| **找到深色模式** | **撰寫郵件** |
| ![找到深色模式](../docs/assets/appearance.webp) | ![撰寫郵件](../docs/assets/mail.webp) |

- **[修改圖表](https://openskydive.run/zh-tw/demo/?task=chart#workspace)** · 將折線圖改成直條圖，再改口請助理把圖例移到右側。直條會保留。
- **[找到深色模式](https://openskydive.run/zh-tw/demo/?task=theme#workspace)** · 先看設定的位置，再請助理切換外觀，或自己點選。
- **[撰寫郵件](https://openskydive.run/zh-tw/demo/?task=mail#workspace)** · 把備忘錄裡的拍攝計畫寫成郵件，只保留集合時間和器材清單，再檢查草稿。

點選羽翼圖示，輸入英文關鍵字。圖表先輸入 `bars` 再輸入 `right`，外觀用 `dark`，郵件先用 `draft` 再用 `gear`。語音僅為模擬，不會錄音。

執行時將滑鼠移進工作視窗即可接手。按 **Resume** 繼續，按 **Stop** 結束。輸入框為空時，一秒內連按兩次 **Esc** 也能停止。

## 離線執行

下載儲存庫後，用瀏覽器開啟 [docs/index.html](../docs/index.html) 即可離線體驗，無須編譯。

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## 和 OpenAI Skydive 有什麼關係？

[OpenAI Skydive](https://openai.com/index/meet-skydive/) 支援用語音或文字操作 Mac，也能在操作途中改變方向。圖表與深色模式兩個情境取自 [Mac 使用指南](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。[研究筆記](../docs/skydive.md)整理了官方操作流程、現場報導和我們的設計考量。

| 功能 | 目前的網頁 | Mac 預覽版 |
| --- | --- | --- |
| 螢幕引導 | 在範例視窗中標示按鈕 | 開啟「只引導」，在目前視窗標出控制項，由你決定是否點選。 |
| 語音與文字 | 切換輸入狀態、英文預設與關鍵字 | 按住快速鍵說話，放開送出，也能打字修正。語音在 Mac 上轉錄。 |
| App 操作 | 在網頁中調整圖表、外觀與草稿 | 可隨時暫停，繼續前會重新檢查視窗，再執行支援的操作。 |
| 模型與隱私 | 不呼叫模型，也不存取其他 App | 可排除指定 App。視覺請求會將目前視窗的截圖傳給 OpenRouter。 |

首版以 [SayKuku](https://github.com/UllrAI/SayKuku) 的浮動視窗、音訊擷取和快速鍵為基礎。詳見[改造計畫](../docs/saykuku.md)、[權限設計](../docs/privacy.md)和[驗收項目](../docs/testing.md)。

## 專案導覽

[示範程式](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [驗收項目](../docs/testing.md) · [網站開發](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/zh-tw/)

## 參與貢獻

歡迎用虛構資料[提供一個情境](https://github.com/UllrAI/OpenSkydive/issues/new)，告訴我們你會在哪一步打斷助理、如何改口，以及哪些成果應該保留。[瀏覽全部文件](../docs/README.md)。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive 應用程式圖示">
</picture>

[Apache 2.0 授權條款](../LICENSE) · [品牌素材](../docs/assets/README.md) · 由 [UllrAI](https://github.com/UllrAI) 獨立開發，與 OpenAI 無隸屬關係。

想在 Mac 上用語音打字？試試 [SayKuku](https://github.com/UllrAI/SayKuku)。
