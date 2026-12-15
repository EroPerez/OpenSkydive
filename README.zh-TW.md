# OpenSkydive · 專為 macOS 設計的 OpenAI Skydive 開源替代方案

[English](README.md) · [简体中文](README.zh-CN.md) · **繁體中文** · [日本語](README.ja.md) · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)

[![OpenSkydive 主視覺，身穿紅色飛行服的跳傘者飛越雲海](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/zh-tw/)

**先問「在哪裡改」，再說「幫我改」。** OpenSkydive 是一款為 macOS 設計的開源桌面 AI 助理。我們希望你能一邊看著手上的 App，一邊用語音或文字操作 Mac，做到一半也能改口。

[官方網站](https://ullrai.github.io/OpenSkydive/zh-tw/) · **[線上體驗](https://ullrai.github.io/OpenSkydive/#workspace)** · [互動研究](docs/skydive.md) · [產品需求](docs/PRD.md) · [介面設計](docs/design.md) · [技術架構](docs/architecture.md)

網頁提供三個預設任務，不需要帳號、API 金鑰、麥克風或螢幕錄製權限。原生 Mac App 還在設計階段，目前沒有安裝檔。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-dark.webp">
  <img src="docs/assets/home.webp" alt="OpenSkydive 在備忘錄和郵件視窗上方顯示聆聽狀態，寄出前可以核對草稿">
</picture>

[淺色介面](docs/assets/home.webp) · [深色介面](docs/assets/home-dark.webp) · [語音和輸入狀態](docs/assets/overlay.webp)

## 試著在操作途中改口

打開 **Edit a chart**，請助理把折線圖改成直條圖，圖例放下方。直條一出現，馬上選 **Put the legend on the right**。圖例會移到右邊，已經改好的直條圖則會保留。

| 先問在哪裡換圖表類型 | 再把圖例移到右邊 |
| --- | --- |
| ![助理指出圖表類型按鈕](docs/assets/guide.webp) | ![保留直條圖，將圖例移到右側](docs/assets/chart.webp) |

- **Find dark mode** 會先圈出深色模式。你可以自己點，也可以請助理開啟。
- **Draft an email** 把備忘錄裡的拍攝計畫寫成郵件。再補一句「只留下時間和器材」，檢查草稿。網頁不會寄信。
- **隨時接手**。將滑鼠移進工作視窗即可暫停，按 Resume 繼續。按停止鍵結束任務。點選浮動圖示可以輸入英文短指令，例如 right 或 clear。

下載儲存庫後，用瀏覽器開啟 [docs/index.html](docs/index.html) 即可離線體驗，無須編譯。

## 和 OpenAI Skydive 有什麼關係？

[OpenAI Skydive](https://openai.com/index/meet-skydive/) 支援用語音或文字操作 Mac，也能在操作途中改變方向。圖表與深色模式兩個情境取自 [Mac 使用指南](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。[研究筆記](docs/skydive.md)整理了官方操作流程、現場報導和我們的設計考量。

| 功能 | 目前的網頁 | 原生 App 規劃 |
| --- | --- | --- |
| 螢幕引導 | 在範例視窗中標示按鈕 | 辨識已授權螢幕上的控制項 |
| 語音與文字 | 切換輸入狀態、英文預設與關鍵字 | 在同一次工作階段中用語音和文字修正指令 |
| App 操作 | 在網頁中調整圖表、外觀與草稿 | 在支援的 App 之間點選、捲動、輸入並核對結果 |
| 模型與隱私 | 不呼叫模型，也不存取其他 App | 自選模型服務，檢視資料範圍，寄出前確認 |

首版預計以 [SayKuku](https://github.com/UllrAI/SayKuku) 的浮動視窗、音訊擷取和快速鍵為基礎。詳見[改造計畫](docs/saykuku.md)、[權限設計](docs/privacy.md)和[驗收項目](docs/testing.md)。

## 參與貢獻

歡迎用虛構資料[提供一個情境](https://github.com/UllrAI/OpenSkydive/issues/new)，告訴我們你會在哪一步打斷助理、如何改口，以及哪些成果應該保留。[瀏覽全部文件](docs/README.md)。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive 應用程式圖示">
</picture>

[Apache 2.0 授權條款](LICENSE) · [品牌素材](docs/assets/README.md) · 由 [UllrAI](https://github.com/UllrAI) 獨立開發，與 OpenAI 無隸屬關係。
