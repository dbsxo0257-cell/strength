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
3. **비밀번호 찾기를 쓰려면** Authentication > URL Configuration 의 **Site URL**을 `https://dbsxo0257-cell.github.io/strength/` 로 바꾸고 Redirect URLs에도 같은 주소 추가. (기본값 localhost 그대로면 메일 링크가 엉뚱한 곳으로 감) 메일은 시간당 발송 횟수 제한이 있음
4. 실시간 갱신을 쓰려면 SQL Editor에서 `alter publication supabase_realtime add table public.logs;` 한 줄 실행
5. 친구들이 가입을 끝내면 새 가입 허용을 끄기 (Authentication > Sign In / Providers). 안 끄면 링크를 아는 누구나 가입해서 모든 기록을 볼 수 있음
- `service_role` 키는 절대 코드나 깃허브에 넣지 말 것.

## 기능
- 헬스: 세트별 무게×횟수, 지난 기록 자동 채움, 세트 누르면 수정(지난 날짜는 날짜 바꿔서 같은 화면에서 수정), 휴식 타이머(종료 시 소리·진동)
- 타이머: 끝나는 시각 기준 계산 + 화면 켜짐 유지(Wake Lock). 잠금 화면에서는 소리가 안 날 수 있음(푸시 알림 없음)
- 메모: 기록 화면 맨 아래 "오늘 메모"(날짜별 1개, 200자). 목록·달력에 카드로 표시. 데이터는 `{id:'날짜_memo', t:'memo', date, text}`
- 새 기록 알림: 저장 순간 토스트. 헬스=이전 최고 무게 초과, 유산소=최장 거리/최고 페이스(1km 이상), 크로스핏=같은 WOD 최고. 같은 종목의 이전 기록이 있을 때만(첫 기록은 알리지 않음), 같은 값이면 알리지 않음
- 달력: 월 단위, 운동한 날에 점, 날짜를 누르면 그날 기록, "이 날짜로 기록하기" 버튼
- 요약: 주간(월~일)/월간, 운동한 날·헬스 세트·총 볼륨·유산소·크로스핏 횟수와 지난 기간 대비
- 실시간 갱신: Supabase Realtime(`logs` 변경 시 다시 불러옴) + 60초마다 + 탭으로 돌아올 때. Realtime은 `supabase/setup.sql` 맨 끝 `alter publication` 한 줄을 실행해야 켜짐. 안 켜도 60초 주기로 갱신됨
- 비밀번호 찾기: 로그인 화면 > 메일 링크 > 새 비밀번호 입력
- 홈 화면 앱(PWA): `manifest.webmanifest`, `sw.js`, `icons/`. 아이콘과 전체 화면만 지원. 오프라인에서 기록 저장은 안 됨(앱 화면만 열림). `sw.js`는 네트워크 우선이라 새 버전이 바로 반영됨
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
- 확인함(로컬 브라우저): 세트 수정·취소·0회 거부, 타이머 화면 복귀 처리, 비밀번호 찾기 화면·오류 안내, 서비스워커·manifest·아이콘 로딩
- 확인함(로컬 브라우저): 메모 저장·삭제·날짜별 불러오기, 새 기록 알림(헬스·유산소·크로스핏, 첫 기록·같은 값 제외), 달력 이동·날짜 선택, 주간·월간 요약 수치와 지난 기간 대비, 메모 불러오기·검증
- 확인 못 함: **실시간 갱신(Realtime)**, 실제 폰에서 Wake Lock·소리·진동, 비밀번호 재설정 메일 링크 전체 흐름, 홈 화면 설치
- 빠진 것: 실시간 갱신, 유산소·크로스핏 기록 수정(지우고 다시 입력), 로컬→서버 자동 이전

## 이전 버전
- Claude 아티팩트 버전(https://claude.ai/artifact/2dnki6VoPxURHn9wj2ZQKh)은 별도로 남아 있고 이 코드와 저장소가 다름(DB 호환 안 됨). 깃허브 첫 커밋이 그 버전.

## 로컬 테스트
`python -m http.server 8765` 후 `http://localhost:8765`
