# 🌐 domain-search

> 输入品牌/服务描述,生成品牌命名候选,并一次性在多个 TLD 上检查域名可用性的 Claude Code 技能。为创业者、独立开发者、正在命名项目的每个人而作。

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

## 为什么做这个

命名循环:头脑风暴 → 打开 whois — 等待 — 再打开 whois — 等待 — `.com` 已被占 — 改名 → 重复。**此技能把这个循环压缩成一条命令**,并返回可直接使用的已排序短名单。

```
"AI 翻译服务"
           ↓
   [ 品牌名生成 · 10 个候选 ]
           ↓
   nexora · lingui · phraya · kinto · ...
           ↓
   whois · .com · .co.kr · .kr · .co.jp · .jp
           ↓
   ✅ nexora.com     ❌ lingui.com
   ✅ lingui.io      ✅ phraya.com
           ↓
   TOP 3 推荐 · 9 分评分制
```

## 主要功能

- 🏷️ **5 种命名风格** — short / compound / creative / descriptive / mixed
- 🔍 **实时 whois** — 默认 5 个 TLD (`.com .co.kr .kr .co.jp .jp`) + 自定义 TLD
- 📊 **9 分评分制** — 按 `.com` 可用性、长度、易读性、含义、商标冲突风险排序
- 🔁 **Round-2 自动触发** — 第 1 轮 `.com` 可用名称 ≤2 个时,自动以 `creative` 风格再生成
- 🌏 **多语言** — 输入和输出均支持英/韩/日/中
- ✉️ **邮件发送** *(可选)* — 通过 Gmail MCP 生成 HTML 邮件草稿 + 一键发送链接
- 💰 **AI 成本估算** — 每次运行报告预估 API 成本
- 🛡️ **速率友好** — whois 查询间隔 1 秒,自动退避,`.app` / `.dev` 回退 DNS

## 快速开始

```bash
# 自然语言触发
为 AI 翻译服务找个域名

# 斜杠命令 + 标志
/domain-search 自由职业者匹配平台 --style short --tld io,dev --count 15

# 邮件发送
/domain-search SaaS 市场 --email user@gmail.com
```

## 安装

按目录分发:

```
~/.claude/skills/domain-search/
```

或作为 git 子模块连接。唯一的前提条件是 `whois`:

```bash
# Debian/Ubuntu
sudo apt install whois

# macOS (通常已预装)
brew install whois
```

使用 `--email` 时,需在 Claude Code 中配置 Gmail MCP。首次执行会显示设置说明。

## 触发词

`/domain-search` · `域名搜索` · `品牌名` · `找域名`

## 标志

| 标志 | 默认值 | 说明 |
|------|--------|------|
| `<description>` | — | (必需) 品牌/服务描述 |
| `--style <type>` | `mixed` | `short` / `compound` / `creative` / `descriptive` / `mixed` |
| `--count <n>` | `10` | 生成候选数量 |
| `--tld <list>` | — | 附加 TLD (逗号分隔,追加到默认列表) |
| `--lang <ko\|en\|both>` | `en` | 命名语言 |
| `--locale <en\|ko\|ja\|zh>` | 自动检测 | 输出标签语言 (与 `--lang` 独立) |
| `--email <address>` | — | 以 Gmail 草稿发送结果 |

### 默认 TLD

`.com · .co.kr · .kr · .co.jp · .jp` — 使用 `--tld` 扩展或覆盖。

## 命名风格

| 风格 | 特点 | 示例 |
|------|------|------|
| `short` | 4–6 字符,冲击力 | Uber · Zoom · Bolt |
| `compound` | 两词组合 | YouTube · PayPal |
| `creative` | 造词 / 拼写变形 | Spotify · Flickr |
| `descriptive` | 直接描述服务 | Booking · Indeed |
| `mixed` *(默认)* | 全风格混合 | — |

## 流水线

```
Phase 1  📋  需求分析 — 行业 / 受众 / 语调 / 关键词
Phase 2  🏷️  按风格生成品牌名
Phase 3  🔍  全 TLD 实时 whois 检查
Phase 4  🏆  评分 + TOP 3 推荐
Phase 5  ✉️  (--email) HTML 邮件草稿
Phase 6  💰  AI 成本汇总
```

### Round 2 自动触发

第 1 轮中 **`.com` 可用名称 ≤2 个** 时,系统自动以 `creative` 风格运行第 2 轮。

## 评分 (满分 9)

| 项目 | 分值 |
|------|:----:|
| `.com` 可用 | +3 |
| 2 个以上主要 TLD 可用 | +2 |
| 名称 ≤7 字符 | +1 |
| 发音容易 | +1 |
| 含义清晰 | +1 |
| 商标冲突风险低 | +1 |

## AI 成本估算

每次运行都会以"若通过 API 完成相同工作的预估成本"结尾:

| 场景 | 估算 (Sonnet) |
|------|:-------------:|
| 默认 (Round 1) | ~$0.06 |
| 含 Round 2 | ~$0.08 |
| Round 2 + 邮件 | ~$0.14 |

## 技巧

> 💡 `--lang ko --locale en` 组合:以英文标签展示韩语发音风格的命名。适合面向国际投资者推介韩国市场品牌。
>
> 💡 竞争激烈的品类,使用 `--style creative --count 20` 增加造词候选 — `.com` 可用率更高。
>
> 💡 `.app` / `.dev` 的 whois 服务器不稳定 — 技能会回退至 DNS 并用 `✅*` 标记 (whois 未确认、DNS 推断)。

## 限制

- whois 速率限制:每次查询 1 秒,每 5 次 +2 秒。运行时间 ≈ `count × TLD 数 × 1.2 秒`
- `.app` / `.dev` DNS 回退为最佳努力推断 (不保证)
- Gmail MCP 缺少 `send_draft` 工具 — 提供草稿 + 一键发送链接
- 不支持按注册商的价格比较

## 路线图

- [ ] SNS 账号同时检查 (Instagram · X · Threads · TikTok · YouTube)
- [ ] 注册商价格比较 (Namecheap · Cloudflare · Gabia)
- [ ] TLD 预设 (`--preset startup|global|korea|japan|web3`)
- [ ] RDAP 主路径迁移 (更快、JSON 原生)
- [ ] 商标预检 (USPTO · KIPRIS)
- [ ] 与 `logo-maker` 技能联动 — TOP 3 Logo 预览

## 许可证

[MIT](LICENSE) © Haru

## 作者

**Haru** — 为创作者和作家打造工具。

- 🧵 Threads · [@life.of.haru](https://www.threads.net/@life.of.haru)
- 📷 Instagram · [@life.of.haru](https://www.instagram.com/life.of.haru)
- ✍️ 博客 · [harulogs.com](https://harulogs.com/zh)

如果这个技能为你节省了时间,给仓库点个 ⭐ 会很有帮助。
