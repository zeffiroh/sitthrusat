const CACHE_NAME = 'sitthrusat-v10';

const CDN_CACHE_HOSTS = ['cdn.jsdelivr.net', 'fonts.gstatic.com', 'fonts.googleapis.com'];
const OFFLINE_URL = 'offline.html';

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE_NAME).then((cache) => cache.add(OFFLINE_URL)));
  self.skipWaiting();
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => k !== CACHE_NAME).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);

  if (url.origin !== location.origin) {
    if (!CDN_CACHE_HOSTS.includes(url.hostname)) return;
    e.respondWith(
      caches.open(CACHE_NAME).then(async (cache) => {
        const cached = await cache.match(req);
        if (cached) return cached;
        try {
          const resp = await fetch(req);
          if (resp && (resp.ok || resp.type === 'opaque')) cache.put(req, resp.clone());
          return resp;
        } catch (err) {
          return Response.error();
        }
      })
    );
    return;
  }

  e.respondWith(
    caches.open(CACHE_NAME).then(async (cache) => {
      // Network first so a deploy takes effect on the next load; cache only for offline use.
      try {
        const networkResp = await fetch(req, { cache: 'no-cache' });
        if (networkResp && networkResp.ok) cache.put(req, networkResp.clone());
        return networkResp;
      } catch {
        const cached = await cache.match(req);
        if (cached) return cached;
        if (req.mode === 'navigate') return caches.match(OFFLINE_URL);
        return Response.error();
      }
    })
  );
});
