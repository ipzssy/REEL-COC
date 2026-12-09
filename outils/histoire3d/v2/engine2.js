// Moteur v2 — reproduit le style de la vidéo de référence (voir outils/histoire3d/adn/*.json)
import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
export { THREE };
export const W = 1080, H = 1920, FPS = 30;
export const SPEC = await (await fetch('../s'+(window.STORY||'1')+'/spec.json')).json();
await document.fonts.load('400 80px Lilita');
export const WORDS = SPEC.shots ? SPEC.shots.flatMap(s => s.words) : [];

const glc = document.createElement('canvas'); glc.width = W; glc.height = H;
export const renderer = new THREE.WebGLRenderer({ canvas: glc, antialias: true, preserveDrawingBuffer: true });
renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.05; renderer.outputColorSpace = THREE.SRGBColorSpace;
const out = document.createElement('canvas'); out.width = W; out.height = H; document.body.appendChild(out);
export const octx = out.getContext('2d');
export const scene = new THREE.Scene();
export const cam = new THREE.PerspectiveCamera(40, W / H, 0.05, 1200);
export const lerp = (a, b, t) => a + (b - a) * t, clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
export const ease = t => { t = clamp(t); return t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2; }, eo = t => 1 - Math.pow(1 - clamp(t), 3);
export const V = (x, y, z) => new THREE.Vector3(x, y, z);
let seed = 7; export const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647); export const setSeed = s => seed = s;

// ---------- light / sky ----------
function grad(stops) { const c = document.createElement('canvas'); c.width = 4; c.height = 512; const g = c.getContext('2d'); const gr = g.createLinearGradient(0, 0, 0, 512); stops.forEach(([o, col]) => gr.addColorStop(o, col)); g.fillStyle = gr; g.fillRect(0, 0, 4, 512); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t; }
export const SKY = { day: grad([[0, '#3d8ff0'], [.5, '#76b7f7'], [1, '#cfe9ff']]), dusk: grad([[0, '#5a6fcf'], [.55, '#e9a6b8'], [1, '#ffd4a0']]), night: grad([[0, '#1b2a6b'], [1, '#4b5fa8']]) };
scene.background = SKY.day; scene.fog = new THREE.Fog(0xcfe9ff, 120, 380);
export const hemi = new THREE.HemisphereLight(0xffffff, 0xbcd59a, 2.0); scene.add(hemi);
export const sun = new THREE.DirectionalLight(0xfff6e8, 2.3); sun.castShadow = true; sun.shadow.mapSize.set(2048, 2048);
Object.assign(sun.shadow.camera, { left: -30, right: 30, top: 30, bottom: -30, near: 1, far: 160 }); sun.shadow.bias = -0.0004; sun.shadow.radius = 4; scene.add(sun, sun.target);
export function aimSun(f, off = V(18, 40, 26)) { sun.position.copy(f).add(off); sun.target.position.copy(f); }
export function mode(m) {
  scene.background = SKY.day; scene.fog.color.set(0xcfe9ff); hemi.color.set(0xffffff); hemi.groundColor.set(0xbcd59a); hemi.intensity = 2.0; sun.color.set(0xfff6e8); sun.intensity = 2.3; renderer.toneMappingExposure = 1.0;
  if (m === 'indoor') { hemi.intensity = 2.3; sun.intensity = 1.2; }
  if (m === 'dusk') { scene.background = SKY.dusk; scene.fog.color.set(0xf2c0b0); hemi.color.set(0xffe2cc); hemi.intensity = 1.7; sun.color.set(0xffb27a); sun.intensity = 2.0; }
  if (m === 'night') { scene.background = SKY.night; scene.fog.color.set(0x3a4a88); hemi.color.set(0xaab8ff); hemi.groundColor.set(0x5a6490); hemi.intensity = 2.3; sun.color.set(0xc8d2ff); sun.intensity = 1.4; renderer.toneMappingExposure = 1.45; }
}

// ---------- primitives ----------
const MC = {}; export const M = (c, o = {}) => { const k = c + JSON.stringify(o); return MC[k] || (MC[k] = new THREE.MeshStandardMaterial({ color: c, roughness: .88, ...o })); };
const mat = m => typeof m === 'number' ? M(m) : m;
export function box(w, h, d, m, x = 0, y = 0, z = 0, p = scene, r = 0) { const g = r > 0 ? new RoundedBoxGeometry(w, h, d, 3, Math.min(r, w / 2, h / 2, d / 2)) : new THREE.BoxGeometry(w, h, d); const o = new THREE.Mesh(g, mat(m)); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; p.add(o); return o; }
export function cyl(rt, rb, h, m, x = 0, y = 0, z = 0, p = scene, seg = 20) { const o = new THREE.Mesh(new THREE.CylinderGeometry(rt, rb, h, seg), mat(m)); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; p.add(o); return o; }
export function sph(r, m, x = 0, y = 0, z = 0, p = scene, det = 2) { const o = new THREE.Mesh(new THREE.IcosahedronGeometry(r, det), mat(m)); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; p.add(o); return o; }
export function ctex(w, h, draw, rep) { const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; if (rep) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(rep[0], rep[1]); } return t; }
export function plane(w, h, m, x, y, z, p = scene, rx = 0, ry = 0) { const o = new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat(m)); o.position.set(x, y, z); o.rotation.set(rx, ry, 0); o.receiveShadow = true; p.add(o); return o; }
export function label(txt, w, h, o = {}, p = scene) { const t = ctex(o.cw || 512, o.ch || 128, (g, cw, ch) => { if (o.bg) { g.fillStyle = o.bg; g.fillRect(0, 0, cw, ch); } g.fillStyle = o.color || '#fff'; g.font = `${o.weight || 400} ${o.fs || 80}px ${o.font || 'Lilita'}`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(txt, cw / 2, ch / 2 + 4); }); return plane(w, h, new THREE.MeshStandardMaterial({ map: t, transparent: !o.bg, roughness: .8 }), 0, 0, 0, p); }
export const group = (x = 0, y = 0, z = 0, p = scene, ry = 0) => { const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.y = ry; p.add(g); return g; };

// ---------- textures ----------
const T = {
  grass: ctex(256, 256, (g) => { g.fillStyle = '#6cc63c'; g.fillRect(0, 0, 256, 256); for (let i = 0; i < 500; i++) { g.fillStyle = `rgba(${40 + rnd() * 40},${150 + rnd() * 60},${30},.25)`; g.fillRect(rnd() * 256, rnd() * 256, 3, 3); } }, [60, 60]),
  road: ctex(256, 256, (g) => { g.fillStyle = '#5b6068'; g.fillRect(0, 0, 256, 256); for (let i = 0; i < 900; i++) { g.fillStyle = `rgba(255,255,255,${rnd() * .05})`; g.fillRect(rnd() * 256, rnd() * 256, 2, 2); } }, [2, 30]),
  tiles: ctex(256, 256, (g) => { g.fillStyle = '#b9bcc2'; g.fillRect(0, 0, 256, 256); g.strokeStyle = '#9da1a8'; g.lineWidth = 3; for (let i = 0; i <= 4; i++) { g.beginPath(); g.moveTo(i * 64, 0); g.lineTo(i * 64, 256); g.stroke(); g.beginPath(); g.moveTo(0, i * 64); g.lineTo(256, i * 64); g.stroke(); } }, [4, 40]),
  pave: ctex(256, 256, (g) => { g.fillStyle = '#e3e0d8'; g.fillRect(0, 0, 256, 256); g.strokeStyle = '#cfcac0'; g.lineWidth = 2; for (let i = 0; i <= 8; i++) { g.beginPath(); g.moveTo(i * 32, 0); g.lineTo(i * 32, 256); g.stroke(); g.beginPath(); g.moveTo(0, i * 32); g.lineTo(256, i * 32); g.stroke(); } }, [12, 12]),
  brick: ctex(256, 256, (g) => { g.fillStyle = '#d8cfc3'; g.fillRect(0, 0, 256, 256); for (let r = 0; r < 16; r++) for (let c = 0; c < 9; c++) { g.fillStyle = ['#b84a32', '#c2543a', '#a9432d', '#bd5038'][(r * 7 + c * 3) % 4]; g.fillRect(c * 32 - (r % 2) * 16 + 1, r * 16 + 1, 30, 14); } }, [10, 3]),
  wood: ctex(256, 256, (g) => { for (let i = 0; i < 8; i++) { g.fillStyle = ['#b9824e', '#c48c55', '#ad7746', '#bf8851'][i % 4]; g.fillRect(0, i * 32, 256, 31); g.fillStyle = '#8f5f35'; g.fillRect(0, i * 32 + 31, 256, 1); g.fillRect((i * 97) % 256, i * 32, 2, 32); } }, [3, 3]),
  dock: ctex(256, 256, (g) => { for (let i = 0; i < 8; i++) { g.fillStyle = ['#a8784a', '#b5845a', '#9c6c40'][i % 3]; g.fillRect(i * 32, 0, 31, 256); g.fillStyle = '#6e4a2a'; g.fillRect(i * 32 + 31, 0, 1, 256); g.beginPath(); g.arc(i * 32 + 16, 40, 2, 0, 7); g.arc(i * 32 + 16, 216, 2, 0, 7); g.fill(); } }, [2, 4]),
  siding: (col) => ctex(256, 256, (g) => { g.fillStyle = col; g.fillRect(0, 0, 256, 256); g.fillStyle = 'rgba(0,0,0,.14)'; for (let y = 0; y < 256; y += 21) g.fillRect(0, y, 256, 3); g.fillStyle = 'rgba(255,255,255,.08)'; for (let y = 4; y < 256; y += 21) g.fillRect(0, y, 256, 2); }, [3, 3]),
};
export { T as TEX };

// ---------- low-poly tree (flat shaded, like reference) ----------
export const ALLTREES = [];
export function tree(x, z, s = 1, p = scene, col = 0x63c23f) {
  const g = group(x, 0, z, p); g.scale.setScalar(s);
  cyl(.22, .32, 3.2, 0x7a4b2a, 0, 1.6, 0, g, 7);
  const m = new THREE.MeshStandardMaterial({ color: col, roughness: .8, flatShading: true });
  const c = new THREE.Mesh(new THREE.IcosahedronGeometry(1.9, 1), m); c.position.set(0, 4.6, 0); c.scale.set(1, 1.08, 1); c.castShadow = c.receiveShadow = true; g.add(c); g.crown = c; g.wx = x; ALLTREES.push(g);
  return g;
}

// ================= SETS =================
const ground = plane(2000, 2000, new THREE.MeshStandardMaterial({ map: T.grass, roughness: .95 }), 0, 0, 0, scene, -Math.PI / 2);
// ---- 1) AVENUE haussmannienne (x=0, le long de z) + MAIRIE (z=-70)
export const AV = { x: 0, mairieZ: -70 };
function facadeTex(col, seed0) {
  return ctex(512, 1024, (g, w, h) => {
    g.fillStyle = col; g.fillRect(0, 0, w, h);
    g.fillStyle = 'rgba(0,0,0,.05)'; for (let y = 0; y < h; y += 24) g.fillRect(0, y, w, 2);
    // ground floor shop
    g.fillStyle = '#efe9dc'; g.fillRect(0, h - 200, w, 200);
    const aw = ['#2f6fb3', '#c0392b', '#2e8b57', '#7b4fa0'][seed0 % 4];
    for (let x = 0; x < w; x += 128) { g.fillStyle = '#3a4a5a'; g.fillRect(x + 14, h - 170, 100, 160); g.fillStyle = '#9fd0ee'; g.fillRect(x + 20, h - 164, 88, 110); }
    for (let x = 0; x < w; x += 32) { g.fillStyle = (x / 32) % 2 ? aw : '#ffffff'; g.fillRect(x, h - 215, 32, 40); }
    // floors
    for (let f = 0; f < 4; f++) { const y = h - 330 - f * 190; for (let x = 0; x < w; x += 128) {
      g.fillStyle = '#ffffff'; g.fillRect(x + 30, y, 68, 130); g.fillStyle = '#7fb6e6'; g.fillRect(x + 36, y + 6, 56, 118); g.fillStyle = '#ffffff'; g.fillRect(x + 62, y + 6, 4, 118); g.fillRect(x + 36, y + 50, 56, 4);
      g.fillStyle = '#2b2f36'; g.fillRect(x + 22, y + 104, 84, 6); for (let k = 0; k < 7; k++) g.fillRect(x + 24 + k * 12, y + 106, 3, 26); g.fillRect(x + 22, y + 130, 84, 4);
    } g.fillStyle = 'rgba(0,0,0,.08)'; g.fillRect(0, y + 146, w, 8); }
  });
}
const HAUSS = ['#f4e7cf', '#f6dcd2', '#f3e5b4', '#e9e3d6', '#f7d9b9'];
setSeed(5);
for (const side of [-1, 1]) for (let z = 40, k = 0; z > -60; z -= 10, k++) {
  const g = group(side * 13, 0, z - 5, scene, side > 0 ? -Math.PI / 2 : Math.PI / 2);
  const col = HAUSS[(k + (side > 0 ? 2 : 0)) % HAUSS.length]; const ft = facadeTex(col, k + (side > 0 ? 1 : 0));
  const wm = M(new THREE.Color(col).getHex());
  const b = new THREE.Mesh(new THREE.BoxGeometry(10, 16, 8), [wm, wm, wm, wm, new THREE.MeshStandardMaterial({ map: ft, roughness: .9 }), wm]); b.position.set(0, 8, 0); b.castShadow = b.receiveShadow = true; g.add(b);
  // mansard roof
  const r = new THREE.Mesh(new THREE.CylinderGeometry(3.2, 5.6, 3.2, 4, 1), M(0x6f7f96)); r.rotation.y = Math.PI / 4; r.scale.set(1.25, 1, 1); r.position.set(0, 17.6, 0); r.castShadow = true; g.add(r);
  for (let x = -3; x <= 3; x += 3) { box(1.1, 1.3, .8, 0xf1f1f1, x, 17.6, 3.3, g, .1); box(.7, .8, .1, 0x7fb6e6, x, 17.5, 3.72, g); }
  for (const x of [-4, 0, 4]) box(.9, 1.6, .9, 0xd08b6a, x, 19.6, -1, g, .05);
  if (k % 3 === 1) { const fl = group(4.6, 11, 4.3, g); cyl(.04, .04, 2.2, 0xdddddd, 0, 0, 0, fl, 6).rotation.z = -.8; const f = group(.9, .9, 0, fl); box(.4, .55, .02, 0x0055a4, -.4, 0, 0, f); box(.4, .55, .02, 0xffffff, 0, 0, 0, f); box(.4, .55, .02, 0xef4135, .4, 0, 0, f); }
}
box(9, .06, 130, new THREE.MeshStandardMaterial({ map: T.road, roughness: .9 }), 0, .03, -15);
for (let z = 45; z > -62; z -= 6) box(.25, .07, 2.6, 0xffffff, 0, .05, z);
for (const s of [-1, 1]) { box(4, .2, 130, new THREE.MeshStandardMaterial({ map: T.tiles, roughness: .9 }), s * 6.5, .1, -15); box(.25, .24, 130, 0xd5d5d0, s * 4.6, .12, -15); }
for (const s of [-1, 1]) for (let z = 38; z > -58; z -= 9) { tree(s * 6.3, z, .78); }
for (const s of [-1, 1]) for (let z = 33; z > -58; z -= 18) { cyl(.08, .11, 4.6, 0x2f4f3f, s * 5, 2.3, z, scene, 8); sph(.32, new THREE.MeshStandardMaterial({ color: 0xfff6d8, emissive: 0xffe2a0, emissiveIntensity: .3 }), s * 5, 4.75, z, scene, 1); }
// plaza + mairie
box(40, .08, 26, new THREE.MeshStandardMaterial({ map: T.pave, roughness: .9 }), 0, .04, AV.mairieZ + 8);
export const MAIRIE = group(0, 0, AV.mairieZ);
{
  const g = MAIRIE, wcol = 0xf5f2ea;
  box(30, 13, 10, wcol, 0, 6.5 + 1.6, -5, g, .1);
  for (let i = 0; i < 4; i++) box(18 - i * .01, .4, 3 - i * .6 + 3, 0xe6e2d8, 0, .2 + i * .4, 2.2 - i * .3, g);
  for (let i = -3; i <= 3; i++) { cyl(.55, .62, 9, 0xffffff, i * 2.4, 6.1, 1.2, g, 20); box(1.5, .5, 1.5, 0xeeeeee, i * 2.4, 1.85, 1.2, g); box(1.5, .5, 1.5, 0xeeeeee, i * 2.4, 10.8, 1.2, g); }
  box(18.5, 1.6, 3.2, wcol, 0, 11.8, 1.0, g, .05);
  const ped = new THREE.Shape(); ped.moveTo(-9.6, 0); ped.lineTo(9.6, 0); ped.lineTo(0, 3.4); ped.lineTo(-9.6, 0);
  const pg = new THREE.Mesh(new THREE.ExtrudeGeometry(ped, { depth: 3.2, bevelEnabled: false }), M(wcol)); pg.position.set(0, 12.6, -.6); pg.castShadow = true; g.add(pg);
  const fr = label('LIBERTÉ · ÉGALITÉ · FRATERNITÉ', 12, .8, { color: '#3c3c3c', fs: 52, cw: 1024, ch: 70, font: 'Inter', weight: 800 }, g); fr.position.set(0, 11.85, 2.62);
  const sg = label('MAIRIE', 6.4, 1.2, { bg: '#1f3f8f', color: '#ffffff', fs: 96, cw: 600, ch: 112 }, g); sg.position.set(0, 9.2, 1.95);
  for (let i = -2; i <= 2; i++) for (const y of [4, 8]) { const wdw = box(1.3, 2.6, .1, 0x2f62b8, i * 2.4 + (i >= 0 ? 1.2 : -1.2) * 0, y, -.02, g, .05); wdw.position.x = i * 2.4 + 1.2; if (i === 2) wdw.visible = false; }
  box(2.4, 3.6, .12, 0x6b4428, 0, 3.6, -.02, g, .05);
  box(3.2, 3.2, 3.2, wcol, 0, 16.4, -3, g, .1); const dome = sph(1.8, 0x5c74a8, 0, 18.4, -3, g, 3); dome.scale.y = .8;
  const ck = new THREE.Mesh(new THREE.CircleGeometry(1.15, 40), new THREE.MeshStandardMaterial({ map: ctex(256, 256, (c) => { c.fillStyle = '#fff'; c.beginPath(); c.arc(128, 128, 124, 0, 7); c.fill(); c.strokeStyle = '#222'; c.lineWidth = 10; c.stroke(); c.fillStyle = '#222'; for (let i = 0; i < 12; i++) { const a = i / 12 * 6.283; c.fillRect(128 + Math.sin(a) * 100 - 5, 128 - Math.cos(a) * 100 - 5, 10, 10); } c.lineWidth = 9; c.lineCap = 'round'; c.beginPath(); c.moveTo(128, 128); c.lineTo(128, 60); c.moveTo(128, 128); c.lineTo(175, 128); c.stroke(); }) })); ck.position.set(0, 16.4, -1.38); g.add(ck);
  cyl(.06, .06, 3.4, 0xdddddd, 0, 21.2, -3, g, 6); { const f = group(.85, 22.3, -3, g); box(.5, .8, .03, 0x0055a4, -.5, 0, 0, f); box(.5, .8, .03, 0xffffff, 0, 0, 0, f); box(.5, .8, .03, 0xef4135, .5, 0, 0, f); }
  for (const s of [-1, 1]) { cyl(.07, .07, 6, 0xdddddd, s * 11, 3, 4, g, 6); const f = group(s * 11 + .75, 5.4, 4, g); box(.5, .9, .03, 0x0055a4, -.5, 0, 0, f); box(.5, .9, .03, 0xffffff, 0, 0, 0, f); box(.5, .9, .03, 0xef4135, .5, 0, 0, f); }
}

// ---- 2) PAVILLONS (x = 200)
export const SUB = { x: 200 };
box(8, .06, 160, new THREE.MeshStandardMaterial({ map: T.road, roughness: .9 }), SUB.x, .03, 0);
for (const s of [-1, 1]) box(2.6, .16, 160, 0xd9d9d4, SUB.x + s * 5.3, .08, 0);
export const HOUSES = [];
export function house(side, z, o) {
  const g = group(SUB.x + side * 15, 0, z, scene, side > 0 ? -Math.PI / 2 : Math.PI / 2); // local +z faces the street
  const w = o.w || 9, d = 8, h = o.h || 6.2;
  const wall = o.siding ? new THREE.MeshStandardMaterial({ map: T.siding(o.wall), roughness: .9 }) : M(o.wall);
  box(w, h, d, wall, 0, h / 2, 0, g);
  const s = new THREE.Shape(); s.moveTo(-w / 2 - .6, 0); s.lineTo(w / 2 + .6, 0); s.lineTo(0, 3.2); s.lineTo(-w / 2 - .6, 0);
  const rg = new THREE.ExtrudeGeometry(s, { depth: d + 1, bevelEnabled: false }); rg.translate(0, 0, -(d + 1) / 2); const roof = new THREE.Mesh(rg, M(o.roof)); roof.position.y = h; roof.castShadow = true; g.add(roof);
  box(w + .3, .3, d + .3, 0xffffff, 0, h, 0, g);
  const dx = -w / 4; box(1.5, 2.7, .16, o.door || 0xc0392b, dx, 1.35 + .3, d / 2 + .04, g, .04); box(1.9, .12, .3, 0xffffff, dx, 3.06, d / 2 + .1, g); cyl(.07, .07, .08, 0xd4af37, dx + .5, 1.6, d / 2 + .16, g).rotation.x = Math.PI / 2;
  box(2.6, .3, 1.6, 0xd6d6d0, dx, .15, d / 2 + .8, g);
  const wins = [[w / 4 + .3, 2.3], [w / 4 + .3, h - 1.3], [dx, h - 1.3]];
  const W2 = wins.map(([x, y]) => window3d(x, y, d / 2 + .02, g, o.winCol || 0xffffff));
  const fz = 7.6; for (let x = -w / 2 - 2; x <= w / 2 + 2; x += .5) if (Math.abs(x - dx) > 1.1) box(.18, 1.1, .08, 0xffffff, x, .55, fz, g, .03);
  for (const y of [.38, .85]) { box((dx - 1.1) - (-w / 2 - 2), .1, .06, 0xffffff, ((-w / 2 - 2) + (dx - 1.1)) / 2, y, fz - .03, g); box((w / 2 + 2) - (dx + 1.1), .1, .06, 0xffffff, ((dx + 1.1) + (w / 2 + 2)) / 2, y, fz - .03, g); }
  box(1.6, .04, 3.2, 0xcfcfcf, dx, .03, 5.9, g);
  const H0 = { g, side, z, o, wins: W2, door: V(dx, 0, d / 2), w, d, h }; HOUSES.push(H0); return H0;
}
export function window3d(x, y, z, p, frame = 0xffffff, w = 1.6, h = 1.7, glass = 0x9fd3f5) {
  const g = group(x, y, z, p); box(w, h, .14, frame, 0, 0, 0, g, .03);
  box(w - .25, h - .25, .16, new THREE.MeshStandardMaterial({ color: glass, roughness: .12, metalness: .1 }), 0, 0, .02, g);
  box(.08, h - .25, .18, frame, 0, 0, .03, g); box(w - .25, .08, .18, frame, 0, 0, .03, g); box(w + .2, .12, .3, frame, 0, -h / 2 - .02, .1, g); return g;
}
const HP = [{ wall: '#2f4f9a', roof: 0x2d3340, siding: 1, door: 0xc0392b }, { wall: 0xe8d9b5, roof: 0x34495e, door: 0x2f62b8 }, { wall: 0xf2f2ee, roof: 0xb03a2e, door: 0x2e8b57 }, { wall: '#cfe3c8', roof: 0x5a6b7d, siding: 1, door: 0x8e44ad }, { wall: 0xf3d9c9, roof: 0x8e3b2e }];
setSeed(9);
for (const side of [-1, 1]) for (let z = -60, k = 0; z <= 70; z += 18, k++) house(side, z + (side > 0 ? 9 : 0), HP[(k + (side > 0 ? 2 : 0)) % HP.length]);
export const HERO = HOUSES.find(h => h.side < 0 && Math.abs(h.z - 12) < 2) || HOUSES[4];
for (const s of [-1, 1]) for (let z = -64; z <= 76; z += 18) tree(SUB.x + s * 8.6, z + (s > 0 ? 13 : 4), .8);
// wall clock on hero house
export const heroClock = (() => { const p = new THREE.Mesh(new THREE.CircleGeometry(.55, 36), new THREE.MeshStandardMaterial({ map: ctex(256, 256, (c) => { c.fillStyle = '#fff'; c.beginPath(); c.arc(128, 128, 122, 0, 7); c.fill(); c.strokeStyle = '#111'; c.lineWidth = 14; c.stroke(); c.fillStyle = '#111'; c.font = '700 30px Inter'; c.textAlign = 'center'; c.textBaseline = 'middle'; for (let i = 1; i <= 12; i++) { const a = i / 12 * 6.283; c.fillText(i, 128 + Math.sin(a) * 92, 128 - Math.cos(a) * 92); } }) })); HERO.g.add(p); p.position.set(HERO.door.x + 1.9, 2.6, HERO.d / 2 + .05); const hh = group(0, 0, .02, p), mh = group(0, 0, .03, p); box(.05, .28, .02, 0x111111, 0, .12, 0, hh); box(.04, .42, .02, 0x111111, 0, .19, 0, mh); return { p, hh, mh, set(h, m) { mh.rotation.z = -m / 60 * 6.283; hh.rotation.z = -(h % 12 + m / 60) / 12 * 6.283; } }; })();
// mailbox
export const MAILBOX = group(SUB.x - 9.4, 0, HERO.z + 5.6, scene, Math.PI / 2); cyl(.07, .07, 1.2, 0x6b4428, 0, .6, 0, MAILBOX, 6); box(.6, .5, .9, 0xf2c230, 0, 1.4, 0, MAILBOX, .2);

// ---- 3) CHAMBRE (x = -200) — mur du fond percé d'une fenêtre (cadre bleu, appui saumon côté rue, billes pastel)
export const ROOM = { x: -200 };
export const RWIN = { x: ROOM.x + 1.2, y: 3.4, z: -7 };
export const POT = group(RWIN.x + 1.2, 1.5, -6.55);
{
  const g = group(ROOM.x, 0, 0);
  box(14, .2, 14, new THREE.MeshStandardMaterial({ map: T.wood, roughness: .8 }), 0, .1, 0, g);
  const wall = M(0xf3e6c6);
  // back wall with opening x∈[-1.05,3.45], y∈[1.5,5.3]
  box(5.95, 7, .3, wall, -4.025, 3.5, -7, g); box(3.55, 7, .3, wall, 5.225, 3.5, -7, g); box(4.5, 1.5, .3, wall, 1.2, .75, -7, g); box(4.5, 1.7, .3, wall, 1.2, 6.15, -7, g);
  box(.3, 7, 14, wall, -7, 3.5, 0, g); box(.3, 7, 14, wall, 7, 3.5, 0, g); box(14, .3, 14, 0xfaf6ee, 0, 7, 0, g);
  for (const x of [-7, 7]) box(.32, .3, 14, 0xffffff, x * .99, .25, 0, g); box(14, .3, .32, 0xffffff, 0, .25, -6.82, g);
  cyl(2.2, 2.2, .05, 0x8ee0cf, 1.2, .23, 1.2, g, 40);
  box(3.4, .8, 5.4, 0xffffff, -4.9, .6, -3.6, g, .1); box(3.4, .4, 5.2, 0x7fdcc5, -4.9, 1.1, -3.5, g, .15); box(3.4, 1.6, .3, 0x8b5a2b, -4.9, 1.3, -6.3, g, .05); box(1.4, .35, 1, 0xffffff, -4.9, 1.45, -5.4, g, .15);
  box(.3, 2.8, 1.4, 0x6b4428, 6.82, 1.4, 3.6, g, .03); box(.32, 2.95, 1.6, 0xffffff, 6.86, 1.47, 3.6, g);
  box(2.6, .2, 1, 0xffffff, 4.4, 3.4, -6.6, g, .03); for (const [x, c] of [[3.5, 0xe74c3c], [4.1, 0x3498db], [4.7, 0xf1c40f], [5.2, 0x2ecc71]]) box(.4, .7, .6, c, x, 3.85, -6.6, g, .05);
  box(2.2, .12, 1.2, 0xc48c55, 3.8, 1.5, -1, g, .03); for (const [x, z] of [[2.9, -1.4], [4.7, -1.4], [2.9, -.6], [4.7, -.6]]) box(.12, 1.45, .12, 0x8b5a2b, x, .75, z, g);
  // outside facade of the room block (seen from the street side)
  box(14.2, 7.3, .1, 0xf3e6c6, 0, 3.6, -7.2, g).visible = false;
}
{
  const g = group(RWIN.x, RWIN.y, RWIN.z);
  plane(60, 30, new THREE.MeshBasicMaterial({ map: SKY.day, fog: false }), 0, 4, -16, g);
  const tg = tree(4, -8, 1.1, g); tg.position.y = -3.4;
  for (const [x, y, w, h] of [[0, 1.95, 4.8, .35], [0, -1.95, 4.8, .35], [-2.25, 0, .35, 4.2], [2.25, 0, .35, 4.2]]) box(w, h, .5, 0x2f62b8, x, y, 0, g, .04);
  box(.14, 3.6, .22, 0xffffff, 0, 0, 0, g); box(4.2, .14, .22, 0xffffff, 0, .3, 0, g);
  box(5.0, .3, .9, 0xf08a7a, 0, -2.2, -.55, g, .06);
  [0xffb3c7, 0xc9b3ff, 0xffe08a, 0xffffff, 0xffc29a, 0xb3e6ff, 0xffb3c7].forEach((c, i) => sph(.26, c, -1.9 + i * .63, -1.8, -.5 - (i % 2) * .18, g, 2));
  box(4.8, .18, .7, 0xffffff, 0, -2.0, .45, g, .04);
  // street-side ground
  box(30, .05, 20, new THREE.MeshStandardMaterial({ map: T.pave, roughness: .9 }), 0, -RWIN.y + .03, -11, g);
}
{ const g = POT; cyl(.32, .24, .5, 0xd0703c, 0, .25, 0, g, 16); cyl(.3, .3, .05, 0x4a2f1a, 0, .48, 0, g, 16);
  const st = group(0, .5, 0, g); POT.stem = st; cyl(.04, .04, 1, 0x3d9a3a, 0, .5, 0, st, 6); POT.head = group(0, 1, 0, st); sph(.22, 0xffd84a, 0, 0, 0, POT.head, 1); for (let i = 0; i < 6; i++) { const a = i / 6 * 6.283; sph(.16, 0xff6b8b, Math.cos(a) * .3, Math.sin(a) * .3, 0, POT.head, 1); }
  for (const s of [-1, 1]) { const lf = sph(.16, 0x4caf50, s * .16, .45, 0, st, 1); lf.scale.set(1.6, .5, 1); } }
export function potGrow(k) { POT.stem.scale.set(1, k, 1); POT.head.scale.setScalar(1 / Math.sqrt(k) * (1 + k * .08)); }
// ---- 4) RIVIÈRE + PONTON + PARC (x = 400)
export const RIV = { x: 400 };
export const water = plane(30, 200, new THREE.MeshStandardMaterial({ color: 0x3fb7e6, roughness: .15, metalness: .1, transparent: true, opacity: .95 }), RIV.x + 8, .12, 0, scene, -Math.PI / 2);
box(1.2, .5, 200, 0xc9b98f, RIV.x - 7.4, .1, 0);
{ const g = group(RIV.x - 6, 0, 0); box(12, .25, 3, new THREE.MeshStandardMaterial({ map: T.dock, roughness: .85 }), 5, .75, 0, g); for (const x of [0, 4, 8, 11.4]) for (const z of [-1.4, 1.4]) cyl(.18, .18, 1.6, 0x6e4a2a, x, .3, z, g, 8); }
for (let z = -40; z <= 40; z += 12) tree(RIV.x - 12, z, .9);
// sandbox
{ const g = group(RIV.x - 22, 0, 12); for (const [w, d, x, z] of [[5, .35, 0, -2.4], [5, .35, 0, 2.4], [.35, 5, -2.4, 0], [.35, 5, 2.4, 0]]) box(w, .5, d, 0xe0473c, x, .25, z, g, .05); box(4.6, .3, 4.6, 0xf0d69a, 0, .15, 0, g); box(3.6, .25, .9, 0x7a4b2a, 6, .55, 0, g, .05); }

// ---- 5) RUELLE de briques + VIEIL ARBRE (x = 600)
export const AL = { x: 600, treeZ: -60 };
box(4.4, .06, 90, new THREE.MeshStandardMaterial({ map: T.tiles, roughness: .9 }), AL.x, .03, -20);
box(.6, 4.2, 90, new THREE.MeshStandardMaterial({ map: T.brick, roughness: .95 }), AL.x - 2.5, 2.1, -20);
box(.6, 3.6, 90, 0xd9cdb8, AL.x + 2.5, 1.8, -20); box(.7, .3, 90, 0xcdbfa6, AL.x + 2.5, 3.75, -20); box(.7, .3, 90, 0x9a3b28, AL.x - 2.5, 4.35, -20);
for (let z = 15; z > -55; z -= 11) { cyl(.35, .3, .7, 0x4f6a5a, AL.x + 1.7, .35, z, scene, 12); sph(.45, 0x5cb84a, AL.x + 1.7, .95, z, scene, 1); }
for (let z = 8; z > -55; z -= 22) { cyl(.45, .4, 1.2, 0x8a8f96, AL.x - 1.8, .6, z, scene, 14); cyl(.48, .48, .1, 0x6b7077, AL.x - 1.8, 1.25, z, scene, 14); }
export const BIGTREE = group(AL.x, 0, AL.treeZ);
{
  const g = BIGTREE; const tr = new THREE.MeshStandardMaterial({ color: 0x7a4f2e, roughness: .95, flatShading: true });
  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(2.2, 3.0, 9, 14, 1, true), tr); trunk.position.y = 4.5; trunk.castShadow = true; g.add(trunk);
  cyl(2.2, 2.2, .3, 0x6a4326, 0, 9, 0, g, 14);
  const hole = new THREE.Mesh(new THREE.CircleGeometry(1.25, 24), new THREE.MeshBasicMaterial({ color: 0x1a0f08 })); hole.scale.y = 1.5; hole.position.set(0, 2.0, 2.86); g.add(hole);
  const inside = cyl(2.05, 2.85, 8.8, new THREE.MeshStandardMaterial({ color: 0x5a3820, side: THREE.BackSide, roughness: 1 }), 0, 4.45, 0, g, 14); inside.castShadow = false;
  box(4.4, .2, 4.4, 0x2a1a10, 0, .12, 0, g);
  for (let i = 0; i < 7; i++) { const a = i / 7 * 6.283; const r = box(2.4, .6, .9, 0x6e4529, Math.cos(a) * 3.2, .25, Math.sin(a) * 3.2, g, .2); r.rotation.y = -a; }
  const cm = new THREE.MeshStandardMaterial({ color: 0x4fae3a, flatShading: true, roughness: .85 });
  for (const [x, y, z, r] of [[0, 12, 0, 5.5], [-4, 10.5, 1, 3.8], [4, 10.8, -1, 3.8], [0, 10.4, 3.6, 3.4]]) { const c = new THREE.Mesh(new THREE.IcosahedronGeometry(r, 1), cm); c.position.set(x, y, z); c.castShadow = true; g.add(c); }
}

// ================= CHARACTERS (tête cylindrique arrondie, grands yeux) =================
const headGeo = (() => { const pts = []; const r = .5, h = .48, k = .1; pts.push(new THREE.Vector2(0, -h)); for (let i = 0; i <= 6; i++) { const a = -Math.PI / 2 + i / 6 * Math.PI / 2; pts.push(new THREE.Vector2(r - k + Math.cos(a) * k, -h + k + Math.sin(a) * k)); } for (let i = 0; i <= 6; i++) { const a = i / 6 * Math.PI / 2; pts.push(new THREE.Vector2(r - k + Math.cos(a) * k, h - k + Math.sin(a) * k)); } pts.push(new THREE.Vector2(0, h)); return new THREE.LatheGeometry(pts, 40); })();
const faceGeo = new THREE.CylinderGeometry(.503, .503, .78, 32, 1, true, -1.05, 2.1);
function drawFace(g, e, o) {
  const S = 512; g.clearRect(0, 0, S, S); const ink = '#2a1d18';
  const ex = [176, 336], ey = 250, big = ['surprised', 'scared', 'shock'].includes(e);
  if (o.freckles) { g.fillStyle = 'rgba(176,104,70,.6)'; for (const [x, y] of [[126, 330], [146, 340], [166, 330], [346, 330], [366, 340], [386, 330]]) { g.beginPath(); g.arc(x, y, 5, 0, 7); g.fill(); } }
  if (o.blush !== false) { g.fillStyle = 'rgba(255,120,130,.32)'; for (const x of [120, 392]) { g.beginPath(); g.ellipse(x, 318, 30, 16, 0, 0, 7); g.fill(); } }
  const closed = o.blink || ['joy', 'laugh', 'content'].includes(e);
  for (const [i, x] of ex.entries()) {
    if (closed) { g.strokeStyle = ink; g.lineWidth = 11; g.lineCap = 'round'; g.beginPath(); if (e === 'joy' || e === 'laugh') g.arc(x, ey + 14, 26, Math.PI * 1.15, Math.PI * 1.85); else if (e === 'content') g.arc(x, ey - 10, 24, Math.PI * .15, Math.PI * .85); else { g.moveTo(x - 26, ey + 4); g.lineTo(x + 26, ey + 4); } g.stroke(); continue; }
    const rx = big ? 42 : 36, ry = big ? 50 : 44; const lx = (o.look || 0) * 9, ly = (o.lookY || 0) * 8;
    g.fillStyle = '#ffffff'; g.beginPath(); g.ellipse(x, ey, rx, ry, 0, 0, 7); g.fill(); g.strokeStyle = 'rgba(40,25,20,.55)'; g.lineWidth = 3; g.stroke();
    const ir = big ? 22 : 27; g.fillStyle = o.iris || '#5a3a24'; g.beginPath(); g.arc(x + lx, ey + 6 + ly, ir, 0, 7); g.fill();
    g.fillStyle = '#120b08'; g.beginPath(); g.arc(x + lx, ey + 6 + ly, ir * .55, 0, 7); g.fill();
    g.fillStyle = '#fff'; g.beginPath(); g.arc(x + lx - 9, ey - 6 + ly, ir * .35, 0, 7); g.fill();
    if (e === 'bored' || e === 'smug') { g.save(); g.beginPath(); g.ellipse(x, ey, rx + 1, ry + 1, 0, 0, 7); g.clip(); g.fillStyle = o.skin; g.fillRect(x - rx - 4, ey - ry - 4, rx * 2 + 8, ry + 6); g.restore(); g.strokeStyle = ink; g.lineWidth = 8; g.beginPath(); g.moveTo(x - rx, ey + 2); g.lineTo(x + rx, ey + 2); g.stroke(); }
  }
  // brows
  g.strokeStyle = o.brow || '#3a2418'; g.lineWidth = 14; g.lineCap = 'round';
  const tilt = { angry: 1, determined: .6, worried: -1, sad: -.9, scared: -1, surprised: 0, shock: 0, bored: 0 }[e] || 0; const lift = big ? 18 : e === 'bored' ? -6 : 0;
  for (const [i, x] of ex.entries()) { const s = i ? -1 : 1; g.beginPath(); g.moveTo(x - 34, ey - 70 - lift + tilt * 12 * -s); g.quadraticCurveTo(x, ey - 82 - lift, x + 34, ey - 70 - lift + tilt * 12 * s); g.stroke(); }
  // mouth
  const my = 368, m = o.mouth || 0; g.lineCap = 'round';
  const openMouth = (w, h) => { g.fillStyle = '#6e1f2a'; g.beginPath(); g.ellipse(256, my, w, h, 0, 0, 7); g.fill(); g.fillStyle = '#ff7a8a'; g.beginPath(); g.ellipse(256, my + h * .5, w * .6, h * .4, 0, 0, Math.PI); g.fill(); };
  if (e === 'laugh') { g.fillStyle = '#6e1f2a'; g.beginPath(); g.arc(256, my - 16, 44, 0, Math.PI); g.fill(); g.fillStyle = '#ff7a8a'; g.beginPath(); g.ellipse(256, my + 14, 26, 10, 0, 0, 7); g.fill(); }
  else if (m > .12) openMouth(22, 8 + 22 * m);
  else if (big) openMouth(20, 28);
  else if (['happy', 'joy', 'smile', 'content', 'smug'].includes(e)) { g.strokeStyle = ink; g.lineWidth = 10; g.beginPath(); g.arc(256, my - 30, 38, Math.PI * .22, Math.PI * .78); g.stroke(); }
  else if (['sad', 'worried', 'scared'].includes(e)) { g.strokeStyle = ink; g.lineWidth = 9; g.beginPath(); if (e === 'worried' || e === 'scared') { g.moveTo(222, my + 4); for (let k = 0; k <= 4; k++) g.lineTo(222 + k * 17, my + (k % 2 ? -8 : 4)); } else g.arc(256, my + 28, 30, Math.PI * 1.22, Math.PI * 1.78); g.stroke(); }
  else if (e === 'angry') { g.strokeStyle = ink; g.lineWidth = 10; g.beginPath(); g.moveTo(226, my + 4); g.lineTo(286, my - 4); g.stroke(); }
  else { g.strokeStyle = ink; g.lineWidth = 9; g.beginPath(); g.moveTo(236, my); g.quadraticCurveTo(256, my + 6, 276, my); g.stroke(); }
  if (o.tear) { g.fillStyle = '#7cc8ff'; g.beginPath(); g.ellipse(ex[0] - 6, ey + 70, 10, 16, 0, 0, 7); g.fill(); g.beginPath(); g.ellipse(ex[1] + 6, ey + 74, 10, 16, 0, 0, 7); g.fill(); }
  if (o.sweat) { g.fillStyle = '#9ad9ff'; g.beginPath(); g.ellipse(430, 150, 14, 22, 0, 0, 7); g.fill(); }
}
export const chars = {};
const lighten = (c, k) => new THREE.Color(c).lerp(new THREE.Color(0xffffff), k).getHex(), darken = (c, k) => new THREE.Color(c).multiplyScalar(1 - k).getHex();
export function makeChar(name, o) {
  const root = group(); root.scale.setScalar(o.scale || 1); const body = group(0, 0, 0, root);
  const mats = []; const mk = c => { const m = new THREE.MeshStandardMaterial({ color: c, roughness: .82 }); mats.push(m); return m; };
  const skin = mk(o.skin), shirt = mk(o.shirt), pants = mk(o.pants), hairM = mk(o.hair ?? 0x4a2a1a), shoe = mk(0xf6f6f6), stripe = mk(0xd8343a);
  const limb = (x, y, arm) => { const p = group(x, y, 0, body);
    if (arm) { box(.5, .74, .54, o.short ? shirt : shirt, 0, -.37, 0, p, .1); box(.48, o.short ? .62 : .42, .52, o.short ? skin : shirt, 0, o.short ? -1.02 : -.92, 0, p, .1); box(.46, .3, .5, skin, 0, -1.22, 0, p, .12); if (o.short) p.children[1].material = skin; }
    else { box(.54, 1.08, .58, pants, 0, -.54, 0, p, .07); box(.58, .2, .68, shoe, 0, -1.06, .05, p, .07); box(.6, .06, .7, stripe, 0, -1.13, .05, p); }
    return p; };
  const legL = limb(-.28, 1.18), legR = limb(.28, 1.18);
  box(1.12, 1.18, .62, shirt, 0, 1.78, 0, body, .12);
  if (o.hoodie) { box(.74, .36, .05, mk(lighten(o.shirt, .22)), 0, 1.44, .31, body, .08); for (const s of [-1, 1]) box(.05, .34, .04, mk(0xffffff), s * .13, 2.12, .32, body, .02); cyl(.09, .09, .03, mk(0xf2d64b), .3, 2.08, .32, body, 20).rotation.x = Math.PI / 2; }
  if (o.vneck) box(.34, .22, .04, skin, 0, 2.3, .31, body, .02);
  if (o.uniform) { box(1.14, .12, .64, mk(0x1c1c1c), 0, 1.3, 0, body); for (let k = 0; k < 4; k++) cyl(.04, .04, .03, mk(0xf2d64b), 0, 2.15 - k * .22, .32, body, 10).rotation.x = Math.PI / 2; }
  if (o.stripes) for (let k = 0; k < 5; k++) box(.05, 1.16, .64, mk(o.stripes), -.4 + k * .2, 1.78, 0, body);
  if (o.jacket) for (const s of [-1, 1]) box(.42, 1.16, .05, mk(o.jacket), s * .36, 1.78, .31, body, .02);
  if (o.apron) box(.86, 1.0, .04, mk(0xfafafa), 0, 1.62, .32, body, .02);
  const armL = limb(-.82, 2.3, 1), armR = limb(.82, 2.3, 1);
  const neck = group(0, 2.36, 0, body);
  const head = new THREE.Mesh(headGeo, skin); head.position.y = .5; head.castShadow = true; neck.add(head);
  const fc = document.createElement('canvas'); fc.width = fc.height = 512; const ft = new THREE.CanvasTexture(fc); ft.colorSpace = THREE.SRGBColorSpace; ft.anisotropy = 8;
  const face = new THREE.Mesh(faceGeo, new THREE.MeshStandardMaterial({ map: ft, transparent: true, roughness: .7, depthWrite: false })); face.position.y = .5; neck.add(face);
  const hs = o.hairStyle, top = .98;
  const tuft = (x, y, z, s = 1, rx = 0, rz = 0) => { const b = box(.34 * s, .3 * s, .34 * s, hairM, x, y, z, neck, .12 * s); b.rotation.set(rx, 0, rz); return b; };
  if (hs === 'tufts') { box(1.04, .22, 1.0, hairM, 0, top - .02, -.02, neck, .1); box(1.04, .55, .3, hairM, 0, .78, -.38, neck, .1); for (const s of [-1, 1]) box(.18, .42, .7, hairM, s * .48, .8, -.12, neck, .08);
    setSeed(name.length * 13); for (const [x, z] of [[-.34, .28], [0, .34], [.34, .28], [-.38, -.05], [0, .02], [.38, -.05], [-.22, -.32], [.22, -.32]]) tuft(x, top + .14, z, 1.05, (rnd() - .5) * .5, (rnd() - .5) * .5); }
  if (hs === 'side') { box(1.06, .3, 1.02, hairM, 0, top, -.02, neck, .14); box(1.06, .6, .3, hairM, 0, .76, -.38, neck, .12); const f = box(.8, .26, .3, hairM, -.12, .95, .38, neck, .12); f.rotation.z = .22; for (const s of [-1, 1]) box(.16, .4, .7, hairM, s * .5, .8, -.1, neck, .06); }
  if (hs === 'short') { box(1.05, .26, 1.0, hairM, 0, top - .02, -.02, neck, .12); box(1.05, .55, .3, hairM, 0, .76, -.38, neck, .1); box(.98, .16, .3, hairM, 0, .95, .38, neck, .08); }
  if (hs === 'long') { box(1.08, .3, 1.04, hairM, 0, top, -.02, neck, .14); box(1.1, 1.15, .3, hairM, 0, .45, -.42, neck, .12); for (const s of [-1, 1]) box(.2, 1.0, .8, hairM, s * .52, .5, -.08, neck, .08); box(.98, .18, .3, hairM, 0, .97, .38, neck, .08); }
  if (hs === 'bun') { box(1.05, .26, 1.0, hairM, 0, top - .02, -.02, neck, .12); box(1.05, .55, .3, hairM, 0, .76, -.38, neck, .1); sph(.3, hairM, 0, 1.22, -.22, neck, 2); }
  if (hs === 'old') { for (const s of [-1, 1]) box(.14, .34, .7, hairM, s * .5, .62, -.06, neck, .06); box(1, .34, .2, hairM, 0, .62, -.45, neck, .06); }
  if (o.cap) { const cm = mk(o.cap); box(1.08, .32, 1.06, cm, 0, top + .04, -.02, neck, .16); box(.86, .07, .5, cm, 0, top - .08, .66, neck, .03); }
  if (o.tophat) { cyl(.42, .42, .8, mk(0x151515), 0, top + .42, 0, neck, 24); cyl(.68, .68, .06, mk(0x151515), 0, top + .04, 0, neck, 24); }
  if (o.glasses) for (const s of [-1, 1]) { const r = new THREE.Mesh(new THREE.TorusGeometry(.13, .025, 8, 24), M(0x222222)); r.position.set(s * .18, .55, .52); neck.add(r); }
  if (o.mustache) for (const s of [-1, 1]) { const m = box(.2, .07, .05, mk(o.mustache), s * .1, .43, .5, neck, .03); m.rotation.z = s * -.25; }
  if (o.beard) box(.9, .3, .1, mk(o.beard), 0, .12, .47, neck, .05);
  const c = { name, root, body, legL, legR, armL, armR, neck, face, fc, ft, o, mats, last: '', phase: Object.keys(chars).length * 1.7 };
  root.traverse(m => { if (m.isMesh && m !== face) m.castShadow = true; });
  chars[name] = c; return c;
}
export let TT = 0; export const setTT = t => TT = t;
export function pose(c, p = {}) {
  const r = c.root; r.visible = true; r.position.set(p.x ?? 0, p.y ?? 0, p.z ?? 0);
  let ry = p.ry ?? 0; if (ry === 'cam') ry = Math.atan2(cam.position.x - r.position.x, cam.position.z - r.position.z) + (p.ryo || 0);
  r.rotation.set(0, ry, 0);
  const T = TT + c.phase, run = p.run ? 1.6 : 1, ph = p.walk ?? 0, a = (p.amt ?? 0) * run, sw = Math.sin(ph) * a, idle = p.still ? 0 : 1, br = Math.sin(T * 2.1) * .5 + .5;
  const jump = p.jump ? Math.abs(Math.sin(T * p.jump)) : 0;
  const trem = p.tremble ? Math.sin(T * 60) * .06 : 0;
  c.legL.rotation.set(sw * .75 + (p.legL || 0) + trem, 0, jump * .15); c.legR.rotation.set(-sw * .75 + (p.legR || 0) - trem, 0, -jump * .15);
  const al = p.armL || [0, 0], ar = p.armR || [0, 0];
  c.armL.rotation.set(-sw * .7 + al[0] + Math.sin(T * 1.3) * .05 * idle, al[2] || 0, -.05 + al[1] - br * .03 * idle - jump * .9);
  c.armR.rotation.set(sw * .7 + ar[0] + Math.sin(T * 1.3 + 1) * .05 * idle, ar[2] || 0, .05 + ar[1] + br * .03 * idle + jump * .9);
  c.body.position.y = Math.abs(Math.sin(ph)) * .12 * a + (p.bob || 0) + br * .015 * idle + jump * (p.jumpH || .6);
  c.body.position.x = p.tremble ? Math.sin(T * 50) * .015 : 0;
  c.body.rotation.set((p.lean || 0) + Math.sin(ph * 2) * .03 * a, Math.sin(ph) * .08 * a, (p.tilt || 0) + Math.sin(T * .9) * .015 * idle);
  c.neck.rotation.set((p.hx || 0) + Math.sin(T * 1.1) * .03 * idle, (p.hy || 0) + Math.sin(T * .7) * .06 * idle, p.hz || 0);
  const blink = p.blink ?? (((T * 1.0) % 3.4) < .1);
  const mouth = p.talk ? Math.abs(Math.sin(T * 13)) * (Math.sin(T * 3.1) * .3 + .7) : (p.mouth || 0);
  const key = [p.e || 'neutral', blink, p.sweat, p.tear, p.look, p.lookY, Math.round(mouth * 4)].join();
  if (key !== c.last) { drawFace(c.fc.getContext('2d'), p.e || 'neutral', { blink, sweat: p.sweat, tear: p.tear, look: p.look, lookY: p.lookY, mouth, freckles: c.o.freckles, brow: c.o.brow, iris: c.o.iris, skin: '#' + new THREE.Color(c.o.skin).getHexString() }); c.ft.needsUpdate = true; c.last = key; }
}
export const wp = (c, part, x, y, z) => { c.root.updateWorldMatrix(true, true); return c[part].localToWorld(V(x, y, z)); };
export function sitPose(o) { return { legL: -1.5, legR: -1.5, y: (o.seat ?? .9) - 1.1, ...o }; }

// ---------- props ----------
export function bike(col = 0x2f62b8) { const g = group(); const tm = M(0x1a1a1a); for (const z of [-1.1, 1.1]) { const w = new THREE.Mesh(new THREE.TorusGeometry(.62, .07, 10, 30), tm); w.position.set(0, .66, z); w.rotation.y = Math.PI / 2; g.add(w); }
  const f = M(col); const bar = (a, b) => { const d = b.clone().sub(a); const m = cyl(.05, .05, d.length(), f, 0, 0, 0, g, 8); m.position.copy(a).add(b).multiplyScalar(.5); m.quaternion.setFromUnitVectors(V(0, 1, 0), d.normalize()); };
  bar(V(0, .66, -1.1), V(0, 1.2, -.1)); bar(V(0, 1.2, -.1), V(0, .66, .3)); bar(V(0, .66, .3), V(0, .66, -1.1)); bar(V(0, 1.2, -.1), V(0, 1.3, .9)); bar(V(0, 1.3, .9), V(0, .66, 1.1)); box(.25, .1, .5, 0x222222, 0, 1.32, -.2, g); bar(V(-.35, 1.45, .9), V(.35, 1.45, .9)); return g; }
export function cat(col = 0xf0a040) { const g = group(); const m = M(col); box(.9, .5, .5, m, 0, .3, 0, g, .18); const h = group(.55, .55, 0, g); box(.5, .44, .48, m, 0, 0, 0, h, .16); for (const s of [-1, 1]) { const e = new THREE.Mesh(new THREE.ConeGeometry(.1, .2, 4), m); e.position.set(0, .28, s * .14); h.add(e); } box(.05, .12, .14, 0xfff3e0, .25, -.1, 0, h, .02);
  const fc = ctex(128, 128, (c) => { c.strokeStyle = '#2a1d18'; c.lineWidth = 7; c.lineCap = 'round'; for (const x of [40, 88]) { c.beginPath(); c.moveTo(x - 12, 56); c.lineTo(x + 12, 52); c.stroke(); } c.fillStyle = '#ff8fa3'; c.beginPath(); c.arc(64, 74, 7, 0, 7); c.fill(); });
  const fp = plane(.46, .46, new THREE.MeshStandardMaterial({ map: fc, transparent: true }), .255, 0, 0, h, 0, Math.PI / 2); const t = box(.7, .12, .12, m, -.75, .25, 0, g, .05); t.rotation.z = .25; return g; }
export function ball() { return sph(.32, new THREE.MeshStandardMaterial({ map: ctex(128, 64, (c) => { c.fillStyle = '#fff'; c.fillRect(0, 0, 128, 64); c.fillStyle = '#222'; for (const [x, y] of [[20, 20], [64, 32], [108, 20], [40, 50], [90, 50]]) { c.beginPath(); c.arc(x, y, 9, 0, 7); c.fill(); } }) }), 0, 0, 0, scene, 2); }
export function flowerBed(x, z, p = scene, ry = 0) { const g = group(x, 0, z, p, ry); box(3.4, .5, 1, 0x6b4428, 0, .25, 0, g, .05); box(3.2, .1, .8, 0x4a2f1a, 0, .5, 0, g); [0xff6b8b, 0xffd84a, 0xb38bff, 0xff8a3d, 0xffffff, 0xff4d6d].forEach((c, i) => { cyl(.03, .03, .7, 0x3d9a3a, -1.3 + i * .52, .85, 0, g, 5); sph(.17, c, -1.3 + i * .52, 1.25, 0, g, 1); }); return g; }

// ---------- 2D FX overlay (drawn after render) ----------
export const proj = (v) => { const p = v.clone().project(cam); return [(p.x * .5 + .5) * W, (-p.y * .5 + .5) * H, p.z]; };
const FXQ = []; export const fx = (f) => FXQ.push(f);
function popS(age, d = .12) { return age < d * .5 ? lerp(.4, 1.15, age / (d * .5)) : age < d ? lerp(1.15, 1, (age - d * .5) / (d * .5)) : 1; }
export function ono(txt, x, y, rot, t0, T, size = 92) { const age = T - t0; if (age < 0) return; fx(() => { const s = popS(age); octx.save(); octx.translate(x, y); octx.rotate(rot); octx.scale(s, s); octx.font = `400 ${size}px Lilita`; octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round'; octx.lineWidth = size * .2; octx.strokeStyle = '#1b1b1b'; octx.fillStyle = 'rgba(0,0,0,.35)'; octx.fillText(txt, 6, 8); octx.strokeText(txt, 0, 0); octx.fillStyle = '#ffffff'; octx.fillText(txt, 0, 0); octx.restore(); }); }
export function bang(c, t0, T, col = '#e8343a') { const age = T - t0; if (age < 0) return; const [x, y] = proj(wp(c, 'neck', 0, 1.45, 0)); fx(() => { const s = popS(age); octx.save(); octx.translate(x, y - Math.sin(Math.min(age, .3) * 10) * 6); octx.scale(s, s); octx.font = '400 150px Lilita'; octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round'; octx.lineWidth = 20; octx.strokeStyle = '#fff'; octx.strokeText('!', 0, 0); octx.fillStyle = col; octx.fillText('!', 0, 0); octx.restore(); }); }
export function badge(txt, x, y, t0, T) { const age = T - t0; if (age < 0) return; fx(() => { const s = popS(age); octx.save(); octx.translate(x, y); octx.scale(s, s); const w = 250, h = 120; octx.fillStyle = '#ffffff'; rr(-w / 2 - 8, -h / 2 - 8, w + 16, h + 16, 30); octx.fill(); octx.fillStyle = '#1d2230'; rr(-w / 2, -h / 2, w, h, 24); octx.fill(); octx.font = '400 92px Lilita'; octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.fillStyle = '#ff3b4a'; octx.fillText(txt, 0, 6); octx.restore(); }); }
function rr(x, y, w, h, r) { octx.beginPath(); octx.moveTo(x + r, y); octx.arcTo(x + w, y, x + w, y + h, r); octx.arcTo(x + w, y + h, x, y + h, r); octx.arcTo(x, y + h, x, y, r); octx.arcTo(x, y, x + w, y, r); octx.closePath(); }
export function zzz(v, T) { const [x, y] = proj(v); fx(() => { octx.save(); octx.font = '400 80px Lilita'; octx.textAlign = 'center'; octx.lineJoin = 'round'; for (let i = 0; i < 3; i++) { const k = ((T * .8 + i / 3) % 1); octx.globalAlpha = Math.sin(k * Math.PI); const sz = .5 + i * .25; octx.font = `400 ${60 + i * 22}px Lilita`; octx.lineWidth = 8; octx.strokeStyle = '#2f62b8'; octx.strokeText('Z', x + i * 34, y - i * 70 - k * 30); octx.fillStyle = '#e8f3ff'; octx.fillText('Z', x + i * 34, y - i * 70 - k * 30); } octx.restore(); }); }
export function confetti(T, t0, n = 90) { const age = T - t0; if (age < 0) return; fx(() => { setSeed(77); for (let i = 0; i < n; i++) { const x = rnd() * W, sp = 300 + rnd() * 500, y = -50 + ((age * sp + rnd() * H) % (H + 100)), a = age * (2 + rnd() * 4) + rnd() * 6; octx.save(); octx.translate(x + Math.sin(age * 3 + i) * 30, y); octx.rotate(a); octx.fillStyle = ['#ff4d6d', '#ffd84a', '#4dc9ff', '#7cff6b', '#b38bff', '#ffffff'][i % 6]; octx.fillRect(-9, -5, 18, 10); octx.restore(); } }); }
export function speedLines(x0, y0, w, h, T, n = 7) { fx(() => { setSeed(31); octx.save(); octx.strokeStyle = 'rgba(255,255,255,.85)'; octx.lineCap = 'round'; for (let i = 0; i < n; i++) { const y = y0 + rnd() * h, l = 60 + rnd() * 160, x = x0 + ((T * 900 + rnd() * w) % w); octx.lineWidth = 3 + rnd() * 4; octx.beginPath(); octx.moveTo(x, y); octx.lineTo(x + l, y); octx.stroke(); } octx.restore(); }); }
export function shake(amp, T) { cam.position.x += Math.sin(T * 71) * amp; cam.position.y += Math.cos(T * 63) * amp; }

// ---------- captions (Lilita, jaune #EFF64F, contour noir, 1 mot, minuscules) ----------
function caption(T) {
  let wi = -1; for (let i = 0; i < WORDS.length; i++) if (T >= WORDS[i].t) wi = i; if (wi < 0) return;
  const w = WORDS[wi]; const nt = wi + 1 < WORDS.length ? WORDS[wi + 1].t : w.t + .6; if (T > Math.max(nt, w.t + .3) + .4) return;
  if (T < w.t + 1 / FPS && wi > 0) return; // 1 image vide entre deux mots (mesuré sur la référence)
  const age = T - w.t; const sc = age < .066 ? lerp(.88, 1.06, age / .066) : age < .133 ? lerp(1.06, 1, (age - .066) / .067) : 1;
  octx.save(); octx.translate(W / 2, H * .70); octx.scale(sc, sc);
  let fs = 70; octx.font = `400 ${fs}px Lilita`; while (octx.measureText(w.w).width > W * .82) { fs -= 4; octx.font = `400 ${fs}px Lilita`; }
  octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round';
  octx.lineWidth = fs * .22; octx.strokeStyle = '#000'; octx.strokeText(w.w, 0, 0); octx.fillStyle = '#eff64f'; octx.fillText(w.w, 0, 0);
  octx.restore();
}

// ---------- shot system: coupes calées sur les mots, push-in / pull-out comme la référence ----------
// shot: { at: wordIndex, cam:[x,y,z], look:[x,y,z], fov, move:'in'|'out'|'none'|'pan', amt, pan:[dx,dy,dz], f:(u,T,ctx)=>{} }
export function install(SHOTS, resetFn) {
  const starts = SHOTS.map((s, i) => i === 0 ? 0 : Math.max(0, (WORDS[s.at]?.t ?? 0) - 1 / FPS));
  window.SHOT_STARTS = starts;
  window.render = (f) => {
    const T = f / FPS; setTT(T);
    let i = 0; for (let k = 0; k < starts.length; k++) if (T >= starts[k]) i = k;
    const s0 = starts[i], s1 = i + 1 < starts.length ? starts[i + 1] : SPEC.dur, u = clamp((T - s0) / (s1 - s0)), S = SHOTS[i];
    for (let r = 0; r < 2; r++) {
      FXQ.length = 0; Object.values(chars).forEach(c => c.root.visible = false); resetFn && resetFn(T);
      mode(S.mode || 'day');
      const P = V(...S.cam), L = V(...S.look); if (S.pan) P.add(V(...S.pan).multiplyScalar(ease(u))); if (S.panL) L.add(V(...S.panL).multiplyScalar(ease(u)));
      const z = S.move === 'in' ? lerp(1, S.amt || 1.09, eo(u)) : S.move === 'out' ? lerp(S.amt || 1.1, 1, eo(u)) : 1;
      cam.position.copy(P); cam.fov = (S.fov || 40) / z; cam.updateProjectionMatrix(); cam.lookAt(L);
      aimSun(S.sun ? V(...S.sun) : L);
      S.f && S.f(u, T, { s0, s1, dur: s1 - s0 });
      cam.updateMatrixWorld();
    }
    renderer.render(scene, cam);
    octx.filter = 'saturate(1.24)'; octx.drawImage(glc, 0, 0); octx.filter = 'none';
    FXQ.forEach(fn => fn());
    const fa = clamp((T - (SPEC.dur - .5)) / .5); if (fa > 0) { octx.fillStyle = `rgba(0,0,0,${fa})`; octx.fillRect(0, 0, W, H); }
    caption(T);
    return out.toDataURL('image/jpeg', .93);
  };
  window.READY = true;
}
