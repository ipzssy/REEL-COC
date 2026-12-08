import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';

const W = 1080, H = 1920;
const SPEC = await (await fetch('spec.json')).json();
await new FontFace('Lucky', 'url(Luckiest.ttf)').load().then(f => document.fonts.add(f));

// ---------- renderer ----------
const glc = document.createElement('canvas'); glc.width = W; glc.height = H;
const renderer = new THREE.WebGLRenderer({ canvas: glc, antialias: true, preserveDrawingBuffer: true });
renderer.setPixelRatio(1); renderer.setSize(W, H, false);
renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.05;
renderer.outputColorSpace = THREE.SRGBColorSpace;
const out = document.createElement('canvas'); out.width = W; out.height = H; document.body.appendChild(out);
const octx = out.getContext('2d');

const scene = new THREE.Scene();
const cam = new THREE.PerspectiveCamera(42, W / H, 0.1, 600);

// ---------- deterministic rng ----------
let seed = 7; const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);
const lerp = (a, b, t) => a + (b - a) * t;
const clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
const ease = t => t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;
const eo = t => 1 - Math.pow(1 - clamp(t), 3);
const V = (x, y, z) => new THREE.Vector3(x, y, z);

// ---------- sky ----------
function gradTex(top, bot, stars) {
  const c = document.createElement('canvas'); c.width = 16; c.height = 512; const g = c.getContext('2d');
  const gr = g.createLinearGradient(0, 0, 0, 512); gr.addColorStop(0, top); gr.addColorStop(1, bot);
  g.fillStyle = gr; g.fillRect(0, 0, 16, 512);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
const SKY_DAY = gradTex('#3f8fe6', '#cbe9ff'), SKY_NIGHT = gradTex('#050b22', '#22325e');
scene.background = SKY_DAY;
scene.fog = new THREE.Fog(0xcbe9ff, 60, 170);

// ---------- lights ----------
const hemi = new THREE.HemisphereLight(0xdcefff, 0x6f8f55, 1.25); scene.add(hemi);
const sun = new THREE.DirectionalLight(0xfff1dc, 2.4); sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048); sun.shadow.bias = -0.0004; sun.shadow.normalBias = 0.03;
Object.assign(sun.shadow.camera, { left: -26, right: 26, top: 26, bottom: -26, near: 1, far: 160 });
scene.add(sun, sun.target);
function aimSun(f) { sun.position.set(f.x + 28, f.y + 55, f.z + 22); sun.target.position.copy(f); }

// ---------- materials / helpers ----------
const MC = {};
const M = (c, o = {}) => { const k = c + JSON.stringify(o); return MC[k] || (MC[k] = new THREE.MeshStandardMaterial({ color: c, roughness: .85, metalness: 0, ...o })); };
const GC = {};
function box(w, h, d, mat, x = 0, y = 0, z = 0, parent = scene, r = 0) {
  const k = [w, h, d, r].join(); const g = GC[k] || (GC[k] = r ? new RoundedBoxGeometry(w, h, d, 3, r) : new THREE.BoxGeometry(w, h, d));
  const m = new THREE.Mesh(g, typeof mat === 'number' ? M(mat) : mat); m.position.set(x, y, z);
  m.castShadow = m.receiveShadow = true; parent.add(m); return m;
}
function sph(r, mat, x, y, z, parent = scene, det = 1) {
  const m = new THREE.Mesh(new THREE.IcosahedronGeometry(r, det), typeof mat === 'number' ? M(mat, { flatShading: true }) : mat);
  m.position.set(x, y, z); m.castShadow = m.receiveShadow = true; parent.add(m); return m;
}
function canvasTex(w, h, draw) {
  const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; return t;
}

// ---------- ground / street ----------
const ground = new THREE.Mesh(new THREE.PlaneGeometry(600, 600), M(0x8cc964)); ground.rotation.x = -Math.PI / 2; ground.receiveShadow = true; scene.add(ground);
box(8, .06, 260, 0x3a3e46, 0, .03, 0);
for (let z = -128; z < 128; z += 6) box(.22, .07, 2.6, 0xf4f4f4, 0, .04, z);
for (const s of [-1, 1]) { box(2.6, .2, 260, 0xd2d2cf, s * 5.3, .1, 0); box(.25, .24, 260, 0xa9a9a6, s * 4.1, .12, 0); }
// sidewalk tiles lines
for (let z = -128; z < 128; z += 1.6) for (const s of [-1, 1]) box(2.6, .005, .05, 0xb8b8b5, s * 5.3, .205, z);

// ---------- houses ----------
const winMats = [];
function roofGeo(w, h, d) {
  const s = new THREE.Shape(); s.moveTo(-w / 2, 0); s.lineTo(w / 2, 0); s.lineTo(0, h); s.lineTo(-w / 2, 0);
  const g = new THREE.ExtrudeGeometry(s, { depth: d, bevelEnabled: false }); g.translate(0, 0, -d / 2); return g;
}
function house(x, z, side, col, roof, opts = {}) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = side > 0 ? -Math.PI / 2 : Math.PI / 2; scene.add(g);
  const w = opts.w || 9, h = opts.h || 5.2, d = opts.d || 7;
  box(w, h, d, col, 0, h / 2, 0, g);
  const r = new THREE.Mesh(roofGeo(w + 1, 3, d + 1), M(roof)); r.position.y = h; r.castShadow = r.receiveShadow = true; g.add(r);
  // siding lines
  for (let y = .6; y < h; y += .55) box(w + .02, .05, d + .02, new THREE.MeshStandardMaterial({ color: new THREE.Color(col).multiplyScalar(.88), roughness: .9 }), 0, y, 0, g).castShadow = false;
  const wm = new THREE.MeshStandardMaterial({ color: 0x9fd3f2, roughness: .25, emissive: 0xffc46b, emissiveIntensity: 0 }); winMats.push(wm);
  const fz = d / 2 + .02;
  for (const wx of [-w / 3, w / 3]) for (const wy of (h > 4.5 ? [1.9, 3.9] : [2])) {
    box(1.7, 1.4, .12, 0xffffff, wx, wy, fz, g); box(1.45, 1.15, .14, wm, wx, wy, fz, g);
    box(.08, 1.15, .16, 0xffffff, wx, wy, fz, g); box(1.45, .08, .16, 0xffffff, wx, wy, fz, g);
    if (opts.shutters) for (const s of [-1, 1]) box(.45, 1.45, .1, opts.shutters, wx + s * 1.1, wy, fz, g);
  }
  box(1.5, 2.6, .14, 0xffffff, 0, 1.3, fz, g); box(1.25, 2.4, .16, opts.door || 0xb3242c, 0, 1.2, fz, g);
  sph(.07, 0xffd24a, .4, 1.2, fz + .1, g, 0);
  box(2.2, .25, 1.2, 0xbdbdbd, 0, .12, fz + .6, g);
  return g;
}
const COLS = [0xf3c9a2, 0xa9d7ec, 0xf5e19d, 0xd8bbe9, 0xb7e2b0, 0xf2a9a2, 0xffffff, 0x9ec3f0];
const ROOFS = [0x3c4454, 0x8c3b2e, 0x4b3a32, 0x35506e];
seed = 11;
const ALBERT_Z = 0;
for (const side of [-1, 1]) for (let z = -112; z <= 112; z += 16) {
  if (side > 0 && Math.abs(z - ALBERT_Z) < 9) continue;
  house(side * 16, z + (side < 0 ? 8 : 0), side, COLS[Math.floor(rnd() * COLS.length)], ROOFS[Math.floor(rnd() * ROOFS.length)], { h: rnd() < .5 ? 5.2 : 4.2 });
}
// picket fences (instanced)
const picketGeo = new THREE.BoxGeometry(.16, 1, .08);
const pickets = []; const rails = [];
for (const side of [-1, 1]) for (let z = -120; z <= 120; z += .42) {
  if (side > 0 && z > -10 && z < 10) continue;
  const zz = ((z % 16) + 16) % 16; if (zz > 6.8 && zz < 9.2) continue;
  pickets.push([side * 6.75, z]);
}
const pim = new THREE.InstancedMesh(picketGeo, M(0xffffff), pickets.length); pim.castShadow = pim.receiveShadow = true;
const mm = new THREE.Matrix4(); pickets.forEach((p, i) => { mm.makeTranslation(p[0], .55, p[1]); pim.setMatrixAt(i, mm); }); scene.add(pim);
for (const y of [.35, .8]) { box(.06, .1, 240, 0xffffff, -6.8, y, 0); box(.06, .1, 110, 0xffffff, 6.8, y, -65); box(.06, .1, 110, 0xffffff, 6.8, y, 65); }
// hide rails in albert lot: simpler -> albert fence is in front anyway

// trees + lamps
function tree(x, z, s = 1) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.scale.setScalar(s); scene.add(g);
  const t = new THREE.Mesh(new THREE.CylinderGeometry(.18, .26, 2.4, 6), M(0x7a4d2b)); t.position.y = 1.2; t.castShadow = true; g.add(t);
  sph(1.5, 0x5fb34a, 0, 3.3, 0, g, 0); sph(1.1, 0x6cc255, .6, 3.9, .3, g, 0); sph(1, 0x57a843, -.6, 3.7, -.3, g, 0);
  return g;
}
const lampLights = [];
function lamp(x, z) {
  const p = new THREE.Mesh(new THREE.CylinderGeometry(.07, .1, 4.4, 8), M(0x2c2f36)); p.position.set(x, 2.2, z); p.castShadow = true; scene.add(p);
  const head = box(.5, .55, .5, new THREE.MeshStandardMaterial({ color: 0xfff1c4, emissive: 0xffd27a, emissiveIntensity: .1 }), x, 4.5, z);
  box(.65, .12, .65, 0x2c2f36, x, 4.8, z);
  return head;
}
seed = 3;
for (const side of [-1, 1]) for (let z = -110; z <= 110; z += 16) {
  if (!(side > 0 && Math.abs(z) < 12)) tree(side * 9.5, z + 4 + rnd() * 3, .9 + rnd() * .3);
}
const lampHeads = [];
for (const side of [-1, 1]) for (let z = -104; z <= 104; z += 13) lampHeads.push(lamp(side * 4.5, z + (side > 0 ? 6 : 0)));
// night lights near albert lot
for (const p of [[4.5, -7], [4.5, 6], [-4.5, 0]]) { const l = new THREE.PointLight(0xffc77a, 0, 16, 1.6); l.position.set(p[0], 4.2, p[1]); scene.add(l); lampLights.push(l); }

// ---------- Albert's lot ----------
// tall plank fence along x=6.75, z -10..10, and sides
const plank = 0x9a6434, plank2 = 0x87562b;
const frontFence = [];
for (let z = -10; z <= 10; z += .5) frontFence.push(box(.12, 2.3 + (Math.round(z * 2) % 2 ? .1 : 0), .46, Math.round(z * 2) % 2 ? plank : plank2, 6.75, 1.15, z));
for (const zz of [-10.1, 10.1]) for (let x = 7; x <= 12; x += .5) box(.46, 2.3, .12, plank, x, 1.15, zz);
frontFence.push(box(.1, .14, 20.4, 0x6f4422, 6.62, .7, 0), box(.1, .14, 20.4, 0x6f4422, 6.62, 1.8, 0));
// sign "ATTENTION AU CHIEN"-like -> "PROPRIÉTÉ PRIVÉE"
const signT = canvasTex(256, 128, (g, w, h) => { g.fillStyle = '#f3efe2'; g.fillRect(0, 0, w, h); g.strokeStyle = '#b3242c'; g.lineWidth = 10; g.strokeRect(5, 5, w - 10, h - 10); g.fillStyle = '#b3242c'; g.font = 'bold 34px Lucky, sans-serif'; g.textAlign = 'center'; g.fillText('PROPRIÉTÉ', w / 2, 58); g.fillText('PRIVÉE', w / 2, 100); });
const sign = new THREE.Mesh(new THREE.PlaneGeometry(1.1, .55), new THREE.MeshStandardMaterial({ map: signT })); sign.position.set(6.66, 1.6, 2); sign.rotation.y = -Math.PI / 2; scene.add(sign); frontFence.push(sign);
// house
const albertHouse = house(16.5, 3, 1, 0x6b7c6a, 0x2f2f35, { w: 9, h: 5.2, d: 7, shutters: 0x3d4a3c, door: 0x3a2b22 });
// garage at z=-6
const gar = new THREE.Group(); gar.position.set(16, 0, -6.5); scene.add(gar);
box(7, 3.8, 5.6, 0x7c8a78, 0, 1.9, 0, gar);
box(7.4, .3, 6, 0x2f2f35, 0, 3.95, 0, gar);
// front at x=12.5 (local -x). Big door closed + small side door ajar
box(.12, 2.8, 3.2, 0xd9d4c7, -3.52, 1.4, -1, gar);
for (let y = .4; y < 2.8; y += .45) box(.14, .05, 3.2, 0xbdb7a8, -3.53, y, -1, gar);
const glow = box(.05, 2.2, 1, new THREE.MeshStandardMaterial({ color: 0xffb35c, emissive: 0xffa040, emissiveIntensity: 0 }), -3.47, 1.1, 1.6, gar);
const sideDoorPivot = new THREE.Group(); sideDoorPivot.position.set(-3.56, 0, 1.1); gar.add(sideDoorPivot);
box(.1, 2.2, 1, 0x5a3d2a, 0, 1.1, .5, sideDoorPivot);
sideDoorPivot.rotation.y = .55;
const garLight = new THREE.PointLight(0xffa850, 0, 10, 1.4); garLight.position.set(-4.2, 1.4, 1.6); gar.add(garLight);
box(1.4, .12, .12, 0x6f4422, 6.75, 0, 0).visible = false;
// gate (closed) in albert fence at z 4
// garden bushes
for (const p of [[8, 8], [8, -8], [11, 8.6]]) sph(.8, 0x4f9a3d, p[0], .6, p[1], scene, 0);
// albert's flowers
for (let i = 0; i < 8; i++) sph(.13, [0xff6b6b, 0xffd166, 0xffffff][i % 3], 7.6, .5, -6 + i * .6, scene, 0);

// ---------- balls ----------
function ballTex(kind, col = '#ffffff', col2 = '#111') {
  return canvasTex(512, 256, (g, w, h) => {
    if (kind === 'soccer') {
      g.fillStyle = col; g.fillRect(0, 0, w, h); g.fillStyle = col2;
      const pts = [[64, 128], [192, 60], [192, 196], [320, 128], [448, 60], [448, 196], [0, 20], [512, 20], [128, 236], [384, 236], [256, 10], [256, 246], [0, 236], [512, 236]];
      for (const [x, y] of pts) { g.beginPath(); for (let k = 0; k < 5; k++) { const a = k / 5 * Math.PI * 2 - Math.PI / 2; g.lineTo(x + Math.cos(a) * 30, y + Math.sin(a) * 36); } g.fill(); }
    } else if (kind === 'beach') {
      const cs = ['#ff4d4d', '#ffffff', '#3a8dff', '#ffffff', '#ffd23f', '#ffffff'];
      cs.forEach((c, i) => { g.fillStyle = c; g.fillRect(i * w / 6, 0, w / 6 + 1, h); });
    } else if (kind === 'hero') {
      g.fillStyle = '#f6f8ff'; g.fillRect(0, 0, w, h);
      g.fillStyle = '#1f5fd6'; for (const [x, y] of [[64, 128], [192, 60], [192, 196], [320, 128], [448, 60], [448, 196]]) { g.beginPath(); for (let k = 0; k < 5; k++) { const a = k / 5 * Math.PI * 2 - Math.PI / 2; g.lineTo(x + Math.cos(a) * 30, y + Math.sin(a) * 36); } g.fill(); }
      g.fillStyle = '#ffc41f'; g.beginPath(); for (let k = 0; k < 10; k++) { const a = k / 10 * Math.PI * 2 - Math.PI / 2, r = k % 2 ? 14 : 34; g.lineTo(128 + Math.cos(a) * r, 128 + Math.sin(a) * r); } g.fill();
    } else { g.fillStyle = col; g.fillRect(0, 0, w, h); g.fillStyle = col2; g.fillRect(0, h * .45, w, h * .1); g.fillRect(w * .3, 0, w * .05, h); g.fillRect(w * .8, 0, w * .05, h); }
  });
}
const ballGeo = new THREE.SphereGeometry(1, 28, 18);
function ball(kind, r = .34, c1, c2) { const m = new THREE.Mesh(ballGeo, new THREE.MeshStandardMaterial({ map: ballTex(kind, c1, c2), roughness: .5 })); m.scale.setScalar(r); m.castShadow = true; scene.add(m); m.r = r; return m; }
const heroBall = ball('hero', .36);
const strayBall = ball('soccer', .34);
const sonBall = ball('plain', .34, '#e63946', '#ffffff');

// ---------- characters ----------
function faceDraw(g, e, o) {
  const w = 256, h = 256; g.clearRect(0, 0, w, h);
  const ex = [78, 178], ey = 104;
  const big = e === 'surprised' || e === 'scared' ? 1.15 : 1;
  // cheeks
  g.fillStyle = 'rgba(255,120,130,.35)'; for (const x of [52, 204]) { g.beginPath(); g.ellipse(x, 160, 20, 12, 0, 0, 7); g.fill(); }
  const ink = '#1d1a22';
  if (o.blink || e === 'joy') {
    g.strokeStyle = ink; g.lineWidth = 10; g.lineCap = 'round';
    for (const x of ex) { g.beginPath(); if (e === 'joy') g.arc(x, ey + 8, 18, Math.PI * 1.1, Math.PI * 1.9); else { g.moveTo(x - 20, ey + 4); g.lineTo(x + 20, ey + 4); } g.stroke(); }
  } else {
    for (const x of ex) {
      const rx = 26 * big, ry = 32 * big;
      g.fillStyle = '#fff'; g.beginPath(); g.ellipse(x, ey, rx, ry, 0, 0, 7); g.fill();
      g.strokeStyle = ink; g.lineWidth = 4; g.stroke();
      const pr = e === 'scared' ? 11 : e === 'surprised' ? 14 : 18;
      const lx = (o.look || 0) * 8;
      g.fillStyle = ink; g.beginPath(); g.ellipse(x + lx, ey + 4, pr, pr * 1.15, 0, 0, 7); g.fill();
      g.fillStyle = '#fff'; g.beginPath(); g.arc(x + lx - pr * .35, ey - pr * .2, pr * .38, 0, 7); g.fill();
      if (e === 'angry') { g.fillStyle = o.skin; g.fillRect(x - 30, ey - 40, 60, 26); }
      if (e === 'sad') { g.fillStyle = o.skin; g.beginPath(); g.moveTo(x - 32, ey - 40); g.lineTo(x + 32, ey - 40); g.lineTo(x + 32 * (x < 128 ? 1 : -1), ey - 16); g.fill(); }
    }
  }
  // brows
  g.strokeStyle = o.brow || '#3b2416'; g.lineWidth = o.thickBrow ? 13 : 9; g.lineCap = 'round';
  for (const [i, x] of ex.entries()) {
    const s = i ? -1 : 1; let y1 = 58, y2 = 58;
    if (e === 'angry') { y1 = 62 + 0; y2 = 76; } if (e === 'sad' || e === 'scared') { y1 = 62; y2 = 46; }
    if (e === 'surprised') { y1 = y2 = 44; }
    g.beginPath(); g.moveTo(x - 22 * s, y1 * (s > 0 ? 1 : 1)); g.lineTo(x + 22 * s, s > 0 ? y2 : y2); g.stroke();
  }
  // mouth
  g.strokeStyle = ink; g.fillStyle = '#5a1e22'; g.lineWidth = 8;
  const my = 190;
  if (e === 'happy' || e === 'joy') { g.beginPath(); g.moveTo(98, my - 10); g.quadraticCurveTo(128, my + 40, 158, my - 10); g.closePath(); g.fill(); g.fillStyle = '#ff7b8a'; g.beginPath(); g.ellipse(128, my + 10, 14, 7, 0, 0, 7); g.fill(); }
  else if (e === 'surprised') { g.beginPath(); g.ellipse(128, my, 16, 20, 0, 0, 7); g.fill(); }
  else if (e === 'scared') { g.beginPath(); g.moveTo(100, my); for (let i = 0; i <= 8; i++) g.lineTo(100 + i * 7, my + (i % 2 ? -6 : 6)); g.stroke(); }
  else if (e === 'sad' || e === 'angry') { g.beginPath(); g.arc(128, my + 22, 26, Math.PI * 1.2, Math.PI * 1.8); g.stroke(); }
  else if (e === 'smile') { g.beginPath(); g.arc(128, my - 26, 30, Math.PI * .2, Math.PI * .8); g.stroke(); }
  else { g.beginPath(); g.arc(128, my - 18, 20, Math.PI * .25, Math.PI * .75); g.stroke(); }
  if (o.sweat) { g.fillStyle = '#7fd0ff'; g.beginPath(); g.moveTo(222, 40); g.quadraticCurveTo(240, 70, 222, 80); g.quadraticCurveTo(204, 70, 222, 40); g.fill(); }
  if (o.tear) { g.fillStyle = '#7fd0ff'; g.beginPath(); g.ellipse(ex[0] + 4, ey + 46, 7, 12, 0, 0, 7); g.fill(); }
}
const chars = {};
function makeChar(name, o) {
  const root = new THREE.Group(); scene.add(root); root.scale.setScalar(o.scale || 1);
  const body = new THREE.Group(); root.add(body);
  const skin = M(o.skin), shirt = M(o.shirt), pants = M(o.pants);
  const mkLimb = (x, y, mat, hand, isArm) => {
    const p = new THREE.Group(); p.position.set(x, y, 0); body.add(p);
    if (isArm) { box(.44, .74, .48, mat, 0, -.37, 0, p, .06); box(.42, .28, .46, skin, 0, -.86, 0, p, .06); }
    else { box(.47, .86, .5, mat, 0, -.43, 0, p, .05); box(.49, .16, .58, M(o.shoe || 0xf2f2f2), 0, -.92, .04, p, .04); }
    return p;
  };
  const legL = mkLimb(-.25, 1.0, pants, 0, 0), legR = mkLimb(.25, 1.0, pants, 0, 0);
  const torso = box(1.02, 1.02, .52, shirt, 0, 1.5, 0, body, .07);
  if (o.hoodie) { box(.62, .26, .04, M(new THREE.Color(o.shirt).multiplyScalar(.85).getHex()), 0, 1.24, .27, body, .02); box(.05, .28, .03, 0xffffff, -.13, 1.84, .27, body); box(.05, .28, .03, 0xffffff, .13, 1.84, .27, body); box(.82, .24, .26, shirt, 0, 2.0, -.2, body, .08); }
  if (o.cardigan) { box(.06, 1, .03, 0x5b3a22, 0, 1.5, .27, body); for (const y of [1.25, 1.5, 1.75]) sph(.035, 0xe9d8a6, .08, y, .28, body, 0); box(.3, .98, .03, M(o.under || 0xeeeeee), 0, 1.5, .265, body); }
  if (o.stripes) for (const y of [1.2, 1.45, 1.7]) box(1.04, .1, .54, 0xffffff, 0, y, 0, body);
  const armL = mkLimb(-.74, 1.98, shirt, 1, 1), armR = mkLimb(.74, 1.98, shirt, 1, 1);
  const neck = new THREE.Group(); neck.position.set(0, 2.02, 0); body.add(neck);
  const head = box(.88, .84, .8, skin, 0, .44, 0, neck, .12);
  const fc = document.createElement('canvas'); fc.width = fc.height = 256;
  const ft = new THREE.CanvasTexture(fc); ft.colorSpace = THREE.SRGBColorSpace;
  const face = new THREE.Mesh(new THREE.PlaneGeometry(.8, .78), new THREE.MeshStandardMaterial({ map: ft, transparent: true, roughness: .8 }));
  face.position.set(0, .44, .405); neck.add(face);
  const hair = M(o.hair || 0x3b2416);
  if (o.hairStyle === 'curly') { box(.94, .26, .86, hair, 0, .86, -.02, neck, .1); for (let i = 0; i < 9; i++) sph(.17, hair, -.32 + (i % 3) * .32, .98 + (i % 2) * .04, -.3 + Math.floor(i / 3) * .3, neck, 1); }
  if (o.hairStyle === 'short') { box(.94, .22, .86, hair, 0, .86, -.02, neck, .08); box(.94, .5, .2, hair, 0, .62, -.34, neck, .06); }
  if (o.hairStyle === 'pony') { box(.94, .24, .86, hair, 0, .86, -.02, neck, .1); box(.94, .7, .22, hair, 0, .55, -.34, neck, .08); box(.28, .5, .28, hair, 0, .55, -.6, neck, .1); sph(.1, 0xff5c8a, 0, .85, -.5, neck, 0); }
  if (o.hairStyle === 'old') { for (const s of [-1, 1]) box(.12, .34, .6, hair, s * .46, .5, -.08, neck, .05); box(.94, .3, .14, hair, 0, .5, -.4, neck, .05); }
  if (o.cap) { box(.96, .3, .9, M(o.cap), 0, .9, 0, neck, .12); box(.8, .06, .4, M(o.cap), 0, .78, .5, neck, .03); sph(.06, o.cap, 0, 1.06, 0, neck, 0); }
  if (o.beret) { const b = new THREE.Mesh(new THREE.CylinderGeometry(.55, .5, .16, 16), M(o.beret)); b.position.set(.05, .92, 0); b.rotation.z = .12; b.castShadow = true; neck.add(b); }
  if (o.mustache) box(.5, .1, .06, M(o.mustache), 0, .26, .43, neck, .03);
  if (o.beard) { box(.86, .32, .12, M(o.beard), 0, .12, .38, neck, .05); box(.5, .1, .06, M(o.beard), 0, .27, .44, neck, .03); }
  if (o.glasses) { for (const s of [-1, 1]) { const r = new THREE.Mesh(new THREE.TorusGeometry(.13, .022, 6, 16), M(0x222222)); r.position.set(s * .19, .52, .44); neck.add(r); } box(.12, .02, .02, 0x222222, 0, .54, .44, neck); }
  const c = { name, root, body, legL, legR, armL, armR, neck, face, fc, ft, o, last: '' };
  chars[name] = c; return c;
}
const hero = makeChar('hero', { skin: 0xf1c7a0, shirt: 0xff8a2b, pants: 0x2b3a67, hair: 0x4a2b17, hairStyle: 'curly', hoodie: 1, scale: .9 });
const albert = makeChar('albert', { skin: 0xeec3a0, shirt: 0x7b5233, pants: 0x9b917c, hair: 0xd9d9d9, hairStyle: 'old', cardigan: 1, under: 0xe8e2d0, mustache: 0xe6e6e6, glasses: 1, brow: '#bdbdbd', thickBrow: 1, shoe: 0x3a2b22, scale: 1.08 });
const f1 = makeChar('f1', { skin: 0x8d5a3b, shirt: 0x4caf50, pants: 0x1d1f2b, hair: 0x1c120c, hairStyle: 'short', cap: 0xd62f2f, hoodie: 1, scale: .9 });
const f2 = makeChar('f2', { skin: 0xf4d1b5, shirt: 0xff6fa8, pants: 0x5b4bd6, hair: 0xe2b04a, hairStyle: 'pony', brow: '#a8722a', scale: .86 });
const f3 = makeChar('f3', { skin: 0xd9a27a, shirt: 0x40b6e6, pants: 0x2c2c2c, hair: 0x2b1a10, hairStyle: 'curly', scale: .88 });
const grandpa = makeChar('grandpa', { skin: 0xf0c9a8, shirt: 0x3f6e4f, pants: 0x5a5148, hair: 0xffffff, hairStyle: 'old', beret: 0x1f2433, beard: 0xf5f5f5, cardigan: 1, brow: '#dddddd', scale: 1.05 });
const son = makeChar('son', { skin: 0xf2caa8, shirt: 0xd64545, pants: 0x3a5a8c, hair: 0x6b3f1f, hairStyle: 'short', stripes: 1, scale: .82 });
const kidHero = makeChar('kidHero', { skin: 0xf1c7a0, shirt: 0xffb347, pants: 0x2b3a67, hair: 0x4a2b17, hairStyle: 'curly', scale: .7 });
const extras = [
  makeChar('e1', { skin: 0xc68a62, shirt: 0xffd23f, pants: 0x30415f, hair: 0x1a1a1a, hairStyle: 'short', scale: .85 }),
  makeChar('e2', { skin: 0xf6d6bd, shirt: 0x9b5de5, pants: 0x222222, hair: 0xb5651d, hairStyle: 'pony', scale: .84 }),
  makeChar('e3', { skin: 0xf0c4a0, shirt: 0x2a9d8f, pants: 0x264653, hair: 0x3d2b1f, hairStyle: 'short', scale: 1.05 }),
  makeChar('e4', { skin: 0x7d4e33, shirt: 0xe76f51, pants: 0x3d405b, hair: 0x111111, hairStyle: 'curly', scale: 1.02 }),
];
// props held
const yellowCard = box(.32, .44, .03, new THREE.MeshStandardMaterial({ color: 0xffd400, emissive: 0x332a00 }), 0, -1.1, .1, albert.armR);
const whistle = box(.12, .08, .16, 0xc0c0c0, 0, 1.75, .3, albert.body);
const giftBox = box(.6, .5, .6, 0xe63946, 0, 0, 0); const giftRib = box(.62, .52, .12, 0xffd23f, 0, 0, 0, giftBox);

function pose(c, p = {}) {
  const r = c.root; r.visible = true;
  r.position.set(p.x ?? 0, p.y ?? 0, p.z ?? 0); let ry = p.ry ?? 0; if (ry === 'cam') ry = Math.atan2(cam.position.x - r.position.x, cam.position.z - r.position.z) + (p.ryo || 0); r.rotation.set(0, ry, 0);
  const ph = p.walk ?? 0, a = p.amt ?? 0;
  const sw = Math.sin(ph) * a;
  c.legL.rotation.set(sw * .7 + (p.legL || 0), 0, 0); c.legR.rotation.set(-sw * .7 + (p.legR || 0), 0, 0);
  const al = p.armL || [0, 0], ar = p.armR || [0, 0];
  c.armL.rotation.set(-sw * .6 + al[0], 0, -.06 + al[1]); c.armR.rotation.set(sw * .6 + ar[0], 0, .06 + ar[1]);
  c.body.position.y = Math.abs(Math.sin(ph)) * .08 * a + (p.bob || 0);
  c.body.rotation.set(p.lean || 0, 0, p.tilt || 0);
  c.neck.rotation.set(p.hx || 0, p.hy || 0, p.hz || 0);
  const key = [p.e || 'neutral', !!p.blink, p.sweat, p.tear, p.look].join();
  if (key !== c.last) { faceDraw(c.fc.getContext('2d'), p.e || 'neutral', { blink: p.blink, sweat: p.sweat, tear: p.tear, look: p.look, skin: '#' + new THREE.Color(c.o.skin).getHexString(), brow: c.o.brow, thickBrow: c.o.thickBrow }); c.ft.needsUpdate = true; c.last = key; }
}
const blinkAt = (t, off = 0) => ((t + off) % 3.1) < .12;
function placeBall(b, x, y, z, spin = 0) { b.visible = true; b.position.set(x, y + b.r, z); b.rotation.set(spin, spin * .3, 0); }
function arc(p0, p1, h, u) { const p = p0.clone().lerp(p1, u); p.y += Math.sin(Math.PI * u) * h; return p; }

// ---------- interior set (garage inside) at x=200 ----------
const IN = new THREE.Group(); IN.position.set(200, 0, 0); scene.add(IN);
box(14, .1, 12, 0x9a9a96, 0, 0, 0, IN); box(14, 6, .2, 0x8d9a8a, 0, 3, -5, IN); box(.2, 6, 12, 0x8d9a8a, -7, 3, 0, IN); box(.2, 6, 12, 0x8d9a8a, 7, 3, 0, IN);
box(14, .2, 12, 0x6b756a, 0, 6, 0, IN);
// front wall with doorway at x 3..4.2
box(8.6, 6, .2, 0x8d9a8a, -2.7, 3, 6, IN); box(2.8, 6, .2, 0x8d9a8a, 5.6, 3, 6, IN); box(1.4, 3.6, .2, 0x8d9a8a, 3.6, 4.2, 6, IN);
// shelves
const tagNames = ['LÉO', 'INÈS', 'SAMI', 'NOAH', 'JADE', 'ADAM', 'LINA', 'TOM', 'EMMA', 'RAYAN', 'LOUISE', 'HUGO', 'MAYA', 'NOLAN', 'ZOÉ', 'YANIS', 'CHLOÉ', 'ENZO', 'LÉNA', 'MILO', 'SARAH', 'ILYES', 'ROSE', 'GABIN', 'ALICE', 'KAÏS', 'JULES', 'NINA', 'ARTHUR', 'MALO'];
const kinds = [['soccer', '#ffffff', '#111111'], ['beach'], ['plain', '#ff6b6b', '#ffffff'], ['plain', '#4ea8de', '#ffffff'], ['soccer', '#ffd23f', '#222'], ['plain', '#80ed99', '#1b4332'], ['soccer', '#ffffff', '#d62828'], ['plain', '#f4a261', '#264653']];
const shelfBalls = [];
seed = 21; let ti = 0;
for (const sx of [-1]) {
  for (let lv = 0; lv < 4; lv++) {
    const y = .5 + lv * 1.25;
    box(12, .12, 1.3, 0x8a5a32, 0, y, -4.2, IN);
    for (let i = 0; i < 12; i++) {
      const k = kinds[Math.floor(rnd() * kinds.length)];
      const b = new THREE.Mesh(ballGeo, new THREE.MeshStandardMaterial({ map: ballTex(...k), roughness: .45 })); const r = .38 + rnd() * .06;
      b.scale.setScalar(r); b.position.set(-5.4 + i * .98, y + .06 + r, -4.2); b.rotation.set(rnd() * 6, rnd() * 6, 0); b.castShadow = true; IN.add(b);
      const name = tagNames[ti++ % tagNames.length];
      const tt = canvasTex(256, 96, (g, w, h) => { g.fillStyle = '#fffbe9'; g.beginPath(); g.roundRect(4, 4, w - 8, h - 8, 14); g.fill(); g.strokeStyle = '#c9a66b'; g.lineWidth = 4; g.stroke(); g.fillStyle = '#2b2b2b'; g.font = '56px Lucky, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(name, w / 2, h / 2 + 4); });
      const tag = new THREE.Mesh(new THREE.PlaneGeometry(.62, .23), new THREE.MeshStandardMaterial({ map: tt, roughness: .9 }));
      tag.position.set(b.position.x, y + .2, -4.2 + r + .06); tag.rotation.x = -.15; IN.add(tag);
      shelfBalls.push(b);
    }
  }
  for (const x of [-6, 0, 6]) box(.15, 5.2, 1.3, 0x7a4c28, x, 2.6, -4.2, IN);
}
// workbench + pump
box(3, .15, 1.2, 0x8a5a32, -5, 1.4, 2, IN); for (const p of [[-6.3, 1.5], [-3.7, 1.5], [-6.3, 2.5], [-3.7, 2.5]]) box(.12, 1.4, .12, 0x6b4426, p[0], .7, p[1], IN);
const pump = new THREE.Mesh(new THREE.CylinderGeometry(.12, .12, 1, 10), M(0xd62828)); pump.position.set(-4.4, 2, 2); IN.add(pump);
box(.2, .12, .2, 0x222222, -4.4, 2.55, 2, IN);
// bulb
const bulb = sph(.18, new THREE.MeshStandardMaterial({ color: 0xffffff, emissive: 0xffd08a, emissiveIntensity: 3 }), 0, 5.2, 0, IN, 2);
box(.02, .8, .02, 0x222222, 0, 5.6, 0, IN);
const inLight = new THREE.PointLight(0xffc98a, 0, 22, 1.2); inLight.position.set(0, 5, 0); inLight.castShadow = true; inLight.shadow.mapSize.set(1024, 1024); IN.add(inLight);
// framed photo of the son on wall
const photoT = canvasTex(200, 240, (g, w, h) => { g.fillStyle = '#6b4426'; g.fillRect(0, 0, w, h); g.fillStyle = '#e8d9b5'; g.fillRect(16, 16, w - 32, h - 32); g.fillStyle = '#d64545'; g.fillRect(70, 130, 60, 70); g.fillStyle = '#f2caa8'; g.fillRect(72, 70, 56, 56); g.fillStyle = '#6b3f1f'; g.fillRect(70, 64, 60, 16); g.fillStyle = '#222'; g.fillRect(86, 92, 8, 10); g.fillRect(108, 92, 8, 10); g.fillStyle = '#e63946'; g.beginPath(); g.arc(150, 190, 18, 0, 7); g.fill(); });
const photo = new THREE.Mesh(new THREE.PlaneGeometry(.9, 1.08), new THREE.MeshStandardMaterial({ map: photoT })); photo.position.set(3.5, 4.4, -4.88); IN.add(photo);

// ---------- flashback room (grandpa gift) uses street ----------
// confetti
const CONF = 260; const confGeo = new THREE.PlaneGeometry(.14, .22);
const conf = new THREE.InstancedMesh(confGeo, new THREE.MeshBasicMaterial({ side: THREE.DoubleSide, vertexColors: false }), CONF);
const confData = []; seed = 99; const cc = new THREE.Color();
for (let i = 0; i < CONF; i++) { confData.push([rnd() * 14 - 4, rnd() * 10, rnd() * 18 - 9, rnd() * 6, rnd() * 6, .8 + rnd()]); conf.setColorAt(i, cc.setHSL(rnd(), .85, .6)); }
scene.add(conf); conf.visible = false;
function updConf(t, cx) {
  conf.visible = true; const q = new THREE.Object3D();
  confData.forEach((d, i) => { const y = 9 - ((t * d[5] + d[1]) % 10); q.position.set(cx + d[0] + Math.sin(t * 2 + d[3]) * .4, y, d[2]); q.rotation.set(t * 3 + d[3], t * 2 + d[4], 0); q.updateMatrix(); conf.setMatrixAt(i, q.matrix); });
  conf.instanceMatrix.needsUpdate = true;
}

// ---------- modes ----------
function dayMode() {
  scene.background = SKY_DAY; scene.fog.color.set(0xcbe9ff); scene.fog.near = 60; scene.fog.far = 170;
  hemi.color.set(0xdcefff); hemi.groundColor.set(0x6f8f55); hemi.intensity = 1.25; sun.color.set(0xfff1dc); sun.intensity = 2.4;
  winMats.forEach(m => m.emissiveIntensity = 0); lampHeads.forEach(h => h.material.emissiveIntensity = .1); lampLights.forEach(l => l.intensity = 0);
  glow.material.emissiveIntensity = 0; garLight.intensity = 0; inLight.intensity = 0; renderer.toneMappingExposure = 1.05;
}
function nightMode() {
  scene.background = SKY_NIGHT; scene.fog.color.set(0x15214a); scene.fog.near = 25; scene.fog.far = 110;
  hemi.color.set(0x4a5d99); hemi.groundColor.set(0x1a2233); hemi.intensity = .55; sun.color.set(0x8fa6ff); sun.intensity = .7;
  winMats.forEach(m => m.emissiveIntensity = 1.2); lampHeads.forEach(h => h.material.emissiveIntensity = 2.5); lampLights.forEach(l => l.intensity = 30);
  glow.material.emissiveIntensity = 3; garLight.intensity = 14; renderer.toneMappingExposure = 1.15;
}
function interiorMode(lvl = 1) {
  dayMode(); scene.background = new THREE.Color(0x0d0d10); hemi.intensity = .35; hemi.color.set(0xffe2b8); sun.intensity = 0; inLight.intensity = 60 * lvl; bulb.material.emissiveIntensity = 3 * lvl;
}

// ---------- shots ----------
const ALL = Object.values(chars);
function hideAll() { ALL.forEach(c => c.root.visible = false); [heroBall, strayBall, sonBall, giftBox].forEach(b => b.visible = false); conf.visible = false; yellowCard.visible = false; whistle.visible = false; frontFence.forEach(m => m.visible = true); }
let FX = { sepia: 0, flash: 0, shake: 0, black: 0 };
function camAt(p, t, fov = 42) { cam.position.copy(p); cam.fov = fov; cam.updateProjectionMatrix(); cam.lookAt(t); }
function shake(a, T) { if (!a) return; cam.position.x += Math.sin(T * 37) * a; cam.position.y += Math.sin(T * 29 + 1) * a; }

// street kid positions near albert lot (street side of fence x~6.75, kids on road x 0..3)
const SH = [];
// 0: wide street then Albert at fence
SH[0] = (u, T, L) => {
  dayMode(); aimSun(V(2, 0, 0));
  if (u < .5) {
    const v = u / .5;
    camAt(V(lerp(-2, -1, v), lerp(14, 9, v), lerp(-34, -24, v)), V(3, 1.5, 0), 45);
    const bx = Math.sin(T * 2) * 2.5;
    pose(hero, { x: 1.5 + bx * .5, z: -4, ry: .4, walk: T * 9, amt: 1, e: 'happy', blink: blinkAt(T) });
    pose(f1, { x: -1 + bx * .3, z: -1, ry: 2.6, walk: T * 9 + 1, amt: 1, e: 'happy' });
    pose(f2, { x: 2.5, z: 1.5, ry: 3.4, walk: T * 8, amt: .7, e: 'joy' });
    placeBall(strayBall, .5 + bx * .4, Math.abs(Math.sin(T * 5)) * .6, -2.5, T * 6);
    pose(albert, { x: 9.2, z: 1, ry: -Math.PI / 2, armL: [-1.1, .9], armR: [-1.1, -.9], e: 'angry' });
  } else {
    const v = (u - .5) / .5;
    pose(albert, { x: 9.3, z: 1, ry: -Math.PI / 2, armL: [-1.25, .95], armR: [-1.25, -.95], e: 'angry', blink: blinkAt(T, 1), hz: Math.sin(T * 2) * .03 });
    camAt(V(lerp(3.6, 4.6, v), lerp(2.6, 2.9, v), lerp(2.4, 1.6, v)), V(9.3, 2.6, 1.1), 40);
  }
};
// 1: ball flies over fence; albert picks it up and leaves
SH[1] = (u, T) => {
  dayMode(); aimSun(V(6, 0, 0));
  if (u < .45) {
    const v = u / .45;
    camAt(V(-1, 2, -13), V(4, 2.5, -2.5), 46);
    pose(f1, { x: 2, z: -3, ry: Math.PI / 2 + .6, legR: v < .25 ? -1 + v * 4 : 0, armL: [.3, .5], e: v < .3 ? 'happy' : 'surprised', look: 1 });
    pose(f2, { x: 1.2, z: -1.4, ry: 'cam', ryo: .5, e: 'surprised' }); pose(f3, { x: .4, z: -3.6, ry: 'cam', ryo: .7, e: 'surprised' });
    const p = arc(V(2.6, .4, -2.8), V(9, .3, -1.5), 5.5, clamp((v - .15) / .85)); placeBall(strayBall, p.x, p.y - .34, p.z, T * 8);
  } else {
    const v = (u - .45) / .55;
    camAt(V(7.2, 4.6, -6.2), V(10, 1.2, 0), 44);
    pose(albert, { x: lerp(9.3, 11, ease(v)), z: lerp(-1, 1, v), ry: v < .4 ? -1.2 : 1.9, walk: T * 7, amt: v < .35 ? 0 : 1, armR: [-.9, 0], e: 'angry', lean: v < .35 ? .35 : 0, blink: blinkAt(T) });
    const hp = new THREE.Vector3(); albert.root.updateWorldMatrix(true, true); albert.armR.localToWorld(hp.set(0, -1.15, .25));
    if (v < .3) placeBall(strayBall, 9, 0, -1.3, 0); else { strayBall.visible = true; strayBall.position.copy(hp); }
  }
};
// 2: kids whisper
SH[2] = (u, T) => {
  dayMode(); aimSun(V(3, 0, -3));
  if (u < .5) camAt(V(lerp(-1, -.5, u * 2), 2.7, -9.5), V(2.2, 1.9, -3.5), 34);
  else { const v = (u - .5) * 2; camAt(V(lerp(.9, 1.1, v), 2.3, lerp(-.4, -.7, v)), V(2.6, 2.25, -2.6), 32); }
  pose(f1, { x: 2.6, z: -2.6, ry: 'cam', ryo: -.4, e: 'smile', armR: [-1.6, .2], hy: .2, blink: blinkAt(T, .5) });
  pose(f2, { x: 1.2, z: -2.2, ry: 'cam', ryo: .5, e: 'scared' });
  pose(hero, { x: 1.8, z: -4.0, ry: 'cam', ryo: .3, e: 'surprised', blink: blinkAt(T, 1.2), look: .5 });
  pose(f3, { x: 3.4, z: -4.3, ry: 'cam', ryo: -.6, e: 'scared' });
};
// 3: hero kicks favourite ball over fence
SH[3] = (u, T) => {
  dayMode(); aimSun(V(4, 0, -4));
  if (u < .6) {
    const v = u / .6, k = clamp(v / .3);
    camAt(V(-1, 1.5, -13), V(4, 2.6, -3), 48);
    pose(hero, { x: 2, z: -4, ry: Math.PI / 2 + .45, legR: k < 1 ? -1.3 * Math.sin(Math.PI * k) : 0, armL: [.4, .6], armR: [-.3, -.2], e: v < .35 ? 'happy' : 'surprised' });
    const p = v < .28 ? V(2.6, 0, -3.8) : arc(V(2.6, .2, -3.8), V(9.5, .5, -2), 6.5, clamp((v - .28) / .72));
    placeBall(heroBall, p.x, p.y - (v < .28 ? 0 : .36), p.z, T * 9);
  } else {
    const v = (u - .6) / .4;
    camAt(V(lerp(5.1, 4.7, v), 2.48, -3.2), V(2, 2.45, -4.1), 30);
    pose(hero, { x: 2, z: -4, ry: Math.PI / 2 - .2, e: 'scared', sweat: 1, armL: [-.5, .3], armR: [-.5, -.3] });
  }
};
// 4: friends: let it go
SH[4] = (u, T) => {
  dayMode(); aimSun(V(2, 0, -4));
  camAt(V(lerp(1.6, 1.9, u), 2.3, lerp(-10, -9.3, u)), V(1.8, 2.0, -3), 36);
  pose(f1, { x: .9, z: -3, ry: 'cam', ryo: .2, e: 'sad', armL: [0, .7], armR: [0, -.7], hz: .12, blink: blinkAt(T) });
  pose(f2, { x: 2.9, z: -2.8, ry: 'cam', ryo: -.5, e: 'neutral', armR: [-.9, -.4], blink: blinkAt(T, 1) });
  pose(f3, { x: -.1, z: -2.2, ry: 'cam', ryo: .5, e: 'sad', armL: [-.2, .3] });
  pose(hero, { x: 1.9, z: -5.2, ry: 'cam', ryo: -.2, e: 'sad', hx: .25 });
};
// 5: flashback grandpa gift (sepia)
SH[5] = (u, T) => {
  dayMode(); FX.sepia = 1;
  const gx = -2.4, gz = -30; aimSun(V(gx, 0, gz));
  camAt(V(gx + lerp(4.6, 4.0, u), 2.0, gz - .4), V(gx, 1.6, gz + .85), 36);
  pose(grandpa, { x: gx, z: gz + 1.7, ry: Math.PI - 1.0, armL: [-1.1, .2], armR: [-1.1, -.2], e: 'joy', lean: .12 });
  pose(kidHero, { x: gx + .1, z: gz, ry: 1.0, armL: [-1.0 * clamp(u * 3), .1], armR: [-1.0 * clamp(u * 3), -.1], e: u > .35 ? 'joy' : 'surprised', bob: u > .5 ? Math.abs(Math.sin(T * 9)) * .15 : 0 });
  if (u < .35) { giftBox.visible = true; giftBox.position.set(gx + .35, 1.55, gz + .85); } else { placeBall(heroBall, gx + .35, .9, gz + .7, 0); }
};
// 6: night, climb fence
SH[6] = (u, T) => {
  nightMode(); aimSun(V(6, 0, 2));
  camAt(V(lerp(1.3, 1.8, u), 1.8, lerp(7, 6, u)), V(6.6, 2.4, 2.7), 42);
  const v = ease(u); const y = clamp(v * 1.4) * 2.2, x = 6.2 + clamp((v - .55) / .45) * .9;
  pose(hero, { x, y, z: 2.8, ry: Math.PI / 2, armL: [-2.8 + Math.sin(T * 8) * .3, 0], armR: [-2.8 - Math.sin(T * 8) * .3, 0], legL: -.8 + Math.sin(T * 8) * .5, legR: -.3 - Math.sin(T * 8) * .5, e: 'scared', sweat: 1, hy: .3 });
};
// 7: garage door ajar
SH[7] = (u, T) => {
  nightMode(); aimSun(V(12, 0, -5));
  camAt(V(lerp(7.4, 8.2, u), lerp(2.2, 2, u), lerp(3.6, 2.2, u)), V(12.4, 1.4, -5), 44);
  pose(hero, { x: lerp(8.2, 10.4, u), z: lerp(-1.5, -4.4, u), ry: Math.atan2(2.2, -2.9), walk: T * 5, amt: .6, e: 'scared', lean: .15 });
};
// 8: inside reveal
SH[8] = (u, T) => {
  interiorMode(1); const v = ease(u);
  camAt(V(200 + lerp(1.8, 0.6, v), lerp(2.6, 3.2, v), lerp(5.4, 4.6, v)), V(200 + lerp(.6, 0, v), lerp(2, 2.9, v), -4), 50);
  pose(hero, { x: 201, z: 1.6, ry: Math.PI, e: 'surprised', armL: [-.3, .4], armR: [-.3, -.4] });
};
// 9: tags closeup
SH[9] = (u, T) => { interiorMode(1); const v = ease(u); camAt(V(200 + lerp(-4.6, -1.2, v), 1.95, -1.9), V(200 + lerp(-3.8, -.4, v), 1.55, -4), 34); };
// 10: voice behind
SH[10] = (u, T) => {
  interiorMode(1);
  if (u < .45) {
    camAt(V(201, 2.3, -1.0), V(201, 2.2, 1), 32);
    pose(hero, { x: 201, z: 1, ry: Math.PI, e: u > .2 ? 'scared' : 'surprised', sweat: u > .2, look: u > .2 ? -1 : 0 });
  } else {
    const v = (u - .45) / .55;
    camAt(V(lerp(199.2, 199.4, v), 2.6, lerp(-1.5, -1, v)), V(203.4, 2.3, 5.0), 34);
    inLight.intensity = 25;
    pose(albert, { x: 203.4, z: 5.0, ry: 'cam', e: 'neutral' });
    pose(hero, { x: 199.9, z: 1.5, ry: .53, e: 'scared', sweat: 1 });
  }
};
// 11: scared closeup
SH[11] = (u, T) => {
  interiorMode(.8);
  camAt(V(lerp(202.0, 201.9, u), 2.3, lerp(4.4, 4.1, u)), V(200.4, 2.0, 1.5), 32); FX.shake = .01;
  pose(hero, { x: 200.4, z: 1.5, ry: .53, e: 'scared', sweat: 1, blink: blinkAt(T), armL: [-.4, .4], armR: [-.4, -.4], hx: -.08 });
};
// 12: Albert hands the ball
SH[12] = (u, T) => {
  interiorMode(1);
  if (u < .55) camAt(V(200.36, 2.6, -.72), V(202.6, 2.4, 4.4), 36);
  else camAt(V(200.8, 2.2, 4.07), V(200.4, 2.05, 1.5), 34);
  pose(albert, { x: 202.6, z: 4.4, ry: -2.49, e: u > .25 ? 'smile' : 'neutral', armL: [-1.25, .15], armR: [-1.25, -.15], lean: .1, blink: blinkAt(T) });
  const hp = new THREE.Vector3(); albert.root.updateWorldMatrix(true, true); albert.armR.localToWorld(hp.set(-.4, -1.1, .3));
  heroBall.visible = true; heroBall.position.copy(hp); heroBall.rotation.set(0, 0, 0);
  pose(hero, { x: 200.4, z: 1.5, ry: .65, e: u < .5 ? 'surprised' : 'happy', armL: [-.9 * clamp(u * 2 - .6), .2], armR: [-.9 * clamp(u * 2 - .6), -.2] });
};
// 13: flashback son
SH[13] = (u, T) => {
  dayMode(); aimSun(V(2, 0, 4)); FX.sepia = 1;
  camAt(V(lerp(-1.5, -1, u), 2.4, lerp(-3.5, -2.8, u)), V(5, 1.3, 4.6), 40);
  pose(son, { x: lerp(4.6, 4.2, u) + Math.sin(T * 3) * .4, z: 4, ry: -1.2 + Math.sin(T * 3) * .3, walk: T * 10, amt: .8, e: 'joy' });
  placeBall(sonBall, son.root.position.x - .7, Math.abs(Math.sin(T * 6)) * .5, 4.3, T * 7);
  pose(albert, { x: 9, z: 6, ry: -1.9, e: 'happy', armL: [0, .2] }); albert.root.scale.setScalar(1.0);
};
// 14: ball rolls, son runs, flash
SH[14] = (u, T) => {
  dayMode(); aimSun(V(1, 0, 6)); FX.sepia = 1;
  camAt(V(lerp(-6, -5, u), .9, 9.5), V(1, 1, 5.8), 44);
  placeBall(sonBall, lerp(4.2, -2.5, clamp(u * 1.2)), 0, 6, -T * 8);
  pose(son, { x: lerp(5.6, 1.2, clamp(u * 1.1)), z: 6.2, ry: -Math.PI / 2, walk: T * 13, amt: 1, e: 'happy', lean: .15 });
  FX.flash = clamp((u - .72) / .2);
};
// 15: Albert sad with a ball
SH[15] = (u, T) => {
  interiorMode(.75);
  if (u < .5) camAt(V(200.1, 2.9, .6), V(199.4, 2.4, -2.6), 36);
  else camAt(V(199.8, 2.8, .6), V(199.4, 2.5, -2.6), 32);
  pose(albert, { x: 199.4, z: -2.6, ry: .15, e: 'sad', tear: u > .4, armL: [-1.0, .25], armR: [-1.0, -.25], hx: .28 });
  const hp = new THREE.Vector3(); albert.root.updateWorldMatrix(true, true); albert.armR.localToWorld(hp.set(-.4, -1.05, .3));
  sonBall.visible = true; sonBall.position.copy(hp);
};
// 16: next day, tells the street
SH[16] = (u, T) => {
  dayMode(); aimSun(V(0, 0, -8));
  const cx = 0, cz = -10;
  camAt(V(lerp(1.5, .8, u), 3.2, cz - 6.5), V(cx, 1.8, cz + 1), 46);
  pose(hero, { x: cx, z: cz, ry: 'cam', e: 'happy', armL: [-1.3 + Math.sin(T * 6) * .3, .5], armR: [-.6, -.4], blink: blinkAt(T), bob: Math.abs(Math.sin(T * 5)) * .05 });
  const ring = [[f1, -2, 2.2], [f2, -.7, 3], [f3, .8, 3], [extras[0], 2.1, 2.2], [extras[2], -3, 3.6], [extras[3], 3, 3.8], [extras[1], 2.8, .8]];
  ring.forEach(([c, dx, dz], i) => pose(c, { x: cx + dx, z: cz + dz, ry: Math.atan2(-dx, -dz), e: u > .3 + i * .05 ? 'surprised' : 'neutral', blink: blinkAt(T, i) }));
};
// 17: everyone plays in the garden (fence gone)
SH[17] = (u, T) => {
  dayMode(); aimSun(V(9, 0, 0)); frontFence.forEach(m => m.visible = false);
  camAt(V(lerp(1.6, 2.4, u), lerp(5.6, 5, u), lerp(-3, -2.4, u)), V(9.5, .8, .5), 46);
  const kids = [hero, f1, f2, f3, extras[0], extras[1]];
  kids.forEach((c, i) => { const a = T * 1.4 + i * 1.05; pose(c, { x: 9 + Math.cos(a) * 1.6, z: Math.sin(a) * 3.2, ry: Math.atan2(-Math.sin(a), 3.2 * Math.cos(a)), walk: T * 11 + i, amt: 1, e: i % 2 ? 'joy' : 'happy' }); });
  placeBall(heroBall, 9 + Math.cos(T * 2.3) * 1.2, Math.abs(Math.sin(T * 5)) * .7, Math.sin(T * 1.7) * 2.6, T * 7);
};
// 18: Albert referee
SH[18] = (u, T) => {
  dayMode(); aimSun(V(9, 0, 0)); frontFence.forEach(m => m.visible = false);
  camAt(V(lerp(1.0, 1.8, u), 3.0, lerp(-1.8, -1.4, u)), V(9.2, 2.1, 0), 42);
  yellowCard.visible = u > .25; whistle.visible = true;
  pose(albert, { x: 9.5, z: 0, ry: 'cam', e: 'joy', armR: [-2.9 * eo(u * 3), .2], armL: [0, .2], bob: Math.abs(Math.sin(T * 6)) * .05 });
  const kids = [[hero, 8.2, -1.6], [f1, 8.3, 1.6], [f2, 8.6, -3.4], [f3, 9.6, 2.4], [extras[0], 9.8, -2.4]];
  kids.forEach(([c, x, z], i) => pose(c, { x, z, ry: 'cam', ryo: z > 0 ? .3 : -.3, e: 'joy', armL: [-2.8, .3], armR: [-2.8, -.3], bob: Math.abs(Math.sin(T * 8 + i)) * .3 }));
  updConf(T, 8);
};

// ---------- captions ----------
function caption(T) {
  let sh = null; for (const s of SPEC.shots) if (T >= s.vs - .05 && T < s.end) sh = s;
  if (!sh) return; let wi = -1; sh.words.forEach((w, i) => { if (T >= w.t) wi = i; }); if (wi < 0) return;
  const w = sh.words[wi]; const age = T - w.t;
  const sc = age < .08 ? lerp(.6, 1.12, age / .08) : age < .16 ? lerp(1.12, 1, (age - .08) / .08) : 1;
  octx.save(); octx.translate(W / 2, H * .64); octx.scale(sc, sc);
  let fs = 118; octx.font = `${fs}px Lucky`; while (octx.measureText(w.w).width > W * .86) { fs -= 6; octx.font = `${fs}px Lucky`; }
  octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round';
  octx.shadowColor = 'rgba(0,0,0,.45)'; octx.shadowOffsetY = 8; octx.shadowBlur = 6;
  octx.lineWidth = 20; octx.strokeStyle = '#111'; octx.strokeText(w.w, 0, 0);
  octx.shadowColor = 'transparent'; octx.fillStyle = '#ffe14d'; octx.fillText(w.w, 0, 0);
  octx.restore();
}

// ---------- frame ----------
window.render = (f) => {
  const T = f / SPEC.fps;
  let i = SPEC.shots.length - 1; for (let k = 0; k < SPEC.shots.length; k++) if (T < SPEC.shots[k].end) { i = k; break; }
  const s = SPEC.shots[i]; const u = clamp((T - s.start) / (s.end - s.start));
  FX = { sepia: 0, flash: 0, shake: 0 }; hideAll(); albert.root.scale.setScalar(1.08);
  SH[i](u, T, s); hideAll(); albert.root.scale.setScalar(1.08); FX = { sepia: 0, flash: 0, shake: 0 }; SH[i](u, T, s);
  shake(FX.shake, T);
  renderer.render(scene, cam);
  octx.filter = FX.sepia ? 'sepia(.95) saturate(1.25) contrast(1.08) brightness(1.05)' : 'none';
  octx.drawImage(glc, 0, 0); octx.filter = 'none';
  if (FX.sepia) { const g = octx.createRadialGradient(W / 2, H / 2, H * .25, W / 2, H / 2, H * .7); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(40,20,0,.55)'); octx.fillStyle = g; octx.fillRect(0, 0, W, H); }
  if (FX.flash) { octx.fillStyle = `rgba(255,255,255,${FX.flash})`; octx.fillRect(0, 0, W, H); }
  // fade in from black at very start, fade out at end
  const fo = clamp((T - (SPEC.dur - .6)) / .6); if (fo > 0) { octx.fillStyle = `rgba(0,0,0,${fo})`; octx.fillRect(0, 0, W, H); }
  caption(T);
  return out.toDataURL('image/jpeg', .93);
};
window.READY = true;
