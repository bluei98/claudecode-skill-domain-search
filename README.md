[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh.md)

# domain-search — Brand Name & Domain Finder

Give it a brand/site description and it will generate brand name suggestions and check domain availability in real time via whois.

The skill auto-executes when SKILL.md triggers match (e.g., `domain search`, `brand name`, `find domain`), or you can call it explicitly with the `/domain-search` slash command. Triggers are also available in Korean (`도메인 검색`, `브랜드 네임`, `도메인 찾아줘`), Japanese (`ドメイン検索`, `ブランド名`, `ドメイン探して`), and Simplified Chinese (`域名搜索`, `品牌名`, `找域名`).

## Quick Start

```
# Auto-trigger (natural language)
Find a domain for an AI-based translation service
Brand name for a pet health-care app --email user@gmail.com

# Slash command
/domain-search Freelancer matching platform --style short --tld io,dev --count 15
```

## Options

| Flag | Description | Default |
|------|-------------|---------|
| `--style <type>` | Naming style | `mixed` |
| `--count <n>` | Number of suggestions | `10` |
| `--tld <list>` | Extra TLDs (comma-separated) | — |
| `--lang <ko\|en\|both>` | Naming language | `en` |
| `--email <address>` | Send results by email | — |

### Naming Styles

| Style | Traits | Examples |
|-------|--------|----------|
| `short` | 4–6 chars, punchy | Uber, Zoom, Bolt |
| `compound` | Two-word combo | YouTube, PayPal |
| `creative` | Coined / altered | Spotify, Flickr |
| `descriptive` | Directly describes the service | Booking, Indeed |
| `mixed` | Blend of all styles (default) | — |

### Default TLDs

`.com`, `.co.kr`, `.kr`, `.co.jp`, `.jp`

Add more with `--tld io,dev,ai`.

## Pipeline

```
Phase 1: Requirements analysis  📋  Description → industry / audience / tone
Phase 2: Name generation        🏷️  Generate brand names per style
Phase 3: Domain check           🔍  Real-time whois availability check
Phase 4: Results & ranking      🏆  Table + TOP 3 (9-point scoring)
Phase 5: Email dispatch         ✉️  (--email) Generate HTML email draft
Phase 6: AI cost estimate       💰  Estimated API cost if done via API
```

### Round 2 auto-trigger

If Round 1 yields 2 or fewer `.com`-available names, a second round automatically runs with the `creative` style.

## Email (`--email`)

Requires Gmail MCP integration. If not set up, the skill prints setup instructions and stops.

```bash
/domain-search SaaS marketplace --email user@gmail.com
```

The email includes:
- Round 1 / Round 2 suggestion tables (HTML, ✅/❌ visuals)
- TOP 3 highlight cards
- AI cost estimate summary

> Gmail MCP has no `send_draft` tool, so the skill creates a draft and provides a one-click send link.

## AI Cost Tracking

Every run reports the estimated API cost "if the same work were done via API".

| Scenario | Estimated cost (Sonnet) |
|----------|:-----------------------:|
| Default (Round 1) | ~$0.06 |
| Round 2 included | ~$0.08 |
| Round 2 + Email | ~$0.14 |

## Scoring (9 points max)

| Item | Points |
|------|:------:|
| `.com` available | +3 |
| 2+ primary TLDs available | +2 |
| Name length ≤ 7 chars | +1 |
| Easy pronunciation | +1 |
| Clear meaning | +1 |
| Low trademark conflict risk | +1 |

## File Structure

```
domain-search/
├── SKILL.md                              # Execution logic (6 phases)
├── README.md                             # This file (English)
├── README.ko.md                          # Korean
├── README.ja.md                          # Japanese
├── README.zh.md                          # Simplified Chinese
├── references/
│   ├── naming-strategies.md              # 5 naming strategies in detail
│   ├── whois-patterns.md                 # whois parsing patterns per TLD
│   └── ai-cost-reference.md              # Token pricing per AI model
├── assets/templates/
│   ├── results-table.md                  # Results output template
│   └── email-template.md                 # HTML email template
└── scripts/
    └── check-domain.sh                   # whois check script
```

## Examples

```
# Korean pronunciation-based naming
Find a domain for a Korean traditional food delivery app --lang ko

# Short names only, extra TLDs
Brand name for a cloud IDE --style short --tld io,dev --count 20

# Send results by email
Find a domain for a game streaming platform --email team@company.com --style compound
```

## Limitations

- whois lookups are rate-limited (1s interval, +2s every 5 queries)
- `.app` / `.dev` fall back to DNS when the whois server is unreachable (marked ✅\*)
- Emails are not sent automatically (Gmail MCP limitation) — drafts + one-click send link provided
- No domain price comparison (varies per registrar)

## License

MIT
