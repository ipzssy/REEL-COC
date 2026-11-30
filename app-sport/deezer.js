// Playlist Deezer : résolution du lien collé par l'utilisateur et vérification via l'API publique (sans clé, playlists publiques).
const BASE = process.env.DEEZER_API_BASE || "https://api.deezer.com";
const ALLOWED = /(^|\.)(deezer\.com|deezer\.page\.link|dzr\.page\.link)$/i; // liste blanche : évite d'utiliser le serveur pour joindre n'importe quel site
const hits = new Map();
function limited(req, max) { const ip = (req.headers["x-forwarded-for"] || req.socket.remoteAddress || "").split(",")[0].trim(), now = Date.now(), arr = (hits.get(ip) || []).filter((t) => now - t < 3600e3); arr.push(now); hits.set(ip, arr); return arr.length > max; }

async function resolveId(input) {
  const raw = String(input || "").trim(); if (/^\d{3,}$/.test(raw)) return raw;
  let u; try { u = new URL(raw); } catch { return null; }
  for (let hop = 0; hop < 5; hop++) {
    if (u.protocol !== "https:" || !ALLOWED.test(u.hostname)) return null;
    const m = u.pathname.match(/\/playlist\/(\d+)/); if (m) return m[1];
    const r = await fetch(u, { redirect: "manual", signal: AbortSignal.timeout(8000), headers: { "user-agent": "Mozilla/5.0" } }), loc = r.headers.get("location");
    if (!loc) { const mm = (await r.text()).match(/deezer\.com\/(?:[a-z]{2}\/)?playlist\/(\d+)/); return mm ? mm[1] : null; } // lien court : l'identifiant est dans la page finale
    u = new URL(loc, u);
  }
  return null;
}

async function handle(req, res, url, send) {
  if (req.method !== "GET" || url.pathname !== "/api/deezer/playlist") return false;
  try {
    if (limited(req, 30)) return send(429, { error: "Trop de requêtes, réessaie plus tard." }), true;
    const id = await resolveId(url.searchParams.get("url"));
    if (!id) return send(400, { error: "Lien non reconnu : colle le lien d'une playlist Deezer (Partager, Copier le lien)." }), true;
    const r = await fetch(`${BASE}/playlist/${id}`, { signal: AbortSignal.timeout(8000) }), j = await r.json().catch(() => ({}));
    if (!r.ok || j.error || !j.id) return send(404, { error: "Playlist introuvable ou privée : rends-la publique dans Deezer, puis réessaie." }), true;
    return send(200, { id: String(j.id), title: String(j.title || "Playlist").slice(0, 120), nb_tracks: j.nb_tracks ?? null, creator: j.creator?.name ? String(j.creator.name).slice(0, 80) : null, picture: typeof j.picture_small === "string" && j.picture_small.startsWith("https://") ? j.picture_small : null, link: `https://www.deezer.com/playlist/${j.id}` }), true;
  } catch (e) { return send(502, { error: e.name === "TimeoutError" ? "Deezer ne répond pas, réessaie dans un instant." : "Impossible de joindre Deezer depuis le serveur." }), true; }
}
module.exports = { handle, resolveId };
