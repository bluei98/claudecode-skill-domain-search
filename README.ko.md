# 🌐 domain-search

> 브랜드/서비스 설명을 입력하면 네이밍 후보를 생성하고 여러 TLD에서 도메인 가용성을 한 번에 확인하는 Claude Code 스킬. 창업자·인디 해커·프로젝트 네이밍 중인 모두를 위해.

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

## 왜 만들었나

네이밍 루프: 브레인스토밍 → whois 열기 — 대기 — 또 whois — 대기 — `.com` 이미 선점됨 — 이름 다시 → 반복. **이 스킬은 그 루프를 명령 한 줄로 압축**하고, 바로 쓸 수 있는 랭킹된 숏리스트를 돌려줍니다.

```
"AI 번역 서비스"
           ↓
   [ 브랜드 네임 생성 · 후보 10개 ]
           ↓
   nexora · lingui · phraya · kinto · ...
           ↓
   whois · .com · .co.kr · .kr · .co.jp · .jp
           ↓
   ✅ nexora.com     ❌ lingui.com
   ✅ lingui.io      ✅ phraya.com
           ↓
   TOP 3 추천 · 9점 만점 스코어링
```

## 주요 기능

- 🏷️ **네이밍 스타일 5종** — short / compound / creative / descriptive / mixed
- 🔍 **실시간 whois** — 기본 5개 TLD (`.com .co.kr .kr .co.jp .jp`) + 커스텀 TLD 추가
- 📊 **9점 만점 스코어링** — `.com` 가용성·길이·발음·의미·상표 충돌 위험으로 랭킹
- 🔁 **Round-2 자동 트리거** — 1라운드에서 `.com` 가용 이름이 2개 이하면 `creative` 스타일로 자동 재생성
- 🌏 **다국어** — 입력·출력 모두 영/한/일/중 지원
- ✉️ **이메일 전송** *(옵션)* — Gmail MCP 기반 HTML 이메일 초안 + 원클릭 발송 링크
- 💰 **AI 비용 추정** — 실행마다 예상 API 비용 리포트
- 🛡️ **Rate-limit 친화** — whois 쿼리 간 1초 간격, 자동 백오프, `.app` / `.dev`은 DNS 폴백

## 빠른 시작

```bash
# 자연어 트리거
AI 번역 서비스 도메인 찾아줘

# 슬래시 커맨드 + 플래그
/domain-search 프리랜서 매칭 플랫폼 --style short --tld io,dev --count 15

# 이메일 발송
/domain-search SaaS 마켓플레이스 --email user@gmail.com
```

## 설치

디렉토리 단위로 배포됩니다. 위치:

```
~/.claude/skills/domain-search/
```

또는 git 서브모듈로 연결. 유일한 사전 요구사항은 `whois` 설치:

```bash
# Debian/Ubuntu
sudo apt install whois

# macOS (보통 기본 설치됨)
brew install whois
```

`--email` 사용 시 Claude Code에 Gmail MCP 연동 필요. 최초 실행 시 설정 안내가 출력됩니다.

## 트리거

`/domain-search` · `도메인 검색` · `브랜드 네임` · `도메인 찾아줘`

## 플래그

| 플래그 | 기본값 | 설명 |
|--------|--------|------|
| `<description>` | — | (필수) 브랜드·서비스 설명 |
| `--style <type>` | `mixed` | `short` / `compound` / `creative` / `descriptive` / `mixed` |
| `--count <n>` | `10` | 생성할 후보 개수 |
| `--tld <list>` | — | 추가 TLD (쉼표 구분, 기본 TLD에 합산) |
| `--lang <ko\|en\|both>` | `en` | 후보 네이밍 언어 |
| `--locale <en\|ko\|ja\|zh>` | 자동 감지 | 출력 라벨 언어 (`--lang` 과 별개) |
| `--email <address>` | — | 결과를 Gmail 초안으로 발송 |

### 기본 TLD

`.com · .co.kr · .kr · .co.jp · .jp` — `--tld` 로 확장 또는 대체.

## 네이밍 스타일

| 스타일 | 특징 | 예시 |
|--------|------|------|
| `short` | 4–6자, 임팩트 | Uber · Zoom · Bolt |
| `compound` | 두 단어 조합 | YouTube · PayPal |
| `creative` | 신조어·철자 변형 | Spotify · Flickr |
| `descriptive` | 서비스 직접 설명 | Booking · Indeed |
| `mixed` *(기본)* | 모든 스타일 혼합 | — |

## 파이프라인

```
Phase 1  📋  요구사항 분석 — 업종/타겟/톤/키워드
Phase 2  🏷️  스타일별 브랜드 네임 생성
Phase 3  🔍  전체 TLD 실시간 whois 체크
Phase 4  🏆  점수 산정 + TOP 3 추천
Phase 5  ✉️  (--email) HTML 이메일 초안
Phase 6  💰  AI 비용 요약
```

### Round 2 자동 트리거

1라운드에서 **`.com` 가용 이름이 2개 이하**면, 자동으로 `creative` 스타일 2라운드가 실행됩니다.

## 스코어링 (9점 만점)

| 항목 | 점수 |
|------|:----:|
| `.com` 가용 | +3 |
| 주요 TLD 2개 이상 가용 | +2 |
| 이름 길이 7자 이하 | +1 |
| 발음 용이성 | +1 |
| 의미 명확성 | +1 |
| 상표권 충돌 위험 낮음 | +1 |

## AI 비용 추정

모든 실행이 "같은 작업을 API로 했을 때" 예상 비용으로 마무리됩니다:

| 시나리오 | 추정치 (Sonnet 기준) |
|---------|:-------------:|
| 기본 (Round 1) | ~$0.06 |
| Round 2 포함 | ~$0.08 |
| Round 2 + 이메일 | ~$0.14 |

## 팁

> 💡 `--lang ko --locale en` 조합은 한국어 발음 기반 네이밍을 영어 라벨로 보여줘요. 국내용 브랜드를 해외 투자자에 피치할 때 유용.
>
> 💡 경쟁 심한 카테고리는 `--style creative --count 20` 으로 신조어 후보를 늘리세요. `.com` 가용 확률↑
>
> 💡 `.app` / `.dev` whois 서버는 불안정 — 스킬이 DNS 폴백으로 추정하며 `✅*` 로 표기합니다 (whois 미확인, DNS 기반 추정).

## 제약사항

- whois rate limit: 쿼리당 1초, 5쿼리마다 +2초 추가. 실행시간 ≈ `count × TLD수 × 1.2초`
- `.app` / `.dev` DNS 폴백은 best-effort 추정 (보장 X)
- Gmail MCP 에 `send_draft` 도구가 없어서 자동 발송 불가 — 초안 + 원클릭 링크 제공
- 등록업체별 가격 비교 미지원

## 로드맵

- [ ] SNS 핸들 동시 체크 (Instagram · X · Threads · TikTok · YouTube)
- [ ] 등록업체 가격 비교 (Namecheap · Cloudflare · Gabia)
- [ ] TLD 프리셋 (`--preset startup|global|korea|japan|web3`)
- [ ] RDAP 기본 경로 전환 (더 빠르고 JSON 네이티브)
- [ ] 상표권 프리체크 (USPTO · KIPRIS)
- [ ] `logo-maker` 스킬 연계 — TOP 3 로고 미리보기

## 라이선스

[MIT](LICENSE) © Haru

## 만든 사람

**Haru** — 메이커와 작가들을 위한 도구를 만듭니다.

- 🧵 Threads · [@life.of.haru](https://www.threads.net/@life.of.haru)
- 📷 Instagram · [@life.of.haru](https://www.instagram.com/life.of.haru)
- ✍️ 블로그 · [harulogs.com](https://harulogs.com/ko)

이 스킬이 시간을 아껴줬다면 ⭐ 한 번 부탁드립니다.
