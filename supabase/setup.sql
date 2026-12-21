-- Supabase 대시보드 > SQL Editor 에 통째로 붙여넣고 Run 한 번만 실행하세요.

create table profiles (
  id   uuid primary key references auth.users on delete cascade,
  name text not null
);

create table logs (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  id      text not null,
  data    jsonb not null,
  primary key (user_id, id)
);

alter table profiles enable row level security;
alter table logs     enable row level security;

-- 로그인한 사람은 모두 읽기 가능 (친구 기록 보기)
create policy "profiles read"   on profiles for select to authenticated using (true);
create policy "logs read"       on logs     for select to authenticated using (true);

-- 쓰기·수정·삭제는 본인 것만
create policy "profiles insert" on profiles for insert to authenticated with check (id = auth.uid());
create policy "profiles update" on profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
create policy "logs insert"     on logs     for insert to authenticated with check (user_id = auth.uid());
create policy "logs update"     on logs     for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "logs delete"     on logs     for delete to authenticated using (user_id = auth.uid());

-- 로그인한 사용자가 표를 쓸 수 있게 권한 부여 (이게 없으면 'permission denied' 오류)
grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.logs     to authenticated;

-- 실시간 갱신(친구가 저장하면 바로 보임). 한 번만 실행. 이미 추가돼 있으면 오류가 나도 무시해도 됨.
alter publication supabase_realtime add table public.logs;
