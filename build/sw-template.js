// Filled in by build/offline-plugin.js on every build.
const VERSION = '__VERSION__';
const FILES = __FILES__;

// github.io is shared with the owner's other apps, so only ever touch our own caches.
const PREFIX = 'floppy-defense-';
const CACHE = PREFIX + VERSION;

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches
      .open(CACHE)
      .then((cache) => cache.addAll(FILES.map((file) => new Request(file, { cache: 'reload' }))))
      .then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((key) => key.startsWith(PREFIX) && key !== CACHE).map((key) => caches.delete(key))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET' || !request.url.startsWith(self.registration.scope)) return;
  // The Godot version lives in this folder and has its own service worker.
  if (request.url.startsWith(`${self.registration.scope}familiars/`)) return;
  event.respondWith(
    caches.open(CACHE).then(async (cache) => {
      const saved = await cache.match(request.mode === 'navigate' ? './' : request, { ignoreSearch: true });
      return saved ?? fetch(request);
    }),
  );
});
