// Histoire 6 — « Le compteur de Lina » (style cinéma, référence 2)
import * as E from './engine3.js';
import { CAVE, IN, BED, PROP, MAIRIE, CAFE, propSet, WINLIT } from './sets3.js';
const { THREE, V, pose, makeChar, walk, title, flash, sparks, shake, SPEC, WORDS, install, lerp, clamp, ease, label, M, T: TX, rep, scene } = E;

// ---- index des mots ----
const OFF = []; { let n = 0; SPEC.shots.forEach(s => { OFF.push(n); n += s.words.length; }); }
const wi = (l, k = 0) => OFF[l] + k, wt = (l, k = 0) => WORDS[wi(l, k)].t;
const cv = (t, d, yaw = 0, dy = 0) => { if (d < 6) d *= 1.55; const a = yaw * Math.PI / 180; return { cam: [t[0] + d * Math.sin(a), t[1] + dy, t[2] + d * Math.cos(a)], look: t }; };
const CY = '#43f3e4', RD = '#ff3b3b', AM = '#ffc14a';
const R90 = Math.PI / 2;

// ---- distribution ----
const lina = makeChar('lina', { shirt: 0xf2b32a, kind: 'jacket', pants: 0x2f4f8f, hair: 0x3a2416, hairStyle: 'pony', lash: 1, scale: .78, shoes: 0xf2f2f2 });
const pere = makeChar('pere', { shirt: 0x3b5d8a, kind: 'apron', pants: 0x2b2b30, hair: 0x2a1a12, hairStyle: 'short', mus: 1 });
const perePj = makeChar('perepj', { shirt: 0x4f7fc4, kind: 'pyjama', pants: 0x4f7fc4, hair: 0x2a1a12, hairStyle: 'short', mus: 1 });
const vieux = makeChar('vieux', { shirt: 0x6b4a32, kind: 'jacket', pants: 0x3a3228, hair: 0xdedede, hairStyle: 'bald', glasses: 1, scale: .95 });
const maire = makeChar('maire', { shirt: 0x1c1c22, kind: 'suit', pants: 0x1c1c22, hat: 'top', mus: 1, glasses: 1, shoes: 0x111111 });
const maire2 = makeChar('maire2', { shirt: 0x1c1c22, kind: 'apron', pants: 0x1c1c22, hat: 'top', mus: 1, glasses: 1, sleeve: 0xf3efe5 });
const c1 = makeChar('ctrl1', { shirt: 0x1d2433, kind: 'police', pants: 0x1d2433, hat: 'cap' });
const c2 = makeChar('ctrl2', { shirt: 0x1d2433, kind: 'police', pants: 0x1d2433, hat: 'cap', skin: 0x8d5a3b });
const vil = [
  makeChar('v0', { shirt: 0x3a7a4a, kind: 'sweater', pants: 0x2a3550, hair: 0x8a4a1c, hairStyle: 'short' }),
  makeChar('v1', { shirt: 0xc8324a, kind: 'jacket', pants: 0x2a2a2a, hair: 0x1b1410, hairStyle: 'bun', lash: 1 }),
  makeChar('v2', { shirt: 0x7a3a8a, kind: 'sweater', pants: 0x3a3a50, hair: 0xd9b25a, hairStyle: 'pony', lash: 1, skin: 0xc58c62 }),
  makeChar('v3', { shirt: 0x8a6a3a, kind: 'jacket', pants: 0x2a3550, hair: 0x1b1410, hairStyle: 'short', skin: 0x8d5a3b }),
];

// ---- accessoires propres à l'histoire ----
const KEY = new THREE.PointLight(0xffd7a0, 0, 45, 1.3); scene.add(KEY);
const key = (p, k = 60, c = 0xffd7a0) => { KEY.position.set(...p); KEY.intensity = k * .3; KEY.color.set(c); };
const ferme = label('FERMÉ', 3.4, 1.2, { bg: '#c4161c', color: '#ffffff', fs: 150 }, CAFE); ferme.position.set(5.2, 4.2, .6);
PROP.surf.pave = new THREE.MeshStandardMaterial({ map: rep(TX.pave, 6, 6), roughness: .9 });
const jarM = CAVE.jars.material;
{ const J = CAVE.jars, n = J.count, lid = new THREE.InstancedMesh(new THREE.CylinderGeometry(.47, .47, .22, 12), M(0x3a2a14, { metalness: .8, roughness: .35 }), n), rim = new THREE.InstancedMesh(new THREE.CylinderGeometry(.44, .44, .12, 12), M(0xc9a24a, { metalness: .9, roughness: .3 }), n), m4 = new THREE.Matrix4(), m5 = new THREE.Matrix4(), p = new THREE.Vector3();
  for (let i = 0; i < n; i++) { J.getMatrixAt(i, m4); p.setFromMatrixPosition(m4); lid.setMatrixAt(i, m5.makeTranslation(p.x, p.y + .72, p.z)); rim.setMatrixAt(i, m5.makeTranslation(p.x, p.y - .66, p.z)); }
  CAVE.add(lid, rim); }
CAVE.machine.traverse(m => { if (m.material && m.material.emissiveIntensity > .5 && m !== CAVE.bigjar) { m.material = m.material.clone(); m.material.emissiveIntensity *= .25; } });
const clearFog = () => { scene.fog.near = 250; scene.fog.far = 1100; };
const night = () => { WINLIT.emissiveIntensity = 1.6; };

function reset(T) {
  KEY.intensity = 0; WINLIT.emissiveIntensity = 0; ferme.visible = T > wt(14, 11) && T < wt(27, 0);
  jarM.color.set(T > wt(25, 5) ? 0x5a4a30 : 0xb8a890); CAVE.glow.intensity = 7; CAVE.lever.rotation.x = -.5;
  CAVE.bigjar.material.emissiveIntensity = T > wt(25, 5) ? .15 : 2.2;
  [...vil, lina, pere, perePj, vieux, maire, maire2, c1, c2].forEach(c => { c.root.rotation.set(0, 0, 0); c.root.scale.setScalar(c.o.scale || 1); });
}

const SH = [];
const add = (l, k, o) => { if (o.st) o.steps = o.st.map(s => s - k); SH.push({ at: wi(l, k), ...o }); };
// gros plan poignet (accessoire géant), angle hollandais + jump-cuts
const prop = (l, k, txt, col, o = {}) => add(l, k, {
  set: ['prop'], mode: o.mode || 'day', cam: [900 + (o.d || 13), o.h || 15, 1.6 + (o.dz || 0)], look: [900, 4.73, 1.6], fov: 34, dutch: (o.dutch ?? -22) * 2.4,
  move: o.move || 'in', amt: 1.07, bloom: .5, ap: .003, st: o.st, sat: 1.25,
  f: (u, T, c) => { const r = typeof txt === 'function' ? txt(T) : [txt, col]; propSet(r[0], r[1], o.surf || 'checker', o.sleeve ?? 0x2b4f8f); if (o.flashAt) flash(T, o.flashAt); if (o.boom && T > o.boom) { shake(.12 * clamp(1 - (T - o.boom) / .6), T); sparks(V(900, 4.84, 1.6), T, o.boom, 60, '255,90,70'); flash(T, o.boom, .25); } o.f && o.f(u, T, c); },
});
const head = (c, x, z, y = 0) => [x, 4.66 * (c.o.scale || 1) + y, z];

// ===== 0. Dans cette ville, personne ne peut mentir en cachette.
add(0, 0, { set: ['town'], mode: 'day', cam: [70, 58, 95], look: [0, 2, -10], fov: 40, move: 'in', amt: 1.14, f: clearFog });
add(0, 3, { set: ['town'], mode: 'day', cam: [2, 4.2, 98], look: [0, 3.6, 55], move: 'in', amt: 1.1, f: (u) => {
  vil.forEach((c, i) => walk(c, [-3.5 + i * 2.4, 0, 66 + (i % 2) * 5], [-3.5 + i * 2.4, 0, 72 + (i % 2) * 5], u, { ctr: [['247', '18', '3', '512'][i], i === 0 || i === 3 ? RD : CY] })); } });
prop(0, 6, '247', RD, { st: [8], surf: 'grass', sleeve: 0x3a7a4a, dutch: 24 });
// ===== 1. Chacun porte au poignet un compteur lumineux.
add(1, 0, { set: ['town'], mode: 'day', ...cv([0, 3, 6], 13, 0, 1), move: 'out', amt: 1.1, f: () => {
  vil.slice(0, 3).forEach((c, i) => pose(c, { x: -2.6 + i * 2.6, z: 6 - (i % 2), ry: 'cam', e: 'neutral', armL: i === 1 ? [-1.5, .1] : undefined, ctr: [['18', '3', '247'][i], i === 2 ? RD : CY] })); } });
prop(1, 4, '18', CY, { st: [6], surf: 'checker', sleeve: 0x3a7a4a, dutch: -20 });
// ===== 2. À chaque mensonge, il monte d'un point.
add(2, 0, { set: ['town'], mode: 'day', ...cv([-17, 3.8, 0], 11, 60, 1), move: 'in', amt: 1.08, f: () => {
  pose(vil[0], { x: -17, z: -2.6, ry: 0, e: 'smug', talk: 1, ctr: ['18', CY] }); pose(vil[1], { x: -17, z: 2.6, ry: Math.PI, e: 'smile', ctr: ['3', CY] }); } });
prop(2, 3, T => T < wt(2, 5) ? ['18', CY] : ['19', CY], null, { st: [5], surf: 'checker', sleeve: 0x3a7a4a, dutch: 22, flashAt: wt(2, 5) });
// ===== 3. Un petit mensonge, un point. Une promesse non tenue, cent.
add(3, 0, { set: ['town'], mode: 'day', ...cv(head(vil[0], -17, -2.6), 5, 75, 0), move: 'in', f: () => pose(vil[0], { x: -17, z: -2.6, ry: 'cam', e: 'smug', talk: 1, ctr: ['19', CY] }) });
prop(3, 3, '20', CY, { surf: 'checker', sleeve: 0x3a7a4a, dutch: -18 });
add(3, 5, { set: ['town'], mode: 'day', ...cv([4.5, 3.5, 62], 10, 15, 1), move: 'in', amt: 1.1, f: () => {
  pose(vil[2], { x: 3, z: 62, ry: R90, e: 'smile', armR: [-1.3, 0], ctr: ['220', RD] }); pose(vil[3], { x: 6, z: 62, ry: -R90, e: 'happy', armR: [-1.3, 0], ctr: ['512', RD] }); } });
prop(3, 9, '120', RD, { surf: 'grass', sleeve: 0x7a3a8a, dutch: 25, flashAt: wt(3, 9) });
// ===== 4. Et à mille, tu perds tout. Ta maison, ton travail, ton nom.
prop(4, 0, '1000', RD, { st: [2], surf: 'sheet', sleeve: 0x8a6a3a, dutch: -26, mode: 'dusk' });
add(4, 3, { set: ['town'], mode: 'dusk', ...cv(head(vil[3], 5, 62), 5, -15, 0), st: [5], f: () => pose(vil[3], { x: 5, z: 62, ry: 'cam', e: 'shock', tremble: 1, ctr: ['1000', RD] }) });
add(4, 6, { set: ['town'], mode: 'dusk', cam: [1, 5, 122], look: [-12, 6, 98], move: 'in', amt: 1.1, st: [8, 10], f: (u) => walk(vil[3], [-3, 0, 104], [-3, 0, 112], u, { e: 'sad', ctr: ['1000', RD] }) });
// ===== 5. Moi, c'est Lina. Mon compteur affiche zéro.
add(5, 0, { set: ['town'], mode: 'day', ...cv(head(lina, -13, 1, -.8), 8, 90, .4), move: 'in', amt: 1.06, st: [2], f: () => pose(lina, { x: -13, z: 1, ry: 'cam', e: 'happy', armR: [-2.7, .25], ctr: ['0', CY] }) });
prop(5, 3, '0', CY, { st: [6], surf: 'wood', sleeve: 0xf2b32a, dutch: 20 });
// ===== 6. Mon père tient le café de la place. Lui, il est à douze.
add(6, 0, { set: ['town'], mode: 'day', cam: [-3, 5, 7], look: [-22, 5.5, -1], move: 'in', amt: 1.1, f: () => pose(pere, { x: -19.8, z: -5.2, ry: R90, e: 'smile', ctr: ['12', CY] }) });
add(6, 8, { set: ['cafe'], mode: 'interior', ...cv(head(pere, 299, -6.3, -.2), 9.5, 0, 1.2), st: [12], f: () => pose(pere, { x: 299, z: -6.3, ry: 0, e: 'smile', ctr: ['12', CY] }) });
// ===== 7. Douze fois où il a dit à un client : « C'est offert, ça me fait plaisir. »
prop(7, 0, '12', CY, { st: [1], surf: 'counter', sleeve: 0xf3efe5, dutch: -22, mode: 'dusk' });
add(7, 3, { set: ['cafe'], mode: 'interior', cam: [306, 6.5, 10], look: [300, 4, -3], move: 'in', amt: 1.1, f: () => {
  pose(pere, { x: 299, z: -6.3, ry: 0, e: 'happy', talk: 1, armR: [-1.4, 0], ctr: ['12', CY] }); pose(vil[1], { x: 300.5, z: -1.4, ry: Math.PI, e: 'smile', ctr: ['3', CY] }); } });
add(7, 10, { set: ['cafe'], mode: 'interior', ...cv(head(pere, 299, -6.3), 4.8, -12, 0), st: [15], f: () => pose(pere, { x: 299, z: -6.3, ry: 'cam', e: 'happy', talk: 1, ctr: ['12', CY] }) });
// ===== 8. Le seul autre zéro de la ville, c'est le maire. Monsieur Delorme.
add(8, 0, { set: ['town'], mode: 'day', cam: [16, 3, 8], look: [0, 9, -27], fov: 40, move: 'in', amt: 1.1, f: () => pose(maire, { x: 0, y: 1.2, z: -20.5, ry: 0, e: 'smug', ctr: ['0', CY] }) });
prop(8, 3, '0', CY, { surf: 'checker', sleeve: 0x1c1c22, dutch: 22, st: [6] });
add(8, 7, { set: ['town'], mode: 'day', ...cv(head(maire, 0, -20.5, 1.2 - .6), 7, 15, -2.4), st: [10], f: () => pose(maire, { x: 0, y: 1.2, z: -20.5, ry: 'cam', e: 'smug', ctr: ['0', CY] }) });
// ===== 9. Un soir, un vieux monsieur est entré au café, avec 999 sur le bras.
add(9, 0, { set: ['town'], mode: 'night', cam: [-4, 4, 11], look: [-18, 4, -3], move: 'in', amt: 1.08, f: (u, T, c) => { night(); key([-10, 9, 2], 70); title('UN SOIR', c.s0, T); walk(vieux, [-6, 0, -5.2], [-17, 0, -5.2], u, { e: 'worried', ctr: ['999', RD] }); } });
add(9, 5, { set: ['cafe'], mode: 'interior', cam: [297, 5.5, -4], look: [304, 3.6, 7], move: 'in', amt: 1.08, f: (u) => walk(vieux, [304, 0, 11], [304, 0, 6], u, { e: 'worried', ctr: ['999', RD] }) });
prop(9, 10, '999', RD, { st: [12, 15], surf: 'wood', sleeve: 0x6b4a32, dutch: -25, mode: 'dusk' });
// ===== 10. Un mensonge de plus, et il perdait tout.
add(10, 0, { set: ['cafe'], mode: 'interior', ...cv(head(vieux, 292, 3.5), 4.8, 80, 0), st: [3], f: () => pose(vieux, { x: 292, z: 3.5, ry: 'cam', e: 'worried', tremble: 1, ctr: ['999', RD] }) });
prop(10, 4, '999', RD, { surf: 'wood', sleeve: 0x6b4a32, dutch: 24, mode: 'dusk', st: [6] });
// ===== 11. Il m'a pris la main et m'a dit : « Ce n'est pas moi qui ai menti. »
const table = () => { pose(vieux, { x: 292, z: 3.5, ry: R90, e: 'worried', armR: [-1.45, 0], ctr: ['999', RD] }); pose(lina, { x: 295.6, z: 3.2, ry: -R90, e: 'worried', armL: [-1.2, 0], ctr: ['0', CY] }); };
add(11, 0, { set: ['cafe'], mode: 'interior', ...cv([294, 3.4, 3.3], 9, 0, 1), move: 'in', amt: 1.1, f: table });
add(11, 8, { set: ['cafe'], mode: 'interior', ...cv(head(vieux, 292, 3.5), 4.2, 70, 0), st: [12, 15], f: () => pose(vieux, { x: 292, z: 3.5, ry: 'cam', e: 'sad', talk: 1, ctr: ['999', RD] }) });
// ===== 12. Et mon compteur est passé à un. Pourtant, je n'avais rien dit.
prop(12, 0, T => T < wt(12, 6) ? ['0', CY] : ['1', RD], null, { surf: 'wood', sleeve: 0xf2b32a, dutch: -22, st: [6], mode: 'dusk', flashAt: wt(12, 6) });
add(12, 7, { set: ['cafe'], mode: 'interior', ...cv(head(lina, 295.6, 3.2), 4, 5, 0), st: [10], f: () => pose(lina, { x: 295.6, z: 3.2, ry: 'cam', e: 'shock', ctr: ['1', RD] }) });
// ===== 13. Le lendemain matin, les contrôleurs étaient devant notre porte.
add(13, 0, { set: ['town'], mode: 'day', cam: [-5, 3.6, 15], look: [-18, 4.2, -2], move: 'in', amt: 1.08, f: (u, T, c) => { title('LE LENDEMAIN', c.s0, T); walk(c1, [-4, 0, -4.5], [-14, 0, -5], u, { e: 'angry', ctr: ['0', CY] }); walk(c2, [-3, 0, -8], [-13, 0, -8], u, { e: 'angry', ctr: ['0', CY] }); } });
const ctrls = (e = 'angry') => { pose(c1, { x: -16.5, z: -4.6, ry: 'cam', e, ctr: ['0', CY] }); pose(c2, { x: -16.8, z: -8, ry: 'cam', e, ctr: ['0', CY] }); };
add(13, 3, { set: ['town'], mode: 'day', ...cv([-16.6, 4.2, -6.3], 8, 90, -1.6), st: [6], f: () => ctrls() });
// ===== 14. Neuf cents mensonges cette nuit, ils ont dit à mon père. On ferme le café.
prop(14, 0, '912', RD, { st: [2], surf: 'counter', sleeve: 0xf3efe5, dutch: 26, mode: 'day', flashAt: wt(14, 0) });
add(14, 5, { set: ['town'], mode: 'day', ...cv(head(c1, -16.5, -4.6), 4.6, 100, -.2), st: [9], f: () => { ctrls(); pose(c1, { x: -16.5, z: -4.6, ry: 'cam', e: 'angry', talk: 1, armR: [-1.6, .2], ctr: ['0', CY] }); } });
add(14, 11, { set: ['town'], mode: 'day', ...cv([-20.5, 4.6, -4.6], 12, 95, 1), move: 'out', amt: 1.12, f: () => { pose(pere, { x: -19.6, z: -2.6, ry: 'cam', e: 'shock', ctr: ['912', RD] }); pose(c1, { x: -15, z: -6.5, ry: -R90, e: 'angry' }); } });
// ===== 15. Mon père n'était même pas sorti de son lit.
const lie = (o = {}) => { pose(perePj, { x: 397.5, z: .8, y: 2.6, still: 1, e: 'sleep', ctr: null, ...o }); perePj.root.rotation.x = -R90; };
add(15, 0, { set: ['bed'], mode: 'interior', cam: [403, 8, 4.5], look: [397.5, 2.8, -2.5], move: 'in', amt: 1.1, st: [7], f: () => lie() });
// ===== 16. Alors cette nuit-là, j'ai suivi le maire.
add(16, 0, { set: ['town'], mode: 'night', cam: [10, 4, 97], look: [2, 4, 72], move: 'in', amt: 1.08, f: (u, T, c) => { night(); key([4, 10, 84], 80); title('CETTE NUIT-LÀ', c.s0, T); walk(maire, [0, 0, 74], [0, 0, 66], u, { ctr: ['0', CY] }); pose(lina, { x: 7.8, z: 83, ry: -2.6, e: 'determined', ctr: ['1', RD] }); } });
add(16, 3, { set: ['town'], mode: 'night', ...cv(head(lina, 7.6, 82.5), 4.4, -30, 0), st: [5], f: () => { night(); key([4, 7, 86], 60); pose(lina, { x: 7.6, z: 82.5, ry: 'cam', ryo: -.4, look: -.5, e: 'determined', ctr: ['1', RD] }); } });
// ===== 17. Sous la mairie, il y avait une cave sans fin.
add(17, 0, { set: ['town'], mode: 'night', cam: [9, 3, -4], look: [0, 7, -26], move: 'in', amt: 1.1, f: (u) => { night(); key([4, 8, -16], 90); walk(maire, [0, 0, -14], [0, 0, -19.5], u, { y: 1.2, ctr: ['0', CY] }); } });
add(17, 6, { set: ['cave'], mode: 'cave', cam: [600, 7.5, 20], look: [600, 5, -40], move: 'in', amt: 1.12, st: [8], f: (u) => walk(lina, [600, 0, 6], [600, 0, 1], u, { ctr: ['1', RD] }) });
// ===== 18. Des millions de bocaux lumineux. Dans chacun, un mensonge.
add(18, 0, { set: ['cave'], mode: 'cave', cam: [600, 6, 0], look: [600, 6, -80], move: 'in', amt: 1.1, st: [1], bloom: 1.1 });
add(18, 3, { set: ['cave'], mode: 'cave', cam: [600.3, 6.5, -15], look: [606.4, 7.5, -27], dutch: 15, focus: 13, ap: .004, move: 'in' });
add(18, 5, { set: ['cave'], mode: 'cave', cam: [601.8, 8.2, -26], look: [606.4, 8.6, -32.5], dutch: -12, focus: 8, ap: .005, st: [8], move: 'in' });
// ===== 19. Et au fond, une machine qui les renvoyait, un par un, sur le bras des gens endormis.
add(19, 0, { set: ['cave'], mode: 'cave', cam: [600, 5, -30], look: [600, 5, -60], move: 'in', amt: 1.1, st: [4] });
add(19, 8, { set: ['cave'], mode: 'cave', cam: [603.5, 7.2, -50], look: [600, 6.4, -58], dutch: -18, bloom: .15, move: 'in', f: (u, T) => { CAVE.glow.intensity = 18 + Math.sin(T * 14) * 8; } });
add(19, 13, { set: ['bed'], mode: 'interior', cam: [401.5, 6.4, 2], look: [397.5, 3, -3], move: 'in', amt: 1.08, st: [16], f: (u, T) => { lie(); sparks(V(397.5, 3.4, -3.4), T, wt(19, 13) + .1, 30, '67,243,228'); } });
// ===== 20. Tous les mensonges du maire. Quarante ans de promesses.
add(20, 0, { set: ['cave'], mode: 'cave', cam: [603, 4, -40], look: [600.5, 4.5, -54], move: 'in', amt: 1.08, f: () => { key([603, 8, -46], 30, 0xffb060); mayorCave({ e: 'smug', ry: 0 }); } });
const mayorCave = (o = {}) => pose(maire, { x: 601, z: -53, ry: 'cam', e: 'evil', ctr: ['0', CY], ...o });
add(20, 5, { set: ['cave'], mode: 'cave', ...cv(head(maire, 601, -53), 4.6, 20, 0), st: [7], f: () => { key([603, 7, -49], 30, 0xffb060); mayorCave({ e: 'smug' }); } });
// ===== 21. Il m'a attrapée devant la machine. Une petite fille ne peut rien contre moi.
const grab = () => { pose(maire, { x: 601, z: -53, ry: -R90, e: 'evil', armR: [-1.5, 0], ctr: ['0', CY] }); pose(lina, { x: 597.8, z: -53, ry: R90, e: 'scared', tremble: 1, ctr: ['1', RD] }); };
add(21, 0, { set: ['cave'], mode: 'cave', ...cv([599.4, 3.4, -53], 9, 0, 1), move: 'in', amt: 1.1, f: () => { key([599, 8, -47], 40, 0xffb060); grab(); } });
add(21, 6, { set: ['cave'], mode: 'cave', ...cv(head(maire, 601, -53), 4, -20, -1.2), st: [9, 13], f: () => { key([601, 7, -49], 30, 0xffb060); mayorCave({ talk: 1 }); } });
// ===== 22. Il avait raison. Alors, j'ai menti.
const linaCave = (e, o = {}) => pose(lina, { x: 597.8, z: -53, ry: 'cam', e, ctr: ['1', RD], ...o });
add(22, 0, { set: ['cave'], mode: 'cave', ...cv(head(lina, 597.8, -53), 4, 60, 0), f: () => { key([600, 6, -49], 30, 0xffb060); linaCave('sad'); } });
add(22, 3, { set: ['cave'], mode: 'cave', ...cv(head(lina, 597.8, -53), 3.4, 40, .2), move: 'in', f: () => { key([600, 6, -49], 30, 0xffb060); linaCave('determined'); } });
prop(22, 5, T => T < wt(22, 5) + .25 ? ['1', RD] : ['2', RD], null, { surf: 'checker', sleeve: 0xf2b32a, dutch: -24, mode: 'cave', flashAt: wt(22, 5) + .25 });
// ===== 23. J'ai crié : « Mon père arrive avec les contrôleurs ! »
add(23, 0, { set: ['cave'], mode: 'cave', ...cv([597.8, 3, -53], 7, 40, .5), st: [5], f: () => { key([600, 6, -48], 40, 0xffb060); linaCave('angry', { talk: 1, armR: [-2.6, .3], jump: 9, jumpH: .15, ctr: ['2', RD] }); } });
add(23, 6, { set: ['cave'], mode: 'cave', ...cv(head(maire, 601, -53), 4.4, 10, 0), st: [8], f: (u) => { key([603, 7, -49], 30, 0xffb060); mayorCave({ e: 'shock', look: lerp(0, .8, ease(u * 2)) }); } });
// ===== 24. Il s'est retourné. Et j'ai tiré le levier à l'envers.
add(24, 0, { set: ['cave'], mode: 'cave', cam: [604.5, 5.5, -45], look: [600.5, 4, -54], move: 'in', amt: 1.08, f: () => { key([604, 8, -46], 40, 0xffb060); pose(maire, { x: 601, z: -52, ry: 0, e: 'shock', ctr: ['0', CY] }); pose(lina, { x: 603.2, z: -55.6, ry: R90, e: 'determined', armR: [-2.2, 0], ctr: ['2', RD] }); } });
add(24, 3, { set: ['cave'], mode: 'cave', cam: [605, 6.5, -52.5], look: [604.2, 5, -57.6], dutch: 18, st: [7, 9], f: (u, T) => { CAVE.lever.rotation.x = lerp(-.5, .95, ease(clamp((T - wt(24, 5)) / .5))); flash(T, wt(24, 9), .2); sparks(V(604.2, 5.6, -57.4), T, wt(24, 9), 40, '67,243,228'); } });
// ===== 25. Tous les bocaux se sont vidés d'un coup, et sont repartis vers leur vrai propriétaire.
add(25, 0, { set: ['cave'], mode: 'cave', cam: [600, 6, -44], look: [600, 7, 0], move: 'in', amt: 1.1, f: (u, T, c) => { flash(T, c.s0, .3); shake(.08, T); jarM.color.setScalar(.6 + Math.sin(T * 30) * .3); } });
add(25, 5, { set: ['cave'], mode: 'cave', cam: [600.3, 6.5, -15], look: [606.4, 7.5, -27], dutch: -15, focus: 13, ap: .004, st: [7], f: (u, T, c) => { flash(T, c.s0, .2); key([602, 8, -18], 25, 0xffb060); } });
add(25, 8, { set: ['town'], mode: 'night', cam: [65, 52, 85], look: [0, 0, 0], move: 'out', amt: 1.12, f: (u, T, c) => { night(); clearFog(); [[30, 20], [-40, 50], [60, -30], [-20, -80], [90, 60], [-80, -10], [10, 120]].forEach(([x, z], i) => sparks(V(x, 6, z), T, c.s0 + i * .25, 24, '67,243,228')); } });
// ===== 26. Sur la place, le compteur du maire a explosé. Un million.
add(26, 0, { set: ['town'], mode: 'night', cam: [0, 9, 17], look: [0, 3.4, 0], move: 'in', amt: 1.1, f: () => { night(); key([0, 11, 8], 110); pose(maire, { x: 0, z: 0, ry: 0, e: 'scared', ctr: ['0', CY] });
  [...vil, c1, c2].forEach((c, i) => { const a = -1.2 + i * .45 + Math.PI; pose(c, { x: Math.sin(a) * 7, z: Math.cos(a) * 7 + 3, ry: Math.atan2(-Math.sin(a), -Math.cos(a)), e: 'shock', ctr: ['3', CY] }); }); } });
prop(26, 4, T => T < wt(26, 8) ? ['0', CY] : ['1000000', RD], null, { st: [8, 9], surf: 'pave', sleeve: 0x1c1c22, dutch: -26, mode: 'night', boom: wt(26, 8) });
add(26, 10, { set: ['town'], mode: 'night', ...cv(head(maire, 0, 0), 4.4, 0, 0), f: (u, T) => { night(); key([0, 7, 5], 70, 0xff6a5a); shake(.05, T); pose(maire, { x: 0, z: 0, ry: 'cam', e: 'shock', tremble: 1, ctr: ['1000000', RD] }); } });
// ===== 27. Aujourd'hui, il lave les tasses au café de mon père.
const today = (me = 'sad', pe = 'smile') => { pose(maire2, { x: 300.2, z: -6.3, ry: 0, e: me, armL: [-1.1, 0], armR: [-1.1, 0], ctr: ['1000000', RD] }); pose(pere, { x: 297.5, z: -1.4, ry: 'cam', e: pe, ctr: ['912', RD] }); };
add(27, 0, { set: ['cafe'], mode: 'interior', cam: [305, 6.5, 9], look: [300, 4.5, -4], move: 'in', amt: 1.1, f: (u, T, c) => { title("AUJOURD'HUI", c.s0, T); today(); } });
add(27, 4, { set: ['cafe'], mode: 'interior', ...cv(head(maire2, 300.2, -6.3), 4.6, -10, 0), st: [6], f: () => today('sad') });
add(27, 7, { set: ['cafe'], mode: 'interior', ...cv(head(pere, 297.5, -1.4), 4.6, 25, 0), f: () => today('sad', 'happy') });
// ===== 28. Et moi ? Mon compteur affiche toujours un.
add(28, 0, { set: ['cafe'], mode: 'interior', ...cv(head(lina, 295.6, 3.2), 4, 15, 0), move: 'in', f: () => pose(lina, { x: 295.6, z: 3.2, ry: 'cam', e: 'smile', ctr: ['1', RD] }) });
prop(28, 2, '1', RD, { surf: 'wood', sleeve: 0xf2b32a, dutch: 20, mode: 'dusk', st: [5] });
// ===== 29. Le seul mensonge que je ne regretterai jamais.
add(29, 0, { set: ['town'], mode: 'dusk', ...cv(head(lina, -13, 1, -.8), 8, 90, .4), move: 'in', amt: 1.14, st: [6], f: () => { pose(lina, { x: -13, z: 1, ry: 'cam', e: 'joy', ctr: ['1', RD] }); pose(pere, { x: -18, z: -3, ry: 'cam', e: 'smile', ctr: ['912', RD] }); } });

install(SH, reset);
