# OpenSkydive · OpenAI Skydive に代わる macOS 向けオープンソースプロジェクト

[English](../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · **日本語** · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)<br>
[Bahasa Indonesia](README.id.md) · [Tiếng Việt](README.vi.md) · [Türkçe](README.tr.md) · [Русский](README.ru.md) · [العربية](README.ar.md)

**[⭐ GitHub で OpenSkydive にスターを付けて応援してください！](https://github.com/UllrAI/OpenSkydive)**

[![雲海を背に赤いスーツのスカイダイバーが降下する OpenSkydive のバナー](../docs/assets/openskydive.webp)](https://openskydive.run/ja/)

**[NATIVE macOS · Mac プレビュー版 ↗](https://github.com/UllrAI/OpenSkydive/releases/tag/v0.1.0-preview.1)** · SwiftUI · Apple silicon · macOS 14+<br>
プレビュー版はアドホック署名済みで、Apple の公証は受けていません。

**「どこで変えるの？」と聞いてから、「じゃあ、お願い」と頼める。** OpenSkydive は、Mac で使っているアプリを見ながら、声や文字で操作を指示できるオープンソースの AI アシスタントを目指しています。作業の途中で指示を変えることもできます。

[公式サイト](https://openskydive.run/ja/) · **[ブラウザで試す](https://openskydive.run/ja/demo/)** · [製品要件](../docs/PRD.md) · [機能比較](https://openskydive.run/ja/openai-skydive/) · [ソースコード](https://openskydive.run/ja/openai-skydive/#source) · [画面設計](../docs/design.md) · [アーキテクチャ](../docs/architecture.md)

ブラウザ版では、あらかじめ用意した 3 つの操作を試せます。アカウント、API キー、マイクや画面収録の許可は不要です。

macOS 14 以降ではソースから [Mac プレビュー版](../docs/mac.md)をビルドできます。オフラインでグラフの編集を試し、OpenRouter の API キーを設定すると、音声や文字で画面の案内や操作を依頼できます。

```sh
Scripts/package-app.sh
open Build/OpenSkydive.app
```

## 途中で指示を変えてみる

**Edit a chart** で、折れ線グラフを棒グラフに変えて凡例を下に置くように頼みます。棒が表示されたら、すぐに **Put the legend on the right** を選んでください。棒グラフはそのままで、凡例だけが右に移ります。

| グラフの種類を示す | 棒を残して凡例だけを右へ移動 |
| --- | --- |
| ![グラフの種類を示す](../docs/assets/guide.webp) | ![棒を残して凡例だけを右へ移動](../docs/assets/chart.webp) |
| **ダークモードを探す** | **メールを下書き** |
| ![ダークモードを探す](../docs/assets/appearance.webp) | ![メールを下書き](../docs/assets/mail.webp) |

- **[グラフを編集](https://openskydive.run/ja/demo/?task=chart#workspace)** · 折れ線を棒グラフに変えたら、凡例を右に移すよう指示します。棒はそのままです。
- **[ダークモードを探す](https://openskydive.run/ja/demo/?task=theme#workspace)** · 設定の場所を確認して、自分でクリックするか、切り替えを頼みます。
- **[メールを下書き](https://openskydive.run/ja/demo/?task=mail#workspace)** · 撮影メモをメールにまとめ、集合時間と機材だけを残して確認します。

翼のアイコンを押して英語のキーワードを入力します。グラフでは `bars` の後に `right`、外観では `dark`、メールでは `draft` の後に `gear` を試してください。音声は模擬表示で、録音はしません。

操作中にポインタを作業ウインドウに移すと一時停止します。**Resume** で再開、**Stop** で終了します。入力欄が空なら 1 秒以内に **Esc** を 2 回押しても停止できます。

## オフラインで試す

オフラインで試すにはリポジトリをダウンロードし、[docs/index.html](../docs/index.html) をブラウザで開きます。ビルドは不要です。

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## OpenAI Skydive との関係

[OpenAI Skydive](https://openai.com/index/meet-skydive/) では、音声や文字で Mac を操作し、途中で指示を変更できます。グラフとダークモードの例は [Mac 向けガイド](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) を参考にしました。[調査メモ](../docs/skydive.md)に、観察した挙動と独自の設計判断をまとめています。

| 機能 | 現在のブラウザ版 | Mac プレビュー版 |
| --- | --- | --- |
| 画面上のガイド | サンプル画面のボタンを示す | 案内モードでは手前のウインドウの操作箇所を示し、クリックはしません。 |
| 音声と文字 | 入力状態の切り替え、英語の選択肢とキーワード | キーを押しながら話すか、文字で修正できます。音声は Mac 上で文字に変換されます。 |
| アプリの操作 | ページ内でグラフ、外観、下書きを変更する | 一時停止後、ウインドウを再確認して対応する操作を続けます。 |
| モデルとプライバシー | モデルの呼び出しや他のアプリへのアクセスはない | 対象外のアプリを指定できます。画面に関する質問では手前のウインドウの画像を OpenRouter に送ります。 |

初版は [SayKuku](https://github.com/UllrAI/SayKuku) のフローティングパネル、音声入力、ショートカットを活用しています。[移植計画](../docs/saykuku.md)、[権限の設計](../docs/privacy.md)、[検証項目](../docs/testing.md)をご覧ください。

## 開発資料

[デモの処理](../docs/prototype.js) · [SwiftUI](../docs/screens/Render.swift) · [検証手順](../docs/testing.md) · [サイトの開発](../site/README.md) · [GitHub Pages](https://ullrai.github.io/OpenSkydive/ja/)

## 開発に参加する

架空のデータを使って、どの段階で指示を変えたいか、何を残したいかを [Issue](https://github.com/UllrAI/OpenSkydive/issues/new) でお知らせください。[ドキュメント一覧](../docs/README.md)。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../docs/assets/icon-dark.webp">
  <img src="../docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive のアプリアイコン">
</picture>

[Apache License 2.0](../LICENSE) · [ブランド素材](../docs/assets/README.md) · [UllrAI](https://github.com/UllrAI) による独立したプロジェクトです。OpenAI との提携関係はありません。

Mac で音声入力するなら、[SayKuku](https://github.com/UllrAI/SayKuku) がおすすめです。
