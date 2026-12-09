// Moteur v3 — style « cinéma » (référence 2) : têtes cubiques, éclairage chaud, bloom, profondeur de champ,
// damier, suspensions, compteurs néon, jump-cuts de zoom calés sur les mots, sous-titres Montserrat jaunes.
import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { BokehPass } from 'three/addons/postprocessing/BokehPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
export { THREE };
export const W = 1080, H = 1920, FPS = 30, RS = .75; // rendu 3D à 810x1440 puis agrandi (la référence est en 576x1024)
export const SPEC = await (await fetch('../s' + (window.STORY || '6') + '/spec.json')).json();
await document.fonts.load('800 80px Mont'); await document.fonts.load('900 80px Mont');
export const WORDS = SPEC.shots.flatMap(s => s.words);
export const lerp = (a, b, t) => a + (b - a) * t, clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x));
export const ease = t => { t = clamp(t); return t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2; }, eo = t => 1 - Math.pow(1 - clamp(t), 3);
export const V = (x, y, z) => new THREE.Vector3(x, y, z);
let seed = 7; export const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647); export const setSeed = s => seed = s;

const glc = document.createElement('canvas'); glc.width = W * RS; glc.height = H * RS;
export const renderer = new THREE.WebGLRenderer({ canvas: glc, antialias: true, preserveDrawingBuffer: true });
renderer.setSize(W * RS, H * RS, false);
renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.0; renderer.outputColorSpace = THREE.SRGBColorSpace;
const out = document.createElement('canvas'); out.width = W; out.height = H; document.body.appendChild(out);
export const octx = out.getContext('2d');
export const scene = new THREE.Scene();
export const cam = new THREE.PerspectiveCamera(38, W / H, 0.05, 900);
const pmrem = new THREE.PMREMGenerator(renderer); const ENV = pmrem.fromScene(new RoomEnvironment(), .04).texture; scene.environment = ENV; scene.environmentIntensity = .35;

const composer = new EffectComposer(renderer); composer.setSize(W * RS, H * RS);
composer.addPass(new RenderPass(scene, cam));
export const bokeh = new BokehPass(scene, cam, { focus: 10, aperture: .0025, maxblur: .006 }); composer.addPass(bokeh);
export const bloom = new UnrealBloomPass(new THREE.Vector2(W * RS, H * RS), .55, .55, .86); composer.addPass(bloom);
composer.addPass(new OutputPass());

// ---------- lumières ----------
export const hemi = new THREE.HemisphereLight(0xffffff, 0x8a7a66, 1.2); scene.add(hemi);
export const sun = new THREE.DirectionalLight(0xffe2b8, 2.6); sun.castShadow = true; sun.shadow.mapSize.set(2048, 2048);
Object.assign(sun.shadow.camera, { left: -40, right: 40, top: 40, bottom: -40, near: 1, far: 220 }); sun.shadow.bias = -.0005; sun.shadow.radius = 5; scene.add(sun, sun.target);
function grad(stops) { const c = document.createElement('canvas'); c.width = 4; c.height = 512; const g = c.getContext('2d'); const gr = g.createLinearGradient(0, 0, 0, 512); stops.forEach(([o, col]) => gr.addColorStop(o, col)); g.fillStyle = gr; g.fillRect(0, 0, 4, 512); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t; }
export const SKY = { day: grad([[0, '#6f9fe0'], [.6, '#b9d3ee'], [1, '#f2e6d2']]), dusk: grad([[0, '#4e5c9a'], [.5, '#d99aa6'], [1, '#f6c99a']]), night: grad([[0, '#070b1c'], [1, '#1b2340']]), black: new THREE.Color(0x050403) };
scene.fog = new THREE.Fog(0xe9dcc6, 60, 420);
export function look(m) { // ambiances: day, dusk, night, interior (lampes chaudes), cave (sombre doré)
  const L = { day: [SKY.day, 0xe9dcc6, 60, 420, 1.15, 2.7, 0xffe2b8, 1.0, .35], dusk: [SKY.dusk, 0xe7b59f, 40, 380, .8, 2.0, 0xffa970, .95, .25], night: [SKY.night, 0x141a30, 30, 260, .32, .5, 0x8fa4ff, 1.15, .12], interior: [SKY.black, 0x1a120a, 40, 200, .35, 0, 0xffffff, 1.05, .25], cave: [SKY.black, 0x0b0703, 12, 120, .12, 0, 0xffffff, 1.1, .12] }[m] || [];
  scene.background = L[0]; scene.fog.color.set(L[1]); scene.fog.near = L[2]; scene.fog.far = L[3]; hemi.intensity = L[4]; sun.intensity = L[5]; sun.color.set(L[6]); renderer.toneMappingExposure = L[7]; scene.environmentIntensity = L[8];
  hemi.color.set(m === 'night' ? 0x6c7cc8 : 0xfff1dc); hemi.groundColor.set(m === 'night' ? 0x1a1a2a : 0x6e5a44);
}
export function aimSun(f, off = V(-30, 45, 28)) { sun.position.copy(f).add(off); sun.target.position.copy(f); }

// ---------- primitives ----------
const MC = {}; export const M = (c, o = {}) => { const k = c + JSON.stringify(o); return MC[k] || (MC[k] = new THREE.MeshStandardMaterial({ color: c, roughness: .7, ...o })); };
const mat = m => typeof m === 'number' ? M(m) : m;
export function group(x = 0, y = 0, z = 0, p = scene, ry = 0) { const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.y = ry; p.add(g); return g; }
export function box(w, h, d, m, x = 0, y = 0, z = 0, p = scene, r = 0) { const g = r > 0 ? new RoundedBoxGeometry(w, h, d, 2, Math.min(r, w / 2, h / 2, d / 2)) : new THREE.BoxGeometry(w, h, d); const o = new THREE.Mesh(g, Array.isArray(m) ? m.map(mat) : mat(m)); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; p.add(o); return o; }
export function cyl(rt, rb, h, m, x = 0, y = 0, z = 0, p = scene, seg = 20) { const o = new THREE.Mesh(new THREE.CylinderGeometry(rt, rb, h, seg), mat(m)); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; p.add(o); return o; }
export function sph(r, m, x = 0, y = 0, z = 0, p = scene, det = 2) { const o = new THREE.Mesh(new THREE.IcosahedronGeometry(r, det), mat(m)); o.position.set(x, y, z); o.castShadow = o.receiveShadow = true; p.add(o); return o; }
export function plane(w, h, m, x, y, z, p = scene, rx = 0, ry = 0) { const o = new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat(m)); o.position.set(x, y, z); o.rotation.set(rx, ry, 0); o.receiveShadow = true; p.add(o); return o; }
export function ctex(w, h, draw, rep) { const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; if (rep) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(rep[0], rep[1]); } return t; }
export const emis = (c, k = 3) => new THREE.MeshStandardMaterial({ color: c, emissive: c, emissiveIntensity: k, roughness: .4 });
export function label(txt, w, h, o = {}, p = scene) { const t = ctex(o.cw || 1024, o.ch || 256, (g, cw, ch) => { if (o.bg) { g.fillStyle = o.bg; g.fillRect(0, 0, cw, ch); } g.fillStyle = o.color || '#fff'; g.font = `${o.weight || 900} ${o.fs || 150}px ${o.font || 'Mont'}`; g.textAlign = 'center'; g.textBaseline = 'middle'; if (o.stroke) { g.lineWidth = o.stroke; g.strokeStyle = o.sc || '#000'; g.strokeText(txt, cw / 2, ch / 2 + 6); } g.fillText(txt, cw / 2, ch / 2 + 6); }); const m = o.emissive ? new THREE.MeshStandardMaterial({ map: t, emissiveMap: t, emissive: 0xffffff, emissiveIntensity: o.emissive, transparent: !o.bg, roughness: .5 }) : new THREE.MeshStandardMaterial({ map: t, transparent: !o.bg, roughness: .6 }); const pl = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m); p.add(pl); return pl; }

// textures
export const T = {
  checker: ctex(256, 256, (g) => { for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) { g.fillStyle = (i + j) % 2 ? '#141414' : '#ece6da'; g.fillRect(i * 64, j * 64, 64, 64); } }, [1, 1]),
  tiles: ctex(256, 256, (g) => { g.fillStyle = '#d9d2c4'; g.fillRect(0, 0, 256, 256); g.fillStyle = '#f7f3ea'; for (let y = 0; y < 8; y++) for (let x = 0; x < 4; x++) g.fillRect((x * 64 + (y % 2) * 32) % 256 + 2, y * 32 + 2, 60, 28); }, [1, 1]),
  wood: ctex(256, 256, (g) => { g.fillStyle = '#6b3f22'; g.fillRect(0, 0, 256, 256); for (let i = 0; i < 60; i++) { g.strokeStyle = `rgba(${30 + rnd() * 40},${15 + rnd() * 20},5,.35)`; g.lineWidth = 1 + rnd() * 3; const y = rnd() * 256; g.beginPath(); g.moveTo(0, y); g.bezierCurveTo(80, y + rnd() * 10 - 5, 170, y + rnd() * 10 - 5, 256, y); g.stroke(); } }, [1, 1]),
  grass: ctex(256, 256, (g) => { g.fillStyle = '#58b83a'; g.fillRect(0, 0, 256, 256); for (let i = 0; i < 900; i++) { g.fillStyle = `rgba(${40 + rnd() * 50},${140 + rnd() * 70},${30},.35)`; g.fillRect(rnd() * 256, rnd() * 256, 3, 6); } }, [40, 40]),
  pave: ctex(256, 256, (g) => { g.fillStyle = '#9a958d'; g.fillRect(0, 0, 256, 256); g.strokeStyle = '#7f7a72'; g.lineWidth = 3; for (let i = 0; i <= 256; i += 64) { g.beginPath(); g.moveTo(i, 0); g.lineTo(i, 256); g.stroke(); g.beginPath(); g.moveTo(0, i); g.lineTo(256, i); g.stroke(); } }, [1, 1]),
  asphalt: ctex(256, 256, (g) => { g.fillStyle = '#3d3f44'; g.fillRect(0, 0, 256, 256); for (let i = 0; i < 1500; i++) { g.fillStyle = `rgba(255,255,255,${rnd() * .05})`; g.fillRect(rnd() * 256, rnd() * 256, 2, 2); } }, [1, 1]),
  stucco: ctex(256, 256, (g) => { g.fillStyle = '#e8d8bd'; g.fillRect(0, 0, 256, 256); for (let i = 0; i < 2500; i++) { g.fillStyle = `rgba(120,90,50,${rnd() * .06})`; g.fillRect(rnd() * 256, rnd() * 256, 3, 3); } }, [1, 1]),
};
export function rep(t, x, y) { const c = t.clone(); c.needsUpdate = true; c.wrapS = c.wrapT = THREE.RepeatWrapping; c.repeat.set(x, y); return c; }

// ---------- personnages R6 (tête cubique, visage 2D) ----------
export const SKIN = 0xf1d2a8;
const faceCache = {};
function faceTex(e, o) {
  const k = e + (o.glasses ? 'g' : '') + (o.mus ? 'm' : '') + (o.dark ? 'd' : '') + (o.lash ? 'l' : ''); if (faceCache[k]) return faceCache[k];
  return faceCache[k] = ctex(256, 256, (g) => {
    const ink = '#1b1410'; g.lineCap = 'round'; g.lineJoin = 'round';
    const eye = (x, y, sx = 1, sy = 1, cl = false) => { if (cl) { g.strokeStyle = ink; g.lineWidth = 9; g.beginPath(); g.arc(x, y + 6, 16, Math.PI * 1.1, Math.PI * 1.9); g.stroke(); return; } g.fillStyle = ink; g.beginPath(); g.ellipse(x, y, 13 * sx, 19 * sy, 0, 0, 7); g.fill(); g.fillStyle = '#fff'; g.beginPath(); g.arc(x + 4 * sx, y - 7 * sy, 4.5, 0, 7); g.fill(); };
    const brow = (x, y, a, w = 34) => { g.strokeStyle = ink; g.lineWidth = 10; g.beginPath(); g.moveTo(x - w / 2 * Math.cos(a), y - w / 2 * Math.sin(a)); g.lineTo(x + w / 2 * Math.cos(a), y + w / 2 * Math.sin(a)); g.stroke(); };
    g.fillStyle = 'rgba(240,120,120,.45)'; g.beginPath(); g.ellipse(62, 158, 22, 13, 0, 0, 7); g.ellipse(194, 158, 22, 13, 0, 0, 7); g.fill();
    const E = { neutral: [0, 0, 'flat'], smile: [0, 0, 'smile'], happy: [-.15, .15, 'open', 1], angry: [.45, -.45, 'frown'], shock: [-.2, .2, 'o', 1.25], sad: [-.4, .4, 'frown'], worried: [-.35, .35, 'wave'], smug: [.2, -.05, 'smirk'], scared: [-.4, .4, 'o', 1.2], determined: [.3, -.3, 'flat'], joy: [-.15, .15, 'open', 1, true], sleep: [0, 0, 'flat', 1, true], evil: [.45, -.45, 'grin'] }[e] || [0, 0, 'flat'];
    const [bl, br, mo, es = 1, closed = false] = E;
    eye(88, 112, es, es, closed); eye(168, 112, es, es, closed);
    brow(86, 70, bl); brow(170, 70, br);
    if (o.lash) { g.strokeStyle = ink; g.lineWidth = 5; g.beginPath(); g.moveTo(70, 100); g.lineTo(62, 94); g.moveTo(186, 100); g.lineTo(194, 94); g.stroke(); }
    g.strokeStyle = ink; g.fillStyle = '#7a1f1f'; g.lineWidth = 7;
    if (mo === 'flat') { g.beginPath(); g.moveTo(110, 182); g.lineTo(146, 182); g.stroke(); }
    if (mo === 'smile') { g.beginPath(); g.arc(128, 166, 22, .25 * Math.PI, .75 * Math.PI); g.stroke(); }
    if (mo === 'open') { g.beginPath(); g.moveTo(100, 172); g.quadraticCurveTo(128, 214, 156, 172); g.closePath(); g.fill(); g.stroke(); }
    if (mo === 'grin') { g.fillStyle = '#c4262e'; g.beginPath(); g.moveTo(98, 174); g.quadraticCurveTo(128, 200, 158, 174); g.closePath(); g.fill(); g.stroke(); }
    if (mo === 'frown') { g.beginPath(); g.arc(128, 200, 22, 1.25 * Math.PI, 1.75 * Math.PI); g.stroke(); }
    if (mo === 'o') { g.beginPath(); g.ellipse(128, 186, 13, 17, 0, 0, 7); g.fill(); g.stroke(); }
    if (mo === 'wave') { g.beginPath(); g.moveTo(106, 186); g.quadraticCurveTo(117, 176, 128, 186); g.quadraticCurveTo(139, 196, 150, 186); g.stroke(); }
    if (mo === 'smirk') { g.beginPath(); g.moveTo(108, 184); g.quadraticCurveTo(136, 192, 152, 174); g.stroke(); }
    if (o.mus) { g.fillStyle = '#2a1a12'; g.beginPath(); g.ellipse(108, 160, 22, 9, .2, 0, 7); g.ellipse(148, 160, 22, 9, -.2, 0, 7); g.fill(); }
    if (o.glasses) { g.strokeStyle = '#2b2b2b'; g.lineWidth = 6; g.beginPath(); g.arc(88, 114, 27, 0, 7); g.moveTo(195, 114); g.arc(168, 114, 27, 0, 7); g.moveTo(115, 112); g.lineTo(141, 112); g.stroke(); }
  });
}
function shirtTex(kind, c) {
  return ctex(256, 256, (g) => {
    const hex = '#' + c.toString(16).padStart(6, '0'); g.fillStyle = hex; g.fillRect(0, 0, 256, 256);
    if (kind === 'suit') { g.fillStyle = '#f4f1ea'; g.beginPath(); g.moveTo(88, 0); g.lineTo(128, 150); g.lineTo(168, 0); g.fill(); g.fillStyle = '#c4161c'; g.beginPath(); g.moveTo(120, 10); g.lineTo(136, 10); g.lineTo(140, 150); g.lineTo(128, 172); g.lineTo(116, 150); g.fill(); g.strokeStyle = 'rgba(0,0,0,.5)'; g.lineWidth = 4; g.beginPath(); g.moveTo(88, 0); g.lineTo(128, 150); g.lineTo(168, 0); g.stroke(); g.fillStyle = '#e9e2d0'; g.beginPath(); g.moveTo(186, 80); g.lineTo(206, 80); g.lineTo(196, 96); g.fill(); }
    if (kind === 'jacket') { g.strokeStyle = 'rgba(0,0,0,.35)'; g.lineWidth = 5; g.beginPath(); g.moveTo(128, 0); g.lineTo(128, 256); g.stroke(); g.fillStyle = '#f2efe6'; g.fillRect(104, 0, 48, 26); g.fillStyle = 'rgba(0,0,0,.18)'; g.fillRect(30, 150, 60, 50); g.fillRect(166, 150, 60, 50); }
    if (kind === 'apron') { g.fillStyle = '#f3efe5'; g.fillRect(52, 40, 152, 216); g.fillRect(84, 0, 16, 40); g.fillRect(156, 0, 16, 40); g.fillStyle = 'rgba(0,0,0,.1)'; g.fillRect(90, 150, 76, 50); }
    if (kind === 'police') { g.fillStyle = 'rgba(0,0,0,.25)'; g.fillRect(124, 0, 8, 256); g.fillStyle = '#e8c547'; for (let y = 40; y < 240; y += 45) { g.beginPath(); g.arc(112, y, 6, 0, 7); g.fill(); } g.fillStyle = '#d8d8e0'; g.fillRect(160, 60, 40, 30); g.fillStyle = '#c9a63a'; g.beginPath(); g.moveTo(180, 64); g.lineTo(196, 72); g.lineTo(190, 88); g.lineTo(170, 88); g.lineTo(164, 72); g.fill(); }
    if (kind === 'pyjama') { g.fillStyle = 'rgba(255,255,255,.55)'; for (let x = 0; x < 256; x += 36) g.fillRect(x, 0, 14, 256); }
    if (kind === 'sweater') { g.fillStyle = 'rgba(255,255,255,.18)'; g.fillRect(0, 210, 256, 46); g.fillStyle = 'rgba(0,0,0,.15)'; g.beginPath(); g.arc(128, 0, 50, 0, Math.PI); g.fill(); }
  });
}
export const chars = {};
export function makeChar(name, o) {
  const root = new THREE.Group(); scene.add(root);
  const torsoC = o.shirt ?? 0x335577, pantsC = o.pants ?? 0x2a3550, skin = o.skin ?? SKIN;
  const tt = shirtTex(o.kind || 'plain', torsoC); const tm = M(torsoC); const front = new THREE.MeshStandardMaterial({ map: tt, roughness: .75 });
  const hips = new THREE.Group(); hips.position.y = 2; root.add(hips);
  const torso = box(2, 2, 1, [tm, tm, tm, tm, front, tm], 0, 1, 0, hips, .06);
  const neck = new THREE.Group(); neck.position.y = 2; hips.add(neck);
  const head = box(1.25, 1.25, 1.25, M(skin), 0, .66, 0, neck, .2);
  const faceM = new THREE.MeshBasicMaterial({ map: faceTex('neutral', o), transparent: true, toneMapped: true }); faceM.color.set(0xd8c8b8);
  const face = new THREE.Mesh(new THREE.PlaneGeometry(1.12, 1.12), faceM); face.position.set(0, .64, .632); neck.add(face);
  const mkLimb = (x, y, c, parent, w = .95) => { const piv = new THREE.Group(); piv.position.set(x, y, 0); parent.add(piv); const m = box(w, 2, w, M(c), 0, -1, 0, piv, .07); return piv; };
  const armL = mkLimb(-1.5, 1.95, o.sleeve ?? torsoC, hips), armR = mkLimb(1.5, 1.95, o.sleeve ?? torsoC, hips);
  // mains (couleur peau)
  box(.96, .45, .96, M(skin), 0, -1.78, 0, armL, .08); box(.96, .45, .96, M(skin), 0, -1.78, 0, armR, .08);
  const legL = mkLimb(-.5, 0, pantsC, hips, .98), legR = mkLimb(.5, 0, pantsC, hips, .98);
  box(1, .3, 1.15, M(o.shoes ?? 0x2b2018), 0, -1.88, .07, legL, .08); box(1, .3, 1.15, M(o.shoes ?? 0x2b2018), 0, -1.88, .07, legR, .08);
  const hc = o.hair, hm = hc != null ? M(hc, { roughness: .9 }) : null;
  if (o.hairStyle === 'bun' && hm) { box(1.32, .5, 1.32, hm, 0, 1.2, 0, neck, .15); box(1.32, 1.1, .35, hm, 0, .8, -.5, neck, .1); sph(.38, hm, 0, 1.55, -.25, neck, 1); }
  if (o.hairStyle === 'pony' && hm) { box(1.34, .45, 1.34, hm, 0, 1.22, 0, neck, .15); box(1.34, 1.2, .32, hm, 0, .8, -.52, neck, .1); box(.45, 1.1, .45, hm, 0, .55, -.85, neck, .12); box(.25, .9, 1.2, hm, -.6, .85, 0, neck, .08); box(.25, .9, 1.2, hm, .6, .85, 0, neck, .08); }
  if (o.hairStyle === 'short' && hm) { box(1.33, .42, 1.33, hm, 0, 1.24, 0, neck, .14); box(1.33, .7, .3, hm, 0, .95, -.52, neck, .1); box(.4, .3, .3, hm, .35, 1.05, .6, neck, .08); }
  if (o.hairStyle === 'bald' && hm) { box(.2, .5, 1, hm, -.66, .6, -.05, neck, .06); box(.2, .5, 1, hm, .66, .6, -.05, neck, .06); }
  if (o.hat === 'top') { cyl(.62, .62, .08, M(0x141414), 0, 1.3, 0, neck, 24); cyl(.44, .46, .95, M(0x141414), 0, 1.78, 0, neck, 24); cyl(.465, .465, .14, M(0x7a1218), 0, 1.42, 0, neck, 24); }
  if (o.hat === 'cap') { box(1.36, .42, 1.36, M(0x141a24), 0, 1.38, 0, neck, .12); box(1.36, .08, .5, M(0x0c0c10), 0, 1.18, .82, neck, .03); box(.5, .3, .05, M(0xd4b24a, { metalness: .6, roughness: .3 }), 0, 1.38, .69, neck, .02); }
  // compteur au poignet gauche
  const ctr = new THREE.Group(); ctr.position.set(0, -1.35, .5); armL.add(ctr);
  box(1.05, .6, .16, M(0x111111, { roughness: .35 }), 0, 0, 0, ctr, .06);
  const scr = new THREE.Mesh(new THREE.PlaneGeometry(.86, .4), new THREE.MeshBasicMaterial({ color: 0x000000 })); scr.position.z = .085; ctr.add(scr);
  const c = { name, root, hips, torso, neck, head, face, faceM, armL, armR, legL, legR, o, e: '', ctr, scr, ctxt: '' };
  chars[name] = c; root.visible = false; if (o.scale) root.scale.setScalar(o.scale); return c;
}
export function setFace(c, e) { if (c.e === e) return; c.e = e; c.faceM.map = faceTex(e, c.o); c.faceM.needsUpdate = true; }
const ctrCache = {};
export function counterTex(txt, col = '#43f3e4', rim = false) { const k = txt + col + rim; return ctrCache[k] || (ctrCache[k] = ctex(1024, 430, (g) => {
  g.fillStyle = '#05080a'; g.fillRect(0, 0, 1024, 430);
  if (rim) { const rr = (x, y, w, h, r) => { g.beginPath(); g.moveTo(x + r, y); g.arcTo(x + w, y, x + w, y + h, r); g.arcTo(x + w, y + h, x, y + h, r); g.arcTo(x, y + h, x, y, r); g.arcTo(x, y, x + w, y, r); g.closePath(); };
    g.shadowColor = col; g.shadowBlur = 40; g.strokeStyle = col; g.lineWidth = 26; rr(26, 26, 972, 378, 60); g.stroke(); g.shadowBlur = 0; g.strokeStyle = 'rgba(255,255,255,.55)'; g.lineWidth = 6; rr(26, 26, 972, 378, 60); g.stroke(); }
  let fs = 300; g.font = `800 ${fs}px Mont`; while (g.measureText(txt).width > 880) { fs -= 10; g.font = `800 ${fs}px Mont`; }
  g.textAlign = 'center'; g.textBaseline = 'middle'; g.shadowColor = col; g.shadowBlur = 50; g.fillStyle = col; g.fillText(txt, 512, 232); g.shadowBlur = 14; g.fillStyle = '#ffffff'; g.globalAlpha = .6; g.fillText(txt, 512, 232); })); }
export function setCounter(c, txt, col) { const k = txt + col; if (c.ctxt === k) return; c.ctxt = k; c.scr.material = new THREE.MeshBasicMaterial({ map: counterTex(txt, col), toneMapped: false }); }
// pose: {x,z,y,ry,e,armL:[rx,rz],armR,walk,run,talk,jump,still,look}
export let TT = 0; export const setTT = t => TT = t;
export function pose(c, p) {
  const r = c.root; r.visible = true; r.position.set(p.x ?? 0, p.y ?? 0, p.z ?? 0);
  r.rotation.set(0, 0, 0);
  if (p.ry === 'cam') { r.rotation.y = Math.atan2(cam.position.x - r.position.x, cam.position.z - r.position.z) + (p.ryo || 0); } else r.rotation.y = p.ry ?? 0;
  const t = TT + (c.name.length * .37), cyc = p.walk ? Math.sin(t * (p.run ? 13 : 8)) * (p.run ? .9 : .55) : 0;
  c.legL.rotation.set(cyc, 0, 0); c.legR.rotation.set(-cyc, 0, 0);
  const bL = p.armL || [cyc * -.9 + (p.still ? 0 : Math.sin(t * 1.7) * .03), .04], bR = p.armR || [cyc * .9 - (p.still ? 0 : Math.sin(t * 1.7) * .03), -.04];
  c.armL.rotation.set(bL[0], 0, bL[1]); c.armR.rotation.set(bR[0], 0, bR[1]);
  c.hips.position.y = 2 + (p.walk ? Math.abs(Math.sin(t * (p.run ? 13 : 8))) * .12 : 0) + (p.jump ? Math.abs(Math.sin(t * p.jump)) * (p.jumpH || .4) : 0);
  c.neck.rotation.set((p.lookY || 0) + (p.still ? 0 : Math.sin(t * 1.3) * .02), (p.look || 0) + (p.still ? 0 : Math.sin(t * .9) * .04), p.tilt || 0);
  c.hips.rotation.set(p.lean || 0, 0, p.tremble ? Math.sin(t * 40) * .02 : 0);
  let e = p.e || 'neutral'; if (p.talk && Math.sin(t * 18) > .2 && e === 'neutral') e = 'smile'; setFace(c, e);
  if (p.ctr) setCounter(c, p.ctr[0], p.ctr[1]); c.ctr.visible = p.ctr !== null;
}
export function walk(c, a, b, u, o = {}) { const x = lerp(a[0], b[0], clamp(u)), z = lerp(a[2], b[2], clamp(u)); pose(c, { x, z, ry: Math.atan2(b[0] - a[0], b[2] - a[2]), walk: 1, ...o }); }
export const wp = (c, v) => { c.root.updateMatrixWorld(true); return c.neck.localToWorld(v.clone()); };

// ---------- surimpressions 2D ----------
export const proj = (v) => { const p = v.clone().project(cam); return [(p.x * .5 + .5) * W, (-p.y * .5 + .5) * H, p.z]; };
const FXQ = []; export const fx = (f) => FXQ.push(f);
function popS(age, d = .12) { return age < d * .5 ? lerp(.5, 1.12, age / (d * .5)) : age < d ? lerp(1.12, 1, (age - d * .5) / (d * .5)) : 1; }
export function title(txt, t0, T, y = H * .19) { const age = T - t0; if (age < 0) return; fx(() => { const s = popS(age); octx.save(); octx.translate(W / 2, y); octx.scale(s, s); octx.font = '900 66px Mont'; octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round'; octx.lineWidth = 12; octx.strokeStyle = '#000'; octx.strokeText(txt, 0, 0); octx.fillStyle = '#eaee4a'; octx.fillText(txt, 0, 0); octx.restore(); }); }
export function flash(T, t0, d = .18) { const a = 1 - (T - t0) / d; if (a > 0 && T >= t0) fx(() => { octx.fillStyle = `rgba(255,240,210,${a * .8})`; octx.fillRect(0, 0, W, H); }); }
export function sparks(v, T, t0, n = 40, col = '255,80,70') { const age = T - t0; if (age < 0 || age > 1.6) return; const [x, y] = proj(v); fx(() => { setSeed(91); octx.save(); for (let i = 0; i < n; i++) { const a = rnd() * 6.28, sp = 300 + rnd() * 900, px = x + Math.cos(a) * sp * age, py = y + Math.sin(a) * sp * age + 600 * age * age; octx.globalAlpha = clamp(1 - age / 1.4); octx.fillStyle = `rgb(${col})`; octx.beginPath(); octx.arc(px, py, 4 + rnd() * 5, 0, 7); octx.fill(); } octx.restore(); }); }
export function shake(amp, T) { cam.position.x += Math.sin(T * 71) * amp; cam.position.y += Math.cos(T * 63) * amp; }

// ---------- sous-titres : 1 mot, minuscules, Montserrat 800, jaune #EAEE4A, contour noir + ombre, y = 0.715 H ----------
function caption(T) {
  let wi = -1; for (let i = 0; i < WORDS.length; i++) if (T >= WORDS[i].t) wi = i; if (wi < 0) return;
  const w = WORDS[wi]; const nt = wi + 1 < WORDS.length ? WORDS[wi + 1].t : w.t + .6; if (T > Math.max(nt, w.t + .3) + .4) return;
  const age = T - w.t; const sc = age < .05 ? lerp(.9, 1.05, age / .05) : age < .1 ? lerp(1.05, 1, (age - .05) / .05) : 1;
  octx.save(); octx.translate(W / 2, H * .715); octx.scale(sc, sc);
  let fs = 46; octx.font = `800 ${fs}px Mont`; while (octx.measureText(w.w).width > W * .8) { fs -= 3; octx.font = `800 ${fs}px Mont`; }
  octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round';
  octx.shadowColor = 'rgba(0,0,0,.75)'; octx.shadowBlur = 10; octx.shadowOffsetY = 4;
  octx.lineWidth = fs * .2; octx.strokeStyle = '#000'; octx.strokeText(w.w, 0, 0); octx.shadowColor = 'transparent';
  octx.fillStyle = '#eaee4a'; octx.fillText(w.w, 0, 0); octx.restore();
}

// ---------- système de plans ----------
// shot: { at, cam, look, fov, move:'in'|'out'|'none', amt, steps:[k...] (jump-cut de zoom aux mots k), dutch, focus, ap, set, look:'mode', f }
const SETS = {}; export function regSet(name, g) { SETS[name] = g; }
export function install(SHOTS, resetFn) {
  const st = t => Math.max(0, t - 1 / FPS);
  const starts = SHOTS.map((s, i) => i === 0 ? 0 : st(WORDS[s.at]?.t ?? 0)); window.SHOT_STARTS = starts;
  window.render = (f) => {
    const T = f / FPS; setTT(T);
    let i = 0; for (let k = 0; k < starts.length; k++) if (T >= starts[k]) i = k;
    const s0 = starts[i], s1 = i + 1 < starts.length ? starts[i + 1] : SPEC.dur, u = clamp((T - s0) / (s1 - s0)), S = SHOTS[i];
    // jump-cuts : chaque marche ajoute un cran de zoom
    let step = 0; if (S.steps) S.steps.forEach(k => { if (T >= st(WORDS[S.at + k]?.t ?? 1e9)) step++; });
    FXQ.length = 0; Object.values(chars).forEach(c => c.root.visible = false); Object.entries(SETS).forEach(([k, g]) => g.visible = !S.set || S.set.includes(k));
    resetFn && resetFn(T); look(S.mode || 'day');
    const P = V(...S.cam), L = V(...S.look); if (S.pan) P.add(V(...S.pan).multiplyScalar(ease(u))); if (S.panL) L.add(V(...S.panL).multiplyScalar(ease(u)));
    const z = (S.move === 'in' ? lerp(1, S.amt || 1.08, ease(u)) : S.move === 'out' ? lerp(S.amt || 1.1, 1, eo(u)) : 1) * Math.pow(S.stepAmt || 1.16, step);
    cam.position.copy(P); cam.fov = (S.fov || 38) / z; cam.up.set(0, 1, 0); cam.lookAt(L);
    if (S.dutch) cam.rotateZ(S.dutch * Math.PI / 180);
    cam.updateProjectionMatrix();
    aimSun(S.sun ? V(...S.sun) : L);
    S.f && S.f(u, T, { s0, s1, dur: s1 - s0, step });
    cam.updateMatrixWorld();
    bokeh.uniforms.focus.value = S.focus ?? P.distanceTo(L); bokeh.uniforms.aperture.value = S.ap ?? .0022; bokeh.uniforms.maxblur.value = S.maxblur ?? .007;
    bloom.strength = S.bloom ?? (S.mode === 'cave' ? .35 : S.mode === 'night' ? .55 : .3); bloom.threshold = S.bthr ?? (S.mode === 'day' || S.mode === 'dusk' ? 1.05 : .9);
    composer.render();
    octx.filter = `saturate(${S.sat ?? 1.18}) contrast(1.06)`; octx.drawImage(glc, 0, 0, W, H); octx.filter = 'none';
    // vignette
    const vg = octx.createRadialGradient(W / 2, H / 2, H * .3, W / 2, H / 2, H * .75); vg.addColorStop(0, 'rgba(0,0,0,0)'); vg.addColorStop(1, `rgba(0,0,0,${S.vig ?? .45})`); octx.fillStyle = vg; octx.fillRect(0, 0, W, H);
    FXQ.forEach(fn => fn());
    const fa = clamp((T - (SPEC.dur - .4)) / .4); if (fa > 0) { octx.fillStyle = `rgba(0,0,0,${fa})`; octx.fillRect(0, 0, W, H); }
    caption(T);
    return out.toDataURL('image/jpeg', .93);
  };
  window.READY = true;
}
