import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';

const W = 1080, H = 1920;
const SPEC = await (await fetch('spec.json')).json();
await new FontFace('Lucky', 'url(Luckiest.ttf)').load().then(f => document.fonts.add(f));
const WORDS = SPEC.words;
const SHOT_AT = [0, 15, 23, 27, 33, 38, 50, 56, 66, 73, 81, 97, 109, 116, 123, 135, 149, 160, 172, 180, 185, 193, 204, 209, 220, 233, 239, 252, 260, 274, 281, 291, 299, 311, 319, 329, 341];
const STARTS = SHOT_AT.map((i, k) => k === 0 ? 0 : Math.max(0, WORDS[i].t - 0.1));

// ---------- renderer ----------
const glc = document.createElement('canvas'); glc.width = W; glc.height = H;
const renderer = new THREE.WebGLRenderer({ canvas: glc, antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(1); renderer.setSize(W, H, false);
renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.outputColorSpace = THREE.SRGBColorSpace;
const out = document.createElement('canvas'); out.width = W; out.height = H; document.body.appendChild(out);
const octx = out.getContext('2d');
const scene = new THREE.Scene();
const cam = new THREE.PerspectiveCamera(42, W / H, 0.05, 700);

let seed = 7; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
const lerp = (a, b, t) => a + (b - a) * t;
const clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
const ease = t => { t = clamp(t); return t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2; };
const eo = t => 1 - Math.pow(1 - clamp(t), 3);
const V = (x, y, z) => new THREE.Vector3(x, y, z);
const VL = (a, b, t) => a.clone().lerp(b, t);

function gradTex(stops) {
  const c = document.createElement('canvas'); c.width = 16; c.height = 512; const g = c.getContext('2d');
  const gr = g.createLinearGradient(0, 0, 0, 512); stops.forEach(([o, col]) => gr.addColorStop(o, col));
  g.fillStyle = gr; g.fillRect(0, 0, 16, 512); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
const SKY = { day: gradTex([[0, '#3d86e0'], [1, '#cfe7ff']]), morning: gradTex([[0, '#6a8fd6'], [.6, '#f7c79b'], [1, '#ffe2b8']]), dark: gradTex([[0, '#06070c'], [1, '#10131c']]) };
scene.background = SKY.day; scene.fog = new THREE.Fog(0xcfe7ff, 60, 200);

const hemi = new THREE.HemisphereLight(0xdcefff, 0x8a8070, 1.2); scene.add(hemi);
const sun = new THREE.DirectionalLight(0xfff1dc, 2.5); sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048); sun.shadow.bias = -0.0004; sun.shadow.normalBias = 0.03;
Object.assign(sun.shadow.camera, { left: -24, right: 24, top: 24, bottom: -24, near: 1, far: 180 });
scene.add(sun, sun.target);
function aimSun(f, off = V(26, 50, 18)) { sun.position.copy(f).add(off); sun.target.position.copy(f); }

const MC = {};
const M = (c, o = {}) => { const k = c + JSON.stringify(o); return MC[k] || (MC[k] = new THREE.MeshStandardMaterial({ color: c, roughness: .82, metalness: 0, ...o })); };
const GC = {};
function box(w, h, d, mat, x = 0, y = 0, z = 0, parent = scene, r = 0) {
  const k = [w, h, d, r].join(); const g = GC[k] || (GC[k] = r ? new RoundedBoxGeometry(w, h, d, 3, r) : new THREE.BoxGeometry(w, h, d));
  const m = new THREE.Mesh(g, typeof mat === 'number' ? M(mat) : mat); m.position.set(x, y, z);
  m.castShadow = m.receiveShadow = true; parent.add(m); return m;
}
function cyl(rt, rb, h, mat, x, y, z, parent = scene, seg = 16) { const m = new THREE.Mesh(new THREE.CylinderGeometry(rt, rb, h, seg), typeof mat === 'number' ? M(mat) : mat); m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; parent.add(m); return m; }
function sph(r, mat, x, y, z, parent = scene, det = 1) { const m = new THREE.Mesh(new THREE.IcosahedronGeometry(r, det), typeof mat === 'number' ? M(mat, { flatShading: true }) : mat); m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; parent.add(m); return m; }
function canvasTex(w, h, draw) { const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; return t; }
function textPlane(txt, w, h, opt = {}, parent = scene) {
  const t = canvasTex(opt.cw || 512, opt.ch || 128, (g, cw, ch) => {
    if (opt.bg) { g.fillStyle = opt.bg; g.fillRect(0, 0, cw, ch); }
    g.fillStyle = opt.color || '#fff'; g.font = `${opt.fs || 80}px ${opt.font || 'Lucky'}`; g.textAlign = 'center'; g.textBaseline = 'middle';
    if (opt.stroke) { g.lineWidth = opt.sw || 8; g.strokeStyle = opt.stroke; g.strokeText(txt, cw / 2, ch / 2 + 4); }
    g.fillText(txt, cw / 2, ch / 2 + 4);
  });
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshStandardMaterial({ map: t, transparent: !opt.bg, roughness: .8, emissive: opt.glow ? 0xffffff : 0, emissiveMap: opt.glow ? t : null, emissiveIntensity: opt.glow || 0 }));
  parent.add(m); return m;
}
// instanced batches of unit boxes
const BATCH = {};
function bbox(w, h, d, col, x, y, z, emiss) { const k = col + '|' + (emiss || ''); (BATCH[k] || (BATCH[k] = [])).push([w, h, d, x, y, z]); }
function flushBatches(parent = scene) {
  const g = new THREE.BoxGeometry(1, 1, 1); const mm = new THREE.Matrix4();
  for (const k in BATCH) {
    const [col, em] = k.split('|'); const L = BATCH[k];
    const mat = em ? new THREE.MeshStandardMaterial({ color: +col, emissive: +em, emissiveIntensity: 0, roughness: .3 }) : M(+col);
    const im = new THREE.InstancedMesh(g, mat, L.length); im.castShadow = im.receiveShadow = true;
    L.forEach((b, i) => { mm.makeScale(b[0], b[1], b[2]).setPosition(b[3], b[4], b[5]); im.setMatrixAt(i, mm); });
    parent.add(im); if (em) winGlow.push(mat);
    delete BATCH[k];
  }
}
const winGlow = [];

// ============ STREET (Haussmann) ============
const ground = new THREE.Mesh(new THREE.PlaneGeometry(400, 400), M(0x8a8f86)); ground.rotation.x = -Math.PI / 2; ground.receiveShadow = true; scene.add(ground);
box(8, .06, 160, 0x41444b, 0, .03, 5);
for (let z = -70; z < 85; z += 6) box(.2, .07, 2.6, 0xeeeeee, 0, .04, z);
for (const s of [-1, 1]) { box(3.6, .2, 160, 0xd9d2c3, s * 5.8, .1, 5); box(.25, .24, 160, 0xb3ab9c, s * 4.05, .12, 5); }
// crosswalk near bakery
for (let x = -3.5; x <= 3.5; x += 1) box(.6, .075, 3, 0xf2f2f2, x, .045, 6);
const STONE = 0xeee2c6, STONE2 = 0xe3d4b2, SLATE = 0x5f6c7d, IRON = 0x24282e;
function haussmann(side, z0, len, floors, shop) {
  const fx = side * 7.6, sgn = -side; // facade plane x, normal direction sign (toward street)
  const depth = 10, cx = fx + side * depth / 2, Ht = 4 + floors * 3.1;
  bbox(depth, Ht, len, STONE, cx, Ht / 2, z0);
  // ground floor rustication lines
  for (let y = .8; y < 4; y += .8) bbox(.08, .06, len, STONE2, fx + sgn * .04, y, z0);
  // cornice
  bbox(.5, .3, len, STONE2, fx + sgn * .2, 4.0, z0); bbox(.6, .35, len, STONE2, fx + sgn * .25, Ht, z0);
  const nw = Math.max(2, Math.round(len / 3.1));
  for (let f = 0; f < floors; f++) {
    const y = 4 + f * 3.1 + 1.5;
    for (let i = 0; i < nw; i++) {
      const z = z0 - len / 2 + (i + .5) * len / nw;
      bbox(.14, 2.3, 1.3, 0xffffff, fx + sgn * .06, y, z);
      bbox(.16, 2.1, 1.1, 0x5f7f99, fx + sgn * .08, y, z, 0xffc070);
      bbox(.2, .25, 1.6, STONE2, fx + sgn * .1, y + 1.3, z);
      if (f === 0 || f === 3) { bbox(.8, .1, 1.6, IRON, fx + sgn * .45, y - 1.05, z); bbox(.06, .7, 1.6, IRON, fx + sgn * .82, y - .7, z); for (let k = -3; k <= 3; k++) bbox(.04, .7, .04, IRON, fx + sgn * .82, y - .7, z + k * .22); }
    }
    if (f === 0 || f === 3) { bbox(.08, .12, len, IRON, fx + sgn * .84, 4 + f * 3.1 + .82, z0); }
  }
  // mansard
  const m = new THREE.Mesh(new THREE.BoxGeometry(depth * .9, 3.2, len), M(SLATE)); m.position.set(cx + sgn * .6, Ht + 1.6, z0); m.castShadow = true; scene.add(m);
  const slope = new THREE.Mesh(new THREE.BoxGeometry(.4, 3.6, len), M(SLATE)); slope.position.set(fx + sgn * -.6, Ht + 1.5, z0); slope.rotation.z = side * -.28; scene.add(slope);
  for (let i = 0; i < nw; i++) { const z = z0 - len / 2 + (i + .5) * len / nw; bbox(1.2, 1.6, 1.1, 0xeeeeee, fx + side * .55, Ht + 1.3, z); bbox(.1, 1.2, .8, 0x4c6580, fx + side * -.08, Ht + 1.2, z, 0xffc070); }
  for (let i = 0; i < 3; i++) bbox(.8, 1.6, .9, 0xb0603e, cx + side * 1.5, Ht + 3.6, z0 - len / 3 + i * len / 3);
  // shop
  if (shop) {
    bbox(.2, 2.8, len * .7, 0x2b3a4a, fx + sgn * .02, 1.6, z0, 0xffd9a0);
    bbox(.3, .25, len * .74, shop.col, fx + sgn * .1, 3.1, z0);
    const aw = new THREE.Mesh(new THREE.BoxGeometry(1.6, .08, len * .74), M(shop.col)); aw.position.set(fx + sgn * .8, 3.35, z0); aw.rotation.z = side * .35; aw.castShadow = true; scene.add(aw);
    const sg = textPlane(shop.name, len * .62, .62, { color: '#fff4dc', fs: 86, cw: 1024 }); sg.position.set(fx + sgn * .27, 3.65, z0); sg.rotation.y = side > 0 ? -Math.PI / 2 : Math.PI / 2;
  } else {
    for (let i = 0; i < 2; i++) { const z = z0 - len / 4 + i * len / 2; bbox(.14, 2.6, 1.8, 0x3a2a22, fx + sgn * .05, 1.3, z); }
  }
}
seed = 4;
const SHOPS = { '-1,0': { name: 'BOULANGERIE', col: 0x8c2f39 }, '1,-12': { name: 'CAFÉ', col: 0x1f5c45 }, '1,12': { name: 'PHARMACIE', col: 0x2b8a4a }, '-1,-24': { name: 'FLEURS', col: 0xc0567a }, '-1,24': { name: 'TABAC', col: 0x9e2b25 }, '1,36': { name: 'LIBRAIRIE', col: 0x2e4c8c } };
for (const side of [-1, 1]) for (let z = -48; z <= 72; z += 12) haussmann(side, z, 11.6, 5 + Math.floor(rnd() * 2), SHOPS[side + ',' + z]);
// bank at end of street (facing +z)
const BANK_Z = -58;
box(30, 15, 10, 0xf3eee4, 0, 7.5, BANK_Z - 5);
for (let i = 0; i < 4; i++) box(18 - i * .6, .35, 1.2 + i * .6, 0xe0d9cc, 0, .175 + i * .35, BANK_Z + 3 - i * .3);
for (let i = 0; i < 6; i++) { cyl(.55, .62, 9.5, 0xf7f3ea, -7.5 + i * 3, 6.15, BANK_Z + 1.8, scene, 20); box(1.5, .4, 1.5, 0xe8e0d2, -7.5 + i * 3, 11.1, BANK_Z + 1.8); box(1.5, .3, 1.5, 0xe8e0d2, -7.5 + i * 3, 1.55, BANK_Z + 1.8); }
box(18, 1.4, 2, 0xece6da, 0, 12, BANK_Z + 1.6);
{ const s = new THREE.Shape(); s.moveTo(-9.5, 0); s.lineTo(9.5, 0); s.lineTo(0, 3.6); s.lineTo(-9.5, 0); const g = new THREE.ExtrudeGeometry(s, { depth: 2, bevelEnabled: false }); const m = new THREE.Mesh(g, M(0xf3eee4)); m.position.set(0, 12.7, BANK_Z + .6); m.castShadow = true; scene.add(m); }
{ const t = textPlane('BANQUE DU TEMPS', 15, 1.1, { color: '#3b3324', fs: 92, cw: 1400, ch: 110 }); t.position.set(0, 12, BANK_Z + 2.62); }
box(3.2, 5, .3, 0x6b4f2a, 0, 4.1, BANK_Z + .05);
// clock in pediment
{ const c = cyl(1.1, 1.1, .2, new THREE.MeshStandardMaterial({ map: canvasTex(256, 256, (g) => { g.fillStyle = '#f7f0dc'; g.beginPath(); g.arc(128, 128, 124, 0, 7); g.fill(); g.strokeStyle = '#3b3324'; g.lineWidth = 10; g.stroke(); for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; g.fillStyle = '#3b3324'; g.fillRect(128 + Math.cos(a) * 100 - 5, 128 + Math.sin(a) * 100 - 5, 10, 10); } g.lineWidth = 12; g.beginPath(); g.moveTo(128, 128); g.lineTo(128, 50); g.moveTo(128, 128); g.lineTo(185, 128); g.stroke(); }) }), 0, 14.3, BANK_Z + 2.0, scene, 32); c.rotation.x = Math.PI / 2; }
// trees, lamps, benches
function tree(x, z, s = 1) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.scale.setScalar(s); scene.add(g);
  cyl(.16, .24, 3.2, 0x8a7a63, 0, 1.6, 0, g, 7);
  for (const [a, b, c, r] of [[0, 4.3, 0, 1.5], [.9, 4.0, .3, 1.1], [-.8, 4.1, -.2, 1.1], [0, 5.1, .2, 1.1]]) sph(r, 0x5fa648, a, b, c, g, 0);
  box(1.2, .06, 1.2, 0x3a3a3a, 0, .22, 0, g);
}
function lamp(x, z) {
  cyl(.08, .12, 4.6, 0x1f3a2c, x, 2.3, z, scene, 8); cyl(.18, .18, .25, 0x1f3a2c, x, .12, z, scene, 8);
  const h = box(.42, .55, .42, new THREE.MeshStandardMaterial({ color: 0xfff2c8, emissive: 0xffd27a, emissiveIntensity: .1 }), x, 4.75, z); box(.6, .14, .6, 0x1f3a2c, x, 5.08, z); return h;
}
seed = 9; const lampHeads = [];
for (const s of [-1, 1]) for (let z = -44; z <= 76; z += 10) { if (!(s < 0 && Math.abs(z - 0) < 4) && !(s > 0 && Math.abs(z - 14) < 4)) tree(s * 6.5, z + 2, .85 + rnd() * .2); lampHeads.push(lamp(s * 4.6, z - 3)); }
function bench(x, z, ry) {
  const g = new THREE.Group(); g.position.set(x, .2, z); g.rotation.y = ry; scene.add(g);
  for (let i = 0; i < 3; i++) box(2.2, .08, .18, 0x2f5d3a, 0, .62, -.2 + i * .2, g);
  for (let i = 0; i < 2; i++) box(2.2, .18, .06, 0x2f5d3a, 0, .95 + i * .25, -.38, g);
  for (const sx of [-1, 1]) { box(.08, .62, .5, IRON, sx * .95, .31, 0, g); box(.08, .7, .06, IRON, sx * .95, 1, -.38, g); }
  return g;
}
const BENCH = { x: -6.2, z: 30 }; bench(BENCH.x, BENCH.z, Math.PI / 2);
// bus stop + bus
{ const g = new THREE.Group(); g.position.set(6.6, .2, 15); scene.add(g); box(.1, 2.6, 3, new THREE.MeshStandardMaterial({ color: 0xbfe0ff, transparent: true, opacity: .35 }), .7, 1.3, 0, g); box(1.6, .1, 3.2, 0x2c3e50, 0, 2.65, 0, g); cyl(.05, .05, 2.6, IRON, -.6, 1.3, -1.5, g); const sgn = textPlane('BUS', .9, .45, { bg: '#1f6fd1', color: '#fff', fs: 70, cw: 256 }, g); sgn.position.set(-.55, 2.95, -1.5); sgn.rotation.y = -Math.PI / 2; }
const bus = new THREE.Group(); scene.add(bus);
box(2.8, 2.8, 11, 0x2a7de1, 0, 1.9, 0, bus, .2); box(2.86, 1, 10, new THREE.MeshStandardMaterial({ color: 0x1b2a3a, roughness: .2, metalness: .3 }), 0, 2.5, -.2, bus);
for (const z of [-3.6, 3.6]) for (const sx of [-1, 1]) { const w = cyl(.55, .55, .4, 0x1a1a1a, sx * 1.4, .55, z, bus); w.rotation.z = Math.PI / 2; }
{ const t = textPlane('LIGNE 12', 1.8, .4, { bg: '#111', color: '#ffb020', fs: 70, cw: 512 }, bus); t.position.set(0, 3.0, 5.51); }
// payment terminal (café terrace)
const terrace = new THREE.Group(); terrace.position.set(5.2, .2, -12); scene.add(terrace);
cyl(.5, .5, .06, 0xf2f2f2, 0, .95, 0, terrace); cyl(.05, .05, .95, IRON, 0, .47, 0, terrace);
const cup = new THREE.Group(); cup.position.set(.15, 1.0, .1); terrace.add(cup); cyl(.09, .07, .14, 0xffffff, 0, .07, 0, cup); cyl(.15, .15, .015, 0xffffff, 0, 0, 0, cup);
const term = box(.2, .32, .1, 0x222222, -.2, 1.15, 0, terrace, .03); const termScr = box(.16, .14, .02, new THREE.MeshStandardMaterial({ color: 0x1a3, emissive: 0x2f7, emissiveIntensity: 1 }), -.2, 1.2, .055, terrace);
// building entry door (loyer)
const DOOR = { x: -7.5, z: -18 };
flushBatches();

// ============ BAKERY interior (x=300) ============
const BK = new THREE.Group(); BK.position.set(300, 0, 0); scene.add(BK);
box(14, .1, 12, 0xd9b48a, 0, 0, 0, BK);
for (let x = -7; x < 7; x += 1) for (let z = -6; z < 6; z += 1) if ((Math.floor(x) + Math.floor(z)) % 2 === 0) box(1, .012, 1, 0xc49a6c, x + .5, .06, z + .5, BK);
box(14, 6, .2, 0xf4e1c1, 0, 3, -6, BK); box(.2, 6, 12, 0xf4e1c1, -7, 3, 0, BK); box(.2, 6, 12, 0xf4e1c1, 7, 3, 0, BK);
for (let x = -6.5; x <= 6.5; x += .5) box(.48, 1.5, .04, (Math.round(x * 2)) % 2 ? 0xffffff : 0xe8f0f6, x, .75, -5.88, BK);
box(14, .2, 12, 0xe8d2ae, 0, 6, 0, BK);
// front wall with door and window (z=6)
box(4, 6, .2, 0xf4e1c1, -5, 3, 6, BK); box(5, 6, .2, 0xf4e1c1, 4.5, 3, 6, BK); box(3, 3, .2, 0xf4e1c1, 0, 4.5, 6, BK);
box(3, .2, .3, 0x8c2f39, 0, 3, 6, BK);
const bkDoor = new THREE.Group(); bkDoor.position.set(1.5, 0, 6); BK.add(bkDoor); box(1.4, 2.9, .1, new THREE.MeshStandardMaterial({ color: 0x8c2f39 }), -.7, 1.45, 0, bkDoor); box(1, 1.8, .12, new THREE.MeshStandardMaterial({ color: 0xcfe9ff, transparent: true, opacity: .4 }), -.7, 1.8, 0, bkDoor);
const outsideGlow = box(3, 3, .05, new THREE.MeshBasicMaterial({ color: 0xfff1d0 }), 0, 1.5, 6.3, BK);
// counter
box(9, 1.1, 1.2, 0x8c5a3a, -.5, .55, 0, BK, .05); box(9.2, .08, 1.3, 0xefe6d8, -.5, 1.12, 0, BK);
box(5, .7, 1.1, new THREE.MeshStandardMaterial({ color: 0xdff3ff, transparent: true, opacity: .25, roughness: .1 }), -2, 1.5, .05, BK);
function croissant(x, y, z, s = 1, parent = BK) { const m = new THREE.Mesh(new THREE.TorusGeometry(.16 * s, .075 * s, 8, 12, Math.PI * 1.2), M(0xd08b35)); m.position.set(x, y, z); m.rotation.set(-Math.PI / 2, 0, rnd() * 6); m.castShadow = true; parent.add(m); return m; }
seed = 33; for (let i = 0; i < 14; i++) croissant(-4.1 + (i % 7) * .6, 1.25, -.2 + Math.floor(i / 7) * .35);
// baguettes on back shelves
for (let lv = 0; lv < 3; lv++) { box(8, .1, .6, 0x8c5a3a, -1, 2 + lv * 1.1, -5.6, BK); for (let i = 0; i < 12; i++) { const b = cyl(.08, .08, 1, 0xd9a24e, -4.6 + i * .62, 2.4 + lv * 1.1, -5.6, BK, 8); b.rotation.z = .25; } }
// basket, register
box(.6, .4, .5, 0x333333, 3.2, 1.36, 0, BK, .05); box(.4, .2, .3, 0x111111, 3.2, 1.65, -.05, BK);
// sink area (plonge) right back
box(2.4, 1, 1, 0xd0d6dc, 5.3, .5, -5.3, BK); box(1.6, .1, .7, 0x8fa3b0, 5.3, 1.0, -5.3, BK); cyl(.04, .04, .6, 0xc0c0c0, 5.3, 1.3, -5.75, BK);
const plates = []; for (let i = 0; i < 5; i++) plates.push(cyl(.25, .25, .03, 0xffffff, 4.4, 1.03 + i * .035, -5.2, BK));
const bkLight = new THREE.PointLight(0xffd7a0, 0, 26, 1.3); bkLight.position.set(0, 5, 1); bkLight.castShadow = true; bkLight.shadow.mapSize.set(1024, 1024); BK.add(bkLight);
const bkLight2 = new THREE.PointLight(0xffe2b8, 0, 18, 1.5); bkLight2.position.set(4, 4.5, -3); BK.add(bkLight2);
for (const x of [-3, 0, 3]) { cyl(.02, .02, .8, 0x222222, x, 5.6, 0, BK); sph(.2, new THREE.MeshStandardMaterial({ color: 0xffffff, emissive: 0xffd08a, emissiveIntensity: 2.5 }), x, 5.1, 0, BK, 2); }
{ const t = textPlane('Boulangerie Inès & Maman', 6, .7, { color: '#8c2f39', fs: 70, cw: 1200 }, BK); t.position.set(-1, 5.3, -5.88); }

// ============ VAULT (x=600) ============
const VT = new THREE.Group(); VT.position.set(600, 0, 0); scene.add(VT);
box(34, .1, 44, 0x2b3038, 0, 0, -3, VT); box(34, .2, 44, 0x1d2128, 0, 11, -3, VT);
box(.3, 11, 44, 0x3a414c, -17, 5.5, -3, VT); box(.3, 11, 44, 0x3a414c, 17, 5.5, -3, VT); box(34, 11, .3, 0x30363f, 0, 5.5, -25, VT);
box(13, 11, .6, 0x3a414c, -10.5, 5.5, 19, VT); box(13, 11, .6, 0x3a414c, 10.5, 5.5, 19, VT); box(8, 4, .6, 0x3a414c, 0, 9, 19, VT);
// round vault door, opened (rotated)
const vdoor = new THREE.Group(); vdoor.position.set(-3.8, 3.6, 19.6); VT.add(vdoor);
{ const d = cyl(3.4, 3.4, .9, new THREE.MeshStandardMaterial({ color: 0x9aa3ad, metalness: .7, roughness: .35 }), 3.4, 0, 0, vdoor, 40); d.rotation.x = Math.PI / 2; for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; const s = box(.3, 2.6, .3, new THREE.MeshStandardMaterial({ color: 0xd6b25e, metalness: .8, roughness: .3 }), 3.4 + Math.cos(a) * 1.3, Math.sin(a) * 1.3, .55, vdoor); s.rotation.z = a + Math.PI / 2; } }
vdoor.rotation.y = -1.9;
// hourglass racks (instanced)
const HG_RACKS = []; for (const x of [-14, -10.5, -7, 7, 10.5, 14]) HG_RACKS.push(x);
const hgSand = [], hgGlass = [], hgFrame = [];
for (const rx of HG_RACKS) {
  for (let lv = 0; lv < 8; lv++) {
    const y = .4 + lv * 1.25; box(1.4, .08, 34, 0x4a4f57, rx, y, -6, VT);
    for (let z = -22.5; z <= 10.5; z += .55) for (const dx of [-.35, .35]) { hgFrame.push([rx + dx, y + .04, z]); }
  }
  for (const z of [-23, -6, 11]) box(1.4, 10.4, .12, 0x4a4f57, rx, 5.2, z, VT);
}
const hgGeoGlass = new THREE.LatheGeometry([[0.001, 0], [.16, .02], [.17, .12], [.1, .26], [.03, .32], [.1, .38], [.17, .52], [.16, .62], [0.001, .64]].map(p => new THREE.Vector2(p[0], p[1])), 10);
const hgGeoSand = new THREE.ConeGeometry(.12, .14, 8); hgGeoSand.translate(0, .1, 0);
const hgGeoTop = new THREE.ConeGeometry(.1, .12, 8); hgGeoTop.rotateX(Math.PI); hgGeoTop.translate(0, .42, 0);
const hgGeoCap = new THREE.CylinderGeometry(.2, .2, .05, 10);
const sandMat = new THREE.MeshStandardMaterial({ color: 0xf2c25b, emissive: 0xffb02e, emissiveIntensity: .9, roughness: .6 });
const glassMat = new THREE.MeshStandardMaterial({ color: 0xcfe8ff, transparent: true, opacity: .28, roughness: .05, metalness: .1, depthWrite: false });
const capMat = M(0x6b4a2b);
function instanced(geo, mat, list, f) { const im = new THREE.InstancedMesh(geo, mat, list.length); const m = new THREE.Matrix4(); list.forEach((p, i) => { m.makeTranslation(p[0], p[1], p[2]); if (f) f(m, i); im.setMatrixAt(i, m); }); VT.add(im); return im; }
seed = 5;
instanced(hgGeoGlass, glassMat, hgFrame);
const topSand = instanced(hgGeoTop, sandMat, hgFrame);
instanced(hgGeoSand, sandMat, hgFrame);
instanced(hgGeoCap, capMat, hgFrame.map(p => [p[0], p[1] + .64, p[2]]));
instanced(hgGeoCap, capMat, hgFrame);
// tiny name tags (instanced white)
instanced(new THREE.PlaneGeometry(.22, .07), M(0xf4efe0), hgFrame.map(p => [p[0] + (p[0] > 600 ? -0 : 0), p[1] + .04, p[2] + .18]));
// close-up named hourglasses (unique) on rack x=-7 (local), near z=4
const NAMES = ['Inès', 'Maman', 'M. Robert', 'Léa', 'Karim', 'Mme Duval'];
const named = new THREE.Group(); VT.add(named);
NAMES.forEach((n, i) => {
  const g = new THREE.Group(); g.position.set(-6.0, 3.95, 2.2 + i * .9); g.scale.setScalar(1.9); named.add(g);
  g.add(new THREE.Mesh(hgGeoGlass, glassMat)); g.add(new THREE.Mesh(hgGeoSand, sandMat)); g.add(new THREE.Mesh(hgGeoTop, sandMat));
  const c1 = new THREE.Mesh(hgGeoCap, capMat); c1.position.y = .64; g.add(c1); g.add(new THREE.Mesh(hgGeoCap, capMat));
  for (const a of [0, 2.1, 4.2]) { const p = new THREE.Mesh(new THREE.CylinderGeometry(.015, .015, .64, 5), capMat); p.position.set(Math.cos(a) * .19, .32, Math.sin(a) * .19); g.add(p); }
  const t = textPlane(n, .42, .14, { bg: '#f4efe0', color: '#2b2b2b', fs: 64, cw: 384, ch: 128 }, g); t.position.set(.21, .12, 0); t.rotation.y = Math.PI / 2;
});
box(.9, .08, 6, 0x4a4f57, -6.0, 3.9, 4.5, VT);
// machine + giant hourglass
const GH = new THREE.Group(); GH.position.set(0, 0, -16); VT.add(GH);
{ const pts = [[0.001, 0], [2.4, .2], [2.6, 1.2], [2.1, 3.0], [.6, 4.4], [.25, 4.8], [.6, 5.2], [2.1, 6.6], [2.6, 8.4], [2.4, 9.4], [0.001, 9.6]].map(p => new THREE.Vector2(p[0], p[1]));
  const gl = new THREE.Mesh(new THREE.LatheGeometry(pts, 40), new THREE.MeshStandardMaterial({ color: 0xd8ecff, transparent: true, opacity: .22, roughness: .02, metalness: .2, depthWrite: false, side: THREE.DoubleSide })); gl.position.y = .6; GH.add(gl);
  const cp = cyl(3, 3, .6, new THREE.MeshStandardMaterial({ color: 0xc9a24a, metalness: .85, roughness: .3 }), 0, .3, 0, GH, 40); const cp2 = cyl(3, 3, .6, cp.material, 0, 10.5, 0, GH, 40);
  for (let i = 0; i < 4; i++) { const a = i / 4 * Math.PI * 2 + .4; cyl(.18, .18, 10, cp.material, Math.cos(a) * 2.85, 5.4, Math.sin(a) * 2.85, GH, 10); }
}
const ghTop = new THREE.Mesh(new THREE.ConeGeometry(2.3, 3.2, 40), sandMat); ghTop.rotation.x = Math.PI; GH.add(ghTop);
const ghBot = new THREE.Mesh(new THREE.ConeGeometry(2.4, 2.2, 40), sandMat); GH.add(ghBot);
const ghStream = cyl(.08, .08, 4.2, sandMat, 0, 3, 0, GH, 8);
function setGiant(top, bot) { ghTop.scale.set(top, top, top); ghTop.position.y = 7.8 - (1 - top) * 1.2 + 0; ghTop.visible = top > .02; ghBot.scale.set(1, Math.max(.01, bot), 1); ghBot.position.y = .6 + 1.1 * bot; ghBot.visible = bot > .02; ghStream.visible = top > .05; }
const ghLight = new THREE.PointLight(0xffb84a, 0, 30, 1.2); ghLight.position.set(0, 5, -12); VT.add(ghLight);
// machine
const MCH = new THREE.Group(); MCH.position.set(0, 0, -7.5); VT.add(MCH);
box(4.4, 3.4, 2.6, new THREE.MeshStandardMaterial({ color: 0x5b6470, metalness: .6, roughness: .4 }), 0, 1.7, 0, MCH, .15);
box(3.6, .25, 2.7, new THREE.MeshStandardMaterial({ color: 0xc9a24a, metalness: .85, roughness: .3 }), 0, 3.45, 0, MCH);
for (const x of [-1.2, 0, 1.2]) { const g = cyl(.38, .38, .1, new THREE.MeshStandardMaterial({ color: 0xf1ead6 }), x, 2.4, 1.32, MCH, 20); g.rotation.x = Math.PI / 2; const n = box(.04, .3, .03, 0xb3242c, x, 2.5, 1.39, MCH); n.rotation.z = .6 - x; }
const plate = box(1, .5, .08, new THREE.MeshStandardMaterial({ color: 0x223344, emissive: 0x33c6ff, emissiveIntensity: 1.2 }), -1, 1.3, 1.32, MCH); // wrist plate
const leverP = new THREE.Group(); leverP.position.set(1.3, 1.5, 1.35); MCH.add(leverP);
box(.12, 1.3, .12, 0x9a9a9a, 0, .6, 0, leverP); sph(.18, 0xb3242c, 0, 1.3, 0, leverP, 1);
leverP.rotation.x = -.6;
const mchSign = textPlane('VALKOUR & CIE', 2.4, .35, { color: '#e8c76a', fs: 60, cw: 700, ch: 100 }, MCH); mchSign.position.set(0, 3.05, 1.32);
// pipes from racks to machine & giant hourglass
const PIPES = [];
for (const [sx, sz] of [[-10.5, 2], [10.5, 2], [-7, -12], [7, -12]]) {
  const c = new THREE.CatmullRomCurve3([V(sx, 10.3, sz), V(sx * .6, 10.6, (sz - 7.5) / 2), V(0, 9.8, -7.5), V(0, 11.6, -12), V(0, 11.2, -16)]);
  const tube = new THREE.Mesh(new THREE.TubeGeometry(c, 40, .22, 8), new THREE.MeshStandardMaterial({ color: 0x8a939e, metalness: .7, roughness: .3 })); VT.add(tube); PIPES.push(c);
}
const grains = new THREE.InstancedMesh(new THREE.SphereGeometry(.12, 6, 4), new THREE.MeshBasicMaterial({ color: 0xffd060 }), 160); VT.add(grains);
function updGrains(T, dir = 1, on = true) { grains.visible = on; if (!on) return; const m = new THREE.Matrix4(); for (let i = 0; i < 160; i++) { const c = PIPES[i % 4]; let u = ((T * .35 * dir + i * .0619) % 1 + 1) % 1; const p = c.getPointAt(u); m.makeTranslation(p.x, p.y, p.z); grains.setMatrixAt(i, m); } grains.instanceMatrix.needsUpdate = true; }
const vtLight = new THREE.PointLight(0x9fc3ff, 0, 40, 1.1); vtLight.position.set(0, 9, 4); vtLight.castShadow = true; vtLight.shadow.mapSize.set(1024, 1024); VT.add(vtLight);
// burst particles
const burst = new THREE.InstancedMesh(new THREE.SphereGeometry(.1, 6, 4), new THREE.MeshBasicMaterial({ color: 0xffe08a }), 300); scene.add(burst); burst.visible = false;
const burstD = []; seed = 77; for (let i = 0; i < 300; i++) { const a = rnd() * Math.PI * 2, b = rnd() * Math.PI - Math.PI / 2; burstD.push([Math.cos(a) * Math.cos(b), Math.sin(b), Math.sin(a) * Math.cos(b), 4 + rnd() * 10]); }
function updBurst(c, k) { burst.visible = k > 0 && k < 1; const m = new THREE.Matrix4(); burstD.forEach((d, i) => { const r = d[3] * eo(k); m.makeTranslation(c.x + d[0] * r, c.y + d[1] * r - 3 * k * k, c.z + d[2] * r); burst.setMatrixAt(i, m); }); burst.instanceMatrix.needsUpdate = true; }

// ============ CHARACTERS ============
function faceDraw(g, e, o) {
  g.clearRect(0, 0, 256, 256);
  const ex = [80, 176], ey = 108, ink = '#1d1a22';
  const big = (e === 'surprised' || e === 'scared') ? 1.12 : 1;
  g.fillStyle = 'rgba(255,110,120,.32)'; for (const x of [50, 206]) { g.beginPath(); g.ellipse(x, 162, 20, 12, 0, 0, 7); g.fill(); }
  if (o.blink || e === 'joy') {
    g.strokeStyle = ink; g.lineWidth = 10; g.lineCap = 'round';
    for (const x of ex) { g.beginPath(); if (e === 'joy') g.arc(x, ey + 8, 18, Math.PI * 1.1, Math.PI * 1.9); else { g.moveTo(x - 20, ey + 4); g.lineTo(x + 20, ey + 4); } g.stroke(); }
  } else {
    for (const x of ex) {
      const rx = 25 * big, ry = 31 * big;
      g.fillStyle = '#fff'; g.beginPath(); g.ellipse(x, ey, rx, ry, 0, 0, 7); g.fill(); g.strokeStyle = ink; g.lineWidth = 4; g.stroke();
      const pr = e === 'scared' ? 10 : e === 'surprised' ? 13 : 17; const lx = (o.look || 0) * 8, ly = (o.lookY || 0) * 8;
      g.fillStyle = o.eye || ink; g.beginPath(); g.ellipse(x + lx, ey + 4 + ly, pr, pr * 1.15, 0, 0, 7); g.fill();
      g.fillStyle = ink; g.beginPath(); g.ellipse(x + lx, ey + 4 + ly, pr * .55, pr * .65, 0, 0, 7); g.fill();
      g.fillStyle = '#fff'; g.beginPath(); g.arc(x + lx - pr * .35, ey - pr * .25 + ly, pr * .38, 0, 7); g.fill();
      if (e === 'angry' || e === 'smug') { g.fillStyle = o.skin; g.fillRect(x - 30, ey - 42, 60, e === 'smug' ? 22 : 28); }
      if (e === 'sad') { g.fillStyle = o.skin; g.beginPath(); g.moveTo(x - 32, ey - 42); g.lineTo(x + 32, ey - 42); g.lineTo(x + 32 * (x < 128 ? 1 : -1), ey - 16); g.fill(); }
    }
  }
  if (o.lashes && !o.blink && e !== 'joy') { g.strokeStyle = ink; g.lineWidth = 5; for (const [i, x] of ex.entries()) { const s = i ? 1 : -1; g.beginPath(); g.moveTo(x + s * 18, ey - 22); g.lineTo(x + s * 30, ey - 32); g.stroke(); } }
  g.strokeStyle = o.brow || '#3b2416'; g.lineWidth = o.thickBrow ? 13 : 9; g.lineCap = 'round';
  for (const [i, x] of ex.entries()) {
    const s = i ? -1 : 1; let y1 = 60, y2 = 60;
    if (e === 'angry' || e === 'smug') { y1 = 62; y2 = 78; } if (e === 'sad' || e === 'scared') { y1 = 64; y2 = 46; } if (e === 'surprised') { y1 = y2 = 44; }
    if (e === 'determined') { y1 = 58; y2 = 70; }
    if (e === 'smug' && i === 1) { y1 = 50; y2 = 48; }
    g.beginPath(); g.moveTo(x - 22 * s, y1); g.lineTo(x + 22 * s, y2); g.stroke();
  }
  g.strokeStyle = ink; g.fillStyle = '#5a1e22'; g.lineWidth = 8; const my = 192;
  if (e === 'happy' || e === 'joy') { g.beginPath(); g.moveTo(98, my - 10); g.quadraticCurveTo(128, my + 40, 158, my - 10); g.closePath(); g.fill(); g.fillStyle = '#ff7b8a'; g.beginPath(); g.ellipse(128, my + 10, 14, 7, 0, 0, 7); g.fill(); }
  else if (e === 'surprised') { g.beginPath(); g.ellipse(128, my, 15, 19, 0, 0, 7); g.fill(); }
  else if (e === 'scared') { g.beginPath(); g.moveTo(100, my); for (let i = 0; i <= 8; i++) g.lineTo(100 + i * 7, my + (i % 2 ? -6 : 6)); g.stroke(); }
  else if (e === 'sad' || e === 'angry') { g.beginPath(); g.arc(128, my + 22, 26, Math.PI * 1.2, Math.PI * 1.8); g.stroke(); }
  else if (e === 'smile' || e === 'smug') { g.beginPath(); g.arc(e === 'smug' ? 138 : 128, my - 26, 30, Math.PI * .2, Math.PI * .8); g.stroke(); }
  else if (e === 'determined') { g.beginPath(); g.moveTo(106, my - 2); g.lineTo(150, my - 6); g.stroke(); }
  else if (e === 'talk') { g.beginPath(); g.ellipse(128, my - 4, 18, 6 + (o.mouth || 0) * 12, 0, 0, 7); g.fill(); }
  else { g.beginPath(); g.arc(128, my - 18, 20, Math.PI * .25, Math.PI * .75); g.stroke(); }
  if (o.sweat) { g.fillStyle = '#7fd0ff'; g.beginPath(); g.moveTo(222, 40); g.quadraticCurveTo(240, 70, 222, 80); g.quadraticCurveTo(204, 70, 222, 40); g.fill(); }
  if (o.tear) { g.fillStyle = '#7fd0ff'; for (const x of ex) { g.beginPath(); g.ellipse(x + 4, ey + 46, 7, 12, 0, 0, 7); g.fill(); } }
}
function counterDraw(g, txt, col) {
  g.clearRect(0, 0, 384, 128); g.fillStyle = '#0b0f14'; g.beginPath(); g.roundRect(4, 4, 376, 120, 22); g.fill();
  g.fillStyle = col; g.shadowColor = col; g.shadowBlur = 18; g.font = `${txt.length > 8 ? 64 : 76}px Lucky`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(txt, 192, 70); g.shadowBlur = 0;
}
const chars = {};
function makeChar(name, o) {
  const root = new THREE.Group(); scene.add(root); root.scale.setScalar(o.scale || 1);
  const body = new THREE.Group(); root.add(body);
  const mats = []; const mk = (c, x = {}) => { const m = new THREE.MeshStandardMaterial({ color: c, roughness: .8, ...x }); m.userData.base = new THREE.Color(c); m.userData.orig = c; mats.push(m); return m; };
  const skin = mk(o.skin), shirt = mk(o.shirt), pants = mk(o.pants), shoe = mk(o.shoe || 0x2a2a2a), hairM = mk(o.hair || 0x3b2416);
  const limb = (x, y, isArm) => {
    const p = new THREE.Group(); p.position.set(x, y, 0); body.add(p);
    if (isArm) { box(.42, .74, .46, o.sleeve ? mk(o.sleeve) : shirt, 0, -.37, 0, p, .12); box(.4, .28, .44, skin, 0, -.86, 0, p, .12); }
    else { box(.46, .86, .5, pants, 0, -.43, 0, p, .1); box(.48, .16, .6, shoe, 0, -.92, .05, p, .07); }
    return p;
  };
  const legL = limb(-.25, 1.0), legR = limb(.25, 1.0);
  box(1.02, 1.02, .54, shirt, 0, 1.5, 0, body, .14);
  if (o.hoodie) { box(.6, .26, .04, mk(new THREE.Color(o.shirt).multiplyScalar(.85).getHex()), 0, 1.24, .28, body, .02); for (const s of [-1, 1]) box(.05, .28, .03, mk(0xffffff), s * .13, 1.84, .28, body); box(.82, .24, .26, shirt, 0, 2.0, -.2, body, .1); }
  if (o.apron) { box(.86, .96, .04, mk(0xfafafa), 0, 1.38, .29, body, .02); box(.5, .14, .03, mk(0xfafafa), 0, 1.93, .29, body); }
  if (o.suit) { box(.26, .98, .03, mk(0xffffff), 0, 1.5, .275, body); box(.11, .62, .04, mk(o.tie || 0xb3242c), 0, 1.62, .29, body); for (const s of [-1, 1]) { const l = box(.16, .6, .04, shirt, s * .2, 1.7, .285, body); l.rotation.z = s * .35; } }
  if (o.coat) { box(1.06, .6, .58, shirt, 0, .78, 0, body, .1); box(.12, .1, .02, mk(0x5a4028), .35, 1.4, .29, body); }
  if (o.uniform) { box(1.04, .14, .56, mk(0x111111), 0, 1.06, 0, body, .03); const b = box(.16, .2, .03, new THREE.MeshStandardMaterial({ color: 0xffd34d, metalness: .8, roughness: .3 }), -.25, 1.75, .28, body); }
  if (o.key) { const k = new THREE.Group(); k.position.set(0, 1.55, .3); body.add(k); const km = new THREE.MeshStandardMaterial({ color: 0xffcf4a, metalness: .9, roughness: .25, emissive: 0x553300 }); const ring = new THREE.Mesh(new THREE.TorusGeometry(.09, .025, 8, 16), km); k.add(ring); const sh = new THREE.Mesh(new THREE.BoxGeometry(.05, .3, .04), km); sh.position.y = -.22; k.add(sh); const t1 = new THREE.Mesh(new THREE.BoxGeometry(.1, .04, .04), km); t1.position.set(.06, -.32, 0); k.add(t1); for (const s of [-1, 1]) { const ch = new THREE.Mesh(new THREE.CylinderGeometry(.012, .012, .5, 4), km); ch.position.set(s * .18, .2, -.02); ch.rotation.z = s * -.6; k.add(ch); } }
  const armL = limb(-.74, 1.98, 1), armR = limb(.74, 1.98, 1);
  // counter on left forearm
  const cc = document.createElement('canvas'); cc.width = 384; cc.height = 128; const ctex = new THREE.CanvasTexture(cc); ctex.colorSpace = THREE.SRGBColorSpace;
  box(.46, .22, .5, mk(0x14181e), 0, -.6, 0, armL, .06);
  const cplane = new THREE.Mesh(new THREE.PlaneGeometry(.4, .14), new THREE.MeshBasicMaterial({ map: ctex, toneMapped: false, transparent: true })); cplane.position.set(0, -.6, .255); armL.add(cplane);
  const neck = new THREE.Group(); neck.position.set(0, 2.02, 0); body.add(neck);
  box(.94, .88, .84, skin, 0, .46, 0, neck, .26);
  const fc = document.createElement('canvas'); fc.width = fc.height = 256; const ft = new THREE.CanvasTexture(fc); ft.colorSpace = THREE.SRGBColorSpace;
  const face = new THREE.Mesh(new THREE.PlaneGeometry(.8, .78), new THREE.MeshStandardMaterial({ map: ft, transparent: true, roughness: .7 })); face.position.set(0, .45, .425); neck.add(face);
  const hs = o.hairStyle;
  if (hs === 'pony') { box(1.0, .3, .9, hairM, 0, .88, -.02, neck, .14); box(1.0, .7, .24, hairM, 0, .58, -.34, neck, .1); for (const s of [-1, 1]) box(.14, .5, .5, hairM, s * .47, .6, -.1, neck, .06); const p = box(.3, .62, .3, hairM, 0, .5, -.62, neck, .14); p.rotation.x = .35; sph(.09, 0xffd23f, 0, .82, -.5, neck, 0); }
  if (hs === 'bun') { box(1.0, .3, .9, hairM, 0, .88, -.02, neck, .14); box(1.0, .6, .24, hairM, 0, .6, -.34, neck, .1); sph(.28, hairM, 0, 1.08, -.25, neck, 1); }
  if (hs === 'old') { for (const s of [-1, 1]) box(.12, .34, .6, hairM, s * .48, .5, -.08, neck, .05); box(.96, .3, .14, hairM, 0, .5, -.42, neck, .05); }
  if (hs === 'short') { box(.98, .24, .9, hairM, 0, .88, -.02, neck, .1); box(.98, .5, .2, hairM, 0, .62, -.36, neck, .08); }
  if (hs === 'slick') { box(.98, .2, .9, hairM, 0, .9, -.02, neck, .1); box(.98, .4, .2, hairM, 0, .66, -.36, neck, .06); }
  if (o.tophat) { cyl(.66, .66, .06, mk(0x111111), 0, .94, 0, neck, 24); cyl(.42, .44, .72, mk(0x151515), 0, 1.3, 0, neck, 24); cyl(.445, .445, .12, mk(0x8c1c1c), 0, 1.02, 0, neck, 24); }
  if (o.helmet) { box(1.04, .5, .96, mk(0x1b2433), 0, .86, -.02, neck, .2); box(.96, .22, .06, new THREE.MeshStandardMaterial({ color: 0x55e0ff, emissive: 0x33d0ff, emissiveIntensity: 2 }), 0, .66, .46, neck, .03); }
  if (o.mustache) { const m = box(.56, .1, .06, mk(o.mustache), 0, .25, .44, neck, .03); if (o.curl) for (const s of [-1, 1]) sph(.06, o.mustache, s * .3, .3, .44, neck, 0); }
  if (o.beard) { box(.9, .3, .12, mk(o.beard), 0, .12, .4, neck, .05); }
  if (o.glasses) for (const s of [-1, 1]) { const r = new THREE.Mesh(new THREE.TorusGeometry(.13, .022, 6, 16), M(0x222222)); r.position.set(s * .19, .53, .46); neck.add(r); }
  if (o.monocle) { const r = new THREE.Mesh(new THREE.TorusGeometry(.14, .025, 6, 16), new THREE.MeshStandardMaterial({ color: 0xd4af37, metalness: .9, roughness: .2 })); r.position.set(.19, .53, .47); neck.add(r); }
  const c = { name, root, body, legL, legR, armL, armR, neck, face, fc, ft, cc, ctex, cplane, o, mats, last: '', clast: '', phase: Object.keys(chars).length * 1.7 };
  chars[name] = c; return c;
}
const ines = makeChar('ines', { skin: 0xe6b08a, shirt: 0xffc531, pants: 0x34507d, hair: 0x2b1810, hairStyle: 'pony', hoodie: 1, lashes: 1, eye: '#5a3a1e', scale: .86, shoe: 0xffffff });
const mom = makeChar('mom', { skin: 0xe6b08a, shirt: 0xd9677a, pants: 0x3d3a4a, hair: 0x3a2014, hairStyle: 'bun', apron: 1, lashes: 1, eye: '#5a3a1e', scale: 1.0 });
const old = makeChar('old', { skin: 0xefc6a4, shirt: 0x6e5a45, sleeve: 0x6e5a45, pants: 0x4a4038, hair: 0xe8e8e8, hairStyle: 'old', coat: 1, beard: 0xdedede, brow: '#cfcfcf', thickBrow: 1, scale: 1.0 });
const valk = makeChar('valk', { skin: 0xf2d2b8, shirt: 0x15161a, pants: 0x15161a, hair: 0x9a9a9a, hairStyle: 'slick', tophat: 1, suit: 1, tie: 0x8c1c1c, mustache: 0x8a8a8a, curl: 1, monocle: 1, brow: '#777', thickBrow: 1, scale: 1.12, shoe: 0x0a0a0a });
const pol1 = makeChar('pol1', { skin: 0xd9a27a, shirt: 0x1f2b40, pants: 0x1a2233, helmet: 1, uniform: 1, scale: 1.1 });
const pol2 = makeChar('pol2', { skin: 0xf0c4a0, shirt: 0x1f2b40, pants: 0x1a2233, helmet: 1, uniform: 1, scale: 1.1 });
const victim = makeChar('victim', { skin: 0xd8a37f, shirt: 0x7d8a96, pants: 0x3b3b3b, hair: 0x222222, hairStyle: 'short', hoodie: 1, scale: .98 });
const rich1 = makeChar('rich1', { skin: 0xf3d4bd, shirt: 0x5c1f3a, pants: 0x222222, hair: 0xd9b45a, hairStyle: 'bun', suit: 1, tie: 0xd4af37, lashes: 1, scale: 1.02 });
const rich2 = makeChar('rich2', { skin: 0xe0b08e, shirt: 0x1d3557, pants: 0x1d3557, hair: 0x1a1a1a, hairStyle: 'slick', suit: 1, tie: 0xd4af37, scale: 1.06 });
const EX = [
  makeChar('x1', { skin: 0x8d5a3b, shirt: 0x4caf50, pants: 0x1d1f2b, hair: 0x111111, hairStyle: 'short', hoodie: 1 }),
  makeChar('x2', { skin: 0xf4d1b5, shirt: 0x9b5de5, pants: 0x222222, hair: 0xb5651d, hairStyle: 'pony', lashes: 1, scale: .96 }),
  makeChar('x3', { skin: 0xf0c4a0, shirt: 0x2a9d8f, pants: 0x264653, hair: 0x3d2b1f, hairStyle: 'short' }),
  makeChar('x4', { skin: 0x7d4e33, shirt: 0xe76f51, pants: 0x3d405b, hair: 0x111111, hairStyle: 'bun', lashes: 1, scale: .97 }),
  makeChar('x5', { skin: 0xe6b08a, shirt: 0x457b9d, pants: 0x1d3557, hair: 0x6b3f1f, hairStyle: 'short', coat: 1, scale: 1.03 }),
  makeChar('x6', { skin: 0xf2d0b5, shirt: 0xf4a261, pants: 0x2a2a2a, hair: 0xe9c46a, hairStyle: 'pony', lashes: 1, scale: .9 }),
];
function setCounter(c, txt, col = '#53ff9a') { const k = txt + col; if (k !== c.clast) { counterDraw(c.cc.getContext('2d'), txt, col); c.ctex.needsUpdate = true; c.clast = k; } }
const GREEN = '#53ff9a', RED = '#ff4a4a', GOLD = '#ffcf4a';
function setGrey(c, k) { c.mats.forEach(m => { m.color.copy(m.userData.base).lerp(new THREE.Color(0x55585e), k); }); }
function pose(c, p = {}) {
  const r = c.root; r.visible = true;
  r.position.set(p.x ?? 0, p.y ?? 0, p.z ?? 0);
  let ry = p.ry ?? 0; if (ry === 'cam') ry = Math.atan2(cam.position.x - r.position.x, cam.position.z - r.position.z) + (p.ryo || 0);
  r.rotation.set(0, ry, 0);
  const T = TT + c.phase, ph = p.walk ?? 0, a = p.amt ?? 0, sw = Math.sin(ph) * a;
  const idle = p.still ? 0 : 1;
  const br = Math.sin(T * 2.1) * .5 + .5;
  c.legL.rotation.set(sw * .75 + (p.legL || 0), 0, 0); c.legR.rotation.set(-sw * .75 + (p.legR || 0), 0, 0);
  const al = p.armL || [0, 0], ar = p.armR || [0, 0];
  const lagL = Math.sin(T * 1.3) * .04 * idle, lagR = Math.sin(T * 1.3 + 1) * .04 * idle;
  c.armL.rotation.set(-sw * .65 + al[0] + lagL, al[2] || 0, -.07 + al[1] - br * .03 * idle); c.armR.rotation.set(sw * .65 + ar[0] + lagR, ar[2] || 0, .07 + ar[1] + br * .03 * idle);
  c.body.position.y = Math.abs(Math.sin(ph)) * .09 * a + (p.bob || 0) + br * .012 * idle;
  c.body.rotation.set((p.lean || 0) + Math.sin(ph * 2) * .03 * a, Math.sin(ph) * .08 * a, (p.tilt || 0) + Math.sin(T * .9) * .015 * idle);
  c.neck.rotation.set((p.hx || 0) + Math.sin(T * 1.1) * .025 * idle, (p.hy || 0) + Math.sin(T * .7) * .05 * idle, (p.hz || 0));
  const blink = p.blink ?? (((T * 1.0) % 3.4) < .11);
  const key = [p.e || 'neutral', blink, p.sweat, p.tear, p.look, p.lookY, Math.round((p.mouth || 0) * 4)].join();
  if (key !== c.last) { faceDraw(c.fc.getContext('2d'), p.e || 'neutral', { blink, sweat: p.sweat, tear: p.tear, look: p.look, lookY: p.lookY, mouth: p.mouth, skin: '#' + new THREE.Color(c.o.skin).getHexString(), brow: c.o.brow, thickBrow: c.o.thickBrow, lashes: c.o.lashes, eye: c.o.eye }); c.ft.needsUpdate = true; c.last = key; }
  if (p.counter) setCounter(c, p.counter[0], p.counter[1]);
}
const talk = (T) => Math.abs(Math.sin(T * 13)) * (Math.sin(T * 3.1) * .3 + .7);

// props
const heldCroissant = croissant(0, 0, 0, 1.3, scene);
const heldCup = new THREE.Group(); scene.add(heldCup); cyl(.12, .1, .2, 0xffffff, 0, 0, 0, heldCup);
const device = box(.3, .2, .45, new THREE.MeshStandardMaterial({ color: 0x2a3340, metalness: .5, roughness: .4 }), 0, 0, 0); const devGlow = box(.26, .04, .3, new THREE.MeshStandardMaterial({ color: 0x55e0ff, emissive: 0x33d0ff, emissiveIntensity: 2 }), 0, .12, 0, device);
const dishPlate = cyl(.25, .25, .03, 0xffffff, 0, 0, 0); const sponge = box(.18, .08, .12, 0xffd23f, 0, 0, 0);
// floating labels (sprites)
function labelSprite(txt, col) { const t = canvasTex(512, 192, (g, w, h) => { g.font = '120px Lucky'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.lineJoin = 'round'; g.lineWidth = 18; g.strokeStyle = '#111'; g.strokeText(txt, w / 2, h / 2 + 6); g.fillStyle = col; g.fillText(txt, w / 2, h / 2 + 6); }); const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: t, transparent: true, depthTest: false })); s.scale.set(1.6, .6, 1); s.renderOrder = 10; scene.add(s); s.visible = false; return s; }
const LBL = { cafe: labelSprite('-4 MIN', '#ff5a5a'), bus: labelSprite('-1 H', '#ff5a5a'), rent: labelSprite('-1 MOIS', '#ff5a5a'), plus1h: labelSprite('+1 H', '#53ff9a'), plus1m: labelSprite('+1 MIN', '#53ff9a'), m90: labelSprite('-90 ANS', '#ff5a5a') };
function showLabel(l, pos, k) { l.visible = k > 0 && k < 1; l.position.set(pos.x, pos.y + eo(k) * .9, pos.z); l.material.opacity = k < .75 ? 1 : 1 - (k - .75) / .25; const s = k < .15 ? lerp(.3, 1.15, k / .15) : 1; l.scale.set(1.6 * s, .6 * s, 1); }
// light beam between two points (time transfer)
const beam = new THREE.Mesh(new THREE.CylinderGeometry(.05, .05, 1, 8, 1, true), new THREE.MeshBasicMaterial({ color: 0x7dffb8, transparent: true, opacity: .85, toneMapped: false })); scene.add(beam); beam.visible = false;
const beamDots = new THREE.InstancedMesh(new THREE.SphereGeometry(.06, 6, 4), new THREE.MeshBasicMaterial({ color: 0xcaffe0, toneMapped: false }), 24); scene.add(beamDots); beamDots.visible = false;
function setBeam(a, b, T, col = 0x7dffb8, dir = 1) { beam.visible = beamDots.visible = true; beam.material.color.set(col); const mid = a.clone().add(b).multiplyScalar(.5); beam.position.copy(mid); const d = b.clone().sub(a); beam.scale.set(1, d.length(), 1); beam.quaternion.setFromUnitVectors(V(0, 1, 0), d.clone().normalize()); const m = new THREE.Matrix4(); for (let i = 0; i < 24; i++) { const u = ((T * 1.4 * dir + i / 24) % 1 + 1) % 1; const p = a.clone().lerp(b, u); m.makeTranslation(p.x, p.y, p.z); beamDots.setMatrixAt(i, m); } beamDots.instanceMatrix.needsUpdate = true; }
const wp = (c, part, x, y, z) => { c.root.updateWorldMatrix(true, true); return c[part].localToWorld(V(x, y, z)); };
const armPt = c => wp(c, 'armL', 0, -.6, .3);
function armCam(c, d = .8, up = .9, fov = 36) { const a = armPt(c); const ry = c.root.rotation.y; const f = V(Math.sin(ry), 0, Math.cos(ry)); camAt(a.clone().addScaledVector(f, d).add(V(0, up, 0)), a, fov); return a; }
// glow aura for counters (city relit)
const auraTex = canvasTex(128, 128, (g) => { const gr = g.createRadialGradient(64, 64, 0, 64, 64, 64); gr.addColorStop(0, 'rgba(255,255,255,1)'); gr.addColorStop(.4, 'rgba(255,255,255,.35)'); gr.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = gr; g.fillRect(0, 0, 128, 128); });
const auras = []; for (let i = 0; i < 14; i++) { const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: auraTex, color: 0x53ff9a, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending })); s.visible = false; scene.add(s); auras.push(s); }
function aura(i, pos, size, col = 0x53ff9a) { const s = auras[i]; s.visible = true; s.position.copy(pos); s.scale.setScalar(size); s.material.color.set(col); }

// ---------- modes ----------
function mode(m) {
  scene.background = SKY.day; scene.fog.color.set(0xcfe7ff); scene.fog.near = 60; scene.fog.far = 200;
  hemi.color.set(0xdcefff); hemi.groundColor.set(0x8a8070); hemi.intensity = 1.2; sun.color.set(0xfff1dc); sun.intensity = 2.5; renderer.toneMappingExposure = 1.05;
  winGlow.forEach(w => w.emissiveIntensity = 0); lampHeads.forEach(h => h.material.emissiveIntensity = .1);
  bkLight.intensity = 0; bkLight2.intensity = 0; vtLight.intensity = 0; ghLight.intensity = 0;
  if (m === 'morning') { scene.background = SKY.morning; scene.fog.color.set(0xf7d3ad); hemi.color.set(0xffe3c4); sun.color.set(0xffc58a); sun.intensity = 2.8; }
  if (m === 'bakery') { scene.background = new THREE.Color(0xfff1d0); hemi.intensity = .55; hemi.color.set(0xfff0d8); sun.intensity = 0; bkLight.intensity = 55; bkLight2.intensity = 18; }
  if (m === 'vault') { scene.background = SKY.dark; scene.fog.color.set(0x0c0f16); scene.fog.near = 18; scene.fog.far = 60; hemi.color.set(0x8fb0ff); hemi.groundColor.set(0x101218); hemi.intensity = .45; sun.intensity = 0; vtLight.intensity = 120; ghLight.intensity = 90; renderer.toneMappingExposure = 1.15; }
}
const ALL = Object.values(chars);
const PROPS = [heldCroissant, heldCup, device, dishPlate, sponge, bus];
function reset() {
  ALL.forEach(c => { c.root.visible = false; c.root.scale.setScalar(c.o.scale || 1); });
  PROPS.forEach(p => p.visible = false); Object.values(LBL).forEach(l => l.visible = false); auras.forEach(a => a.visible = false);
  beam.visible = beamDots.visible = false; burst.visible = false; grains.visible = false;
  setGiant(.85, .25); leverP.rotation.x = -.6; bkDoor.rotation.y = 0; setGrey(victim, 0);
  FX = { flash: 0, shake: 0, flashCol: '255,255,255', vign: 0 };
}
let FX = {}; let TT = 0;
function camAt(p, t, fov = 42) { cam.position.copy(p); cam.fov = fov; cam.updateProjectionMatrix(); cam.lookAt(t); }
const hold = (c, part, prop, x, y, z) => { prop.visible = true; prop.position.copy(wp(c, part, x, y, z)); };

// ============ SHOTS ============
const SH = [];
const BKX = 300, VTX = 600;
SH[0] = (u, T) => { // city aerial
  mode('day'); aimSun(V(0, 0, 0));
  const v = ease(u); camAt(V(lerp(2, 0, v), lerp(26, 12, v), lerp(48, 26, v)), V(0, lerp(4, 3, v), lerp(-10, -4, v)), 48);
  const P = [[-5.5, 18, 0], [5.6, 12, Math.PI], [-5.2, 4, 0], [5.4, 22, Math.PI], [-5.9, -6, 0], [5.8, -2, Math.PI]];
  EX.forEach((c, i) => { const [x, z0, ry] = P[i]; pose(c, { x, z: z0 + (ry ? -1 : 1) * T * 1.4, ry, walk: T * 8 + i, amt: 1, counter: ['0' + (2 + i) + ':1' + i + ':0' + i, GREEN] }); });
  pose(ines, { x: -1.5, z: 8, ry: .4, walk: T * 9, amt: 1, counter: ['19:00:00', GREEN] }); ines.root.position.x = -1.5 + T * .3;
  EX.forEach((c, i) => aura(i, armPt(c), .7));
};
SH[1] = (u, T) => { // counter close-up on an arm
  mode('day'); aimSun(V(-5, 0, 8));
  const c = EX[4]; pose(c, { x: -5.4, z: 8, ry: Math.PI / 2, armL: [-1.45, .1], e: 'neutral', hy: -.4, hx: .35, counter: [`0${Math.max(0, 9 - Math.floor(T * 3) % 10)}:4${Math.floor(T) % 10}:${String(59 - Math.floor(T * 8) % 60).padStart(2, '0')}`, GREEN] });
  const a = armPt(c); camAt(V(a.x + lerp(.9, .7, u), a.y + lerp(1.1, .9, u), a.z + .25), V(a.x, a.y, a.z), 34);
  aura(0, a, .55);
};
SH[2] = (u, T) => { // café: pay 4 minutes
  mode('day'); aimSun(V(5, 0, -12));
  const c = EX[2]; const tx = 5.2, tz = -12;
  pose(c, { x: tx - .2, z: tz + 1.1, ry: Math.PI + .35, armL: [-1.2 * clamp(u * 3), .15], e: u > .45 ? 'surprised' : 'neutral', counter: [u < .45 ? '03:12:40' : '03:08:40', u < .45 ? GREEN : GREEN] });
  terrace.visible = true; showLabel(LBL.cafe, V(tx - .2, 2.3, tz + .4), (u - .4) / .6);
  termScr.material.emissive.set(u > .4 ? 0xff4040 : 0x22ff77);
  camAt(V(tx - 2.4, 2.1, tz - 3.4), V(tx - .1, 1.6, tz + .5), 40);
};
SH[3] = (u, T) => { // bus ticket 1h
  mode('day'); aimSun(V(5, 0, 15));
  bus.visible = true; bus.position.set(2.2, 0, lerp(-12, 8, eo(u * 1.4)));
  const c = EX[1]; pose(c, { x: 5.2, z: 15.5, ry: -Math.PI / 2 + .3, armL: [-1.3 * clamp((u - .3) * 4), .1], e: u > .55 ? 'surprised' : 'neutral', counter: [u < .55 ? '05:20:00' : '04:20:00', GREEN] });
  showLabel(LBL.bus, V(5.0, 2.6, 15.2), (u - .5) / .5);
  camAt(V(1.0, 2.2, 21), V(4.8, 1.9, 14.5), 42);
};
SH[4] = (u, T) => { // rent 1 month
  mode('day'); aimSun(V(-7, 0, -18));
  const L = EX[4], R = EX[3];
  pose(L, { x: -5.6, z: -22.5, ry: Math.PI / 2 - .5, e: 'smug', armR: [-1.2, -.1], counter: ['3 ANS', GOLD] });
  pose(R, { x: -4.0, z: -21.6, ry: -Math.PI / 2 + .5, armL: [-1.3 * clamp(u * 3), .2], e: u > .5 ? 'sad' : 'neutral', counter: [u < .5 ? '2 MOIS' : '1 MOIS', u < .5 ? GREEN : RED] });
  if (u > .25 && u < .7) setBeam(armPt(R), wp(L, 'armR', 0, -.9, .2), T, 0xff6b6b);
  showLabel(LBL.rent, V(-4.2, 2.8, -21.6), (u - .45) / .55);
  camAt(V(-1.6, 2.4, -18.4), V(-4.8, 1.8, -22), 40);
};
SH[5] = (u, T) => { // counter to zero -> extinguished
  mode('day'); aimSun(V(5, 0, 26)); scene.background = SKY.morning; scene.fog.color.set(0xd8c8b8);
  const secs = Math.max(0, 3 - Math.floor(u * 3 / .55));
  const off = clamp((u - .55) / .15);
  pose(victim, { x: 5.6, z: 26, ry: -Math.PI / 2 + .5, armL: [-1.1, .1], e: off > 0 ? 'scared' : (u > .2 ? 'scared' : 'surprised'), lookY: .6, look: -.4, hx: .25, sweat: off === 0, still: off > 0, counter: ['00:00:0' + secs, RED], blink: off > .99 ? true : undefined });
  setGrey(victim, off); victim.cplane.material.opacity = 1 - off * .9;
  if (off < 1) aura(0, armPt(victim), .7 + Math.sin(T * 30) * .15, 0xff4a4a);
  FX.flash = off > 0 && off < 1 ? (1 - off) * .5 : 0;
  pose(EX[5], { x: 4.4, z: 29, ry: -2.6, e: off > 0 ? 'scared' : 'neutral', armL: [0, .2] });
  if (u < .55) camAt(V(3.4, 2.3, 27.3), V(5.4, 2.0, 26), 36); else camAt(V(lerp(2.2, 1.8, u), 2.8, 29.8), V(5.4, 1.6, 26), 40);
};
SH[6] = (u, T) => { // the rich have centuries
  mode('day'); aimSun(V(0, 0, -45));
  pose(rich1, { x: -.9, z: -46, ry: 'cam', ryo: .3, e: 'smug', armL: [-1.1, .2], counter: ['247 ANS', GOLD] });
  pose(rich2, { x: .9, z: -46.4, ry: 'cam', ryo: -.3, e: 'smug', armL: [-.4, .1], counter: ['512 ANS', GOLD] });
  aura(0, armPt(rich1), .8, 0xffcf4a); aura(1, armPt(rich2), .8, 0xffcf4a);
  camAt(V(lerp(.3, 0, u), lerp(1.2, 1.4, u), -40.5), V(0, 2.4, -46), 42);
};
SH[7] = (u, T) => { // Valkour at bank, 1000 ans
  mode('day'); aimSun(V(0, 0, -52));
  pose(valk, { x: 0, y: 1.4, z: -54.6, ry: 0, e: 'smug', armL: [-1.25 * eo(u * 2), .1], armR: [0, .15], counter: ['1000 ANS', GOLD] });
  aura(0, armPt(valk), 1.0, 0xffcf4a);
  if (u < .5) camAt(V(lerp(-3, -2.4, u * 2), 1.1, -45), V(0, 6, -55), 46);
  else camAt(V(.8, 3.6, -51.6), V(0, 3.4, -54.6), 36);
};
SH[8] = (u, T) => { // pays croissants with weeks
  mode('bakery'); const X = BKX;
  pose(mom, { x: X - 1.5, z: -1.3, ry: 0, e: 'neutral', armR: [-1.2, -.1] });
  pose(valk, { x: X - 1.6, z: 1.6, ry: Math.PI, e: 'smug', armL: [-1.3, -.1], armR: [-1.0, .1], counter: ['1000 ANS', GOLD] });
  hold(valk, 'armR', heldCroissant, 0, -1.05, .25); heldCroissant.rotation.set(0, 0, 0);
  showLabel(LBL.rent, V(-99, 0, 0), 0);
  { const l = LBL.plus1h; l.visible = false; }
  showLabel(LBLw, V(X - 1.6, 2.9, 1.2), (u - .25) / .75);
  camAt(V(X + 1.6, 2.6, -2.4), V(X - 1.6, 2.2, 1.2), 40);
};
const LBLw = labelSprite('-2 SEMAINES', '#ffcf4a'); LBL.weeks = LBLw;
SH[9] = (u, T) => { // Inès intro
  mode('day'); aimSun(V(-2, 0, 6));
  camAt(V(lerp(.2, -.1, u), 2.3, 9.4), V(-2.5, 2.0, 6), 36);
  pose(ines, { x: -2.5, z: 6, ry: 'cam', ryo: -.2, e: u < .5 ? 'happy' : 'neutral', armL: [-1.2 * eo((u - .4) * 3), .25], mouth: 0, counter: ['19:00:00', GREEN] });
  if (u > .4) aura(0, armPt(ines), .6);
  camAt(V(lerp(.2, -.1, u), 2.3, 9.4), V(-2.5, 2.0, 6), 36);
};
SH[10] = (u, T) => { // mom bakery, offers a minute
  mode('bakery'); const X = BKX;
  pose(mom, { x: X - 1, z: -1.3, ry: .15, e: 'joy', armL: [-1.4 * eo(u * 2.5), -.1], counter: ['6 MOIS', GREEN] });
  pose(EX[0], { x: X - .6, z: 1.5, ry: Math.PI - .2, e: u > .5 ? 'happy' : 'sad', armL: [-1.3 * eo(u * 2.5), .1], counter: [u < .5 ? '00:00:41' : '00:01:41', u < .5 ? RED : GREEN] });
  if (u > .3) setBeam(armPt(mom), armPt(EX[0]), T); showLabel(LBL.plus1m, V(X - .6, 3.4, 1.4), (u - .45) / .55);
  camAt(V(X + 2.8, 2.7, 3.4), V(X - .9, 2.0, 0), 42);
};
SH[11] = (u, T) => { // old man enters with 3 seconds
  mode('bakery'); const X = BKX; bkDoor.rotation.y = -1.2 * (1 - clamp(u * 1.5 - .5));
  pose(old, { x: X + lerp(.9, .4, u), z: lerp(6.4, 3.4, ease(u)), ry: Math.PI, walk: T * 5, amt: u < .8 ? .5 : 0, lean: .2, e: 'sad', hx: .2, counter: ['00:00:03', RED] });
  aura(0, armPt(old), .6 + Math.sin(T * 25) * .1, 0xff4a4a);
  if (u < .55) camAt(V(X - 1.2, 2.2, .6), V(X + .6, 2.0, 4.5), 40);
  else { pose(old, { x: X + .4, z: 3.4, ry: Math.PI, armL: [-1.3, .2], e: 'sad', lookY: .7, hx: .3, counter: ['00:00:03', RED] }); armCam(old, .8, .9, 36); }
};
SH[12] = (u, T) => { // mom gives croissant
  mode('bakery'); const X = BKX;
  pose(mom, { x: X - .3, z: -1.2, ry: .3, e: 'smile', armR: [-1.3, .1] });
  pose(old, { x: X + .5, z: 1.5, ry: Math.PI + .3, e: u > .5 ? 'smile' : 'sad', armR: [-1.2 * eo(u * 2), 0], counter: ['00:00:03', RED] });
  hold(mom, 'armR', heldCroissant, 0, -1.05, .2); if (u > .6) heldCroissant.position.copy(wp(old, 'armR', 0, -1.05, .2));
  camAt(V(X + 5.5, 2.5, 2.6), V(X + .1, 2.0, .2), 44);
};
SH[13] = (u, T) => { // Inès gives an hour
  mode('bakery'); const X = BKX;
  pose(ines, { x: X + 1.6, z: 2.6, ry: -2.3, e: 'smile', armL: [-1.4, .4], counter: ['18:00:00', GREEN] });
  pose(old, { x: X + .7, z: 1.6, ry: .9, e: u > .5 ? 'surprised' : 'sad', armL: [-1.4, -.3], counter: [u < .5 ? '00:00:03' : '01:00:03', u < .5 ? RED : GREEN] });
  setBeam(armPt(ines), armPt(old), T); showLabel(LBL.plus1h, V(X + .7, 3.3, 1.6), (u - .35) / .65);
  camAt(V(X + .9, 2.5, -.4), V(X + 1.3, 2.0, 2.3), 40);
};
SH[14] = (u, T) => { // he takes her hand, counter races to 90 years
  mode('bakery'); const X = BKX;
  const k = clamp((u - .2) / .55); const yrs = Math.floor(Math.pow(k, 2) * 90);
  const txt = k < .05 ? '18:00:00' : (yrs < 1 ? `${String(Math.floor(k * 4000) % 24).padStart(2, '0')}:${String(Math.floor(k * 9000) % 60).padStart(2, '0')}:00` : yrs + ' ANS');
  pose(ines, { x: X + 1.6, z: 2.6, ry: -2.3, e: k > .3 ? 'surprised' : 'neutral', armL: [-1.35, .4], counter: [txt, k > .9 ? GOLD : GREEN] });
  pose(old, { x: X + .7, z: 1.6, ry: .9, e: 'smile', armL: [-1.35, -.3], counter: ['01:00:03', GREEN] });
  setBeam(armPt(old), armPt(ines), T * 3, 0xffe066);
  const a = armPt(ines); aura(0, a, .4 + k * .45, 0xffe066);
  if (u < .45) camAt(V(X + .9, 2.5, -.4), V(X + 1.3, 2.0, 2.3), 40);
  else armCam(ines, .75, .85, 34);
};
SH[15] = (u, T) => { // "the bank lies"
  mode('bakery'); const X = BKX;
  pose(old, { x: X + .7, z: 1.6, ry: 'cam', ryo: .1, e: 'talk', mouth: talk(T), hx: .1, armR: [-.6 + Math.sin(T * 4) * .1, -.2], counter: ['01:00:03', GREEN] });
  camAt(V(X + 1.6, 2.4, 4.2), V(X + .7, 2.4, 1.6), 30);
};
SH[16] = (u, T) => { // police at the door (morning)
  mode('morning'); aimSun(V(-3, 0, 2), V(-30, 25, 30));
  camAt(V(-5.6, 1.5, lerp(-3.4, -2.8, u)), V(-2.8, 2.5, 3), 42);
  pose(pol1, { x: -3.4, z: lerp(4.4, 2.0, ease(u)), ry: Math.PI - .5, walk: T * 6, amt: u < .7 ? 1 : 0, e: 'angry', blink: false });
  pose(pol2, { x: -2.2, z: lerp(5.2, 2.8, ease(u)), ry: Math.PI - .4, walk: T * 6 + 1, amt: u < .7 ? 1 : 0, e: 'angry', blink: false });
  hold(pol1, 'armR', device, 0, -1.0, .1);
  camAt(V(-5.6, 1.5, lerp(-3.4, -2.8, u)), V(-2.8, 2.5, 3), 42);
};
SH[17] = (u, T) => { // "90 years stolen, with interest"
  mode('bakery'); const X = BKX;
  pose(pol1, { x: X + .6, z: 2.6, ry: Math.PI + .3, e: 'angry', blink: false, armR: [-1.5, 0] });
  hold(pol1, 'armR', device, 0, -1.05, .15);
  pose(pol2, { x: X + 1.9, z: 3.0, ry: Math.PI - .2, e: 'angry', blink: false });
  pose(mom, { x: X - .2, z: -1.2, ry: .35, e: 'scared', sweat: 1, armL: [-.5, .3], counter: ['6 MOIS', GREEN] });
  pose(ines, { x: X - 1.6, z: -.6, ry: .5, e: 'scared', counter: ['90 ANS', GOLD] });
  if (u < .5) camAt(V(X - .6, 2.0, -.4), V(X + 1, 2.7, 2.8), 40); else camAt(V(X - 2.8, 2.4, 2.8), V(X - .8, 2.1, -.8), 42);
};
SH[18] = (u, T) => { // they empty mom's arm
  mode('bakery'); const X = BKX;
  const k = clamp(u * 1.2);
  pose(mom, { x: X - .2, z: -1.2, ry: .35, e: 'scared', tear: k > .6, armL: [-1.4, .35], counter: [k < .3 ? '6 MOIS' : k < .6 ? '2 MOIS' : '3 JOURS', k < .3 ? GREEN : RED] });
  pose(pol1, { x: X + .6, z: 1.0, ry: Math.PI + .5, e: 'angry', blink: false, armR: [-1.45, -.1] });
  hold(pol1, 'armR', device, 0, -1.05, .15);
  setBeam(armPt(mom), device.position.clone(), T * 2, 0xff6b6b);
  camAt(V(X + 2.0, 2.6, .4), V(X + .1, 1.8, -.4), 38);
};
SH[19] = (u, T) => { // 11 minutes left
  mode('bakery'); const X = BKX;
  pose(mom, { x: X - .2, z: -1.2, ry: .35, e: 'sad', tear: 1, armL: [-1.4, .35], hx: .3, lookY: .6, counter: ['00:11:00', RED] });
  const a = armPt(mom); aura(0, a, .6 + Math.sin(T * 20) * .08, 0xff4a4a);
  camAt(V(a.x + .55, a.y + 1.1, a.z + .55), V(a.x, a.y + .3, a.z), 40);
};
SH[20] = (u, T) => { // Inès runs to the bank
  mode('day'); aimSun(V(0, 0, -30));
  const z = lerp(-20, -38, u); pose(ines, { x: -1, z, ry: Math.PI, walk: T * 14, amt: 1.2, lean: .25, e: 'determined', armL: [0, 0], counter: ['90 ANS', GOLD] });
  camAt(V(-1 + Math.sin(T * 2) * .3, 1.6, z + 4.6), V(0, 4, z - 14), 48);
};
SH[21] = (u, T) => { // vault: hourglasses not gold
  mode('vault');
  pose(ines, { x: VTX + 0, z: lerp(16, 12, eo(u)), ry: Math.PI, e: 'surprised', armL: [-.3, .4], armR: [-.3, -.4], counter: ['90 ANS', GOLD] });
  const v = ease(u); camAt(V(VTX + lerp(.5, 0, v), lerp(2.6, 5.5, v), lerp(19, 16, v)), V(VTX, lerp(3, 4.5, v), -6), 54);
  updGrains(T);
};
SH[22] = (u, T) => { // names on each
  mode('vault');
  const v = ease(u); camAt(V(VTX - 4.3, 4.6, lerp(1.6, 5.4, v)), V(VTX - 6.0, 4.4, lerp(2.4, 6.4, v)), 34);
};
SH[23] = (u, T) => { // machine takes a grain each night
  mode('vault'); updGrains(T);
  const v = ease(u); camAt(V(VTX + lerp(-6, -4.5, v), lerp(7.5, 8.5, v), lerp(2, -1, v)), V(VTX, 7.5, -8), 46);
};
SH[24] = (u, T) => { // one giant hourglass: Valkour's
  mode('vault'); updGrains(T); setGiant(lerp(.7, 1, u), .3);
  const v = ease(u); camAt(V(VTX + lerp(2.5, 1.5, v), lerp(2.5, 3.5, v), lerp(-3, -5, v)), V(VTX, lerp(5, 7, v), -16), 50);
};
SH[25] = (u, T) => { // he grabs her
  mode('vault'); updGrains(T); setGiant(1, .3);
  camAt(V(VTX + .2, 2.5, .8), V(VTX, 2.3, -4.4), 40);
  pose(ines, { x: VTX + .8, z: -4.8, ry: 'cam', ryo: -eo(u * 2) * 1.2, e: 'scared', sweat: 1, counter: ['90 ANS', GOLD] });
  pose(valk, { x: VTX - .8, z: -4.0, ry: 1.2, e: 'smug', armR: [-1.4 * eo(u * 2.5), -.2], counter: ['1000 ANS', GOLD] });
};
SH[26] = (u, T) => { // "to stop this, little one..."
  mode('vault'); updGrains(T); setGiant(1, .3);
  pose(valk, { x: VTX + .9, z: -3.8, ry: 'cam', ryo: .1, e: 'talk', mouth: talk(T), hx: -.1, armL: [-1.1, .2], armR: [-1.0, -.3], counter: ['1000 ANS', GOLD] });
  camAt(V(VTX - .6, 2.4, -.8), V(VTX + .9, 2.7, -3.8), 30);
};
SH[27] = (u, T) => { // but I had 90 years
  mode('vault'); updGrains(T); setGiant(1, .3);
  pose(ines, { x: VTX - .6, z: -4.6, ry: 'cam', e: 'determined', armL: [-1.45 * eo(u * 2), .1], blink: false, counter: ['90 ANS', GOLD] });
  const a = armPt(ines); aura(0, a, 1.2, 0xffcf4a);
  camAt(V(VTX - .4, 2.3, -1.6), V(VTX - .6, 2.0, -4.6), 34);
};
SH[28] = (u, T) => { // wrist on machine, pulls lever backwards
  mode('vault'); updGrains(T, u > .6 ? -1 : 1); setGiant(1, .3);
  const k = clamp((u - .5) / .3);
  pose(ines, { x: VTX - .7, z: -5.2, ry: Math.PI - .1, e: 'determined', armL: [-1.5, .1], armR: [-1.3 - k * .9, -.15], counter: ['90 ANS', GOLD] });
  leverP.rotation.x = -.6 + k * 1.5;
  plate.material.emissiveIntensity = 1.2 + Math.sin(T * 20) * .8;
  if (u < .45) camAt(V(VTX - 2.6, 2.2, -2.8), V(VTX - .9, 1.5, -6.2), 38);
  else camAt(V(VTX + 2.6, 2.4, -3.0), V(VTX + .4, 2.0, -6.0), 40);
  FX.shake = k > 0 ? .02 : 0;
};
SH[29] = (u, T) => { // giant hourglass empties at once
  mode('vault'); updGrains(T, -1);
  const k = clamp(u / .45); setGiant(1 - k, .3 * (1 - k));
  updBurst(V(VTX, 6, -16), clamp(u / .8)); FX.flash = k > .6 ? (1 - clamp((u - .3) / .4)) * .8 : 0; FX.shake = .03 * (1 - u); FX.flashCol = '255,230,150';
  camAt(V(VTX - 3, 3, -4), V(VTX, 5.5, -16), 50);
};
SH[30] = (u, T) => { // whole city: counters relight
  mode('morning'); aimSun(V(0, 0, 10), V(-30, 25, 30));
  const v = ease(u); camAt(V(lerp(3, 1, v), lerp(16, 9, v), lerp(36, 24, v)), V(0, 2.5, 4), 46);
  const P = [[-5.4, 14], [-2, 10], [2.2, 12], [5.3, 8], [-4.6, 4], [3.4, 3]];
  EX.forEach((c, i) => { pose(c, { x: P[i][0], z: P[i][1], ry: 'cam', e: 'joy', armL: [-2.6, .2], armR: [-2.6, -.2], bob: Math.abs(Math.sin(T * 7 + i)) * .3, counter: [(20 + i * 7) + ' ANS', GREEN] }); aura(i, armPt(c), .9 + u * .6); });
  FX.flash = (1 - clamp(u * 3)) * .6; FX.flashCol = '220,255,230';
};
SH[31] = (u, T) => { // mom 30 years, neighbors decades
  mode('morning'); aimSun(V(-1, 0, 6), V(-30, 25, 30));
  camAt(V(lerp(-.6, -1, u), 2.4, 12.6), V(-1.4, 2.2, 6), 40);
  pose(mom, { x: -2.2, z: 5.6, ry: 'cam', e: 'joy', tear: 1, armL: [-1.5, .2], counter: ['30 ANS', GREEN] });
  pose(ines, { x: -1.0, z: 6.4, ry: 'cam', ryo: -.3, e: 'joy', armR: [-2.6, -.2], counter: ['60 ANS', GREEN] });
  pose(EX[0], { x: .4, z: 7.4, ry: 'cam', e: 'joy', armL: [-2.6, .2], armR: [-2.6, -.2], bob: Math.abs(Math.sin(T * 7)) * .3, counter: ['40 ANS', GREEN] });
  pose(EX[3], { x: -3.4, z: 7.8, ry: 'cam', e: 'happy', armL: [-2.6, .2], bob: Math.abs(Math.sin(T * 6 + 1)) * .3, counter: ['52 ANS', GREEN] });
  aura(0, armPt(mom), 1.1); aura(1, armPt(EX[0]), .8); aura(2, armPt(EX[3]), .8);
  camAt(V(lerp(-.6, -1, u), 2.4, 12.6), V(-1.4, 2.2, 6), 40);
};
SH[32] = (u, T) => { // Valkour: 4 minutes, price of a coffee
  mode('vault'); setGiant(0, 0);
  pose(valk, { x: VTX + .6, z: -4, ry: 'cam', e: u < .5 ? 'scared' : 'sad', sweat: 1, armL: [-1.4, .1], lookY: .6, hx: .25, counter: ['00:04:00', RED] });
  const a = armPt(valk); aura(0, a, .6 + Math.sin(T * 22) * .1, 0xff4a4a);
  if (u < .5) camAt(V(VTX + .2, 2.6, -1.4), V(VTX + .6, 2.4, -4), 34); else armCam(valk, .8, .9, 34);
};
SH[33] = (u, T) => { // he washes dishes at the bakery
  mode('bakery'); const X = BKX;
  pose(valk, { x: X + 5.3, z: -4.3, ry: Math.PI + .7, e: 'sad', hx: .3, armL: [-1.1 + Math.sin(T * 8) * .15, .2], armR: [-1.2 - Math.sin(T * 8) * .15, -.2], counter: ['00:04:00', RED] });
  valk.root.scale.setScalar(1.12);
  hold(valk, 'armR', dishPlate, 0, -1.05, .2); hold(valk, 'armL', sponge, 0, -1.05, .2);
  camAt(V(X + 1.6, 2.7, -2.6), V(X + 5.0, 2.0, -4.6), 44);
};
SH[34] = (u, T) => { // mom offers him a minute now and then
  mode('bakery'); const X = BKX;
  pose(valk, { x: X + 4.8, z: -3.6, ry: 2.2, e: u > .5 ? 'smile' : 'sad', armL: [-1.3, .1], counter: [u < .5 ? '00:04:00' : '00:05:00', u < .5 ? RED : GREEN] });
  pose(mom, { x: X + 3.6, z: -2.4, ry: -1.0, e: 'smile', armL: [-1.4, -.1], counter: ['30 ANS', GREEN] });
  setBeam(armPt(mom), armPt(valk), T); showLabel(LBL.plus1m, V(X + 4.8, 3.4, -3.6), (u - .35) / .65);
  camAt(V(X + 1.6, 2.5, -.4), V(X + 4.2, 2.1, -3.0), 40);
};
SH[35] = (u, T) => { // old man on the bench, new suit
  mode('morning'); aimSun(V(-6, 0, 30), V(-30, 25, 30));
  old.mats.forEach(m => m.color.copy(m.userData.base));
  pose(old, { x: BENCH.x + .1, y: .35, z: BENCH.z, ry: Math.PI / 2, legL: -1.5, legR: -1.5, e: 'smile', counter: ['1000 ANS', GOLD], armL: [-.4, .1] });
  oldSuit(true);
  pose(ines, { x: -2.6, z: lerp(26, 28, u), ry: -1.2, walk: T * 8, amt: u < .6 ? 1 : 0, e: u > .5 ? 'surprised' : 'neutral', look: -1, counter: ['60 ANS', GREEN] });
  camAt(V(lerp(-1.2, -2.0, u), 2.4, lerp(33.5, 32.6, u)), V(BENCH.x, 1.6, BENCH.z), 40);
};
SH[36] = (u, T) => { // key around his neck, 1000 years -> wink
  mode('morning'); aimSun(V(-6, 0, 30), V(-30, 25, 30)); oldSuit(true);
  const k = clamp((u - .55) / .2);
  pose(old, { x: BENCH.x + .1, y: .35, z: BENCH.z, ry: Math.PI / 2, legL: -1.5, legR: -1.5, e: u > .7 ? 'smug' : 'smile', blink: u > .78 && u < .86, armL: [-1.3 * k, .15], counter: ['1000 ANS', GOLD] });
  const kp = wp(old, 'body', 0, 1.55, .3);
  if (u < .5) camAt(V(kp.x + 1.9, kp.y + .4, kp.z + .3), kp, 32);
  else { const a = armPt(old); aura(0, a, 1.2, 0xffcf4a); camAt(V(BENCH.x + 3.6, 2.4, BENCH.z + 1.2), V(BENCH.x + .2, 1.9, BENCH.z), 36); }
  FX.vign = 1;
};
let suitState = null;
function oldSuit(on) {
  if (suitState === on) return; suitState = on;
  old.mats.forEach(m => { if (m.userData.orig === 0x6e5a45 || m.userData.orig === 0x4a4038) { m.userData.base.set(on ? 0x1d2a4a : m.userData.orig); m.color.copy(m.userData.base); } });
  if (!old.extra) { old.extra = new THREE.Group(); old.body.add(old.extra); box(.26, .98, .03, M(0xffffff), 0, 1.5, .28, old.extra); box(.11, .62, .04, M(0xb3242c), 0, 1.62, .3, old.extra); const k = new THREE.Group(); k.position.set(0, 1.45, .33); old.extra.add(k); const km = new THREE.MeshStandardMaterial({ color: 0xffcf4a, metalness: .9, roughness: .25, emissive: 0x553300 }); k.add(new THREE.Mesh(new THREE.TorusGeometry(.1, .028, 8, 16), km)); const s = new THREE.Mesh(new THREE.BoxGeometry(.06, .34, .05), km); s.position.y = -.24; k.add(s); const t = new THREE.Mesh(new THREE.BoxGeometry(.12, .05, .05), km); t.position.set(.07, -.36, 0); k.add(t); for (const sx of [-1, 1]) { const c = new THREE.Mesh(new THREE.CylinderGeometry(.014, .014, .62, 4), km); c.position.set(sx * .2, .24, -.02); c.rotation.z = sx * -.55; k.add(c); } }
  old.extra.visible = on;
}

// ---------- captions ----------
function caption(T) {
  let wi = -1; for (let i = 0; i < WORDS.length; i++) if (T >= WORDS[i].t) wi = i; if (wi < 0) return;
  const w = WORDS[wi]; const nt = wi + 1 < WORDS.length ? WORDS[wi + 1].t : w.t + 1.2; if (T > Math.max(nt, w.t + .5) + .6) return;
  const age = T - w.t; const sc = age < .07 ? lerp(.65, 1.12, age / .07) : age < .14 ? lerp(1.12, 1, (age - .07) / .07) : 1;
  octx.save(); octx.translate(W / 2, H * .66); octx.scale(sc, sc);
  let fs = 124; octx.font = `${fs}px Lucky`; while (octx.measureText(w.w).width > W * .86) { fs -= 6; octx.font = `${fs}px Lucky`; }
  octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round';
  octx.shadowColor = 'rgba(0,0,0,.45)'; octx.shadowOffsetY = 8; octx.shadowBlur = 6; octx.lineWidth = 20; octx.strokeStyle = '#111'; octx.strokeText(w.w, 0, 0);
  octx.shadowColor = 'transparent'; octx.fillStyle = /^\d+$/.test(w.w) ? '#7dffb0' : '#ffe14d'; octx.fillText(w.w, 0, 0);
  octx.restore();
}
window.render = (f) => {
  const T = f / SPEC.fps; TT = T;
  let i = 0; for (let k = 0; k < STARTS.length; k++) if (T >= STARTS[k]) i = k;
  const s0 = STARTS[i], s1 = i + 1 < STARTS.length ? STARTS[i + 1] : SPEC.dur; const u = clamp((T - s0) / (s1 - s0));
  suitState = suitState; reset(); oldSuit(i >= 35); SH[i](u, T); reset(); oldSuit(i >= 35); SH[i](u, T);
  if (FX.shake) { cam.position.x += Math.sin(T * 41) * FX.shake; cam.position.y += Math.sin(T * 33 + 1) * FX.shake; }
  renderer.render(scene, cam);
  octx.drawImage(glc, 0, 0);
  const g = octx.createRadialGradient(W / 2, H / 2, H * .3, W / 2, H / 2, H * .75); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, `rgba(0,0,0,${.28 + FX.vign * .2})`); octx.fillStyle = g; octx.fillRect(0, 0, W, H);
  if (FX.flash) { octx.fillStyle = `rgba(${FX.flashCol},${FX.flash})`; octx.fillRect(0, 0, W, H); }
  const fo = clamp((T - (SPEC.dur - .7)) / .7); if (fo > 0) { octx.fillStyle = `rgba(0,0,0,${fo})`; octx.fillRect(0, 0, W, H); }
  caption(T);
  return out.toDataURL('image/jpeg', .93);
};
window.READY = true;
