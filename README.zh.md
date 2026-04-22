[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh.md)

# domain-search — 品牌名 & 域名查找器

输入品牌/网站描述,自动生成品牌名建议,并通过 whois 实时检查域名可用性。

当 SKILL.md 的触发词(`域名搜索`、`品牌名`、`找域名` 等)匹配时自动执行,也可以通过 `/domain-search` 斜杠命令直接调用。同时支持英语(`domain search`、`brand name`、`find domain`)、韩语(`도메인 검색`、`브랜드 네임`、`도메인 찾아줘`)和日语(`ドメイン検索`、`ブランド名`、`ドメイン探して`)触发词。

## 快速开始

```
# 自动触发(自然语言)
帮我找一个 AI 翻译服务的域名
为宠物健康管理 App 生成品牌名 --email user@gmail.com

# 斜杠命令
/domain-search 自由职业者匹配平台 --style short --tld io,dev --count 15
```

## 选项

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `--style <type>` | 命名风格 | `mixed` |
| `--count <n>` | 建议数量 | `10` |
| `--tld <list>` | 追加 TLD(逗号分隔) | — |
| `--lang <ko\|en\|both>` | 命名语言 | `en` |
| `--email <address>` | 将结果发送邮件 | — |

### 命名风格

| 风格 | 特点 | 示例 |
|------|------|------|
| `short` | 4–6 字,有冲击力 | Uber, Zoom, Bolt |
| `compound` | 双词组合 | YouTube, PayPal |
| `creative` | 造词/变形 | Spotify, Flickr |
| `descriptive` | 直接描述服务 | Booking, Indeed |
| `mixed` | 所有风格混合(默认) | — |

### 默认 TLD

`.com`, `.co.kr`, `.kr`, `.co.jp`, `.jp`

可通过 `--tld io,dev,ai` 追加。

## 流水线

```
Phase 1: 需求分析        📋  品牌描述 → 行业 / 目标 / 语调分析
Phase 2: 名称生成        🏷️  按风格生成品牌名
Phase 3: 域名检查        🔍  whois 实时可用性检查
Phase 4: 结果 & 推荐     🏆  表格 + TOP 3(9 分制评分)
Phase 5: 邮件发送        ✉️  (--email 时)生成 HTML 邮件草稿
Phase 6: AI 成本估算     💰  使用 API 执行相同任务的预估成本
```

### Round 2 自动触发

第一轮结果中,`.com` 可用名少于等于 2 个时,自动以 `creative` 风格触发第二轮建议。

## 邮件(`--email`)

需要 Gmail MCP 集成。若未配置,将显示集成指引并中止搜索。

```bash
/domain-search SaaS 市场平台 --email user@gmail.com
```

邮件包含:
- 第一/第二轮建议表格(HTML,✅/❌ 可视化)
- TOP 3 高亮卡片
- AI 成本估算摘要

> Gmail MCP 没有 `send_draft` 工具,因此生成草稿后提供一键发送链接。

## AI 成本跟踪

每次执行都会按"若通过 API 执行相同任务"为基准计算预估成本。

| 场景 | 预估成本(基于 Sonnet) |
|------|:---------------------:|
| 默认(Round 1) | ~$0.06 |
| 包含 Round 2 | ~$0.08 |
| Round 2 + 邮件 | ~$0.14 |

## 评分(满分 9 分)

| 项目 | 分数 |
|------|:----:|
| `.com` 可用 | +3 |
| 2 个以上主要 TLD 可用 | +2 |
| 名称长度 ≤ 7 字 | +1 |
| 发音易读 | +1 |
| 含义清晰 | +1 |
| 商标冲突风险低 | +1 |

## 文件结构

```
domain-search/
├── SKILL.md                              # 执行逻辑(6 阶段)
├── README.md                             # 英文(默认)
├── README.ko.md                          # 韩文
├── README.ja.md                          # 日文
├── README.zh.md                          # 简体中文(本文件)
├── references/
│   ├── naming-strategies.md              # 5 种命名策略详解
│   ├── whois-patterns.md                 # 各 TLD 的 whois 解析模式
│   └── ai-cost-reference.md              # 各 AI 模型的 Token 单价
├── assets/templates/
│   ├── results-table.md                  # 结果输出模板
│   └── email-template.md                 # HTML 邮件模板
└── scripts/
    └── check-domain.sh                   # whois 检查脚本
```

## 示例

```
# 基于韩语发音的命名
帮我找一个韩国传统美食外卖 App 的域名 --lang ko

# 仅短名称,追加 TLD
为云 IDE 生成品牌名 --style short --tld io,dev --count 20

# 结果发送邮件
帮我找一个游戏直播平台的域名 --email team@company.com --style compound
```

## 限制

- whois 查询有速率限制(1 秒间隔,每 5 个追加等待 2 秒)
- `.app`、`.dev` 在 whois 服务器不可达时使用 DNS 回退(标记为 ✅\*)
- 邮件无法自动发送(Gmail MCP 限制)— 提供草稿 + 一键发送链接
- 不提供域名价格比较(各注册商不同)

## 许可证

MIT
