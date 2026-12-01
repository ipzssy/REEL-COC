// Serveur sans dépendance : fichiers statiques + proxy IA (la clé API reste côté serveur).
// Lancement : GEMINI_API_KEY=... (gratuit) et/ou ANTHROPIC_API_KEY=sk-... node server.js
const http = require("http");
const crypto = require("crypto");
const fs = require("fs");
const path = require("path");
const sync = require("./sync");
const deezer = require("./deezer");

const PORT = process.env.PORT || 3000;
const MODEL = process.env.MODEL || "claude-haiku-5-5";
const KEY = process.env.ANTHROPIC_API_KEY;
// Garde-fou « jamais rien payer » : l'IA payante (Anthropic) n'est utilisée que si ALLOW_PAID=1 est écrit explicitement dans /etc/fitbeat.env.
const PAID = process.env.ALLOW_PAID === "1" && !!KEY;
const TOKEN = process.env.APP_TOKEN; // code d'accès aux routes IA (l'appli elle-même reste ouverte)
const PUB = path.join(__dirname, "public");
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".css": "text/css", ".json": "application/json",
  ".mp4": "video/mp4", ".mp3": "audio/mpeg", ".ogg": "audio/ogg", ".wav": "audio/wav", ".png": "image/png", ".svg": "image/svg+xml" };

const GKEY = process.env.GEMINI_API_KEY;                       // clé gratuite Google AI Studio (optionnelle)
const GMODEL = process.env.GEMINI_MODEL || "gemini-flash-latest"; // à ajuster si Google renomme le modèle

// Choix du fournisseur : une photo ne part JAMAIS vers l'offre gratuite (Google peut réutiliser ces données) ;
// sinon Gemini gratuit s'il est configuré, sinon Anthropic. LLM_PROVIDER=anthropic|gemini force le choix.
const hasImages = (msgs) => msgs.some((m) => Array.isArray(m.content) && m.content.some((c) => c.type === "image"));
function provider(msgs = []) {
  if (hasImages(msgs) && PAID) return "anthropic";
  if (process.env.LLM_PROVIDER === "anthropic" && PAID) return "anthropic";
  if (GKEY) return "gemini";
  return PAID ? "anthropic" : null;
}

async function anthropic(system, messages, maxTokens) {
  let r;
  try {
    r = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST", signal: AbortSignal.timeout(40000),
      headers: { "content-type": "application/json", "x-api-key": KEY, "anthropic-version": "2023-06-01" },
      body: JSON.stringify({ model: MODEL, max_tokens: maxTokens, system, messages }),
    });
  } catch { throw Object.assign(new Error("L'IA ne répond pas (délai dépassé), réessaie dans un instant."), { status: 504 }); }
  const j = await r.json().catch(() => ({}));
  if (!r.ok) {
    console.error("Anthropic", r.status, j.error?.message);
    const msg = r.status === 401 || r.status === 403 ? "Clé Anthropic refusée." : r.status === 429 ? "Limite de requêtes atteinte, réessaie dans un instant." : r.status === 529 || r.status >= 500 ? "L'IA est surchargée, réessaie dans une minute." : "Erreur de l'IA, réessaie.";
    throw Object.assign(new Error(msg), { status: r.status === 429 ? 429 : 502 });
  }
  return j.content.map((b) => b.text || "").join("");
}

const GMODELS = [GMODEL, ...(process.env.GEMINI_FALLBACKS || "gemini-flash-lite-latest").split(",").map((m) => m.trim()).filter(Boolean)].filter((m, k, arr) => arr.indexOf(m) === k);
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
async function geminiOnce(model, system, messages, maxTokens, timeoutMs, allowImages) {
  const contents = messages.map((m) => ({
    role: m.role === "assistant" ? "model" : "user",
    // une image n'est transmise à Gemini (offre gratuite) que si la route le demande explicitement (scanner de machines) : jamais la photo du corps
    parts: Array.isArray(m.content) ? m.content.map((c) => (c.type === "image" ? (allowImages ? { inlineData: { mimeType: c.source.media_type, data: c.source.data } } : null) : { text: c.text })).filter(Boolean) : [{ text: String(m.content) }],
  }));
  let r;
  try {
    r = await fetch(`${process.env.GEMINI_BASE || "https://generativelanguage.googleapis.com/v1beta"}/models/${encodeURIComponent(model)}:generateContent`, {
      method: "POST", signal: AbortSignal.timeout(timeoutMs),
      headers: { "content-type": "application/json", "x-goog-api-key": GKEY },
      // marge large : certains modèles dépensent une partie du budget en réflexion interne
      body: JSON.stringify({ systemInstruction: { parts: [{ text: system }] }, contents, generationConfig: { maxOutputTokens: Math.max(maxTokens, 700) * 3, temperature: 0.6 } }),
    });
  } catch (e) { console.error("Gemini", model, "sans réponse :", e.name, e.cause?.code || e.message); throw Object.assign(new Error("délai"), { kind: "busy" }); }
  const j = await r.json().catch(() => ({}));
  if (!r.ok) {
    console.error("Gemini", model, r.status, j.error?.message);
    const kind = r.status === 429 ? "quota" : r.status === 400 || r.status === 403 || r.status === 404 ? "auth" : "busy";
    throw Object.assign(new Error(kind), { kind });
  }
  const text = (j.candidates?.[0]?.content?.parts || []).map((p) => p.text || "").join("").trim();
  if (!text) throw Object.assign(new Error("vide"), { kind: "busy" });
  return text;
}
// Surcharge ou quota sur un modèle : une 2e tentative, puis le modèle de secours ; les messages d'erreur sont en français.
const DEADLINE = Number(process.env.GEMINI_DEADLINE_MS) || 45000, CALL = Number(process.env.GEMINI_CALL_MS) || 20000; // total < 60 s (limite de nginx)
async function gemini(system, messages, maxTokens, allowImages) {
  const end = Date.now() + DEADLINE; let last = "busy";
  for (const [k, model] of GMODELS.entries()) {
    for (let t = 0; t < (k === 0 ? 2 : 1); t++) {
      const left = end - Date.now(); if (left < 3000) break;
      try { return await geminiOnce(model, system, messages, maxTokens, Math.min(CALL, left), allowImages); }
      catch (e) {
        last = e.kind || "busy";
        if (last === "auth" && k === 0) throw Object.assign(new Error("Clé ou modèle Gemini refusé : vérifie la clé et la variable GEMINI_MODEL du serveur."), { status: 502 });
        if (last === "busy" && t === 0 && k === 0 && end - Date.now() > 5000) await wait(1200);
      }
    }
  }
  throw Object.assign(new Error(last === "quota" ? "Quota gratuit de l'IA atteint : réessaie dans quelques minutes (ou demain)." : "L'IA gratuite est surchargée ou injoignable en ce moment : réessaie dans une minute."), { status: last === "quota" ? 429 : 503 });
}

async function claude(system, messages, maxTokens = 800, opts = {}) {
  const p = provider(messages);
  if (!p) throw Object.assign(new Error("Aucune IA gratuite configurée sur le serveur : ajoute une clé Gemini (script set-gemini-key.sh)."), { status: 503 });
  return p === "gemini" ? gemini(system, messages, maxTokens, !!opts.freeImages) : anthropic(system, messages, maxTokens);
}

const MEAL_SYS = `Tu es un nutritionniste. Réponds toujours en français. L'utilisateur décrit un repas (français). Estime les quantités raisonnables si absentes.
Réponds UNIQUEMENT par un JSON valide, sans texte autour :
{"items":[{"name":string,"qty":string,"kcal":number,"protein":number,"carbs":number,"fat":number}],"confidence":"haute"|"moyenne"|"faible","note":string}
kcal en kcal, macros en grammes, nombres entiers.`;

const PLAN_SYS = `Tu es un coach de musculation. Réponds toujours en français. Tu reçois les exercices choisis par l'utilisateur pour une séance, son profil (poids, taille, âge, sexe, niveau, objectif, matériel) et parfois une photo de son corps.
Pour CHAQUE exercice, dans le même ordre, donne séries, répétitions (nombre, fourchette "8-10" ou durée "45s") et temps de repos entre séries en secondes. Adapte au niveau, à l'objectif et au volume total de la séance (ne dépasse pas ~20 séries au total).
La photo sert uniquement à estimer grossièrement la corpulence et le niveau apparent. Ne donne aucun chiffre de masse grasse, aucun diagnostic. Si la photo est inutilisable, ignore-la. Sois prudent : en cas de doute, charge plus légère.
Réponds UNIQUEMENT par un JSON valide :
{"exercises":[{"name":string,"sets":number,"reps":string,"restSec":number,"note":string}],"restDays":string,"bodyNote":string,"confidence":"haute"|"moyenne"|"faible"}
"restDays" : conseil sur le nombre de jours de repos par semaine et la récupération (2 phrases max). "bodyNote" : une phrase sur ce que tu as retenu de la photo, vide s'il n'y en a pas. "note" : conseil technique court.`;

const MACHINE_SYS = `Tu es un coach de salle de sport. Réponds toujours en français. On te montre la photo d'une machine ou d'un appareil de musculation. Essaie de l'identifier ; si tu n'es pas sûr, dis-le et propose les 2 ou 3 hypothèses les plus probables. N'invente ni marque ni modèle que tu ne vois pas. Ignore les personnes présentes sur la photo et ne les décris pas.
Réponds UNIQUEMENT par un JSON valide :
{"identifie":true|false,"nom":string,"exercice":string,"confiance":"haute"|"moyenne"|"faible","alternatives":[string],"muscles":[string],"reglages":[string],"execution":[string],"erreurs":[string],"securite":[string],"resume":string}
"nom" : nom de la machine (ex. « Presse à cuisses inclinée »). "exercice" : nom de l'exercice principal à ajouter à un programme (ex. « Presse à cuisses »). "reglages" : réglages à faire avant de commencer (siège, dossier, butées, charge). "execution" : étapes courtes dans l'ordre. "erreurs" : erreurs fréquentes. "securite" : 2 conseils au maximum. Si la photo n'est pas une machine de sport ou est inutilisable, mets "identifie" à false et explique dans "resume".`;
const route = {
  "/api/meal": async ({ text }) => {
    if (!text || text.length > 500) throw Object.assign(new Error("Description invalide"), { status: 400 });
    const out = await claude(MEAL_SYS, [{ role: "user", content: text }], 600);
    const m = out.match(/\{[\s\S]*\}/);
    if (!m) throw Object.assign(new Error("Réponse IA illisible"), { status: 502 });
    const data = JSON.parse(m[0]);
    data.total = data.items.reduce((t, i) => ({
      kcal: t.kcal + (i.kcal | 0), protein: t.protein + (i.protein | 0),
      carbs: t.carbs + (i.carbs | 0), fat: t.fat + (i.fat | 0) }), { kcal: 0, protein: 0, carbs: 0, fat: 0 });
    return data;
  },
  "/api/plan": async ({ day, exercises, profile, photo }) => {
    if (!Array.isArray(exercises) || !exercises.length || exercises.length > 20) throw Object.assign(new Error("Liste d'exercices invalide"), { status: 400 });
    let photoIgnored = false;
    if (photo && !PAID) { photo = null; photoIgnored = true; } // IA gratuite seule : la photo n'est pas envoyée
    const names = exercises.map((e) => String(e).slice(0, 80));
    const content = [];
    if (photo) {
      const m = /^data:image\/(jpeg|png);base64,([A-Za-z0-9+/=]+)$/.exec(photo);
      if (!m || m[2].length > 2500000) throw Object.assign(new Error("Photo invalide ou trop lourde"), { status: 400 });
      content.push({ type: "image", source: { type: "base64", media_type: "image/" + m[1], data: m[2] } });
    }
    content.push({ type: "text", text: JSON.stringify({ jour: day, exercices: names, profil: profile }) });
    const out = await claude(PLAN_SYS, [{ role: "user", content }], 1500);
    const m = out.match(/\{[\s\S]*\}/);
    if (!m) throw Object.assign(new Error("Réponse IA illisible"), { status: 502 });
    const d = JSON.parse(m[0]);
    d.exercises = names.map((n, i) => { const e = (d.exercises || [])[i] || {}; return { name: n, sets: Math.min(10, Math.max(1, e.sets | 0 || 3)), reps: String(e.reps || "10"), restSec: Math.min(600, Math.max(15, e.restSec | 0 || 90)), note: String(e.note || "") }; });
    d.photoIgnored = photoIgnored;
    return d;
  },
  "/api/machine": async ({ image, hint }) => {
    const m = /^data:image\/(jpeg|png);base64,([A-Za-z0-9+/=]+)$/.exec(String(image || ""));
    if (!m || m[2].length > 2500000) throw Object.assign(new Error("Photo invalide ou trop lourde"), { status: 400 });
    const content = [{ type: "image", source: { type: "base64", media_type: "image/" + m[1], data: m[2] } }, { type: "text", text: hint ? `Précision de l'utilisateur : ${String(hint).slice(0, 200)}` : "Identifie cette machine." }];
    const out = await claude(MACHINE_SYS, [{ role: "user", content }], 1400, { freeImages: true }), j = out.match(/\{[\s\S]*\}/);
    if (!j) throw Object.assign(new Error("Réponse IA illisible : réessaie avec une photo plus nette."), { status: 502 });
    let d; try { d = JSON.parse(j[0]); } catch { throw Object.assign(new Error("Réponse IA illisible : réessaie."), { status: 502 }); }
    const str = (x, n) => String(x ?? "").slice(0, n), arr = (x, n = 8) => (Array.isArray(x) ? x.map((v) => str(v, 220)).filter(Boolean).slice(0, n) : []);
    return { identifie: !!d.identifie, nom: str(d.nom, 120), exercice: str(d.exercice, 120), confiance: ["haute", "moyenne", "faible"].includes(d.confiance) ? d.confiance : "faible", alternatives: arr(d.alternatives, 3), muscles: arr(d.muscles, 6), reglages: arr(d.reglages), execution: arr(d.execution, 10), erreurs: arr(d.erreurs, 5), securite: arr(d.securite, 3), resume: str(d.resume, 400) };
  },
  "/api/coach": async ({ messages, context }) => {
    if (!Array.isArray(messages) || !messages.length || messages.length > 30) throw Object.assign(new Error("Messages invalides"), { status: 400 });
    const clean = messages.slice(-12).map((m) => ({ role: m.role === "assistant" ? "assistant" : "user", content: String(m.content).slice(0, 2500) }));
    const sys = `Tu es le coach personnel de l'utilisateur. Réponds toujours en français (aucun mot anglais), en 6 phrases maximum, de façon concrète. Pas de conseil médical : en cas de douleur ou de pathologie, renvoie vers un médecin.
Tu as une MÉMOIRE PERMANENTE de l'utilisateur dans le contexte JSON ci-dessous (matériel, disponibilités, limites, notes retenues, séances précédentes, exercices maîtrisés ou difficiles). Utilise-la : ne lui redemande jamais ce qui s'y trouve.
Si l'utilisateur révèle dans son dernier message une information DURABLE le concernant (matériel qu'il a, douleur ou limite, préférence, objectif, disponibilité) qui n'est pas déjà dans la mémoire, ajoute à la toute fin de ta réponse une ligne par information, sous la forme [[MEMO: phrase courte à la 3e personne, ex. Épaule gauche sensible]]. N'en ajoute aucune sinon.
Contexte utilisateur (JSON) : ${JSON.stringify(context || {}).slice(0, 9000)}`;
    return { reply: await claude(sys, clean, 600) };
  },
};

// Limite par IP des routes IA (elles consomment ta clé API) : 40 requêtes / heure.
const hits = new Map();
function limited(req) {
  const ip = (req.headers["x-forwarded-for"] || req.socket.remoteAddress || "").split(",")[0].trim();
  const now = Date.now(), arr = (hits.get(ip) || []).filter((t) => now - t < 3600e3);
  arr.push(now); hits.set(ip, arr);
  return arr.length > 40;
}

function authorized(req) {
  if (!TOKEN) return true;
  const a = Buffer.from(String(req.headers["x-app-token"] || "")), b = Buffer.from(TOKEN);
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}

http.createServer(async (req, res) => {
  const send = (code, body, type = "application/json") => { res.writeHead(code, { "content-type": type }); res.end(typeof body === "string" || Buffer.isBuffer(body) ? body : JSON.stringify(body)); };
  const url = new URL(req.url, "http://x");
  if (await sync.handle(req, res, url, send)) return;
  if (await deezer.handle(req, res, url, send)) return;
  if (req.method === "POST" && route[url.pathname]) {
    if (limited(req)) return send(429, { error: "Trop de requêtes, réessaie plus tard" });
    let raw = ""; for await (const c of req) { raw += c; if (raw.length > 3000000) return send(413, { error: "Trop gros" }); }
    try {
      const body = JSON.parse(raw || "{}");
      // Le code d'accès ne protège que ce qui coûte de l'argent : l'offre Gemini gratuite n'a pas de facture (le risque se limite au quota),
      // donc aucun code à saisir. Il reste exigé dès que la requête partirait vers Anthropic (payant), photo comprise.
      const paid = provider() === "anthropic" || (url.pathname === "/api/plan" && body.photo && PAID);
      if (paid && !authorized(req)) return send(401, { error: "Code d'accès IA manquant ou incorrect (onglet Profil)" });
      send(200, await route[url.pathname](body));
    } catch (e) { send(e.status || 500, { error: e.message }); }
    return;
  }
  if (req.method === "GET" && url.pathname === "/api/status") { const p = provider(); return send(200, { provider: p, free: p === "gemini", needsCode: p !== "gemini" && !!TOKEN, model: p === "gemini" ? GMODEL : p === "anthropic" ? MODEL : null, photo: PAID, paidEnabled: PAID }); }
  let p = path.normalize(path.join(PUB, url.pathname === "/" ? "index.html" : decodeURIComponent(url.pathname)));
  if (!p.startsWith(PUB)) return send(403, "Interdit", "text/plain");
  fs.stat(p, (err, st) => {
    if (err || !st.isFile()) return send(404, "Introuvable", "text/plain");
    const type = TYPES[path.extname(p)] || "application/octet-stream", m = /^bytes=(\d*)-(\d*)$/.exec(req.headers.range || "");
    if (!m) { res.writeHead(200, { "content-type": type, "content-length": st.size, "accept-ranges": "bytes" }); return fs.createReadStream(p).pipe(res); }
    // Requêtes Range : indispensables pour lire les vidéos sur iPhone (Safari).
    let start = m[1] ? +m[1] : st.size - +m[2], end = m[1] && m[2] ? +m[2] : st.size - 1;
    end = Math.min(end, st.size - 1);
    if (!(start >= 0) || start > end) { res.writeHead(416, { "content-range": `bytes */${st.size}` }); return res.end(); }
    res.writeHead(206, { "content-type": type, "content-range": `bytes ${start}-${end}/${st.size}`, "content-length": end - start + 1, "accept-ranges": "bytes" });
    fs.createReadStream(p, { start, end }).pipe(res);
  });
}).listen(PORT, process.env.HOST || "127.0.0.1", () => { sync.start(); console.log(`http://localhost:${PORT}  (IA ${KEY && !PAID ? "[clé Anthropic IGNORÉE : ALLOW_PAID non activé] " : ""}${provider() === "gemini" ? "Gemini gratuit, modèle " + GMODEL : provider() === "anthropic" ? "Anthropic, modèle " + MODEL : "désactivée : GEMINI_API_KEY ou ANTHROPIC_API_KEY absente"}, ${TOKEN ? "code d'accès requis" : "SANS code d'accès"})`); });
