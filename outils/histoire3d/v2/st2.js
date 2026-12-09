// Histoire 2 — « Les lettres de demain »
import * as E from './common.js';
const { V, at, P, build, walk, face, pose, CAST, villagers, wp, ono, bang, badge, confetti, speedLines, shake, lerp, clamp, ease, eo, W, H, box, cyl, M, group, ctex, plane, THREE, AL, AV } = E;

const noe = CAST.noe(), mom = CAST.mom(), maire = CAST.maire(), fac = CAST.facteur(), leo = CAST.leo(), fille = CAST.fille();
const crowd = villagers(8);
const D = P.door(); // devant la porte de Noé
const MB = [191.2, 0, 17.6];
// --- accessoires
function letter(txt) { const g = group(); box(.62, .42, .03, 0xfdfaf0, 0, 0, 0, g, .01); if (txt) { const t = ctex(512, 340, (c) => { c.fillStyle = '#fdfaf0'; c.fillRect(0, 0, 512, 340); c.fillStyle = '#23305a'; c.textAlign = 'center'; c.font = 'italic 700 60px cursive'; txt.split('\n').forEach((l, i, a) => c.fillText(l, 256, 170 + (i - (a.length - 1) / 2) * 76)); }); plane(.6, .4, new THREE.MeshStandardMaterial({ map: t }), 0, 0, .02, g); } else { const s = cyl(.06, .06, .02, 0xd8343a, 0, 0, .02, g, 16); s.rotation.x = Math.PI / 2; } return g; }
const L1 = letter(), L2 = letter('Ne laisse personne\ncouper l\'arbre.'), L3 = letter('Merci.\n— Toi, dans 20 ans'), LH = Array.from({ length: 10 }, () => letter());
// lettre attachée à la main (comme la hache sur maire.body) : bout du bras, face à l'avant du perso, redressée
const hold = (c, Lt, side = 'armR') => { Lt.visible = true; const a = c[side]; if (Lt.parent !== a) a.add(Lt); Lt.scale.setScalar(1.35); Lt.position.set(0, -1.5, .32); Lt.rotation.order = 'ZYX'; Lt.rotation.set(-a.rotation.x - .25, 0, -a.rotation.z); };
const axe = group(); { cyl(.06, .07, 1.6, 0x8b5a2b, 0, 0, 0, axe, 8); box(.08, .45, .55, 0xb8bec6, 0, .6, .25, axe, .02); }
const axeH = axe.clone(); maire.body.add(axeH); axeH.position.set(-.62, 2.55, .4); axeH.rotation.set(0, Math.PI / 2, .45);
const holdAxe = (c) => { axeH.visible = true; };
const shutters = group(0, 0, AV.mairieZ); for (let i = -2; i <= 1; i++) for (const y of [4, 8]) box(1.5, 2.8, .14, 0x2e6e5e, i * 2.4 + 1.2, y, .12, shutters, .03);
const bagM = M(0x8b5a2b); const bag = box(.5, .6, .3, bagM, 0, 0, 0, E.scene, .08);
const withBag = (c) => { bag.visible = true; c.root.updateWorldMatrix(true, true); bag.position.copy(c.body.localToWorld(V(.62, 1.4, .1))); bag.rotation.y = c.root.rotation.y; };

function reset() { [L1, L2, L3, axe, axeH, bag, ...LH].forEach(o => o.visible = false); shutters.visible = false; }
const street = (i) => [196 + (i % 2) * 8.4 - (i % 2 ? 0 : 1), 0, 4 + i * 3.2];
const readers = (o = {}) => crowd.forEach((c, i) => { const p = street(i); pose(c, { x: p[0], z: p[2], ry: 'cam', e: o.e || 'happy', armR: [-1.25, -.35], armL: [-1.25, .35], hx: .25, ...(o.p ? o.p(i) : {}) }); hold(c, LH[i]); });
const tz = AL.treeZ, TX = AL.x;
const sitFac = (o = {}) => pose(fac, { x: TX + 1.2, z: tz + 3.4, y: -.82, ry: -.2, legL: -1.5, legR: -1.5, ...o });

const S = [
  // 0 — accroche
  { l: 0, ...at([195, 2.2, 3], 15, 215, 4, 0), move: 'in', amt: 1.1, f: (u) => { walk(fac, [195, 0, 0], [195, 0, 8], u, { e: 'neutral' }); withBag(fac); } },
  { l: 0, k: 5, ...at([195, 2.6, 6], 3.2, 200, .2, 0), move: 'in', amt: 1.12, f: (u) => { pose(fac, { x: 195, z: 6, ry: 'cam', e: 'neutral', armR: [-1.3, .2] }); withBag(fac); hold(fac, L1); } },
  { l: 0, k: 8, ...at([195, 2.4, 6], 17, 150, 5, 0), move: 'in', amt: 1.1, f: (u, T, c) => { pose(fac, { x: 195, z: 6, ry: 'cam', e: 'smug', armR: [-1.3, .2] }); hold(fac, L1); } },
  // 1 — 8h, la lettre de demain
  { l: 1, ...at([200, 2, 12], 18, 160, 8, -1), move: 'out', f: (u, T, c) => { readers({ e: 'neutral' }); badge('8:00', W / 2, H * .22, c.s0 + .05, T); } },
  { l: 1, k: 4, ...at([195, 2.3, 3.9], 5, 90, .4, 0), move: 'in', f: () => readers({ p: i => ({ e: i % 2 ? 'surprised' : 'happy' }) }) },
  // 2 — Noé
  { l: 2, ...at([D[0], 2.85, D[2]], 3, 90, .1, 0), move: 'in', amt: 1.12, f: () => pose(noe, { x: D[0], z: D[2], ry: 'cam', e: 'happy', talk: 1 }) },
  { l: 2, k: 6, ...at([D[0], 3, D[2]], 20, 90, 4, 1), move: 'none', f: () => pose(noe, { x: D[0], z: D[2], ry: 'cam', e: 'sad', hx: .15 }) },
  // 3 — pas une seule
  { l: 3, ...at([MB[0] + .6, 2.4, MB[2] - 1.1], 3.2, 30, .4, 0), move: 'in', amt: 1.12, f: () => pose(noe, { x: MB[0] + .6, z: MB[2] - 1.1, ry: 'cam', e: 'sad', armR: [-1.4, .2] }) },
  // 4 — le facteur passe sans ralentir
  { l: 4, ...at([196, 2, 14], 9, 120, 1.5, 0), move: 'none', f: (u, T) => { walk(fac, [195.2, 0, 4], [195.2, 0, 24], u, { e: 'bored', run: 1 }); withBag(fac); pose(noe, { x: 192.2, z: 15.4, ry: 1.2, e: 'sad' }); speedLines(0, H * .35, W, H * .25, T, 5); } },
  { l: 4, k: 6, ...at([192.2, 2.85, 15.4], 2.8, 60, .2, 0), move: 'in', f: () => pose(noe, { x: 192.2, z: 15.4, ry: 1.5, e: 'sad', look: .8 }) },
  // 5 — les copains lisent la leur
  { l: 5, ...at([0, 2, 6], 9, 20, 2, 0), move: 'none', f: (u) => { walk(leo, [-1.2, 0, 2], [-1.2, 0, 8], u, { e: 'happy', armR: [-1, .2] }); hold(leo, LH[0]); walk(fille, [1.2, 0, 2.6], [1.2, 0, 8.6], u, { e: 'happy', armR: [-1, .2] }); hold(fille, LH[1]); } },
  // 6 — foot / pluie
  { l: 6, ...at([-1.2, 2.85, 6], 3, 15, .2, 0), move: 'in', amt: 1.12, f: (u, T, c) => { pose(leo, { x: -1.2, z: 6, ry: 'cam', e: 'laugh', jump: 9, jumpH: .25, armL: [0, -2.4], armR: [-1.1, .2] }); hold(leo, LH[0]); ono('GOAL!', W * .7, H * .2, .2, c.s0 + .1, T); } },
  { l: 6, k: 6, ...at([0, 3, 6], 24, 20, 6, 0), move: 'out', f: () => { pose(fille, { x: 1.2, z: 6.6, ry: 'cam', e: 'worried', hx: -.35, lookY: -1, armR: [-1.1, .2] }); hold(fille, LH[1]); } },
  // 7 — maman et le café
  { l: 7, ...at([E.ROOM.x + 2.2, 2.4, -1.2], 5, 70, .6, 0), move: 'in', f: () => { pose(mom, { x: E.ROOM.x + 2.2, z: -1.2, y: .2, ry: 1.3, e: 'happy', armR: [-1.2, .2], hx: .2 }); hold(mom, LH[2]); } },
  { l: 7, k: 8, ...at([E.ROOM.x + 2.2, 3.05, -1.2], 2.8, 60, .1, 0), move: 'in', amt: 1.1, f: () => { pose(mom, { x: E.ROOM.x + 2.2, z: -1.2, y: .2, ry: 1.1, e: 'smug', armR: [-1.2, .2] }); hold(mom, LH[2]); } },
  // 8 — boîte aux lettres vide
  { l: 8, ...at([MB[0] + .4, 2.2, MB[2] - .4], 4.5, 30, .6, 0), move: 'none', f: () => pose(noe, { x: MB[0] + .7, z: MB[2] - .9, ry: -.6, e: 'sad', hx: .35, lookY: 1 }) },
  { l: 8, k: 7, ...at([MB[0], 1.45, MB[2]], 1.4, 90, .3, 0), move: 'in', amt: 1.12 },
  // 9 — toutes les lettres disaient la même chose
  { l: 9, ...at([199.7, 1.8, 10], 22, 180, 3, 0), move: 'out', f: () => readers({ e: 'neutral' }) },
  { l: 9, k: 7, ...at([204.4, 2.6, 13.6], 3.4, 270, .2, 0), move: 'in', amt: 1.1, f: () => readers({ p: () => ({ e: 'worried' }) }) },
  // 10 — demain ne sortez pas
  { l: 10, ...at([204.4, 2.9, 7.2], 3, 270, 0, 0), move: 'in', amt: 1.14, f: (u, T, c) => { readers({ p: () => ({ e: 'scared', tremble: 1 }) }); bang(crowd[1], c.s0 + .1, T); } },
  // 11 — le maire ferme les volets
  { l: 11, ...at([0, 3.6, -66.8], 9, 8, 1, 0), move: 'none', f: (u) => { pose(maire, { x: 0, z: -66.8, y: 1.6, ry: 'cam', e: 'smug', armR: [-.4, .2] }); shutters.visible = u > .45; } },
  { l: 11, k: 4, ...at([0, 6, -70], 26, 0, 1, 0), move: 'in', amt: 1.1, f: (u) => { shutters.visible = true; } },
  { l: 11, k: 9, ...at([0, 2.4, -57.5], 8, 0, .5, 0), move: 'none', f: () => { shutters.visible = true; crowd.forEach((c, i) => pose(c, { x: -4.5 + (i % 4) * 3 + (i > 3 ? 1.4 : 0), z: -58.5 + (i > 3 ? 2.6 : 0), ry: 'cam', e: 'bored' })); } },
  // 12 — rues vides
  { l: 12, ...at([200, 2, 10], 22, 180, 7, -1), move: 'none' },
  { l: 12, k: 5, ...at([0, 3, -10], 28, 0, 6, 0), move: 'out', mode: 'dusk' },
  // 13 — sauf moi
  { l: 13, ...at([0, 2, 6], 20, 0, 5, 0), move: 'in', amt: 1.12, mode: 'dusk', f: () => pose(noe, { x: 0, z: 6, ry: 0, e: 'worried', look: .5 }) },
  // 14 — je suis sorti
  { l: 14, ...at([D[0], 2, D[2]], 7, 75, 1, 0), move: 'none', f: (u) => walk(noe, [D[0] - 1.5, 0, D[2]], [D[0] + 1.8, 0, D[2]], u, { e: 'determined' }) },
  // 15 — jambes qui tremblent / silence
  { l: 15, ...at([0, 2.3, 6], 3.6, 10, .4, 0), move: 'in', amt: 1.1, mode: 'dusk', f: () => pose(noe, { x: 0, z: 6, ry: 0, e: 'scared', tremble: 1 }) },
  { l: 15, k: 3, ...at([0, 6, -20], 30, 180, 8, 0), move: 'out', mode: 'dusk', f: (u) => walk(noe, [0, 0, -4], [0, 0, -7], u, { e: 'scared' }) },
  // 16 — la ruelle, le facteur qui pleure
  { l: 16, ...at([TX, 1.8, -30], 10, 0, 1, 0), move: 'in', f: (u) => walk(noe, [TX, 0, -26], [TX, 0, -34], u, { e: 'worried' }) },
  { l: 16, k: 5, ...at([TX + .6, 2, tz + 4], 7, 0, .5, 0), move: 'in', amt: 1.1, f: () => sitFac({ e: 'sad', tear: 1, hx: .3 }) },
  { l: 16, k: 9, ...at([TX + 1.2, 1.9, tz + 3.4], 2.6, -15, .2, 0), move: 'none', f: () => sitFac({ e: 'sad', tear: 1, hx: .15 }) },
  // 17 — je trouve les lettres dans ce tronc
  { l: 17, ...at([TX, 2.5, tz + 3.4], 26, 0, 4, 1), move: 'in', f: () => sitFac({ e: 'sad', talk: 1, tear: 1 }) },
  { l: 17, k: 8, ...at([TX, 2, tz + 4], 6.5, -12, .5, 0), move: 'none', f: () => { pose(fac, { x: TX - .6, z: tz + 3.7, ry: Math.PI, armR: [-1.6, 0], e: 'neutral' }); pose(noe, { x: TX + 1.4, z: tz + 5.5, ry: -2.6, e: 'surprised' }); } },
  { l: 17, k: 13, ...at([TX, 4.5, tz], 14, 0, 0, 0), move: 'in', amt: 1.15 },
  // 18 — il y en avait une pour toi
  { l: 18, ...at([TX + .4, 2.4, tz + 4.6], 5, 20, .6, 0), move: 'none', f: () => { pose(fac, { x: TX - .3, z: tz + 4.4, ry: 1.3, e: 'neutral', talk: 1, armR: [-1.5, .1] }); hold(fac, L1); pose(noe, { x: TX + 1.4, z: tz + 4.8, ry: -1.6, e: 'surprised' }); } },
  { l: 18, k: 7, ...at([TX + 1.4, 2.85, tz + 4.8], 2.6, -60, .1, 0), move: 'in', amt: 1.12, f: (u, T, c) => { pose(noe, { x: TX + 1.4, z: tz + 4.8, ry: -1.0, e: 'shock' }); bang(noe, c.s0 + .1, T); } },
  // 19 — mon écriture
  { l: 19, cam: [TX + 1.4, 3.2, tz + 6.3], look: [TX + 1.4, 1.75, tz + 5.4], fov: 38, move: 'in', amt: 1.08, f: () => { L2.visible = true; E.scene.add(L2); L2.scale.setScalar(1); L2.position.set(TX + 1.4, 1.8, tz + 5.5); L2.rotation.set(-1.0, 0, 0); } },
  { l: 19, k: 3, ...at([TX + 1.4, 2.85, tz + 5.2], 2.4, 0, .1, 0), move: 'in', amt: 1.14, f: () => { pose(noe, { x: TX + 1.4, z: tz + 5.2, ry: 0, e: 'scared', armR: [-1.2, .2], armL: [-1.2, -.2] }); hold(noe, L2); } },
  // 20 — le maire derrière avec une hache
  { l: 20, ...at([TX, 2.85, tz + 6], 4, 0, .3, 0), move: 'none', f: (u) => pose(noe, { x: TX, z: tz + 6, ry: lerp(Math.PI, 0, ease(u)), e: 'worried' }) },
  { l: 20, k: 4, ...at([TX, 2.4, tz + 10], 5, 190, .2, .2), move: 'in', amt: 1.12, f: (u, T, c) => { pose(maire, { x: TX, z: tz + 10, ry: Math.PI, e: 'smug', armR: [-.5, .1] }); holdAxe(maire); pose(noe, { x: TX + .9, z: tz + 6.3, ry: 0, e: 'shock' }); } },
  { l: 20, k: 9, ...at([TX, 3.1, tz + 10], 4, 195, 0, 0), move: 'in', amt: 1.12, f: (u, T) => { pose(maire, { x: TX, z: tz + 10, ry: Math.PI, e: 'angry', armR: [-.6, .1] }); holdAxe(maire); } },
  // 21 — j'ai crié / tout le village sort
  { l: 21, ...at([TX, 2.85, tz + 6], 3, 10, .2, 0), move: 'in', amt: 1.12, f: (u, T, c) => { pose(noe, { x: TX, z: tz + 6, ry: 0, e: 'scared', mouth: 1, armL: [0, -.6], armR: [0, .6] }); shake(.03, T); ono('AU SECOURS !', W / 2, H * .22, -.08, c.s0 + .05, T, 104); } },
  { l: 21, k: 2, ...at([TX, 2, tz + 18], 8, 180, 2, 0), move: 'none', f: (u, T) => { crowd.forEach((c, i) => walk(c, [TX - 1.2 + (i % 3) * 1.2, 0, tz + 28 + i * 1.2], [TX - 1.2 + (i % 3) * 1.2, 0, tz + 20 + i * 1.2], u, { run: 1, e: 'angry' })); speedLines(0, H * .3, W, H * .35, T); } },
  // 22 — il lâche la hache et s'enfuit
  { l: 22, ...at([TX, 2.6, tz + 10], 3.5, 180, .3, 0), move: 'none', f: (u, T) => { pose(maire, { x: TX, z: tz + 10, ry: Math.PI, e: 'scared', armL: [0, -.5], armR: [0, .5] }); axe.visible = true; axe.position.set(TX + .8, lerp(1.4, .15, eo(u * 2)), tz + 10.4); axe.rotation.set(0, 0, lerp(-.4, -1.57, eo(u * 2))); } },
  { l: 22, k: 6, ...at([TX, 2, tz + 14], 10, 6, 2, 0), move: 'out', f: (u, T, c) => { walk(maire, [TX, 0, tz + 10], [TX + 1, 0, tz + 22], u, { run: 1, e: 'scared' }); speedLines(0, H * .3, W, H * .3, T); ono('HUSS!', W * .3, H * .28, -.2, c.s0 + .05, T); } },
  // 23 — le vieil arbre, personne n'ose approcher
  { l: 23, ...at([TX, 6, tz], 32, 0, 1, 1), move: 'in', amt: 1.08 },
  { l: 23, k: 7, cam: [TX + .5, 2.6, tz + 5.5], look: [TX, 1.8, tz + 15], fov: 50, move: 'out', f: () => crowd.forEach((c, i) => pose(c, { x: TX - 1.6 + (i % 4) * 1.1, z: tz + 14 + Math.floor(i / 4) * 1.4, ry: Math.PI, e: 'worried' })) },
  // 24 — première lettre
  { l: 24, ...at([MB[0] + .8, 2.4, MB[2] - .4], 5.5, 40, .6, 0), move: 'none', f: () => { pose(noe, { x: MB[0] + .8, z: MB[2] - 1, ry: -.4, e: 'happy', armR: [-1.4, .1] }); hold(noe, L1); pose(fac, { x: MB[0] + 3.2, z: MB[2] - 3.2, ry: -.6, e: 'happy' }); withBag(fac); } },
  { l: 24, k: 5, ...at([MB[0] + .8, 2.85, MB[2] - 1], 2.8, 110, .2, 0), move: 'in', amt: 1.1, f: (u, T, c) => { pose(noe, { x: MB[0] + .8, z: MB[2] - 1, ry: 1.9, e: 'joy', jump: 8, jumpH: .2, armR: [-1.4, .1] }); hold(noe, L1); confetti(T, c.s0 + .1, 40); } },
  // 25 — merci, signé toi dans 20 ans
  { l: 25, cam: [MB[0] + .8, 2.9, MB[2] - .2], look: [MB[0] + .8, 1.75, MB[2] - .9], fov: 38, move: 'in', amt: 1.06, f: () => { L3.visible = true; E.scene.add(L3); L3.scale.setScalar(1); L3.position.set(MB[0] + .8, 1.8, MB[2] - .85); L3.rotation.set(-1.0, 0, 0); } },
  { l: 25, k: 4, ...at([MB[0] + .8, 2.85, MB[2] - 1], 2.3, 100, .1, 0), move: 'in', amt: 1.18, f: (u, T, c) => { pose(noe, { x: MB[0] + .8, z: MB[2] - 1, ry: 1.6, e: 'shock', armR: [-1.2, .1] }); hold(noe, L3); bang(noe, c.s0 + .2, T); } },
];
build(S, reset);
