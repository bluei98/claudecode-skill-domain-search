---
name: domain-search
description: "Brand name generator + domain availability checker via whois"
argument-hint: "[brand/site description] [--tld extra,tlds] [--count N] [--style short|compound|creative|descriptive|mixed] [--lang ko|en|both] [--email address]"
allowed-tools:
  - Read
  - Bash
  - Write
  - Grep
  - Glob
  - WebSearch
  - WebFetch
  - Task
---

# /domain-search Command

Generate brand name candidates for a site/product and verify domain availability in real time via whois.

## Execute

1. Treat `$ARGUMENTS` as the brand/site description plus optional flags (`--tld`, `--count`, `--style`, `--lang`, `--email`).
2. Load and follow the skill at `${CLAUDE_PLUGIN_ROOT}/skills/domain-search/SKILL.md` for the full execution flow (requirement analysis → name generation → whois availability check → results).
3. Use the helper script at `${CLAUDE_PLUGIN_ROOT}/skills/domain-search/scripts/check-domain.sh` for availability checks, referencing `${CLAUDE_PLUGIN_ROOT}/skills/domain-search/references/` for naming strategies, whois patterns, and i18n labels.
4. If `$ARGUMENTS` is empty, ask the user for the brand/site description before proceeding.

Do not just display the skill documentation — execute it against the user's description.
