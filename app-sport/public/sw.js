const C = "fitbeat-v15", FILES = ["./", "index.html", "app.js", "style.css", "fonts/sora-latin-600-normal.woff2", "fonts/sora-latin-700-normal.woff2", "fonts/sora-latin-800-normal.woff2", "fig.png", "manifest.json", "icon-192.png", "apple-touch-icon.png", "music/playlist.json"];
self.addEventListener("install", (e) => e.waitUntil(caches.open(C).then((c) => c.addAll(FILES))));
self.addEventListener("fetch", (e) => {
  if (e.request.method !== "GET") return;
  e.respondWith(fetch(e.request).catch(() => caches.match(e.request)));
});

// Rappels : notification reçue du serveur, puis ouverture de l'appli au toucher
self.addEventListener("push", (e) => {
  let d = {}; try { d = e.data ? e.data.json() : {}; } catch { d = { title: "FitBeat", body: e.data ? e.data.text() : "" }; }
  e.waitUntil(self.registration.showNotification(d.title || "FitBeat", { body: d.body || "", icon: "icon-192.png", badge: "icon-192.png", data: { url: d.url || "/" }, tag: "fitbeat", vibrate: [300, 120, 300] }));
});
self.addEventListener("notificationclick", (e) => {
  e.notification.close();
  e.waitUntil(clients.matchAll({ type: "window", includeUncontrolled: true }).then((list) => { for (const c of list) if ("focus" in c) return c.focus(); return clients.openWindow((e.notification.data && e.notification.data.url) || "/"); }));
});
