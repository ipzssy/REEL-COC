// Export des ressources graphiques ORIGINALES des maquettes V2 en PNG transparents (navigateur SANS fenêtre).
// Usage : node tools/maquettes_v2/exporter.mjs <dossier_sortie>
// Chaque ressource est rendue seule, à l'échelle 2, fond transparent. ressources.json donne, pour les panneaux,
// boutons, plaques et cadres, la zone centrale « 9 tranches » (SliceCenter, en pixels de l'image) : bords et coins
// gardent leur dessin quelle que soit la taille de l'élément dans Roblox.
import { spawn } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
const ici = dirname(fileURLToPath(import.meta.url));
const nav = ["C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", "C:/Program Files/Google/Chrome/Application/chrome.exe"].find(existsSync);
const out = resolve(process.argv[2]); mkdirSync(out, { recursive: true });
const ECH = 2;
const port = 9343, p = spawn(nav, ["--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files", `--remote-debugging-port=${port}`, `--user-data-dir=${mkdtempSync(join(tmpdir(), "mqx-"))}`, "about:blank"], { stdio: "ignore" });
const dodo = ms => new Promise(r => setTimeout(r, ms));
let cible; for (let i = 0; i < 60 && !cible; i++) { await dodo(500); try { cible = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type == "page"); } catch { } }
const ws = new WebSocket(cible.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
let n = 0; const att = new Map(), evt = new Map();
ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { att.get(d.id)(d.result ?? d.error); att.delete(d.id); } else evt.get(d.method)?.(d.params); };
const cmd = (method, params = {}) => new Promise(r => { att.set(++n, r); ws.send(JSON.stringify({ id: n, method, params })); });
await cmd("Page.enable");
await cmd("Emulation.setDeviceMetricsOverride", { width: 1400, height: 1400, deviceScaleFactor: ECH, mobile: false });
await cmd("Emulation.setDefaultBackgroundColorOverride", { color: { r: 0, g: 0, b: 0, a: 0 } });
const charge = new Promise(r => evt.set("Page.loadEventFired", r));
await cmd("Page.navigate", { url: pathToFileURL(join(ici, "export.html")).href }); await charge; await dodo(400);
const ev = async expr => (await cmd("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true })).result?.value;

// liste des ressources : [nom, html, marge(css px) {g,h,d,b}, tranche css px {g,h,d,b} ou null]
const RUBANS = process.argv[3] === "rubans" ? JSON.parse(process.argv[4]) : null; // { nom: [clair, milieu, sombre] }
const SEULES = process.argv[3] === "icones" ? process.argv[4].split(",") : null; // CQ V3 : n'exporter que ces icônes
const liste = SEULES ? SEULES.map(k => ["icone_" + k, null, { g: 2, h: 2, d: 2, b: 2 }, null]) : RUBANS ? Object.entries(RUBANS).map(([k, t]) => ["ruban_" + k, null, { g: 0, h: 0, d: 0, b: 0 }, { g: 150, h: 0, d: 150, b: 0 }, t])
  : JSON.parse(await ev(`(()=>{
  const L=[]; const M=(g,h,d,b)=>({g,h,d,b});
  for (const k of Object.keys(IC)) if(!/selleCimes|citadelle/.test(k)) L.push(['icone_'+k, icone(k,128), M(2,2,2,2), null]);
  STADES.forEach((s,i)=>L.push(['embleme_'+String(i+1).padStart(2,'0'), medaillon(i,128), M(1,1,1,1), null]));
  STADES.forEach((s,i)=>L.push(['embleme_'+String(i+1).padStart(2,'0')+'_verrou', medaillon(i,128,'verrou'), M(1,1,1,1), null]));
  for (const r of Object.keys(CIMIERS)) L.push(['cimier_'+r, '<div style="position:relative;width:84px;height:54px">'+cimier(r).replace('class="cimier"','style="display:block"')+'</div>', M(0,0,0,0), null]);
  for (const pos of ['hg','hd','bg','bd']) L.push(['coin_'+pos, '<div style="position:relative;width:92px;height:92px">'+coin(pos).replace(/style="[^"]*"/,'style="position:absolute;left:0;top:0;width:92px;height:92px"')+'</div>', M(0,0,0,0), null]);
  const OMB='box-shadow:0 0 0 4px var(--contour),0 12px 0 4px #1a0c04,inset 0 4px 0 #ffffff55,inset 0 -7px 0 #0006';
  for (const m of ['parchemin','antre','forge','marche','autel']) L.push(['panneau_'+m, '<div class="panneau" style="position:relative;width:300px;height:300px;'+OMB+'"><div class="int '+m+'"></div></div>', M(4,4,4,16), {g:60,h:60,d:60,b:72}]);
  L.push(['cadre_or', '<div class="panneau" style="position:relative;width:300px;height:300px;'+OMB+'"><div class="int" style="background:transparent;box-shadow:0 0 0 3px var(--contour),inset 0 0 0 4px #ffcf4a,inset 0 0 0 7px #8a4a10"></div></div>', M(4,4,4,16), {g:60,h:60,d:60,b:72}]);
  const BTN='box-shadow:inset 0 4px 0 #ffffff88,inset 0 -6px 0 #00000040,0 7px 0 var(--b4),0 7px 0 4px var(--contour)';
  for (const c of ['or','vert','bleu','rouge','violet','off']) L.push(['bouton_'+c, '<div class="btn '+c+'" style="display:flex;width:200px;height:64px;box-sizing:border-box;'+BTN+'"></div>', M(4,0,4,11), {g:26,h:26,d:26,b:34}]);
  L.push(['plaque', '<div class="plaque" style="width:220px;box-sizing:border-box;box-shadow:inset 0 0 0 3px #ffcf4a,inset 0 4px 0 6px #ffffff22,0 6px 0 #1a0c04"></div>', M(0,0,0,6), {g:30,h:26,d:30,b:32}]);
  for (const r of Object.keys(CIMIERS)) L.push(['cadre_'+r, '<div class="carte r-'+r+'" style="box-shadow:0 6px 0 #0a0503"><div class="fondC"></div></div>', M(0,0,0,6), {g:24,h:24,d:24,b:30}]);
  L.push(['ruban', banniere('',560).replace('class="banniere"','class="banniere" style="position:relative;left:0;top:0;transform:none"'), M(0,0,0,0), {g:150,h:0,d:150,b:0}]);
  L.push(['pointe', pointe().replace('class="pointe"','class="pointe" style="position:relative;left:0;bottom:0;transform:none;display:block"'), M(0,0,0,0), null]);
  return JSON.stringify(L);
})()`));
if (SEULES) for (const x of liste) x[1] = await ev(`icone(${JSON.stringify(x[0].slice(6))},128)`);
if (RUBANS) for (const x of liste) x[1] = await ev(`banniere('',560,${JSON.stringify(x[4])}).replace('class="banniere"','class="banniere" style="position:relative;left:0;top:0;transform:none"')`);
const meta = {};
for (const [nom, html, m, t] of liste) {
  const r = JSON.parse(await ev(`(()=>{const e=document.getElementById('ecran');e.innerHTML='<div id="w" style="position:absolute;left:80px;top:80px">'+${JSON.stringify(html)}+'</div>';
    const w=document.getElementById('w').firstElementChild; const b=w.getBoundingClientRect(); return JSON.stringify({x:b.left,y:b.top,w:b.width,h:b.height})})()`));
  await dodo(60);
  const clip = { x: r.x - m.g, y: r.y - m.h, width: r.w + m.g + m.d, height: r.h + m.h + m.b, scale: 1 };
  const s = await cmd("Page.captureScreenshot", { format: "png", clip, captureBeyondViewport: false });
  writeFileSync(join(out, nom + ".png"), Buffer.from(s.data, "base64"));
  const W = Math.round(clip.width * ECH), H = Math.round(clip.height * ECH);
  meta[nom] = { taille: [W, H] };
  if (t) meta[nom].tranche = [Math.round((t.g + m.g) * ECH), Math.round((t.h + m.h) * ECH), W - Math.round((t.d + m.d) * ECH), H - Math.round((t.b + m.b) * ECH)];
  console.log(nom, W + "x" + H, meta[nom].tranche ?? "");
}
writeFileSync(join(out, RUBANS ? "rubans.json" : "ressources.json"), JSON.stringify(meta, null, 1));
await cmd("Browser.close"); await dodo(500); try { p.kill(); } catch { } process.exit(0);
