// Rendu des maquettes de la phase 2 dans un navigateur SANS fenêtre (rien ne s'affiche à l'écran).
// Usage : node tools/maquettes_p2/rendre.mjs <dossier>
import { spawn } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
const ici = dirname(fileURLToPath(import.meta.url));
const nav = ["C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", "C:/Program Files/Google/Chrome/Application/chrome.exe"].find(existsSync);
const TAILLE = { pc: [1600, 900, 1], tel: [844, 390, 2] };
const LISTE = [];
for (const d of [1, 2, 3]) {
  for (const e of ["hud", "inventaire", "boutique", "ameliorations", "rebirth", "charte"]) LISTE.push([d, e, "pc"]);
  for (const e of ["hud", "inventaire"]) LISTE.push([d, e, "tel"]);
}
const out = resolve(process.argv[2]); mkdirSync(out, { recursive: true });
const port = 9341, p = spawn(nav, ["--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files", `--remote-debugging-port=${port}`, `--user-data-dir=${mkdtempSync(join(tmpdir(), "mq2-"))}`, "about:blank"], { stdio: "ignore" });
const dodo = ms => new Promise(r => setTimeout(r, ms));
let cible; for (let i = 0; i < 60 && !cible; i++) { await dodo(500); try { cible = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type == "page"); } catch { } }
const ws = new WebSocket(cible.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
let n = 0; const att = new Map(), evt = new Map();
ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { att.get(d.id)(d.result ?? d.error); att.delete(d.id); } else evt.get(d.method)?.(d.params); };
const cmd = (method, params = {}) => new Promise(r => { att.set(++n, r); ws.send(JSON.stringify({ id: n, method, params })); });
await cmd("Page.enable");
const NOM = { 1: "D1_forge_royale", 2: "D2_grimoire_ecailles", 3: "D3_cristal_draconique" };
const ORD = { hud: 1, inventaire: 2, boutique: 3, ameliorations: 4, rebirth: 5, charte: 6 };
for (const [d, e, f] of LISTE) {
  const [width, height, deviceScaleFactor] = TAILLE[f];
  await cmd("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor, mobile: false });
  const charge = new Promise(r => evt.set("Page.loadEventFired", r));
  await cmd("Page.navigate", { url: `${pathToFileURL(join(ici, "index.html"))}?d=${d}&e=${e}&f=${f}` }); await charge;
  // contrôle automatique : textes coupés ou débordants
  const r = await cmd("Runtime.evaluate", { awaitPromise: true, returnByValue: true, expression: `new Promise(r=>{const t=setInterval(()=>document.body.dataset.pret&&(clearInterval(t),r()),20)}).then(()=>{
    const c=[...document.querySelectorAll('.nom,.bt,.puce,.moyen,.titre,.etq,.plaque,.notif')].filter(q=>q.scrollWidth>q.clientWidth+2).map(q=>q.className+': '+q.textContent.trim().slice(0,28));
    const hors=[...document.querySelectorAll('.cadre .boite,.cadre .bt')].filter(q=>{const b=q.getBoundingClientRect(),k=q.closest('.cadre').getBoundingClientRect();return b.bottom>k.bottom+1||b.right>k.right+1}).map(q=>'hors cadre: '+q.textContent.trim().slice(0,28));
    const img=[...document.images].filter(i=>!i.naturalWidth).map(i=>i.src.slice(-40));
    return JSON.stringify({coupes:c.slice(0,8),hors:hors.slice(0,6),images:img})})` });
  const s = await cmd("Page.captureScreenshot", { format: "jpeg", quality: 90 });
  const fic = `${NOM[d]}_${ORD[e]}_${e}_${f === "tel" ? "Telephone" : "PC"}.jpg`;
  mkdirSync(join(out, NOM[d]), { recursive: true });
  writeFileSync(join(out, NOM[d], fic), Buffer.from(s.data, "base64"));
  console.log(fic, r.result?.value ?? JSON.stringify(r));
}
await cmd("Browser.close"); await dodo(500); try { p.kill(); } catch { } process.exit(0);
