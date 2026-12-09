// Histoire 3 — « La rivière qui rend tout »
import * as E from './common.js';
const { V, at, P, build, walk, pose, CAST, villagers, ono, bang, badge, confetti, speedLines, shake, lerp, clamp, ease, eo, W, H, box, cyl, sph, M, group, ctex, plane, label, THREE, RIV, water, scene, fx, octx, proj } = E;

const noe = CAST.noe(), mom = CAST.mom(), maire = CAST.maire(), voi = CAST.voisin(), leo = CAST.leo(), fille = CAST.fille();
const crowd = villagers(6);
const DX = RIV.x, DY = .88; // ponton: x ∈ [393,405], z ∈ [-1.5,1.5]
// --- accessoires
const keys = group(); { const r = new THREE.Mesh(new THREE.TorusGeometry(.12, .03, 8, 20), M(0xd4af37)); keys.add(r); box(.05, .3, .02, 0xc0c0c0, 0, -.25, 0, keys); box(.05, .26, .02, 0xd4af37, .08, -.22, 0, keys); }
const ball = E.ball();
const doudou = group(); { const m = M(0xb07a4a); sph(.3, m, 0, 0, 0, doudou, 2); sph(.22, m, 0, .38, 0, doudou, 2); sph(.08, m, -.17, .55, 0, doudou, 1); sph(.08, m, .17, .55, 0, doudou, 1); sph(.04, 0x111111, -.07, .42, .2, doudou, 1); sph(.04, 0x111111, .07, .42, .2, doudou, 1); }
const shoe = group(); { box(.5, .22, .22, 0xe74c3c, 0, 0, 0, shoe, .08); box(.52, .06, .24, 0xffffff, 0, -.1, 0, shoe); }
const rbike = E.bike(0x8a4b2a); rbike.scale.setScalar(.9);
const kitty = E.cat(0xf0a040); const spot = box(.06, .14, .14, 0x3a2418, .5, .78, .12, kitty, .02);
const sign = group(DX - 7.5, 0, 2.6); box(.15, 2.6, .15, 0x6e4a2a, 0, 1.3, 0, sign); { const l = label('ON NE JETTE RIEN DE VIVANT', 3.2, 1.0, { bg: '#fdfaf0', color: '#c0392b', fs: 52, cw: 900, ch: 280 }, sign); l.position.set(0, 2.6, .1); l.rotation.y = .5; }
const photoTex = (i) => ctex(256, 320, (c) => { c.fillStyle = '#fff'; c.fillRect(0, 0, 256, 320); c.fillStyle = ['#9fd3f5', '#ffd8a8', '#c8f0c0'][i % 3]; c.fillRect(16, 16, 224, 224); c.fillStyle = '#f8d2b4'; c.fillRect(78, 60, 100, 110); c.fillStyle = '#4a2a1a'; c.fillRect(78, 46, 100, 30); c.fillStyle = '#222'; c.fillRect(100, 100, 14, 18); c.fillRect(142, 100, 14, 18); c.fillStyle = ['#e74c3c', '#3498db', '#16a085'][i % 3]; c.fillRect(60, 175, 136, 65); });
const photos = Array.from({ length: 4 }, (_, i) => plane(.5, .62, new THREE.MeshStandardMaterial({ map: photoTex(i), side: THREE.DoubleSide }), 0, 0, 0));
// fond de la rivière (x = 800)
const BOT = [800, 0, 0];
{ box(60, .1, 60, 0xd9c48f, 800, .05, 0); for (let i = 0; i < 14; i++) { const a = i * 2.4, r = 4 + (i % 5) * 2; sph(.5 + (i % 3) * .3, 0x7d8a8f, 800 + Math.cos(a) * r, .2, Math.sin(a) * r, scene, 0); const sw = cyl(.06, .1, 1.6 + (i % 4) * .5, 0x2e9e5e, 800 + Math.cos(a + 1) * (r - 1), .8, Math.sin(a + 1) * (r - 1), scene, 5); sw.rotation.z = Math.sin(i) * .2; } }
function underwater(T) { scene.background = new THREE.Color(0x0e5a8a); scene.fog.color.set(0x1a6fa5); scene.fog.near = 2; scene.fog.far = 30; E.hemi.color.set(0x9fe0ff); E.hemi.intensity = 1.9; E.sun.intensity = .8;
  fx(() => { E.setSeed(5); octx.save(); octx.strokeStyle = 'rgba(255,255,255,.7)'; octx.lineWidth = 4; for (let i = 0; i < 16; i++) { const x = E.rnd() * W, sp = 120 + E.rnd() * 200, y = H - ((T * sp + E.rnd() * H) % H), r = 6 + E.rnd() * 14; octx.beginPath(); octx.arc(x + Math.sin(T * 2 + i) * 10, y, r, 0, 7); octx.stroke(); } octx.restore(); }); }
const floatAt = (o, x, z, T, k = 0) => { o.visible = true; o.position.set(x, .2 + Math.sin(T * 2.4 + k) * .05, z); o.rotation.set(Math.sin(T + k) * .2, T * .3 + k, 0); };
function reset() { [keys, ball, doudou, shoe, rbike, kitty, ...photos].forEach(o => o.visible = false); spot.visible = false; scene.fog.near = 120; scene.fog.far = 380; water.visible = true; crowd.forEach(c => c.root.scale.set(1, 1, 1)); unmelt(); }
const onDock = (c, x, z, o = {}) => pose(c, { x, z, y: DY, ...o });
const catAt = (x, y, z, ry = 0, o = {}) => { kitty.visible = true; kitty.position.set(x, y, z); kitty.rotation.set(0, ry, 0); spot.visible = !!o.spot; if (o.hop) kitty.position.y += Math.abs(Math.sin(E.TT * 9)) * .5; };
const sub = (i) => [196 + (i % 3) * 3.6, 0, 6 + Math.floor(i / 3) * 3];
const melt = (c, k) => { c.root.scale.set(1 + k * .45, Math.max(.08, 1 - k * .85), 1 + k * .45); c.mats.forEach(m => { m.emissive.set(0xffffff); m.emissiveIntensity = k * .7; }); };
const unmelt = () => crowd.forEach(c => c.mats.forEach(m => m.emissiveIntensity = 0));

const raw = (t, dist, yaw = 0, h = 0, ly = 0) => { const a = yaw * Math.PI / 180; return { cam: [t[0] + Math.sin(a) * dist, t[1] + h, t[2] + Math.cos(a) * dist], look: [t[0], t[1] + ly, t[2]] }; };
const S = [
  // 0 — accroche
  { l: 0, ...raw([DX - 8, 0, 4], 30, -40, 17, 0), move: 'in', amt: 1.12, f: (u, T) => { floatAt(ball, DX + 8 - u * 2, 4, T); floatAt(shoe, DX + 10 - u * 2, -3, T, 2); } },
  { l: 0, k: 5, ...at([DX + 7.5, .6, 0], 5, 75, 1.4, 0), move: 'in', f: (u, T) => { floatAt(keys, DX + 8.4 - u, .6, T); floatAt(ball, DX + 9.4 - u, -.8, T, 1); floatAt(doudou, DX + 10.2 - u, .9, T, 2); } },
  // 1 — les clés
  { l: 1, ...at([200, 1.8, 8], 5, 150, .6, -.3), move: 'none', f: (u, T, c) => { pose(crowd[0], { x: 200, z: 8, ry: 'cam', e: 'surprised', lookY: -1, hx: .3 }); keys.visible = true; keys.position.set(200.3, lerp(1.6, .1, eo(u * 1.4)), 8.2); } },
  { l: 1, k: 5, ...raw([DX + 7.6, .3, 1.2], 1.7, 70, .5, 0), move: 'in', amt: 1.12, f: (u, T) => floatAt(keys, DX + 7.8 - u * .4, 1.2, T) },
  // 2 — ballon, doudou, chaussure, tout revient
  { l: 2, ...at([DX + 7.6, .3, 0], 2.2, 70, .6, 0), move: 'in', f: (u, T) => floatAt(ball, DX + 7.8 - u * .4, 0, T) },
  { l: 2, k: 2, ...at([DX + 7.6, .4, 0], 2, 100, .5, 0), move: 'none', f: (u, T) => floatAt(doudou, DX + 7.8 - u * .3, 0, T) },
  { l: 2, k: 4, ...at([DX + 7.6, .3, 0], 2, 60, .5, 0), move: 'in', f: (u, T) => floatAt(shoe, DX + 7.8 - u * .3, 0, T) },
  { l: 2, k: 6, ...at([DX + 5, 1, 0], 9, 50, 4, 0), move: 'out', f: (u, T) => { floatAt(keys, DX + 6, .9, T); floatAt(ball, DX + 6.6, -.9, T, 1); floatAt(doudou, DX + 7.4, .4, T, 2); floatAt(shoe, DX + 8, -1.4, T, 3); } },
  // 3 — le vélo de Léo, rouillé
  { l: 3, ...at([DX + 2.3, 2.2, 0], 6.5, -35, .8, 0), move: 'none', f: (u, T) => { onDock(leo, DX + 1.2, -.4, { ry: 1.2, e: 'surprised' }); rbike.visible = true; rbike.position.set(DX + 3.4, DY, .2); rbike.rotation.y = 0; } },
  { l: 3, k: 7, ...at([DX + 3.4, 1.4, .2], 3, -70, .6, 0), move: 'in', amt: 1.12, f: (u, T, c) => { rbike.visible = true; rbike.position.set(DX + 3.4, DY, .2); badge('MARDI', W / 2, H * .22, c.s0 + .05, T); } },
  // 4 — Noé
  { l: 4, ...at([DX - 1, 3.7, 0], 3, -80, .1, 0), move: 'in', amt: 1.12, f: () => onDock(noe, DX - 1, 0, { ry: 'cam', e: 'happy', talk: 1 }) },
  { l: 4, k: 5, ...at([DX - 1, 3, 0], 4.5, -110, .4, 0), move: 'out', f: () => onDock(noe, DX - 1, 0, { ry: 'cam', e: 'content', armL: [0, -.2], armR: [0, .2], lean: -.08 }) },
  // 5 — les copains jettent des trucs
  { l: 5, ...raw([DX + 2.6, 2.2, 0], 9, 55, 1.2, 0), move: 'none', f: (u, T) => { onDock(leo, DX + 2.8, -.5, { ry: Math.PI / 2, e: 'laugh', armR: [-2.6 + u * 2, .1] }); onDock(fille, DX + 2.2, .8, { ry: Math.PI / 2, e: 'happy' }); ball.visible = true; const k = eo(u * 1.2); ball.position.set(DX + 3.4 + k * 6, DY + 2.2 + Math.sin(k * Math.PI) * 2.5 - k * 2.6, -.5); } },
  // 6 — la règle
  { l: 6, ...at([DX - 7.5, 2.7, 2.6], 6.2, 30, .3, 0), move: 'in', f: () => { } },
  { l: 6, k: 6, ...at([DX - 1.5, 3.7, -1], 2.8, -60, 0, 0), move: 'in', amt: 1.12, f: (u, T, c) => { onDock(maire, DX - 1.5, -1, { ry: 'cam', e: 'angry', talk: 1, armR: [-2.3, .1] }); bang(maire, c.s0 + .1, T); } },
  // 7 — le maire surveille, grand chapeau
  { l: 7, ...at([DX + 1, 1.5, 0], 12, -40, 2.5, 0), move: 'none', f: () => onDock(maire, DX - .5, 0, { ry: Math.PI / 2, e: 'bored', armL: [0, .4], armR: [0, -.4] }) },
  { l: 7, k: 8, ...raw([DX - .5, 3.6, 0], 4.2, -75, -1.2, .4), fov: 44, move: 'in', amt: 1.12, f: () => onDock(maire, DX - .5, 0, { ry: 'cam', e: 'smug' }) },
  // 8 — le chat a disparu
  { l: 8, ...at([196, 2.85, 6], 3, 200, .2, 0), move: 'in', f: (u, T) => pose(voi, { x: 196, z: 6, ry: 'cam', e: 'worried', talk: 1, armR: [-2.2, .4], hy: Math.sin(T * 3) * .4 }) },
  { l: 8, k: 6, ...raw([197, 2.5, 4], 15, 200, 4, 0), move: 'out', f: (u, T, c) => { pose(voi, { x: 196, z: 6, ry: 'cam', e: 'sad', talk: 1 }); bang(voi, c.s0 + .2, T, '#2f62b8'); } },
  // 9 — sur le ponton, trempé mais vivant
  { l: 9, ...at([DX + 4, 1.5, 0], 4, -60, 1, 0), move: 'in', f: (u, T) => { catAt(DX + 4, DY, 0, Math.PI); fx(() => { E.setSeed(3); octx.fillStyle = '#7cc8ff'; const [x, y] = proj(V(DX + 4, DY + .7, 0)); for (let i = 0; i < 6; i++) { const yy = y + ((T * 260 + i * 37) % 90); octx.beginPath(); octx.ellipse(x - 60 + i * 24, yy, 6, 10, 0, 0, 7); octx.fill(); } }); } },
  { l: 9, k: 7, ...at([DX + 4, 1.3, 0], 2, -90, .3, 0), move: 'in', amt: 1.1, f: () => catAt(DX + 4, DY, 0, Math.PI) },
  // 10 — larmes de joie, applaudissements
  { l: 10, ...at([DX + 3, 3.7, 0], 3, -80, .1, 0), move: 'none', f: () => { onDock(voi, DX + 3, 0, { ry: 'cam', e: 'joy', tear: 1, armL: [-1.4, -.3], armR: [-1.4, .3] }); catAt(DX + 2.6, DY + 1.9, .4, -Math.PI / 2); } },
  { l: 10, k: 6, ...raw([DX - 6.4, 2.2, -.4], 15, -90, 3, -.3), move: 'out', f: (u, T, c) => { crowd.forEach((cc, i) => pose(cc, { x: DX - 5 - (i % 3) * 1.4, z: -2.4 + Math.floor(i / 3) * 3.4 + (i % 3) * .4, ry: 'cam', e: 'happy', armL: [-1.2, -.2 - Math.abs(Math.sin(T * 14 + i)) * .5], armR: [-1.2, .2 + Math.abs(Math.sin(T * 14 + i)) * .5] })); confetti(T, c.s0 + .1, 40); } },
  // 11 — j'ai remarqué un truc
  { l: 11, ...at([DX - 3, 2.85, 2], 2.6, -40, .1, 0), move: 'in', amt: 1.14, f: () => pose(noe, { x: DX - 3, z: 2, ry: 'cam', e: 'determined', look: .7 }) },
  // 12 — plus de tache, il ne reconnaît personne
  { l: 12, ...at([DX + 3, 1.35, 0], 2.6, -90, .3, 0), move: 'in', amt: 1.12, f: () => catAt(DX + 3, DY, 0, Math.PI) },
  { l: 12, k: 8, ...at([DX + 2.5, 2, 0], 5.5, 65, .8, 0), move: 'none', f: (u, T, c) => { catAt(DX + 3.2, DY, 0, Math.PI / 2 + Math.PI, { hop: 1 }); onDock(voi, DX + 1.6, .1, { ry: Math.PI / 2, e: 'sad', armL: [-1.2, 0], armR: [-1.2, 0] }); ono('KSSS!', W * .65, H * .32, .2, c.s0 + .1, T); } },
  // 13 — miaule à l'envers, peur de l'eau
  { l: 13, ...at([DX + 3, 1.4, 0], 3, -70, .3, 0), move: 'in', f: (u, T, c) => { catAt(DX + 3, DY, 0, Math.PI); ono('UOAIM ?', W * .5, H * .24, -.1, c.s0 + .1, T, 100); } },
  { l: 13, k: 4, ...raw([DX + .5, 1.2, 0], 7, -20, 1.6, 0), move: 'none', f: (u, T) => { catAt(lerp(DX + 4, DX - 2.5, u), DY, 0, -Math.PI / 2, { hop: 1 }); speedLines(0, H * .45, W, H * .2, T, 5); } },
  // 14 — surveiller la nuit depuis la fenêtre
  { l: 14, mode: 'night', ...raw([E.ROOM.x + .2, 2.9, -7], 5.6, 180, 0, 0), move: 'in', f: () => pose(noe, { x: E.ROOM.x + .2, z: -6.2, y: .2, ry: Math.PI, e: 'determined', lookY: .2 }) },
  { l: 14, k: 5, mode: 'night', ...raw([DX + 2, 0, 0], 22, -25, 8, 0), move: 'none' },
  // 15 — minuit, quelqu'un sur le ponton : le maire
  { l: 15, mode: 'night', ...raw([DX - 4, 2, 0], 12, -20, 3, 0), move: 'in', f: (u, T, c) => { walk(maire, [DX - 7, 0, 0], [DX - 1, 0, 0], u, { y: u > .2 ? DY : 0, e: 'neutral' }); badge('0:00', W / 2, H * .2, c.s0 + .05, T); } },
  { l: 15, k: 8, mode: 'night', ...at([DX, 3.7, 0], 2.6, -70, 0, 0), move: 'in', amt: 1.14, f: (u, T, c) => { onDock(maire, DX, 0, { ry: 'cam', e: 'smug' }); bang(noe.root.visible ? noe : maire, c.s0 + .1, T); } },
  // 16 — pas triste, pressé
  { l: 16, mode: 'night', ...at([DX, 3.7, 0], 2.8, -100, 0, 0), move: 'none', f: () => onDock(maire, DX, 0, { ry: 'cam', e: 'neutral', look: .7 }) },
  { l: 16, k: 5, mode: 'night', ...at([DX + 2, 2, 0], 7, -40, 1, 0), move: 'in', f: (u, T) => { walk(maire, [DX - 1, 0, 0], [DX + 4, 0, 0], u, { y: DY, run: 1, e: 'determined' }); speedLines(0, H * .35, W, H * .3, T, 6); } },
  // 17 — il jette des photos
  { l: 17, mode: 'night', ...at([DX + 4.5, 2.4, 0], 6, 60, .6, 0), move: 'none', f: (u, T) => { onDock(maire, DX + 4.5, 0, { ry: Math.PI / 2, e: 'smug', armR: [-2.2 + Math.abs(Math.sin(T * 5)) * 1.5, .1] }); photos.forEach((p, i) => { const k = clamp(u * 2.4 - i * .4); p.visible = k > 0; p.position.set(DX + 5.4 + k * 3, DY + 2 + Math.sin(k * Math.PI) * .8 - k * 2.7, -.6 + i * .4); p.rotation.set(-Math.PI / 2 * k, k * 3, 0); }); } },
  { l: 17, k: 6, mode: 'night', cam: [DX + 8, 2.4, 1.6], look: [DX + 8.4, .1, 0], fov: 40, move: 'in', amt: 1.1, f: (u, T) => photos.forEach((p, i) => { p.visible = true; p.position.set(DX + 7.4 + i * .7, .16, -.8 + (i % 2) * .9); p.rotation.set(-Math.PI / 2, 0, i * .5 + T * .1); }) },
  // 18 — voisins bizarres, trop souriants
  { l: 18, ...raw([199.6, 2.2, 7.5], 17, 180, 3.5, 0), move: 'in', f: (u, T) => crowd.forEach((c, i) => { const p = sub(i); pose(c, { x: p[0], z: p[2], ry: 'cam', e: 'smile', still: 1, armR: [0, 2.4 + Math.sin(T * 6 + i) * .3] }); }) },
  { l: 18, k: 6, ...at([sub(1)[0], 2.85, sub(1)[2]], 2.6, 180, 0, 0), move: 'in', amt: 1.15, f: (u, T) => crowd.forEach((c, i) => { const p = sub(i); pose(c, { x: p[0], z: p[2], ry: 'cam', e: 'smile', still: 1 }); }) },
  { l: 18, k: 8, ...raw([sub(2)[0], 2.85, sub(2)[2]], 4, 195, .1, 0), move: 'in', amt: 1.18, f: (u, T) => crowd.forEach((c, i) => { const p = sub(i); pose(c, { x: p[0], z: p[2], ry: 'cam', e: 'smile', still: 1, hz: .2 }); }) },
  // 19 — je cours au ponton, je saute
  { l: 19, ...raw([DX + 4, 2, 0], 10, 70, 1.6, 0), move: 'none', f: (u, T) => { walk(noe, [DX - 6, 0, 0], [DX + 3, 0, 0], u, { y: u > .1 ? DY : 0, run: 1, e: 'determined' }); speedLines(0, H * .3, W, H * .35, T); } },
  { l: 19, k: 5, ...raw([DX + 6.4, 1.6, 0], 9, 75, 1.2, 0), move: 'out', f: (u, T, c) => { const k = eo(u * 1.5); pose(noe, { x: DX + 5 + k * 2, z: 0, y: DY + Math.sin(k * Math.PI) * 2 - k * 2.6, ry: Math.PI / 2, e: 'determined', armL: [-3, 0], armR: [-3, 0] }); if (u > .6) ono('PLOUF !', W * .5, H * .3, -.1, c.s0 + (c.dur * .6), T, 120); } },
  // 20 — l'eau glacée, je sais où chercher
  { l: 20, ...at([BOT[0], 3, BOT[2] + 4], 6, 20, .5, 0), move: 'in', f: (u, T) => { underwater(T); water.visible = false; pose(noe, { x: BOT[0], z: BOT[2] + 4, y: 1.4 + Math.sin(T * 2) * .2, ry: 'cam', e: 'determined', armL: [-2.8, -.3], armR: [-2.8, .3], walk: T * 6, amt: .5 }); } },
  { l: 20, k: 3, ...at([BOT[0], 2.85 + 2, BOT[2] + 4], 2.6, 0, 0, 0), move: 'in', amt: 1.12, f: (u, T) => { underwater(T); water.visible = false; pose(noe, { x: BOT[0], z: BOT[2] + 4, y: 2, ry: 0, e: 'determined', tremble: 1 }); } },
  // 21 — au fond : le vrai chat et les vrais voisins endormis
  { l: 21, ...raw([BOT[0], .5, BOT[2]], 4.6, 130, 1.2, 0), move: 'in', f: (u, T) => { underwater(T); water.visible = false; catAt(BOT[0], .1, BOT[2], 1, { spot: 1 }); } },
  { l: 21, k: 8, ...at([BOT[0], .5, BOT[2] - 2], 9, 20, 4, 0), move: 'out', f: (u, T) => { underwater(T); water.visible = false; catAt(BOT[0], .1, BOT[2], 1, { spot: 1 }); crowd.forEach((c, i) => { pose(c, { x: BOT[0] - 4 + (i % 3) * 4, z: BOT[2] - 2 - Math.floor(i / 3) * 4, y: .45, ry: 0, still: 1, blink: true }); c.root.rotation.x = -Math.PI / 2; }); } },
  // 22 — je les réveille, ils remontent avec moi
  { l: 22, ...raw([BOT[0] - 3.3, 1.2, BOT[2] + .4], 7.5, -30, 1.6, 0), move: 'none', f: (u, T) => { underwater(T); water.visible = false; pose(crowd[0], { x: BOT[0] - 4, z: BOT[2] + .9, y: .45, still: 1, e: u > .55 ? 'surprised' : 'neutral', blink: u < .55 }); crowd[0].root.rotation.x = -Math.PI / 2; pose(noe, { x: BOT[0] - 2.6, z: BOT[2] - .2, y: .3, ry: -1.4, e: 'determined', armR: [-1.5, .1], armL: [-1.5, -.1], tremble: 1 }); } },
  { l: 22, k: 7, ...at([BOT[0], 6, BOT[2]], 15, 10, -2, 2), move: 'in', f: (u, T) => { underwater(T); water.visible = false; crowd.slice(0, 4).forEach((c, i) => pose(c, { x: BOT[0] - 3 + i * 2, z: BOT[2], y: 1 + eo(u) * 6 + i * .4, ry: 0, e: 'happy', armL: [-3, 0], armR: [-3, 0], legL: .3, legR: -.3 })); pose(noe, { x: BOT[0], z: BOT[2] + 1, y: 2 + eo(u) * 6, ry: 0, e: 'joy', armL: [-3, 0], armR: [-3, 0] }); catAt(BOT[0] + .2, 4.2 + eo(u) * 6, BOT[2] + 1.4, 0, { spot: 1 }); } },
  // 23 — les copies fondent au soleil
  { l: 23, ...raw([199.6, 1.4, 7.5], 13, 180, 3, -.4), move: 'none', f: (u, T) => crowd.forEach((c, i) => { const p = sub(i); pose(c, { x: p[0], z: p[2], ry: 'cam', e: 'scared', still: 1 }); melt(c, eo(u)); }) },
  { l: 23, k: 6, ...raw([sub(1)[0], 1.6, sub(1)[2]], 5, 180, .6, -.4), move: 'in', f: (u, T, c) => { const p = sub(1); pose(crowd[1], { x: p[0], z: p[2], ry: 'cam', e: 'scared', tremble: 1 }); melt(crowd[1], .3 + eo(u) * .7); ono('SPLOTCH', W * .5, H * .28, .1, c.s0 + c.dur * .7, T); } },
  // 24 — maman dit bonjour en souriant
  { l: 24, ...at([E.ROOM.x + 2, 2, -2], 6, 10, .8, 0), move: 'none', f: () => { pose(mom, { x: E.ROOM.x + 3.5, z: -2.5, y: .2, ry: -1, e: 'smile', armR: [0, 2.2] }); pose(noe, { x: E.ROOM.x + .8, z: -1.6, y: .2, ry: 1.2, e: 'happy' }); } },
  { l: 24, k: 6, ...at([E.ROOM.x + 3.5, 3.05, -2.5], 2.8, -40, .1, 0), move: 'in', amt: 1.12, f: () => pose(mom, { x: E.ROOM.x + 3.5, z: -2.5, y: .2, ry: 'cam', e: 'smile', still: 1 }) },
  // 25 — maman ne sourit jamais le matin
  { l: 25, ...at([E.ROOM.x + .8, 3.05, -1.6], 2.6, 60, 0, 0), move: 'in', amt: 1.14, f: (u, T, c) => { pose(noe, { x: E.ROOM.x + .8, z: -1.6, y: .2, ry: 'cam', e: 'shock' }); bang(noe, c.s0 + .1, T); } },
  { l: 25, k: 3, ...at([E.ROOM.x + 3.5, 3.05, -2.5], 2.2, -40, 0, 0), move: 'in', amt: 1.22, f: (u, T) => { pose(mom, { x: E.ROOM.x + 3.5, z: -2.5, y: .2, ry: 'cam', e: 'smile', still: 1, hz: Math.min(u * .6, .25) }); } },
];
build(S, reset);
