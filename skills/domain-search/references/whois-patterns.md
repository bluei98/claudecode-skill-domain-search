# Whois Response Patterns by TLD

TLD별 whois 응답 파싱 패턴. 도메인 가용성 판별의 핵심 참조 문서.

## Critical Rules

```yaml
critical_gotchas:
  order_matters: "★ AVAILABLE 패턴을 REGISTERED보다 반드시 먼저 체크"
  substring_trap: "한국 도메인 — '등록되어 있지 않습니다'에 '등록'이 부분 문자열로 포함됨"
  timeout: "whois 조회 timeout 10초 설정 필수"
  rate_limit: "조회 간 최소 1초 간격, 5개마다 2초 추가 대기"
```

---

## Korean Domains (.co.kr, .kr)

**Whois Server**: `whois.kr` (KISA/KRNIC)

**응답 언어**: 한국어 / 영어 혼합

### AVAILABLE 패턴
```
위의 도메인이름은 등록되어 있지 않습니다.
The requested domain was not found in the Registry or Registrar's WHOIS server.
```

### REGISTERED 패턴
```
등록일                       : 2020. 03. 15.
Registered Date              : 2020. 03. 15.
```

### 판별 로직
```bash
# ★ 순서 중요: available을 먼저 체크!
if echo "$res" | grep -q "등록되어 있지 않습니다\|was not found"; then
    echo "AVAILABLE"
elif echo "$res" | grep -qi "등록일\|Registered Date"; then
    echo "REGISTERED"
else
    echo "UNKNOWN"
fi
```

### 주의사항
- "등록되어 있지 않습니다" 문자열에 "등록"이 포함되어 있음
- "등록일" 체크를 먼저 하면 AVAILABLE을 REGISTERED로 오판함
- **반드시 "등록되어 있지 않습니다" 전체 문자열을 먼저 매칭**

---

## Japanese Domains (.jp, .co.jp)

**Whois Server**: `whois.jprs.jp` (JPRS)

**응답 언어**: 영어

### AVAILABLE 패턴
```
No match!!
```
주의: 느낌표 2개 (`!!`)

### REGISTERED 패턴
```
[Domain Name]                   EXAMPLE.JP
[Registrant]                    Example Corp.
[Created on]                    2020/03/15
```
주의: 대괄호 `[]` 포함

### 판별 로직
```bash
if echo "$res" | grep -q "No match!!"; then
    echo "AVAILABLE"
elif echo "$res" | grep -qi "\[Domain Name\]"; then
    echo "REGISTERED"
else
    echo "UNKNOWN"
fi
```

---

## Generic TLDs (.com, .net, .org, .info, .biz)

**Whois Server**: varies (Verisign for .com/.net)

### AVAILABLE 패턴
```
No match for domain "EXAMPLE.COM".
No match for "EXAMPLE.COM".
NOT FOUND
```

### REGISTERED 패턴
```
   Domain Name: EXAMPLE.COM
   Registry Domain ID: 12345_DOMAIN_COM-VRSN
   Creation Date: 2020-03-15T00:00:00Z
```
주의: "Domain Name:"이 줄 시작(공백 포함)에 있어야 함. whois 안내문에도 "Domain Name"이 나올 수 있음.

### 판별 로직
```bash
if echo "$res" | grep -qi "No match for"; then
    echo "AVAILABLE"
elif echo "$res" | grep -qi "^[[:space:]]*Domain Name:"; then
    echo "REGISTERED"
else
    echo "UNKNOWN"
fi
```

---

## Google-managed TLDs (.app, .dev)

**Whois Server**: `whois.nic.google`

**특이사항**: DNS 환경에 따라 whois 서버 접근 불가 가능

### AVAILABLE 패턴
```
Domain not found.
NOT FOUND
```

### REGISTERED 패턴
```
Domain Name: example.app
Creation Date: 2020-03-15T00:00:00Z
```

### DNS Fallback (whois 접근 불가 시)
```bash
# host 명령어로 DNS 조회
host example.app

# 응답: "has address" → REGISTERED
# 응답: "not found" / NXDOMAIN → LIKELY_AVAILABLE
```

### 판별 로직
```bash
if echo "$res" | grep -qi "getaddrinfo.*not known"; then
    # whois 서버 접근 불가 → DNS fallback
    local dns_res
    dns_res=$(timeout 5 host "$domain" 2>&1)
    if echo "$dns_res" | grep -q "has address\|has IPv6"; then
        echo "REGISTERED"
    else
        echo "LIKELY_AVAILABLE"
    fi
elif echo "$res" | grep -qi "Domain Name:"; then
    echo "REGISTERED"
elif echo "$res" | grep -qi "NOT FOUND\|No match"; then
    echo "AVAILABLE"
else
    echo "UNKNOWN"
fi
```

### 주의사항
- `LIKELY_AVAILABLE`은 100% 보장 아님 → 출력 시 `✅*` 사용
- 도메인이 등록되었으나 DNS 미설정 = NXDOMAIN → 오판 가능
- 최종 가용성은 레지스트라에서 확인 필요

---

## Other TLDs (기타)

범용 패턴 매칭 (정확도 낮음):

### AVAILABLE 패턴 (OR 매칭)
```
No match
NOT FOUND
No entries found
No Data Found
Domain not found
AVAILABLE
is free
Status: free
```

### REGISTERED 패턴 (OR 매칭)
```
Domain Name: (줄 시작)
Creation Date:
Registered Date
created:
```

### 판별 로직
```bash
if echo "$res" | grep -qi "No match\|NOT FOUND\|No entries found\|No Data Found\|Domain not found\|AVAILABLE\|is free"; then
    echo "AVAILABLE"
elif echo "$res" | grep -qi "^[[:space:]]*Domain Name:\|Creation Date:\|Registered Date\|created:"; then
    echo "REGISTERED"
else
    echo "UNKNOWN"
fi
```

---

## TLD Reference Table

| TLD | Whois Server | Available Pattern | Registered Pattern | Notes |
|-----|-------------|-------------------|-------------------|-------|
| `.com` | whois.verisign-grs.com | "No match for" | "Domain Name:" | 가장 정확 |
| `.net` | whois.verisign-grs.com | "No match for" | "Domain Name:" | .com과 동일 |
| `.org` | whois.pir.org | "NOT FOUND" | "Domain Name:" | |
| `.co.kr` | whois.kr | "등록되어 있지 않습니다" | "등록일" | ★ 순서 주의 |
| `.kr` | whois.kr | "등록되어 있지 않습니다" | "등록일" | ★ 순서 주의 |
| `.co.jp` | whois.jprs.jp | "No match!!" | "[Domain Name]" | 느낌표 2개 |
| `.jp` | whois.jprs.jp | "No match!!" | "[Domain Name]" | 느낌표 2개 |
| `.app` | whois.nic.google | "NOT FOUND" | "Domain Name:" | DNS fallback |
| `.dev` | whois.nic.google | "NOT FOUND" | "Domain Name:" | DNS fallback |
| `.io` | whois.nic.io | "NOT FOUND\|is available" | "Domain Name:" | |
| `.ai` | whois.nic.ai | "NOT FOUND" | "Domain Name:" | 응답 느림 |

---

## Status Output Mapping

| Whois Result | Display | Meaning |
|-------------|---------|---------|
| `AVAILABLE` | ✅ | 구매 가능 확인됨 |
| `REGISTERED` | ❌ | 이미 등록됨 |
| `LIKELY_AVAILABLE` | ✅* | DNS 기반 추정 (whois 불가) |
| `UNKNOWN` | ⚠️ | 확인 실패 (timeout/오류) |

---

## Troubleshooting

| 증상 | 원인 | 해결 |
|------|------|------|
| 모든 결과 UNKNOWN | whois 미설치 | `apt install whois` 또는 `brew install whois` |
| timeout 다발 | rate limiting | 대기 시간 증가 (2-3초) |
| .kr 오판 (available→registered) | 순서 오류 | "등록되어 있지 않습니다" 먼저 체크 |
| .app/.dev 모두 UNKNOWN | DNS 차단 | 네트워크 확인, VPN 해제 |
| .jp "No match!" 미감지 | 느낌표 수 | 정확히 `!!` 2개 매칭 확인 |
