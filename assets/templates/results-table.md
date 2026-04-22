# Domain Search Results Template

결과 출력 시 이 형식을 따릅니다. 모든 라벨은 `{i18n.KEY}` placeholder 를 사용하며, 실행 시 `references/i18n.md` 에서 활성 로케일(`en|ko|ja|zh`)에 맞는 값으로 치환됩니다.

로케일 결정: 입력 언어 감지 → 한/일/중 아니면 `en` fallback. `--locale` 플래그로 override 가능.

## Full Output Template

```markdown
## {i18n.heading_results}

### {i18n.brand_description}
> {user_description}

### {i18n.analysis}
- **{i18n.industry}**: {industry}
- **{i18n.target}**: {target_market}
- **{i18n.tone}**: {tone}
- **{i18n.naming_style}**: {style}

---

### {i18n.round_1}

| # | {i18n.brand_name_col} | {i18n.meaning_col} | .com | .co.kr | .kr | .co.jp | .jp | {extra_tlds} |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | {name} | {meaning} | {status} | {status} | {status} | {status} | {status} | {status} |
| 2 | ... | ... | ... | ... | ... | ... | ... | ... |

{if round_2_triggered}

### {i18n.round_2}

| # | {i18n.brand_name_col} | {i18n.meaning_col} | .com | .co.kr | .kr | .co.jp | .jp | {extra_tlds} |
|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | {name} | {meaning} | {status} | {status} | {status} | {status} | {status} | {status} |

{endif}

---

### {i18n.top_3}

1. **{name}.{best_tld}** — {recommendation_reason}
   - {i18n.available_tlds}: {available_tlds_list}
   - {i18n.meaning_col}: {meaning}

2. **{name}.{best_tld}** — {recommendation_reason}
   - {i18n.available_tlds}: {available_tlds_list}
   - {i18n.meaning_col}: {meaning}

3. **{name}.{best_tld}** — {recommendation_reason}
   - {i18n.available_tlds}: {available_tlds_list}
   - {i18n.meaning_col}: {meaning}

---

**{i18n.legend}**
✅ {i18n.available}
❌ {i18n.registered}
✅* {i18n.dns_estimated}
⚠️ {i18n.check_failed}

> 💡 {i18n.purchase_hint}
> {i18n.whois_disclaimer}
```

## Status Symbols

| Status Code | Symbol | Meaning |
|------------|--------|---------|
| AVAILABLE | ✅ | Confirmed available via whois |
| REGISTERED | ❌ | Already registered |
| LIKELY_AVAILABLE | ✅* | DNS-based estimation (whois unavailable) |
| UNKNOWN | ⚠️ | Check failed (timeout/error) |

## Recommendation Scoring

이름 추천 시 아래 점수 기준으로 정렬:

| Factor | Points | Description |
|--------|--------|-------------|
| .com available | +3 | 글로벌 기본 TLD |
| 2+ major TLDs available | +2 | 멀티 TLD 확보 가능 |
| Name length ≤ 7 chars | +1 | 짧고 기억하기 쉬움 |
| Easy pronunciation | +1 | 글로벌 발음 용이 |
| Clear meaning | +1 | 서비스 연관성 |
| No trademark conflict | +1 | 상표 안전 |

**Max Score**: 9점 (표시 접미사는 `{i18n.score_suffix}` 사용)
