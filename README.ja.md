# OpenSkydive · OpenAI Skydive に代わる macOS 向けオープンソースプロジェクト

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · **日本語**

[![雲海を背に赤いスーツのスカイダイバーが降下する OpenSkydive のバナー](docs/assets/openskydive.webp)](https://ullrai.github.io/OpenSkydive/)

**Mac に話しかけて操作する。途中で言い直しても大丈夫。** OpenSkydive は、音声やテキストで Mac のアプリを操作するオープンソースの AI アシスタントを目指しています。どのモデルに何を渡すかを自分で選び、書き込む前に変更内容を確認できる設計です。

**[ブラウザで試す](https://ullrai.github.io/OpenSkydive/)** · [製品要件](docs/PRD.md) · [画面設計](docs/design.md) · [アーキテクチャ](docs/architecture.md)

> **現在は設計段階です。** ブラウザで決まった編集手順を試せます。インストールできる macOS アプリはまだありません。デモではサンプルの文章だけを使います。画面の読み取りもマイクの使用もなく、アカウントや API キーも不要です。

## Mac アプリの画面デザイン

最初のバージョンは UllrAI の音声入力アプリ [SayKuku](https://github.com/UllrAI/SayKuku) をベースに開発する予定です。**Fn** 長押しで指示を入力し、**Fn を 2 回**押すと選択した文章の編集を頼めます。練習欄で試して、書き込む前に結果を確認できる設計です。

[![OpenSkydive のホーム画面案。音声入力、音声アシスタント、練習用のメモ](docs/assets/home.png)](docs/design.md)

*SwiftUI で描画した設計プレビューです。* [プライバシー設定](docs/assets/privacy.png) · [SayKuku からの変更点](docs/saykuku.md) · [SwiftUI ソース](docs/screens/Render.swift)

## 「あ、最後の 2 行だけでいいよ」

明朝は港で日の出を撮影する予定です。メモを 3 行選んで「チェックリストにして」と頼んだところで、最初の行は集合時刻だからそのままでいい、と気づきました。

[![OpenSkydive の試作画面。左に元のメモ、右に末尾の 2 行だけにチェックボックスを付けたプレビュー](docs/assets/revision.webp)](https://ullrai.github.io/OpenSkydive/)

1. [デモ](https://ullrai.github.io/OpenSkydive/)で **Only the last two**（最後の 2 行だけ）を選びます。プレビューだけが更新され、メモは変わりません。
2. **Apply edit**（変更を適用）でメモを書き換えるか、**Esc** で取り消します。
3. **Try again**（もう一度）を選び、**Simulate window switch**（ウインドウの切り替えを再現）を押します。古いプレビューは無効になり、別のウインドウには適用できません。

リポジトリをダウンロードして [docs/index.html](docs/index.html) をブラウザで開けば、オフラインでも試せます。ビルドは不要です。

```sh
git clone https://github.com/UllrAI/OpenSkydive.git
cd OpenSkydive
open docs/index.html  # macOS
```

## OpenAI Skydive との違いは？

[OpenAI の Skydive](https://openai.com/index/meet-skydive/) は Mac 版 ChatGPT から音声やテキストでアプリを操作でき、[作業中の指示変更や停止](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)にも対応しています。OpenSkydive は、この操作感をオープンソースで実現するために、まず選択範囲の編集に取り組みます。指示を変えたりウインドウを切り替えたりしても、確認した箇所だけを変更できるかが最初の課題です。

| 項目 | Mac アプリの設計目標 | 現在のブラウザ版デモ |
| --- | --- | --- |
| 読み取る内容 | 指示と、対応エディタで選択したテキスト | サンプルのメモ 3 行 |
| 指示の変更 | 入力するか、ボタンを押しながら話す。古い提案は破棄 | 2 種類の指示を切り替え |
| モデル | ローカルモデル、または自分の API キーで使うクラウドサービス | モデルは使用しない |
| 書き込み | 1 回の置換を承認後、アプリが書き込み先を再確認 | 適用、停止、ウインドウ切り替えの再現 |

## 開発予定

- **ネイティブ版のテキスト編集**。テスト用エディタで指示の入力、プレビュー、1 回の置換、結果の確認までを検証します。選択範囲が変わったら書き込みを中止します。
- **音声とモデル選択**。端末上での文字起こし、途中での言い直し、任意のクラウド推論に対応する予定です。クラウドの利用料は提供元によって異なります。
- **画面上の操作案内**。指定したウインドウで操作対象を示す機能を検討します。自動操作の範囲を広げる前に、権限とプライバシーを改めて検証します。

## 開発に参加するには

[ドキュメント一覧](docs/README.md)、[プライバシー設計](docs/privacy.md)、[受け入れテスト](docs/testing.md)をご覧ください。特に、編集を中止すべき場面の例を募集しています。架空のデータと期待する動作を添えて [Issue を作成](https://github.com/UllrAI/OpenSkydive/issues/new)してください。個人の画面、録音、API キーは含めないでください。

<img src="docs/assets/icon.webp" width="48" height="48" alt="OpenSkydive アプリアイコン">

[Apache License 2.0](LICENSE) · [ブランド素材](docs/assets/README.md) · [UllrAI](https://github.com/UllrAI) の独立したプロジェクトです。OpenAI との提携関係はありません。
