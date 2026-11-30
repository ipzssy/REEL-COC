// Synchronisation entre appareils et rappels (Web Push). Les données restent sur CE serveur : un fichier par code de synchro.
// Le code (24 caractères aléatoires, ~120 bits) tient lieu de mot de passe : qui le connaît peut lire et écrire les données.
const crypto = require("crypto");
const fs = require("fs");
const path = require("path");
let webpush = null; try { webpush = require("web-push"); } catch { /* rappels désactivés si le module manque */ }

const DATA_DIR = process.env.DATA_DIR || path.join(__dirname, "data");
fs.mkdirSync(DATA_DIR, { recursive: true });
const sha = (s) => crypto.createHash("sha256").update(s).digest("hex");
const okCode = (c) => typeof c === "string" && /^[a-z2-7]{24}$/.test(c);
const fileOf = (code) => path.join(DATA_DIR, sha(code) + ".json");
const readFile = (f) => { try { return JSON.parse(fs.readFileSync(f, "utf8")); } catch { return null; } };
const writeFile = (f, rec) => { const t = f + ".tmp"; fs.writeFileSync(t, JSON.stringify(rec)); fs.renameSync(t, f); };
const newCode = () => [...crypto.randomBytes(24)].map((b) => "abcdefghijklmnopqrstuvwxyz234567"[b % 32]).join("");

const hits = new Map();
function limited(req, bucket, max) {
  const ip = (req.headers["x-forwarded-for"] || req.socket.remoteAddress || "").split(",")[0].trim(), k = bucket + ":" + ip, now = Date.now();
  const arr = (hits.get(k) || []).filter((t) => now - t < 3600e3); arr.push(now); hits.set(k, arr); return arr.length > max;
}
async function readJson(req) {
  let raw = ""; for await (const c of req) { raw += c; if (raw.length > 3000000) throw Object.assign(new Error("Données trop volumineuses"), { status: 413 }); }
  try { return JSON.parse(raw || "{}"); } catch { throw Object.assign(new Error("Requête invalide"), { status: 400 }); }
}

function vapid(host) {
  if (!webpush) return null;
  const f = path.join(DATA_DIR, "vapid.json"); let v = readFile(f);
  if (!v) { v = { ...webpush.generateVAPIDKeys(), subject: process.env.VAPID_SUBJECT || `https://${host || "localhost"}` }; fs.writeFileSync(f, JSON.stringify(v), { mode: 0o600 }); }
  return v;
}
async function sendPush(sub, payload, v) { webpush.setVapidDetails(v.subject, v.publicKey, v.privateKey); return webpush.sendNotification(sub, JSON.stringify(payload), { TTL: 3600 }); }

async function handle(req, res, url, send) {
  const p = url.pathname;
  if (!p.startsWith("/api/sync/") && !p.startsWith("/api/push/")) return false;
  try {
    const code = String(req.headers["x-sync-code"] || ""), body = req.method === "POST" ? await readJson(req) : {};
    if (p === "/api/sync/create" && req.method === "POST") {
      if (limited(req, "create", 10)) return send(429, { error: "Trop de créations, réessaie plus tard" }), true;
      const c = newCode(); writeFile(fileOf(c), { rev: 1, createdAt: Date.now(), data: {} }); return send(200, { code: c }), true;
    }
    if (p === "/api/push/key" && req.method === "GET") {
      const v = vapid(req.headers.host); if (!v) return send(503, { error: "Rappels indisponibles sur ce serveur (module web-push manquant)" }), true;
      return send(200, { publicKey: v.publicKey }), true;
    }
    if (limited(req, "sync", 600)) return send(429, { error: "Trop de requêtes, réessaie dans un instant" }), true;
    const rec = okCode(code) ? readFile(fileOf(code)) : null;
    if (!rec) return send(404, { error: "Code de synchronisation inconnu" }), true;
    if (p === "/api/sync/get" && req.method === "GET") return send(200, { rev: rec.rev, data: rec.data || {} }), true;
    if (p === "/api/sync/put" && req.method === "POST") {
      if (!body.data || typeof body.data !== "object") return send(400, { error: "Données invalides" }), true;
      if (body.baseRev !== rec.rev) return send(409, { error: "Modifié entre-temps", rev: rec.rev }), true;
      rec.data = body.data; rec.rev++; rec.updatedAt = Date.now(); writeFile(fileOf(code), rec); return send(200, { rev: rec.rev }), true;
    }
    if (p.startsWith("/api/push/") && req.method === "POST") {
      const save = () => writeFile(fileOf(code), rec);
      rec.push = rec.push || { subs: [], enabled: false, tz: "Europe/Paris", time: "18:00", sent: {} };
      if (p === "/api/push/subscribe") {
        const s = body.subscription; if (!s?.endpoint?.startsWith("https://") || !s.keys?.p256dh || !s.keys?.auth) return send(400, { error: "Abonnement invalide" }), true;
        vapid(req.headers.host); rec.push.subs = [...rec.push.subs.filter((x) => x.endpoint !== s.endpoint), { endpoint: s.endpoint, keys: s.keys }].slice(-5);
        rec.push.enabled = true; if (body.tz) rec.push.tz = String(body.tz).slice(0, 60); if (/^\d\d:\d\d$/.test(body.time || "")) rec.push.time = body.time; save(); return send(200, { ok: true }), true;
      }
      if (p === "/api/push/settings") { if (/^\d\d:\d\d$/.test(body.time || "")) rec.push.time = body.time; if (body.tz) rec.push.tz = String(body.tz).slice(0, 60); if (typeof body.enabled === "boolean") rec.push.enabled = body.enabled; save(); return send(200, { ok: true }), true; }
      if (p === "/api/push/unsubscribe") { rec.push.subs = rec.push.subs.filter((x) => x.endpoint !== body.endpoint); if (!rec.push.subs.length) rec.push.enabled = false; save(); return send(200, { ok: true }), true; }
      if (p === "/api/push/test") {
        const v = vapid(req.headers.host); if (!v) return send(503, { error: "Rappels indisponibles sur ce serveur" }), true;
        let ok = 0, ko = 0; for (const s of rec.push.subs) { try { await sendPush(s, { title: "FitBeat", body: "Notification de test : tout fonctionne.", url: "/" }, v); ok++; } catch { ko++; } }
        return send(200, { sent: ok, failed: ko }), true;
      }
    }
    return send(404, { error: "Route inconnue" }), true;
  } catch (e) { return send(e.status || 500, { error: e.message }), true; }
}

// ---- Rappels automatiques : lus dans les données synchronisées (programme, séances, disponibilités)
function localNow(tz) {
  let parts; try { parts = new Intl.DateTimeFormat("fr-FR", { timeZone: tz, year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", hour12: false, weekday: "long" }).formatToParts(new Date()); }
  catch { return localNow("Europe/Paris"); }
  const g = (t) => parts.find((x) => x.type === t)?.value || ""; const wd = g("weekday"), hh = g("hour") === "24" ? "00" : g("hour");
  return { date: `${g("year")}-${g("month")}-${g("day")}`, hm: `${hh}:${g("minute")}`, weekday: wd.charAt(0).toUpperCase() + wd.slice(1) };
}
function addDaysStr(s, n) { const d = new Date(s + "T12:00:00Z"); d.setUTCDate(d.getUTCDate() + n); return d.toISOString().slice(0, 10); }
function pickMessage(rec, t) {
  const data = rec.data || {}, plan = data.plan || {}, sessions = (data.log && data.log.sessions) || [], prefs = data.prefs || {}, sent = rec.push.sent || {};
  if (t.weekday === "Lundi" && sent.bilan !== t.date) {
    const pws = addDaysStr(t.date, -7);
    if (sessions.some((s) => s.date >= pws && s.date < t.date) && data.seenReport !== pws) return { kind: "bilan", title: "Ton bilan de la semaine est prêt", body: "Ouvre FitBeat pour voir tes progrès et les décisions du coach." };
  }
  const training = (plan[t.weekday] || []).length > 0 && (prefs.days || []).includes(t.weekday);
  if (training && sent.seance !== t.date && !sessions.some((s) => s.date === t.date)) {
    const title = data.dayTitles && data.dayTitles[t.weekday]; return { kind: "seance", title: "C'est l'heure de ta séance", body: title ? `${t.weekday} : ${title}. Prêt ?` : "Prêt ?" };
  }
  return null;
}
async function tick() {
  if (!webpush) return;
  const v = readFile(path.join(DATA_DIR, "vapid.json")); if (!v) return;
  for (const name of fs.readdirSync(DATA_DIR)) {
    if (!/^[0-9a-f]{64}\.json$/.test(name)) continue;
    const f = path.join(DATA_DIR, name), rec = readFile(f); if (!rec?.push?.enabled || !rec.push.subs?.length) continue;
    const t = localNow(rec.push.tz || "Europe/Paris"); if (t.hm < (rec.push.time || "18:00")) continue;
    const msg = pickMessage(rec, t); if (!msg) continue;
    const dead = []; let any = false;
    for (const s of rec.push.subs) {
      try { await sendPush(s, { title: msg.title, body: msg.body, url: "/" }, v); any = true; }
      catch (e) { if (e.statusCode === 404 || e.statusCode === 410) dead.push(s.endpoint); else console.error("Push", e.statusCode || e.message); }
    }
    const fresh = readFile(f) || rec; // recharge : des données ont pu être synchronisées pendant l'envoi
    fresh.push = fresh.push || rec.push; fresh.push.subs = fresh.push.subs.filter((s) => !dead.includes(s.endpoint));
    if (any) fresh.push.sent = { ...(fresh.push.sent || {}), [msg.kind]: t.date };
    writeFile(f, fresh);
  }
}
function start() { if (webpush) setInterval(() => tick().catch((e) => console.error("tick", e.message)), Number(process.env.PUSH_TICK_MS) || 60000); }
module.exports = { handle, start, tick, DATA_DIR, pushAvailable: !!webpush };
