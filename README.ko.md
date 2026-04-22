[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh.md)

# domain-search — 브랜드 네임 & 도메인 파인더

브랜드/사이트 설명을 입력하면 브랜드 네임을 제안하고, whois 기반으로 도메인 가용성을 실시간 체크합니다.

SKILL.md의 트리거(`도메인 검색`, `브랜드 네임`, `도메인 찾아줘` 등)에 매칭되면 자동 실행되며, `/domain-search` 슬래시 커맨드로 직접 호출할 수도 있습니다. 영어(`domain search`, `brand name`, `find domain`), 일본어(`ドメイン検索`, `ブランド名`, `ドメイン探して`), 중국어 간체(`域名搜索`, `品牌名`, `找域名`) 트리거도 지원합니다.

## 빠른 시작

```
# 자동 트리거 (자연어)
도메인 검색해줘 AI 기반 번역 서비스
브랜드 네임 만들어줘 반려동물 건강관리 앱 --email user@gmail.com

# 슬래시 커맨드
/domain-search 프리랜서 매칭 플랫폼 --style short --tld io,dev --count 15
```

## 옵션

| 플래그 | 설명 | 기본값 |
|--------|------|--------|
| `--style <type>` | 네이밍 스타일 | `mixed` |
| `--count <n>` | 제안할 이름 수 | `10` |
| `--tld <list>` | 추가 TLD (쉼표 구분) | — |
| `--lang <ko\|en\|both>` | 네이밍 언어 | `en` |
| `--email <address>` | 결과를 이메일로 발송 | — |

### 네이밍 스타일

| 스타일 | 특징 | 예시 |
|--------|------|------|
| `short` | 4–6자, 임팩트 | Uber, Zoom, Bolt |
| `compound` | 두 단어 조합 | YouTube, PayPal |
| `creative` | 신조어/변형 | Spotify, Flickr |
| `descriptive` | 서비스 직접 설명 | Booking, Indeed |
| `mixed` | 모든 스타일 혼합 (기본) | — |

### 기본 TLD

`.com`, `.co.kr`, `.kr`, `.co.jp`, `.jp`

`--tld io,dev,ai` 로 추가 가능.

## 파이프라인

```
Phase 1: 요구사항 분석    📋  브랜드 설명 → 업종/타겟/톤 분석
Phase 2: 네임 생성        🏷️  스타일별 브랜드 네임 생성
Phase 3: 도메인 체크      🔍  whois 실시간 가용성 체크
Phase 4: 결과 & 추천      🏆  테이블 + TOP 3 추천 (9점 만점 스코어링)
Phase 5: 이메일 발송      ✉️  (--email) HTML 이메일 초안 생성
Phase 6: AI 비용 추정     💰  API 사용 시 예상 비용 산출
```

### Round 2 자동 트리거

1차 결과에서 `.com` 가용 이름이 2개 이하이면 자동으로 creative 스타일로 2차 제안을 생성합니다.

## 이메일 (`--email`)

Gmail MCP 연동이 필요합니다. 미설정 시 연동 안내 메시지를 출력하고 검색을 중단합니다.

```bash
/domain-search SaaS 마켓플레이스 --email user@gmail.com
```

이메일에 포함되는 내용:
- 1차/2차 제안 테이블 (HTML, ✅/❌ 시각화)
- 추천 TOP 3 하이라이트 카드
- AI 비용 추정 요약

> Gmail MCP에 `send_draft` 도구가 없어 초안 생성 후 원클릭 발송 링크를 제공합니다.

## AI 비용 추적

모든 실행에서 "API로 동일 작업을 수행했다면" 기준으로 추정 비용을 계산합니다.

| 시나리오 | 예상 비용 (Sonnet 기준) |
|---------|:----------------------:|
| 기본 (Round 1) | ~$0.06 |
| Round 2 포함 | ~$0.08 |
| Round 2 + Email | ~$0.14 |

## 스코어링 (9점 만점)

| 항목 | 점수 |
|------|:----:|
| `.com` 가용 | +3 |
| 주요 TLD 2개+ 가용 | +2 |
| 이름 길이 7자 이하 | +1 |
| 발음 용이성 | +1 |
| 의미 명확성 | +1 |
| 상표 충돌 가능성 낮음 | +1 |

## 파일 구조

```
domain-search/
├── SKILL.md                              # 실행 로직 (6-Phase)
├── README.md                             # 영어 (기본)
├── README.ko.md                          # 한국어 (이 파일)
├── README.ja.md                          # 일본어
├── README.zh.md                          # 중국어 간체
├── references/
│   ├── naming-strategies.md              # 네이밍 전략 5종 상세
│   ├── whois-patterns.md                 # TLD별 whois 파싱 패턴
│   └── ai-cost-reference.md              # AI 모델별 토큰 단가
├── assets/templates/
│   ├── results-table.md                  # 결과 출력 템플릿
│   └── email-template.md                 # HTML 이메일 템플릿
└── scripts/
    └── check-domain.sh                   # whois 체크 스크립트
```

## 예시

```
# 한국어 발음 기반 네이밍
도메인 찾아줘 한국 전통 음식 배달 앱 --lang ko

# 짧은 이름만, 추가 TLD
브랜드 네임 만들어줘 클라우드 IDE --style short --tld io,dev --count 20

# 결과를 이메일로
도메인 검색해줘 게임 스트리밍 플랫폼 --email team@company.com --style compound
```

## 제한 사항

- whois 조회는 rate limiting 적용 (1초 간격, 5개마다 2초 추가 대기)
- `.app`, `.dev` TLD는 whois 서버 접근 불가 시 DNS fallback 사용 (✅\* 표시)
- 이메일 자동 발송 불가 (Gmail MCP 제한) — 초안 + 원클릭 발송 링크 제공
- 도메인 가격 비교 미제공 (레지스트라마다 다름)

## 라이선스

MIT
