// Images des maquettes, dans un seul navigateur sans fenêtre.
// Usage : python tools/maquettes/donnees.py && node tools/maquettes/rendre.mjs <dossier> [ecran:format ...]
import { spawn } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
const ici = dirname(fileURLToPath(import.meta.url)), nav = ["C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", "C:/Program Files/Google/Chrome/Application/chrome.exe"].find(existsSync);
const TAILLE = { pc: [1600, 900, 1], tel: [844, 390, 2], mob: [844, 390, 2] }, NOM = { pc: "PC", tel: "Telephone", mob: "Mobile" };
const MOB = "accueil recherche spawn gardien confirmation joueurs monde evenements distribution modules".split(" ");
const PC = "dashboard palette stats historique spawn distribution confirmation evenements saisons monde joueurs economie serveurs sauvegardes permissions securite console proprietaire studio developpeur raccourcis gardiens".split(" ");
const TOUT = [...PC.map(e => e + ":pc"), ...MOB.map(e => e + ":mob")];
const out = resolve(process.argv[2]); mkdirSync(out, { recursive: true });
const port = 9334, p = spawn(nav, ["--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files", `--remote-debugging-port=${port}`, `--user-data-dir=${mkdtempSync(join(tmpdir(), "mqa-"))}`, "about:blank"], { stdio: "ignore" });
const dodo = ms => new Promise(r => setTimeout(r, ms));
let cible; for (let i = 0; i < 60 && !cible; i++) { await dodo(500); try { cible = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type == "page"); } catch { } }
const ws = new WebSocket(cible.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
let n = 0; const att = new Map(), evt = new Map();
ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { att.get(d.id)(d.result ?? d.error); att.delete(d.id); } else evt.get(d.method)?.(d.params); };
const cmd = (method, params = {}) => new Promise(r => { att.set(++n, r); ws.send(JSON.stringify({ id: n, method, params })); });
await cmd("Page.enable");
for (const x of process.argv.slice(3).length ? process.argv.slice(3) : TOUT) {
  const [e, f] = x.split(":"), [width, height, deviceScaleFactor] = TAILLE[f];
  await cmd("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor, mobile: false });
  const charge = new Promise(r => evt.set("Page.loadEventFired", r));
  await cmd("Page.navigate", { url: `${pathToFileURL(join(ici, "index.html"))}?e=${e}&f=${f}` }); await charge;
  const r = await cmd("Runtime.evaluate", { awaitPromise: true, returnByValue: true, expression: `new Promise(r=>{const t=setInterval(()=>document.body.dataset.pret&&(clearInterval(t),r()),20)}).then(()=>Promise.all([...document.images].map(i=>i.decode().catch(()=>i.src)))).then(m=>{
    const c=[...document.querySelectorAll('.card,.body')].filter(q=>q.scrollHeight>q.clientHeight+3||q.scrollWidth>q.clientWidth+3).map(q=>(q.className||'')+' '+(q.scrollWidth-q.clientWidth)+'x'+(q.scrollHeight-q.clientHeight)+' '+q.textContent.trim().slice(0,30));
    return JSON.stringify({images:m.filter(Boolean),deborde:c.slice(0,6)})})` });
  const s = await cmd("Page.captureScreenshot", { format: "jpeg", quality: 92 });
  writeFileSync(join(out, f == "mob" ? `M${String(MOB.indexOf(e) + 1).padStart(2, "0")}_${e}_${NOM[f]}.jpg` : `${String(PC.indexOf(e) + 1).padStart(2, "0")}_${e}_${NOM[f]}.jpg`), Buffer.from(s.data, "base64"));
  console.log(x, r.result?.value ?? JSON.stringify(r));
}
await cmd("Browser.close"); p.kill(); process.exit(0);
