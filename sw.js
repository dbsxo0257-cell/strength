// 앱 파일만 저장해 두고(네트워크 우선), 서버(Supabase) 요청은 건드리지 않는다.
// shortcut: 오프라인에서 앱 화면은 열리지만 기록 저장·불러오기는 안 됨. 필요하면 로컬 대기열을 추가.
const C = 'wk-v1';
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(clients.claim()));
self.addEventListener('fetch', e => {
  const u = new URL(e.request.url);
  const mine = u.origin === location.origin, cdn = u.hostname === 'cdn.jsdelivr.net';
  if (e.request.method !== 'GET' || !(mine || cdn)) return;
  e.respondWith(fetch(e.request).then(r => {
    const copy = r.clone();
    caches.open(C).then(c => c.put(e.request, copy));
    return r;
  }).catch(() => caches.match(e.request)));
});
// 콕 찌르기 알림
self.addEventListener('push', e => {
  let d = {};
  try { d = e.data.json(); } catch (x) {}
  e.waitUntil(self.registration.showNotification(d.title || '운동 기록', { body: d.body || '', icon: 'icons/icon-192.png' }));
});
self.addEventListener('notificationclick', e => {
  e.notification.close();
  e.waitUntil(clients.matchAll({ type: 'window' }).then(l => l.length ? l[0].focus() : clients.openWindow('./')));
});
