-- [4] 콕 찌르기 알림. Supabase 대시보드 > SQL Editor 에 통째로 붙여넣고 Run.
-- 여러 번 실행해도 안전합니다. 01_install.sql 을 먼저 실행한 뒤에 하세요.

-- 알림 받을 폰 정보 (본인만 읽고 쓰기)
create table if not exists public.push_subs (
  endpoint text  primary key,
  user_id  uuid  not null default auth.uid() references auth.users on delete cascade,
  sub      jsonb not null
);
alter table public.push_subs enable row level security;
drop policy if exists "push own" on public.push_subs;
create policy "push own" on public.push_subs for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
grant select, insert, update, delete on public.push_subs to authenticated;

-- 하루 1번 제한용. 서버 함수만 쓰므로 사용자 권한은 주지 않는다.
create table if not exists public.pokes (
  from_id uuid not null references auth.users on delete cascade,
  to_id   uuid not null references auth.users on delete cascade,
  day     date not null,
  primary key (from_id, to_id, day)
);
alter table public.pokes enable row level security;

grant select, insert, update, delete on public.push_subs, public.pokes to service_role;
grant select on public.profiles, public.logs to service_role;
