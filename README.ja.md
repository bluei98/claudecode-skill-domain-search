# 🌐 domain-search

> ブランド / サービス説明を入力すると、ネーミング候補を生成し、複数の TLD でドメインの空き状況を一度に確認する Claude Code スキル。創業者・インディーハッカー・ネーミング中のすべての人のために。

<p align="left">
  <a href="README.md"><img alt="English" src="https://img.shields.io/badge/lang-English-blue.svg"></a>
  <a href="README.ko.md"><img alt="한국어" src="https://img.shields.io/badge/lang-한국어-red.svg"></a>
  <a href="README.ja.md"><img alt="日本語" src="https://img.shields.io/badge/lang-日本語-green.svg"></a>
  <a href="README.zh.md"><img alt="简体中文" src="https://img.shields.io/badge/lang-简体中文-yellow.svg"></a>
</p>

<p align="left">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-blue.svg">
  <img alt="Bash" src="https://img.shields.io/badge/bash-5.0%2B-4EAA25.svg">
  <img alt="whois" src="https://img.shields.io/badge/backend-whois%20%2B%20RDAP-orange.svg">
  <img alt="Claude Code" src="https://img.shields.io/badge/Claude%20Code-skill-D97757.svg">
</p>

---

## なぜ作ったのか

ネーミングのループ:ブレスト → whois を開く — 待つ — もう 1 つ whois — 待つ — `.com` 取られてる — 名前変更 → 繰り返し。**このスキルはそのループをコマンド 1 行に圧縮**し、すぐ使えるランキング済みのショートリストを返します。

```
"AI 翻訳サービス"
           ↓
   [ ブランド名生成 · 候補 10 件 ]
           ↓
   nexora · lingui · phraya · kinto · ...
           ↓
   whois · .com · .co.kr · .kr · .co.jp · .jp
           ↓
   ✅ nexora.com     ❌ lingui.com
   ✅ lingui.io      ✅ phraya.com
           ↓
   TOP 3 推奨 · 9 点満点スコアリング
```

## 主な機能

- 🏷️ **ネーミングスタイル 5 種** — short / compound / creative / descriptive / mixed
- 🔍 **リアルタイム whois** — デフォルト 5 TLD (`.com .co.kr .kr .co.jp .jp`) + カスタム TLD 追加
- 📊 **9 点満点スコアリング** — `.com` 空き状況・長さ・発音・意味・商標衝突リスクでランキング
- 🔁 **Round-2 自動発動** — 第 1 ラウンドで `.com` 取得可能な名前が 2 件以下なら、`creative` スタイルで自動再生成
- 🌏 **多言語対応** — 入出力とも英/韓/日/中に対応
- ✉️ **メール送信** *(オプション)* — Gmail MCP 経由で HTML メール下書き + ワンクリック送信リンク
- 💰 **AI コスト見積もり** — 実行ごとに推定 API コストを報告
- 🛡️ **Rate-limit フレンドリー** — whois クエリ間 1 秒、自動バックオフ、`.app` / `.dev` は DNS フォールバック

## クイックスタート

```bash
# 自然言語トリガー
AI 翻訳サービスのドメインを探して

# スラッシュコマンド + フラグ
/domain-search フリーランス マッチング プラットフォーム --style short --tld io,dev --count 15

# メール送信
/domain-search SaaS マーケットプレイス --email user@gmail.com
```

## インストール

ディレクトリ単位で配布されます:

```
~/.claude/skills/domain-search/
```

または git サブモジュールとして接続。唯一の前提条件は `whois`:

```bash
# Debian/Ubuntu
sudo apt install whois

# macOS (通常プリインストール済み)
brew install whois
```

`--email` を使う場合、Claude Code に Gmail MCP 連携が必要です。初回実行時にセットアップ手順が表示されます。

## トリガー

`/domain-search` · `ドメイン検索` · `ブランド名` · `ドメイン探して`

## フラグ

| フラグ | デフォルト | 説明 |
|--------|------------|------|
| `<description>` | — | (必須) ブランド・サービスの説明 |
| `--style <type>` | `mixed` | `short` / `compound` / `creative` / `descriptive` / `mixed` |
| `--count <n>` | `10` | 生成する候補数 |
| `--tld <list>` | — | 追加 TLD (カンマ区切り、デフォルトに追加) |
| `--lang <ko\|en\|both>` | `en` | ネーミング言語 |
| `--locale <en\|ko\|ja\|zh>` | 自動検出 | 出力ラベル言語 (`--lang` とは独立) |
| `--email <address>` | — | Gmail 下書きとして結果送信 |

### デフォルト TLD

`.com · .co.kr · .kr · .co.jp · .jp` — `--tld` で拡張・変更可能。

## ネーミングスタイル

| スタイル | 特徴 | 例 |
|---------|------|----|
| `short` | 4–6 文字、インパクト | Uber · Zoom · Bolt |
| `compound` | 2 単語の組み合わせ | YouTube · PayPal |
| `creative` | 造語・綴りの変形 | Spotify · Flickr |
| `descriptive` | サービスを直接表現 | Booking · Indeed |
| `mixed` *(デフォルト)* | 全スタイル混合 | — |

## パイプライン

```
Phase 1  📋  要件分析 — 業種 / ターゲット / トーン / キーワード
Phase 2  🏷️  スタイル別ブランド名生成
Phase 3  🔍  全 TLD リアルタイム whois チェック
Phase 4  🏆  スコア算定 + TOP 3 推奨
Phase 5  ✉️  (--email) HTML メール下書き
Phase 6  💰  AI コスト要約
```

### Round 2 自動発動

第 1 ラウンドで **`.com` 取得可能な名前が 2 件以下** の場合、`creative` スタイルで第 2 ラウンドが自動実行されます。

## スコアリング (9 点満点)

| 項目 | 点数 |
|------|:----:|
| `.com` 取得可能 | +3 |
| 主要 TLD 2 つ以上取得可能 | +2 |
| 名前 7 文字以下 | +1 |
| 発音しやすい | +1 |
| 意味が明確 | +1 |
| 商標衝突リスク低 | +1 |

## AI コスト見積もり

各実行の最後に「同じ作業を API 経由でした場合のコスト見積もり」が表示されます:

| シナリオ | 見積もり (Sonnet 基準) |
|---------|:-------------:|
| デフォルト (Round 1) | ~$0.06 |
| Round 2 含む | ~$0.08 |
| Round 2 + メール | ~$0.14 |

## ヒント

> 💡 `--lang ko --locale en` の組み合わせは、韓国語発音ベースのネーミングを英語ラベルで提示。韓国市場向けブランドを海外投資家にピッチするときに便利。
>
> 💡 競争の激しいカテゴリでは `--style creative --count 20` で造語候補を増やしましょう。`.com` 取得確率 ↑
>
> 💡 `.app` / `.dev` の whois サーバーは不安定 — スキルは DNS フォールバックで推定し `✅*` で表示します (whois 未確認、DNS 推定)。

## 制約

- whois のレート制限: クエリあたり 1 秒、5 クエリごとに +2 秒。実行時間 ≈ `count × TLD 数 × 1.2 秒`
- `.app` / `.dev` DNS フォールバックはベストエフォート推定 (保証なし)
- Gmail MCP に `send_draft` ツールがないため自動送信不可 — 下書き + ワンクリックリンク提供
- レジストラ別の価格比較は未対応

## ロードマップ

- [ ] SNS ハンドル同時チェック (Instagram · X · Threads · TikTok · YouTube)
- [ ] レジストラ価格比較 (Namecheap · Cloudflare · Gabia)
- [ ] TLD プリセット (`--preset startup|global|korea|japan|web3`)
- [ ] RDAP メインパス移行 (より高速・JSON ネイティブ)
- [ ] 商標プリチェック (USPTO · KIPRIS)
- [ ] `logo-maker` スキル連携 — TOP 3 のロゴプレビュー

## ライセンス

[MIT](LICENSE) © Haru

## 作者

**Haru** — メイカーやライターのためのツールを作っています。

- 🧵 Threads · [@life.of.haru](https://www.threads.net/@life.of.haru)
- 📷 Instagram · [@life.of.haru](https://www.instagram.com/life.of.haru)
- ✍️ ブログ · [harulogs.com](https://harulogs.com/ja)

このスキルが時間の節約になったら、リポジトリへの ⭐ をいただけると嬉しいです。
