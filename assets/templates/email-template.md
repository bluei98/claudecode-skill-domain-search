# Domain Search Email Template

`--email` 플래그로 결과를 이메일 발송할 때 사용하는 HTML 템플릿. 모든 라벨은 `{i18n.KEY}` placeholder 를 사용하며, 실행 시 `references/i18n.md` 에서 활성 로케일에 맞게 치환됩니다.

로케일 결정: 입력 언어 감지 → 한/일/중 아니면 `en` fallback. `--locale` 로 override.

## Email Metadata

```yaml
subject: "{i18n.email_subject}"        # {summary}는 인라인 변수(30자 이내)
to: "{--email flag value}"
contentType: "text/html"
```

## HTML Template

```html
<html><body style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; color: #333; line-height: 1.6; max-width: 900px; margin: 0 auto; padding: 20px;">

<!-- Header -->
<h1 style="border-bottom: 2px solid #2563eb; padding-bottom: 10px;">{i18n.email_header}</h1>

<!-- Brand Description -->
<h3>{i18n.brand_description}</h3>
<blockquote style="background: #f0f4ff; border-left: 4px solid #2563eb; padding: 12px 16px; margin: 10px 0;">
{user_description}
</blockquote>

<!-- Analysis Summary -->
<h3>{i18n.analysis}</h3>
<ul>
<li><b>{i18n.industry}</b>: {industry}</li>
<li><b>{i18n.target}</b>: {target_market}</li>
<li><b>{i18n.tone}</b>: {tone}</li>
<li><b>{i18n.naming_style}</b>: {style}</li>
</ul>

<hr style="border: none; border-top: 1px solid #e5e7eb; margin: 24px 0;">

<!-- Round 1 Table -->
<h2>{i18n.round_1}</h2>
<table style="border-collapse: collapse; width: 100%; font-size: 14px;">
<thead>
<tr style="background: #f8fafc;">
<th style="border: 1px solid #e2e8f0; padding: 8px; text-align: left;">#</th>
<th style="border: 1px solid #e2e8f0; padding: 8px; text-align: left;">{i18n.brand_name_col}</th>
<th style="border: 1px solid #e2e8f0; padding: 8px; text-align: left;">{i18n.meaning_col}</th>
<!-- TLD columns: repeat for each TLD -->
<th style="border: 1px solid #e2e8f0; padding: 8px; text-align: center;">.{tld}</th>
</tr>
</thead>
<tbody>
<!-- Normal row -->
<tr>
<td style="border: 1px solid #e2e8f0; padding: 8px;">{n}</td>
<td style="border: 1px solid #e2e8f0; padding: 8px;">{name}</td>
<td style="border: 1px solid #e2e8f0; padding: 8px;">{meaning}</td>
<td style="border: 1px solid #e2e8f0; padding: 8px; text-align: center;">{status_symbol}</td>
</tr>

<!-- Highlighted row (when .com is available) -->
<tr style="background: #ecfdf5;">
<td style="border: 1px solid #e2e8f0; padding: 8px;"><b>{n}</b></td>
<td style="border: 1px solid #e2e8f0; padding: 8px;"><b>{name}</b></td>
<td style="border: 1px solid #e2e8f0; padding: 8px;"><b>{meaning}</b></td>
<td style="border: 1px solid #e2e8f0; padding: 8px; text-align: center;"><b>{status_symbol}</b></td>
</tr>
</tbody>
</table>

<!-- Round 2 Table (conditional: only if round 2 was triggered) -->
<hr style="border: none; border-top: 1px solid #e5e7eb; margin: 24px 0;">
<h2>{i18n.round_2}</h2>
<!-- Same table structure as Round 1 -->

<hr style="border: none; border-top: 1px solid #e5e7eb; margin: 24px 0;">

<!-- Top 3 Recommendations -->
<h2 style="color: #2563eb;">🏆 {i18n.top_3}</h2>

<!-- Recommendation Card (repeat 3x) -->
<div style="background: #f0fdf4; border: 1px solid #86efac; border-radius: 8px; padding: 16px; margin: 12px 0;">
<h3 style="margin-top: 0;">{rank}. {name}.{best_tld} — {score}{i18n.score_suffix}</h3>
<ul>
<li><b>{i18n.available_tlds}</b>: {available_tlds_comma_separated}</li>
<li><b>{i18n.meaning_col}</b>: {meaning}</li>
<li>{recommendation_reason}</li>
</ul>
</div>

<hr style="border: none; border-top: 1px solid #e5e7eb; margin: 24px 0;">

<!-- Footer -->
<p style="font-size: 13px; color: #6b7280;">
<b>{i18n.legend}</b>: ✅ {i18n.available} | ❌ {i18n.registered} | ✅* {i18n.dns_estimated} | ⚠️ {i18n.check_failed}<br>
<b>{i18n.query_time}</b>: {timestamp}<br>
<b>{i18n.note}</b>: {i18n.whois_disclaimer}
</p>

</body></html>
```

## Styling Rules

### Table Cell Styles (inline — 이메일 클라이언트 호환)

모든 스타일은 반드시 **inline style**로 작성 (이메일 클라이언트는 `<style>` 태그 무시함):

```yaml
base_cell: "border: 1px solid #e2e8f0; padding: 8px;"
header_cell: "border: 1px solid #e2e8f0; padding: 8px; text-align: left; background: #f8fafc;"
center_cell: "border: 1px solid #e2e8f0; padding: 8px; text-align: center;"
highlight_row: "background: #ecfdf5;"  # .com 가용 행
```

### Status Symbol Rendering

이메일에서 이모지 호환성:
- ✅ (`&#x2705;`) — 대부분 이메일 클라이언트 지원
- ❌ (`&#x274C;`) — 대부분 지원
- ⚠️ (`&#x26A0;&#xFE0F;`) — 일부 클라이언트에서 텍스트로 표시
- 대안: 이모지 대신 `<span style="color: green;">O</span>` / `<span style="color: red;">X</span>` 사용 가능

### Responsive Considerations

```yaml
responsive:
  max_width: "900px"
  mobile_note: "이메일 클라이언트별 렌더링 차이 있음"
  table_overflow: "수평 스크롤 불가 — TLD 5개 이하 권장"
  font_size: "14px (테이블), 16px (본문)"
```

## Subject Line Format

```
{i18n.email_subject}      # 예: en → "Domain search results — AI translation service"
                          #      ko → "도메인 검색 결과 — AI 번역 서비스"
                          #      ja → "ドメイン検索結果 — AI 翻訳サービス"
                          #      zh → "域名搜索结果 — AI 翻译服务"
```

`{summary}` 생성 규칙:
1. 사용자 입력에서 핵심 키워드 추출
2. 30자(영어 기준 60자) 이내로 축약
3. 예시:
   - "AI 기반 번역 서비스" → `AI 번역 서비스`
   - "프로그램 외주 및 CMS 플러그인 판매 마켓" → `프로그램 외주/플러그인 마켓플레이스`
   - "반려동물 건강관리 앱" → `반려동물 건강관리 앱`
