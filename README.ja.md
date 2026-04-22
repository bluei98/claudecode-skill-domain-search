[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh.md)

# domain-search — ブランド名 & ドメインファインダー

ブランド/サイトの説明を入力すると、ブランド名を提案し、whois でドメインの可用性をリアルタイムにチェックします。

SKILL.md のトリガー(`ドメイン検索`、`ブランド名`、`ドメイン探して` など)にマッチすると自動実行され、`/domain-search` スラッシュコマンドから直接呼び出すこともできます。英語(`domain search`、`brand name`、`find domain`)、韓国語(`도메인 검색`、`브랜드 네임`、`도메인 찾아줘`)、中国語簡体字(`域名搜索`、`品牌名`、`找域名`)のトリガーにも対応しています。

## クイックスタート

```
# 自動トリガー(自然言語)
AI翻訳サービスのドメインを探して
ペット健康管理アプリのブランド名を作って --email user@gmail.com

# スラッシュコマンド
/domain-search フリーランサーマッチングプラットフォーム --style short --tld io,dev --count 15
```

## オプション

| フラグ | 説明 | デフォルト |
|--------|------|-----------|
| `--style <type>` | ネーミングスタイル | `mixed` |
| `--count <n>` | 提案する名前の数 | `10` |
| `--tld <list>` | 追加 TLD(カンマ区切り) | — |
| `--lang <ko\|en\|both>` | ネーミング言語 | `en` |
| `--email <address>` | 結果をメール送信 | — |

### ネーミングスタイル

| スタイル | 特徴 | 例 |
|---------|------|-----|
| `short` | 4〜6 文字、インパクト重視 | Uber, Zoom, Bolt |
| `compound` | 2 単語の組み合わせ | YouTube, PayPal |
| `creative` | 造語・変形 | Spotify, Flickr |
| `descriptive` | サービスを直接表現 | Booking, Indeed |
| `mixed` | 全スタイルのミックス(デフォルト) | — |

### デフォルト TLD

`.com`, `.co.kr`, `.kr`, `.co.jp`, `.jp`

`--tld io,dev,ai` で追加可能。

## パイプライン

```
Phase 1: 要件分析         📋  ブランド説明 → 業種 / ターゲット / トーン分析
Phase 2: 名前生成         🏷️  スタイル別にブランド名を生成
Phase 3: ドメインチェック  🔍  whois によるリアルタイム可用性チェック
Phase 4: 結果 & 推奨       🏆  表 + TOP 3(9 点満点スコアリング)
Phase 5: メール送信       ✉️  (--email 指定時)HTML メール下書き生成
Phase 6: AI コスト推定     💰  同じ作業を API で行った場合の推定コスト
```

### Round 2 自動トリガー

1 回目の結果で `.com` が利用可能な名前が 2 個以下の場合、自動的に `creative` スタイルで 2 回目の提案を生成します。

## メール(`--email`)

Gmail MCP 連携が必要です。未設定の場合は連携案内を表示して中断します。

```bash
/domain-search SaaS マーケットプレイス --email user@gmail.com
```

メールに含まれる内容:
- 1 回目 / 2 回目の提案テーブル(HTML, ✅/❌ 可視化)
- TOP 3 ハイライトカード
- AI コスト推定サマリー

> Gmail MCP には `send_draft` ツールがないため、下書き作成後にワンクリック送信リンクを提供します。

## AI コストトラッキング

すべての実行で「同じ作業を API で行ったら」を基準に推定コストを算出します。

| シナリオ | 推定コスト(Sonnet 基準) |
|---------|:-----------------------:|
| デフォルト(Round 1) | ~$0.06 |
| Round 2 含む | ~$0.08 |
| Round 2 + Email | ~$0.14 |

## スコアリング(9 点満点)

| 項目 | 点数 |
|------|:----:|
| `.com` 利用可能 | +3 |
| 主要 TLD 2 個以上利用可能 | +2 |
| 名前の長さ 7 文字以下 | +1 |
| 発音のしやすさ | +1 |
| 意味の明確さ | +1 |
| 商標衝突リスク低 | +1 |

## ファイル構成

```
domain-search/
├── SKILL.md                              # 実行ロジック(6 フェーズ)
├── README.md                             # 英語(デフォルト)
├── README.ko.md                          # 韓国語
├── README.ja.md                          # 日本語(このファイル)
├── README.zh.md                          # 中国語(簡体字)
├── references/
│   ├── naming-strategies.md              # ネーミング戦略 5 種の詳細
│   ├── whois-patterns.md                 # TLD 別 whois パーシングパターン
│   └── ai-cost-reference.md              # AI モデル別トークン単価
├── assets/templates/
│   ├── results-table.md                  # 結果出力テンプレート
│   └── email-template.md                 # HTML メールテンプレート
└── scripts/
    └── check-domain.sh                   # whois チェックスクリプト
```

## 例

```
# 韓国語発音ベースのネーミング
韓国の伝統料理デリバリーアプリのドメインを探して --lang ko

# 短い名前のみ、追加 TLD
クラウド IDE のブランド名を作って --style short --tld io,dev --count 20

# 結果をメールで
ゲームストリーミングプラットフォームのドメインを探して --email team@company.com --style compound
```

## 制限事項

- whois 問い合わせはレート制限(1 秒間隔、5 件ごとに 2 秒追加待機)
- `.app`、`.dev` は whois サーバー接続不可時に DNS フォールバック(✅\* で表示)
- メール自動送信は不可(Gmail MCP の制約)— 下書き + ワンクリック送信リンクを提供
- ドメイン価格比較は非対応(レジストラーごとに異なる)

## ライセンス

MIT
