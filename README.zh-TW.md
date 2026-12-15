# OpenSkydive · 專為 macOS 設計的 OpenAI Skydive 開源替代方案

[English](README.md) · [简体中文](README.zh-CN.md) · **繁體中文** · [日本語](README.ja.md)

[![OpenSkydive 主視覺，身穿紅色飛行服的跳傘者飛越雲海](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/)

**用說的操作 Mac，說到一半也能改口。** OpenSkydive 是一項開源桌面 AI 助理計畫。我們希望讓你用語音或文字操作 Mac 上的 App，自行選擇模型、決定分享哪些內容，並在寫入前逐項確認變更。

**[試用互動原型](https://ullrai.github.io/OpenSkydive/)** · [產品需求](docs/PRD.md) · [介面設計](docs/design.md) · [技術架構](docs/architecture.md)

> **目前還在設計階段。** 你可以在瀏覽器裡試用預設的編輯流程，macOS 版 App 尚未推出。示範只會修改範例文字，不會擷取螢幕或啟用麥克風，也不需要帳號或 API 金鑰。

## Mac 版介面預覽

首版將以 UllrAI 的開源語音 App [SayKuku](https://github.com/UllrAI/SayKuku) 為基礎，保留 **Fn**、**Fn Fn** 和練習區。按住 Fn 說出指令，連按兩次 Fn 請助理修改選取的文字。兩種方式都能在寫入前檢查結果。

[![OpenSkydive 首頁設計，包含語音輸入、語音助理與練習區](docs/assets/home.png)](docs/design.md)

*這是以 SwiftUI 繪製的介面預覽。* [隱私設定](docs/assets/privacy.png) · [SayKuku 改造計畫](docs/saykuku.md) · [可編輯的 SwiftUI 原始碼](docs/screens/Render.swift)

## 「等等，只改最後兩行就好。」

明天一早要去碼頭拍日出。你選取筆記中的三行文字，請助理整理成待辦清單。看了預覽才發現，第一行是集合時間，應該保留原樣。

[![OpenSkydive 原型並排顯示原文與預覽，只有最後兩行加上核取方塊](docs/assets/revision.webp)](https://ullrai.github.io/OpenSkydive/)

1. 在[互動示範](https://ullrai.github.io/OpenSkydive/)中選 **Only the last two**（只改最後兩行）。預覽會更新，筆記仍維持原樣。
2. 選 **Apply edit**（套用變更）更新範例筆記，或按 **Esc** 取消。
3. 選 **Try again**（再試一次），接著選 **Simulate window switch**（模擬切換視窗）。舊預覽會立即失效，避免寫入其他視窗。

也可以下載整個專案，用瀏覽器開啟 [docs/index.html](docs/index.html) 離線試用，無須建置。

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## OpenSkydive 與 OpenAI Skydive 有何不同？

[OpenAI 的 Skydive](https://openai.com/index/meet-skydive/) 讓你在 Mac 版 ChatGPT 裡透過語音或文字操作 App，並能[隨時調整指令或停止工作](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。OpenSkydive 想把這種操作體驗帶進開源社群。第一步先驗證一件事。即使你中途改口或切換視窗，助理能否只修改你確認過的那段文字？

| 你想知道的事 | Mac 版設計目標 | 目前的瀏覽器原型 |
| --- | --- | --- |
| 能讀取哪些內容？ | 你的指令和你在支援的編輯器中選取的文字 | 範例筆記中的三行文字 |
| 如何更改指令？ | 打字或按住說話，新指令會讓舊預覽失效 | 切換兩個預設指令 |
| 使用哪個模型？ | 在本機執行，或使用自己的金鑰連接雲端服務 | 不呼叫模型 |
| 誰決定是否寫入？ | 你核准單次取代，App 在寫入前再次核對目標 | 套用、停止或模擬切換視窗 |

## 開發順序

- **原生文字編輯**。先在測試用的編輯器中完成文字指令、預覽、單次取代與結果核對。選取範圍改變就停止寫入。
- **語音與模型選擇**。加入裝置端語音轉文字、中途修正指令，以及可自行啟用的雲端推論。服務供應商可能依用量收費。
- **螢幕操作指引**。探索如何在指定視窗標示控制項的位置。擴大自動化範圍前，另行檢視權限與隱私風險。

## 參與專案

可先閱讀[文件索引](docs/README.md)、[隱私設計](docs/privacy.md)與[驗收案例](docs/testing.md)。如果你想到助理應該停止操作的情境，歡迎用虛構資料說明預期結果並[提出 Issue](https://github.com/UllrAI/OpenSkydive/issues/new)。請勿提供私人螢幕截圖、錄音或金鑰。

<img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive App 圖示">

[Apache 2.0 授權條款](LICENSE) · [品牌素材](docs/assets/README.md) · 由 [UllrAI](https://github.com/UllrAI) 獨立開發，與 OpenAI 無隸屬或合作關係。
