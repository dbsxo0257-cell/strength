-- [3] 나만 보는 저장 공간 (체중, 내 루틴). Supabase 대시보드 > SQL Editor 에 통째로 붙여넣고 Run.
-- 여러 번 실행해도 안전합니다. 01_install.sql 을 먼저 실행한 뒤에 하세요.
-- 일반 기록(logs)은 가입자 모두가 읽지만, 이 표는 본인만 읽고 쓸 수 있습니다.

create table if not exists public.mine (
  user_id uuid  not null default auth.uid() references auth.users on delete cascade,
  key     text  not null,   -- 'w_2026-12-21' = 체중, 'r_xxxx' = 루틴
  data    jsonb not null,
  primary key (user_id, key)
);

alter table public.mine enable row level security;

drop policy if exists "mine read" on public.mine;
create policy "mine read"   on public.mine for select to authenticated using (user_id = auth.uid());
drop policy if exists "mine insert" on public.mine;
create policy "mine insert" on public.mine for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "mine update" on public.mine;
create policy "mine update" on public.mine for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "mine delete" on public.mine;
create policy "mine delete" on public.mine for delete to authenticated using (user_id = auth.uid());

grant select, insert, update, delete on public.mine to authenticated;
