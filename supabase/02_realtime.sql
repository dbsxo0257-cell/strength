-- [2/2] 실시간 갱신 켜기 (친구가 저장하면 바로 보임). SQL Editor 에 붙여넣고 Run.
-- 01_install.sql 을 먼저 실행한 뒤에 하세요. 여러 번 실행해도 안전합니다.
-- 안 켜도 앱은 60초마다 새로 불러옵니다.

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'logs'
  ) then
    alter publication supabase_realtime add table public.logs;
  end if;
end $$;
