-- [1/2] 처음 설치 + 권한. Supabase 대시보드 > SQL Editor 에 통째로 붙여넣고 Run.
-- 여러 번 실행해도 안전합니다. (이미 있는 것은 건너뛰거나 새로 덮어씀)

create table if not exists profiles (
  id   uuid primary key references auth.users on delete cascade,
  name text not null
);

create table if not exists logs (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  id      text not null,
  data    jsonb not null,
  primary key (user_id, id)
);

alter table profiles enable row level security;
alter table logs     enable row level security;

-- 로그인한 사람은 모두 읽기 가능 (친구 기록 보기)
drop policy if exists "profiles read" on profiles;
create policy "profiles read"   on profiles for select to authenticated using (true);
drop policy if exists "logs read" on logs;
create policy "logs read"       on logs     for select to authenticated using (true);

-- 쓰기·수정·삭제는 본인 것만
drop policy if exists "profiles insert" on profiles;
create policy "profiles insert" on profiles for insert to authenticated with check (id = auth.uid());
drop policy if exists "profiles update" on profiles;
create policy "profiles update" on profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
drop policy if exists "logs insert" on logs;
create policy "logs insert"     on logs     for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "logs update" on logs;
create policy "logs update"     on logs     for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "logs delete" on logs;
create policy "logs delete"     on logs     for delete to authenticated using (user_id = auth.uid());

-- 로그인한 사용자가 표를 쓸 수 있게 권한 부여 (없으면 'permission denied' 오류)
grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.logs     to authenticated;
