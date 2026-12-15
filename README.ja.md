# OpenSkydive · OpenAI Skydive に代わる macOS 向けオープンソースプロジェクト

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · **日本語** · [한국어](README.ko.md)<br>
[Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md)

[![雲海を背に赤いスーツのスカイダイバーが降下する OpenSkydive のバナー](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/ja/)

**「どこで変えるの？」と聞いてから、「じゃあ、お願い」と頼める。** OpenSkydive は、Mac で使っているアプリを見ながら、声や文字で操作を指示できるオープンソースの AI アシスタントを目指しています。作業の途中で指示を変えることもできます。

[公式サイト](https://ullrai.github.io/OpenSkydive/ja/) · **[ブラウザで試す](https://ullrai.github.io/OpenSkydive/#workspace)** · [製品要件](docs/PRD.md) · [画面設計](docs/design.md) · [アーキテクチャ](docs/architecture.md)

ブラウザ版では、あらかじめ用意した 3 つの操作を試せます。アカウント、API キー、マイクや画面収録の許可は不要です。Mac 向けのネイティブアプリは設計段階で、インストーラはまだありません。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/home-dark.webp">
  <img src="docs/assets/home.webp" alt="メモとメールの上に OpenSkydive の音声入力状態が表示され、送信前に下書きを確認できる">
</picture>

[ライト](docs/assets/home.webp) · [ダーク](docs/assets/home-dark.webp) · [音声と文字の入力切り替え](docs/assets/overlay.webp)

## 途中で指示を変えてみる

**Edit a chart** で、折れ線グラフを棒グラフに変えて凡例を下に置くように頼みます。棒が表示されたら、すぐに **Put the legend on the right** を選んでください。棒グラフはそのままで、凡例だけが右に移ります。

| 変更する場所を聞く | 凡例の位置を変える |
| --- | --- |
| ![グラフの種類を変更するボタンを示すポインタ](docs/assets/guide.webp) | ![凡例が右側に移動した棒グラフ](docs/assets/chart.webp) |

- **Find dark mode** では、ダークモードの設定場所を表示します。自分でクリックすることも、切り替えを頼むこともできます。
- **Draft an email** では、メモの撮影計画からメールの下書きを作ります。「時間と機材だけにして」と頼み、内容を確認します。実際にメールが送信されることはありません。
- **自分で操作する** ときは、作業中のウインドウにポインタを移して一時停止します。Resume で再開し、停止ボタンでタスクを終了します。浮かんでいるアイコンをクリックすると、right や clear などの英語の指示も入力できます。

オフラインで試すにはリポジトリをダウンロードし、[docs/index.html](docs/index.html) をブラウザで開きます。ビルドは不要です。

## OpenAI Skydive との関係

[OpenAI Skydive](https://openai.com/index/meet-skydive/) では、音声や文字で Mac を操作し、途中で指示を変更できます。グラフとダークモードの例は [Mac 向けガイド](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) を参考にしました。[調査メモ](docs/skydive.md)に、観察した挙動と独自の設計判断をまとめています。

| 機能 | 現在のブラウザ版 | Mac アプリの計画 |
| --- | --- | --- |
| 画面上のガイド | サンプル画面のボタンを示す | 許可された画面内の操作対象を特定する |
| 音声と文字 | 入力状態の切り替え、英語の選択肢とキーワード | 同じセッションで音声と文字の両方を使って指示を修正する |
| アプリの操作 | ページ内でグラフ、外観、下書きを変更する | 対応アプリでクリック、スクロール、入力を行い、結果を確認する |
| モデルとプライバシー | モデルの呼び出しや他のアプリへのアクセスはない | モデルを選び、共有範囲や送信内容を確認する |

初版は [SayKuku](https://github.com/UllrAI/SayKuku) のフローティングパネル、音声入力、ショートカットを活用する予定です。[移植計画](docs/saykuku.md)、[権限の設計](docs/privacy.md)、[検証項目](docs/testing.md)をご覧ください。

## 開発に参加する

架空のデータを使って、どの段階で指示を変えたいか、何を残したいかを [Issue](https://github.com/UllrAI/OpenSkydive/issues/new) でお知らせください。[ドキュメント一覧](docs/README.md)。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/icon-dark.webp">
  <img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive のアプリアイコン">
</picture>

[Apache License 2.0](LICENSE) · [ブランド素材](docs/assets/README.md) · [UllrAI](https://github.com/UllrAI) による独立したプロジェクトです。OpenAI との提携関係はありません。
