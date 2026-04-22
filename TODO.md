  🥇 High Impact (실사용 체감 큼)                                                                                                                                                                              
                                                                                                                                                                                                               
  1. SNS 핸들 동시 체크 — Instagram·X·YouTube·TikTok·Threads에서 같은 핸들 가용성 확인. 도메인보다 SNS 선점이 더 중요한 케이스 많음. 각 플랫폼의 공개 HEAD /@handle 응답 코드로 판정.                        
   구현 난이도: 중 · Rate limit 관리 필요                                                                                                                                                                      
  2. 가격 비교 (주요 등록업체) — 가용 도메인별 Namecheap/Cloudflare Registrar/Gabia 첫해 + 갱신 가격. "가용 ✅" 만으로는 구매 결정 못 함.                                                                      
   난이도: 중 · 공식 price API 없는 곳은 페이지 스크랩                                                                                                                                                         
  3. TLD 프리셋 — --preset startup (com,io,ai,app,dev,co) / global / korea / japan / web3. 기본 5개는 너무 제한적.
   난이도: 낮음 · 문자열 매핑만                                                                                                                                                                                
  4. RDAP 전환 + 병렬 처리 — whois는 레거시·rate limit·timeout 잦음. ICANN TLD(.com/.net/.org 등)는 RDAP(JSON) 우선 + 비동기 병렬 쿼리로 체감 5~10배 빨라짐.
   난이도: 중상 · 현재 1s delay 구조 리팩토링 필요                                                                                                                                                           

  🥈 Medium Impact (품질 개선)

  5. 상표권 프리체크 — USPTO TESS + 한국 KIPRIS 오픈 API로 등록 상표 충돌 감지. "합법적으로 쓸 수 있는 이름" 필터.
   난이도: 중
  6. 네임 변형 자동 탐색 — 확정 후보 이름에 대해 복수형(-s), get- / try- / -hq 접두·접미, 하이픈 변형, 짧은 축약(ex: figma→fig`)을 자동 생성·체크. 메인 이름 탈락 시 백업 옵션.
   난이도: 낮음
  7. logo-maker 스킬 연계 — 추천 TOP 3에 대해 자동으로 SVG 로고 미리보기까지 같이 제시. 이름 감이 로고로 어떻게 보이는지 즉시 확인.
   난이도: 낮음 (스킬 호출 연결만)

  🥉 Nice-to-have (특정 케이스용)

  8. 다국어 발음·의미 체크 — 주요 6개 언어권에서 부정적 의미·이상한 발음 감지 (예: 영어에서 멀쩡한데 스페인어에서 부적절)
  9. DNS fallback 확장 — .app/.dev처럼 whois 제한된 TLD 뿐 아니라 모든 TLD 2차 확인
  10. 결과 캐싱 (SQLite) — 동일 이름 반복 조회 시 TTL 캐시로 rate limit 우회
  11. Web3 도메인 — .eth(ENS), .sol, .crypto 가용성 체크 (옵션)
  12. CSV/Notion export — --export csv|notion — 대량 브랜드 서치 시 정리용

  ---
  제 추천 순서

  개인적으로 1 → 3 → 7 → 2 → 4 순이 투자 대비 효과 최고라고 봅니다.
  - 1(SNS 핸들)은 "진짜 결정을 바꾸는" 정보
  - 3(프리셋)은 한나절이면 반영 가능한 꿀팁
  - 7(로고 연계)은 이미 갖고 있는 스킬을 연결만 하면 되는 공짜 이득
  - 2(가격)와 4(RDAP)는 구조 작업이지만 장기 ROI 큼

  어느 방향으로 갈지 정하시면 바로 구현 들어갈게요. 여러 개 묶어서 한 번에 해도 됩니다.