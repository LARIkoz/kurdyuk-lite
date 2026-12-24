# Kurdyuk Lite

**AI コーディングエージェントによる仕様駆動開発のためのフレームワーク。独立したレビューと実装前のテストを組み込みます。**

プロジェクトの責任者が Charter で優先順位を定め、Spec で期待する動作を承認します。別のレビュアーが要件の抜けを探します。実装担当のエージェントは受け入れ基準をテストにし、変更前のコードで実行した後、同じテストで変更結果を確かめます。

```
Brainstorm+Research+Brief → Charter → Spec → Plan → Implement → Final Review
                                           ↑
                       acceptance tests · PR CI · delivery (CD) target
```

[![CI](https://github.com/LARIkoz/kurdyuk-lite/actions/workflows/test.yml/badge.svg)](https://github.com/LARIkoz/kurdyuk-lite/actions/workflows/test.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE) [![Version](https://img.shields.io/github/v/tag/LARIkoz/kurdyuk-lite?label=version&color=blue)](CHANGELOG.md) [![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md) [![Agents: Claude · Codex · Gemini](https://img.shields.io/badge/agents-Claude%20%C2%B7%20Codex%20%C2%B7%20Gemini-8A63D2.svg)](#works-with-any-agent)

[🇬🇧 English](README.md) · [🇷🇺 Русский](README.ru.md) · **🇯🇵 日本語** · [🇨🇳 中文](README.zh-CN.md)

_この翻訳はコミュニティによるもので、[英語の原文](README.md)より遅れることがあります。_

_Markdownコントラクト · ローカルCLI_

---

## 各フェーズの役割

外出先で飲んだ水を記録し、夜に一日の合計を確認するアプリを例に、最初のバージョンを考えます。

1. **調査と Brief。** 今はどう記録し、どんなときに記録を忘れるかを調べて `research.md` にまとめます。可能なら他のアプリでもオフラインで一杯分を記録し、メモに残す方法と比べます。技術面では、候補のローカルストレージに一件保存し、オフラインで再起動した後に読み出せるかを試します。未検証なら、オフライン対応を Brief の仮説として残します。`brief.md` では、飲んだときの記録と当日の合計表示を今回の範囲とし、リマインダーは後に回します。
2. **Charter。** 通信やアカウントがなくても一杯を記録できることを優先し、`charter.md` に記します。同期のためのログインをいつ勧めるかも、この原則に従って決めます。
3. **Spec。** `spec.md` に受け入れ基準を記します。当日の合計が500 mlでオフラインのとき、「+250 ml」を押すと750 mlになる。同じ日にアプリを終了して開き直しても750 mlと表示される。承認後、この条件をテストにして変更前の動作を確認します。
4. **Plan。** オフラインでの記録、日別の集計、起動時の表示復元をタスクに分け、それぞれの確認方法を `plan.md` に記します。
5. **実装。** 各機能を実装し、`todo.md` の完了項目に検証結果を付けます。集計テストが通っても、再起動後の表示は個別に確認します。
6. **最終レビュー。** レビュアーが承認済みのシナリオを完成したアプリで試します。追加直後は750 mlでも起動し直すと500 mlに戻る場合、`final-review.md` に記録し、責任者に修正が必要な理由を伝えます。

## テスト、CI、デリバリー（CI/CD）

このステップは、承認済みの仕様と計画の間にあります。独立したフェーズではなく、フェーズ4の一部です。

1. **テスト。** 「spec OK」の直後に、エージェントが受け入れ基準からテストを書き、元のコードで実行します。各テストは、必要な動作がまだないことを理由に失敗しなければなりません。すでに満たされている基準は記録し、回帰テストとして残します。
2. **CI。** GitHubプロジェクトでは、新しいテストを既存のPRワークフローに組み込みます。なければ、プロジェクトのスタックに合わせて作成します。マージにはPRの最新コミットでCIが成功することが必要です。
3. **デリバリー（CD）。** リリースが対象なら、何を、どこに、どのトリガーで公開し、リリース後にどう確認するかを計画に記します。その証拠は最終レビューに記録します。

オーナーが承認する前に、別のサブエージェントまたはモデルが調査、ブリーフ、憲章、仕様、計画、最終レビューを確認します。

すべてのフェーズが`state.md`（プロジェクトの真実）を更新し、`gate-log.md`（承認の記録）に追記する。この2ファイルを読めばいつでも再開できる。

## Charter（憲章）、具体的には

水分記録アプリなら「通信やアカウントがなくても飲んだ水を記録できる」という原則が考えられます。同期用のログインは最初の記録後に案内できます。起動直後にログインを必須にすると原則に反します。

[charter-for-charter.md](charter-for-charter.md) · [reference/example-charter.md](reference/example-charter.md)

## インストール

### ワンライン ― エージェントにインストールさせる

あなたのプロジェクトで開いているAIコーディングエージェント（Claude Code、Codex、Gemini CLIなど）に以下を貼り付ける:

> **Install Kurdyuk Lite in this repo: follow `https://raw.githubusercontent.com/LARIkoz/kurdyuk-lite/main/BOOTSTRAP.md` — pick the `--agent` that matches you, then run `check` and report the Status line.**

エージェントがフレームワークをクローンし、自身の指示ファイル（`CLAUDE.md` / `AGENTS.md` / `GEMINI.md`）にコントラクトを注入し、インストールを検証して健全性の判定を報告する――手作業ゼロ、どのエージェントでも可能。エージェントが従うランブックは[`BOOTSTRAP.md`](BOOTSTRAP.md)。

### 手動インストール

```bash
git clone https://github.com/LARIkoz/kurdyuk-lite.git ~/.kurdyuk-lite
~/.kurdyuk-lite/bin/kurdyuk-lite init .      # injects the contract into ./CLAUDE.md + copies templates
~/.kurdyuk-lite/bin/kurdyuk-lite check .     # → Status: UP TO DATE
```

または、書き込むエージェントファイルを選びつつ、クローン + init + 検証を1コマンドで:

```bash
curl -fsSL https://raw.githubusercontent.com/LARIkoz/kurdyuk-lite/main/bin/kurdyuk-install | bash -s -- --agent claude .
```

`init`は冪等かつ非破壊: プロジェクトの指示ファイルにマーク付きブロックを注入し（既存ファイルがあればバックアップ）、テンプレートを`.kurdyuk-lite/`に配置し、`.gitignore`を更新する。アップグレード時は再実行するだけでよい。

<a id="works-with-any-agent"></a>

## あらゆるエージェントに対応

コントラクトはプレーンなMarkdownだ。プロジェクト指示ファイルを読み込むコーディングエージェントなら何でも実行できる。`init`は選択したエージェント用にファイルを書き出す:

```bash
kurdyuk-lite init .                 # Claude Code  → CLAUDE.md   (default)
kurdyuk-lite init . --agent codex   # Codex / others → AGENTS.md
kurdyuk-lite init . --agent gemini  # Gemini CLI   → GEMINI.md
kurdyuk-lite init . --agent all     # all three at once
```

`AGENTS.md`はクロスツール標準のため、`--agent codex`は他のAGENTS.md対応エージェントもカバーする。別のツール（Cursor、Aiderなど）を使っている場合は、`CLAUDE-contract.md`を参照させるか、注入済みブロックをそのツール独自の指示ファイルにコピーする。`check`はどのファイルにコントラクトがあっても同じように動作する。

## クイックスタート

リポジトリでClaudeを開き、`.kurdyuk-lite/STARTER-PROMPT.md`を貼り付けるか、作りたいものを伝えるだけ。エージェントがKurdyuk Liteモードを確認し、実行フォルダを作成し、Phase 1を開始する。

## いつ使うか

- **タスク3〜7個、セッション1〜2回** → Kurdyuk Liteのスイートスポット。
- **タスク8個以上、マルチセッション、設計バリデーションゲートあり** → Liteの守備範囲を超えている。作業を分割するか、より本格的なプロセスを使う。
- **ワンラインの修正やクイックリファクタ** → フレームワーク不要。タイポに憲法は持ち出さない。

## 同梱内容

```
kurdyuk-lite/
├── CLAUDE.md              # thin wrapper → points at the contract
├── CLAUDE-contract.md     # the canonical operating contract (injected into your project)
├── concept.md             # full methodology + charter deep dive
├── charter-for-charter.md # the 4 rules for writing a charter
├── BOOTSTRAP.md           # one-paste installer · MIGRATION.md — upgrade notes
├── bin/                   # kurdyuk-lite (init/check/check-run) · kurdyuk-install (bootstrap)
├── reference/             # worked charter examples + optional discovery toolkit (not copied into your project)
└── templates/             # the 9 run templates init copies into .kurdyuk-lite/templates/
```

## 要件

プロジェクトの指示を読むエージェントと、文書をレビューする別のサブエージェントまたはモデルが必要です。テストとCIには対象プロジェクトのツールを使います。

## 謝辞

Brief の作成時には、必要に応じて[調査ツールキット](reference/discovery-toolkit.md)を使えます。JTBD、AJTBD、スイッチングの四つの力を用いて、誰のどの課題を扱うかを明確にします。各手法の出典はツールキットに記載しています。

**アノテーションサイクル** ― プランをパスでレビューするループ（およびいくつかのClaude Codeワークパターン）は**Boris Tane**の["How I use Claude Code"](https://boristane.com/blog/how-i-use-claude-code/)に由来。

## FAQ

**Kurdyuk Liteとは何ですか？**
AI コーディングエージェントによる仕様駆動開発のためのフレームワーク。独立したレビューと実装前のテストを組み込みます。

**普通にClaude Codeを使うのと何が違いますか？**
素のチャットはオープンエンドで、エージェントが先に飛んだり、ドリフトしたり、忘れたりする余地があります。Kurdyuk Liteはゲート（各フェーズにあなたの「OK」が必要）、Charter（憲章）（すべての判断が書かれた原則に照らされる）、ファイルベースの状態（`/compact`や新セッションでも作業が残る）を追加します。

**Cursor、Codex、Gemini、その他のAIエージェントでも動きますか？**
はい。コントラクトはプレーンなMarkdownです。`init --agent codex`は`AGENTS.md`を書き出し、`--agent gemini`は`GEMINI.md`を書き出し、`--agent all`ですべてのファイルを生成します。その他のツールでは、`CLAUDE-contract.md`をエージェントに参照させてください。Claude Codeがデフォルトであり、最もテストされたターゲットです。

**プロセスのせいで遅くなりませんか？**
レビューには時間がかかります。前提や受入基準の見落としによる手戻りが大きい作業に向いています。

**既存のプロジェクトに追加できますか？**
はい。`init`は非破壊です。既存の`CLAUDE.md`にマーク付きブロックを注入し（まずバックアップを取り）、`.kurdyuk-lite/`フォルダを追加します。アップグレード時はいつでも再実行できます。

**コードやデータはどこかに送信されますか？**
ローカルCLIはファイルを扱います。実装と独立レビューで選んだエージェントやモデル提供者には、渡した資料が送られます。GitHub Actionsは設定したCI環境で動作します。

**Charter（憲章）を一言で言うと？**
プロダクトのための短い番号付き憲法 ― 順番＝優先度 ― で、「Xをすべきか？」を議論ではなくチェック可能な答え（「P2に違反」）に変えるものです。

## コントリビューション

IssueとPRを歓迎します ― [CONTRIBUTING.md](CONTRIBUTING.md)、[行動規範](CODE_OF_CONDUCT.md)、[セキュリティポリシー](SECURITY.md)をご覧ください。バージョン履歴は[CHANGELOG.md](CHANGELOG.md)にあります。

## ライセンス

MIT ― [LICENSE](LICENSE)を参照。使う、フォークする、同梱する。自由にどうぞ。
