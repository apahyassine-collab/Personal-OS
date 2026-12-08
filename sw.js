/* PERSONAL OS — Service Worker for Offline App-Shell Caching */
const CACHE_NAME = 'personal-os-shell-v1';
const SHELL_ASSETS = [
  './',
  './index.html',
  './offline.html',
  './manifest.json',
  './css/themes.css',
  './css/style.css',
  './assets/icons/logo.svg',
  './assets/images/game-placeholder.svg',
  './js/config.js',
  './js/storage.js',
  './js/supabase-client.js',
  './js/supabase-sync.js',
  './js/auth.js',
  './js/themes.js',
  './js/timer.js',
  './js/study.js',
  './js/gym.js',
  './js/journal.js',
  './js/games.js',
  './js/app.js'
];

self.addEventListener('install', function (event) {
  event.waitUntil(
    caches.open(CACHE_NAME).then(function (cache) {
      return cache.addAll(SHELL_ASSETS);
    }).catch(function () {})
  );
  self.skipWaiting();
});

self.addEventListener('activate', function (event) {
  event.waitUntil(
    caches.keys().then(function (keys) {
      return Promise.all(
        keys.filter(function (k) { return k !== CACHE_NAME; }).map(function (k) { return caches.delete(k); })
      );
    })
  );
  self.clients.claim();
});

self.addEventListener('fetch', function (event) {
  const req = event.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // Never cache Supabase API calls or external CDN requests
  if (url.origin !== self.location.origin) return;

  event.respondWith(
    caches.match(req).then(function (cached) {
      return cached || fetch(req).then(function (resp) {
        if (resp && resp.status === 200) {
          const clone = resp.clone();
          caches.open(CACHE_NAME).then(function (c) { c.put(req, clone); });
        }
        return resp;
      });
    }).catch(function () {
      return caches.match('./index.html').then(function (r) {
        return r || caches.match('./offline.html');
      });
    })
  );
});
