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
  if (!p.startsWith("/api/sync/") && !p.startsWith("/api/push/") && p !== "/api/health/ingest" && p !== "/api/health/workouts" && p !== "/api/arrive") return false;
  try {
    const body = req.method === "POST" ? await readJson(req) : {}, code = String(req.headers["x-sync-code"] || body.code || url.searchParams.get("code") || "");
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
    if (p === "/api/health/ingest" && req.method === "POST") {
      if (body.test) return send(200, { ok: true, test: true, message: "Réception OK : rien n'a été enregistré (test)." }), true;
      const r = applyHealth(rec, body); if (r.applied.length) { rec.updatedAt = Date.now(); writeFile(fileOf(code), rec); }
      return send(200, { ok: true, date: r.date, applied: r.applied, ignored: r.ignored }), true;
    }
    if (p === "/api/health/workouts" && req.method === "GET") { // séances FitBeat à enregistrer dans Santé / Fitness par un raccourci (chaque séance n'est livrée qu'une fois)
      const sess = ((rec.data && rec.data.log && rec.data.log.sessions) || []).filter((x) => x.ts && Date.now() - x.ts < 3 * 864e5), done = new Set(rec.exported || []);
      const fresh = sess.filter((x) => !done.has(x.ts)), tz = (rec.push && rec.push.tz) || "Europe/Paris";
      const list = fresh.map((x) => ({ debut: new Date(x.ts - (x.min || 0) * 60000).toISOString(), fin: new Date(x.ts).toISOString(), minutes: Math.max(1, Math.round(x.min || 0)), kcal: Math.round(x.kcal || 0), titre: String(((rec.data.dayTitles || {})[x.day]) || x.day || "Musculation").slice(0, 60), type: "Musculation" }));
      if (fresh.length && url.searchParams.get("marquer") !== "non") { rec.exported = [...(rec.exported || []), ...fresh.map((x) => x.ts)].slice(-300); writeFile(fileOf(code), rec); }
      return send(200, { ok: true, nombre: list.length, tz, seances: list }), true;
    }
    if (p === "/api/arrive") { // appelé par l'automatisation « Arriver » du Raccourci iPhone
      const v = vapid(req.headers.host); if (!rec.push?.subs?.length || !v) return send(200, { ok: false, message: "Rappels non activés : active-les dans Profil." }), true;
      const d = rec.data || {}, plan = d.plan || {}, t = localNow(rec.push.tz || "Europe/Paris");
      const exos = plan[t.weekday] || [], sessions = (d.log && d.log.sessions) || [];
      if (!exos.length) return send(200, { ok: true, sent: false, message: "Jour de repos : rien à proposer." }), true;
      if (sessions.some((s) => s.date === t.date)) return send(200, { ok: true, sent: false, message: "Séance déjà faite aujourd'hui." }), true;
      if (rec.push.sent?.arrive === t.date) return send(200, { ok: true, sent: false, message: "Déjà proposé aujourd'hui." }), true;
      const title = d.dayTitles && d.dayTitles[t.weekday];
      let n = 0; for (const s of rec.push.subs) { try { await sendPush(s, { title: "Tu es à la salle", body: title ? `${title} : on lance la séance ?` : "On lance la séance ?", url: "/?start=1" }, v); n++; } catch {} }
      if (n) { rec.push.sent = { ...(rec.push.sent || {}), arrive: t.date }; writeFile(fileOf(code), rec); }
      return send(200, { ok: true, sent: n > 0 }), true;
    }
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
      if (p === "/api/push/rest") { // fin de repos : le serveur prévient le téléphone même écran verrouillé (le navigateur est alors endormi)
        clearTimeout(restTimers.get(code)); restTimers.delete(code);
        const sec = Math.round(Number(body.sec)); if (body.cancel || !(sec >= 10 && sec <= 900)) return send(200, { ok: true }), true;
        const v = vapid(req.headers.host); if (!v || !rec.push.subs.length) return send(200, { ok: false }), true;
        restTimers.set(code, setTimeout(async () => { restTimers.delete(code); const r = readFile(fileOf(code)); for (const s of (r?.push?.subs || [])) { try { await sendPush(s, { title: "Repos terminé", body: "C'est reparti !", url: "/" }, v); } catch {} } }, sec * 1000));
        return send(200, { ok: true }), true;
      }
      if (p === "/api/push/test") {
        const v = vapid(req.headers.host); if (!v) return send(503, { error: "Rappels indisponibles sur ce serveur" }), true;
        let ok = 0, ko = 0; for (const s of rec.push.subs) { try { await sendPush(s, { title: "FitBeat", body: "Notification de test : tout fonctionne.", url: "/" }, v); ok++; } catch { ko++; } }
        return send(200, { sent: ok, failed: ko }), true;
      }
    }
    return send(404, { error: "Route inconnue" }), true;
  } catch (e) { return send(e.status || 500, { error: e.message }), true; }
}

// ---- Apple Santé : un raccourci iPhone envoie ses valeurs ici (une appli web ne peut pas lire HealthKit)
const numOf = (v) => { if (typeof v === "number") return Number.isFinite(v) ? v : null; const m = String(v ?? "").replace(/(\d)[\s\u00a0\u202f](?=\d{3}\b)/g, "$1").replace(",", ".").match(/-?\d+(?:\.\d+)?/); return m ? parseFloat(m[0]) : null; };
function hoursOf(v) { // 7.5 | "7,5" | "7:12" | "7 h 12 min" | "7h12" | "7 heures 12 minutes"
  if (typeof v === "number") return v; const t = String(v).trim();
  let m = t.match(/^(\d+):(\d{2})(?::\d{2})?$/); if (m) return +m[1] + +m[2] / 60;
  m = t.match(/(\d+(?:[.,]\d+)?)\s*(?:h|hr|hrs|heures?)\s*(\d+)?/i); if (m) return parseFloat(m[1].replace(",", ".")) + (m[2] ? +m[2] / 60 : 0);
  m = t.match(/^(\d+(?:[.,]\d+)?)\s*(?:min|minutes?)$/i); if (m) return parseFloat(m[1].replace(",", ".")) / 60;
  return numOf(t);
}
function applyHealth(rec, b) {
  const tz = String(b.tz || (rec.push && rec.push.tz) || "Europe/Paris"), today = localNow(tz).date, date = /^\d{4}-\d{2}-\d{2}$/.test(String(b.date || "")) ? b.date : today;
  const pick = (...ks) => { for (const k of ks) if (b[k] !== undefined && b[k] !== null && String(b[k]).trim() !== "") return b[k]; };
  const vals = {}, ignored = [], put = (name, v, lo, hi, dec) => { if (v === null || v === undefined) return; if (!Number.isFinite(v) || v < lo || v > hi) ignored.push(name); else vals[name] = dec ? Math.round(v * dec) / dec : Math.round(v); };
  const sh = pick("sommeil", "sleep", "sleepHours", "sommeilHeures"), sm = pick("sommeilMinutes", "sleepMinutes"), ss = pick("sommeilSecondes", "sleepSeconds");
  put("sommeil", sh !== undefined ? hoursOf(sh) : sm !== undefined ? numOf(sm) / 60 : ss !== undefined ? numOf(ss) / 3600 : null, 0.5, 16, 100);
  const st = pick("pas", "steps"), w = pick("poids", "weight", "weightKg"), hr = pick("fcRepos", "restingHeartRate", "restingHR"), kc = pick("kcalActives", "activeEnergy", "activeKcal");
  const xm = pick("minExercice", "exerciseMinutes", "exercice"), sd = pick("heuresDebout", "standHours", "debout"), km = pick("distanceKm", "distance");
  put("minExercice", xm !== undefined ? numOf(xm) : null, 0, 1440); put("heuresDebout", sd !== undefined ? numOf(sd) : null, 0, 24); put("distanceKm", km !== undefined ? numOf(km) : null, 0, 300, 10);
  put("pas", st !== undefined ? numOf(st) : null, 0, 100000); put("poids", w !== undefined ? numOf(w) : null, 25, 300, 10); put("fcRepos", hr !== undefined ? numOf(hr) : null, 25, 220); put("kcalActives", kc !== undefined ? numOf(kc) : null, 0, 10000);
  const applied = Object.keys(vals); if (!applied.length) return { date, applied, ignored };
  const d = (rec.data = rec.data || {}); d._t = d._t || {}; d.checkin = d.checkin || {}; const now = Date.now(), e = { ...(d.checkin[date] || {}) };
  if (vals.sommeil !== undefined) { e.sleep = vals.sommeil; e.src = "sante"; delete e.bed; delete e.wake; }
  if (vals.pas !== undefined) e.steps = vals.pas; if (vals.fcRepos !== undefined) e.restHr = vals.fcRepos; if (vals.kcalActives !== undefined) e.activeKcal = vals.kcalActives;
  if (vals.minExercice !== undefined) e.exMin = vals.minExercice; if (vals.heuresDebout !== undefined) e.stand = vals.heuresDebout; if (vals.distanceKm !== undefined) e.km = vals.distanceKm;
  if (vals.poids !== undefined) { e.weight = vals.poids; if (d.profile && date === today && Math.abs((d.profile.weight || 0) - vals.poids) > 0.05) { d.profile = { ...d.profile, weight: vals.poids }; d._t.profile = now; } } // le poids alimente les calculs de calories
  e._t = now; d.checkin[date] = e; d.health = { ts: now, date, fields: applied }; d._t.health = now; rec.rev++;
  return { date, applied, ignored };
}

// ---- Rappels automatiques : lus dans les données synchronisées (programme, séances, disponibilités)
const restTimers = new Map();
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
