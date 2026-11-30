const C = "fitbeat-v5", FILES = ["./", "index.html", "app.js", "style.css", "fonts/oswald-latin-700-normal.woff2", "fonts/oswald-latin-600-normal.woff2", "manifest.json", "icon-192.png", "apple-touch-icon.png", "music/playlist.json"];
self.addEventListener("install", (e) => e.waitUntil(caches.open(C).then((c) => c.addAll(FILES))));
self.addEventListener("fetch", (e) => {
  if (e.request.method !== "GET") return;
  e.respondWith(fetch(e.request).catch(() => caches.match(e.request)));
});
