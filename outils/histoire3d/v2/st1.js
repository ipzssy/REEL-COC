// Histoire 1 — « Le village sans rire »
import * as E from './common.js';
const { V, at, P, build, walk, face, pose, chars, CAST, villagers, wp, ono, bang, badge, zzz, confetti, speedLines, shake, potGrow, ALLTREES, water, lerp, clamp, ease, eo, W, H, label, box, M, flowerBed, HERO, cat, group } = E;

const noe = CAST.noe(), mom = CAST.mom(), maire = CAST.maire(), fac = CAST.facteur(), voi = CAST.voisin(), leo = CAST.leo();
const crowd = villagers(8);
// panneau « INTERDIT DE RIRE » sur la place
const sign = group(-3.5, 0, -60); box(.18, 3.2, .18, 0x555555, 0, 1.6, 0, sign); { const l = label('INTERDIT DE RIRE', 3.4, 1.2, { bg: '#d8343a', color: '#ffffff', fs: 70, cw: 700, ch: 240 }, sign); l.position.set(0, 3.4, .12); }
const bed = flowerBed(191.4, 25.2, E.scene, Math.PI / 2);
const flowers = bed.children.filter(m => m.geometry && m.geometry.type === 'IcosahedronGeometry');
const kitty = cat(); kitty.position.set(187, 9.15, 12); kitty.rotation.y = Math.PI / 2;
const winGlow = E.plane(1.25, 2.5, new E.THREE.MeshStandardMaterial({ color: 0xffd27a, emissive: 0xffc04a, emissiveIntensity: 1.6 }), 3.6, 8, -69.88);
const crowdSpot = (i) => [-4.5 + (i % 4) * 3 + (i > 3 ? 1.4 : 0), 0, -58.5 + (i > 3 ? 2.6 : 0)];

let state = {};
function reset(T) {
  ALLTREES.forEach(t => { t.crown.visible = true; t.crown.material.color.set(0x63c23f); t.crown.scale.set(1, 1.08, 1); });
  water.material.color.set(0x3fb7e6); water.material.roughness = .15;
  flowers.forEach(f => { f.material = f.userData.m0 || (f.userData.m0 = f.material); f.scale.setScalar(1); });
  potGrow(1); kitty.visible = true; winGlow.visible = false; sign.visible = true;
}
const wilt = (k) => { ALLTREES.forEach(t => { t.crown.material.color.lerpColors(new E.THREE.Color(0x63c23f), new E.THREE.Color(0x9b7a45), k); t.crown.scale.setScalar(lerp(1, .35, k)); if (k > .98) t.crown.visible = false; }); };
const freeze = (k) => { water.material.color.lerpColors(new E.THREE.Color(0x3fb7e6), new E.THREE.Color(0xe6f6ff), k); water.material.roughness = lerp(.15, .5, k); };
const dead = M(0x8a6a3a); const wiltFlowers = (k) => flowers.forEach((f, i) => { if (k > .5) f.material = dead; f.scale.setScalar(lerp(1, .55, k)); });
const crowdPose = (o = {}) => crowd.forEach((c, i) => { const p = crowdSpot(i); pose(c, { x: p[0], z: p[2], ry: Math.PI + (o.turn ? 0 : 0), ...(typeof o.p === 'function' ? o.p(i) : o.p || {}) }); });
const crowdFaceCam = (o = {}) => crowd.forEach((c, i) => { const p = crowdSpot(i); pose(c, { x: p[0], z: p[2], ry: 'cam', ...(typeof o === 'function' ? o(i) : o) }); });
const RY = 0; // y du sol de la chambre
const inRoom = (c, x, z, o = {}) => pose(c, { x: E.ROOM.x + x, z, y: .2, ...o });
const lie = (c, o = {}) => { pose(c, { x: E.ROOM.x - 4.9, z: -1.4, y: 1.3, still: 1, ...o }); c.root.rotation.x = -Math.PI / 2; };
const mayorSteps = (o = {}) => pose(maire, { x: 0, z: -66.6, y: 1.6, ry: 0, ...o });

const S = [
  // 0 — accroche: le village, l'interdit
  { l: 0, ...at([0, 3, -40], 26, 8, 9, -1), move: 'in', amt: 1.12, f: (u) => { crowd.forEach((c, i) => walk(c, [-3 + i * .9, 0, -20 - i * 3], [-3 + i * .9, 0, -28 - i * 3], u, { e: 'bored' })); } },
  { l: 0, k: 5, ...at([-2.8, 3, -59.2], 7.5, 0, .3, .2), move: 'in', amt: 1.1, f: (u, T, c) => { pose(maire, { x: -2, z: -58, ry: 'cam', e: 'angry', armR: [-1.6, .3], talk: 1 }); bang(maire, c.s0 + .15, T); } },
  // 1 — dimanche midi cinq minutes
  { l: 1, cam: [0, 11, -40], look: [0, 13.5, -70], fov: 40, move: 'in', amt: 1.1 },
  { l: 1, k: 5, ...at([0, 1.6, -57], 11, 0, 1.2, 0), move: 'out', f: (u, T, c) => { crowdFaceCam(i => ({ e: 'laugh', jump: 7 + i, jumpH: .4 })); badge('5:00', W / 2, H * .2, c.s0, T); } },
  // 2 — le maire explique
  { l: 2, ...at([0, 3.4, -66.6], 5.5, 0, .3, .2), move: 'in', f: () => mayorSteps({ e: 'angry', talk: 1, armR: [-1.2, .6] }) },
  { l: 2, k: 6, ...at([0, 2.4, -58.5], 6, 145, 1.6, -.3), move: 'none', f: () => { mayorSteps({ e: 'angry', talk: 1, armR: [-1.4, .4] }); crowdPose({ p: { e: 'worried' } }); } },
  { l: 2, k: 9, ...at([0, 4.4, -66.6], 3.4, -15, 0, 0), move: 'in', amt: 1.1, f: () => mayorSteps({ e: 'angry', talk: 1, hx: .1, armL: [-1.8, -.2] }) },
  // 3 — Noé
  { l: 3, ...at([1, 2.85, 14], 3, 15, .1, 0), move: 'in', amt: 1.12, f: () => pose(noe, { x: 1, z: 14, ry: .2, e: 'happy', talk: 1 }) },
  { l: 3, k: 5, ...at([1, 2, 14], 6.5, -10, 1, 0), move: 'out', f: (u, T, c) => { pose(noe, { x: 1, z: 14, ry: -.1, e: 'laugh', jump: 9, armL: [0, -2.6], armR: [0, 2.6] }); ono('HA HA!', W * .3, H * .3, -.15, c.s0 + .1, T); } },
  // 4 — petit-déj / école / en dormant
  { l: 4, ...at([E.ROOM.x + 3.8, 2.4, -1], 5, 30, .6, 0), move: 'in', f: () => inRoom(noe, 2.6, -1, { ry: 1.2, e: 'laugh', armR: [-1.2, .2], jump: 8, jumpH: .15 }) },
  { l: 4, k: 2, ...at([2, 2.5, 4], 6, 20, .6, 0), move: 'none', f: () => { pose(noe, { x: 1.2, z: 4, ry: .8, e: 'laugh', jump: 9, jumpH: .3 }); pose(leo, { x: 3, z: 4.4, ry: -.9, e: 'joy' }); } },
  { l: 4, k: 4, cam: [E.ROOM.x - 4.9, 5.2, -2.6], look: [E.ROOM.x - 4.9, 1.8, -4.3], move: 'in', f: (u, T) => { lie(noe, { e: 'laugh', blink: true }); zzz(V(E.ROOM.x - 4.6, 2.8, -4.6), T); } },
  // 5 — maman, la fenêtre
  { l: 5, cam: [E.ROOM.x + 2.4, 3.0, -6.3], look: [E.ROOM.x + 3.8, 2.7, -2], move: 'in', f: () => { inRoom(mom, 3.8, -2, { ry: Math.PI + .3, e: 'worried', talk: 1, armR: [-1.2, -.3] }); } },
  { l: 5, k: 4, cam: [E.RWIN.x - 1.2, 2.9, -12.8], look: [E.RWIN.x - .2, 2.6, -7], move: 'in', amt: 1.12, f: () => { inRoom(noe, 0.9, -6.1, { ry: Math.PI, e: 'sad', hx: .1 }); inRoom(mom, 3.2, -4.6, { ry: Math.PI - .2, e: 'worried' }); } },
  { l: 5, k: 7, cam: [207, 3, 14], look: [189, 4.5, 12], fov: 50, move: 'out', f: () => { } },
  // 6 — l'oreiller
  { l: 6, cam: [E.ROOM.x - 4.2, 5.6, -1.2], look: [E.ROOM.x - 4.9, 1.6, -3.6], move: 'none', f: () => lie(noe, { e: 'joy', tremble: 1 }) },
  { l: 6, k: 8, cam: [E.ROOM.x - 4.9, 6.2, -1.6], look: [E.ROOM.x - 4.9, 1.6, -4.4], move: 'in', amt: 1.12, f: () => { lie(noe, { e: 'joy', tremble: 1 }); } },
  // 7 — facteur / voisin
  { l: 7, ...at([192, 2.85, 18.4], 3.4, 70, .2, 0), move: 'in', f: () => pose(fac, { x: 192, z: 18.4, ry: 'cam', e: 'bored' }) },
  { l: 7, k: 5, ...at([190.6, 2.2, 25.2], 6.5, 90, .8, -.3), move: 'none', f: (u) => { pose(voi, { x: 190.1, z: 25.2, ry: 1.57, e: 'sad', armR: [-1.3, 0], armL: [-1.3, 0] }); } },
  // 8 — le chat sur le toit
  { l: 8, cam: [191.9, 10.5, 12.9], look: [187, 9.5, 12], move: 'in', amt: 1.12 },
  // 9 — les fleurs fanent
  { l: 9, cam: [195.9, 2.8, 26.2], look: [191.4, .6, 25.2], move: 'none', f: (u) => wiltFlowers(eo(u)) },
  { l: 9, k: 6, ...at([190.1, 2.9, 25.2], 3.2, 90, .1, 0), move: 'in', amt: 1.12, f: (u, T, c) => { wiltFlowers(1); pose(voi, { x: 190.1, z: 25.2, ry: 1.57, e: 'scared' }); bang(voi, c.s0 + .1, T); } },
  // 10 — arbres, rivière gelée, en plein été
  { l: 10, ...at([0, 4, 20], 14, 0, 4, 0), move: 'none', f: (u) => wilt(eo(u * 1.2)) },
  { l: 10, k: 7, cam: [415, 5, 10], look: [400, 1.5, 0], move: 'in', f: (u) => { wilt(1); freeze(eo(u * 1.5)); } },
  { l: 10, k: 12, ...at([401, 3.6, 0], 3, -70, .2, -.1), move: 'in', amt: 1.12, f: (u, T, c) => { wilt(1); freeze(1); pose(noe, { x: 401, z: 0, y: .88, ry: -1.2, e: 'shock', armL: [0, -.4], armR: [0, .4] }); bang(noe, c.s0 + .1, T); } },
  // 11 — silence, cloches muettes
  { l: 11, ...at([0, 18, -40], 30, 30, 12, 0), move: 'out', f: () => wilt(1) },
  { l: 11, k: 5, cam: [-6, 12, -46], look: [0, 14, -70], fov: 40, move: 'in', amt: 1.12, f: () => wilt(1) },
  // 12 — tout le village va voir le maire
  { l: 12, ...at([0, 2, -52], 12, 180, 4, 0), move: 'in', f: (u) => { wilt(1); crowd.forEach((c, i) => { const p = crowdSpot(i); walk(c, [p[0], 0, p[2] + 8], p, u, { e: 'worried' }); }); mayorSteps({ e: 'angry' }); } },
  // 13 — le maire accuse
  { l: 13, ...at([0, 3.6, -66.6], 4, 10, -.5, .3), move: 'in', amt: 1.1, f: () => { wilt(1); mayorSteps({ e: 'angry', talk: 1, armR: [-1.6, .2] }); } },
  { l: 13, k: 4, cam: [2.2, 5, -66.2], look: [0, 1.8, -58], move: 'none', f: (u, T, c) => { wilt(1); mayorSteps({ e: 'angry', talk: 1, armR: [-1.6, .2] }); crowdPose({ p: i => ({ e: 'scared', ry: Math.PI + (i % 2 ? .3 : -.3) }) }); } },
  { l: 13, k: 8, ...at([0, 4.4, -66.6], 3.4, -15, 0, 0), move: 'in', amt: 1.12, f: () => { wilt(1); mayorSteps({ e: 'angry', talk: 1, armL: [-1.8, -.2] }); } },
  // 14 — mais moi j'avais remarqué un truc
  { l: 14, ...at([E.ROOM.x + 1.2, 2.85, -5.2], 2.6, 0, .1, 0), move: 'in', amt: 1.14, f: () => { inRoom(noe, 1.2, -5.2, { ry: 0, e: 'determined', look: .6 }); } },
  // 15 — chaque fois que je riais à la fenêtre…
  { l: 15, cam: [E.RWIN.x - .9, 2.9, -12.6], look: [E.RWIN.x - .3, 2.6, -7], move: 'none', f: (u) => { inRoom(noe, .6, -6.2, { ry: Math.PI, e: 'laugh', jump: 8, jumpH: .15 }); potGrow(1 + u * .3); } },
  { l: 15, k: 8, cam: [E.RWIN.x + 2.2, 3.6, -11.5], look: [E.RWIN.x + 1.2, 3.4, -6.55], move: 'in', amt: 1.12, f: (u) => potGrow(1.3 + eo(u) * .9) },
  // 16 — plus je riais, plus elle poussait
  { l: 16, ...at([E.ROOM.x + 1.6, 3, -4.5], 6, 20, .3, .4), move: 'out', f: (u) => { inRoom(noe, .4, -4.6, { ry: .6, e: 'laugh', jump: 8, jumpH: .2 }); potGrow(2.2 + eo(u) * 1.6); } },
  { l: 16, k: 6, cam: [E.ROOM.x + 3.6, 1.1, -2.2], look: [E.ROOM.x + 2.2, 4.6, -6.5], fov: 50, move: 'in', f: (u, T, c) => { potGrow(4.9); inRoom(noe, 1.4, -4.4, { ry: Math.PI - .2, e: 'surprised', hx: -.4 }); bang(noe, c.s0 + .15, T); } },
  // 17 — je sors sur la place, je ris très fort
  { l: 17, cam: [8.5, 2.6, -47], look: [-1, 1.6, -49], move: 'none', f: (u, T) => { wilt(1); walk(noe, [-2, 0, -42], [0, 0, -55], u, { run: 1, e: 'determined' }); speedLines(0, H * .25, W, H * .4, T); crowdPose({ p: { e: 'bored' } }); } },
  { l: 17, k: 7, ...at([0, 2.85, -55], 3.2, 0, .3, 0), move: 'in', amt: 1.12, f: (u, T, c) => { wilt(1); pose(noe, { x: 0, z: -55, ry: 0, e: 'laugh', armL: [0, -2.4], armR: [0, 2.4], jump: 9, jumpH: .25 }); ono('HA HA HA!', W * .5, H * .22, -.1, c.s0 + .05, T, 110); } },
  { l: 17, k: 10, ...at([0, 2, -55], 9, 20, 2, 0), move: 'out', f: (u, T, c) => { wilt(1); pose(noe, { x: 0, z: -55, ry: .3, e: 'laugh', armL: [0, -2.6], armR: [0, 2.6], jump: 10, jumpH: .4 }); shake(.05, T); crowdPose({ p: { e: 'shock' } }); ono('HA!', W * .25, H * .3, -.3, c.s0, T); ono('HA!', W * .75, H * .36, .25, c.s0 + .12, T); } },
  // 18 — tout le monde choqué
  { l: 18, ...at([0, 2.6, -57.5], 10, 0, .6, 0), move: 'in', amt: 1.1, f: (u, T, c) => { wilt(1); crowdFaceCam(i => ({ e: 'shock', armL: [0, -.3], armR: [0, .3] })); crowd.slice(0, 4).forEach((cc, i) => bang(cc, c.s0 + .08 * i, T)); } },
  // 19 — le copain, sa mère, tout le village
  { l: 19, ...at([-1.5, 2.85, -56], 3, 10, .2, 0), move: 'in', amt: 1.12, f: (u) => { wilt(1); pose(leo, { x: -1.5, z: -56, ry: .1, e: u < .35 ? 'surprised' : 'laugh', jump: u < .35 ? 0 : 9, jumpH: .2 }); } },
  { l: 19, k: 5, ...at([2.2, 2.85, -56.5], 3, -10, .2, 0), move: 'none', f: () => { wilt(1); pose(mom, { x: 2.2, z: -56.5, ry: -.1, e: 'laugh', jump: 8, jumpH: .2 }); } },
  { l: 19, k: 8, ...at([0, 2, -57], 15, 0, 6, 0), move: 'out', amt: 1.12, f: (u, T, c) => { wilt(1 - eo(u) * .5); crowdFaceCam(i => ({ e: 'laugh', jump: 7 + i, jumpH: .45 })); pose(noe, { x: 0, z: -54.5, ry: 0, e: 'laugh', jump: 9, jumpH: .5 }); pose(leo, { x: -2, z: -54, ry: .2, e: 'laugh', jump: 8, jumpH: .5 }); pose(mom, { x: 2, z: -54, ry: -.2, e: 'joy' }); confetti(T, c.s0 + .2); } },
  // 20 — renouveau
  { l: 20, ...at([0, 4, 20], 14, 0, 4, 0), move: 'in', f: (u) => wilt(1 - eo(u * 1.3)) },
  { l: 20, k: 4, cam: [415, 5, 10], look: [400, 1.5, 0], move: 'out', f: (u) => freeze(1 - eo(u * 1.4)) },
  // 21 — le maire s'enfuit
  { l: 21, ...at([0, 2.5, -64], 13, 12, 2.5, 0), move: 'none', f: (u, T, c) => { walk(maire, [3, 0, -61], [0, 0, -69.5], u * 1.1, { run: 1, e: 'scared', y: u > .45 ? 1.6 : u * 3.5 }); speedLines(0, H * .3, W, H * .3, T); ono('HUSS!', W * .7, H * .3, .2, c.s0 + .1, T); } },
  // 22 — rire tous les jours
  { l: 22, ...at([0, 3, -30], 22, 160, 9, 0), move: 'in', f: (u, T, c) => { crowd.forEach((cc, i) => pose(cc, { x: -6 + (i % 4) * 4, z: -30 + Math.floor(i / 4) * 4, ry: 'cam', e: 'laugh', jump: 6 + i, jumpH: .35 })); pose(noe, { x: 0, z: -27, ry: 'cam', e: 'laugh', jump: 9, jumpH: .5 }); confetti(T, c.s0 - 1); } },
  { l: 22, k: 6, ...at([0, 2.85, -27], 3.2, 160, .3, 0), move: 'out', f: (u, T, c) => { pose(noe, { x: 0, z: -27, ry: 'cam', e: 'joy', jump: 9, jumpH: .2 }); pose(leo, { x: -1.6, z: -26, ry: 'cam', e: 'laugh' }); confetti(T, c.s0 - 1.5); } },
  // 23 — le soir, par la fenêtre
  { l: 23, mode: 'dusk', cam: [E.ROOM.x + .2, 3.1, -13.2], look: [E.ROOM.x + .2, 2.9, -7], move: 'in', f: () => inRoom(noe, .2, -6.2, { ry: Math.PI, e: 'neutral', look: -.3, lookY: .3 }) },
  { l: 23, k: 8, mode: 'dusk', cam: [2, 7, -38], look: [2, 9.5, -70], move: 'in', amt: 1.2, f: () => { winGlow.visible = true; sign.visible = false; } },
  // 24 — il riait, avec la voix de cent personnes
  { l: 24, mode: 'night', ...at([0, 2.85, -55], 3.4, 0, .2, 0), move: 'in', amt: 1.15, f: (u, T) => { sign.visible = false; pose(maire, { x: 0, z: -55, ry: 0, e: 'smug' }); } },
  { l: 24, k: 2, mode: 'night', ...at([0, 2.85, -55], 2.3, 0, 0, 0), move: 'in', amt: 1.2, f: (u, T, c) => { sign.visible = false; pose(maire, { x: 0, z: -55, ry: 0, e: 'laugh', tremble: 1, jump: 10, jumpH: .08 }); shake(.02, T); for (let k = 0; k < 6; k++) ono('HA', W * (.2 + (k % 3) * .3), H * (.14 + Math.floor(k / 3) * .14), (k % 2 ? .25 : -.25), c.s0 + .15 + k * .2, T, 120 + k * 10); } },
];
build(S, reset);
