"use strict";
// ---------- Données ----------
const DAYS = ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"];
// Programme de départ (modifiable dans l'appli). Séries/reps : ceux de l'utilisateur ; temps de repos : estimation.
const V = (n, name, day = "lundi") => ({ type: "asset", url: `demos/${day}-${n}.mp4`, name });
const M = (n, name) => V(n, name, "mardi");
const J = (n, name) => V(n, name, "jeudi");
const F = (n, name) => V(n, name, "vendredi");
const S = (n, name) => V(n, name, "samedi");
const A = (n, name) => V(n, name, "abdos");
const ABS = () => [ // 2 exercices d'abdos, un jour sur deux : mardi, jeudi, samedi
  { name: "Crunch poulie haute", sets: 3, reps: "6", restSec: 90, note: "debout, dos arrondi, expire en bas", video: A(1, "Démo crunch poulie haute") },
  { name: "Crunch machine", sets: 3, reps: "6", restSec: 90, note: "assis, amplitude complète", video: A(2, "Démo crunch machine") },
];
const NECK = () => ({ name: "Cou (avec disque)", sets: 3, reps: "6", restSec: 90, note: "charge légère, mouvement lent et contrôlé", video: V(1, "Démo cou avec disque", "cou") }); // 2 fois par semaine : lundi et vendredi
const CURL = () => ({ name: "Curl concentré (poulie basse)", sets: 3, reps: "6", restSec: 75, note: "assis, penché en avant, coude contre la cuisse, un bras après l'autre", video: V(1, "Démo curl concentré poulie basse", "curl") }); // remplace le curl pupitre (lundi) et le curl incliné (samedi)
const SEED = { Lundi: [
  { name: "Développé incliné Smith", sets: 3, reps: "6", restSec: 120, note: "", video: V(1, "Démo Smith incliné") },
  { name: "Écartés pectoraux (machine / poulie)", sets: 3, reps: "6", restSec: 90, note: "", video: V(2, "Démo écartés pectoraux") },
  { name: "Développé couché", sets: 3, reps: "6", restSec: 120, note: "", video: V(3, "Démo développé couché") },
  CURL(),
  { name: "Curl marteau (enchaîné)", sets: 3, reps: "6", restSec: 60, note: "enchaîné avec flexion poignet", video: V(5, "Démo enchaînement") },
  { name: "Flexion poignet (avant-bras)", sets: 3, reps: "6", restSec: 60, note: "", video: V(5, "Démo enchaînement") },
  NECK(),
],
Mardi: [
  { name: "Tractions", sets: 3, reps: "6", restSec: 120, note: "", video: M(1, "Démo tractions") },
  { name: "Tirage vertical", sets: 3, reps: "6", restSec: 120, note: "", video: M(2, "Démo tirage vertical") },
  { name: "Tirage horizontal (barre)", sets: 3, reps: "6", restSec: 120, note: "", video: M(3, "Démo tirage horizontal") },
  { name: "Tirage horizontal (unilatéral)", sets: 3, reps: "6", restSec: 90, note: "", video: M(4, "Démo tirage unilatéral") },
  { name: "Triceps (enchaîné avec trapèzes)", sets: 3, reps: "6", restSec: 60, note: "enchaîné avec les trapèzes", video: M(5, "Démo enchaînement") },
  { name: "Trapèzes (enchaîné avec triceps)", sets: 3, reps: "6", restSec: 60, note: "enchaîné avec les triceps", video: M(5, "Démo enchaînement") },
  { name: "Extension triceps", sets: 3, reps: "6", restSec: 75, note: "", video: M(6, "Démo extension triceps") },
  ...ABS(),
],
Jeudi: [
  { name: "Flexion de jambes (ischio-jambiers)", sets: 3, reps: "6", restSec: 90, note: "", video: J(1, "Démo flexion de jambes") },
  { name: "Extension quadriceps", sets: 3, reps: "6", restSec: 90, note: "jusqu'à impossible", video: J(2, "Démo extension quadriceps") },
  { name: "Presse", sets: 3, reps: "6", restSec: 120, note: "", video: J(3, "Démo presse") },
  { name: "Fente bulgare", sets: 3, reps: "6", restSec: 120, note: "par jambe", video: J(4, "Démo fente bulgare") },
  { name: "Mollets (machine)", sets: 3, reps: "6", restSec: 75, note: "à ne pas oublier", video: J(5, "Démo mollets") },
  ...ABS(),
],
Vendredi: [
  { name: "Tirage prise neutre", sets: 3, reps: "6", restSec: 90, note: "", video: F(1, "Démo tirage prise neutre") },
  { name: "Développé incliné Smith", sets: 3, reps: "6", restSec: 120, note: "", video: F(2, "Démo incliné Smith") },
  { name: "Tirage unilatéral", sets: 3, reps: "6", restSec: 75, note: "", video: F(3, "Démo tirage unilatéral") },
  { name: "Écartée à la poulie", sets: 3, reps: "6", restSec: 75, note: "", video: F(4, "Démo écartée poulie") },
  NECK(),
],
Samedi: [
  CURL(),
  { name: "Extension triceps", sets: 3, reps: "6", restSec: 75, note: "", video: S(2, "Démo extension triceps") },
  { name: "Curl marteau", sets: 3, reps: "6", restSec: 75, note: "", video: S(3, "Démo curl marteau") },
  { name: "Extension poulie basse", sets: 3, reps: "6", restSec: 75, note: "", video: S(4, "Démo extension poulie basse") },
  { name: "Développé militaire Smith", sets: 3, reps: "6", restSec: 120, note: "", video: S(5, "Démo développé militaire") },
  { name: "Élévation latérale", sets: 3, reps: "6", restSec: 60, note: "", video: S(6, "Démo élévation latérale") },
  { name: "Oiseau", sets: 3, reps: "6", restSec: 60, note: "", video: S(7, "Démo oiseau") },
  ...ABS(),
] };
const MACHINES = { // machines de la salle (Fitness Park) utilisées pour le dos ; ne remplit que les notes vides
  "Tirage vertical": "machine Technogym Vertical Traction", "Tirage horizontal (barre)": "machine Technogym Low Row", "Tirage prise neutre": "machine Technogym Low Row (prises neutres)",
  "Tirage horizontal (unilatéral)": "machine Hammer Strength iso-latérale, un bras après l'autre", "Tirage unilatéral": "machine Hammer Strength iso-latérale, un bras après l'autre" };
for (const d in SEED) for (const e of SEED[d]) if (MACHINES[e.name] && !e.note) e.note = MACHINES[e.name];
const DROP = { // allègement : un seul exercice par muscle et par jour, moins de machines (jambes, épaules et trapèzes restent travaillés une fois par semaine, voulu)
  Lundi: ["Développé incliné Smith", "Écartés pectoraux (machine / poulie)", "Curl marteau (enchaîné)"], Mardi: ["Tirage vertical", "Tirage horizontal (unilatéral)", "Extension triceps"],
  Jeudi: ["Presse", "Extension quadriceps"], Vendredi: ["Tirage prise neutre", "Écartée à la poulie"], Samedi: ["Curl marteau", "Extension poulie basse", "Élévation latérale", "Oiseau"] };
for (const d in DROP) SEED[d] = SEED[d].filter((e) => !DROP[d].includes(e.name));
const REST = ["Mercredi", "Dimanche"]; // jours de repos choisis par l'utilisateur
const restFor = (d) => (d === "Jeudi" ? 105 : 150); // repos imposé : 1 min 45 le jeudi (jambes), 2 min 30 les autres jours
for (const d in SEED) for (const e of SEED[d]) e.restSec = restFor(d);
const DAYTITLE = { Lundi: "Pecs · Biceps · Cou", Mardi: "Dos · Triceps · Abdos", Jeudi: "Jambes · Abdos", Vendredi: "Pecs · Dos · Cou", Samedi: "Épaules · Bras · Abdos" };
const MOODS = ["Fatigué", "Correct", "Bonne énergie", "À bloc"];
const MET = 5.0; // musculation intensité modérée (Compendium of Physical Activities) : kcal = MET × kg × heures
const ACT = { sedentaire: 1.2, leger: 1.375, modere: 1.55, intense: 1.725 };
const GOAL = { perte: -400, maintien: 0, prise: 300 };
const LEVEL = { debutant: 1, intermediaire: 1, avance: 1 };

// ---------- Stockage ----------
const store = {
  get(k, d) { try { return JSON.parse(localStorage.getItem(k)) ?? d; } catch { return d; } },
  set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch { alert("Stockage plein ou bloqué : donnée non sauvegardée."); } },
  del(k) { try { localStorage.removeItem(k); } catch {} },
};
let profile = { weight: 70, height: 175, age: 30, sex: "m", activity: "modere", goal: "maintien", level: "debutant", equip: "salle complète", ...store.get("profile", {}) };
let plan = store.get("plan", Object.fromEntries(DAYS.map((d) => [d, []])));      // { Lundi: [{name,sets,reps,restSec,note}] }
let log = store.get("log", { sessions: [], meals: [] });
{ // un jour du programme de départ n'est injecté qu'une fois, et seulement s'il est vide
  const seeded = store.get("seededDays", store.get("seeded", false) ? ["Lundi"] : []); let changed = false;
  for (const d in SEED) if (!seeded.includes(d)) { if (!plan[d]?.length) plan[d] = SEED[d]; seeded.push(d); changed = true; }
  if (changed) { store.set("seededDays", seeded); store.set("plan", plan); }
}
if (store.get("planV", 1) < 2) { // v2 : 3 séries × 6 reps sur tous les exercices (demande de l'utilisateur)
  for (const d of DAYS) for (const e of plan[d] || []) { e.sets = 3; e.reps = "6"; if (/échec|séries|préciser|défaut/.test(e.note || "")) e.note = ""; }
  store.set("plan", plan); store.set("planV", 2);
}
if (store.get("planV", 1) < 3) { // v3 : repos automatique 1:45 (jambes) / 2:30 (autres jours)
  for (const d of DAYS) for (const e of plan[d] || []) e.restSec = restFor(d);
  store.set("plan", plan); store.set("planV", 3);
}
const RENAME = { "Pec fly (pec deck / poulie)": "Écartés pectoraux (machine / poulie)", "Leg curl": "Flexion de jambes (ischio-jambiers)", "Curl marteau (superset)": "Curl marteau (enchaîné)",
  "Triceps (superset)": "Triceps (enchaîné avec trapèzes)", "Trapèzes (superset)": "Trapèzes (enchaîné avec triceps)" };
const RENAME_VIDEO = { "Démo pec fly": "Démo écartés pectoraux", "Démo leg curl": "Démo flexion de jambes", "Démo superset": "Démo enchaînement" };
if (store.get("planV", 1) < 4) { // v4 : application entièrement en français
  for (const d of DAYS) for (const e of plan[d] || []) {
    e.name = RENAME[e.name] || e.name; if (e.note) e.note = e.note.replace(/superset/g, "enchaîné");
    if (e.video?.name) e.video.name = RENAME_VIDEO[e.video.name] || e.video.name;
  }
  for (const s of log.sessions) for (const e of s.exos || []) e.name = RENAME[e.name] || e.name;
  store.set("plan", plan); store.set("log", log); store.set("planV", 4);
}
if (store.get("planV", 1) < 5) { // v5 : l'ancien « Abdos » du jeudi est remplacé par deux exercices d'abdos, un jour sur deux (mardi, jeudi, samedi)
  plan.Jeudi = (plan.Jeudi || []).filter((e) => e.name !== "Abdos");
  for (const d of ["Mardi", "Jeudi", "Samedi"]) { plan[d] = plan[d] || []; if (plan[d].length) for (const e of ABS()) if (!plan[d].some((x) => x.name === e.name)) plan[d].push({ ...e, restSec: restFor(d) }); }
  store.set("plan", plan); store.set("planV", 5);
}
if (store.get("planV", 1) < 6) { // v6 : exercice du cou ajouté le lundi et le vendredi
  for (const d of ["Lundi", "Vendredi"]) if ((plan[d] || []).length && !plan[d].some((x) => x.name === "Cou (avec disque)")) plan[d].push({ ...NECK(), restSec: restFor(d) });
  store.set("plan", plan); store.set("planV", 6);
}
if (store.get("planV", 1) < 7) { // v7 : curl pupitre (lundi) et curl incliné (samedi) remplacés par le curl concentré à la poulie basse
  for (const [d, old] of [["Lundi", "Curl pupitre"], ["Samedi", "Curl incliné"]]) { const i = (plan[d] || []).findIndex((e) => e.name === old); if (i >= 0 && !plan[d].some((x) => x.name === "Curl concentré (poulie basse)")) plan[d][i] = { ...CURL(), restSec: restFor(d) }; }
  store.set("plan", plan); store.set("planV", 7);
}
if (store.get("planV", 1) < 8) { // v8 : machines du dos indiquées dans les notes des exercices (notes vides seulement)
  for (const d of DAYS) for (const e of plan[d] || []) if (MACHINES[e.name] && !e.note) e.note = MACHINES[e.name];
  store.set("plan", plan); store.set("planV", 8);
}
if (store.get("planV", 1) < 9) { // v9 : programme allégé (voir DROP)
  for (const d in DROP) if (plan[d]) plan[d] = plan[d].filter((e) => !DROP[d].includes(e.name));
  for (const e of plan.Lundi || []) if (e.name === "Flexion poignet (avant-bras)" && /curl marteau/.test(e.note || "")) e.note = "";
  store.set("plan", plan); store.set("planV", 9);
}
let advice = store.get("advice", {});
let checkin = store.get("checkin", {}); // { "2026-11-30": { sleep: 8.5, mood: "Bonne énergie" } } : saisi à la main
let tip = store.get("tip", null);       // conseil du coach IA du jour { date, text }
let prefs = { days: ["Lundi", "Mardi", "Jeudi", "Vendredi", "Samedi"], maxMin: 90, limits: "", auto: true, equip: [], ...store.get("prefs", {}) }; // disponibilités et limites
const DEEZER_DEFAULT = { id: "12963535083", title: "MUSCU RAP FRANÇAIS ÉNERVÉ BAGARRE", nb: 97, creator: "timotheicloud", picture: "https://cdn-images.dzcdn.net/images/playlist/8bb61f333be745ea13dd98551abd141d/200x200-000000-80-0-0.jpg", link: "https://www.deezer.com/playlist/12963535083" };
let crowdLive = store.get("crowdLive", []), notes = store.get("notes", []), scans = store.get("scans", []), memOpen = false; // mémoire permanente du coach, machines scannées
let health = store.get("health", null), healthMsg = ""; // dernière réception depuis Apple Santé (via un raccourci iPhone)
let deezer = store.get("deezer", DEEZER_DEFAULT), dzMsg = "", beatOn = store.get("beat", true); // beatOn : rythme intégré (propre à chaque appareil)
let autoLog = store.get("autoLog", {}), autoWeek = store.get("autoWeek", ""); // adaptations automatiques du programme, par semaine
let syncMeta = { code: "", t: {}, rev: 0, last: 0, err: "", ...store.get("syncMeta", {}) };
let reportAI = store.get("reportAI", {}), applied = store.get("applied", {}), seenReport = store.get("seenReport", "");
const persist = () => { store.set("profile", profile); store.set("plan", plan); store.set("log", log); store.set("advice", advice); store.set("checkin", checkin); store.set("tip", tip); store.set("prefs", prefs); store.set("reportAI", reportAI); store.set("applied", applied); store.set("seenReport", seenReport); store.set("autoLog", autoLog); store.set("autoWeek", autoWeek); store.set("deezer", deezer); store.set("health", health); store.set("notes", notes); store.set("scans", scans); store.set("crowdLive", crowdLive); store.set("syncMeta", syncMeta); };
const save = () => { persist(); touch(); scheduleSync(); };

// ---------- Calculs ----------
const dayKey = (d = new Date()) => { const o = new Date(d - d.getTimezoneOffset() * 60000); return o.toISOString().slice(0, 10); };
const todayIdx = () => (new Date().getDay() + 6) % 7;
const bmr = (p) => Math.round(10 * p.weight + 6.25 * p.height - 5 * p.age + (p.sex === "m" ? 5 : -161)); // Mifflin-St Jeor
const target = (p) => Math.round(bmr(p) * ACT[p.activity] + GOAL[p.goal]);
const burn = (min) => Math.round(MET * profile.weight * (min / 60));
const weekStart = () => { const d = new Date(); d.setDate(d.getDate() - todayIdx()); return dayKey(d); };
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
const $ = (s) => document.querySelector(s);

// ---------- Vidéos (fichiers gardés sur l'appareil dans IndexedDB, ou simple lien) ----------
const idb = () => new Promise((ok, ko) => {
  const r = indexedDB.open("fitbeat", 1);
  r.onupgradeneeded = () => r.result.createObjectStore("videos");
  r.onsuccess = () => ok(r.result); r.onerror = () => ko(r.error);
});
async function vidOp(mode, fn) {
  const db = await idb();
  return new Promise((ok, ko) => { const t = db.transaction("videos", mode), req = fn(t.objectStore("videos")); t.oncomplete = () => ok(req?.result); t.onerror = () => ko(t.error); });
}
const vidPut = (id, blob) => vidOp("readwrite", (o) => o.put(blob, id));
const vidGet = (id) => vidOp("readonly", (o) => o.get(id));
const vidDel = (id) => vidOp("readwrite", (o) => o.delete(id));
function ytEmbed(u) {
  try { const x = new URL(u), h = x.hostname.replace("www.", "");
    const id = h === "youtu.be" ? x.pathname.slice(1) : h.endsWith("youtube.com") ? (x.searchParams.get("v") || x.pathname.split("/").pop()) : null;
    return id && /^[\w-]{6,20}$/.test(id) ? "https://www.youtube.com/embed/" + id : null; } catch { return null; }
}

// ---------- Musique ----------
const audio = new Audio();
let tracks = [], current = -1, ctx = null, beat = null;
fetch("music/playlist.json").then((r) => r.json()).then(async (t) => { tracks = (await Promise.all(t.map((x) => fetch(x.file, { method: "HEAD" }).then((r) => r.ok && /audio|mpeg|octet/.test(r.headers.get("content-type") || "") ? x : null).catch(() => null)))).filter(Boolean); if (tab === "music" || tab === "profile") render(); }).catch(() => {});
function showPlayer(name, playing) { $("#player").hidden = false; $("#trackName").textContent = name; $("#play").textContent = playing ? "⏸" : "▶"; }
function playTrack(i) {
  stopBeat(); if (!tracks.length) return;
  current = (i + tracks.length) % tracks.length;
  audio.src = tracks[current].file; audio.play().catch(() => {});
  showPlayer(tracks[current].title, true);
}
audio.addEventListener("ended", () => playTrack(current + 1));
$("#next").onclick = () => playTrack(current + 1);
$("#prev").onclick = () => playTrack(current - 1);
$("#play").onclick = () => {
  if (beat) { stopBeat(); showPlayer("Rythme arrêté", false); return; }
  if (audio.src && audio.paused) { audio.play(); showPlayer(tracks[current]?.title || "", true); }
  else { audio.pause(); showPlayer(tracks[current]?.title || "", false); }
};
function startBeat(bpm) {
  stopBeat(); audio.pause();
  ctx = ctx || new (window.AudioContext || window.webkitAudioContext)();
  ctx.resume();
  let step = 0, next = ctx.currentTime + 0.05;
  const hit = (t, f, dur, vol, type = "sine") => {
    const o = ctx.createOscillator(), g = ctx.createGain();
    o.type = type; o.frequency.setValueAtTime(f, t); if (type === "sine") o.frequency.exponentialRampToValueAtTime(40, t + dur);
    g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(0.001, t + dur);
    o.connect(g).connect(ctx.destination); o.start(t); o.stop(t + dur);
  };
  const tick = () => {
    const spb = 60 / bpm / 2;
    while (next < ctx.currentTime + 0.2) {
      if (step % 2 === 0) hit(next, 140, 0.18, 0.9);
      if (step % 4 === 2) hit(next, 220, 0.1, 0.25, "square");
      if (step % 2 === 1) hit(next, 6000, 0.03, 0.08, "square");
      next += spb; step++;
    }
  };
  beat = setInterval(tick, 50); tick();
  showPlayer(`Rythme ${bpm} BPM`, true);
}
function stopBeat() { if (beat) { clearInterval(beat); beat = null; } }

// ---------- Photo (redimensionnée, gardée sur l'appareil) ----------
function loadPhoto(file) {
  return new Promise((ok, ko) => {
    const img = new Image(), url = URL.createObjectURL(file);
    img.onload = () => {
      const k = Math.min(1, 800 / Math.max(img.width, img.height)), c = document.createElement("canvas");
      c.width = Math.round(img.width * k); c.height = Math.round(img.height * k);
      c.getContext("2d").drawImage(img, 0, 0, c.width, c.height); URL.revokeObjectURL(url);
      ok(c.toDataURL("image/jpeg", 0.8));
    };
    img.onerror = () => ko(new Error("Image illisible")); img.src = url;
  });
}

// ---------- Synchronisation entre appareils (données stockées sur TON serveur) ----------
let syncBusy = false, syncTimer = null, syncMsg = "", showCode = false, pushMsg = "", voiceMsg = "", lastSer = {};
const LWW = { profile: [() => profile, (v) => (profile = v)], plan: [() => plan, (v) => (plan = v)], advice: [() => advice, (v) => (advice = v)], prefs: [() => prefs, (v) => (prefs = v)],
  tip: [() => tip, (v) => (tip = v)], reportAI: [() => reportAI, (v) => (reportAI = v)], applied: [() => applied, (v) => (applied = v)], seenReport: [() => seenReport, (v) => (seenReport = v)],
  autoLog: [() => autoLog, (v) => (autoLog = v)], autoWeek: [() => autoWeek, (v) => (autoWeek = v)], deezer: [() => deezer, (v) => (deezer = v)], health: [() => health, (v) => (health = v)], notes: [() => notes, (v) => (notes = v)], scans: [() => scans, (v) => (scans = v)], crowdLive: [() => crowdLive, (v) => (crowdLive = v)] };
const ser = (k) => JSON.stringify(LWW[k][0]());
function initTracking() { for (const k in LWW) lastSer[k] = ser(k); }
function touch() { for (const k in LWW) { const s = ser(k); if (s !== lastSer[k]) { lastSer[k] = s; syncMeta.t[k] = Date.now(); } } store.set("syncMeta", syncMeta); } // horodate ce qui a changé
function snapshot() { const o = { log, checkin, dayTitles: DAYTITLE, _t: syncMeta.t }; for (const k in LWW) o[k] = LWW[k][0](); return o; }
function mergeRemote(rm) {
  let changed = false; const rt = rm._t || {};
  for (const k in LWW) if (rm[k] !== undefined && (rt[k] || 0) > (syncMeta.t[k] || 0)) { LWW[k][1](rm[k]); syncMeta.t[k] = rt[k]; lastSer[k] = ser(k); changed = true; } // le plus récent gagne
  const ts = (s) => s.ts || new Date(s.date + "T12:00:00").getTime(), sk = (s) => (s.ts ? "t" + s.ts : `${s.date}|${s.day}|${s.min}`), mk = (m) => (m.id ? "i" + m.id : `${m.date}|${m.text}|${m.kcal}`);
  const rlog = rm.log || {}, del = new Set([...(rlog.delMeals || []), ...(log.delMeals || [])]);
  const sess = new Map([...(rlog.sessions || []), ...log.sessions].map((s) => [sk(s), s])), meals = new Map([...(rlog.meals || []), ...log.meals].filter((m) => !m.id || !del.has(m.id)).map((m) => [mk(m), m]));
  const ns = [...sess.values()].sort((x, y) => ts(x) - ts(y)), nm = [...meals.values()].sort((x, y) => (x.date < y.date ? -1 : x.date > y.date ? 1 : 0));
  if (ns.length !== log.sessions.length || nm.length !== log.meals.length || del.size !== (log.delMeals || []).length) { log = { sessions: ns, meals: nm, delMeals: [...del] }; changed = true; }
  for (const [d, v] of Object.entries(rm.checkin || {})) if (!checkin[d] || (v._t || 0) > (checkin[d]._t || 0)) { if (JSON.stringify(checkin[d]) !== JSON.stringify(v)) { checkin[d] = v; changed = true; } }
  return changed;
}
const syncApi = (path, o = {}) => fetch(path, { ...o, headers: { "content-type": "application/json", "x-sync-code": syncMeta.code, ...(o.headers || {}) } });
function scheduleSync() { if (!syncMeta.code) return; clearTimeout(syncTimer); syncTimer = setTimeout(syncNow, 1500); }
async function syncNow() {
  if (!syncMeta.code || syncBusy) return; syncBusy = true;
  try {
    for (let n = 0; n < 3; n++) {
      const g = await syncApi("/api/sync/get");
      if (g.status === 404) throw new Error("Code de synchronisation inconnu sur le serveur.");
      if (!g.ok) throw new Error("Serveur injoignable (" + g.status + ").");
      const rem = await g.json();
      if (mergeRemote(rem.data || {})) { persist(); if (!active && tab !== "summary") render(); }
      const p = await syncApi("/api/sync/put", { method: "POST", body: JSON.stringify({ baseRev: rem.rev, data: snapshot() }) });
      if (p.status === 409) continue; if (!p.ok) throw new Error("Échec de l'envoi (" + p.status + ").");
      syncMeta.rev = (await p.json()).rev; syncMeta.last = Date.now(); syncMeta.err = ""; break;
    }
  } catch (e) { syncMeta.err = e instanceof TypeError ? "Hors connexion : la synchronisation reprendra plus tard." : e.message; }
  finally { syncBusy = false; store.set("syncMeta", syncMeta); if (tab === "profile" && !active) render(); }
}
async function syncCreate() {
  const r = await fetch("/api/sync/create", { method: "POST", body: "{}" }), j = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(j.error || "Création impossible."); syncMeta.code = j.code; showCode = true; persist(); await syncNow();
}
async function syncJoin(raw) {
  const code = String(raw).toLowerCase().replace(/[^a-z2-7]/g, ""); if (code.length !== 24) throw new Error("Le code fait 24 caractères (lettres et chiffres de 2 à 7).");
  const r = await fetch("/api/sync/get", { headers: { "x-sync-code": code } }); if (r.status === 404) throw new Error("Code inconnu : vérifie-le."); if (!r.ok) throw new Error("Serveur injoignable.");
  syncMeta.code = code; syncMeta.t = {}; persist(); await syncNow();
}

// ---------- Rappels (notifications) ----------
const pushSupported = "serviceWorker" in navigator && "PushManager" in window && "Notification" in window;
let pushOn = store.get("pushOn", false);
const b64ToU8 = (s) => { const b = atob((s + "=".repeat((4 - (s.length % 4)) % 4)).replace(/-/g, "+").replace(/_/g, "/")); return Uint8Array.from(b, (c) => c.charCodeAt(0)); };
async function enablePush() {
  const perm = await Notification.requestPermission(); // d'abord : l'autorisation doit suivre directement le toucher
  if (perm !== "granted") throw new Error("Autorisation refusée : active les notifications de FitBeat dans les réglages du téléphone.");
  if (!syncMeta.code) await syncCreate();
  const k = await (await fetch("/api/push/key")).json(); if (!k.publicKey) throw new Error(k.error || "Rappels indisponibles sur le serveur.");
  const reg = await navigator.serviceWorker.ready, sub = await reg.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: b64ToU8(k.publicKey) });
  const r = await syncApi("/api/push/subscribe", { method: "POST", body: JSON.stringify({ subscription: sub.toJSON(), tz: Intl.DateTimeFormat().resolvedOptions().timeZone, time: store.get("pushTime", "18:00") }) });
  if (!r.ok) throw new Error((await r.json().catch(() => ({}))).error || "Activation impossible."); pushOn = true; store.set("pushOn", true);
}
async function disablePush() {
  try { const sub = await (await navigator.serviceWorker.ready).pushManager.getSubscription(); if (sub) { await syncApi("/api/push/unsubscribe", { method: "POST", body: JSON.stringify({ endpoint: sub.endpoint }) }); await sub.unsubscribe(); } } catch {}
  pushOn = false; store.set("pushOn", false);
}

// ---------- Voix : le coach parle, et t'écoute ----------
let voiceOn = store.get("voiceOn", false);
const SR = window.SpeechRecognition || window.webkitSpeechRecognition;
function speak(text) {
  if (!voiceOn || !text || !("speechSynthesis" in window)) return;
  try { speechSynthesis.cancel(); const u = new SpeechSynthesisUtterance(text), v = speechSynthesis.getVoices().find((x) => /^fr/i.test(x.lang)); u.lang = "fr-FR"; if (v) u.voice = v; u.rate = 1.03; speechSynthesis.speak(u); } catch {}
}
function toast(msg) {
  let t = $("#toast"); if (!t) { t = document.createElement("div"); t.id = "toast"; document.body.append(t); }
  t.textContent = msg; t.classList.add("on"); clearTimeout(t._h); t._h = setTimeout(() => t.classList.remove("on"), 3500);
}
function listen(onText) {
  if (!SR) return toast("La reconnaissance vocale n'est pas disponible ici.");
  const r = new SR(); r.lang = "fr-FR"; r.interimResults = false; r.maxAlternatives = 1;
  r.onresult = (e) => onText(e.results[0][0].transcript);
  r.onerror = (e) => toast(e.error === "not-allowed" ? "Micro refusé : autorise-le dans les réglages." : e.error === "no-speech" ? "Je n'ai rien entendu." : "Reconnaissance vocale indisponible (" + e.error + ").");
  try { r.start(); toast("Je t'écoute…"); } catch { toast("Micro déjà en cours d'utilisation."); }
}
const NUMW = { zéro: 0, zero: 0, un: 1, une: 1, deux: 2, trois: 3, quatre: 4, cinq: 5, six: 6, sept: 7, huit: 8, neuf: 9, dix: 10, onze: 11, douze: 12, treize: 13, quatorze: 14, quinze: 15, seize: 16, vingt: 20, vingts: 20, trente: 30, quarante: 40, cinquante: 50, soixante: 60, quatrevingt: 80, cent: 100 };
function wordsToDigits(s) { // « soixante deux kilos six fois » -> « 62 kilos 6 fois »
  const out = []; let acc = null;
  for (const t of s.toLowerCase().replace(/quatre[- ]vingts?/g, "quatrevingt").replace(/-/g, " ").split(/\s+/)) {
    if (t === "et" && acc !== null) continue;
    if (t in NUMW) acc = (acc ?? 0) + NUMW[t]; else { if (acc !== null) { out.push(String(acc)); acc = null; } out.push(t); }
  }
  if (acc !== null) out.push(String(acc)); return out.join(" ");
}
function voiceCommand(txt) {
  const t = wordsToDigits(txt).replace(",", ".");
  if (!active) return "Aucune séance en cours.";
  if (/repos.*(pass|term|fini|stop)|(pass|saut|stop).*repos|\b(suivant|c'est parti)\b/.test(t)) { endRest(); return "Repos passé."; }
  const m = t.match(/(\d+(?:\.\d+)?)\s*(?:kilos?|kg)\D{0,12}?(\d+)/);
  if (m) return logNextSet(parseFloat(m[1]), parseInt(m[2]));
  const m2 = t.match(/(\d+)\s*(?:répétitions?|reps?|fois)/); if (m2) return logNextSet(null, parseInt(m2[1]));
  if (/(série|serie).*(faite|validée|terminée|ok)|j'ai (fini|fait)|c'est fait/.test(t)) return logNextSet(null, null);
  return "Je n'ai pas compris. Dis par exemple « soixante kilos six fois » ou « série faite ».";
}
function logNextSet(kg, reps) {
  for (let i = 0; i < active.exos.length; i++) {
    const j = active.exos[i].rows.findIndex((r) => !r.done);
    if (j >= 0) { setDone(i, j, true, { kg, reps }); return `${active.exos[i].name}, série ${j + 1} validée${kg ? ", " + fmtKg(kg) + " kilos" : ""}${reps ? ", " + reps + " répétitions" : ""}.`; }
  }
  return "Toutes les séries sont déjà validées.";
}
const restSpoken = (s) => { const m = Math.floor(s / 60), r = s % 60; return `${m ? m + " minute" + (m > 1 ? "s" : "") : ""}${m && r ? " " : ""}${r ? r + " secondes" : ""}`; };
function nextSetText() { if (!active) return ""; for (const e of active.exos) { const j = e.rows.findIndex((r) => !r.done); if (j >= 0) return `Série ${j + 1} de ${e.name}.`; } return ""; }

// ---------- Adaptation automatique du programme (annulable) ----------
const estMin = (d) => Math.round(5 + plan[d].reduce((t, e) => t + (e.sets * (40 + e.restSec)) / 60, 0)); // durée estimée d'une séance
function autoAdapt() {
  const cur = weekStart(); if (!prefs.auto || autoWeek === cur) return;
  const pws = addDays(cur, -7); if (!log.sessions.some((s) => s.date >= pws && s.date < cur)) return; // rien à adapter sans séances
  const changes = []; let adds = 0;
  for (const p of proposals()) {
    if (p.kind === "up" || p.kind === "down") {
      const prev = DAYS.flatMap((d) => plan[d].filter((e) => e.name === p.name).map((e) => [d, e.nextKg ?? null])); applyProposal(p);
      changes.push({ id: p.id, text: p.text, undo: { type: "kg", name: p.name, prev } });
    } else if (p.kind === "add" && adds < 1 && estMin(p.day) + Math.round((3 * (40 + restFor(p.day))) / 60) <= prefs.maxMin) { // jamais au-delà de ta durée maximale
      applyProposal(p); adds++; changes.push({ id: p.id, text: p.text, undo: { type: "remove", day: p.day, name: p.exercise } });
    }
  }
  autoWeek = cur; autoLog[cur] = changes; save();
}
function undoAuto(i) {
  const cur = weekStart(), c = (autoLog[cur] || [])[i]; if (!c) return;
  if (c.undo.type === "kg") c.undo.prev.forEach(([d, v]) => plan[d].forEach((e) => { if (e.name === c.undo.name) { if (v == null) delete e.nextKg; else e.nextKg = v; } }));
  else plan[c.undo.day] = plan[c.undo.day].filter((e) => !(e.name === c.undo.name && e.note === "ajouté par le coach"));
  autoLog[cur] = autoLog[cur].filter((_, k) => k !== i); save();
}
const autoBanner = () => { const cur = weekStart(), n = (autoLog[cur] || []).length; return n && !autoLog[cur + "s"] ? `<button class="banner" data-open-auto><b>Le coach a adapté ton programme</b><span>${n} modification${n > 1 ? "s" : ""} cette semaine · voir ou annuler →</span></button>` : ""; };
function autoCard() {
  const cur = weekStart(), list = autoLog[cur] || []; if (!list.length && !prefs.auto) return "";
  return `<div class="card"><h2>Modifications automatiques du coach</h2>${list.length ? list.map((c, i) => `<div class="prop"><div class="grow">${esc(c.text)}</div><button class="small" data-undo="${i}">Annuler</button></div>`).join("") : '<div class="mut">Aucune modification cette semaine.</div>'}
    <div class="mut" style="margin-top:8px">Faites en début de semaine à partir de tes séances, sans dépasser ta durée maximale. Tu peux tout annuler ; désactive-les dans Profil.</div></div>`;
}

// ---------- Playlist Deezer : lecteur intégré (widget officiel) et ouverture dans l'appli Deezer ----------
const dzUrl = (id) => `https://widget.deezer.com/widget/dark/playlist/${encodeURIComponent(id)}?tracklist=true&radius=true&autoplay=false`;
function dzDock(show) {
  const dock = $("#dz"); if (!dock || !deezer) return;
  const f = $("#dzFrame"); if (!f.src || !f.src.includes("/playlist/" + deezer.id)) f.src = dzUrl(deezer.id); // le lecteur ne se charge qu'au premier usage
  $("#dzTitle").textContent = deezer.title; dock.hidden = !show; $("#dzOpen").hidden = !!show;
}
function dzSync() {
  const open = $("#dzOpen"), dock = $("#dz"); if (!open || !dock) return;
  if (!deezer) { dock.hidden = true; open.hidden = true; $("#dzFrame").removeAttribute("src"); } else open.hidden = !dock.hidden;
}
async function linkDeezer(input) {
  const r = await fetch("/api/deezer/playlist?url=" + encodeURIComponent(input)), j = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(j.error || "Playlist introuvable."); deezer = { id: j.id, title: j.title, nb: j.nb_tracks, creator: j.creator, picture: j.picture, link: j.link }; save(); dzSync();
}
// ---------- Onglet Musique : tous les morceaux de la playlist ----------
let dzTracks = store.get("dzTracks", null), dzLoading = false, dzErr = "", dzFilter = "", dzPlaying = null, dzAud = null;
const fmtDur = (s) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
async function loadTracks(force) {
  if (!deezer || dzLoading) return; if (!force && dzTracks && dzTracks.id === deezer.id && Date.now() - (dzTracks.ts || 0) < 3600e3) return; // liste rafraîchie au plus toutes les heures
  dzLoading = true; dzErr = ""; if (tab === "music") render();
  try {
    const r = await fetch("/api/deezer/tracks?id=" + encodeURIComponent(deezer.id)), j = await r.json().catch(() => ({}));
    if (!r.ok) throw new Error(j.error || "Impossible de charger les morceaux.");
    dzTracks = { id: deezer.id, ts: Date.now(), list: j.tracks }; store.set("dzTracks", dzTracks);
  } catch (e) { dzErr = e.message; }
  dzLoading = false; if (tab === "music") render();
}
function dzPlay(id) {
  const t = dzTracks?.list.find((x) => x.id === id); if (!t?.preview) return;
  try { audio.pause(); } catch {}
  if (!dzAud) { dzAud = new Audio(); dzAud.onended = () => { const l = dzTracks.list.filter((x) => x.preview), i = l.findIndex((x) => x.id === dzPlaying); const n = l[i + 1]; if (n) dzPlay(n.id); else { dzPlaying = null; if (tab === "music") render(); } }; }
  if (dzPlaying === id && !dzAud.paused) { dzAud.pause(); dzPlaying = null; } else { dzAud.src = t.preview; dzAud.play().catch(() => {}); dzPlaying = id; }
  if (tab === "music") render();
}
function musicPage() {
  if (!deezer) return `<h1>Musique</h1><div class="card"><div class="mut">Aucune playlist reliée. Colle le lien de ta playlist Deezer dans Profil, section Musique.</div><button class="pri" data-go="profile" style="margin-top:8px">Aller au profil</button></div>`;
  const q = dzFilter.trim().toLowerCase(), all = dzTracks && dzTracks.id === deezer.id ? dzTracks.list : [], list = q ? all.filter((t) => (t.title + " " + t.artist).toLowerCase().includes(q)) : all;
  const total = all.reduce((s, t) => s + t.dur, 0);
  return `<h1>Musique</h1>
    <div class="card"><div class="row">${deezer.picture ? `<img src="${esc(deezer.picture)}" alt="" width="56" height="56" style="border-radius:10px">` : ""}<div class="grow"><b>${esc(deezer.title)}</b><div class="mut">${all.length ? `${all.length} morceaux · ${Math.floor(total / 3600)} h ${String(Math.floor((total % 3600) / 60)).padStart(2, "0")}` : esc(deezer.creator || "")}</div></div></div>
      <div class="row" style="margin-top:10px"><button class="pri" data-dz-app>▶ Playlist entière dans Deezer</button><button data-dz-open>Lecteur intégré</button><button data-dz-reload>↻</button></div>
      <div class="mut" style="margin-top:6px">Toucher un morceau : extrait de 30 s ici (limite imposée par Deezer). « ▶ Entier » ouvre le morceau complet dans l'appli Deezer (compte Deezer requis), la musique continue quand tu reviens sur FitBeat.</div></div>
    <input id="dzSearch" placeholder="Rechercher un titre ou un artiste" value="${esc(dzFilter)}" autocapitalize="off" style="margin:4px 0 10px">
    ${dzLoading ? '<div class="mut">Chargement des morceaux…</div>' : ""}${dzErr ? `<div class="mut">${esc(dzErr)}</div>` : ""}
    <div class="tracks">${list.map((t, i) => `<div class="trk ${dzPlaying === t.id ? "on" : ""}" ${t.preview ? `data-dz-track="${esc(t.id)}"` : ""}><span class="tn">${all.indexOf(t) + 1}</span>${t.cover ? `<img src="${esc(t.cover)}" alt="" width="40" height="40" loading="lazy">` : '<i class="tcov"></i>'}<div class="grow"><b>${esc(t.title)}</b><div class="mut">${esc(t.artist)}</div></div><span class="mut">${dzPlaying === t.id ? "⏸" : fmtDur(t.dur)}</span><a class="btnlink tfull" href="https://www.deezer.com/track/${esc(t.id)}" target="_blank" rel="noopener" aria-label="Écouter en entier dans Deezer">▶ Entier</a></div>`).join("")}</div>
    ${!dzLoading && !dzErr && !list.length ? `<div class="mut">${q ? "Aucun résultat." : "Aucun morceau."}</div>` : ""}`;
}
function deezerCard() {
  return `<div class="card"><h2>Ma playlist Deezer</h2>` + (deezer
    ? `<div class="row">${deezer.picture ? `<img src="${esc(deezer.picture)}" alt="" width="56" height="56" style="border-radius:10px">` : ""}<div class="grow"><b>${esc(deezer.title)}</b><div class="mut">${deezer.nb ?? "?"} titres${deezer.creator ? " · " + esc(deezer.creator) : ""}</div></div></div>
      <div class="row" style="margin-top:10px"><button class="pri" data-dz-open>Ouvrir le lecteur</button><button data-dz-app>Ouvrir dans Deezer</button><button data-dz-remove>Retirer</button></div>
      <label>Changer de playlist</label><div class="row"><input id="dzLink" class="grow" placeholder="Lien Deezer de la playlist" autocapitalize="off"><button data-dz-link>Relier</button></div>`
    : `<div class="mut">Colle le lien de ta playlist (Deezer, Partager, Copier le lien). Elle doit être publique.</div><div class="row" style="margin-top:8px"><input id="dzLink" class="grow" placeholder="https://link.deezer.com/…" autocapitalize="off"><button class="pri" data-dz-link>Relier</button></div>`)
    + `<div class="mut" style="margin-top:6px">${esc(dzMsg)}</div>
    <label class="chipcheck ${beatOn ? "on" : ""}" style="margin-top:8px"><input type="checkbox" data-beat-toggle ${beatOn ? "checked" : ""} hidden>Rythme intégré au début des séances</label>
    <div class="mut">Le lecteur intégré joue des extraits de 30 secondes si tu n'es pas connecté à Deezer dans ce navigateur. « Ouvrir dans Deezer » lance la playlist complète dans l'appli Deezer. Pour écouter ta playlist pendant la séance, décoche le rythme intégré.</div></div>`;
}

// ---------- Charges, volume, progression (calculs locaux, gratuits) ----------
const num = (v) => { const x = parseFloat(String(v ?? "").replace(",", ".")); return Number.isFinite(x) ? x : 0; };
const fmtKg = (x) => String(Math.round(x * 100) / 100).replace(".", ",");
const epley = (kg, reps) => (kg > 0 && reps > 0 ? kg * (1 + reps / 30) : 0); // 1RM estimé (formule d'Epley)
function lastPerf(name, exclude) {
  for (let k = log.sessions.length - 1; k >= 0; k--) {
    const s = log.sessions[k]; if (s === exclude) continue;
    const e = (s.exos || []).find((x) => x.name === name && x.sets?.length); if (e) return { date: s.date, sets: e.sets };
  }
  return null;
}
function exoStats(sets) {
  return { volume: Math.round(sets.reduce((t, s) => t + num(s.kg) * num(s.reps), 0)), reps: sets.reduce((t, s) => t + num(s.reps), 0),
    e1rm: Math.round(Math.max(0, ...sets.map((s) => epley(num(s.kg), num(s.reps)))) * 10) / 10 };
}
// Double progression : toutes les séries à l'objectif de reps -> on monte la charge.
function suggest(R, planned, sets, diff) {
  const done = sets.filter((s) => num(s.reps) > 0); if (!done.length) return "";
  const kg = Math.max(...done.map((s) => num(s.kg))), target = R || 6, inc = kg >= 20 ? 2.5 : 1;
  const hit = done.length >= planned && done.every((s) => num(s.reps) >= target), low = done.some((s) => num(s.reps) < target - 1);
  if (kg === 0) return hit ? "Au poids du corps : ajoute des répétitions ou une charge." : `Vise ${target} répétitions sur chaque série.`;
  if (hit) {
    if (diff === "Limite") return `Objectif atteint mais à la limite : reste à ${fmtKg(kg)} kg encore une séance.`;
    if (diff === "Dur") return `Objectif atteint, mais c'était dur : garde ${fmtKg(kg)} kg une séance de plus avant de monter.`;
    return `Objectif atteint partout${diff === "Facile" ? " et facile" : ""} : passe à ${fmtKg(kg + inc)} kg la prochaine fois.`;
  }
  if (low) return diff === "Limite" ? `Séries sous ${target - 1} répétitions et à la limite : redescends à ${fmtKg(Math.max(0, kg - 2.5))} kg la prochaine fois.` : `Séries sous ${target - 1} répétitions : reste à ${fmtKg(kg)} kg, ou redescends à ${fmtKg(Math.max(0, kg - 2.5))} kg, jusqu'à ${target} répétitions partout.`;
  return `Reste à ${fmtKg(kg)} kg et vise ${target} répétitions sur chaque série.`;
}
function prefillRows(e) {
  const last = lastPerf(e.name), R = parseInt(e.reps) || "";
  return Array.from({ length: e.sets }, (_, j) => ({ kg: e.nextKg != null ? String(e.nextKg) : last ? String(last.sets[j]?.kg ?? last.sets.at(-1)?.kg ?? "") : "", reps: R ? String(R) : "", done: false }));
}

// ---------- Progression par exercice : courbe, records ----------
let progEx = null, progMetric = "kg";
function historyOf(name) {
  return log.sessions.filter((s) => (s.exos || []).some((e) => e.name === name && e.sets?.length)).map((s) => {
    const e = s.exos.find((x) => x.name === name && x.sets?.length), st = exoStats(e.sets);
    return { date: s.date, kg: Math.max(0, ...e.sets.map((x) => num(x.kg))), e1rm: st.e1rm, volume: st.volume, reps: st.reps, sets: e.sets, diff: e.diff, R: e.plannedReps, planned: e.planned };
  });
}
const namesWithHistory = () => [...new Set(log.sessions.flatMap((s) => (s.exos || []).filter((e) => e.sets?.length).map((e) => e.name)))];
function records(name) { const h = historyOf(name); return { reps: Math.max(0, ...h.map((x) => x.reps)), kg: Math.max(0, ...h.map((x) => x.kg)), e1rm: Math.max(0, ...h.map((x) => x.e1rm)), volume: Math.max(0, ...h.map((x) => x.volume)), n: h.length }; }
function progressionContext() { return namesWithHistory().slice(0, 8).map((n) => ({ exercice: n, chargesMax5DernieresSeances: historyOf(n).slice(-5).map((x) => x.kg) })); }
function smoothPath(p) { // courbe de Bézier passant par les points, sans dépassement
  let d = `M${p[0][0]},${p[0][1]}`;
  for (let i = 0; i < p.length - 1; i++) {
    const p0 = p[i - 1] || p[i], p1 = p[i], p2 = p[i + 1], p3 = p[i + 2] || p2, lo = Math.min(p1[1], p2[1]), hi = Math.max(p1[1], p2[1]);
    const c1y = Math.min(hi, Math.max(lo, p1[1] + (p2[1] - p0[1]) / 6)), c2y = Math.min(hi, Math.max(lo, p2[1] - (p3[1] - p1[1]) / 6));
    d += ` C${p1[0] + (p2[0] - p0[0]) / 6},${c1y} ${p2[0] - (p3[0] - p1[0]) / 6},${c2y} ${p2[0]},${p2[1]}`;
  }
  return d;
}
function chartSVG(vals, dates) {
  const W = 320, H = 190, L = 44, R = 14, T = 14, B = 28;
  let lo = Math.min(...vals), hi = Math.max(...vals); if (lo === hi) { lo -= 1; hi += 1; } const pad = (hi - lo) * 0.15; lo -= pad; hi += pad;
  const X = (i) => (vals.length === 1 ? (L + W - R) / 2 : L + (i * (W - L - R)) / (vals.length - 1)), Y = (v) => T + ((hi - v) / (hi - lo)) * (H - T - B);
  const pts = vals.map((v, i) => [Math.round(X(i) * 10) / 10, Math.round(Y(v) * 10) / 10]);
  const grid = [0, 1, 2, 3].map((k) => { const v = hi - ((hi - lo) * k) / 3, y = T + (k * (H - T - B)) / 3; return `<line x1="${L}" x2="${W - R}" y1="${y}" y2="${y}" class="gl"/><text x="${L - 6}" y="${y + 4}" text-anchor="end">${fmtKg(Math.round(v * 10) / 10)}</text>`; }).join("");
  const dm = (d) => d.slice(8, 10) + "/" + d.slice(5, 7);
  const path = pts.length > 1 ? `<path d="${smoothPath(pts)}" class="cl" pathLength="1"/>` : "";
  const dots = pts.map((q, i) => `<circle cx="${q[0]}" cy="${q[1]}" r="${i === pts.length - 1 ? 5 : 3}" class="${i === pts.length - 1 ? "cd last" : "cd"}"><title>${dm(dates[i])} : ${fmtKg(vals[i])}</title></circle>`).join("");
  return `<svg viewBox="0 0 ${W} ${H}" class="chart" role="img" aria-label="Courbe de progression">${grid}${path}${dots}<text x="${L}" y="${H - 6}">${dm(dates[0])}</text><text x="${W - R}" y="${H - 6}" text-anchor="end">${dm(dates.at(-1))}</text></svg>`;
}
function progressCard() {
  const names = namesWithHistory();
  if (!names.length) return '<div class="mut">Valide des séries pendant une séance : tes charges, ta courbe de progression et tes records apparaîtront ici.</div>';
  if (!names.includes(progEx)) progEx = names[0];
  const h = historyOf(progEx), bw = h.every((x) => x.kg === 0), metric = bw ? "reps" : progMetric === "reps" ? "kg" : progMetric; // poids du corps : on suit les répétitions
  const vals = h.map((x) => x[metric]), rec = records(progEx), unit = bw ? "rép." : "kg", gain = vals.at(-1) - vals[0];
  const lab = bw ? { reps: "Répétitions totales" } : { kg: "Charge max", e1rm: "Max estimé", volume: "Volume" };
  return `<select data-progex>${names.map((n) => `<option ${n === progEx ? "selected" : ""}>${esc(n)}</option>`).join("")}</select>
    <div class="seg">${Object.keys(lab).map((k) => `<button data-pm="${k}" class="${metric === k ? "on" : ""}">${lab[k]}</button>`).join("")}</div>
    <div class="chips" style="justify-content:flex-start;margin:10px 0"><span class="chip">${lab[metric]} : <b>${fmtKg(vals.at(-1))} ${unit}</b></span>
      <span class="chip live">Record : ${fmtKg(rec[metric])} ${unit}</span>${h.length > 1 ? `<span class="chip">${gain >= 0 ? "+" : ""}${fmtKg(Math.round(gain * 10) / 10)} ${unit} depuis la 1re séance</span>` : ""}</div>
    ${chartSVG(vals, h.map((x) => x.date))}
    <div class="mut" style="margin-top:6px">${h.length} séance${h.length > 1 ? "s" : ""} enregistrée${h.length > 1 ? "s" : ""}. Dernière : ${h.at(-1).sets.map((s) => `${fmtKg(num(s.kg))} × ${s.reps}`).join(" · ")}${h.at(-1).diff ? " · difficulté : " + h.at(-1).diff.toLowerCase() : ""}</div>`;
}

// ---------- Un coach qui apprend à te connaître : mémoire, bilan hebdomadaire, propositions ----------
function addDays(str, n) { const d = new Date(str + "T12:00:00"); d.setDate(d.getDate() + n); return dayKey(d); }
let bilanWeek = "last", bilanBusy = false, bilanMsg = "";
function exoStatus(name) {
  const h = historyOf(name); if (!h.length) return null;
  const last = h.at(-1), prev = h.at(-2), R = (x) => x.R || 0;
  const hit = (x) => R(x) && x.sets.length >= (x.planned || x.sets.length) && x.sets.every((s) => num(s.reps) >= R(x));
  const fail = (x) => R(x) && x.sets.some((s) => num(s.reps) < R(x) - 1);
  let status = "progresse";
  if (h.length >= 2 && hit(last) && hit(prev) && last.diff !== "Limite") status = "mastered";
  else if (fail(last) || h.slice(-3).filter((x) => x.diff === "Limite").length >= 2) status = "difficulty";
  else if (h.length >= 4 && last.kg > 0 && h.slice(-3).every((x) => x.kg === last.kg)) status = "stagne";
  return { name, n: h.length, kg: last.kg, status };
}
const EQUIP = ["Barres et disques", "Haltères", "Machines guidées", "Poulies", "Banc", "Kettlebells", "Élastiques", "Barre de traction", "Poids du corps"];
const NOTE_KIND = { limite: "Limite", materiel: "Matériel", dispo: "Disponibilité", preference: "Préférence", objectif: "Objectif", autre: "Note" };
function noteKind(t) {
  const s = t.toLowerCase();
  if (/mal |douleur|blessure|bless[ée]|tendin|op[ée]r[ée]|genou|[ée]paule|dos |poignet|sensible|[ée]viter/.test(s)) return "limite";
  if (/halt[èe]re|barre|machine|poulie|banc|[ée]lastique|kettlebell|mat[ée]riel|salle|maison|home gym|disques?/.test(s)) return "materiel";
  if (/lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche|matin|soir|disponible|minutes|heures?|temps/.test(s)) return "dispo";
  if (/aime|pr[ée]f[èe]re|d[ée]teste|adore|hais|n'aime pas/.test(s)) return "preference";
  if (/objectif|veux|souhaite|perdre|prendre|masse|force|s[ée]cher/.test(s)) return "objectif";
  return "autre";
}
function addNote(text, auto) {
  text = String(text).trim().replace(/\s+/g, " ").slice(0, 200); if (text.length < 3) return false;
  const norm = (s) => s.toLowerCase().replace(/[^a-zà-ÿ0-9 ]/g, "");
  if (notes.some((n) => norm(n.text) === norm(text))) return false;
  notes = [{ id: Date.now() + Math.random().toString(36).slice(2, 5), t: Date.now(), text, kind: noteKind(text), auto: !!auto }, ...notes].slice(0, 60); save(); return true;
}
function extractMemos(reply) { // le coach glisse [[MEMO: …]] quand tu lui apprends quelque chose de durable
  const memos = [], clean = String(reply).replace(/\[\[MEMO:\s*([^\]]{3,200})\]\]/gi, (_, m) => { memos.push(m.trim()); return ""; }).replace(/\n{3,}/g, "\n\n").trim();
  return { clean: clean || String(reply).trim(), memos };
}
const stripMemo = (t) => extractMemos(t).clean;
function coachBrief() { // tout ce que le coach sait de toi, transmis à chaque question
  const recent = log.sessions.slice(-6).map((s) => ({ date: s.date, jour: s.day, min: s.min, exos: (s.exos || []).slice(0, 8).map((e) => `${e.name} ${(e.sets || []).map((x) => fmtKg(num(x.kg)) + "×" + x.reps).join("/")}${e.diff ? " (" + e.diff.toLowerCase() + ")" : ""}`) }));
  return { profil: { poidsKg: profile.weight, tailleCm: profile.height, age: profile.age, sexe: profile.sex === "m" ? "homme" : "femme", niveau: profile.level, objectif: profile.goal, materielLibre: profile.equip },
    materiel: prefs.equip, machinesDeMaSalle: scans.slice(0, 12).map((s) => s.nom), notesRetenues: notes.slice(0, 30).map((n) => n.text), ...coachMemory(), dernieresSeances: recent };
}
function memCard() {
  return `<div class="card memcard"><button class="memhead" data-mem-toggle><span>🧠 Mémoire du coach</span><small>${notes.length} note${notes.length > 1 ? "s" : ""} · ${log.sessions.length} séance${log.sessions.length > 1 ? "s" : ""}</small></button>` + (memOpen ? `
    <div class="mut" style="margin-top:8px">Le coach s'en souvient d'une conversation à l'autre : tu n'as pas à tout lui réexpliquer. Il ajoute lui-même ce que tu lui apprends, tu corriges tout ici.</div>
    <label>Ton matériel</label><div class="daychips">${EQUIP.map((q) => `<label class="chipcheck ${prefs.equip.includes(q) ? "on" : ""}"><input type="checkbox" data-eq="${esc(q)}" ${prefs.equip.includes(q) ? "checked" : ""} hidden>${q}</label>`).join("")}</div>
    ${scans.length ? `<label>Machines scannées</label><div class="mut">${scans.slice(0, 12).map((s) => esc(s.nom)).join(" · ")}</div>` : ""}
    <label>Notes retenues</label>${notes.length ? notes.map((n) => `<div class="prop"><div class="grow"><span class="badge" style="margin:0 6px 0 0">${NOTE_KIND[n.kind] || "Note"}</span>${esc(n.text)}${n.auto ? ' <span class="mut">(ajoutée par le coach)</span>' : ""}</div><button class="small" data-note-del="${esc(n.id)}" aria-label="Supprimer">✕</button></div>`).join("") : '<div class="mut">Aucune note pour l\'instant. Dis-lui par exemple « Retiens que je m\'entraîne à la maison avec des haltères ».</div>'}
    <div class="row" style="margin-top:10px"><input id="noteIn" class="grow" placeholder="Ajouter une note (douleur, préférence…)" autocomplete="off"><button data-note-add>Ajouter</button></div>
    <div class="mut" style="margin-top:8px">Il connaît aussi tes séances précédentes, tes charges, tes disponibilités et limites (Profil), tes exercices maîtrisés ou difficiles.</div>` : "") + `</div>`;
}

// ---------- Scanner de machines ----------
let scanBusy = false, scanMsg = "", scanPic = null, scanRes = null, scanHint = "";
function shrinkImage(file, max = 1024, q = 0.72) { // photo réduite en mémoire (jamais enregistrée)
  return new Promise((ok, ko) => {
    const img = new Image(), url = URL.createObjectURL(file);
    img.onload = () => { const k = Math.min(1, max / Math.max(img.width, img.height)), c = document.createElement("canvas"); c.width = Math.round(img.width * k); c.height = Math.round(img.height * k); c.getContext("2d").drawImage(img, 0, 0, c.width, c.height); URL.revokeObjectURL(url); ok(c.toDataURL("image/jpeg", q)); };
    img.onerror = () => ko(new Error("Image illisible")); img.src = url;
  });
}
function scanResultCard(r) {
  const list = (t, items, ord) => (items && items.length ? `<h2 style="margin-top:14px">${t}</h2><${ord ? "ol" : "ul"} class="tips">${items.map((x) => `<li>${esc(x)}</li>`).join("")}</${ord ? "ol" : "ul"}>` : "");
  if (!r.identifie) return `<div class="card"><h2>Machine non reconnue</h2><div>${esc(r.resume || "Je n'ai pas pu identifier cette machine. Reprends la photo de face, en entier et avec plus de lumière.")}</div>${r.alternatives && r.alternatives.length ? `<div class="mut" style="margin-top:8px">Hypothèses : ${r.alternatives.map(esc).join(", ")}</div>` : ""}</div>`;
  const conf = { haute: ["go", "Confiance haute"], moyenne: ["rest", "Confiance moyenne"], faible: ["bad", "Confiance faible"] }[r.confiance] || ["rest", ""];
  return `<div class="card"><div class="dash-top"><h2 style="margin:0">${esc(r.nom)}</h2><span class="pill ${conf[0]}">${conf[1]}</span></div>
    ${r.resume ? `<div class="mut">${esc(r.resume)}</div>` : ""}
    ${r.muscles && r.muscles.length ? `<div class="chips" style="margin-top:10px">${r.muscles.map((m) => `<span class="chip">${esc(m)}</span>`).join("")}</div>` : ""}
    ${list("Réglages avant de commencer", r.reglages)}${list("Exécution", r.execution, true)}${list("Erreurs fréquentes", r.erreurs)}${list("Sécurité", r.securite)}
    ${r.confiance !== "haute" && r.alternatives && r.alternatives.length ? `<div class="mut" style="margin-top:10px">Cela peut aussi être : ${r.alternatives.map(esc).join(", ")}</div>` : ""}
    <div class="row" style="margin-top:14px"><a class="btnlink" target="_blank" rel="noopener" href="https://www.youtube.com/results?search_query=${encodeURIComponent((r.exercice || r.nom) + " exécution technique")}">▶ Voir une démo vidéo</a></div>
    <label>Ajouter « ${esc(r.exercice || r.nom)} » à mon programme</label><div class="row"><select id="scanDay" class="grow">${DAYS.filter((d) => !REST.includes(d)).map((d) => `<option>${d}</option>`).join("")}</select><button class="pri small" data-scan-add>Ajouter</button></div>
    <div class="mut" style="margin-top:10px">Identification faite par une IA : à vérifier avec l'étiquette de la machine ou un coach de la salle.</div></div>`;
}

function coachMemory() {
  const st = namesWithHistory().map(exoStatus).filter(Boolean), by = (s) => st.filter((x) => x.status === s).map((x) => x.name);
  const from = addDays(dayKey(), -28), done = log.sessions.filter((s) => s.date >= from).length, planned = DAYS.filter((d) => plan[d].length).length * 4;
  const sl = Object.keys(checkin).sort().slice(-7).map((d) => checkin[d].sleep).filter(Boolean);
  return { disponibilites: { jours: prefs.days, dureeMaxSeanceMin: prefs.maxMin }, douleursOuExercicesAEviter: prefs.limits || null, exercicesMaitrises: by("mastered"), exercicesEnDifficulte: by("difficulty"), exercicesQuiStagnent: by("stagne"),
    assiduiteSur4Semaines: planned ? Math.round((done / planned) * 100) + " %" : null, sommeilMoyen7jours: sl.length ? r1(sl.reduce((t, x) => t + x, 0) / sl.length) + " h" : null };
}
function weeklyReport(ws) {
  const we = addDays(ws, 7), pws = addDays(ws, -7), ss = log.sessions.filter((s) => s.date >= ws && s.date < we), prev = log.sessions.filter((s) => s.date >= pws && s.date < ws);
  const vol = ss.reduce((t, s) => t + (s.volume || 0), 0), pvol = prev.reduce((t, s) => t + (s.volume || 0), 0), planned = DAYS.filter((d) => plan[d].length).length;
  const prs = ss.reduce((t, s) => t + (s.exos || []).filter((e) => e.pr && (e.pr.kg || e.pr.e1rm)).length, 0);
  const sl = Object.keys(checkin).filter((d) => d >= ws && d < we && checkin[d].sleep).map((d) => checkin[d].sleep), sleepAvg = sl.length ? sl.reduce((t, x) => t + x, 0) / sl.length : null;
  const st = muscleStats(ws), lowMuscles = Object.keys(MUSCLES).filter((k) => st[k].sets < WEEK_TARGET), min = ss.reduce((t, s) => t + s.min, 0), avgMin = ss.length ? Math.round(min / ss.length) : 0;
  const delta = pvol ? Math.round(((vol - pvol) / pvol) * 100) : null, strengths = [], weaknesses = [];
  if (ss.length >= planned && planned) strengths.push(`Assiduité parfaite : ${ss.length} séances sur ${planned} prévues.`); else if (ss.length) weaknesses.push(`${ss.length} séance${ss.length > 1 ? "s" : ""} sur ${planned} prévues : ${planned - ss.length} manquante${planned - ss.length > 1 ? "s" : ""}.`);
  if (prs) strengths.push(`${prs} record${prs > 1 ? "s" : ""} battu${prs > 1 ? "s" : ""} (charge ou force estimée).`);
  if (delta !== null && delta > 0) strengths.push(`Volume en hausse de ${delta} % par rapport à la semaine précédente.`); else if (delta !== null && delta < -10) weaknesses.push(`Volume en baisse de ${Math.abs(delta)} % par rapport à la semaine précédente.`);
  if (sleepAvg && sleepAvg >= 7) strengths.push(`Sommeil moyen de ${fmtH(sleepAvg)} : dans la bonne fourchette.`); else if (sleepAvg) weaknesses.push(`Sommeil moyen de ${fmtH(sleepAvg)} : sous les 7 h conseillées.`);
  if (lowMuscles.length) weaknesses.push(`Muscles sous ${WEEK_TARGET} séries : ${lowMuscles.map((k) => MUSCLES[k]).join(", ")}.`);
  if (avgMin && avgMin > prefs.maxMin) weaknesses.push(`Séances de ${avgMin} min en moyenne, au-dessus de ta limite de ${prefs.maxMin} min.`);
  const progres = [], techniques = [], byName = {}, before = log.sessions.filter((s) => s.date < ws);
  for (const s of ss) for (const e of s.exos || []) if (e.sets?.length) (byName[e.name] ||= []).push(e);
  for (const [name, arr] of Object.entries(byName)) {
    const sts = arr.map((e) => ({ e, st: exoStats(e.sets), top: Math.max(...e.sets.map((x) => num(x.kg))) })), best = sts.reduce((m, x) => (x.st.e1rm > m.st.e1rm ? x : m), sts[0]);
    let prev = null; for (let k = before.length - 1; k >= 0 && !prev; k--) { const pe = (before[k].exos || []).find((x) => x.name === name && x.sets?.length); if (pe) prev = { st: exoStats(pe.sets), top: Math.max(...pe.sets.map((x) => num(x.kg))) }; }
    if (prev) {
      const dl = prev.st.e1rm ? Math.round(((best.st.e1rm - prev.st.e1rm) / prev.st.e1rm) * 100) : best.top > prev.top ? 100 : 0;
      progres.push({ name, de: fmtKg(prev.top) + " kg", vers: fmtKg(best.top) + " kg", delta: dl });
      if (best.top < prev.top) techniques.push(`${name} : charge en baisse (${fmtKg(prev.top)} → ${fmtKg(best.top)} kg).`);
    } else progres.push({ name, nouveau: true, vers: fmtKg(best.top) + " kg", delta: null });
    for (const { e } of sts) { const reps = e.sets.map((x) => num(x.reps)); if (reps.length >= 3 && reps[0] - reps.at(-1) >= 2 && new Set(e.sets.map((x) => num(x.kg))).size === 1) { techniques.push(`${name} : chute de ${reps[0]} à ${reps.at(-1)} répétitions entre la 1re et la dernière série (charge un peu lourde ou repos trop court).`); break; } }
    if (arr.some((e) => e.diff === "Limite")) techniques.push(`${name} : ressenti « limite » cette semaine : soigne la technique avant d'ajouter de la charge.`);
  }
  progres.sort((x, y) => (y.delta ?? -999) - (x.delta ?? -999));
  return { ws, sessions: ss.length, planned, vol, delta, prs, sleepAvg, strengths, weaknesses, min, progres: progres.slice(0, 8), techniques: [...new Set(techniques)].slice(0, 6) };
}
const CATALOG = { pec: "Développé couché haltères", delt: "Élévation latérale", bi: "Curl haltères", tri: "Extension triceps à la poulie", fore: "Flexion poignet inversée", abs: "Crunch à la poulie", trap: "Haussements d'épaules",
  lat: "Tirage vertical prise serrée", low: "Extension lombaires (banc à 45°)", glute: "Pont fessier (hip thrust)", quad: "Squat Smith", ham: "Soulevé de terre roumain", calf: "Mollets debout (machine)" };
function proposals() {
  const out = [], pl = plannedSets();
  for (const name of namesWithHistory()) {
    const s = exoStatus(name); if (!s) continue;
    if (s.status === "mastered" && s.kg > 0) out.push({ id: "up:" + name, kind: "up", name, kg: s.kg + (s.kg >= 20 ? 2.5 : 1), text: `${name} : tu maîtrises ${fmtKg(s.kg)} kg, passe à ${fmtKg(s.kg + (s.kg >= 20 ? 2.5 : 1))} kg.` });
    else if (s.status === "difficulty" && s.kg > 0) out.push({ id: "down:" + name, kind: "down", name, kg: Math.max(0, s.kg - 2.5), text: `${name} : tu es en difficulté à ${fmtKg(s.kg)} kg, redescends à ${fmtKg(Math.max(0, s.kg - 2.5))} kg.` });
    else if (s.status === "stagne") out.push({ id: "stag:" + name, kind: "info", text: `${name} stagne à ${fmtKg(s.kg)} kg depuis 3 séances : change d'angle, ajoute du repos ou une série.` });
  }
  const days = prefs.days.filter((d) => plan[d].length).sort((x, y) => plan[x].length - plan[y].length), existing = new Set(DAYS.flatMap((d) => plan[d].map((e) => e.name)));
  const load = Object.fromEntries(days.map((d) => [d, plan[d].length])); // répartit les ajouts sur les jours les moins chargés
  Object.keys(MUSCLES).filter((k) => pl[k] < WEEK_TARGET && days.length && !existing.has(CATALOG[k])).sort((x, y) => pl[x] - pl[y]).slice(0, 3)
    .forEach((k) => { const day = days.reduce((m, d) => (load[d] < load[m] ? d : m), days[0]); load[day]++; out.push({ id: "add:" + k, kind: "add", muscle: k, day, exercise: CATALOG[k], text: `Ajouter « ${CATALOG[k]} » le ${day.toLowerCase()} : ${MUSCLES[k]} n'a que ${r1(pl[k])} série${pl[k] >= 2 ? "s" : ""} prévue${pl[k] >= 2 ? "s" : ""} (objectif ${WEEK_TARGET}).` }); });
  return out;
}
function applyProposal(p) {
  if (p.kind === "up" || p.kind === "down") DAYS.forEach((d) => plan[d].forEach((e) => { if (e.name === p.name) e.nextKg = p.kg; }));
  else if (p.kind === "add") plan[p.day].push({ name: p.exercise, sets: 3, reps: "6", restSec: restFor(p.day), note: "ajouté par le coach" });
}
function syncCard() {
  const c = syncMeta.code, t = syncMeta.last ? new Date(syncMeta.last).toLocaleTimeString("fr-FR", { hour: "2-digit", minute: "2-digit" }) : "—";
  return `<div class="card"><h2>Synchronisation entre appareils</h2>` + (c
    ? `<div>Activée · dernière synchro : <b>${t}</b></div>${syncMeta.err ? `<div class="mut" style="color:#ff8a80">${esc(syncMeta.err)}</div>` : ""}
      <div class="row" style="margin-top:8px"><button data-sync-now>Synchroniser</button><button data-sync-show>${showCode ? "Masquer le code" : "Afficher mon code"}</button><button data-sync-leave>Quitter</button></div>
      ${showCode ? `<div class="codebox">${c.match(/.{4}/g).join(" ")}</div><div class="mut">Saisis ce code sur tes autres appareils (« Rejoindre »). Garde-le secret : il donne accès à toutes tes données.</div>` : ""}`
    : `<div class="mut">Retrouve tes séances sur ton téléphone, dans Safari et sur l'écran d'accueil. Les données sont stockées sur ton serveur, pas chez un tiers.</div>
      <div class="row" style="margin-top:8px"><button class="pri" data-sync-create>Créer ma synchronisation</button></div>
      <label>J'ai déjà un code</label><div class="row"><input id="joinCode" class="grow" placeholder="xxxx xxxx xxxx xxxx xxxx xxxx" autocapitalize="off" autocomplete="off"><button data-sync-join>Rejoindre</button></div>`)
    + `<div class="mut" style="margin-top:6px">${esc(syncMsg)}</div><div class="mut">La photo du corps et les vidéos ne sont pas synchronisées.</div></div>`;
}
function healthCard() {
  const c = syncMeta.code, url = location.origin + "/api/health/ingest", t = ci();
  const last = health && health.ts ? new Date(health.ts).toLocaleString("fr-FR", { weekday: "long", hour: "2-digit", minute: "2-digit" }) : null;
  return `<div class="card"><h2>Apple Santé</h2>
    <div class="mut">Une appli web ne peut pas lire Santé directement. Un raccourci iPhone (appli Raccourcis, gratuite) lit tes données chaque matin et les envoie à ton serveur : sommeil, pas, poids, fréquence cardiaque au repos. Aucun compte, aucun coût.</div>` + (!c
    ? '<div class="row" style="margin-top:8px"><button class="pri" data-sync-create>Activer la synchronisation (nécessaire)</button></div>'
    : `<div class="row" style="margin-top:10px">${last ? `<span class="pill go">Dernière réception : ${esc(last)}</span>` : '<span class="pill rest">Rien reçu pour l\'instant</span>'}</div>
      ${t.sleep || t.steps || t.weight || t.restHr || t.exMin || t.stand || t.km ? `<div class="chips" style="justify-content:flex-start;margin-top:8px">${t.sleep ? `<span class="chip">Sommeil ${fmtH(t.sleep)}</span>` : ""}${t.steps ? `<span class="chip">${t.steps} pas</span>` : ""}${t.weight ? `<span class="chip">${fmtKg(t.weight)} kg</span>` : ""}${t.restHr ? `<span class="chip">FC repos ${t.restHr}</span>` : ""}${t.activeKcal ? `<span class="chip">${t.activeKcal} kcal actives</span>` : ""}${t.exMin ? `<span class="chip">${t.exMin} min d'exercice</span>` : ""}${t.stand ? `<span class="chip">${t.stand} h debout</span>` : ""}${t.km ? `<span class="chip">${String(t.km).replace(".", ",")} km</span>` : ""}</div>` : ""}
      <label>Adresse à utiliser dans le raccourci (méthode POST)</label><div class="codebox" style="font-size:.78rem;text-align:left">${esc(url)}</div>
      <div class="row" style="margin-top:6px"><button data-copy="url">Copier l'adresse</button><button data-copy="code">Copier mon code</button><button data-health-test>Tester la réception</button></div>
      <div class="mut" style="margin-top:8px">Corps JSON du raccourci : <code>code</code> (ton code de synchronisation), puis, tous facultatifs : <code>sommeil</code>, <code>pas</code>, <code>poids</code>, <code>fcRepos</code>, <code>kcalActives</code>, <code>minExercice</code>, <code>heuresDebout</code>, <code>distanceKm</code> (anneaux Fitness).</div>
      <label>Séances FitBeat vers Santé et Fitness (méthode GET)</label><div class="codebox" style="font-size:.78rem;text-align:left;word-break:break-all">${esc(location.origin + "/api/health/workouts?code=" + c)}</div><div class="mut" style="margin-top:6px">Renvoie tes séances récentes (début, minutes, kcal) une seule fois chacune : le raccourci les enregistre avec l\'action « Enregistrer un entraînement », et elles comptent dans tes anneaux Fitness.</div>`)
    + `<div class="mut" style="margin-top:6px">${esc(healthMsg)}</div></div>`;
}
function pushCard() {
  return `<div class="card"><h2>Rappels sur le téléphone</h2>` + (!pushSupported
    ? '<div class="mut">Non disponible ici. Sur iPhone : ajoute d\'abord l\'appli à l\'écran d\'accueil (Safari, Partager), puis ouvre-la depuis son icône.</div>'
    : pushOn ? `<div>Activés. Un rappel les jours de séance non faite, et un message quand ton bilan est prêt.</div>
      <label>Heure du rappel</label><input type="time" data-ptime value="${store.get("pushTime", "18:00")}">
      <div class="row" style="margin-top:8px"><button data-push-test>Envoyer un test</button><button data-push-off>Désactiver</button></div>`
    : '<div class="mut">Un rappel les jours de séance non faite, et un message quand ton bilan est prêt. Demande l\'autorisation du téléphone et active la synchronisation si besoin.</div><div class="row" style="margin-top:8px"><button class="pri" data-push-on>Activer les rappels</button></div>')
    + `<div class="mut" style="margin-top:6px">${esc(pushMsg)}</div></div>`;
}
// ---------- Affluence de la salle ----------
const GYM = { name: "Fitness Park Amiens Centre-Ville", open: 6, close: 23, maps: "https://www.google.com/maps/search/?api=1&query=Fitness+Park+Amiens+Centre-Ville+56+rue+des+Trois+Cailloux" };
// Profil type d'une salle française (estimation générale, pas une mesure de ta salle) : 6 h → 22 h
const CROWD_BASE = { sem: [15, 35, 35, 25, 20, 25, 45, 45, 30, 25, 35, 65, 90, 95, 80, 50, 25], we: [10, 15, 20, 35, 55, 60, 55, 45, 40, 40, 40, 40, 35, 30, 25, 20, 10] };
const CROWD_LVL = { 1: 20, 2: 55, 3: 90 };
let crowdSel = "auto";
function crowdCurve(kind) {
  const pers = Array.from({ length: 17 }, () => []);
  for (const x of log.sessions) { if (!x.crowd || !x.ts) continue; const st = new Date(x.ts - (x.min || 0) * 60000), we = [0, 6].includes(st.getDay()), h = st.getHours() - 6; if ((kind === "we") === we && h >= 0 && h < 17) pers[h].push(CROWD_LVL[x.crowd]); }
  for (const x of crowdLive) { const st = new Date(x.ts), we = [0, 6].includes(st.getDay()), h = st.getHours() - 6; if ((kind === "we") === we && h >= 0 && h < 17) pers[h].push(CROWD_LVL[x.lvl]); }
  return CROWD_BASE[kind].map((b, i) => { const n = pers[i].length, w = Math.min(1, n / 3), p = n ? pers[i].reduce((a, c) => a + c, 0) / n : 0; return { h: i + 6, v: Math.round(b * (1 - w) + p * w), n }; });
}
function calmWindows(cur) {
  const out = []; let st = null;
  cur.forEach((c, i) => { const calm = c.v <= 35; if (calm && st === null) st = c.h; if ((!calm || i === cur.length - 1) && st !== null) { const end = calm ? c.h + 1 : c.h; if (end - st >= 2) out.push([st, end]); st = null; } });
  return out;
}
function crowdCard() {
  const nowD = new Date(), todayWe = [0, 6].includes(nowD.getDay()), kind = crowdSel === "auto" ? (todayWe ? "we" : "sem") : crowdSel, cur = crowdCurve(kind);
  const nPers = log.sessions.filter((x) => x.crowd).length, calm = calmWindows(cur), nowH = nowD.getHours(), isToday = (kind === "we") === todayWe;
  const lab = (v) => (v <= 35 ? "calme" : v <= 65 ? "moyen" : "chargé"), here = cur.find((c) => c.h === nowH);
  const last = crowdLive[crowdLive.length - 1], ageMin = last ? Math.round((Date.now() - last.ts) / 60000) : null, fresh = last && ageMin < 60, LL = { 1: "calme", 2: "normal", 3: "bondée" };
  return `<div class="card"><h2>Affluence de ta salle</h2><div class="mut">${GYM.name} · ouverte ${GYM.open} h – ${GYM.close} h, 7 j / 7</div>
    <div class="seg" style="margin:10px 0"><button data-crowd="auto" class="${crowdSel === "auto" ? "on" : ""}">Aujourd'hui</button><button data-crowd="sem" class="${crowdSel === "sem" ? "on" : ""}">Semaine</button><button data-crowd="we" class="${crowdSel === "we" ? "on" : ""}">Week-end</button></div>
    <div class="crowd">${cur.map((c) => `<div class="cb ${isToday && c.h === nowH ? "now" : ""}" title="${c.h} h : ${lab(c.v)}"><i class="${c.v <= 35 ? "lo" : c.v <= 65 ? "mid" : "hi"}" style="height:${Math.max(6, c.v)}%"></i><span>${c.h % 3 === 0 ? c.h : ""}</span></div>`).join("")}</div>
    <div style="margin-top:8px">${calm.length ? "Créneaux calmes : <b>" + calm.map(([a, b]) => `${a} h – ${b} h`).join(", ") + "</b>" : "Pas de créneau vraiment calme."}${isToday && nowH >= GYM.open && nowH < GYM.close ? (fresh ? ` · maintenant : <b>${LL[last.lvl]}</b> <span class="mut">(signalé il y a ${ageMin} min)</span>` : here ? ` · maintenant : <b>${lab(here.v)}</b> <span class="mut">(estimation)</span>` : "") : ""}</div>
    <div class="row" style="margin-top:10px"><span class="mut grow">Tu y es ? Signale l'affluence :</span>${[[1, "Calme"], [2, "Normal"], [3, "Bondée"]].map(([v, l]) => `<button class="small" data-crowd-live="${v}">${l}</button>`).join("")}</div>
    <div class="mut" style="margin-top:6px">${nPers ? `Basé sur un profil type de salle, corrigé par ${nPers} de tes séances notées.` : "Estimation d'après un profil type de salle : Fitness Park ne publie pas ses chiffres. Après chaque séance, note l'affluence : l'appli apprend les vraies heures de ta salle."}</div>
    <a class="btnlink" style="margin-top:8px" href="${GYM.maps}" target="_blank" rel="noopener">Affluence en direct (Google Maps)</a></div>`;
}
function crowdAsk(s) { return `<div class="card"><h2>Comment était la salle ?</h2><div class="row" style="margin-top:6px">${[[1, "Calme"], [2, "Normal"], [3, "Bondée"]].map(([v, l]) => `<button data-crowd-rate="${v}" class="${s.crowd === v ? "pri" : ""}">${l}</button>`).join("")}</div><div class="mut" style="margin-top:6px">${s.crowd ? "Merci, c'est noté pour tes prochains créneaux." : "Une touche, pour affiner les heures calmes."}</div></div>`; }
// ---------- Arrivée à la salle ----------
let arrived = false, gymMsg = "";
const gymDist = (a, b) => { const R = 6371000, r = Math.PI / 180, dp = (b.lat - a.lat) * r, dl = (b.lon - a.lon) * r, x = Math.sin(dp / 2) ** 2 + Math.cos(a.lat * r) * Math.cos(b.lat * r) * Math.sin(dl / 2) ** 2; return 2 * R * Math.asin(Math.sqrt(x)); };
const getPos = () => new Promise((ok, ko) => navigator.geolocation ? navigator.geolocation.getCurrentPosition((p) => ok({ lat: p.coords.latitude, lon: p.coords.longitude }), ko, { enableHighAccuracy: true, timeout: 10000, maximumAge: 60000 }) : ko(new Error("Position indisponible")));
async function checkArrival() {
  if (!prefs.gym || active || arrived || doneToday() || !plan[DAYS[todayIdx()]].length || store.get("arrivedNo", "") === dayKey()) return;
  try { const p = await getPos(); if (gymDist(p, prefs.gym) <= 250) { arrived = true; if (tab === "home" && !active) render(); } } catch {}
}
document.addEventListener("visibilitychange", () => { if (document.visibilityState === "visible") { checkArrival(); if (tab === "home" && !active) render(); } });
setInterval(() => { if (document.visibilityState === "visible" && tab === "home" && !active && !document.activeElement?.matches("input,textarea,select")) render(); }, 60000); // heure, « maintenant » et signalements à jour sans rien toucher
function arrivedCard() { const t = DAYS[todayIdx()]; return arrived && !active && !doneToday() ? `<div class="card"><h2>Tu es à la salle</h2><div class="mut">${esc(DAYTITLE[t] || t)} au programme. On y va ?</div><div class="row" style="margin-top:8px"><button class="pri" data-start="${t}">Lancer la séance</button><button data-arrive-no>Pas maintenant</button></div></div>` : ""; }
function gymCard() {
  const url = syncMeta.code ? `${location.origin}/api/arrive?code=${syncMeta.code}` : "";
  return `<div class="card"><h2>Salle et écran</h2>
    <div class="mut">Enregistre la position de ta salle : à l'ouverture de l'appli sur place, elle te propose de lancer la séance.</div>
    <div class="row" style="margin-top:8px"><button data-gym-set class="${prefs.gym ? "" : "pri"}">${prefs.gym ? "Mettre à jour ma salle (ici)" : "Je suis à la salle : enregistrer"}</button>${prefs.gym ? "<button data-gym-clear>Oublier</button>" : ""}</div>
    <div class="mut" style="margin-top:6px">${esc(gymMsg)}</div>
    <div class="row" style="margin-top:10px"><button data-awake class="${prefs.awake === false ? "" : "pri"}">${prefs.awake === false ? "Écran : mise en veille normale" : "Écran toujours allumé pendant la séance"}</button></div>
    <details style="margin-top:10px"><summary>Détection automatique + Ne pas déranger (iPhone)</summary>
      <div class="mut" style="margin-top:6px">Appli ouverte, la détection ci-dessus suffit. Pour être prévenu sans ouvrir l'appli et activer « Ne pas déranger » en arrivant :<br>1. App Raccourcis, onglet Automatisation, + , « Arriver », choisis ta salle, « Exécuter immédiatement ».<br>2. Ajoute l'action « Définir un Focus » : Ne pas déranger, Activer.<br>3. Ajoute l'action « Obtenir le contenu de l'URL » avec : <b style="word-break:break-all">${url ? esc(url) : "(active d'abord la synchronisation et les rappels)"}</b><br>Tu recevras « Tu es à la salle » (une fois par jour de séance). Prévoie une 2e automatisation « Quitter » → Focus désactivé.</div></details></div>`;
}
function voiceCard() {
  return `<div class="card"><h2>Voix du coach</h2><div class="mut">Le coach annonce la séance, le repos, les séries suivantes, et lit ses réponses.</div>
    <div class="row" style="margin-top:8px"><button data-voice class="${voiceOn ? "pri" : ""}">${voiceOn ? "Voix activée" : "Voix désactivée"}</button><button data-voice-test>Tester</button></div>
    <div class="mut" style="margin-top:6px">${SR ? "Micro disponible : bouton 🎤 dans Coach et pendant les séances (« soixante kilos six fois », « série faite », « passe le repos »)." : "Micro non disponible sur cet appareil ou ce navigateur."} La voix demande un premier toucher pour se déclencher.</div></div>`;
}
async function generateBilan(ws) {
  const r = weeklyReport(ws);
  const res = await api("/api/coach", { messages: [{ role: "user", content: "Rédige mon bilan de la semaine : résume mes entraînements, mes progrès techniques, les points à améliorer et ce que je dois faire la semaine prochaine (charges, muscles à renforcer, récupération). 8 phrases maximum, en français." }],
    context: { profile, memoire: coachBrief(), sante: santeContext(), bilan: { seances: r.sessions, prevues: r.planned, volumeKg: r.vol, variationVolumePourcent: r.delta, records: r.prs, sommeilMoyenH: r.sleepAvg, pointsForts: r.strengths, pointsAAmeliorer: r.weaknesses, progresTechniques: r.progres, pointsTechniques: r.techniques }, muscles: muscleContext(), progression: progressionContext(), propositions: proposals().map((p) => p.text) } });
  reportAI[ws] = stripMemo(res.reply); save(); return reportAI[ws];
}
const autoTried = {};
async function autoBilanAI() { // chaque semaine, le bilan rédigé se prépare tout seul à la première ouverture
  const ws = addDays(weekStart(), -7); if (reportAI[ws] || autoTried[ws] || !weeklyReport(ws).sessions) return; autoTried[ws] = true;
  try { await generateBilan(ws); if ((tab === "track" || tab === "home") && !active) render(); } catch { /* silencieux : le bouton manuel reste disponible */ }
}
function bilanPage() {
  const cur = weekStart(), ws = bilanWeek === "cur" ? cur : addDays(cur, -7), r = weeklyReport(ws), props = proposals(), done = applied[ws] || [], mem = coachMemory();
  const sw = `<div class="seg" style="margin:0 0 12px"><button data-bw="last" class="${bilanWeek === "last" ? "on" : ""}">Semaine dernière</button><button data-bw="cur" class="${bilanWeek === "cur" ? "on" : ""}">Cette semaine</button></div>`;
  const list = (t, items, cls) => `<div class="card"><h2>${t}</h2>${items.length ? `<ul class="tips ${cls}">${items.map((x) => `<li>${esc(x)}</li>`).join("")}</ul>` : '<div class="mut">Rien à signaler.</div>'}</div>`;
  if (!r.sessions) return sw + autoCard() + '<div class="card"><h2>Bilan</h2><div class="mut">Aucune séance enregistrée sur cette période. Le bilan se remplit dès ta première séance.</div></div>';
  const ai = reportAI[ws];
  return sw + `<div class="tiles" style="margin-bottom:12px">
      <div class="tile"><span class="tl">Séances</span><div class="tv">${r.sessions} / ${r.planned}</div><small class="mut">${r.min} min</small></div>
      <div class="tile"><span class="tl">Volume total</span><div class="tv">${r.vol}<small>kg</small></div><small class="mut">${r.delta === null ? "1re semaine" : (r.delta >= 0 ? "+" : "") + r.delta + " % vs semaine précédente".replace("vs ", "par rapport à la ")}</small></div>
      <div class="tile"><span class="tl">Records</span><div class="tv">${r.prs}</div></div>
      <div class="tile"><span class="tl">Sommeil moyen</span><div class="tv">${r.sleepAvg ? fmtH(r.sleepAvg) : "—"}</div></div></div>
    ${list("Points forts", r.strengths, "good")}${list("À améliorer", r.weaknesses, "warn")}
    ${r.progres.length ? `<div class="card"><h2>Progrès techniques</h2>${r.progres.map((p) => `<div class="prog-row"><span class="grow">${esc(p.name)}</span>${p.nouveau ? `<span class="mut">nouveau · ${p.vers}</span>` : `<span class="mut">${p.de} → ${p.vers}</span><b class="${p.delta > 0 ? "up" : p.delta < 0 ? "down" : ""}">${p.delta > 0 ? "▲ +" : p.delta < 0 ? "▼ " : "= "}${p.delta ?? 0} %</b>`}</div>`).join("")}<div class="mut" style="margin-top:8px">Évolution de la force estimée (1RM) par rapport à ta séance précédente sur le même exercice.</div></div>` : ""}
    ${r.techniques.length ? list("Points techniques à surveiller", r.techniques, "warn") : ""}
    <div class="card"><h2>Ce que le coach a retenu de toi</h2><ul class="tips">
      <li><b>Maîtrisés :</b> ${mem.exercicesMaitrises.join(", ") || "aucun pour l'instant"}</li><li><b>En difficulté :</b> ${mem.exercicesEnDifficulte.join(", ") || "aucun"}</li><li><b>Qui stagnent :</b> ${mem.exercicesQuiStagnent.join(", ") || "aucun"}</li>
      <li><b>Disponibilités :</b> ${prefs.days.map((d) => d.slice(0, 3).toLowerCase()).join(", ")} · ${prefs.maxMin} min max</li>${prefs.limits ? `<li><b>À éviter :</b> ${esc(prefs.limits)}</li>` : ""}
      ${mem.assiduiteSur4Semaines ? `<li><b>Assiduité (4 semaines) :</b> ${mem.assiduiteSur4Semaines}</li>` : ""}</ul>
      <div class="mut">Tout est calculé à partir de ton historique ; modifie tes disponibilités dans Profil.</div></div>
    ${autoCard()}
    <div class="card"><h2>Propositions pour la semaine prochaine</h2>${props.length ? props.map((p) => `<div class="prop"><div class="grow">${esc(p.text)}</div>${p.kind === "info" ? "" : done.includes(p.id) ? '<span class="pill go">✓ Appliqué</span>' : `<button class="pri small" data-apply="${esc(p.id)}">Appliquer</button>`}</div>`).join("") : '<div class="mut">Aucune modification conseillée pour l\'instant.</div>'}
      <div class="mut" style="margin-top:8px">Rien n'est modifié sans ton accord. Une charge conseillée est préremplie à la prochaine séance.</div></div>
    <div class="card"><h2>Bilan rédigé par le coach IA</h2>${ai ? `<div>${esc(ai)}</div>` : '<div class="mut">Le bilan ci-dessus est calculé sur ton téléphone. L\'IA peut le commenter et t\'expliquer quoi changer.</div>'}
      <div class="row" style="margin-top:10px"><button class="pri" data-bilan-ai ${bilanBusy ? "disabled" : ""}>${bilanBusy ? "Rédaction…" : ai ? "Relancer" : "Rédiger mon bilan"}</button><span class="mut">${esc(bilanMsg)}</span></div></div>`;
}

// ---------- Muscles : ce qui est travaillé, récupéré, et ce qui manque cette semaine ----------
const MUSCLES = { pec: "Pectoraux", delt: "Épaules", bi: "Biceps", tri: "Triceps", fore: "Avant-bras", abs: "Abdominaux", trap: "Trapèzes", lat: "Dorsaux", low: "Lombaires", glute: "Fessiers", quad: "Quadriceps", ham: "Ischio-jambiers", calf: "Mollets" };
const WEEK_TARGET = 10; // repère courant : ~10 séries par muscle et par semaine ; une série « secondaire » compte pour une demi-série
const RECOVERY_MS = 48 * 3600e3;
const EXO_MUSCLES = { // nom exact -> [principaux, secondaires]
  "Développé incliné Smith": [["pec"], ["delt", "tri"]], "Écartés pectoraux (machine / poulie)": [["pec"], []], "Développé couché": [["pec"], ["tri", "delt"]],
  "Curl pupitre": [["bi"], ["fore"]], "Curl marteau (enchaîné)": [["bi", "fore"], []], "Flexion poignet (avant-bras)": [["fore"], []],
  "Tractions": [["lat"], ["bi", "trap", "fore"]], "Tirage vertical": [["lat"], ["bi"]], "Tirage horizontal (barre)": [["lat", "trap"], ["bi", "delt"]], "Tirage horizontal (unilatéral)": [["lat"], ["bi", "trap"]],
  "Triceps (enchaîné avec trapèzes)": [["tri"], []], "Trapèzes (enchaîné avec triceps)": [["trap"], []], "Extension triceps": [["tri"], []],
  "Flexion de jambes (ischio-jambiers)": [["ham"], ["calf"]], "Extension quadriceps": [["quad"], []], "Presse": [["quad", "glute"], ["ham"]], "Fente bulgare": [["quad", "glute"], ["ham"]], "Mollets (machine)": [["calf"], []], "Abdos": [["abs"], []], "Curl concentré (poulie basse)": [["bi"], ["fore"]], "Crunch poulie haute": [["abs"], []], "Crunch machine": [["abs"], []],
  "Tirage prise neutre": [["lat"], ["bi", "trap"]], "Tirage unilatéral": [["lat"], ["bi"]], "Écartée à la poulie": [["pec"], []],
  "Curl incliné": [["bi"], ["fore"]], "Curl marteau": [["bi", "fore"], []], "Extension poulie basse": [["tri"], []], "Développé militaire Smith": [["delt"], ["tri", "trap"]], "Élévation latérale": [["delt"], []], "Oiseau": [["delt"], ["trap"]],
};
const KEYWORDS = [
  [/haussement|shrug/i, [["trap"], []]], // exercices ajoutés à la main : reconnaissance par mots-clés
  [/pompe|dips/i, [["pec", "tri"], ["delt"]]], [/d[ée]velopp[ée].*(militaire|[ée]paule)|[ée]l[ée]vation|oiseau/i, [["delt"], []]], [/d[ée]velopp[ée]|pec|[ée]cart/i, [["pec"], ["tri", "delt"]]],
  [/traction|tirage|rowing/i, [["lat"], ["bi", "trap"]]], [/trap[èe]ze|shrug/i, [["trap"], []]], [/curl.*(jambe|ischio)|leg curl|flexion.*jambe/i, [["ham"], []]], [/curl|biceps/i, [["bi"], ["fore"]]],
  [/triceps|barre au front|extension.*poulie/i, [["tri"], []]], [/poignet|avant-bras/i, [["fore"], []]], [/squat|presse|fente|extension.*(jambe|quadriceps)/i, [["quad", "glute"], ["ham"]]],
  [/soulev[ée]|good morning|romanian/i, [["ham", "glute", "low"], []]], [/pont|hip thrust|fessier/i, [["glute"], ["ham"]]], [/mollet/i, [["calf"], []]], [/abdo|crunch|gainage|planche|relev[ée].*jambe/i, [["abs"], []]], [/lombaire|hyperextension/i, [["low"], ["glute"]]],
];
function musclesOf(name) {
  if (EXO_MUSCLES[name]) return EXO_MUSCLES[name];
  const k = KEYWORDS.find(([re]) => re.test(name)); return k ? k[1] : [[], []];
}
function muscleStats(wsArg) {
  const st = Object.fromEntries(Object.keys(MUSCLES).map((k) => [k, { sets: 0, last: 0 }])), ws = wsArg || weekStart(), we = addDays(ws, 7);
  const add = (name, n, ts, inWeek) => { const [p, s] = musclesOf(name); for (const [list, w] of [[p, 1], [s, 0.5]]) for (const m of list) { if (inWeek) st[m].sets += n * w; st[m].last = Math.max(st[m].last, ts); } };
  for (const s of log.sessions) { const ts = s.ts || new Date(s.date + "T12:00:00").getTime(); for (const e of s.exos || []) { const n = e.sets?.length ?? e.setsDone ?? 0; if (n) add(e.name, n, ts, s.date >= ws && s.date < we); } }
  if (active && ws === weekStart()) for (const e of active.exos) { const n = e.rows.filter((r) => r.done).length; if (n) add(e.name, n, Date.now(), true); } // mis à jour en direct pendant la séance
  return st;
}
function plannedSets() {
  const pl = Object.fromEntries(Object.keys(MUSCLES).map((k) => [k, 0]));
  for (const d of DAYS) for (const e of plan[d]) { const [p, s] = musclesOf(e.name); for (const m of p) pl[m] += e.sets; for (const m of s) pl[m] += e.sets * 0.5; }
  return pl;
}
const r1 = (x) => String(Math.round(x * 10) / 10).replace(".", ",");
function santeContext() { // pas, fréquence cardiaque au repos, poids des 7 derniers jours renseignés par Apple Santé
  const days = Object.keys(checkin).sort().slice(-7).map((d) => ({ jour: d, pas: checkin[d].steps ?? null, minExercice: checkin[d].exMin ?? null, fcRepos: checkin[d].restHr ?? null, poidsKg: checkin[d].weight ?? null, kcalActives: checkin[d].activeKcal ?? null })).filter((x) => x.pas || x.fcRepos || x.poidsKg || x.kcalActives);
  return days.length ? days : null;
}
function muscleContext() {
  const st = muscleStats(), now = Date.now(), pl = plannedSets();
  return { cetteSemaine: Object.keys(MUSCLES).map((k) => ({ muscle: MUSCLES[k], series: r1(st[k].sets), prevuesDansLeProgramme: r1(pl[k]) })), objectifParMuscle: WEEK_TARGET,
    sollicitesMoinsDe48h: Object.keys(MUSCLES).filter((k) => st[k].last && now - st[k].last < RECOVERY_MS).map((k) => MUSCLES[k]),
    manquantsCetteSemaine: Object.keys(MUSCLES).filter((k) => st[k].sets < WEEK_TARGET).map((k) => MUSCLES[k]) };
}
// silhouette stylisée ; chaque zone est dessinée à gauche puis reflétée à droite
const BODY = {
  sil: [[[56, 78], [74, 76], [72, 150], [62, 208], [44, 208], [46, 150]], [[68, 196], [100, 196], [98, 300], [94, 398], [76, 398], [74, 300]]],
  torso: [[60, 74], [140, 74], [134, 122], [132, 198], [68, 198], [66, 122]],
  front: { delt: [[58, 80], [72, 72], [84, 76], [86, 96], [76, 106], [62, 100]], pec: [[88, 80], [100, 82], [100, 114], [88, 117], [80, 106], [82, 92]],
    bi: [[60, 106], [74, 108], [72, 148], [58, 150], [55, 128]], fore: [[56, 154], [70, 152], [62, 206], [48, 208], [46, 182]], abs: [[90, 120], [100, 120], [100, 190], [92, 188]],
    quad: [[70, 202], [98, 202], [96, 292], [80, 294], [72, 252]], calf: [[76, 302], [94, 302], [92, 392], [80, 394], [76, 350]] },
  back: { delt: [[58, 80], [72, 74], [80, 78], [80, 98], [70, 104], [60, 98]], lat: [[80, 102], [98, 114], [98, 162], [84, 158], [77, 130]],
    tri: [[60, 106], [74, 108], [72, 148], [58, 150], [55, 128]], fore: [[56, 154], [70, 152], [62, 206], [48, 208], [46, 182]],
    glute: [[72, 198], [98, 198], [98, 234], [76, 232], [70, 216]], ham: [[72, 238], [98, 238], [96, 298], [80, 300], [72, 270]], calf: [[76, 304], [94, 304], [92, 392], [80, 394], [76, 350]] },
  backCenter: { trap: [[100, 66], [86, 74], [78, 84], [90, 98], [100, 112], [110, 98], [122, 84], [114, 74]], low: [[88, 166], [112, 166], [112, 192], [88, 192]] },
};
function bodySVG(status, side) {
  const pts = (p) => p.map((q) => q.join(",")).join(" "), mir = (p) => p.map(([x, y]) => [200 - x, y]);
  const zone = (k, p) => { const c = "m-" + (status[k] || "n"), t = `<title>${MUSCLES[k]}</title>`; return `<polygon class="${c}" points="${pts(p)}">${t}</polygon><polygon class="${c}" points="${pts(mir(p))}">${t}</polygon>`; };
  const sil = BODY.sil.map((p) => `<polygon class="m-s" points="${pts(p)}"/><polygon class="m-s" points="${pts(mir(p))}"/>`).join("");
  const zones = Object.entries(BODY[side]).map(([k, p]) => zone(k, p)).join("");
  const centers = side === "back" ? Object.entries(BODY.backCenter).map(([k, p]) => `<polygon class="m-${status[k] || "n"}" points="${pts(p)}"><title>${MUSCLES[k]}</title></polygon>`).join("") : "";
  return `<figure><svg viewBox="0 0 200 410" role="img" aria-label="${side === "front" ? "Vue de face" : "Vue de dos"}"><circle class="m-s" cx="100" cy="32" r="22"/><rect class="m-s" x="92" y="52" width="16" height="22"/><polygon class="m-s" points="${pts(BODY.torso)}"/>${sil}${zones}${centers}</svg><figcaption>${side === "front" ? "Avant" : "Arrière"}</figcaption></figure>`;
}
function musclesCard() {
  const st = muscleStats(), now = Date.now(), pl = plannedSets(), status = {};
  for (const k in MUSCLES) status[k] = !st[k].last ? "n" : now - st[k].last < RECOVERY_MS ? "y" : "g";
  const rows = Object.keys(MUSCLES).map((k) => ({ k, done: st[k].sets, planned: pl[k] })).sort((x, y) => x.done - y.done);
  const missing = rows.filter((r) => r.done < WEEK_TARGET), short = rows.filter((r) => r.planned < WEEK_TARGET);
  return `<div class="mm-figs">${bodySVG(status, "front")}${bodySVG(status, "back")}</div>
    <div class="legend"><span><i class="dot g"></i>Récupérés</span><span><i class="dot y"></i>Sollicités (moins de 48 h)</span><span><i class="dot n"></i>Pas encore renseignés</span></div>
    <h2 style="margin-top:14px">Cette semaine</h2>
    ${rows.map((r) => `<div class="mrow"><span>${MUSCLES[r.k]}</span><div class="bar"><i style="width:${Math.min(100, (r.done / WEEK_TARGET) * 100)}%"></i></div><b>${r1(r.done)}/${WEEK_TARGET}</b></div>`).join("")}
    <div style="margin-top:10px"><b>Il manque :</b> ${missing.length ? missing.map((r) => MUSCLES[r.k]).join(", ") : "rien, tous les muscles ont atteint " + WEEK_TARGET + " séries."}</div>
    ${short.length ? `<div class="mut" style="margin-top:6px">Ton programme actuel prévoit moins de ${WEEK_TARGET} séries pour : ${short.map((r) => `${MUSCLES[r.k]} (${r1(r.planned)})`).join(", ")}. Il faudrait y ajouter un exercice pour les atteindre.</div>` : ""}
    <div class="mut" style="margin-top:8px">Repère indicatif : environ ${WEEK_TARGET} séries par muscle et par semaine pour progresser ; un exercice secondaire compte pour une demi-série. Les couleurs montrent ton dernier travail enregistré, pas l'état réel de tes muscles.</div>`;
}
// ---------- Encyclopédie anatomique 3D ----------
const ANAT = {
  pec: { nom: "Grand pectoral", fonc: "Rapproche le bras vers l'avant et vers l'intérieur du corps (flexion, adduction, rotation interne de l'épaule). C'est le muscle de la poussée : développé, pompes.", conseil: "Omoplates serrées et basses, descente contrôlée en 2 à 3 secondes, coudes à environ 45° du buste.", exos: ["Développé couché", "Développé incliné", "Écartés à la poulie", "Pompes", "Dips (buste penché)"] },
  delt: { nom: "Deltoïde", fonc: "Trois faisceaux : l'antérieur lève le bras vers l'avant, le moyen vers le côté (élargit les épaules), le postérieur le ramène vers l'arrière. Il stabilise aussi l'épaule.", conseil: "Le faisceau moyen et le postérieur sont souvent négligés : élévations latérales et oiseau.", exos: ["Développé militaire", "Élévations latérales", "Oiseau", "Face pull"] },
  bi: { nom: "Biceps brachial", fonc: "Fléchit le coude et tourne l'avant-bras paume vers le haut (supination). Aide aussi à lever le bras vers l'avant.", conseil: "Coudes fixes le long du corps, pas d'élan du dos. Le curl marteau sollicite aussi le brachial et l'avant-bras.", exos: ["Curl barre", "Curl pupitre", "Curl incliné", "Curl marteau", "Tractions en supination"] },
  tri: { nom: "Triceps brachial", fonc: "Étend le coude. Ses trois chefs forment environ les deux tiers du volume du bras ; le chef long aide aussi à ramener le bras vers le corps.", conseil: "Coudes immobiles, extension complète sans verrouiller brutalement l'articulation.", exos: ["Extension à la poulie", "Barre au front", "Dips", "Développé couché prise serrée"] },
  fore: { nom: "Avant-bras (fléchisseurs, extenseurs, brachio-radial)", fonc: "Fléchissent et étendent le poignet et les doigts : ils assurent la force de serrage et la prise sur la barre.", conseil: "Travail léger et souvent : ils récupèrent vite. Les tirages et le curl marteau les sollicitent déjà.", exos: ["Flexion de poignet", "Extension de poignet", "Curl marteau", "Marche du fermier", "Suspension à la barre"] },
  abs: { nom: "Abdominaux (droit de l'abdomen et obliques)", fonc: "Fléchissent et stabilisent le tronc, protègent la colonne. Les « tablettes » sont visibles selon la masse grasse, pas seulement selon le travail.", conseil: "Dos plaqué, expire à l'effort ; le gainage compte autant que les crunchs.", exos: ["Crunch", "Relevé de jambes", "Gainage", "Roue abdominale"] },
  trap: { nom: "Trapèze", fonc: "Élève les épaules (haut), rapproche les omoplates (milieu), les abaisse (bas) et stabilise le cou. Visible surtout de dos.", conseil: "Haussements sans rouler les épaules ; le tirage horizontal travaille surtout le milieu du trapèze.", exos: ["Haussements d'épaules", "Tirage horizontal", "Face pull", "Soulevé de terre"] },
  lat: { nom: "Grand dorsal", fonc: "Tire le bras vers le bas et vers l'arrière (adduction, extension, rotation interne). Il donne la largeur du dos.", conseil: "Pars des omoplates plutôt que des mains : imagine tirer les coudes vers les poches.", exos: ["Tractions", "Tirage vertical", "Tirage horizontal", "Rowing unilatéral", "Pull-over à la poulie"] },
  low: { nom: "Lombaires (érecteurs du rachis)", fonc: "Étendent le tronc et maintiennent la colonne droite. Elles encaissent les charges lourdes de soulevé et de squat.", conseil: "Dos neutre, jamais arrondi sous charge. Mieux vaut peu de charge et une exécution propre.", exos: ["Hyperextension", "Soulevé de terre roumain", "Good morning (léger)", "Gainage"] },
  glute: { nom: "Grand fessier", fonc: "Étend et tourne la hanche vers l'extérieur : le plus gros muscle du corps, moteur du squat, de la course et du saut.", conseil: "Pousse par les talons et contracte en haut du mouvement (hip thrust : bassin bien verrouillé).", exos: ["Hip thrust", "Squat", "Fente bulgare", "Soulevé de terre roumain", "Presse"] },
  quad: { nom: "Quadriceps", fonc: "Quatre chefs qui étendent le genou ; le droit fémoral aide aussi à lever la cuisse. Ils dominent le squat, la presse et la montée d'escalier.", conseil: "Genoux dans l'axe des pieds, amplitude complète si les genoux et les hanches le permettent.", exos: ["Squat", "Presse", "Extension de jambes", "Fente bulgare"] },
  ham: { nom: "Ischio-jambiers", fonc: "Fléchissent le genou et étendent la hanche (biceps fémoral, semi-tendineux, semi-membraneux). Ils protègent le genou et freinent la course.", conseil: "Fais les deux : un exercice flexion de genou (leg curl) et un exercice charnière de hanche (roumain).", exos: ["Leg curl", "Soulevé de terre roumain", "Pont fessier", "Good morning (léger)"] },
  calf: { nom: "Mollets (gastrocnémien et soléaire)", fonc: "Étendent la cheville (se hisser sur la pointe des pieds) : propulsion de la marche, de la course, du saut. Le soléaire travaille surtout genou fléchi.", conseil: "Amplitude complète : étirement en bas, pause en haut. Debout puis assis pour les deux muscles.", exos: ["Mollets debout", "Mollets assis", "Corde à sauter"] },
};
let anatApi = null, anatSel = null, anatErr = "", anatSpin = true;
function anatStatus() { const st = muscleStats(), now = Date.now(), r = {}; for (const k in MUSCLES) r[k] = st[k].last && now - st[k].last < RECOVERY_MS ? "y" : "g"; return r; }
function anatInfo() {
  const k = anatSel; if (!k) return `<div class="card"><div class="mut">Touche un muscle sur le corps (ou dans la liste) pour voir son rôle et les exercices associés. Fais glisser pour tourner à 360°, pince pour zoomer.</div></div>`;
  const a = ANAT[k], st = muscleStats()[k], mine = [];
  for (const d of DAYS) for (const e of plan[d] || []) { const [p, sc] = musclesOf(e.name); if (p.includes(k)) mine.push([d, e.name, "principal"]); else if (sc.includes(k)) mine.push([d, e.name, "secondaire"]); }
  const last = st.last ? new Date(st.last).toLocaleDateString("fr-FR", { weekday: "long", day: "numeric", month: "long" }) : null;
  return `<div class="card"><h2>${esc(a.nom)}</h2><div>${esc(a.fonc)}</div>
    <div class="mut" style="margin-top:8px"><b>Conseil :</b> ${esc(a.conseil)}</div>
    <div class="chips" style="justify-content:flex-start;margin-top:10px"><span class="chip">Cette semaine : ${r1(st.sets)}/${WEEK_TARGET} séries</span><span class="chip">${last ? "Dernier travail : " + esc(last) : "Pas encore travaillé"}</span></div></div>
    <div class="card"><h2>Dans ton programme</h2>${mine.length ? mine.map(([d, n, r]) => `<div class="row" style="margin-top:6px"><span class="grow">${esc(n)}<div class="mut">${esc(d)}</div></span><span class="mut">${r}</span></div>`).join("") : '<div class="mut">Aucun exercice de ton programme ne cible ce muscle pour l\'instant.</div>'}</div>
    <div class="card"><h2>Exercices pour ce muscle</h2><div class="chips" style="justify-content:flex-start">${a.exos.map((x) => `<span class="chip">${esc(x)}</span>`).join("")}</div>
    <div class="mut" style="margin-top:8px">Contenu éducatif, pas un avis médical. En cas de douleur, arrête et demande l'avis d'un professionnel.</div></div>`;
}
function anatBelow() { return `<div class="chips anat-chips" style="justify-content:flex-start;margin:10px 0">${Object.keys(MUSCLES).map((k) => `<button class="chip ${anatSel === k ? "live" : ""}" data-anat="${k}">${MUSCLES[k]}</button>`).join("")}</div>${anatInfo()}`; }
function anatPage() {
  return `<div class="card anat-card"><h2>Encyclopédie anatomique 3D</h2><div id="anatHost" class="anat-host"><div class="mut" style="padding:20px">Chargement du modèle 3D…</div></div>
    <div class="row" style="margin-top:8px"><button class="small" data-anat-spin>${anatSpin ? "⏸ Pause" : "⟲ Rotation auto"}</button><button class="small" data-anat-face="0">Face</button><button class="small" data-anat-face="1">Dos</button></div><div class="mut" style="margin-top:6px">Gris : au repos · jaune : sollicité depuis moins de 48 h · violet : sélectionné.</div></div><div id="anatBelow">${anatBelow()}</div>`;
}
function anatRefresh() { const b = $("#anatBelow"); if (b) b.innerHTML = anatBelow(); if (anatApi) anatApi.set(anatSel, anatStatus()); }
async function mountAnat() {
  const host = $("#anatHost"); if (!host) return;
  try {
    if (!anatApi) { const mod = await import("./anatomy.js"); anatApi = mod.createAnatomy({ onPick: (k) => { anatSel = k; anatRefresh(); anatApi.focus(k); } }); }
    if ($("#anatHost") !== host) return;
    host.innerHTML = ""; host.appendChild(anatApi.el); anatApi.setColors(getComputedStyle(document.documentElement).getPropertyValue("--acc").trim() || "#a78bfa"); anatApi.spin(anatSpin && !anatSel); anatApi.set(anatSel, anatStatus()); anatApi.start();
  } catch (e) { host.innerHTML = '<div class="mut" style="padding:20px">Le modèle 3D n\'est pas disponible sur cet appareil (WebGL manquant). La liste des muscles reste utilisable ci-dessous.</div>'; }
}
function paintMuscles() {
  const box = $("#mm"); if (box) box.innerHTML = musclesCard();
  if (active) active.exos.forEach((e, i) => { const el = $(`#ml${i}`); if (el) el.classList.toggle("ok", e.rows.every((r) => r.done)); });
}

// ---------- Séance ----------
let timer = null, elapsed = 0, active = null, restLeft = 0, restTimer = null;
function startSession(day) {
  const exos = plan[day]; if (!exos.length) return;
  active = { day, exos: exos.map((e) => ({ ...e, rows: prefillRows(e) })) };
  startTs = Date.now(); elapsed = 0; clearInterval(timer);
  timer = setInterval(() => { elapsed = Math.floor((Date.now() - startTs) / 1000); paintTimer(); }, 1000);
  sfx("start"); if (beatOn) startBeat(120); render("session"); lockScreen(); speak(`Séance ${DAYTITLE[day] || day}. ${exos.length} exercices. On commence par ${exos[0].name}, ${exos[0].sets} séries de ${exos[0].reps}.`);
}
// ---------- Sons et animations premium (sons générés sur l'appareil : aucun fichier, aucun droit) ----------
let sfxOn = store.get("sfx", true), fxOn = store.get("fx", true) && !matchMedia("(prefers-reduced-motion: reduce)").matches;
function tn(f, t, dur, vol = 0.1, type = "sine", f2) {
  const o = ctx.createOscillator(), g = ctx.createGain(), lp = ctx.createBiquadFilter(), t0 = ctx.currentTime + t;
  o.type = type; o.frequency.setValueAtTime(f, t0); if (f2) o.frequency.exponentialRampToValueAtTime(f2, t0 + dur);
  g.gain.setValueAtTime(0.0001, t0); g.gain.exponentialRampToValueAtTime(vol, t0 + 0.012); g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
  lp.type = "lowpass"; lp.frequency.value = 5200; o.connect(g).connect(lp).connect(ctx.destination); o.start(t0); o.stop(t0 + dur + 0.03);
}
const SFX = {
  tap: () => tn(1200, 0, 0.05, 0.035, "triangle", 800),
  tab: () => { tn(540, 0, 0.07, 0.06); tn(810, 0.05, 0.09, 0.05); },
  set: () => { tn(659, 0, 0.14, 0.1, "triangle"); tn(988, 0.08, 0.24, 0.1, "triangle"); tn(1319, 0.08, 0.3, 0.035); },
  start: () => [392, 523, 659].forEach((f, i) => tn(f, i * 0.09, 0.28, 0.09, "triangle")),
  rest: () => [880, 880, 1319].forEach((f, i) => tn(f, i * 0.2, 0.22, 0.14)),
  pr: () => [523, 659, 784, 1047, 1319].forEach((f, i) => { tn(f, i * 0.09, 0.4, 0.09, "triangle"); tn(f * 2, i * 0.09, 0.3, 0.025); }),
  finish: () => { [392, 494, 587, 784].forEach((f, i) => tn(f, i * 0.12, 0.5, 0.1, "triangle")); tn(196, 0, 0.9, 0.08); tn(1568, 0.5, 0.6, 0.04); },
  on: () => { tn(520, 0, 0.08, 0.07); tn(780, 0.07, 0.12, 0.07); }, off: () => { tn(780, 0, 0.08, 0.07); tn(520, 0.07, 0.12, 0.07); },
};
function sfx(n) { if (!sfxOn || !SFX[n]) return; try { ctx = ctx || new (window.AudioContext || window.webkitAudioContext)(); ctx.resume(); SFX[n](); } catch {} }
function confetti(n = 70) {
  if (!fxOn) return; const c = document.createElement("canvas"), W = (c.width = innerWidth), H = (c.height = innerHeight), g = c.getContext("2d"); c.className = "confetti"; document.body.appendChild(c);
  const cols = ["#8b6cf6", "#4f8cf0", "#3fc28a", "#ec5fa0", "#f2a23c", "#38c3d6", "#ffffff"], ps = Array.from({ length: n }, () => ({ x: W / 2, y: H * 0.45, vx: (Math.random() - 0.5) * 11, vy: -Math.random() * 12 - 4, s: 4 + Math.random() * 6, r: Math.random() * 6, vr: (Math.random() - 0.5) * 0.4, c: cols[(Math.random() * cols.length) | 0] }));
  const t0 = performance.now(); (function f(t) { const k = t - t0; g.clearRect(0, 0, W, H); for (const p of ps) { p.vy += 0.32; p.x += p.vx; p.y += p.vy; p.r += p.vr; g.save(); g.globalAlpha = Math.max(0, 1 - k / 1900); g.translate(p.x, p.y); g.rotate(p.r); g.fillStyle = p.c; g.fillRect(-p.s / 2, -p.s / 4, p.s, p.s / 2); g.restore(); } if (k < 1900) requestAnimationFrame(f); else c.remove(); })(t0);
}
function countUp() { // les chiffres clés montent jusqu'à leur valeur à l'ouverture d'une page
  if (!fxOn) return;
  document.querySelectorAll("#view.enter .tv, #view.enter .kpi b").forEach((el) => {
    const n = el.firstChild; if (!n || n.nodeType !== 3) return; const m = n.nodeValue.match(/^\s*(\d+(?:[.,]\d+)?)/); if (!m) return;
    const end = parseFloat(m[1].replace(",", ".")), dec = (m[1].split(/[.,]/)[1] || "").length, orig = n.nodeValue, rest = orig.slice(m[0].length), t0 = performance.now();
    if (!(end > 0)) return; (function f(t) { const p = Math.min(1, (t - t0) / 650), v = end * (1 - Math.pow(1 - p, 3)); n.nodeValue = (dec ? v.toFixed(dec).replace(".", ",") : String(Math.round(v))) + rest; if (p < 1) requestAnimationFrame(f); else n.nodeValue = orig; })(t0);
  });
}
function fxCard() {
  return `<div class="card"><h2>Sons et animations</h2><div class="mut">Petits bruitages (validation d'une série, fin de repos, record, fin de séance) et animations. Les sons sont générés sur le téléphone ; ils suivent le volume de l'iPhone et le mode silencieux.</div>
    <div class="row" style="margin-top:8px"><button data-sfx class="${sfxOn ? "pri" : ""}">${sfxOn ? "Sons activés" : "Sons coupés"}</button><button data-fx class="${fxOn ? "pri" : ""}">${fxOn ? "Animations activées" : "Animations coupées"}</button><button data-sfx-test>Tester</button></div></div>`;
}
function setDone(i, j, on, vals) { // valide (ou annule) une série : au toucher ou à la voix
  const ex = active.exos[i], r = ex.rows[j], kgI = $(`[data-kg="${i}:${j}"]`), rpI = $(`[data-rp="${i}:${j}"]`);
  r.kg = vals && vals.kg != null ? String(vals.kg) : kgI ? kgI.value : r.kg; r.reps = vals && vals.reps != null ? String(vals.reps) : rpI ? rpI.value : r.reps; // lit la saisie avant de valider
  if (kgI) kgI.value = r.kg; if (rpI) rpI.value = r.reps; r.done = on;
  const btn = $(`[data-set="${i}:${j}"]`); if (btn) { btn.closest(".setrow")?.classList.toggle("done", on); btn.classList.toggle("pri", on); btn.textContent = on ? "✓" : "OK"; }
  if (on && r.kg) ex.rows.slice(j + 1).forEach((n, k) => { if (!n.done && !n.kg) { n.kg = r.kg; const inp = $(`[data-kg="${i}:${j + 1 + k}"]`); if (inp) inp.value = r.kg; } }); // même charge proposée aux séries suivantes
  paintProgress(); paintMuscles(); if (on) sfx("set");
  const all = active.exos.every((x) => x.rows.every((y) => y.done)), exDone = ex.rows.every((y) => y.done);
  if (on && !all) startRest(ex.restSec, exDone ? `${ex.name} terminé.` : ""); else if (all) { endRest(); speak("Toutes les séries sont faites. Termine la séance quand tu veux."); }
}
function paintProgress() {
  if (!active) return; const tot = active.exos.reduce((t, e) => t + e.sets, 0), d = active.exos.reduce((t, e) => t + e.rows.filter((r) => r.done).length, 0);
  const rg = $("#ringS"); if (rg) { rg.style.setProperty("--p", tot ? (d / tot) * 100 : 0); $("#progTxt").textContent = `${d}/${tot}`; }
}
function paintTimer() {
  const el = $("#clock"); if (!el) return;
  el.textContent = `${String(Math.floor(elapsed / 60)).padStart(2, "0")}:${String(elapsed % 60).padStart(2, "0")}`;
  const kc = burn(elapsed / 60), goal = Math.max(1, burn(estMin(active.day))); $("#kcal").textContent = kc; $("#ringK")?.style.setProperty("--p", Math.min(100, (kc / goal) * 100));
}
const fmt = (s) => `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
let restEnd = 0, restTotal = 0, startTs = 0, wake = null;
function beep() {
  if (sfxOn) { sfx("rest"); return; }
  try {
    ctx = ctx || new (window.AudioContext || window.webkitAudioContext)(); ctx.resume();
    [0, 0.22, 0.44].forEach((t, k) => {
      const o = ctx.createOscillator(), g = ctx.createGain(), t0 = ctx.currentTime + t;
      o.frequency.value = k === 2 ? 1175 : 880; g.gain.setValueAtTime(0.35, t0); g.gain.exponentialRampToValueAtTime(0.001, t0 + 0.18);
      o.connect(g).connect(ctx.destination); o.start(t0); o.stop(t0 + 0.2);
    });
  } catch {}
}
function restRemote(sec) { if (!pushOn || !syncMeta.code) return; syncApi("/api/push/rest", { method: "POST", body: JSON.stringify(sec ? { sec } : { cancel: true }) }).catch(() => {}); }
function endRest() { restRemote(0); clearInterval(restTimer); restLeft = 0; const bar = $("#restbar"); if (bar) bar.hidden = true; const c = $("#rest"); if (c) c.textContent = "—"; const rr = $("#ringR"); if (rr) { rr.classList.remove("live"); rr.style.setProperty("--p", 0); } }
// Repos automatique : lancé à chaque série cochée, calé sur l'horloge (reste juste si l'écran se verrouille un instant).
function startRest(sec, prefix = "") {
  clearInterval(restTimer); restTotal = sec; restEnd = Date.now() + sec * 1000; speak(`${prefix} Repos ${restSpoken(sec)}.`.trim()); restRemote(sec);
  const bar = $("#restbar"); if (bar) { bar.hidden = false; bar.classList.remove("done"); $("#rbLabel").textContent = "REPOS"; }
  const tick = () => {
    restLeft = Math.max(0, Math.ceil((restEnd - Date.now()) / 1000));
    const t = $("#rbTime"), b = $("#rbBar"), c = $("#rest");
    if (t) t.textContent = fmt(restLeft);
    if (b) b.style.width = (restTotal ? (restLeft / restTotal) * 100 : 0) + "%";
    if (c) c.textContent = restLeft > 0 ? fmt(restLeft) : "OK";
    const rr = $("#ringR"); if (rr) { rr.classList.toggle("live", restLeft > 0); rr.style.setProperty("--p", restTotal ? (restLeft / restTotal) * 100 : 0); }
    if (restLeft <= 0) {
      clearInterval(restTimer); restRemote(0); beep(); try { navigator.vibrate?.([300, 120, 300]); } catch {} setTimeout(() => speak("Repos terminé. " + nextSetText()), 700);
      const bb = $("#restbar"); if (bb) { bb.classList.add("done"); $("#rbLabel").textContent = "C'EST REPARTI"; setTimeout(() => { if (restLeft <= 0) bb.hidden = true; }, 3500); }
    }
  };
  tick(); restTimer = setInterval(tick, 250);
}
async function lockScreen() { if (prefs.awake === false) return; try { wake = await navigator.wakeLock?.request("screen"); } catch {} }
function unlockScreen() { try { wake?.release(); } catch {} wake = null; }
document.addEventListener("visibilitychange", () => { if (document.visibilityState === "visible" && active) lockScreen(); });
let lastSession = null, sumBusy = false, sumTip = "", sumMsg = "";
function finishSession() {
  clearInterval(timer); endRest(); unlockScreen(); stopBeat(); audio.pause(); $("#player").hidden = true;
  const min = Math.max(1, Math.round(elapsed / 60));
  const exos = active.exos.map((e) => {
    const sets = e.rows.filter((r) => r.done).map((r) => ({ kg: num(r.kg), reps: num(r.reps) }));
    const st = exoStats(sets), prev = records(e.name), top = Math.max(0, ...sets.map((x) => x.kg));
    return { name: e.name, target: `${e.sets}×${e.reps}`, planned: e.sets, plannedReps: parseInt(e.reps) || null, setsDone: sets.length, sets, diff: e.diff || "", restSec: e.restSec,
      pr: prev.n && sets.length ? { kg: top > prev.kg, e1rm: st.e1rm > prev.e1rm } : null }; // records battus par rapport à l'historique
  });
  const s = { date: dayKey(), ts: Date.now(), day: active.day, min, kcal: burn(min), exos, volume: exos.reduce((t, e) => t + exoStats(e.sets).volume, 0) };
  active.exos.forEach((e) => plan[active.day].forEach((x) => { if (x.name === e.name) delete x.nextKg; })); // la charge conseillée a servi
  log.sessions.push(s); save(); lastSession = s; sumTip = ""; sumMsg = ""; active = null; render("summary"); { const anyPR = exos.some((x) => x.pr && (x.pr.kg || x.pr.e1rm)); sfx(anyPR ? "pr" : "finish"); confetti(anyPR ? 120 : 60); } speak(`Séance terminée. Volume total : ${s.volume} kilos.${exos.some((x) => x.pr && (x.pr.kg || x.pr.e1rm)) ? " Nouveau record !" : ""} Bravo.`);
}

// ---------- Vues ----------
let openDay = DAYS[todayIdx()], aiBusy = false, aiMsg = "", chat = [], tipBusy = false, tipMsg = "", sleepOpen = false, chatBusy = false;
const ico = (p) => `<svg viewBox="0 0 24 24">${p}</svg>`;
const fmtH = (h) => { const m = Math.round(h * 60); return `${Math.floor(m / 60)}h${String(m % 60).padStart(2, "0")}`; };
const ci = () => checkin[dayKey()] || {};
function doneToday() { return log.sessions.some((s) => s.date === dayKey()); }
function nextSession() {
  const t = todayIdx();
  for (let k = doneToday() ? 1 : 0; k < 7; k++) { const d = DAYS[(t + k) % 7]; if (plan[d].length) return { day: d, when: k === 0 ? "Aujourd'hui" : k === 1 ? "Demain" : d }; }
  return null;
}
function sleepReport() {
  const days = Object.keys(checkin).sort().slice(-7).map((d) => ({ d, ...checkin[d] })).filter((x) => x.sleep);
  if (!days.length) return null;
  const cur = Number(ci().sleep) || days.at(-1).sleep, avg = days.reduce((t, x) => t + x.sleep, 0) / days.length;
  const [label, cls] = cur < 6 ? ["Insuffisant", "bad"] : cur < 7 ? ["Un peu court", "mid"] : cur <= 9 ? ["Bien dormi", "ok"] : ["Très long", "mid"];
  const tips = [];
  if (cur < 7) tips.push(`Il te manque environ ${fmtH(7.5 - cur)} par rapport à 7h30 : couche-toi ~${Math.min(90, Math.ceil(((7.5 - cur) * 60) / 15) * 15)} min plus tôt ce soir, sans changer l'heure du réveil.`);
  if (days.length >= 3 && avg < 7) tips.push(`Moyenne sur ${days.length} nuits : ${fmtH(avg)}. Le manque s'accumule : vise au moins 7 h chaque nuit, week-end compris.`);
  const beds = days.filter((x) => x.bed).map((x) => (Number(x.bed.slice(0, 2)) * 60 + Number(x.bed.slice(3)) - 1080 + 1440) % 1440);
  if (beds.length >= 3) { const m = beds.reduce((t, x) => t + x, 0) / beds.length, sd = Math.sqrt(beds.reduce((t, x) => t + (x - m) ** 2, 0) / beds.length); if (sd > 45) tips.push(`Tes heures de coucher varient d'environ ± ${Math.round(sd)} min. Un horaire régulier (± 30 min) améliore la qualité du sommeil.`); }
  if (cur < 6 && plan[DAYS[todayIdx()]].length) tips.push("Séance prévue après une nuit courte : garde-la, mais retire une série sur les gros exercices et ne pousse pas jusqu'à l'épuisement.");
  if (cur < 7) tips.push("Ce soir : pas d'écran ni de caféine dans les heures qui précèdent le coucher.");
  if (cur > 9) tips.push("Nuit très longue : si c'est fréquent malgré la fatigue, ça peut signaler un manque de récupération ; en cas de doute, parles-en à un médecin.");
  if (!tips.length) tips.push("Durée dans la bonne fourchette (7 à 9 h). Garde ces horaires réguliers.");
  return { cur, avg, n: days.length, label, cls, tips: tips.slice(0, 3), days };
}
const DUMB = '<path d="M6.5 6.5v11M17.5 6.5v11M3 9v6M21 9v6M6.5 12h11"/>';
function thumbOf(e, cls = "thumb") { // miniature tirée de la vidéo de démo
  const v = e.video;
  return v && v.type === "asset" && /\.mp4$/.test(v.url) ? `<img class="${cls}" src="${esc(v.url.replace(/\.mp4$/, ".jpg"))}" alt="" loading="lazy">` : `<span class="${cls} ph">${ico(DUMB)}</span>`;
}
const THEMES = { violet: ["Violet", "linear-gradient(135deg,#a78bfa,#7c3aed)", "#0a0713"], lime: ["Vert néon", "linear-gradient(135deg,#d6ff4a,#a3e600)", "#07090a"], jaune: ["Jaune", "linear-gradient(135deg,#ffe24d,#ffd600)", "#1b2227"] };
function applyTheme(t) { if (!THEMES[t]) t = "violet"; document.documentElement.dataset.theme = t; const m = document.querySelector('meta[name="theme-color"]'); if (m) m.content = THEMES[t][2]; }
function themeCard() { const t = store.get("theme", "violet"); return `<div class="card"><h2>Apparence</h2><div class="themes">${Object.entries(THEMES).map(([k, v]) => `<button data-theme-set="${k}" class="${t === k ? "on" : ""}"><i style="background:${v[1]}"></i>${v[0]}</button>`).join("")}</div></div>`; }
function weekChart() { // calories brûlées par jour, courbe douce comme sur la maquette
  const ws = weekStart(), vals = DAYS.map((d, i) => log.sessions.filter((s) => s.date === addDays(ws, i)).reduce((t, s) => t + s.kcal, 0));
  const W = 320, H = 150, L = 10, R = 10, T = 30, B = 26, max = Math.max(100, ...vals) * 1.15, X = (i) => L + (i * (W - L - R)) / 6, Y = (v) => T + (1 - v / max) * (H - T - B);
  const pts = vals.map((v, i) => [Math.round(X(i) * 10) / 10, Math.round(Y(v) * 10) / 10]), line = smoothPath(pts), top = vals.indexOf(Math.max(...vals)), mx = vals[top];
  const grid = [0, 1, 2].map((k) => `<line class="gl" x1="${L}" x2="${W - R}" y1="${T + (k * (H - T - B)) / 2}" y2="${T + (k * (H - T - B)) / 2}"/>`).join("");
  const bx = Math.min(W - 40, Math.max(40, pts[top][0])), bub = mx > 0 ? `<rect class="bub" x="${bx - 30}" y="${pts[top][1] - 30}" width="60" height="20" rx="10"/><text class="bt" x="${bx}" y="${pts[top][1] - 16}" text-anchor="middle">${mx} kcal</text>` : "";
  return `<svg viewBox="0 0 ${W} ${H}" class="wk" role="img" aria-label="Calories brûlées cette semaine"><defs><linearGradient id="wkg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" style="stop-color:var(--acc);stop-opacity:.4"/><stop offset="1" style="stop-color:var(--acc);stop-opacity:0"/></linearGradient></defs>${grid}
    <path class="area" d="${line} L${pts[6][0]},${H - B} L${pts[0][0]},${H - B} Z"/><path class="ln" d="${line}" pathLength="1"/>${pts.map((q, i) => `<circle class="pt${i === top && mx > 0 ? " top" : ""}" cx="${q[0]}" cy="${q[1]}" r="${i === top && mx > 0 ? 5 : 3.5}"/>`).join("")}${bub}
    ${"LMMJVSD".split("").map((l, i) => `<text class="wl" x="${pts[i][0]}" y="${H - 6}" text-anchor="middle">${l}</text>`).join("")}</svg>`;
}
let statsPeriod = 12;
const weekStarts = (n) => Array.from({ length: n }, (_, i) => addDays(weekStart(), -7 * (n - 1 - i)));
function barsSVG(vals, labels, unit) {
  const W = 320, H = 140, L = 6, R = 6, T = 22, B = 22, max = Math.max(1, ...vals), n = vals.length, slot = (W - L - R) / n, bw = Math.max(5, slot - 6);
  const X = (i) => L + slot * i + (slot - bw) / 2, Y = (v) => T + (1 - v / max) * (H - T - B);
  return `<svg viewBox="0 0 ${W} ${H}" class="bars" role="img"><line class="gl" x1="${L}" x2="${W - R}" y1="${T}" y2="${T}"/><line class="gl" x1="${L}" x2="${W - R}" y1="${H - B}" y2="${H - B}"/>
    ${vals.map((v, i) => `<rect class="bx${i === n - 1 ? " cur" : ""}" x="${X(i)}" y="${Y(v)}" width="${bw}" height="${Math.max(2, H - B - Y(v))}" rx="4"><title>${labels[i]} : ${v} ${unit}</title></rect>`).join("")}
    ${labels.map((l, i) => (n <= 8 || (n - 1 - i) % 2 === 0 ? `<text x="${X(i) + bw / 2}" y="${H - 6}" text-anchor="middle">${l}</text>` : "")).join("")}<text x="${W - R}" y="12" text-anchor="end">max ${max} ${unit}</text></svg>`;
}
function statsPage() {
  const first = log.sessions[0]?.date, spanW = first ? Math.ceil((new Date(dayKey() + "T12:00:00") - new Date(first + "T12:00:00")) / (7 * 864e5)) + 1 : 4;
  const nW = statsPeriod || Math.min(26, Math.max(4, spanW)), starts = weekStarts(nW), from = starts[0], ss = log.sessions.filter((s) => s.date >= from);
  const sel = `<div class="seg scroll" style="margin:0 0 12px">${[[4, "4 semaines"], [12, "12 semaines"], [0, "Tout"]].map(([v, l]) => `<button data-sp="${v}" class="${statsPeriod === v ? "on" : ""}">${l}</button>`).join("")}</div>`;
  if (!ss.length) return sel + '<div class="card"><h2>Statistiques détaillées</h2><div class="mut">Aucune séance sur cette période. Dès que tu en enregistres, tu retrouves ici tes volumes, ta régularité, tes records et tes exercices.</div></div>';
  const tot = (f) => ss.reduce((t, s) => t + f(s), 0), setsOf = (s) => (s.exos || []).reduce((t, e) => t + (e.sets?.length ?? e.setsDone ?? 0), 0), repsOf = (s) => (s.exos || []).reduce((t, e) => t + (e.sets || []).reduce((u, x) => u + num(x.reps), 0), 0);
  const n = ss.length, planned = DAYS.filter((d) => plan[d].length).length, nf = (x) => new Intl.NumberFormat("fr-FR").format(Math.round(x));
  const kpis = [["Séances", n], ["Durée totale", fmtH(tot((s) => s.min) / 60)], ["Volume soulevé", nf(tot((s) => s.volume || 0)) + " kg"], ["Séries", nf(tot(setsOf))], ["Répétitions", nf(tot(repsOf))], ["Calories brûlées", nf(tot((s) => s.kcal)) + " kcal"], ["Séances / semaine", r1(n / nW)], ["Assiduité", planned ? Math.round((n / (planned * nW)) * 100) + " %" : "—"]];
  const inWeek = (ws, s) => s.date >= ws && s.date < addDays(ws, 7), dm = (d) => d.slice(8, 10) + "/" + d.slice(5, 7);
  const volW = starts.map((ws) => Math.round(ss.filter((s) => inWeek(ws, s)).reduce((t, s) => t + (s.volume || 0), 0))), cntW = starts.map((ws) => ss.filter((s) => inWeek(ws, s)).length), lab = starts.map(dm);
  // régularité : une colonne par semaine, lundi en haut
  const hs = starts.slice(-12), avgVol = tot((s) => s.volume || 0) / n || 1;
  const cells = hs.flatMap((ws) => Array.from({ length: 7 }, (_, i) => { const d = addDays(ws, i), day = ss.filter((s) => s.date === d); if (!day.length) return `<i title="${d}"></i>`; const v = day.reduce((t, s) => t + (s.volume || 0), 0); return `<i class="${v < avgVol * 0.7 ? "h1" : v > avgVol * 1.3 ? "h3" : "h2"}" title="${d} · ${Math.round(v)} kg"></i>`; })).join("");
  // muscles
  const ms = Object.fromEntries(Object.keys(MUSCLES).map((k) => [k, 0]));
  for (const s of ss) for (const e of s.exos || []) { const c = e.sets?.length ?? e.setsDone ?? 0, [p, q] = musclesOf(e.name); p.forEach((m) => (ms[m] += c)); q.forEach((m) => (ms[m] += c * 0.5)); }
  const mmax = Math.max(1, ...Object.values(ms));
  // exercices
  const ex = {};
  for (const s of ss) for (const e of s.exos || []) if (e.sets?.length) { const st = exoStats(e.sets), top = Math.max(...e.sets.map((x) => num(x.kg))), o = (ex[e.name] ||= { n: 0, kg: 0, vol: 0, first: top, last: top }); o.n++; o.kg = Math.max(o.kg, top); o.vol += st.volume; o.last = top; }
  const exRows = Object.entries(ex).sort((x, y) => y[1].n - x[1].n || x[0].localeCompare(y[0]));
  // records sur tout l'historique
  const rec = {};
  for (const s of log.sessions) for (const e of s.exos || []) for (const x of e.sets || []) { const e1 = epley(num(x.kg), num(x.reps)); if (e1 > (rec[e.name]?.e1 ?? 0)) rec[e.name] = { e1, kg: num(x.kg), reps: num(x.reps), date: s.date }; }
  const recRows = Object.entries(rec).sort((x, y) => y[1].e1 - x[1].e1).slice(0, 8);
  // difficulté ressentie
  const df = { Facile: 0, Correct: 0, Dur: 0, Limite: 0 }; for (const s of ss) for (const e of s.exos || []) if (df[e.diff] !== undefined) df[e.diff]++;
  const dmax = Math.max(1, ...Object.values(df));
  // corps et récupération
  const wpts = Object.keys(checkin).sort().filter((d) => checkin[d].weight).slice(-10), sl = Object.keys(checkin).filter((d) => d >= from && checkin[d].sleep).map((d) => checkin[d].sleep), st2 = Object.keys(checkin).filter((d) => d >= from && checkin[d].steps).map((d) => checkin[d].steps);
  const mealDays = {}; for (const m of log.meals) if (m.date >= from) mealDays[m.date] = (mealDays[m.date] || 0) + m.kcal; const md = Object.values(mealDays), avg = (a2) => (a2.length ? a2.reduce((t, x) => t + x, 0) / a2.length : null);
  return sel + `<div class="kpis">${kpis.map(([l, v]) => `<div class="kpi"><span>${l}</span><b>${v}</b></div>`).join("")}</div>
    <div class="card"><h2>Volume par semaine</h2>${barsSVG(volW, lab, "kg")}</div>
    <div class="card"><h2>Séances par semaine</h2>${barsSVG(cntW, lab, "séances")}</div>
    <div class="card"><h2>Régularité</h2><div class="heat" style="--cols:${hs.length}">${cells}</div><div class="mut" style="margin-top:8px">Une colonne par semaine (lundi en haut). Plus la case est vive, plus la séance était chargée.</div></div>
    <div class="card"><h2>Muscles travaillés</h2>${Object.keys(MUSCLES).sort((x, y) => ms[y] - ms[x]).map((k) => `<div class="mrow"><span>${MUSCLES[k]}</span><div class="bar"><i style="width:${(ms[k] / mmax) * 100}%"></i></div><b>${r1(ms[k])}</b></div>`).join("")}<div class="mut" style="margin-top:8px">Séries cumulées sur la période (un exercice secondaire compte pour une demi-série).</div></div>
    <div class="card"><h2>Exercices</h2>${exRows.map(([name, o]) => { const dk = o.first > 0 && o.last > 0 ? Math.round((o.last - o.first) * 10) / 10 : null; return `<button class="exrow" data-stat-ex="${esc(name)}"><span class="grow">${esc(name)}</span><span class="mut">${o.n}×</span><span>${o.kg ? "max " + fmtKg(o.kg) + " kg" : "poids du corps"}</span>${dk !== null && dk !== 0 ? `<b class="delta ${dk > 0 ? "up" : "down"}">${dk > 0 ? "+" : ""}${fmtKg(dk)}</b>` : ""}</button>`; }).join("")}<div class="mut" style="margin-top:8px">Touche un exercice pour voir sa courbe de progression.</div></div>
    <div class="card"><h2>Records personnels</h2>${recRows.length ? recRows.map(([name, o]) => `<div class="prog-row"><span class="grow">${esc(name)}</span><span>${o.kg ? fmtKg(o.kg) + " kg × " + o.reps : o.reps + " rép."}</span><span class="mut">${new Date(o.date + "T12:00:00").toLocaleDateString("fr-FR", { day: "numeric", month: "short" })}</span></div>`).join("") : '<div class="mut">Pas encore de record.</div>'}</div>
    <div class="card"><h2>Difficulté ressentie</h2>${Object.entries(df).map(([k, v]) => `<div class="mrow"><span>${k}</span><div class="bar"><i style="width:${(v / dmax) * 100}%"></i></div><b>${v}</b></div>`).join("")}</div>
    <div class="card"><h2>Corps et récupération</h2><div class="chips" style="margin-bottom:10px">${avg(sl) ? `<span class="chip">Sommeil moyen ${fmtH(avg(sl))}</span>` : ""}${avg(st2) ? `<span class="chip">${nf(avg(st2))} pas / jour</span>` : ""}${avg(md) ? `<span class="chip">${nf(avg(md))} kcal mangées / jour</span>` : ""}<span class="chip">Cible ${target(profile)} kcal</span></div>
      ${wpts.length >= 2 ? `<h2 style="margin-top:6px">Poids du corps</h2>${chartSVG(wpts.map((d) => checkin[d].weight), wpts)}` : '<div class="mut">Le poids s\'affiche ici dès que deux mesures sont enregistrées (Apple Santé ou Profil).</div>'}</div>`;
}
function sleepCard() {
  const r = sleepReport(), dl = "DLMMJVS";
  const head = `<div class="dash-top"><h2>Sommeil</h2><button data-go-sleep>Noter ma nuit</button></div>`;
  if (!r) return `<div class="card">${head}<div class="mut">Note ta durée de sommeil (bouton ci-dessus ou tuile « Dernière nuit » de l'accueil) : l'analyse et les conseils apparaîtront ici.</div></div>`;
  return `<div class="card">${head}<div class="dash-top" style="margin-top:8px"><span class="mut">Sur ${r.n} nuit${r.n > 1 ? "s" : ""} · moyenne ${fmtH(r.avg)}</span><span class="pill ${r.cls === "ok" ? "go" : r.cls === "bad" ? "bad" : "rest"}">${r.label}</span></div>
    <div class="bars7">${r.days.map((x) => `<div title="${fmtH(x.sleep)}"><i style="height:${Math.min(100, (x.sleep / 10) * 100)}%" class="${x.sleep < 6 ? "lo" : x.sleep < 7 ? "mid" : ""}"></i><span>${dl[new Date(x.d + "T12:00:00").getDay()]}</span></div>`).join("")}</div>
    <ul class="tips">${r.tips.map((t) => `<li>${esc(t)}</li>`).join("")}</ul></div>`;
}
function localTip() {
  const c = ci(), t = DAYS[todayIdx()], sleep = Number(c.sleep) || 0;
  if (doneToday()) return "Séance faite. Mange des protéines, hydrate-toi et dors bien : la progression se joue pendant la récupération.";
  if (!plan[t].length) return "Jour de repos. Marche légère si tu en as envie, repas complets et sommeil régulier : les muscles récupèrent maintenant.";
  if (sleep && sleep < 6) return `Nuit courte (${fmtH(sleep)}). Fais la séance mais échauffe-toi plus longtemps, retire une série sur les gros exercices et respecte tes repos de ${fmt(restFor(t))}.`;
  if (c.mood === "Fatigué") return "Tu te sens fatigué : échauffe-toi bien, commence plus léger et décide après le premier exercice si tu fais le programme complet.";
  if (c.mood === "Bonne énergie" || c.mood === "À bloc") return `Bonne forme : respecte ton programme (${DAYTITLE[t] || t}, 3 × 6) et vise la progression sur les exercices où la dernière série paraît facile.`;
  return `Aujourd'hui : ${DAYTITLE[t] || t}. Garde 3 × 6 et tes repos de ${fmt(restFor(t))}, et note tes charges pour progresser.`;
}
const views = {
  home() {
    const ws = weekStart(), done = log.sessions.filter((s) => s.date >= ws);
    const c = ci(), t = DAYS[todayIdx()], nx = nextSession();
    const planned = DAYS.filter((d) => plan[d].length).length, doneDays = new Set(done.map((s) => s.day)).size, pct = planned ? Math.round((doneDays / planned) * 100) : 0;
    const today = log.sessions.filter((s) => s.date === dayKey()), kcalT = today.reduce((s, x) => s + x.kcal, 0), minT = today.reduce((s, x) => s + x.min, 0);
    const estT = plan[t].length ? estMin(t) : 0, kcalGoal = estT ? burn(estT) : 0, nf = (n) => new Intl.NumberFormat("fr-FR").format(n);
    const status = doneToday() ? ["Séance faite", "ok"] : plan[t].length ? ["Jour d'entraînement", "go"] : ["Jour de repos", "rest"];
    const tipText = tip && tip.date === dayKey() ? tip.text : localTip(), tipAI = tip && tip.date === dayKey();
    return `<div class="card hero">
      <div class="dash-top"><h2>Ta semaine</h2><span class="pill ${status[1]}">${status[0]}</span></div>
      <div class="hero-body">
        <div class="bigring" style="--p:${pct}"><b>${pct}%</b><small>${doneDays} / ${planned} séances</small></div>
        <div class="hero-rows">
          <div class="hrow">${ico('<path d="M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3-1.07-2.14-.22-4.05 2-6 .5 2.5 2 4.9 4 6.5 2 1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.15.43-2.29 1-3a2.5 2.5 0 0 0 2.5 2.5z"/>')}<span>Calories brûlées</span><b>${kcalT}${kcalGoal ? " / " + kcalGoal : ""} kcal</b></div>
          <div class="hrow">${ico('<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>')}<span>Entraînement du jour</span><b>${minT}${estT ? " / " + estT : ""} min</b></div>
          <div class="hrow">${ico('<ellipse cx="8" cy="8" rx="2.6" ry="4"/><ellipse cx="16" cy="15" rx="2.6" ry="4"/>')}<span>Pas</span><b>${c.steps ? nf(c.steps) + " / 10 000" : "—"}</b></div>
        </div>
      </div>
    </div>
    <div class="tiles">
      <div class="tile">${ico('<path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/>')}<span class="tl">Dernière nuit</span>
        <div class="tv"><button class="sleepbtn" data-sleep-open>${c.sleep ? fmtH(c.sleep) : "Saisir"}</button></div>${c.src === "sante" ? '<small class="mut">Apple Santé</small>' : ""}</div>
      <div class="tile">${ico('<rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/>')}<span class="tl">Prochaine séance</span>
        <div class="tv txt">${nx ? esc(DAYTITLE[nx.day] || nx.day) : "—"}</div><small class="mut">${nx ? nx.when + (nx.when !== nx.day ? " · " + nx.day : "") : ""}</small></div>
      <div class="tile">${ico('<path d="M19 14c1.5-1.5 3-3.2 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.8 0-3 .5-4.5 2-1.5-1.5-2.7-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4 3 5.5l7 7z"/>')}<span class="tl">Ressenti</span>
        <div class="tv txt"><select data-mood><option value="">Choisir…</option>${MOODS.map((m) => `<option ${c.mood === m ? "selected" : ""}>${m}</option>`).join("")}</select></div></div>
      <div class="tile">${ico(DUMB)}<span class="tl">Cette semaine</span><div class="tv">${doneDays}<small>/ ${planned}</small></div><small class="mut">${done.reduce((s, x) => s + x.kcal, 0)} kcal · ${done.reduce((s, x) => s + x.min, 0)} min</small></div>
    </div>
      ${sleepOpen ? (() => { const tot = Math.round((c.sleep || 0) * 60);
        return `<div class="sleep-ed"><h2>Dernière nuit</h2>
        <label>J'ai dormi (direct)</label>
        <div class="row"><input data-sh type="number" inputmode="numeric" min="0" max="14" placeholder="0" value="${c.sleep ? Math.floor(tot / 60) : ""}"><span>h</span><input data-sm type="number" inputmode="numeric" min="0" max="59" step="5" placeholder="00" value="${c.sleep ? tot % 60 : ""}"><span>min</span></div>
        <label>ou calcule avec tes heures</label>
        <div class="two"><div><span class="mut">Couché</span><input type="time" data-bed value="${c.bed || ""}"></div><div><span class="mut">Réveil</span><input type="time" data-wake value="${c.wake || ""}"></div></div>
        <div class="mut" style="margin-top:6px">${c.bed && c.wake ? "Calculé : " + fmtH(c.sleep) + " (sans compter le temps pour t'endormir)" : ""}</div>
        <button class="pri" data-sleep-close style="margin-top:10px">OK</button></div>`; })() : ""}

    <div class="card"><div class="dash-top"><h2>Aperçu hebdomadaire</h2><span class="mut">calories brûlées</span></div>${weekChart()}</div>
    <div class="card reco"><div class="ico">${ico('<path d="M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9z"/><path d="M19 15l.7 1.8L21.5 17.5l-1.8.7L19 20l-.7-1.8-1.8-.7 1.8-.7z"/>')}</div>
      <div class="grow"><h2>Conseil du coach${tipAI ? " IA" : ""}</h2><div>${esc(tipText)}</div>
        <div class="row" style="margin-top:12px"><button class="pri small" data-tip-ai ${tipBusy ? "disabled" : ""}>${tipBusy ? "Réflexion…" : tipAI ? "Actualiser" : "Demander au coach IA"}</button><span class="mut">${esc(tipMsg)}</span></div></div></div>
    ${(() => { const pws = addDays(weekStart(), -7); return log.sessions.some((s) => s.date >= pws && s.date < weekStart()) && seenReport !== pws ? '<button class="banner" data-open-bilan><b>Ton bilan de la semaine dernière est prêt</b><span>Voir le bilan et les propositions →</span></button>' : ""; })()}
    ${autoBanner()}
    ${arrivedCard()}${crowdCard()}${nx && nx.when === "Aujourd'hui" && !doneToday() ? `<button class="pri bigbtn" data-start="${nx.day}">Lancer la séance du jour · ${esc(DAYTITLE[nx.day] || nx.day)}</button>` : ""}`;
  },
  week() {
    const ws = weekStart(), done = log.sessions.filter((s) => s.date >= ws);
    return `<h1>Programme</h1><button class="small" data-go="scan" style="margin:-6px 0 12px">📷 Scanner une machine</button>
    <div class="mut" style="margin:-4px 0 12px">Cette semaine : ${done.length} séance${done.length > 1 ? "s" : ""} · ${done.reduce((t, x) => t + x.kcal, 0)} kcal · ${done.reduce((t, x) => t + x.min, 0)} min</div>
    ${DAYS.map((d, i) => {
      const n = plan[d].length, isDone = done.some((s) => s.day === d);
      return `<div class="card day ${i === todayIdx() ? "today" : ""} ${isDone ? "done" : ""}">
        <span class="dtag">${d.slice(0, 3).toUpperCase()}</span>
        <div class="grow"><h2>${d}${n ? `<span class="badge">${n} exo${n > 1 ? "s" : ""}</span>` : REST.includes(d) ? '<span class="badge">repos</span>' : ""}</h2><div class="mut">${n ? plan[d].map((e) => esc(e.name)).join(" · ") : (REST.includes(d) ? "Jour de repos" : "Repos ou à planifier")}</div>${n ? `<div class="thumbs">${plan[d].filter((e) => e.video?.type === "asset").slice(0, 5).map((e) => thumbOf(e, "tmb")).join("")}</div>` : ""}</div>
        <div class="row">${n ? `<button class="pri" data-start="${d}">Lancer</button>` : ""}<button data-day="${d}">Éditer</button></div></div>`;
    }).join("")}
    <h2 style="margin-top:18px">Historique</h2>
    ${log.sessions.slice(-8).reverse().map((s) => `<div class="card"><b>${esc(s.day)}</b> ${s.date} · ${s.min} min · ${s.kcal} kcal
      <div class="mut">${s.exos.map((e) => e.sets?.length ? `${esc(e.name)} ${e.sets.map((x) => fmtKg(x.kg) + "×" + x.reps).join(" ")}` : `${esc(e.name)} ${e.setsDone}/${e.target}`).join(" · ")}</div></div>`).join("") || '<div class="mut">Aucune séance enregistrée.</div>'}`;
  },
  track() {
    const seg = `<div class="seg scroll" style="margin:0 0 12px">${[["bilan", "Bilan"], ["stats", "Stats"], ["prog", "Progression"], ["muscles", "Muscles"], ["anat", "Anatomie 3D"], ["sleep", "Sommeil"]].map(([k, l]) => `<button data-suivi="${k}" class="${suivi === k ? "on" : ""}">${l}</button>`).join("")}</div>`;
    return `<h1>Suivi</h1>${seg}` + (suivi === "muscles" ? `<div class="card"><h2>Muscles</h2>${musclesCard()}</div>` : suivi === "anat" ? anatPage() : suivi === "sleep" ? sleepCard() : suivi === "stats" ? statsPage() : suivi === "bilan" ? bilanPage() : `<div class="card"><h2>Progression</h2>${progressCard()}</div>`);
  },
  day() {
    const exos = plan[openDay], adv = advice[openDay];
    return `<h1>${openDay}</h1><button data-back>← Programme</button>
    <div class="card" style="margin-top:12px">
      ${exos.map((e, i) => `<div class="exo">${thumbOf(e)}<div class="grow"><b>${esc(e.name)}</b>
        <div class="mut">${e.sets ? `${e.sets} × ${esc(e.reps)} · repos ${fmt(e.restSec)}` : "à calculer par l'IA"}${e.note ? " · " + esc(e.note) : ""}</div></div>
        <button data-delex="${i}">✕</button></div>
        <div class="row" style="padding-bottom:6px">${e.video
          ? `<span class="mut grow">🎬 ${esc(e.video.name || e.video.url)}</span><button data-vdel="${i}">Retirer la vidéo</button>`
          : `<label class="filebtn grow">📎 Joindre une vidéo<input type="file" accept="video/*" data-vfile="${i}" hidden></label><input data-vurl="${i}" placeholder="ou colle un lien (YouTube, TikTok…)" class="grow">`}</div>`).join("") || '<div class="mut">Ajoute tes exercices du jour.</div>'}
      <div class="row" style="margin-top:8px"><input id="newEx" class="grow" placeholder="ex : Développé couché"><button class="pri" data-addex>Ajouter</button></div>
    </div>
    <div class="card"><h2>Calcul par l'IA</h2>
      <div class="mut">Séries, répétitions et repos selon ton poids (${profile.weight} kg), ton niveau (${profile.level}) et ton objectif (${profile.goal}).</div>
      ${store.get("photo", null) ? `<label class="row"><input type="checkbox" id="usePhoto" style="width:auto" checked> Inclure ma photo (envoyée à l'IA pour ce calcul, non conservée sur le serveur)</label>` : '<div class="mut">Ajoute une photo dans Profil pour affiner.</div>'}
      <button class="pri" data-ai style="width:100%;margin-top:8px" ${aiBusy || !exos.length ? "disabled" : ""}>${aiBusy ? "Calcul…" : "Calculer séries, répétitions et repos"}</button>
      <div class="mut">${esc(aiMsg)}</div>
      ${adv ? `<div style="margin-top:8px">${adv.bodyNote ? `<div class="mut">Photo : ${esc(adv.bodyNote)}</div>` : ""}<div class="mut">Récupération : ${esc(adv.restDays || "")}</div></div>` : ""}
    </div>`;
  },
  session() {
    return `<h1>${esc(DAYTITLE[active.day] || active.day)}</h1>
    <div id="restbar" class="restbar" hidden><div class="rb-top"><span id="rbLabel">REPOS</span><b id="rbTime">0:00</b><button data-skiprest>Passer</button></div><div class="bar"><i id="rbBar"></i></div></div>
    <div class="card clock"><div class="big" id="clock">00:00</div><div class="sub">Durée de la séance</div>
      <div class="mini3"><div class="mring" id="ringS"><b id="progTxt">0/0</b><small>Séries</small></div><div class="mring" id="ringK"><b id="kcal">0</b><small>kcal</small></div><div class="mring" id="ringR"><b id="rest">—</b><small>Repos</small></div></div>
      <div class="row" style="justify-content:center;margin-top:14px">${SR ? '<button class="small" data-mic-cmd>🎤 Commande vocale</button>' : ""}${deezer ? '<button class="small" data-dz-open>🎧 Musique</button>' : ""}</div></div>
    ${active.exos.map((e, i) => { const last = lastPerf(e.name); return `<div class="card"><div class="exo">${thumbOf(e)}<div class="grow"><b>${esc(e.name)}</b>
      <div class="mut">Objectif : ${e.sets} × ${esc(e.reps)} · repos ${fmt(e.restSec)}${e.note ? " · " + esc(e.note) : ""}</div>
      <div class="mline" id="ml${i}"><span class="chk">✓</span> Muscles : ${(() => { const [p, s] = musclesOf(e.name); return p.length ? p.map((m) => MUSCLES[m]).join(", ") + (s.length ? ` <span class="mut">(+ ${s.map((m) => MUSCLES[m]).join(", ")})</span>` : "") : "non reconnus"; })()}</div></div></div>
      ${last ? `<div class="mut">Dernière fois (${last.date}) : ${last.sets.map((s) => `${fmtKg(num(s.kg))} × ${s.reps}`).join(" · ")}</div>` : ""}
      <div class="setlist">${e.rows.map((r, j) => `<div class="setrow ${r.done ? "done" : ""}"><span class="sn">${j + 1}</span>
        <input data-kg="${i}:${j}" inputmode="decimal" placeholder="kg" value="${esc(r.kg)}"><span class="x">kg ×</span>
        <input data-rp="${i}:${j}" inputmode="numeric" placeholder="rép." value="${esc(r.reps)}">
        <button data-set="${i}:${j}" class="${r.done ? "pri" : ""}">${r.done ? "✓" : "OK"}</button></div>`).join("")}</div>
      <div class="diffrow"><span class="mut">Difficulté :</span>${["Facile", "Correct", "Dur", "Limite"].map((d) => `<button class="chipbtn ${e.diff === d ? "on" : ""}" data-diff="${i}:${d}">${d}</button>`).join("")}</div>
      ${e.video ? `<button data-demo="${i}" style="margin-top:10px">▶ Voir la démo</button><div id="demo${i}"></div>` : ""}</div>`; }).join("")}
    <div class="card"><h2>Muscles de la semaine</h2><div id="mm">${musclesCard()}</div></div>
    <button class="pri" id="finish" style="width:100%">Terminer et enregistrer</button>`;
  },
  summary() {
    const s = lastSession, totDelta = [];
    const cards = s.exos.filter((e) => e.sets.length).map((e) => {
      const st = exoStats(e.sets), pv = lastPerf(e.name, s), pst = pv && exoStats(pv.sets);
      const delta = pst && pst.volume ? Math.round(((st.volume - pst.volume) / pst.volume) * 100) : null;
      if (delta !== null) totDelta.push(delta);
      return `<div class="card"><b>${esc(e.name)}</b>
        <div class="mut">${e.sets.map((x) => `${fmtKg(x.kg)} × ${x.reps}`).join(" · ")}</div>
        <div class="chips" style="justify-content:flex-start;margin-top:8px"><span class="chip">Volume ${st.volume} kg</span>${st.e1rm ? `<span class="chip">Max estimé ${fmtKg(st.e1rm)} kg</span>` : ""}
          ${e.pr?.kg ? '<span class="chip live">★ Record de charge</span>' : e.pr?.e1rm ? '<span class="chip live">★ Record de force estimée</span>' : ""}${e.diff ? `<span class="chip">Difficulté : ${esc(e.diff.toLowerCase())}</span>` : ""}
          ${delta !== null ? `<span class="chip ${delta >= 0 ? "live" : ""}">${delta >= 0 ? "+" : ""}${delta} % depuis la dernière fois</span>` : '<span class="chip">1re fois</span>'}</div>
        <div style="margin-top:8px">${esc(suggest(e.plannedReps, e.planned, e.sets, e.diff))}</div></div>`;
    }).join("");
    return `<h1>Bilan</h1>${crowdAsk(s)}
    <div class="tiles" style="margin-bottom:12px">
      <div class="tile"><span class="tl">Volume total</span><div class="tv">${s.volume}<small>kg</small></div></div>
      <div class="tile"><span class="tl">Durée · calories</span><div class="tv">${s.min}<small>min</small></div><small class="mut">${s.kcal} kcal</small></div></div>
    ${cards || '<div class="card mut">Aucune série validée pendant cette séance.</div>'}
    <div class="card"><h2>Muscles de la semaine</h2>${musclesCard()}</div>
    <div class="card"><h2>Analyse du coach</h2>${sumTip ? `<div>${esc(sumTip)}</div>` : '<div class="mut">Les calculs ci-dessus sont locaux et gratuits. L\'IA peut commenter ta séance en plus.</div>'}
      <div class="row" style="margin-top:10px"><button class="pri" data-sum-ai ${sumBusy ? "disabled" : ""}>${sumBusy ? "Analyse…" : sumTip ? "Relancer" : "Analyser avec l'IA"}</button><span class="mut">${esc(sumMsg)}</span></div></div>
    <button class="pri" data-sum-done style="width:100%">Terminer</button>`;
  },
  meals() {
    const today = log.meals.filter((m) => m.date === dayKey());
    const eaten = today.reduce((t, m) => t + m.kcal, 0);
    const burned = log.sessions.filter((s) => s.date === dayKey()).reduce((t, s) => t + s.kcal, 0);
    const tgt = target(profile), pct = Math.min(100, (eaten / tgt) * 100);
    return `<h1>Repas & calories</h1>
    <div class="card"><div class="row"><b class="grow">${eaten} / ${tgt} kcal</b><span class="mut">séances : ${burned} kcal</span></div>
    <div class="bar"><i style="width:${pct}%"></i></div>
    <div class="mut">Cible = métabolisme de base (${bmr(profile)}) × activité ${GOAL[profile.goal] ? (GOAL[profile.goal] > 0 ? "+" : "") + GOAL[profile.goal] : "±0"}. Estimation, pas une mesure.</div></div>
    <div class="card"><label>Décris ton repas (l'IA estime les calories)</label>
    <textarea id="mealText" rows="2" placeholder="2 œufs au plat, 2 tranches de pain complet, 1 banane"></textarea>
    <div class="row" style="margin-top:8px"><button class="pri grow" id="analyze">Analyser avec l'IA</button></div><div id="mealOut" class="mut"></div></div>
    ${today.map((m, i) => `<div class="card row"><div class="grow">${esc(m.text)}<div class="mut">P ${m.protein} · G ${m.carbs} · L ${m.fat}</div></div><b>${m.kcal}</b><button data-del="${i}">✕</button></div>`).join("")}`;
  },
  musicCards() {
    return `${deezerCard()}
    <div class="card"><h2>Rythme intégré (sans fichier)</h2><div class="row">
      ${[100, 120, 140, 160].map((b) => `<button data-beat="${b}">${b} BPM</button>`).join("")}</div></div>
    <div class="card"><h2>Tes morceaux</h2><div class="mut">Dépose tes mp3 libres de droits dans <code>public/music/</code> puis liste-les dans <code>playlist.json</code>.</div>
      ${tracks.map((t, i) => `<div class="row" style="margin-top:6px"><button data-track="${i}">▶</button><span class="grow">${esc(t.title)}</span><span class="mut">${esc(t.playlist || "")}</span></div>`).join("")}</div>`;
  },
  coach() {
    const qs = [["Ma semaine", "Fais le point sur ma semaine d'entraînement et dis-moi quoi améliorer."], ["Mon sommeil", "Ai-je bien dormi et que dois-je changer ?"], ["Que travailler ?", "Quels muscles me manquent cette semaine et que dois-je ajouter ?"], ["Conseil du jour", "Donne-moi un conseil pour mon entraînement d'aujourd'hui."]];
    const spark = '<path d="M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9z"/>';
    return `<div class="chathero"><div class="ico">${ico(spark)}</div><div><b>Coach IA</b><span>Ton assistant d'entraînement personnel</span></div></div>
    ${memCard()}
    <div class="qchips">${qs.map(([l, q]) => `<button data-q="${esc(q)}">${l}</button>`).join("")}<button data-go="scan">📷 Scanner une machine</button></div>
    <div id="chat">${chat.map((m) => m.role === "memo" ? `<div class="memo-note">🧠 Retenu : ${esc(m.content)}</div>` : m.role === "assistant" ? `<div class="msgrow"><span class="av">${ico(spark)}</span><div class="msg assistant">${esc(m.content)}</div></div>` : `<div class="msgrow user"><div class="msg user">${esc(m.content)}</div></div>`).join("") || '<div class="mut">Pose une question sur tes exercices, ta récupération, ta progression.</div>'}${chatBusy ? `<div class="msgrow"><span class="av">${ico(spark)}</span><div class="msg assistant mut">Le coach réfléchit… (jusqu'à 45 secondes)</div></div>` : ""}</div>
    <div class="chatbar"><input id="chatIn" placeholder="Pose ta question au coach…" autocomplete="off">${SR ? '<button data-mic-chat aria-label="Dicter ta question">🎤</button>' : ""}<button class="pri" id="send" aria-label="Envoyer" ${chatBusy ? "disabled" : ""}>${ico('<path d="M5 12h14M13 6l6 6-6 6"/>')}</button></div>`;
  },
  music() { return musicPage(); },
  scan() {
    return `<h1>Scanner une machine</h1>
    <div class="card"><div class="mut">Prends la machine en photo, de face et en entier : l'IA essaie de l'identifier et te donne les réglages et l'exécution. <b>La photo est envoyée à Google (offre gratuite)</b> : évite de cadrer des personnes.</div>
      <label class="filebtn bigfile" style="margin-top:12px">📷 ${scanPic ? "Reprendre une photo" : "Prendre une photo"}<input type="file" accept="image/*" capture="environment" id="scanIn" hidden></label>
      ${scanPic ? `<img class="scanpic" src="${scanPic}" alt="Photo de la machine">` : ""}
      <label>Précision (facultatif)</label><input id="scanHint" placeholder="ex : marque ou nom écrit sur la machine" value="${esc(scanHint)}" autocomplete="off">
      <button class="pri" data-scan-go style="width:100%;margin-top:12px" ${scanBusy || !scanPic ? "disabled" : ""}>${scanBusy ? "Analyse… (jusqu'à 45 secondes)" : "Identifier la machine"}</button>
      <div class="mut" style="margin-top:8px">${esc(scanMsg)}</div></div>
    ${scanRes ? scanResultCard(scanRes) : ""}
    <h2 style="margin:18px 0 8px">Mes machines</h2>
    ${scans.length ? scans.map((s) => `<div class="card prop2"><div class="grow"><b>${esc(s.nom)}</b><div class="mut">${new Date(s.t).toLocaleDateString("fr-FR")} · ${esc((s.result.muscles || []).join(", "))}</div></div><button class="small" data-scan-open="${esc(s.id)}">Voir</button><button class="small" data-scan-del="${esc(s.id)}" aria-label="Supprimer">✕</button></div>`).join("") : '<div class="mut">Aucune machine scannée pour l\'instant. Ce que tu scannes est mémorisé et connu du coach.</div>'}`;
  },
  profile() {
    const f = (k, l, t = "number") => `<label>${l}</label><input data-p="${k}" type="${t}" value="${esc(profile[k])}">`;
    const sel = (k, l, o) => `<label>${l}</label><select data-p="${k}">${Object.keys(o).map((x) => `<option ${profile[k] === x ? "selected" : ""}>${x}</option>`).join("")}</select>`;
    const photo = store.get("photo", null);
    return `<h1>Profil</h1>${themeCard()}<div class="card">${f("weight", "Poids (kg)")}${f("height", "Taille (cm)")}${f("age", "Âge")}
    <label>Sexe</label><select data-p="sex"><option value="m" ${profile.sex === "m" ? "selected" : ""}>Homme</option><option value="f" ${profile.sex === "f" ? "selected" : ""}>Femme</option></select>
    ${sel("level", "Niveau", LEVEL)}${sel("activity", "Activité quotidienne", ACT)}${sel("goal", "Objectif", GOAL)}${f("equip", "Matériel", "text")}</div>
    <div class="card"><h2>Photo de mon corps</h2>
      ${photo ? `<img src="${photo}" style="max-width:100%;border-radius:10px">` : '<div class="mut">Aucune photo.</div>'}
      <div class="row" style="margin-top:8px"><label class="filebtn grow">📷 Choisir une photo<input type="file" id="photoIn" accept="image/*" hidden></label>${photo ? '<button data-photo-del>Supprimer</button>' : ""}</div>
      <div class="mut">Gardée uniquement sur cet appareil. Envoyée à l'IA (Anthropic) seulement quand tu coches « Inclure ma photo ».</div></div>
    <div class="card"><h2>Mes disponibilités et limites</h2>
      <div class="daychips">${DAYS.map((d) => `<label class="chipcheck ${prefs.days.includes(d) ? "on" : ""}"><input type="checkbox" data-pday="${d}" ${prefs.days.includes(d) ? "checked" : ""} hidden>${d.slice(0, 3)}</label>`).join("")}</div>
      <label>Durée maximale d'une séance (minutes)</label><input type="number" inputmode="numeric" min="20" max="240" data-pmax value="${prefs.maxMin}">
      <label>Douleurs, exercices à éviter</label><textarea data-plimits rows="2" placeholder="ex : épaule gauche sensible, pas de squat lourd">${esc(prefs.limits)}</textarea>
      <label class="chipcheck ${prefs.auto ? "on" : ""}" style="margin-top:10px"><input type="checkbox" data-pauto ${prefs.auto ? "checked" : ""} hidden>Adaptation automatique du programme chaque semaine</label>
      <div class="mut">Le coach s'en sert pour ses propositions, ses conseils et ses adaptations (toujours annulables).</div></div>
    ${syncCard()}${healthCard()}${pushCard()}${gymCard()}${fxCard()}${voiceCard()}
    <div class="card"><h2>IA connectée</h2><div>${!aiStatus ? "Vérification…" : aiStatus.provider === "gemini" ? `Gemini <b>gratuit</b> (modèle ${esc(aiStatus.model)})` : aiStatus.provider === "anthropic" ? `Claude (payant à l'usage, modèle ${esc(aiStatus.model)})` : "Aucune IA configurée sur le serveur"}</div>
      <div class="mut">${aiStatus?.provider === "gemini" ? "Offre gratuite : quotas par minute et par jour, aucun appel payant n'est possible sur ce serveur. Ta photo n'est jamais envoyée à cette IA." : "Les calculs de charges et l'analyse du sommeil de base marchent sans IA."}</div></div>
    <div class="card" ${aiStatus && !aiStatus.needsCode ? 'style="opacity:.55"' : ""}><h2>Code d'accès IA${aiStatus && !aiStatus.needsCode ? " (inutile ici)" : ""}</h2><input type="password" data-token placeholder="Code donné à l'installation du serveur" value="${esc(store.get("aiToken", ""))}">
      <div class="mut">${aiStatus && !aiStatus.needsCode ? "Avec l'IA gratuite, aucun code n'est demandé." : "À saisir une fois par appareil. Sans lui, les fonctions IA payantes sont refusées."}</div></div>
    <div class="card">Métabolisme de base : <b>${bmr(profile)} kcal</b><br>Cible journalière : <b>${target(profile)} kcal</b></div>
    <h2 style="margin:18px 0 8px">Musique</h2>${views.musicCards()}`;
  },
};

let tab = "home", aiStatus = null, suivi = "prog";
fetch("/api/status").then((r) => r.json()).then((j) => { aiStatus = j; if (tab === "profile") render(); }).catch(() => {});
let lastRendered = null;
function render(t = tab) {
  tab = t; $("#view").innerHTML = views[t](); $("#view").className = t !== lastRendered ? "enter" : ""; lastRendered = t;
  document.querySelectorAll("nav button").forEach((b) => b.classList.toggle("on", b.dataset.tab === (t === "session" || t === "day" || t === "summary" || t === "scan" ? "week" : t)));
  if (t === "music") loadTracks();
  if (t === "track" && suivi === "anat") mountAnat(); else if (anatApi) anatApi.stop();
  if (t === "session") { paintTimer(); paintProgress(); }
  countUp();
  dzSync();
}

// ---------- Événements ----------
async function api(path, body) {
  let r;
  try { r = await fetch(path, { method: "POST", headers: { "content-type": "application/json", "x-app-token": store.get("aiToken", "") }, body: JSON.stringify(body) }); }
  catch { throw new Error("Connexion impossible : vérifie ton réseau et réessaie."); }
  const j = await r.json().catch(() => ({})); if (!r.ok) throw new Error(j.error || (r.status === 504 || r.status === 502 ? "Le serveur met trop de temps à répondre, réessaie dans un instant." : "Erreur du serveur (" + r.status + "), réessaie.")); return j;
}
document.addEventListener("input", (e) => { if (e.target.id !== "dzSearch") return; dzFilter = e.target.value; const pos = e.target.selectionStart; render(); const i = $("#dzSearch"); if (i) { i.focus(); try { i.setSelectionRange(pos, pos); } catch {} } });
document.querySelector("nav").onclick = (e) => { const t = e.target.closest("[data-tab]")?.dataset.tab; if (t) render(t); };
document.addEventListener("click", async (e) => {
  const tgt = e.target.closest("button, [data-start], [data-day], [data-dz-track]") || e.target, d = tgt.dataset;
  if (tgt.closest("nav")) sfx("tab"); else if (tgt.tagName === "BUTTON" && d.set == null && !d.start) sfx("tap"); // un toucher sur le texte d'un bouton compte comme un toucher sur le bouton
  if (d.start) startSession(d.start);
  else if (d.skiprest != null) endRest();
  else if (d.sumDone != null) { lastSession = null; render("home"); }
  else if (d.suivi) { suivi = d.suivi; if (suivi === "bilan" && bilanWeek === "last") { seenReport = addDays(weekStart(), -7); save(); } render(); }
  else if (d.openBilan != null) { suivi = "bilan"; bilanWeek = "last"; seenReport = addDays(weekStart(), -7); save(); render("track"); }
  else if (d.bw) { bilanWeek = d.bw; render(); }
  else if (d.apply) {
    const p = proposals().find((x) => x.id === d.apply), ws = bilanWeek === "cur" ? weekStart() : addDays(weekStart(), -7);
    if (p) { applyProposal(p); applied[ws] = [...(applied[ws] || []), p.id]; save(); render(); }
  }
  else if (d.bilanAi != null) {
    bilanBusy = true; bilanMsg = ""; render();
    try {
      const ws = bilanWeek === "cur" ? weekStart() : addDays(weekStart(), -7);
      speak(await generateBilan(ws));
    } catch (err) { bilanMsg = err.message; }
    bilanBusy = false; render();
  }
  else if (d.syncCreate != null) { syncMsg = "Création…"; render(); try { await syncCreate(); syncMsg = "Synchronisation activée. Note ton code ci-dessous."; } catch (err) { syncMsg = err.message; } render(); }
  else if (d.syncJoin != null) { const typed = $("#joinCode")?.value || ""; try { syncMsg = "Connexion…"; render(); await syncJoin(typed); syncMsg = "Appareil relié : tes données sont fusionnées."; } catch (err) { syncMsg = err.message; } render(); } // le code est lu AVANT le rafraîchissement de la page
  else if (d.syncNow != null) { await syncNow(); }
  else if (d.syncShow != null) { showCode = !showCode; render(); }
  else if (d.syncLeave != null) { if (confirm("Quitter la synchronisation sur cet appareil ? Tes données restent ici et sur le serveur.")) { syncMeta.code = ""; syncMeta.t = {}; showCode = false; persist(); render(); } }
  else if (d.pushOn != null) { pushMsg = "Activation…"; render(); try { await enablePush(); pushMsg = "Rappels activés."; } catch (err) { pushMsg = err.message; } render(); }
  else if (d.anat != null) { anatSel = d.anat; anatRefresh(); anatApi?.focus(anatSel); }
  else if (d.anatSpin != null) { anatSpin = !anatSpin; anatApi?.spin(anatSpin); render(); }
  else if (d.anatFace != null) { anatSpin = false; anatApi?.spin(false); anatApi?.focus(d.anatFace === "1" ? "trap" : "pec"); render(); }
  else if (d.sfx != null) { if (sfxOn) { sfx("off"); sfxOn = false; } else { sfxOn = true; sfx("on"); } store.set("sfx", sfxOn); render(); }
  else if (d.fx != null) { fxOn = !fxOn; store.set("fx", fxOn); render(); }
  else if (d.sfxTest != null) { const w = sfxOn; sfxOn = true; sfx("finish"); sfxOn = w; confetti(50); }
  else if (d.crowdLive != null) { crowdLive = [...crowdLive.filter((x) => Date.now() - x.ts < 90 * 864e5), { ts: Date.now(), lvl: Number(d.crowdLive) }].slice(-300); save(); render(); }
  else if (d.crowd != null) { crowdSel = d.crowd; render(); }
  else if (d.crowdRate != null) { if (lastSession) { lastSession.crowd = Number(d.crowdRate); const x = log.sessions.find((q) => q.ts === lastSession.ts); if (x) x.crowd = lastSession.crowd; save(); } render(); }
  else if (d.gymSet != null) { gymMsg = "Localisation…"; render(); try { const p = await getPos(); prefs = { ...prefs, gym: { lat: +p.lat.toFixed(5), lon: +p.lon.toFixed(5) } }; save(); gymMsg = "Salle enregistrée ici. Autorise la position pour FitBeat si iOS le demande."; } catch { gymMsg = "Position refusée : Réglages iPhone, Confidentialité, Service de localisation, Safari/FitBeat."; } render(); }
  else if (d.gymClear != null) { const { gym, ...r } = prefs; prefs = r; save(); gymMsg = "Salle oubliée."; arrived = false; render(); }
  else if (d.awake != null) { prefs = { ...prefs, awake: prefs.awake === false }; save(); if (prefs.awake === false) unlockScreen(); else if (active) lockScreen(); render(); }
  else if (d.arriveNo != null) { store.set("arrivedNo", dayKey()); arrived = false; render(); }
  else if (d.pushOff != null) { await disablePush(); pushMsg = "Rappels désactivés."; render(); }
  else if (d.pushTest != null) { pushMsg = "Envoi…"; render(); try { const r = await (await syncApi("/api/push/test", { method: "POST", body: "{}" })).json(); pushMsg = r.sent ? "Test envoyé : regarde tes notifications." : (r.error || "Aucun appareil n'a reçu le test (réactive les rappels)."); } catch { pushMsg = "Serveur injoignable."; } render(); }
  else if (d.voice != null) { voiceOn = !voiceOn; store.set("voiceOn", voiceOn); render(); speak("Voix activée."); }
  else if (d.voiceTest != null) { const was = voiceOn; voiceOn = true; speak("Bonjour, je suis ton coach. Prêt à t'entraîner ?"); voiceOn = was; }
  else if (d.micChat != null) { listen((txt) => { const i = $("#chatIn"); if (i) { i.value = txt; $("#send")?.click(); } }); }
  else if (d.micCmd != null) { listen((txt) => { const m = voiceCommand(txt); toast(m); speak(m); }); }
  else if (d.copy) {
    const v = d.copy === "url" ? location.origin + "/api/health/ingest" : syncMeta.code;
    try { await navigator.clipboard.writeText(v); toast(d.copy === "url" ? "Adresse copiée." : "Code copié : ne le partage pas."); } catch { toast("Copie impossible : sélectionne le texte à la main."); }
  }
  else if (d.healthTest != null) { healthMsg = "Test…"; render(); try { const r = await (await fetch("/api/health/ingest", { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ code: syncMeta.code, test: true }) })).json(); healthMsg = r.message || r.error || "Réponse inattendue."; } catch { healthMsg = "Serveur injoignable."; } render(); }
  else if (d.themeSet) { store.set("theme", d.themeSet); applyTheme(d.themeSet); render(); }
  else if (d.go) { render(d.go); }
  else if (d.q) { const i = $("#chatIn"); if (i) { i.value = d.q; $("#send")?.click(); } }
  else if (d.memToggle != null) { memOpen = !memOpen; render(); }
  else if (d.noteDel) { notes = notes.filter((n) => n.id !== d.noteDel); save(); render(); }
  else if (d.noteAdd != null) { const v = $("#noteIn")?.value || ""; addNote(v, false); render(); }
  else if (d.scanGo != null) {
    scanHint = $("#scanHint")?.value || ""; scanBusy = true; scanMsg = ""; render();
    try {
      const r = await api("/api/machine", { image: scanPic, hint: scanHint }); scanRes = r;
      if (r.identifie) { const old = scans.find((s) => s.nom.toLowerCase() === r.nom.toLowerCase()); scans = [{ id: old ? old.id : String(Date.now()), t: Date.now(), nom: r.nom, result: r }, ...scans.filter((s) => s !== old)].slice(0, 40); save(); }
    } catch (err) { scanMsg = err.message; }
    scanBusy = false; render();
  }
  else if (d.scanAdd != null) { const day = $("#scanDay")?.value || "Lundi", name = scanRes.exercice || scanRes.nom; plan[day].push({ name, sets: 3, reps: "6", restSec: restFor(day), note: "ajouté depuis le scanner" }); save(); toast(`« ${name} » ajouté le ${day.toLowerCase()}.`); }
  else if (d.scanOpen) { const s = scans.find((x) => x.id === d.scanOpen); if (s) { scanRes = s.result; render(); scrollTo({ top: 0, behavior: "smooth" }); } }
  else if (d.scanDel) { scans = scans.filter((x) => x.id !== d.scanDel); save(); render(); }
  else if (d.sp != null) { statsPeriod = +d.sp; render(); }
  else if (d.statEx) { progEx = d.statEx; suivi = "prog"; render(); }
  else if (d.dzOpen != null) { dzDock(true); }
  else if (d.dzTrack != null) { if (!e.target.closest("a")) dzPlay(d.dzTrack); }
  else if (d.dzReload != null) { loadTracks(true); }
  else if (d.dzApp != null) { window.open(deezer?.link || `https://www.deezer.com/playlist/${deezer?.id}`, "_blank", "noopener"); }
  else if (d.dzRemove != null) { deezer = false; save(); dzSync(); dzMsg = "Playlist retirée."; render(); }
  else if (d.dzLink != null) { const typed = $("#dzLink")?.value || ""; try { dzMsg = "Vérification…"; render(); await linkDeezer(typed); dzMsg = "Playlist reliée."; } catch (err) { dzMsg = err.message; } render(); }
  else if (d.undo != null) { undoAuto(+d.undo); render(); }
  else if (d.openAuto != null) { const cur = weekStart(); autoLog[cur + "s"] = true; suivi = "bilan"; bilanWeek = "last"; save(); render("track"); }
  else if (d.goSleep != null) { sleepOpen = true; render("home"); }
  else if (d.sumAi != null) {
    sumBusy = true; sumMsg = ""; render();
    try {
      const s = lastSession, c = ci();
      const r = await api("/api/coach", { messages: [{ role: "user", content: "Analyse ma séance : points forts, ce qui stagne, ce que je dois changer la prochaine fois (charges, répétitions, repos), et quels muscles me manquent encore cette semaine. 6 phrases maximum, en français." }],
        context: { profile, seance: { jour: s.day, dureeMin: s.min, volumeTotalKg: s.volume, exercices: s.exos.map((e) => ({ nom: e.name, objectif: e.target, series: e.sets, ...exoStats(e.sets), difficulte: e.diff || null, derniereFois: lastPerf(e.name, s)?.sets ?? null })) }, derniereNuitH: c.sleep ?? "non renseigné", muscles: muscleContext() } });
      sumTip = stripMemo(r.reply); speak(sumTip);
    } catch (err) { sumMsg = err.message; }
    sumBusy = false; render();
  }
  else if (d.sleepOpen != null) { sleepOpen = true; render(); }
  else if (d.sleepClose != null) { sleepOpen = false; render(); }
  else if (d.tipAi != null) {
    tipBusy = true; tipMsg = ""; render();
    try {
      const ws = weekStart(), t = DAYS[todayIdx()], c = ci();
      const r = await api("/api/coach", { messages: [{ role: "user", content: "Dis-moi si j'ai bien dormi et ce que je dois changer, puis donne-moi un conseil pour mon entraînement d'aujourd'hui, en 5 phrases maximum." }],
        context: { profile, aujourdhui: { jour: t, programme: plan[t].map((e) => e.name), reposImposeSec: restFor(t), seanceDejaFaite: doneToday() }, memoire: coachBrief(), sante: santeContext(), muscles: muscleContext(), progression: progressionContext(), derniereNuitH: c.sleep ?? "non renseigné", sommeil7derniersJours: Object.keys(checkin).sort().slice(-7).map((d) => ({ jour: d, heures: checkin[d].sleep ?? null, coucher: checkin[d].bed ?? null, reveil: checkin[d].wake ?? null })), ressenti: c.mood ?? "non renseigné", seancesSemaine: log.sessions.filter((s) => s.date >= ws).length } });
      tip = { date: dayKey(), text: stripMemo(r.reply) }; save(); speak(tip.text);
    } catch (err) { tipMsg = err.message; }
    tipBusy = false; render();
  }
  else if (d.day) { openDay = d.day; aiMsg = ""; render("day"); }
  else if (d.back != null) render("week");
  else if (d.addex != null) {
    const v = $("#newEx").value.trim(); if (!v) return;
    plan[openDay].push({ name: v.slice(0, 80), sets: 3, reps: "10", restSec: restFor(openDay), note: "valeurs par défaut" }); save(); render();
  } else if (d.delex != null) { const x = plan[openDay].splice(+d.delex, 1)[0]; if (x?.video?.type === "file") vidDel(x.video.id).catch(() => {}); save(); render(); }
  else if (d.vdel != null) { const x = plan[openDay][+d.vdel]; if (x.video?.type === "file") vidDel(x.video.id).catch(() => {}); delete x.video; save(); render(); }
  else if (d.demo != null) {
    const box = $("#demo" + d.demo), v = active.exos[+d.demo].video;
    if (box.innerHTML) { box.innerHTML = ""; return; }
    if (v.type === "file") {
      const blob = await vidGet(v.id).catch(() => null);
      if (!blob) { box.textContent = "Vidéo introuvable sur cet appareil."; return; }
      const el = document.createElement("video"); el.src = URL.createObjectURL(blob); el.controls = true; el.playsInline = true; el.loop = true;
      el.style.cssText = "width:100%;border-radius:10px;margin-top:8px"; box.append(el); el.play().catch(() => {});
    } else if (v.type === "asset") {
      box.innerHTML = `<video src="${esc(v.url)}" controls playsinline loop autoplay muted style="width:100%;border-radius:10px;margin-top:8px"></video>`;
    } else {
      const em = ytEmbed(v.url);
      if (em) box.innerHTML = `<iframe src="${em}" style="width:100%;aspect-ratio:16/9;border:0;border-radius:10px;margin-top:8px" allowfullscreen></iframe>`;
      else window.open(v.url, "_blank", "noopener");
    }
  }
  else if (d.ai != null) {
    aiBusy = true; aiMsg = ""; const usePhoto = $("#usePhoto")?.checked; render();
    try {
      const r = await api("/api/plan", { day: openDay, exercises: plan[openDay].map((x) => x.name),
        profile: { poids: profile.weight, taille: profile.height, age: profile.age, sexe: profile.sex, niveau: profile.level, objectif: profile.goal, materiel: profile.equip },
        photo: usePhoto ? store.get("photo", null) : null });
      const old = plan[openDay]; plan[openDay] = r.exercises.map((x, i) => ({ ...x, restSec: restFor(openDay), ...(old[i]?.video ? { video: old[i].video } : {}) })); advice[openDay] = { restDays: r.restDays, bodyNote: r.bodyNote }; save();
      aiMsg = "Confiance de l'estimation : " + (r.confidence || "?") + (r.photoIgnored ? " · photo non envoyée (IA gratuite)" : "");
    } catch (err) { aiMsg = err.message; }
    aiBusy = false; render();
  } else if (d.set) {
    const [i, j] = d.set.split(":").map(Number); setDone(i, j, !active.exos[i].rows[j].done);
  } else if (d.diff) {
    const [i, dv] = d.diff.split(":"), ex = active.exos[+i]; ex.diff = ex.diff === dv ? "" : dv;
    tgt.parentElement.querySelectorAll("button").forEach((b) => b.classList.toggle("on", b.dataset.diff === `${i}:${ex.diff}`));
  } else if (d.pm) { progMetric = d.pm; render(); }
  else if (tgt.id === "finish") finishSession();
  else if (d.beat) startBeat(+d.beat);
  else if (d.track != null) playTrack(+d.track);
  else if (d.photoDel != null) { store.del("photo"); render(); }
  else if (d.del != null) { const t = log.meals.filter((m) => m.date === dayKey()), m = t[+d.del]; log.meals.splice(log.meals.indexOf(m), 1); if (m?.id) log.delMeals = [...(log.delMeals || []), m.id]; save(); render(); }
  else if (tgt.id === "analyze") {
    const text = $("#mealText").value.trim(); if (!text) return;
    tgt.disabled = true; $("#mealOut").textContent = "Analyse…";
    try { const r = await api("/api/meal", { text }); log.meals.push({ id: Date.now(), date: dayKey(), text, ...r.total }); save(); render(); }
    catch (err) { $("#mealOut").textContent = err.message; tgt.disabled = false; }
  } else if (tgt.id === "send") {
    const inp = $("#chatIn"), text = inp.value.trim(); if (!text || chatBusy) return;
    const mm = text.match(/^\s*(?:retiens|retiens[- ]le|souviens[- ]toi|m[ée]morise|note)\s*(?:que|:)?\s*(.{3,})$/i);
    if (mm) { chat.push({ role: "user", content: text }); const ok = addNote(mm[1], false); chat.push({ role: "assistant", content: ok ? `C'est noté : « ${mm[1].trim()} ». Je m'en souviendrai pour toutes nos prochaines séances.` : "Je le savais déjà, c'est dans ma mémoire." }); render(); return; }
    chat.push({ role: "user", content: text }); chatBusy = true; render();
    try {
      const ws = weekStart();
      const r = await api("/api/coach", { messages: chat.filter((m) => m.role === "user" || m.role === "assistant"), context: { profile, memoire: coachBrief(), sante: santeContext(), joursDeRepos: REST, muscles: muscleContext(), progression: progressionContext(), programme: Object.fromEntries(DAYS.map((d) => [d, plan[d].map((e) => e.name)])), seancesSemaine: log.sessions.filter((s) => s.date >= ws) } });
      const { clean, memos } = extractMemos(r.reply); chat.push({ role: "assistant", content: clean }); speak(clean);
      const added = memos.filter((m) => addNote(m, true)); if (added.length) chat.push({ role: "memo", content: added.join(" · ") });
    } catch (err) { chat.push({ role: "assistant", content: "Erreur : " + err.message }); }
    chatBusy = false; render();
  }
});
document.addEventListener("change", async (e) => {
  const t = e.target;
  if (t.dataset.vfile != null && t.files[0]) {
    const f = t.files[0], id = (crypto.randomUUID?.() || String(Date.now()));
    try { await vidPut(id, f); plan[openDay][+t.dataset.vfile].video = { type: "file", id, name: f.name }; save(); render(); }
    catch { alert("Impossible d'enregistrer la vidéo (stockage plein ?)."); }
    return;
  }
  if (t.dataset.vurl != null) {
    const u = t.value.trim();
    if (!/^https?:\/\//i.test(u)) { if (u) alert("Le lien doit commencer par http:// ou https://"); return; }
    plan[openDay][+t.dataset.vurl].video = { type: "url", url: u }; save(); render(); return;
  }
  if (t.dataset.sh != null || t.dataset.sm != null) {
    const h = Math.min(14, Math.max(0, parseInt($("[data-sh]").value) || 0)), m = Math.min(59, Math.max(0, parseInt($("[data-sm]").value) || 0));
    checkin[dayKey()] = { ...ci(), _t: Date.now(), sleep: h + m > 0 ? h + m / 60 : undefined, bed: undefined, wake: undefined, src: undefined }; tip = null; save(); render(); return;
  }
  if (t.dataset.bed != null || t.dataset.wake != null) {
    const bed = $("[data-bed]").value, wake = $("[data-wake]").value, o = { ...ci(), _t: Date.now(), bed: bed || undefined, wake: wake || undefined };
    if (bed && wake) { const mins = (Number(wake.slice(0, 2)) * 60 + Number(wake.slice(3)) - Number(bed.slice(0, 2)) * 60 - Number(bed.slice(3)) + 1440) % 1440; o.sleep = mins / 60; o.src = undefined; }
    checkin[dayKey()] = o; tip = null; save(); render(); return;
  }
  if (t.dataset.sleep != null) { const v = parseFloat(String(t.value).replace(",", ".")); checkin[dayKey()] = { ...ci(), _t: Date.now(), sleep: v > 0 && v <= 14 ? v : undefined }; tip = null; save(); render(); return; }
  if (t.dataset.mood != null) { checkin[dayKey()] = { ...ci(), _t: Date.now(), mood: t.value || undefined }; tip = null; save(); render(); return; }
  if (t.dataset.token != null) { store.set("aiToken", t.value.trim()); return; }
  if (t.id === "scanIn" && t.files[0]) { try { scanPic = await shrinkImage(t.files[0]); scanRes = null; scanMsg = ""; } catch (err) { scanMsg = err.message; } render(); return; }
  if (t.dataset.eq != null) { prefs.equip = t.checked ? [...new Set([...prefs.equip, t.dataset.eq])] : prefs.equip.filter((x) => x !== t.dataset.eq); save(); render(); return; }
  if (t.dataset.beatToggle != null) { beatOn = t.checked; store.set("beat", beatOn); render(); return; }
  if (t.dataset.pauto != null) { prefs.auto = t.checked; save(); render(); return; }
  if (t.dataset.ptime != null) { store.set("pushTime", t.value); if (pushOn) syncApi("/api/push/settings", { method: "POST", body: JSON.stringify({ time: t.value, tz: Intl.DateTimeFormat().resolvedOptions().timeZone }) }).catch(() => {}); return; }
  if (t.dataset.pday != null) { prefs.days = t.checked ? [...new Set([...prefs.days, t.dataset.pday])] : prefs.days.filter((x) => x !== t.dataset.pday); save(); render(); return; }
  if (t.dataset.pmax != null) { prefs.maxMin = Math.min(240, Math.max(20, parseInt(t.value) || 90)); save(); render(); return; }
  if (t.dataset.plimits != null) { prefs.limits = t.value.trim().slice(0, 300); save(); return; }
  if (t.dataset.progex != null) { progEx = t.value; render(); return; }
  if (t.dataset.kg != null || t.dataset.rp != null) { // correction d'une saisie après coup
    const [i, j] = (t.dataset.kg ?? t.dataset.rp).split(":").map(Number); if (active?.exos[i]) active.exos[i].rows[j][t.dataset.kg != null ? "kg" : "reps"] = t.value; return;
  }
  if (t.id === "photoIn" && t.files[0]) {
    try { store.set("photo", await loadPhoto(t.files[0])); render(); } catch (err) { alert(err.message); }
    return;
  }
  const k = t.dataset.p; if (!k) return;
  profile[k] = t.type === "number" ? Math.max(1, +t.value || 1) : t.value; save(); render();
});
if ("serviceWorker" in navigator) navigator.serviceWorker.register("sw.js").catch(() => {});
$("#today").textContent = new Date().toLocaleDateString("fr-FR", { weekday: "long", day: "numeric", month: "long" });
render("home"); initTracking(); dzSync(); applyTheme(store.get("theme", "violet"));
$("#dzOpen").onclick = () => dzDock(true); $("#dzClose").onclick = () => { $("#dz").hidden = true; dzSync(); }; // fermer masque le lecteur sans couper la musique
(async () => { if (syncMeta.code) await syncNow(); autoAdapt(); if (new URLSearchParams(location.search).get("start")) arrived = true; if (tab === "home" && !active) render(); autoBilanAI(); checkArrival(); })();
document.addEventListener("visibilitychange", () => { if (document.visibilityState === "visible" && syncMeta.code && !active) syncNow(); });
setInterval(() => { if (document.visibilityState === "visible" && syncMeta.code && !active) syncNow(); }, 120000);
