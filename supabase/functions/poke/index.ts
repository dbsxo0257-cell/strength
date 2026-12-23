// 콕 찌르기: 로그인한 사람이 { to: 친구 id } 를 보내면 친구 폰에 푸시 알림을 보낸다.
// 필요한 Secrets: VAPID_PUBLIC, VAPID_PRIVATE (SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY 는 자동)
import { createClient } from 'npm:@supabase/supabase-js@2';
import webpush from 'npm:web-push@3';

const MESSAGES = ['덤벨이 외로워해.']; // 문구를 늘리면 랜덤으로 나감
const IDLE_DAYS = 4;
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  try {
    const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
    const token = (req.headers.get('Authorization') || '').replace('Bearer ', '');
    const { data: auth } = await db.auth.getUser(token);
    const from = auth?.user?.id;
    if (!from) return json({ error: 'login' }, 401);
    const { to } = await req.json();
    if (typeof to !== 'string' || to === from) return json({ error: 'to' }, 400);

    const day = new Date(Date.now() + 9 * 36e5).toISOString().slice(0, 10); // 한국 날짜
    const last = await db.from('logs').select('d:data->>date').eq('user_id', to)
      .in('data->>t', ['lift', 'cardio', 'cf', 'session']).lte('data->>date', day)
      .order('data->>date', { ascending: false }).limit(1);
    if (last.error) throw last.error;
    const days = last.data[0] ? Math.round((Date.parse(day) - Date.parse(last.data[0].d)) / 864e5) : 0;
    if (days < IDLE_DAYS) return json({ result: 'active' });

    const subs = await db.from('push_subs').select('endpoint,sub').eq('user_id', to);
    if (subs.error) throw subs.error;
    if (!subs.data.length) return json({ result: 'nosub' });

    const row = { from_id: from, to_id: to, day };
    const ins = await db.from('pokes').insert(row);
    if (ins.error) {
      if (ins.error.code === '23505') return json({ result: 'already' });
      throw ins.error;
    }

    const me = await db.from('profiles').select('name').eq('id', from).maybeSingle();
    const payload = JSON.stringify({
      title: `${me.data?.name || '친구'} 👉 콕!`,
      body: `${MESSAGES[Math.floor(Math.random() * MESSAGES.length)]} ${days}일째야.`,
    });
    webpush.setVapidDetails('https://dbsxo0257-cell.github.io/strength/',
      Deno.env.get('VAPID_PUBLIC')!, Deno.env.get('VAPID_PRIVATE')!);
    let sent = 0;
    await Promise.all(subs.data.map(async (s) => {
      try { await webpush.sendNotification(s.sub, payload); sent++; }
      catch (e) {
        const code = (e as { statusCode?: number }).statusCode;
        if (code === 404 || code === 410) await db.from('push_subs').delete().eq('endpoint', s.endpoint); // 죽은 구독 정리
        else console.error(e);
      }
    }));
    if (!sent) { await db.from('pokes').delete().match(row); return json({ error: 'send' }, 502); }
    return json({ result: 'sent' });
  } catch (e) {
    console.error(e);
    return json({ error: 'server' }, 500);
  }
});
