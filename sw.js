const C='slabvault-v4',I='slabvault-img',F=['./','index.html','manifest.webmanifest','icon-192.png','icon-512.png'];
self.addEventListener('install',e=>e.waitUntil(caches.open(C).then(c=>c.addAll(F)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C&&x!==I).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{const u=new URL(e.request.url);if(e.request.method!=='GET')return;
  /* PSA images, cache-first. A view-only (opaque) copy, cached when a card showed the picture, can't be read by the app,
     so a request that needs to read it (mode cors: Download PSA scan) skips it and caches a readable copy instead (v3.20.0). */
  if(u.hostname.endsWith('cloudfront.net')){const cors=e.request.mode==='cors';
    e.respondWith(caches.open(I).then(c=>c.match(e.request).then(r=>{if(r&&!(cors&&r.type==='opaque'))return r;
      return fetch(e.request).then(n=>{if(n.ok||(n.type==='opaque'&&!r))c.put(e.request,n.clone());return n})})));return}
  if(u.origin!==location.origin)return;
  e.respondWith(fetch(e.request).then(r=>{if(r.ok){const c=r.clone();caches.open(C).then(x=>x.put(e.request,c))}return r}).catch(()=>caches.match(e.request,{ignoreSearch:true}).then(r=>r||caches.match('index.html'))))});
