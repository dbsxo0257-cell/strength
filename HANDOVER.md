# 운동 기록 앱 인수인계

## 한 줄 요약
헬스·유산소·크로스핏(WOD)을 기록하고 친구와 서로의 기록을 볼 수 있는 웹앱. 앱 파일은 `index.html` 하나.
Claude 없이 동작하도록 Supabase(로그인+공용 DB)와 GitHub Pages(웹 주소)를 쓴다.

## 구성
| 역할 | 서비스 | 비고 |
|---|---|---|
| 웹 주소 | GitHub Pages | 저장소 Settings > Pages > main / root. 주소: `https://dbsxo0257-cell.github.io/strength/` |
| 로그인·DB | Supabase | 프로젝트 URL은 `index.html` 상단 `SB_URL`. 키는 공개용(publishable)이라 코드에 있어도 안전 |
| 테이블 | `supabase/setup.sql` | SQL Editor에서 한 번 실행. 표 2개(profiles, logs) + 행 단위 규칙(RLS) |

## Supabase 설정 체크리스트 (직접 해야 함)
1. `supabase/setup.sql` 실행 (표 만들기 + 로그인 사용자 권한 부여). 이미 표가 있는 프로젝트에서 전체를 다시 실행하면 'already exists'로 전부 취소되니, 마지막 `grant` 두 줄만 따로 실행
2. Authentication > Providers > Email 에서 **Confirm email 끄기** (친구가 메일 확인 없이 바로 가입)
3. 친구들이 가입을 끝내면 새 가입 허용을 끄기 (Authentication > Sign In / Providers). 안 끄면 링크를 아는 누구나 가입해서 모든 기록을 볼 수 있음
- `service_role` 키는 절대 코드나 깃허브에 넣지 말 것.

## 기능
- 헬스: 세트별 무게×횟수, 지난 기록 자동 채움, 휴식 타이머(종료 시 소리·진동)
- 유산소: 거리·시간, 페이스 자동 계산
- 크로스핏: For Time / AMRAP / EMOM, 동작 선택, 같은 WOD의 지난·최고 기록
- 목록(삭제는 두 번 눌러야 지워짐), 종목별 그래프, 친구 기록 보기(보기 전용)
- 백업: 목록 화면 아래 내보내기(JSON 파일) / 불러오기(같은 id는 덮어쓰고 없는 것만 추가)
- 로그인 없이 쓰기: 이 기기(localStorage `wk-local`)에만 저장. 서버로 옮겨지지 않음. 내보내기→로그인 후 불러오기로 옮길 수 있음.

## 데이터
- `logs(user_id, id, data jsonb)`: `data`가 기록 한 건
  - 헬스 `{id:'날짜_종목', t:'lift', date, ex, sets:[[무게,횟수]], ts}`
  - 유산소 `{id, t:'cardio', date, ex, dist, min, ts}`
  - 크로스핏 `{id, t:'cf', date, fmt:'ft|amrap|emom', moves, cap, rounds, reps, score, ts}` (score: FT=초, AMRAP=라운드*1000+추가횟수, EMOM=완료한 분)
- `profiles(id, name)`: 친구에게 보이는 이름
- 새로고침 없이는 친구의 새 기록이 안 보임(실시간 아님). 탭으로 돌아오면 자동 갱신.

## 정해진 것
- 종목 목록은 코드에 고정(`EX`, `CAT`). 사용자 추가 기능은 일부러 뺌. 필요하면 코드에 직접 추가.

## 확인한 것 / 안 한 것
- 확인함: 로그인 화면, 오류 안내, 기기 저장 모드, 저장·타이머·그래프·크로스핏 3형식, 내보내기·불러오기, 악성 문자열 이스케이프, 모바일 화면
- 확인함(실제 Supabase, 2026-12-21): 가입·로그인, 이름 저장, 기록 저장, 친구 기록 보기(보기 전용), 남의 기록 수정·삭제·위조 차단(RLS), 로그인 안 하면 읽기 불가
- 빠진 것: 실시간 갱신, 비밀번호 찾기 화면(Supabase 대시보드에서 재설정), 로컬→서버 자동 이전

## 이전 버전
- Claude 아티팩트 버전(https://claude.ai/artifact/2dnki6VoPxURHn9wj2ZQKh)은 별도로 남아 있고 이 코드와 저장소가 다름(DB 호환 안 됨). 깃허브 첫 커밋이 그 버전.

## 로컬 테스트
`python -m http.server 8765` 후 `http://localhost:8765`
