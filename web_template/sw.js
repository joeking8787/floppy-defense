// tools/build_web.py fills these in. The version comes from the files themselves, so it changes whenever they do.
const CACHE_VERSION = '__VERSION__';
const FILES = __FILES__;

// On GitHub Pages, github.io is shared with the owner's other apps, so only ever touch our own caches.
// The first of these is ours; the others belong to earlier versions of the game.
const PREFIXES = ['floppy-grove-', 'floppy-defense-', 'familiars-'];
const CACHE = 'floppy-grove-' + CACHE_VERSION;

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
      .then((keys) => Promise.all(keys.filter((key) => PREFIXES.some((prefix) => key.startsWith(prefix)) && key !== CACHE).map((key) => caches.delete(key))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  const scope = self.registration.scope;
  if (request.method !== 'GET' || !request.url.startsWith(scope) || request.url.startsWith(scope + 'familiars/')) return;
  event.respondWith(
    caches.open(CACHE).then(async (cache) => {
      const saved = await cache.match(request.mode === 'navigate' ? './' : request, { ignoreSearch: true });
      return saved ?? fetch(request);
    }),
  );
});
