// Rendu des maquettes V2 « Royaume draconique » dans un navigateur SANS fenêtre (rien ne s'affiche à l'écran).
// Usage : node tools/maquettes_v2/rendre.mjs <dossier>
import { spawn } from "node:child_process";
import { existsSync, mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
const ici = dirname(fileURLToPath(import.meta.url));
const nav = ["C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", "C:/Program Files/Google/Chrome/Application/chrome.exe"].find(existsSync);
const TAILLE = { pc: [1600, 900, 1], tel: [844, 390, 2], grand: [1600, 1000, 1] };
const ORD = { hud: 1, inventaire: 2, boutique: 3, ameliorations: 4, rebirth: 5, icones: 6, charte: 7, structures: 8 };
// maquettes complémentaires : node rendre.mjs <dossier> complementaires [écran]  → PNG « RC_xx_<écran>_PC|Tel.png »
const COMPL = ["lezards", "roll", "incubateurs", "eclosion", "fusion", "mutation", "grimoire", "index", "bases", "arene", "classements", "evenements", "amis", "pass", "secrets", "parametres", "assistance"];
const MODE_C = process.argv[3] === "complementaires";
const SEUL = MODE_C ? process.argv[4] : process.argv[3];
const LISTE = [];
if (MODE_C) for (const e of COMPL) LISTE.push([e, "pc"], [e, "tel"]);
else {
for (const e of ["hud", "inventaire", "boutique", "ameliorations", "rebirth"]) LISTE.push([e, "pc"], [e, "tel"]);
LISTE.push(["icones", "grand"], ["charte", "pc"], ["structures", "grand"]);
}
const out = resolve(process.argv[2]); mkdirSync(out, { recursive: true });
const port = 9342, p = spawn(nav, ["--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files", `--remote-debugging-port=${port}`, `--user-data-dir=${mkdtempSync(join(tmpdir(), "mq2-"))}`, "about:blank"], { stdio: "ignore" });
const dodo = ms => new Promise(r => setTimeout(r, ms));
let cible; for (let i = 0; i < 60 && !cible; i++) { await dodo(500); try { cible = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type == "page"); } catch { } }
const ws = new WebSocket(cible.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
let n = 0; const att = new Map(), evt = new Map();
ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { att.get(d.id)(d.result ?? d.error); att.delete(d.id); } else evt.get(d.method)?.(d.params); };
const cmd = (method, params = {}) => new Promise(r => { att.set(++n, r); ws.send(JSON.stringify({ id: n, method, params })); });
await cmd("Page.enable");
await cmd("Runtime.enable"); const erreurs = []; evt.set("Runtime.exceptionThrown", x => erreurs.push(x.exceptionDetails.exception?.description?.slice(0, 160)));
for (const [e, f] of LISTE) {
  if (SEUL && SEUL !== e) continue;
  const [width, height, deviceScaleFactor] = TAILLE[f];
  await cmd("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor, mobile: false });
  const charge = new Promise(r => evt.set("Page.loadEventFired", r));
  await cmd("Page.navigate", { url: `${pathToFileURL(join(ici, "index.html"))}?e=${e}&f=${f}` }); await charge;
  // contrôle automatique : textes coupés ou débordants
  const r = await cmd("Runtime.evaluate", { awaitPromise: true, returnByValue: true, expression: `new Promise(r=>{let k=0;const t=setInterval(()=>(document.body.dataset.pret||++k>250)&&(clearInterval(t),r()),20)}).then(()=>{
    const c=[...document.querySelectorAll('.nomC,.btn,.plaque,.onglet,.badgeMut')].filter(q=>q.scrollWidth>q.clientWidth+2).map(q=>q.className+': '+q.textContent.trim().slice(0,28));
    const hors=[...document.querySelectorAll('.int .btn,.int .carte')].filter(q=>{const b=q.getBoundingClientRect(),k=q.closest('.int').getBoundingClientRect();return b.bottom>k.bottom+1||b.right>k.right+1}).map(q=>'hors cadre: '+q.textContent.trim().slice(0,28));
    const img=[...document.images].filter(i=>!i.naturalWidth).map(i=>i.src.slice(-40));
    return JSON.stringify({coupes:c.slice(0,8),hors:hors.slice(0,6),images:img})})` });
  if (MODE_C) { // contrôles supplémentaires des maquettes complémentaires (n'existent pas pour les 13 maquettes d'origine)
    const r2 = await cmd("Runtime.evaluate", { returnByValue: true, expression: `(()=>{const MIN=${f === "tel" ? 11 : 13};
      const feuilles=[...document.querySelectorAll('#ecran *')].filter(q=>!q.closest('svg')&&!q.closest('.pied')&&[...q.childNodes].some(n=>n.nodeType==3&&n.textContent.trim()));
      const petits=feuilles.map(q=>{const r=q.getBoundingClientRect(),k=q.offsetWidth?r.width/q.offsetWidth:1;return [parseFloat(getComputedStyle(q).fontSize)*k,q.textContent.trim().slice(0,26)]}).filter(([p])=>p<MIN-0.25).map(([p,t])=>p.toFixed(1)+'px '+t);
      const coupes=feuilles.filter(q=>getComputedStyle(q).overflow!='visible'&&q.scrollWidth>q.clientWidth+2).map(q=>'coupé: '+q.textContent.trim().slice(0,26));
      const ecran=document.getElementById('ecran').getBoundingClientRect();
      const hors=[...document.querySelectorAll('.int .boite,.int .seg,.int .onglet')].filter(q=>{const b=q.getBoundingClientRect(),k=q.closest('.int').getBoundingClientRect();return b.bottom>k.bottom+1||b.right>k.right+1||b.left<k.left-1}).map(q=>'hors cadre: '+q.textContent.trim().slice(0,26));
      const horsEcran=feuilles.filter(q=>{const b=q.getBoundingClientRect();return b.width&&(b.right>ecran.right+1||b.bottom>ecran.bottom+1||b.left<-1||b.top<-1)}).map(q=>'hors écran: '+q.textContent.trim().slice(0,26));
      return JSON.stringify({petits:petits.slice(0,8),coupes2:coupes.slice(0,8),hors2:[...hors,...horsEcran].slice(0,8)})})()` });
    r.result.value = r.result.value.slice(0, -1) + "," + r2.result.value.slice(1);
  }
  const s = await cmd("Page.captureScreenshot", MODE_C ? { format: "png" } : { format: "jpeg", quality: 90 });
  const fic = MODE_C ? `RC_${String(COMPL.indexOf(e) + 1).padStart(2, "0")}_${e}_${f === "tel" ? "Tel" : "PC"}.png`
    : `RD_${ORD[e]}_${e}_${f === "tel" ? "Telephone" : f === "grand" ? "Planche" : "PC"}.jpg`;
  writeFileSync(join(out, fic), Buffer.from(s.data, "base64"));
  console.log(fic, r.result?.value ?? JSON.stringify(r), erreurs.splice(0).join(' | '));
}
await cmd("Browser.close"); await dodo(500); try { p.kill(); } catch { } process.exit(0);
