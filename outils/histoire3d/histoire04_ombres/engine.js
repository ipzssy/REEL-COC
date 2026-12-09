import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';

export const W = 1080, H = 1920;
const SPEC = await (await fetch('spec.json')).json();
export { SPEC };
await document.fonts.load('900 90px Inter');
export const WORDS = SPEC.shots ? SPEC.shots.flatMap(s => s.words) : [];
export const STARTS = SPEC.shots ? SPEC.shots.map(s => s.start) : [0];

const glc = document.createElement('canvas'); glc.width = W; glc.height = H;
export const renderer = new THREE.WebGLRenderer({ canvas: glc, antialias: true, preserveDrawingBuffer: true });
renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.12; renderer.outputColorSpace = THREE.SRGBColorSpace;
const out = document.createElement('canvas'); out.width = W; out.height = H; document.body.appendChild(out);
const octx = out.getContext('2d');
export const scene = new THREE.Scene();
export const cam = new THREE.PerspectiveCamera(42, W / H, 0.05, 900);

let seed = 7; export const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647); export const setSeed = s => seed = s;
export const lerp = (a, b, t) => a + (b - a) * t;
export const clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
export const ease = t => { t = clamp(t); return t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2; };
export const eo = t => 1 - Math.pow(1 - clamp(t), 3);
export const V = (x, y, z) => new THREE.Vector3(x, y, z);

function gradTex(stops) { const c = document.createElement('canvas'); c.width = 2; c.height = 256; const g = c.getContext('2d'); const gr = g.createLinearGradient(0, 0, 0, 256); stops.forEach(([o, col]) => gr.addColorStop(o, col)); g.fillStyle = gr; g.fillRect(0, 0, 2, 256); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t; }
export const SKY = { day: gradTex([[0, '#5fb4f5'], [.55, '#a9dcff'], [1, '#e9f7ff']]), dusk: gradTex([[0, '#3b4f9e'], [.5, '#c98bb0'], [1, '#ffc58f']]), night: gradTex([[0, '#0b1030'], [1, '#25305e']]) };
scene.background = SKY.day; scene.fog = new THREE.Fog(0xdff2ff, 70, 220);
export const hemi = new THREE.HemisphereLight(0xeaf6ff, 0x9bb07a, 1.6); scene.add(hemi);
export const sun = new THREE.DirectionalLight(0xfff4e0, 2.6); sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048); Object.assign(sun.shadow.camera, { left: -30, right: 30, top: 30, bottom: -30, near: 1, far: 150 }); sun.shadow.bias = -0.0004; sun.shadow.normalBias = .02;
scene.add(sun); scene.add(sun.target);
export function aimSun(f, off = V(22, 45, 26)) { sun.position.copy(f).add(off); sun.target.position.copy(f); }

const MC = {};
export const M = (c, o = {}) => { const k = c + JSON.stringify(o); return MC[k] || (MC[k] = new THREE.MeshStandardMaterial({ color: c, roughness: .85, ...o })); };
const GC = {};
export function box(w, h, d, mat, x = 0, y = 0, z = 0, parent = scene, r = 0) {
  const k = [w, h, d, r].join(); const g = GC[k] || (GC[k] = r ? new RoundedBoxGeometry(w, h, d, 2, Math.min(r, w / 2 - .001, h / 2 - .001, d / 2 - .001)) : new THREE.BoxGeometry(w, h, d));
  const m = new THREE.Mesh(g, typeof mat === 'number' ? M(mat) : mat); m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; parent.add(m); return m;
}
export function cyl(rt, rb, h, mat, x, y, z, parent = scene, seg = 16) { const m = new THREE.Mesh(new THREE.CylinderGeometry(rt, rb, h, seg), typeof mat === 'number' ? M(mat) : mat); m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; parent.add(m); return m; }
export function sph(r, mat, x, y, z, parent = scene, det = 2) { const m = new THREE.Mesh(new THREE.IcosahedronGeometry(r, det), typeof mat === 'number' ? M(mat) : mat); m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; parent.add(m); return m; }
export function canvasTex(w, h, draw) { const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; return t; }
export function textPlane(txt, w, h, opt = {}, parent = scene) {
  const t = canvasTex(opt.cw || 512, opt.ch || 128, (g, cw, ch) => { if (opt.bg) { g.fillStyle = opt.bg; g.fillRect(0, 0, cw, ch); } g.fillStyle = opt.color || '#fff'; g.font = `${opt.weight || 800} ${opt.fs || 80}px Inter`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(txt, cw / 2, ch / 2 + 4); });
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshStandardMaterial({ map: t, transparent: !opt.bg, roughness: .8 })); parent.add(m); return m;
}

// ================= SUBURB =================
const ground = new THREE.Mesh(new THREE.PlaneGeometry(600, 600), M(0x86c95a)); ground.rotation.x = -Math.PI / 2; ground.receiveShadow = true; scene.add(ground);
box(8, .06, 200, 0x4a4f57, 0, .03, 0);
for (let z = -96; z < 100; z += 6) box(.22, .07, 2.6, 0xffffff, 0, .045, z);
for (const s of [-1, 1]) { box(3, .18, 200, 0xd8d8d2, s * 5.5, .09, 0); for (let z = -99; z < 100; z += 1.5) box(1.45, .19, .04, 0xc4c4bd, s * 5.5, .1, z); }
function gable(w, d, h, col, x, y, z, parent = scene, ry = 0) {
  const s = new THREE.Shape(); s.moveTo(-w / 2 - .4, 0); s.lineTo(w / 2 + .4, 0); s.lineTo(0, h); s.lineTo(-w / 2 - .4, 0);
  const g = new THREE.ExtrudeGeometry(s, { depth: d + .8, bevelEnabled: false }); g.translate(0, 0, -(d + .8) / 2);
  const m = new THREE.Mesh(g, M(col)); m.position.set(x, y, z); m.rotation.y = ry; m.castShadow = m.receiveShadow = true; parent.add(m); return m;
}
export function windowAt(x, y, z, ry, parent = scene, glow = false) {
  const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.y = ry; parent.add(g);
  box(1.4, 1.5, .12, 0xffffff, 0, 0, 0, g, .03); box(1.15, 1.25, .14, new THREE.MeshStandardMaterial({ color: 0x9fd3f5, roughness: .15, metalness: .1, emissive: glow ? 0xffd38a : 0, emissiveIntensity: glow ? 1 : 0 }), 0, 0, .02, g);
  box(.08, 1.25, .16, 0xffffff, 0, 0, .03, g); box(1.15, .08, .16, 0xffffff, 0, 0, .03, g); return g;
}
export const HOUSES = [];
export function house(side, z, o) {
  const g = new THREE.Group(); g.position.set(side * 14, 0, z); g.rotation.y = side > 0 ? -Math.PI / 2 : Math.PI / 2; scene.add(g);
  // local: +z faces the street
  const w = o.w || 8, d = 7, h = o.h || 4.6;
  box(w, h, d, o.wall, 0, h / 2, 0, g, .05);
  if (o.siding) for (let y = .4; y < h; y += .45) box(w + .04, .05, d + .04, new THREE.Color(o.wall).multiplyScalar(.85).getHex(), 0, y, 0, g);
  gable(w, d, 2.4, o.roof, 0, h, 0, g);
  box(w + .2, .25, d + .2, 0xf4f4f4, 0, h, 0, g);
  const door = box(1.3, 2.4, .14, o.door || 0x2d6a4f, -w / 4, 1.2, d / 2 + .02, g, .03); cyl(.06, .06, .05, 0xd4af37, -w / 4 + .45, 1.2, d / 2 + .12, g).rotation.x = Math.PI / 2;
  box(1.9, .25, 1.2, 0xbfbfbf, -w / 4, .12, d / 2 + .6, g);
  windowAt(w / 4 + .2, 2.1, d / 2 + .02, 0, g); if (h > 4) windowAt(-w / 4, h - .9 > 3.6 ? 3.9 : 3.6, d / 2 + .02, 0, g); windowAt(w / 4 + .2, 3.9, d / 2 + .02, 0, g);
  // picket fence along front of lot (toward street)
  const fz = 6.3; for (let x = -w / 2 - 1.5; x <= w / 2 + 1.5; x += .45) if (Math.abs(x + w / 4) > .9) box(.16, 1.0, .08, 0xffffff, x, .5, fz, g, .02);
  for (const y of [.35, .8]) { box(w / 4 + 1.5 - .9 + w / 2, .1, .06, 0xffffff, (-w / 2 - 1.5 + (-w / 4 - .9)) / 2, y, fz - .02, g); box(w / 2 + 1.5 - (-w / 4 + .9), .1, .06, 0xffffff, ((-w / 4 + .9) + w / 2 + 1.5) / 2, y, fz - .02, g); }
  box(1.4, .04, 2.6, 0xcfcfcf, -w / 4, .03, 4.9, g);
  if (o.tree) tree(side * (14 + (o.tree * 6)), z + 4.2, 1);
  HOUSES.push({ g, side, z, o }); return g;
}
export function tree(x, z, s = 1, col = 0x5cb85c) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.scale.setScalar(s); scene.add(g);
  cyl(.28, .38, 3.4, 0x8b5a2b, 0, 1.7, 0, g, 8);
  for (const [a, b, c, r] of [[0, 4.6, 0, 1.9], [1.2, 4.1, .4, 1.4], [-1.1, 4.2, -.3, 1.4], [.2, 5.7, .2, 1.4], [-.4, 4.0, 1.1, 1.2]]) sph(r, new THREE.Color(col).offsetHSL(0, 0, (rnd() - .5) * .06).getHex(), a, b, c, g, 1);
  return g;
}
const PAL = [{ wall: 0xf3e6c8, roof: 0xc0392b }, { wall: 0xcde8d2, roof: 0x5a6b7d }, { wall: 0x2f4f9a, roof: 0x2b2f3a, siding: 1, door: 0xc0392b }, { wall: 0xf7d6d0, roof: 0x8e3b2e }, { wall: 0xe8eef7, roof: 0x34495e, siding: 1 }, { wall: 0xfff1b8, roof: 0xb03a2e }, { wall: 0xd7ecf7, roof: 0x7b3f2a }];
setSeed(3);
for (const side of [-1, 1]) for (let z = -54; z <= 90; z += 16) house(side, z + (side > 0 ? 6 : 0), { ...PAL[Math.floor(rnd() * PAL.length)], tree: rnd() > .4 ? 1 : 0, h: rnd() > .5 ? 4.6 : 5.6 });
for (const side of [-1, 1]) for (let z = -60; z <= 96; z += 16) tree(side * 7.6, z + (side > 0 ? 12 : 4), .8 + rnd() * .2);
// street lamps
export const lampHeads = [];
for (const side of [-1, 1]) for (let z = -60; z <= 96; z += 24) { cyl(.07, .1, 4.4, 0x2b2b2b, side * 4.4, 2.2, z, scene, 8); const h = box(.4, .5, .4, new THREE.MeshStandardMaterial({ color: 0xfff6d8, emissive: 0xffd27a, emissiveIntensity: .05 }), side * 4.4, 4.55, z); lampHeads.push(h); box(.55, .12, .55, 0x2b2b2b, side * 4.4, 4.86, z); }
// town hall at end of street (faces +z)
export const MAIRIE_Z = -78;
{
  const g = new THREE.Group(); g.position.set(0, 0, MAIRIE_Z); scene.add(g);
  box(26, 9, 10, 0xf6efe0, 0, 4.5, -5, g, .05); box(8, 15, 8, 0xf6efe0, 0, 7.5, -4, g, .05);
  gable(26, 10, 2.6, 0x3c4d63, 0, 9, -5, g); const tw = new THREE.Mesh(new THREE.ConeGeometry(4.6, 4, 4), M(0x3c4d63)); tw.position.set(0, 17, -4); tw.rotation.y = Math.PI / 4; g.add(tw);
  const clock = cyl(1.6, 1.6, .2, new THREE.MeshStandardMaterial({ map: canvasTex(256, 256, (c) => { c.fillStyle = '#fffaf0'; c.beginPath(); c.arc(128, 128, 124, 0, 7); c.fill(); c.strokeStyle = '#333'; c.lineWidth = 12; c.stroke(); for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; c.fillStyle = '#333'; c.fillRect(128 + Math.cos(a) * 100 - 5, 128 + Math.sin(a) * 100 - 5, 10, 10); } c.lineWidth = 10; c.beginPath(); c.moveTo(128, 128); c.lineTo(128, 52); c.moveTo(128, 128); c.lineTo(176, 150); c.stroke(); }) }), 0, 12.3, 0.05, g, 32); clock.rotation.x = Math.PI / 2;
  const sign = textPlane('MAIRIE', 6, 1, { color: '#2b3a55', fs: 90, cw: 600, ch: 100 }, g); sign.position.set(0, 7.6, .02);
  for (let i = -3; i <= 3; i++) if (i) windowAt(i * 3.4, 3, .02, 0, g);
  for (let i = -3; i <= 3; i++) if (i) windowAt(i * 3.4, 6.4, .02, 0, g);
  box(2.4, 3.4, .2, 0x6b4226, 0, 1.7, .05, g);
  for (const s of [-1, 1]) { cyl(.06, .06, 5, 0xdddddd, s * 5, 2.5, 2, g, 6); const fl = new THREE.Group(); fl.position.set(s * 5 + .6, 4.4, 2); g.add(fl); box(.4, .7, .03, 0x0055a4, -.4, 0, 0, fl); box(.4, .7, .03, 0xffffff, 0, 0, 0, fl); box(.4, .7, .03, 0xef4135, .4, 0, 0, fl); }
}

// ================= CHARACTERS (Roblox-like) =================
function faceDraw(g, e, o) {
  g.clearRect(0, 0, 256, 256);
  const ink = '#2a2422', ex = [88, 168], ey = 112;
  if (o.freckles) { g.fillStyle = 'rgba(170,95,60,.55)'; for (const [x, y] of [[66, 150], [80, 158], [94, 150], [162, 150], [176, 158], [190, 150]]) { g.beginPath(); g.arc(x, y, 4, 0, 7); g.fill(); } }
  g.fillStyle = 'rgba(255,120,120,.28)'; for (const x of [62, 194]) { g.beginPath(); g.ellipse(x, 150, 17, 10, 0, 0, 7); g.fill(); }
  const big = e === 'surprised' || e === 'scared';
  if (o.blink || e === 'joy') { g.strokeStyle = ink; g.lineWidth = 8; g.lineCap = 'round'; for (const x of ex) { g.beginPath(); if (e === 'joy') g.arc(x, ey + 6, 13, Math.PI * 1.15, Math.PI * 1.85); else { g.moveTo(x - 13, ey + 2); g.lineTo(x + 13, ey + 2); } g.stroke(); } }
  else for (const x of ex) {
    const rx = big ? 15 : 12, ry = big ? 19 : 16; const lx = (o.look || 0) * 5, ly = (o.lookY || 0) * 5;
    if (big) { g.fillStyle = '#fff'; g.beginPath(); g.ellipse(x, ey, rx + 7, ry + 7, 0, 0, 7); g.fill(); g.strokeStyle = ink; g.lineWidth = 3; g.stroke(); }
    g.fillStyle = ink; g.beginPath(); g.ellipse(x + lx, ey + ly, rx * (big ? .6 : 1), ry * (big ? .6 : 1), 0, 0, 7); g.fill();
    g.fillStyle = '#fff'; g.beginPath(); g.arc(x + lx - 4, ey + ly - 6, big ? 3 : 4.5, 0, 7); g.fill();
  }
  // brows
  g.strokeStyle = o.brow || '#3b2a20'; g.lineWidth = o.thickBrow ? 10 : 7; g.lineCap = 'round';
  const bt = { angry: [.35, -1], determined: [.25, -1], sad: [-.3, 1], scared: [-.35, 1], surprised: [0, 0], worried: [-.3, 1] }[e] || [0, 0];
  for (const [i, x] of ex.entries()) { const s = i ? -1 : 1; g.beginPath(); g.moveTo(x - 16, ey - 34 - (e === 'surprised' || e === 'scared' ? 10 : 0) - bt[0] * 12 * s * -1 * (bt[1] || 1) * 0 + (bt[0] > 0 ? (s > 0 ? -2 : 10) : bt[0] < 0 ? (s > 0 ? 10 : -2) : 0)); g.lineTo(x + 16, ey - 34 - (e === 'surprised' || e === 'scared' ? 10 : 0) + (bt[0] > 0 ? (s > 0 ? 10 : -2) : bt[0] < 0 ? (s > 0 ? -2 : 10) : 0)); g.stroke(); }
  if (o.tear) { g.fillStyle = '#7cc8ff'; g.beginPath(); g.ellipse(ex[0] - 2, ey + 34, 6, 10, 0, 0, 7); g.fill(); }
  if (o.sweat) { g.fillStyle = '#9ad9ff'; g.beginPath(); g.ellipse(208, 70, 8, 12, 0, 0, 7); g.fill(); }
  // mouth
  g.strokeStyle = ink; g.fillStyle = '#7a2e2e'; g.lineWidth = 7; g.lineCap = 'round'; const my = 176; const m = o.mouth || 0;
  if (m > .15 || e === 'talk') { g.beginPath(); g.ellipse(128, my, 15, 4 + 12 * Math.max(m, .3), 0, 0, 7); g.fill(); }
  else if (e === 'happy' || e === 'joy' || e === 'smile' || e === 'smug') { g.beginPath(); g.arc(128, my - 14, 20, Math.PI * .2, Math.PI * .8); g.stroke(); }
  else if (e === 'sad' || e === 'worried') { g.beginPath(); g.arc(128, my + 14, 16, Math.PI * 1.2, Math.PI * 1.8); g.stroke(); }
  else if (e === 'surprised' || e === 'scared') { g.beginPath(); g.ellipse(128, my, 11, 15, 0, 0, 7); g.fill(); }
  else if (e === 'angry') { g.beginPath(); g.moveTo(110, my + 2); g.lineTo(146, my - 2); g.stroke(); }
  else { g.beginPath(); g.moveTo(114, my); g.lineTo(142, my); g.stroke(); }
}
export const chars = {};
export function makeChar(name, o) {
  const root = new THREE.Group(); scene.add(root); root.scale.setScalar(o.scale || 1);
  const body = new THREE.Group(); root.add(body);
  const mats = []; const mk = (c) => { const m = new THREE.MeshStandardMaterial({ color: c, roughness: .8 }); m.userData.base = new THREE.Color(c); mats.push(m); return m; };
  const skin = mk(o.skin), shirt = mk(o.shirt), pants = mk(o.pants), shoe = mk(o.shoe || 0xf2f2f2), hairM = mk(o.hair || 0x4a2c1a);
  const limb = (x, y, arm) => {
    const p = new THREE.Group(); p.position.set(x, y, 0); body.add(p);
    if (arm) { box(.5, .62, .52, o.sleeve === 'skin' ? skin : shirt, 0, -.31, 0, p, .06); box(.48, .5, .5, o.longSleeve ? shirt : skin, 0, -.86, 0, p, .07); }
    else { box(.54, 1.12, .56, pants, 0, -.56, 0, p, .05); box(.56, .16, .62, shoe, 0, -1.08, .04, p, .05); }
    return p;
  };
  const legL = limb(-.28, 1.16), legR = limb(.28, 1.16);
  box(1.12, 1.16, .58, shirt, 0, 1.74, 0, body, .07);
  if (o.hoodie) { box(.9, .3, .05, mk(new THREE.Color(o.shirt).multiplyScalar(.88).getHex()), 0, 1.36, .3, body, .02); for (const s of [-1, 1]) box(.05, .3, .04, mk(0xffffff), s * .13, 2.08, .3, body); }
  if (o.apron) box(.9, 1.0, .04, mk(0xfafafa), 0, 1.6, .31, body, .02);
  if (o.jacket) { for (const s of [-1, 1]) box(.42, 1.14, .04, mk(o.jacket), s * .36, 1.74, .3, body, .02); }
  if (o.vest) box(1.14, .7, .6, mk(o.vest), 0, 1.95, 0, body, .05);
  const armL = limb(-.82, 2.28, 1), armR = limb(.82, 2.28, 1);
  const neck = new THREE.Group(); neck.position.set(0, 2.32, 0); body.add(neck);
  box(.86, .86, .8, skin, 0, .44, 0, neck, .18);
  const fc = document.createElement('canvas'); fc.width = fc.height = 256; const ft = new THREE.CanvasTexture(fc); ft.colorSpace = THREE.SRGBColorSpace;
  const face = new THREE.Mesh(new THREE.PlaneGeometry(.78, .78), new THREE.MeshStandardMaterial({ map: ft, transparent: true, roughness: .7 })); face.position.set(0, .44, .405); neck.add(face);
  const hs = o.hairStyle, hy = .9;
  if (hs === 'curly') { box(.94, .2, .88, hairM, 0, hy - .02, -.02, neck, .06); for (const [x, z] of [[-.3, -.25], [0, -.3], [.3, -.25], [-.32, .1], [0, .05], [.32, .1], [-.16, .3], [.16, .3]]) { const b = box(.3, .26, .3, hairM, x, hy + .12, z, neck, .1); b.rotation.set(rnd() * .4, rnd(), rnd() * .4); } box(.94, .5, .2, hairM, 0, .66, -.36, neck, .05); }
  if (hs === 'short') { box(.94, .24, .9, hairM, 0, hy, -.02, neck, .08); box(.94, .48, .2, hairM, 0, .66, -.36, neck, .05); box(.9, .14, .2, hairM, 0, .86, .34, neck, .05); }
  if (hs === 'side') { box(.94, .26, .9, hairM, 0, hy, -.02, neck, .08); box(.94, .5, .2, hairM, 0, .66, -.36, neck, .05); const f = box(.7, .2, .24, hairM, -.1, .84, .36, neck, .06); f.rotation.z = .2; }
  if (hs === 'long') { box(.96, .26, .92, hairM, 0, hy, -.02, neck, .08); box(.98, 1.0, .24, hairM, 0, .45, -.38, neck, .06); for (const s of [-1, 1]) box(.16, .9, .7, hairM, s * .47, .48, -.06, neck, .05); box(.9, .14, .2, hairM, 0, .87, .34, neck, .05); }
  if (hs === 'bun') { box(.94, .24, .9, hairM, 0, hy, -.02, neck, .08); box(.94, .5, .2, hairM, 0, .66, -.36, neck, .05); sph(.26, hairM, 0, 1.12, -.2, neck, 1); }
  if (hs === 'old') { for (const s of [-1, 1]) box(.1, .3, .58, hairM, s * .45, .52, -.08, neck, .04); box(.9, .3, .12, hairM, 0, .52, -.42, neck, .04); }
  if (o.cap) { box(.96, .24, .92, mk(o.cap), 0, hy + .02, -.02, neck, .1); box(.7, .06, .4, mk(o.cap), 0, hy - .08, .58, neck, .03); }
  if (o.beard) box(.86, .3, .1, mk(o.beard), 0, .12, .4, neck, .05);
  if (o.mustache) box(.4, .08, .05, mk(o.mustache), 0, .3, .42, neck, .03);
  if (o.glasses) for (const s of [-1, 1]) { const r = new THREE.Mesh(new THREE.TorusGeometry(.12, .02, 6, 16), M(0x222222)); r.position.set(s * .17, .5, .42); neck.add(r); }
  const c = { name, root, body, legL, legR, armL, armR, neck, face, fc, ft, o, mats, last: '', phase: Object.keys(chars).length * 1.7 };
  chars[name] = c; return c;
}
export let TT = 0; export const setTT = t => TT = t;
export function pose(c, p = {}) {
  const r = c.root; r.visible = true; r.position.set(p.x ?? 0, p.y ?? 0, p.z ?? 0);
  let ry = p.ry ?? 0; if (ry === 'cam') ry = Math.atan2(cam.position.x - r.position.x, cam.position.z - r.position.z) + (p.ryo || 0);
  r.rotation.set(0, ry, 0);
  const T = TT + c.phase, ph = p.walk ?? 0, a = p.amt ?? 0, sw = Math.sin(ph) * a; const idle = p.still ? 0 : 1; const br = Math.sin(T * 2.1) * .5 + .5;
  c.legL.rotation.set(sw * .7 + (p.legL || 0), 0, 0); c.legR.rotation.set(-sw * .7 + (p.legR || 0), 0, 0);
  const al = p.armL || [0, 0], ar = p.armR || [0, 0];
  c.armL.rotation.set(-sw * .6 + al[0] + Math.sin(T * 1.3) * .04 * idle, al[2] || 0, -.06 + al[1] - br * .03 * idle); c.armR.rotation.set(sw * .6 + ar[0] + Math.sin(T * 1.3 + 1) * .04 * idle, ar[2] || 0, .06 + ar[1] + br * .03 * idle);
  c.body.position.y = Math.abs(Math.sin(ph)) * .1 * a + (p.bob || 0) + br * .012 * idle;
  c.body.rotation.set((p.lean || 0) + Math.sin(ph * 2) * .03 * a, Math.sin(ph) * .07 * a, (p.tilt || 0) + Math.sin(T * .9) * .015 * idle);
  c.neck.rotation.set((p.hx || 0) + Math.sin(T * 1.1) * .025 * idle, (p.hy || 0) + Math.sin(T * .7) * .05 * idle, p.hz || 0);
  const blink = p.blink ?? (((T * 1.0) % 3.4) < .11);
  const key = [p.e || 'neutral', blink, p.sweat, p.tear, p.look, p.lookY, Math.round((p.mouth || 0) * 4)].join();
  if (key !== c.last) { faceDraw(c.fc.getContext('2d'), p.e || 'neutral', { blink, sweat: p.sweat, tear: p.tear, look: p.look, lookY: p.lookY, mouth: p.mouth, freckles: c.o.freckles, brow: c.o.brow, thickBrow: c.o.thickBrow }); c.ft.needsUpdate = true; c.last = key; }
}
export const talk = T => Math.abs(Math.sin(T * 13)) * (Math.sin(T * 3.1) * .3 + .7);
export const wp = (c, part, x, y, z) => { c.root.updateWorldMatrix(true, true); return c[part].localToWorld(V(x, y, z)); };
export const hold = (c, part, prop, x = 0, y = -1.12, z = .1) => { prop.visible = true; prop.position.copy(wp(c, part, x, y, z)); };
export const CAMT = { t: new THREE.Vector3(), fov: 42 };
export function camAt(p, t, fov = 42) { cam.position.copy(p); cam.fov = fov; cam.updateProjectionMatrix(); cam.lookAt(t); CAMT.t.copy(t); CAMT.fov = fov; }
export function sitPose(o) { return { legL: -1.5, legR: -1.5, y: (o.seat ?? .9) - 1.05, ...o }; }

// ---------- modes ----------
export const FX = { flash: 0, sepia: 0, dark: 0 };
export function mode(m) {
  scene.background = SKY.day; scene.fog.color.set(0xdff2ff); scene.fog.near = 70; scene.fog.far = 220;
  hemi.color.set(0xeaf6ff); hemi.groundColor.set(0x9bb07a); hemi.intensity = 1.6; sun.color.set(0xfff4e0); sun.intensity = 2.6; renderer.toneMappingExposure = 1.12;
  lampHeads.forEach(h => h.material.emissiveIntensity = .05);
  if (m === 'dusk') { scene.background = SKY.dusk; scene.fog.color.set(0xe7b9a6); hemi.color.set(0xffd2b8); hemi.intensity = 1.1; sun.color.set(0xffa36b); sun.intensity = 2.0; }
  if (m === 'night') { scene.background = SKY.night; scene.fog.color.set(0x1a2246); scene.fog.near = 30; scene.fog.far = 120; hemi.color.set(0x8fa2ff); hemi.groundColor.set(0x202838); hemi.intensity = .55; sun.color.set(0xa9b8ff); sun.intensity = .5; lampHeads.forEach(h => h.material.emissiveIntensity = 3); }
  if (m === 'indoor') { hemi.intensity = 1.3; sun.intensity = .0; }
}

// ---------- captions (small white, black outline) ----------
function caption(T) {
  let wi = -1; for (let i = 0; i < WORDS.length; i++) if (T >= WORDS[i].t) wi = i; if (wi < 0) return;
  const w = WORDS[wi]; const nt = wi + 1 < WORDS.length ? WORDS[wi + 1].t : w.t + 1.0; if (T > Math.max(nt, w.t + .45) + .5) return;
  const age = T - w.t; const sc = age < .06 ? lerp(.85, 1.06, age / .06) : age < .12 ? lerp(1.06, 1, (age - .06) / .06) : 1;
  octx.save(); octx.translate(W / 2, H * .69); octx.scale(sc, sc);
  let fs = 84; octx.font = `800 ${fs}px Inter`; while (octx.measureText(w.w).width > W * .8) { fs -= 4; octx.font = `800 ${fs}px Inter`; }
  octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round';
  octx.lineWidth = 14; octx.strokeStyle = '#000'; octx.strokeText(w.w, 0, 0); octx.fillStyle = '#fff'; octx.fillText(w.w, 0, 0);
  octx.restore();
}
export function install(SH, resetFn) {
  window.render = (f) => {
    const T = f / SPEC.fps; setTT(T);
    let i = 0; for (let k = 0; k < STARTS.length; k++) if (T >= STARTS[k]) i = k;
    const s0 = STARTS[i], s1 = i + 1 < STARTS.length ? STARTS[i + 1] : SPEC.dur; const u = clamp((T - s0) / (s1 - s0));
    for (let r = 0; r < 2; r++) { Object.values(chars).forEach(c => c.root.visible = false); FX.flash = 0; FX.sepia = 0; resetFn && resetFn(); SH[i](u, T); }
    // rhythm cuts: split each shot into ~1.5 s segments, alternate framings (zoom only: no clipping)
    if (!SH[i].noCut) { const n = Math.max(1, Math.round((s1 - s0) / 1.5)); const k = Math.min(n - 1, Math.floor(u * n)); const v = k % 3;
      if (v) { const z = v === 1 ? .68 : .8, side = v === 1 ? 1 : -1; cam.fov = CAMT.fov * z; cam.updateProjectionMatrix();
        const right = new THREE.Vector3().setFromMatrixColumn(cam.matrixWorld, 0); const d = cam.position.distanceTo(CAMT.t);
        cam.lookAt(CAMT.t.clone().addScaledVector(right, side * d * .035).add(new THREE.Vector3(0, d * .02, 0))); } }
    renderer.render(scene, cam);
    octx.filter = FX.sepia ? 'sepia(.7) contrast(1.05)' : 'none'; octx.drawImage(glc, 0, 0); octx.filter = 'none';
    if (FX.flash) { octx.fillStyle = `rgba(255,255,255,${FX.flash})`; octx.fillRect(0, 0, W, H); }
    const fi = 1 - clamp(T / .3); const fo = clamp((T - (SPEC.dur - .8)) / .8); const fa = Math.max(fi, fo); if (fa > 0) { octx.fillStyle = `rgba(0,0,0,${fa})`; octx.fillRect(0, 0, W, H); }
    caption(T);
    return out.toDataURL('image/jpeg', .93);
  };
  window.READY = true;
}
export { THREE };
