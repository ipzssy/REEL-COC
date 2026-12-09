// Histoire 4 — « L'heure cachée »
import * as E from './common.js';
const { V, at, P, build, walk, pose, CAST, villagers, ono, bang, badge, confetti, speedLines, shake, lerp, clamp, ease, eo, W, H, box, cyl, sph, M, group, ctex, plane, THREE, HERO, heroClock, ALLTREES, scene, fx, octx, MAIRIE, AV } = E;

const noe = CAST.noe(), mom = CAST.mom(), maire = CAST.maire(), fac = CAST.facteur(), leo = CAST.leo(), vieux = CAST.vieux();
const crowd = villagers(6);
const D = P.door();
// --- montre (gros plan)
const wc = document.createElement('canvas'); wc.width = wc.height = 512; const wt = new THREE.CanvasTexture(wc); wt.colorSpace = THREE.SRGBColorSpace;
function drawWatch(h, m, digital) { const c = wc.getContext('2d'); c.fillStyle = '#fffdf5'; c.beginPath(); c.arc(256, 256, 250, 0, 7); c.fill(); c.lineWidth = 18; c.strokeStyle = '#c9a227'; c.stroke();
  c.fillStyle = '#222'; c.font = '700 54px Inter'; c.textAlign = 'center'; c.textBaseline = 'middle'; for (let i = 1; i <= 12; i++) { const a = i / 12 * 6.283; c.fillText(i, 256 + Math.sin(a) * 190, 256 - Math.cos(a) * 190); }
  c.lineCap = 'round'; c.strokeStyle = '#222'; c.lineWidth = 16; const ah = (h % 12 + m / 60) / 12 * 6.283; c.beginPath(); c.moveTo(256, 256); c.lineTo(256 + Math.sin(ah) * 110, 256 - Math.cos(ah) * 110); c.stroke();
  c.lineWidth = 10; const am = m / 60 * 6.283; c.beginPath(); c.moveTo(256, 256); c.lineTo(256 + Math.sin(am) * 160, 256 - Math.cos(am) * 160); c.stroke(); c.fillStyle = '#c0392b'; c.beginPath(); c.arc(256, 256, 14, 0, 7); c.fill(); wt.needsUpdate = true; }
const WATCH = group(-300, 0, 0); { box(4, .2, 4, 0xf3d9b8, 0, 0, 0, WATCH); box(1.3, .12, 6, 0x6b3b22, 0, .16, 0, WATCH, .05); const cs = cyl(1.15, 1.15, .3, 0xc9a227, 0, .3, 0, WATCH, 40); const f = new THREE.Mesh(new THREE.CircleGeometry(1.02, 48), new THREE.MeshStandardMaterial({ map: wt, roughness: .4 })); f.rotation.x = -Math.PI / 2; f.position.y = .47; WATCH.add(f); box(.2, .25, .3, 0xc9a227, 1.22, .3, 0, WATCH, .05); }
{ const g = WATCH; box(22, .2, 22, 0xc48c55, 0, -.03, 0, g); box(4.6, .5, 1.05, 0xf1c9a5, -1.6, .12, 0, g, .2); box(1.3, .55, 1.25, 0xf1c9a5, -4.4, .14, 0, g, .25); box(4.5, .85, 1.5, 0x8fe3cf, 3.2, .3, 0, g, .3);
  cyl(.7, .6, 1.5, 0xe74c3c, 3.4, .75, -3.2, g, 24); box(2.6, .45, 3.4, 0x2f62b8, -3.6, .2, -3.6, g, .05); box(2.4, .1, 3.2, 0xfffdf5, -3.6, .46, -3.6, g); }
const watchShot = (h, m, o = {}) => ({ cam: [-300 + (o.dx || 0), o.h || 8.2, o.z ?? 6.8], look: [-300 + (o.lx || 0), .4, o.lz ?? -.3], fov: o.fov || 40, f: (u, T) => { const mm = typeof m === 'function' ? m(u, T) : m; drawWatch(h, mm); o.f && o.f(u, T); } });
// --- horloges de rue
const clocks = [[4.4, -6], [-4.4, -24], [4.4, -42]].map(([x, z]) => { const g = group(x, 0, z); cyl(.12, .15, 4.6, 0x2f3b45, 0, 2.3, 0, g, 10); const b = cyl(.75, .75, .25, 0x2f3b45, 0, 5.1, 0, g, 30); b.rotation.x = Math.PI / 2; const c = document.createElement('canvas'); c.width = c.height = 256; const t = new THREE.CanvasTexture(c); const fc = new THREE.Mesh(new THREE.CircleGeometry(.65, 36), new THREE.MeshStandardMaterial({ map: t })); fc.position.set(0, 5.1, .14); g.add(fc); const fb = fc.clone(); fb.rotation.y = Math.PI; fb.position.z = -.14; g.add(fb); g.set = (h, m) => { const x2 = c.getContext('2d'); x2.fillStyle = '#fff'; x2.fillRect(0, 0, 256, 256); x2.strokeStyle = '#111'; x2.lineWidth = 12; x2.lineCap = 'round'; const ah = (h % 12 + m / 60) / 12 * 6.283, am = m / 60 * 6.283; x2.beginPath(); x2.moveTo(128, 128); x2.lineTo(128 + Math.sin(ah) * 60, 128 - Math.cos(ah) * 60); x2.stroke(); x2.lineWidth = 8; x2.beginPath(); x2.moveTo(128, 128); x2.lineTo(128 + Math.sin(am) * 95, 128 - Math.cos(am) * 95); x2.stroke(); for (let i = 0; i < 12; i++) { const a = i / 12 * 6.283; x2.fillStyle = '#111'; x2.fillRect(128 + Math.sin(a) * 110 - 5, 128 - Math.cos(a) * 110 - 5, 10, 10); } t.needsUpdate = true; }; g.set(0, 0); return g; });
// --- détails qui changent: porte, arbre, chat
const door2 = box(1.55, 2.75, .1, 0xc0392b, 0, 0, 0); { HERO.g.add(door2); door2.position.set(HERO.door.x, 1.65, HERO.door.z + .13); }
const mvTree = ALLTREES.find(t => t.wx < 195 && t.wx > 190 && Math.abs(t.position.z - 22) < 3) || ALLTREES.find(t => t.wx > 190 && t.wx < 195);
const tree0 = mvTree.position.clone();
const kitty = E.cat(0xf0a040);
const photoTex = (cap) => ctex(256, 320, (c) => { c.fillStyle = '#fff'; c.fillRect(0, 0, 256, 320); c.fillStyle = '#9fd3f5'; c.fillRect(16, 16, 224, 224); c.fillStyle = '#8d5a3b'; c.fillRect(78, 70, 100, 110); c.fillStyle = cap; c.fillRect(70, 48, 116, 34); c.fillStyle = '#222'; c.fillRect(100, 112, 14, 18); c.fillRect(142, 112, 14, 18); c.fillStyle = '#4caf50'; c.fillRect(60, 182, 136, 58); c.fillStyle = '#333'; c.font = '700 34px cursive'; c.textAlign = 'center'; c.fillText(cap === '#d8343a' ? 'Léo' : '', 128, 290); });
const photos = Array.from({ length: 6 }, (_, i) => plane(.55, .7, new THREE.MeshStandardMaterial({ map: photoTex(i === 0 ? '#d8343a' : ['#2f62b8', '#f1c40f', '#8e44ad', '#16a085', '#e67e22'][i % 5]), side: THREE.DoubleSide }), 0, 0, 0));
const bike = E.bike(0xd8343a);
function reset() { door2.material = M(0xc0392b); mvTree.position.copy(tree0); kitty.visible = false; photos.forEach(p => { p.visible = false; p.scale.setScalar(1); }); bike.visible = false; clocks.forEach(c => c.set(12, 0)); heroClock.set(8, 0); }
const catOn = (x, y, z, ry) => { kitty.visible = true; kitty.position.set(x, y, z); kitty.rotation.y = ry; };
const frozen = (c, x, z, ry, k) => pose(c, { x, z, ry, walk: 1.1 + k, amt: 1, still: 1, blink: false, e: 'neutral' });
const avPeople = () => crowd.forEach((c, i) => frozen(c, (i % 2 ? 1.5 : -1.5) + (i % 3) * .4, -2 - i * 4.5, i % 2 ? Math.PI : 0, i * .7));
const STREET = [5.2, 0, -10];

const S = [
  // 0 — chaque nuit dure une heure de plus
  { l: 0, mode: 'night', ...at([0, 6, -20], 30, 15, 10, 0), move: 'in', amt: 1.1, f: () => clocks.forEach(c => c.set(12, 0)) },
  { l: 0, k: 5, mode: 'night', ...at([4.4, 5.1, -6], 3, 0, 0, 0), move: 'in', amt: 1.12, f: (u, T, c) => { clocks[0].set(12, 0); badge('25:00', W / 2, H * .2, c.s0 + .05, T); } },
  // 1 — où passe cette heure
  { l: 1, mode: 'night', ...at([2, 4, -24], 14, 200, 1.5, 0), move: 'out', f: () => clocks.forEach(c => c.set(12, 0)) },
  // 2 — Noé et la montre
  { l: 2, ...at([D[0], 2.85, D[2]], 3, 90, .1, 0), move: 'in', amt: 1.12, f: () => pose(noe, { x: D[0], z: D[2], ry: 'cam', e: 'happy', talk: 1 }) },
  { l: 2, k: 4, ...watchShot(10, (u, T) => 10 + T * 2), move: 'in' },
  { l: 2, k: 9, ...watchShot(10, (u, T) => 10 + T * 2, { dx: 2.2, h: 6.2, z: 5.4 }), move: 'in', amt: 1.1 },
  // 3 — la grand-mère
  { l: 3, mode: 'dusk', ...at([E.ROOM.x + 2, 2.4, -2], 6, 25, .4, .2), move: 'none', f: () => { pose(vieux, { x: E.ROOM.x + 3, z: -2.2, y: .2, ry: -.7, e: 'content', armR: [-1.3, .3] }); pose(noe, { x: E.ROOM.x + 1, z: -1.8, y: .2, ry: 1.0, e: 'surprised' }); } },
  { l: 3, k: 8, mode: 'dusk', ...at([E.ROOM.x + 3, 3.05, -2.2], 3.8, -50, .1, 0), move: 'in', amt: 1.12, f: () => pose(vieux, { x: E.ROOM.x + 3, z: -2.2, y: .2, ry: 'cam', e: 'smile', talk: 1 }) },
  // 4 — toutes les horloges s'arrêtent à minuit pile
  { l: 4, mode: 'night', ...at([0, 10, -71.4], 32, 0, -2, 0), move: 'in', amt: 1.1 },
  { l: 4, k: 5, mode: 'night', ...at([189.1, 2.6, 12.35], 3.2, 60, .3, 0), move: 'in', amt: 1.12, f: (u, T, c) => { heroClock.set(12, 0); badge('00:00', W / 2, H * .2, c.s0 + .1, T); } },
  // 5 — tout le monde s'endort sauf moi
  { l: 5, mode: 'night', ...at([0, 2, -10], 10, 10, 2, 0), move: 'none', f: () => avPeople() },
  { l: 5, k: 4, mode: 'night', ...at([E.ROOM.x - 4.9, 1.8, -4.3], 0, 0, 0, 0), cam: [E.ROOM.x - 3.4, 6.2, .2], look: [E.ROOM.x - 4.9, 1.6, -3.6], move: 'in', f: () => { pose(noe, { x: E.ROOM.x - 4.9, z: -1.4, y: 1.3, still: 1, e: 'surprised' }); noe.root.rotation.x = -Math.PI / 2; } },
  // 6 — par la fenêtre
  { l: 6, mode: 'night', cam: [E.ROOM.x + .2, 3.1, -13.2], look: [E.ROOM.x + .2, 2.9, -7], move: 'in', f: () => pose(noe, { x: E.ROOM.x + .2, z: -6.2, y: .2, ry: Math.PI, e: 'determined', look: .4 }) },
  // 7 — rues vides, le vent s'arrête
  { l: 7, mode: 'night', ...at([193, 3, 12], 24, 160, 5, 0), move: 'out' },
  { l: 7, k: 4, mode: 'night', ...at([191.4, 4, 16], 12, 70, 0, 0), move: 'in' },
  // 8 — le village change un petit détail
  { l: 8, mode: 'night', ...at([200, 3, 10], 12, 220, 4, 0), move: 'in', f: (u) => { door2.material = M(new THREE.Color(0xc0392b).lerp(new THREE.Color(0x2f62b8), eo(u)).getHex()); } },
  // 9 — porte rouge → bleue ; un arbre change de place
  { l: 9, ...at([D[0] - 1.2, 1.8, D[2]], 5.5, 90, .3, 0), move: 'none', f: (u) => { door2.material = M(u < .45 ? 0xc0392b : 0x2f62b8); } },
  { l: 9, k: 5, ...at([200, 2, tree0.z], 13, 80, 4, 0), move: 'in', f: (u) => { door2.material = M(0x2f62b8); mvTree.position.set(tree0.x, 0, tree0.z + eo(u) * 6); } },
  // 10 — le chat sur un autre toit ; le facteur à l'envers
  { l: 10, ...at([187, 9.2, 30], 12, 60, 1.5, 0), move: 'in', f: () => catOn(187, 9.15, 30, Math.PI / 2) },
  { l: 10, k: 7, ...at([195.2, 2, 12], 8, 110, 1.2, 0), move: 'none', f: (u, T) => { const x = 195.2, z = lerp(18, 8, u); pose(fac, { x, z, ry: 0, walk: -T * 9, amt: 1, e: 'neutral' }); } },
  // 11 — personne ne remarque rien
  { l: 11, ...at([200, 2, 10], 10, 20, 2, 0), move: 'out', f: (u) => { door2.material = M(0x2f62b8); crowd.slice(0, 3).forEach((c, i) => walk(c, [196 + i * 2, 0, 4], [196 + i * 2, 0, 9], u, { e: 'happy' })); } },
  { l: 11, k: 6, ...at([198, 2.85, 6.5], 3, 200, .1, 0), move: 'in', f: () => pose(crowd[1], { x: 198, z: 6.5, ry: 'cam', e: 'smile' }) },
  // 12 — Léo a disparu
  { l: 12, ...at([3, 2, 4], 6, 20, 1, 0), move: 'none', f: () => { pose(noe, { x: 2, z: 4, ry: 'cam', e: 'worried', look: .8 }); } },
  { l: 12, k: 5, ...at([0, 2, 4], 12, 10, 3, 0), move: 'out', f: (u, T, c) => { pose(noe, { x: 0, z: 4, ry: 'cam', e: 'scared' }); bang(noe, c.s0 + .1, T); } },
  // 13 — sa maman : je n'ai pas d'enfant
  { l: 13, ...at([3, 3.05, 2], 3.3, 30, .1, 0), move: 'in', amt: 1.12, f: () => pose(mom, { x: 3, z: 2, ry: 'cam', e: 'smile', talk: 1, still: 1 }) },
  { l: 13, k: 5, ...at([3, 3.05, 2], 3.0, 10, 0, 0), move: 'in', amt: 1.16, f: () => pose(mom, { x: 3, z: 2, ry: 'cam', e: 'smile', still: 1, hz: .15 }) },
  // 14 — j'avais sa photo
  { l: 14, ...at([1, 2.85, 5], 2.8, -20, .1, 0), move: 'none', f: () => pose(noe, { x: 1, z: 5, ry: 'cam', e: 'determined', armR: [-1.3, .1] }) },
  { l: 14, k: 4, cam: [1.5, 2.7, 8.6], look: [1, 2.2, 5.6], move: 'in', amt: 1.08, f: () => { pose(noe, { x: 1, z: 5, ry: 0, e: 'determined', armR: [-1.3, .1] }); photos[0].visible = true; photos[0].scale.setScalar(1.3); photos[0].position.set(.9, 2.0, 5.75); photos[0].rotation.set(-.2, 0, 0); } },
  // 15 — son vélo, tout seul
  { l: 15, ...at([200 + 6, 1.2, 20], 5, 220, 1.4, 0), move: 'in', f: () => { bike.visible = true; bike.position.set(206, 0, 20); bike.rotation.y = .3; } },
  // 16 — je sors pendant l'heure cachée
  { l: 16, mode: 'night', ...at([D[0], 2, D[2]], 7, 75, 1, 0), move: 'none', f: (u, T, c) => { walk(noe, [D[0] - 1.5, 0, D[2]], [D[0] + 1.8, 0, D[2]], u, { e: 'determined' }); badge('00:01', W / 2, H * .2, c.s0 + .05, T); } },
  { l: 16, k: 5, mode: 'night', ...watchShot(12, 0), move: 'in', amt: 1.1 },
  // 17 — village figé
  { l: 17, mode: 'night', ...at([0, 2, -8], 12, 0, 3, 0), move: 'in', f: (u) => { avPeople(); walk(noe, [-.5, 0, 6], [-.5, 0, 2], u, { e: 'scared' }); } },
  { l: 17, k: 5, mode: 'night', ...at([-1.5, 2.85, -2], 3.2, 20, .1, 0), move: 'in', amt: 1.12, f: () => avPeople() },
  // 18 — sauf le maire qui remonte les horloges
  { l: 18, mode: 'night', ...at([-2.6, 2, -26], 8, -20, 1.5, 0), move: 'none', f: (u) => { avPeople(); walk(maire, [-2, 0, -28], [-3.4, 0, -24.6], u, { e: 'neutral' }); } },
  { l: 18, k: 3, mode: 'night', ...at([-4.4, 3, -23.3], 4.5, 140, 0, .6), move: 'in', amt: 1.12, f: (u, T, c) => { pose(maire, { x: -4.4, z: -23.3, ry: Math.PI, e: 'smug', armR: [-2.7, 0], armL: [-2.6, 0] }); bang(maire, c.s0 + .1, T); } },
  { l: 18, k: 6, mode: 'night', ...at([-4.4, 5.1, -24], 3, 180, 0, 0), move: 'in', f: (u, T) => { clocks[1].set(12, T * 60 % 60); pose(maire, { x: -4.4, z: -23.3, ry: Math.PI, e: 'smug', armR: [-2.9 + Math.sin(T * 10) * .2, 0] }); } },
  // 19 — dans sa poche, des photos : celle de Léo
  { l: 19, mode: 'night', ...at([-4.4, 2.4, -23.3], 3.4, 140, .6, .2), move: 'in', f: (u) => { pose(maire, { x: -4.4, z: -23.3, ry: Math.PI, e: 'neutral' }); photos.slice(0, 3).forEach((p, i) => { p.visible = true; p.position.set(-4.0 + i * .12 - .1, 1.95 + i * .05, -23.85); p.rotation.set(0, Math.PI, .2 - i * .15); }); } },
  { l: 19, k: 9, mode: 'night', cam: [-3.2, 2.5, -26.2], look: [-4.1, 2.1, -23.9], move: 'in', amt: 1.12, f: (u, T, c) => { photos[0].visible = true; photos[0].position.set(-4.1, 2.0, -23.9); photos[0].rotation.set(0, Math.PI, 0); } },
  // 20 — j'arrache les photos et je les jette en l'air
  { l: 20, mode: 'night', ...at([-4, 2.4, -25], 4.6, 160, .3, 0), move: 'none', f: (u, T, c) => { pose(maire, { x: -4.4, z: -23.3, ry: Math.PI, e: u < .4 ? 'neutral' : 'shock' }); pose(noe, { x: -3.6, z: -25.4, ry: -.2, e: 'angry', armR: [-1.6 - u, .2] }); speedLines(0, H * .35, W, H * .3, T, 4); } },
  { l: 20, k: 6, mode: 'night', ...at([-3.6, 3, -25.4], 6, 160, 1.6, .8), move: 'out', f: (u, T) => { pose(noe, { x: -3.6, z: -25.4, ry: Math.PI - .4, e: 'determined', armR: [-3, .1], armL: [-3, -.1] }); photos.forEach((p, i) => { p.visible = true; const a = i / 6 * 6.283; p.position.set(-3.6 + Math.cos(a) * eo(u) * 2, 3.6 + eo(u) * 2.4 - u * u * 1.2 + i * .1, -25.4 + Math.sin(a) * eo(u) * 2); p.rotation.set(T * 3 + i, T * 2, i); }); } },
  // 21 — les horloges se remettent à sonner
  { l: 21, ...at([0, 10, -71.4], 32, 0, -2, 0), move: 'in', amt: 1.12, f: (u, T, c) => { shake(.05, T); ono('DRIIING !', W / 2, H * .24, -.1, c.s0 + .05, T, 110); } },
  { l: 21, k: 3, ...at([0, 2, -10], 14, 10, 4, 0), move: 'out', f: (u, T, c) => { clocks.forEach(cl => cl.set(6, (T * 30) % 60)); crowd.forEach((cc, i) => pose(cc, { x: (i % 2 ? 1.5 : -1.5) + (i % 3) * .4, z: -2 - i * 4.5, ry: 'cam', e: 'surprised' })); ono('DONG !', W * .25, H * .3, -.25, c.s0 + .1, T); ono('DING !', W * .75, H * .36, .2, c.s0 + .3, T); } },
  // 22 — le matin, Léo joue au foot
  { l: 22, ...at([206, 2.2, 20], 8, 20, 1.4, 0), move: 'none', f: (u, T) => { pose(leo, { x: 206, z: 20, ry: Math.sin(T * 3) * .6, walk: T * 10, amt: .7, e: 'laugh' }); bike.visible = true; bike.position.set(208.4, 0, 22); } },
  { l: 22, k: 9, ...at([206, 2.85, 20], 3.2, 20, .1, 0), move: 'in', amt: 1.12, f: (u, T) => { pose(leo, { x: 206, z: 20, ry: 'cam', e: 'happy' }); pose(noe, { x: 204.3, z: 19.6, ry: .9, e: 'joy' }); } },
  // 23 — le maire quitte le village sans ses horloges
  { l: 23, ...at([0, 2, 20], 14, 0, 3, 0), move: 'none', f: (u) => walk(maire, [0, 0, 14], [0, 0, 26], u, { e: 'sad' }) },
  { l: 23, k: 10, ...at([0, 6, -20], 30, 15, 6, 0), move: 'out', f: () => clocks.forEach(c => c.set(9, 15)) },
  // 24 — sur ma montre : minuit douze
  { l: 24, ...at([D[0], 2.85, D[2]], 2.6, 90, .1, 0), move: 'in', f: () => pose(noe, { x: D[0], z: D[2], ry: 'cam', e: 'worried', lookY: -1, hx: .3 }) },
  { l: 24, k: 6, ...watchShot(0, 12, { h: 6.6, z: 5.2 }), move: 'in', amt: 1.18, f: (u, T, c) => { drawWatch(0, 12); badge('00:12', W / 2, H * .2, c.s0 + .25, T); } },
];
// la montre: fond neutre (hors monde)
build(S, reset);
