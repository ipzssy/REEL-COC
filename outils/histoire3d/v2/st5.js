// Histoire 5 — « Le garçon en orange »
import * as E from './common.js';
const { V, at, P, build, walk, pose, CAST, makeChar, villagers, ono, bang, badge, confetti, speedLines, shake, lerp, clamp, ease, eo, W, H, box, cyl, sph, M, group, THREE, AL, RIV, RWIN, scene, fx, octx, proj, SKIN } = E;

const noe = CAST.noe(), mom = CAST.mom(), maire = CAST.maire(), fac = CAST.facteur(), leo = CAST.leo(), fille = CAST.fille();
const orange = makeChar('orange', { skin: SKIN, shirt: 0xff8a3d, pants: 0x6b4a2a, hair: 0x8a5a2a, hairStyle: 'tufts', hoodie: 1, freckles: 1, scale: .92 });
const kids = villagers(4).map(c => { c.root.scale.setScalar(.85); return c; });
const PAL = [0x9b8cff, 0x6fe3ff, 0xff9bd6, 0x9dffa0, 0xffe07a, 0xff9f7a];
const friends = PAL.map((col, i) => makeChar('ami' + i, { skin: col, shirt: col, pants: new THREE.Color(col).multiplyScalar(.8).getHex(), hair: new THREE.Color(col).multiplyScalar(.7).getHex(), hairStyle: ['tufts', 'bun', 'short', 'long', 'side', 'tufts'][i], scale: .8 }));
const ghost = (c, a) => c.root.traverse(m => { if (m.isMesh && m !== c.face) { m.material.transparent = a < 1; m.material.opacity = a; m.material.emissive = m.material.emissive || new THREE.Color(); m.material.emissive.set(m.material.color).multiplyScalar(a < 1 ? .35 : 0); m.castShadow = a > .9; } else if (m === c.face) { m.material.opacity = a; } });
friends.forEach(f => ghost(f, .55));
const TX = AL.x, tz = AL.treeZ;
// gâteau 7 bougies
const cake = group(-300, 0, 0); { box(3, .9, 3, 0x8b5a2b, 0, .45, 0, cake, .1); cyl(1.1, 1.1, .7, 0xfff0f5, 0, 1.25, 0, cake, 32); cyl(1.12, 1.12, .12, 0xff6b8b, 0, 1.5, 0, cake, 32); for (let i = 0; i < 7; i++) { const a = i / 7 * 6.283; cyl(.05, .05, .4, [0xff4d6d, 0x4dc9ff, 0xffd84a][i % 3], Math.cos(a) * .7, 1.8, Math.sin(a) * .7, cake, 8); sph(.07, new THREE.MeshStandardMaterial({ color: 0xffd27a, emissive: 0xffa030, emissiveIntensity: 2 }), Math.cos(a) * .7, 2.06, Math.sin(a) * .7, cake, 1); } }
// planche d'écorce qui ferme le tronc
const plank = box(2.6, 3.4, .3, 0x6e4529, TX, 2.1, tz + 2.95, scene, .1);
const ball = E.ball();
const steps = Array.from({ length: 10 }, (_, i) => { const m = new THREE.Mesh(new THREE.CircleGeometry(.16, 12), new THREE.MeshBasicMaterial({ color: 0x6a5a4a, transparent: true, opacity: .7 })); m.rotation.x = -Math.PI / 2; m.scale.set(1, 1.6, 1); m.position.set(TX + (i % 2 ? .3 : -.3), .08, tz + 5 + i * 1.3); scene.add(m); return m; });
const HOLE = E.BIGTREE.children.find(m => m.geometry && m.geometry.type === 'CircleGeometry');
function reset() { HOLE.visible = true; friends.forEach(f => ghost(f, .55)); ghost(orange, 1); plank.visible = true; ball.visible = false; steps.forEach(s => s.visible = false); }
const kidPos = (i) => [-4.5 + i * 3, 0, 4];
const pair = (o = {}) => kids.forEach((k, i) => { const p = kidPos(i); pose(k, { x: p[0], z: p[2], ry: 'cam', e: o.e || 'happy', ...(o.p ? o.p(i) : {}) }); if (!o.noFriend) pose(friends[i], { x: p[0] + 1.1, z: p[2] - .3, ry: 'cam', e: 'happy', jump: o.jump ? 8 + i : 0, jumpH: .3 }); });
const orangeBehind = (x, z, o = {}) => pose(orange, { x, z, ry: 'cam', e: 'neutral', ...o });
const winShot = (who, o = {}) => ({ cam: [RWIN.x - 1.2, 3.0, -13.2], look: [RWIN.x - 1.2, 2.9, -7], f: (u, T, c) => { pose(who, { x: RWIN.x - 1.2, z: -6.2, y: .2, ry: Math.PI, ...o.p }); o.f && o.f(u, T, c); } });

const S = [
  // 0 — chaque enfant a un ami imaginaire
  { l: 0, ...at([0, 2, 4], 12, 0, 3, 0), move: 'in', f: () => pair() },
  { l: 0, k: 6, ...at([kidPos(1)[0] + .5, 2.2, 4], 4, 10, .4, 0), move: 'in', amt: 1.12, f: () => pair({ jump: 1 }) },
  // 1 — le jour de tes 7 ans
  { l: 1, ...at([-300, 1.6, 0], 5, 20, 2, 0), move: 'in', f: (u, T) => { pose(kids[0], { x: -300.4, z: -2.2, ry: 0, e: 'joy' }); pose(friends[0], { x: -298.8, z: -2, ry: -.4, e: 'happy' }); ghost(friends[0], clamp(u * 1.6) * .55); } },
  { l: 1, k: 8, ...at([0, 1.6, 2], 8, -20, 1.4, 0), move: 'none', f: (u) => { walk(kids[0], [-1.6, 0, -2], [-1.6, 0, 6], u, { e: 'happy' }); walk(friends[0], [-.4, 0, -2.4], [-.4, 0, 5.6], u, { e: 'happy' }); } },
  // 2 — Noé, 7 ans
  { l: 2, ...at([0, 2.85, 8], 3, 10, .1, 0), move: 'in', amt: 1.12, f: () => pose(noe, { x: 0, z: 8, ry: 'cam', e: 'happy', talk: 1 }) },
  { l: 2, k: 5, ...at([0, 2.85, 8], 3.6, -15, .2, 0), move: 'out', f: (u, T, c) => { pose(noe, { x: 0, z: 8, ry: 'cam', e: 'content' }); badge('7 ANS', W / 2, H * .22, c.s0 + .05, T); } },
  // 3 — le mien n'est jamais venu ; maman dit…
  { l: 3, ...at([0, 2, 8], 7, 160, 1.5, 0), move: 'none', f: () => pose(noe, { x: 0, z: 8, ry: 'cam', e: 'sad', hx: .2 }) },
  { l: 3, k: 5, ...at([E.ROOM.x + 3.5, 2.9, -2.5], 4, -20, .2, 0), move: 'in', f: () => { pose(mom, { x: E.ROOM.x + 3.5, z: -2.5, y: .2, ry: 'cam', e: 'worried', talk: 1 }); } },
  // 4 — les copains parlent à leurs amis invisibles
  { l: 4, ...at([-1.2, 2.4, 6], 5, 30, .5, 0), move: 'in', f: () => { pose(leo, { x: -1.6, z: 6, ry: 1.2, e: 'laugh', talk: 1 }); pose(friends[1], { x: .2, z: 6.2, ry: -1.3, e: 'happy' }); } },
  // 5 — à la rivière, au parc, sur leur vélo
  { l: 5, ...at([RIV.x, 3.7, 0], 7, -70, .5, 0), move: 'in', f: () => { pose(fille, { x: RIV.x - 1, z: -.6, y: .88, ry: 1.4, e: 'happy', talk: 1 }); pose(friends[2], { x: RIV.x + .6, z: -.4, y: .88, ry: -1.4, e: 'happy' }); } },
  { l: 5, k: 3, ...at([RIV.x - 22, 1.5, 12], 6, 30, 2, 0), move: 'none', f: () => { pose(kids[2], { x: RIV.x - 23, z: 12, ry: .8, e: 'laugh' }); pose(friends[3], { x: RIV.x - 21.4, z: 12.6, ry: -1.4, e: 'laugh', jump: 8 }); } },
  { l: 5, k: 5, ...at([0, 1.6, -10], 9, 20, 1.4, 0), move: 'in', f: (u, T) => { walk(kids[3], [-1.2, 0, -16], [-1.2, 0, -4], u, { run: 1, e: 'laugh' }); walk(friends[4], [.2, 0, -16.6], [.2, 0, -4.6], u, { run: 1, e: 'laugh' }); speedLines(0, H * .4, W, H * .25, T, 5); } },
  // 6 — je joue tout seul devant la mairie
  { l: 6, ...at([0, 2, -58], 11, 10, 2, 0), move: 'in', f: (u, T) => { pose(noe, { x: 0, z: -58, ry: 'cam', e: 'sad', armR: [-.4, .2] }); ball.visible = true; ball.position.set(.8, .32 + Math.abs(Math.sin(T * 4)) * .8, -57.4); } },
  // 7 — le facteur aussi, à voix basse
  { l: 7, ...at([196.3, 2.4, 9.8], 6, 150, .8, 0), move: 'none', f: () => { pose(fac, { x: 195.6, z: 9.6, ry: 1.3, e: 'smile', talk: 1 }); pose(friends[5], { x: 197, z: 10, ry: -1.4, e: 'happy' }); } },
  { l: 7, k: 9, ...at([195.6, 2.85, 9.6], 2.6, 70, .1, 0), move: 'in', amt: 1.12, f: (u, T, c) => { pose(fac, { x: 195.6, z: 9.6, ry: 1.3, e: 'smile', talk: 1, hy: .3, look: .8 }); ono('psst…', W * .72, H * .26, .15, c.s0 + .1, T, 80); } },
  // 8 — un garçon en orange me suivait partout
  { l: 8, ...at([0, 2.85, 6], 2.8, 10, .1, 0), move: 'in', f: () => pose(noe, { x: 0, z: 6, ry: 'cam', e: 'worried', look: -.8 }) },
  { l: 8, k: 6, ...at([0, 2.2, 6], 6, 10, .4, 0), move: 'in', amt: 1.12, f: (u, T, c) => { pose(noe, { x: -.8, z: 6.4, ry: 'cam', e: 'scared', look: .9 }); orangeBehind(1.4, 3.4); bang(noe, c.s0 + .1, T); } },
  { l: 8, k: 9, ...at([0, 1.8, -6], 10, 20, 1, 0), move: 'none', f: (u) => { walk(noe, [-.6, 0, -2], [-.6, 0, -10], u, { e: 'worried' }); walk(orange, [-.4, 0, 1.4], [-.4, 0, -6.6], u, { e: 'neutral' }); } },
  // 9 — personne ne le voyait, même pas maman
  { l: 9, ...at([197.4, 2, 8.8], 7, 200, 1.2, 0), move: 'none', f: (u) => { crowd2(u); orangeBehind(199, 9.5, { e: 'sad' }); } },
  { l: 9, k: 5, ...at([1.6, 2.6, 4], 5, 20, .4, 0), move: 'in', f: () => { pose(mom, { x: .4, z: 4, ry: 'cam', e: 'happy' }); pose(noe, { x: 2.4, z: 4.4, ry: -.4, e: 'worried', armR: [-1.6, .9] }); orangeBehind(1.5, 2.6); } },
  // 10 — il me montrait le vieil arbre
  { l: 10, ...at([TX - .6, 2.85, -10], 2.6, 160, .1, 0), move: 'in', f: () => pose(orange, { x: TX - .6, z: -10, ry: 'cam', e: 'neutral' }) },
  { l: 10, k: 6, ...at([TX, 2.4, -10], 5, 0, .6, -.2), move: 'none', f: () => pose(orange, { x: TX - .6, z: -10, ry: Math.PI, e: 'neutral', armR: [-1.6, 0] }) },
  { l: 10, k: 9, cam: [TX, 4, tz + 36], look: [TX, 8.5, tz], move: 'in', amt: 1.08 },
  // 11 — l'air triste, il attend quelqu'un depuis longtemps
  { l: 11, ...at([TX - .6, 2.75, -10], 2.4, 180, 0, 0), move: 'in', amt: 1.14, f: () => pose(orange, { x: TX - .6, z: -10, ry: 'cam', e: 'sad', hx: .2 }) },
  // 12 — un soir, tous les amis imaginaires disparaissent
  { l: 12, mode: 'dusk', ...at([0, 2, 4], 12, 0, 3, 0), move: 'none', f: (u) => { pair(); friends.forEach(f => ghost(f, .55 * (1 - eo(u * 1.5)))); } },
  { l: 12, k: 6, mode: 'dusk', ...at([kidPos(1)[0] + .5, 2.2, 4], 4, 10, .4, 0), move: 'in', f: (u, T, c) => { pair({ noFriend: 1, p: () => ({ e: 'shock' }) }); bang(kids[1], c.s0 + .1, T); } },
  // 13 — les enfants pleurent, les parents ne comprennent rien
  { l: 13, mode: 'dusk', ...at([kidPos(2)[0], 2.3, 4], 2.6, 0, 0, 0), move: 'in', amt: 1.12, f: () => pair({ noFriend: 1, p: () => ({ e: 'sad', tear: 1 }) }) },
  { l: 13, k: 6, mode: 'dusk', ...at([0, 2.6, 4], 7, 0, .8, 0), move: 'none', f: () => { pair({ noFriend: 1, p: () => ({ e: 'sad', tear: 1 }) }); pose(mom, { x: -1, z: 1.4, ry: 'cam', e: 'worried', hy: .3 }); pose(fac, { x: 2.2, z: 1.2, ry: 'cam', e: 'worried', hy: -.3 }); } },
  // 14 — il m'a pris la main jusqu'au vieil arbre
  { l: 14, mode: 'dusk', ...at([TX, 1.6, -22], 8, 180, 1.4, 0), move: 'in', f: (u) => { walk(orange, [TX - .6, 0, -18], [TX - .6, 0, -28], u, { e: 'determined', armL: [-.5, 0] }); walk(noe, [TX + .6, 0, -18.4], [TX + .6, 0, -28.4], u, { e: 'worried', armR: [-.5, 0] }); } },
  { l: 14, k: 11, mode: 'dusk', cam: [TX, 3.6, tz + 24], look: [TX, 4.6, tz], move: 'in', f: (u) => { walk(orange, [TX - .6, 0, tz + 12], [TX - .6, 0, tz + 6], u, {}); walk(noe, [TX + .6, 0, tz + 12], [TX + .6, 0, tz + 6], u, {}); } },
  // 15 — dans le tronc, tous les amis enfermés
  { l: 15, mode: 'dusk', cam: [TX, 2.3, tz + 2.1], look: [TX, 1.6, tz - 1], fov: 62, move: 'in', amt: 1.12, f: (u) => { plank.visible = false; HOLE.visible = false; friends.forEach((f, i) => { pose(f, { x: TX - 1.1 + (i % 3) * 1.1, z: tz - .4 - Math.floor(i / 3) * .9, ry: 0, e: 'sad' }); ghost(f, .8); }); } },
  // 16 — les traces de pas allaient jusqu'à la mairie
  { l: 16, mode: 'dusk', cam: [TX + .8, 3.4, tz + 25], look: [TX, 1.6, tz + 8], move: 'in', f: () => { steps.forEach(s => s.visible = true); pose(noe, { x: TX + 1, z: tz + 14, ry: 'cam', e: 'surprised', look: -.5, lookY: -.4 }); pose(orange, { x: TX - 1, z: tz + 13.6, ry: 'cam', e: 'sad', armR: [-1.4, -.3] }); } },
  { l: 16, k: 7, mode: 'dusk', ...at([0, 8, -70], 20, 0, -3, 0), move: 'in', amt: 1.12 },
  // 17 — ils frappaient contre l'écorce sans bruit
  { l: 17, mode: 'dusk', cam: [TX, 3.2, tz + 21], look: [TX, 3.8, tz], move: 'none', f: (u, T) => { pose(noe, { x: TX + .9, z: tz + 8, ry: 'cam', e: 'scared', look: -.7 }); pose(orange, { x: TX - .9, z: tz + 8.2, ry: 'cam', e: 'sad' }); plank.visible = true; plank.position.x = TX + Math.sin(T * 40) * .03; } },
  { l: 17, k: 4, mode: 'dusk', ...at([TX + .6, 2.85, tz + 5], 2.6, 8, .1, 0), move: 'in', f: () => { pose(noe, { x: TX + .6, z: tz + 5, ry: 'cam', e: 'determined', look: -.6 }); } },
  // 18 — j'ai ouvert l'arbre, ils sortent en courant
  { l: 18, mode: 'dusk', ...at([TX, 2.2, tz + 4], 6, 8, .6, 0), move: 'none', f: (u, T, c) => { pose(noe, { x: TX + 1.4, z: tz + 4, ry: -2.4, e: 'determined', armR: [-1.6, .2] }); plank.visible = true; plank.position.set(TX + eo(u * 2) * 2.4, 2.1 - eo(u * 2) * 1.9, tz + 2.95 + eo(u * 2)); plank.rotation.x = eo(u * 2) * 1.5; if (u > .4) ono('CRAC !', W * .4, H * .26, -.15, c.s0 + c.dur * .4, T); } },
  { l: 18, k: 3, mode: 'dusk', ...at([TX, 2, tz + 12], 9, 0, 1.4, 0), move: 'out', f: (u, T) => { plank.visible = false; friends.forEach((f, i) => { walk(f, [TX - 1 + (i % 3), 0, tz + 3], [TX - 1 + (i % 3), 0, tz + 16 + Math.floor(i / 3)], u, { run: 1, e: 'joy' }); ghost(f, .7); }); speedLines(0, H * .35, W, H * .3, T); } },
  { l: 18, k: 9, mode: 'dusk', ...at([0, 2, 4], 10, 0, 2, 0), move: 'in', f: (u, T) => { pair({ jump: 1, p: () => ({ e: 'joy', armL: [-1.8, -.3], armR: [-1.8, .3] }) }); } },
  // 19 — les enfants ne pleurent plus, tout le village rit
  { l: 19, mode: 'dusk', ...at([kidPos(2)[0] + .5, 2.2, 4], 3.6, 0, .3, 0), move: 'in', f: () => pair({ p: () => ({ e: 'laugh' }) }) },
  { l: 19, k: 6, mode: 'dusk', ...at([0, 2, 4], 15, 10, 5, 0), move: 'out', f: (u, T, c) => { pair({ jump: 1, p: () => ({ e: 'laugh' }) }); pose(mom, { x: -1, z: 1.4, ry: 'cam', e: 'laugh' }); pose(fac, { x: 2.2, z: 1.2, ry: 'cam', e: 'laugh' }); confetti(T, c.s0 + .1); } },
  // 20 — le garçon en orange sourit et s'efface
  { l: 20, mode: 'dusk', ...at([TX - .6, 2.75, tz + 8], 2.6, 0, 0, 0), move: 'in', f: (u) => { pose(orange, { x: TX - .6, z: tz + 8, ry: 'cam', e: 'smile' }); } },
  { l: 20, k: 7, mode: 'dusk', ...at([TX, 2.2, tz + 8], 5, 10, .4, 0), move: 'none', f: (u) => { pose(orange, { x: TX - .6, z: tz + 8, ry: 'cam', e: 'content' }); ghost(orange, 1 - eo(u) * .6); pose(noe, { x: TX + 1, z: tz + 8.6, ry: -1.2, e: 'surprised' }); } },
  // 21 — mais toi, tu es l'ami de qui ?
  { l: 21, mode: 'dusk', ...at([TX + 1, 2.85, tz + 8.6], 2.6, -10, .1, 0), move: 'in', amt: 1.12, f: () => pose(noe, { x: TX + 1, z: tz + 8.6, ry: 'cam', e: 'worried', talk: 1 }) },
  // 22 — il montre la mairie : le vieux maire pleurait à sa fenêtre
  { l: 22, mode: 'dusk', ...at([TX - .6, 2.4, tz + 8], 4, -8, .4, 0), move: 'none', f: () => { pose(orange, { x: TX - .6, z: tz + 8, ry: .4, e: 'sad', armR: [-1.6, -.4] }); ghost(orange, .45); } },
  { l: 22, k: 5, mode: 'dusk', ...winShot(maire, { p: { e: 'sad', tear: 1, hx: .2 } }), move: 'in', amt: 1.12 },
  // 23 — son ami à lui depuis 70 ans
  { l: 23, mode: 'dusk', cam: [RWIN.x - 1.2, 3.1, -11.2], look: [RWIN.x - 1.2, 3.05, -6.2], move: 'in', amt: 1.14, f: () => pose(maire, { x: RWIN.x - 1.2, z: -6.2, y: .2, ry: Math.PI, e: 'sad', tear: 1 }) },
  { l: 23, k: 5, mode: 'dusk', cam: [RWIN.x - 1.2, 2.6, -14], look: [RWIN.x - 1.2, 2.6, -7], move: 'out', f: (u, T, c) => { pose(maire, { x: RWIN.x - 1.2, z: -6.2, y: .2, ry: Math.PI, e: 'sad', tear: 1 }); badge('70 ANS', W / 2, H * .2, c.s0 + .05, T); } },
  // 24 — ce soir le maire m'a fait coucou avec un garçon en orange
  { l: 24, mode: 'night', cam: [RWIN.x - .8, 2.6, -14.8], look: [RWIN.x - .8, 2.6, -7], move: 'in', f: (u, T) => { pose(maire, { x: RWIN.x - 1.8, z: -6.2, y: .2, ry: Math.PI, e: 'happy', armR: [0, 2.6 + Math.sin(T * 8) * .3] }); pose(orange, { x: RWIN.x + .2, z: -6.1, y: .2, ry: Math.PI, e: 'smile' }); } },
  { l: 24, k: 9, mode: 'night', cam: [RWIN.x + .2, 2.85, -10.3], look: [RWIN.x + .2, 2.85, -6.1], move: 'in', amt: 1.2, f: (u, T) => { pose(orange, { x: RWIN.x + .2, z: -6.1, y: .2, ry: Math.PI, e: 'smile', armL: [0, -2.6 - Math.sin(T * 8) * .3] }); } },
];
const crowd2 = (u) => { pose(mom, { x: 198, z: 9, ry: 'cam', e: 'happy' }); pose(noe, { x: 196.8, z: 8.6, ry: 'cam', e: 'worried', look: .8 }); };
build(S, reset);
