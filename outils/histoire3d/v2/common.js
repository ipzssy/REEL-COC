// Distribution, cadrage et constructeur de plans communs aux 5 histoires
import * as E from './engine2.js';
const { V, makeChar, chars, SPEC, install, HERO, SUB, AV, ROOM, RWIN, RIV, AL, lerp, clamp, ease, eo } = E;
export * from './engine2.js';

export const SKIN = 0xf8d2b4;
export const CAST = {
  noe: () => makeChar('noe', { skin: SKIN, shirt: 0x8fe3c8, pants: 0x2c3e66, hair: 0x4a2a1a, hairStyle: 'tufts', hoodie: 1, freckles: 1 }),
  mom: () => makeChar('mom', { skin: SKIN, shirt: 0x9ccff0, pants: 0x3b4a6b, hair: 0x6b3b22, hairStyle: 'long', vneck: 1 }),
  maire: () => makeChar('maire', { skin: 0xf2c7a5, shirt: 0x2b2d3a, pants: 0x2b2d3a, hair: 0x9a9a9a, hairStyle: 'old', tophat: 1, mustache: 0x8a8a8a, jacket: 0x1d1f29 }),
  facteur: () => makeChar('facteur', { skin: 0xe8b894, shirt: 0x2f62b8, pants: 0x223a6e, hair: 0x2a1a10, hairStyle: 'short', cap: 0xf2c230, uniform: 1 }),
  voisin: () => makeChar('voisin', { skin: SKIN, shirt: 0xe3ecff, stripes: 0x5b7bd6, pants: 0xe3ecff, hair: 0xb0b0b0, hairStyle: 'old', glasses: 1 }),
  leo: () => makeChar('leo', { skin: 0x8d5a3b, shirt: 0x4caf50, pants: 0x34495e, hair: 0x1a1a1a, hairStyle: 'short', cap: 0xd8343a, hoodie: 1 }),
  frere: () => makeChar('frere', { skin: SKIN, shirt: 0xff8a3d, pants: 0x3b5998, hair: 0x7a4b2a, hairStyle: 'short', cap: 0xe8d9b5, short: 1, scale: .8 }),
  vieux: () => makeChar('vieux', { skin: 0xf0c8a8, shirt: 0x8e6c4e, pants: 0x4a4a4a, hair: 0xdedede, hairStyle: 'old', beard: 0xe8e8e8, glasses: 1 }),
  fille: () => makeChar('fille', { skin: 0xc68a62, shirt: 0xff6b8b, pants: 0x5b4a8a, hair: 0x2a1a10, hairStyle: 'bun' }),
};
export const VILL = [ // figurants
  { skin: SKIN, shirt: 0xe67e22, pants: 0x34495e, hair: 0x3a2418, hairStyle: 'short' },
  { skin: 0xc68a62, shirt: 0x9b59b6, pants: 0x2c3e50, hair: 0x1a1a1a, hairStyle: 'long' },
  { skin: 0xf0c8a8, shirt: 0x16a085, pants: 0x5d4037, hair: 0x8a5a2a, hairStyle: 'bun' },
  { skin: 0x8d5a3b, shirt: 0xf1c40f, pants: 0x2c3e50, hair: 0x1a1a1a, hairStyle: 'short', cap: 0x2f62b8 },
  { skin: SKIN, shirt: 0xe74c3c, pants: 0x3b4a6b, hair: 0xc9a06b, hairStyle: 'side' },
  { skin: 0xe8b894, shirt: 0x95a5a6, pants: 0x2c3e50, hair: 0xdedede, hairStyle: 'old', glasses: 1 },
  { skin: SKIN, shirt: 0x3498db, pants: 0x7f8c8d, hair: 0x5a3a24, hairStyle: 'tufts' },
  { skin: 0xc68a62, shirt: 0xff8fb0, pants: 0x34495e, hair: 0x2a1a10, hairStyle: 'side' },
];
export const villagers = (n) => Array.from({ length: n }, (_, i) => makeChar('v' + i, VILL[i % VILL.length]));

// ---- cadrage: caméra orbitale autour d'une cible (yaw en degrés, 0 = face +z)
// Cadrage calé sur la référence: gros plan = tête ~45-50 % de la largeur, plan moyen = tête ~25 %.
// Les distances d'origine donnaient des têtes à 70-90 % → on recule la caméra (et on élargit la focale si un mur bloque).
export function at(t, dist, yaw = 0, h = 0, ly = 0) {
  const a = yaw * Math.PI / 180, sx = Math.sin(a), sz = Math.cos(a);
  const want = dist * (dist < 4.5 ? 1.75 : dist < 9 ? 1.4 : 1.0);
  let D = want;
  if (Math.abs(t[0] - E.ROOM.x) < 8 && !(sz < -.3 && t[2] <= -6.5)) { // (plans pris depuis la rue à travers la fenêtre: pas de limite) // chambre: rester entre les murs (intérieur ±6.6, mur du fond z=-7 percé)
    const lim = (p, d, lo, hi) => d > 1e-6 ? (hi - p) / d : d < -1e-6 ? (lo - p) / d : 1e9;
    D = Math.min(D, lim(t[0] - E.ROOM.x, sx, -6.5, 6.5), lim(t[2], sz, -6.7, 6.5));
  }
  const r = { cam: [t[0] + sx * D, t[1] + h, t[2] + sz * D], look: [t[0], t[1] + ly, t[2]] };
  if (D < want - .05) r.fov = Math.min(70, 2 * Math.atan(Math.tan(20 * Math.PI / 180) * want / D) * 180 / Math.PI);
  return r;
}
// repères utiles
export const P = {
  avenue: [0, 1.6, 10], plaza: [0, 1.6, -54], steps: [0, 2.2, -66.5],
  door: () => { const v = HERO.g.localToWorld(V(HERO.door.x, 0, HERO.door.z + 1.6)); return [v.x, 1.6, v.z]; },
  room: [ROOM.x + 1.2, 1.6, -1], bed: [ROOM.x - 4.9, 1.6, -3.4], win: [RWIN.x, 2.4, -5.8], winOut: [RWIN.x, 2.4, -7.4],
  dock: [RIV.x + 1, 2.4, 0], park: [RIV.x - 22, 1.6, 12], alley: [AL.x, 1.6, -20], tree: [AL.x, 2, AL.treeZ + 3],
};
export const yawTo = (from, to) => Math.atan2(to[0] - from[0], to[2] - from[2]);

// ---- constructeur: lignes/mots → index global ; mouvements caméra répartis comme la référence
// Référence: 43% push-in (zoom médian 1.086), 19% pull-out (0.912), 36% fixe
const LINE0 = []; { let n = 0; for (const s of SPEC.shots) { LINE0.push(n); n += s.words.length; } }
export const wi = (l, k = 0) => Math.min(LINE0[l] + k, LINE0[l] + SPEC.shots[l].words.length - 1);
const CYCLE = ['in', 'none', 'in', 'out', 'in', 'none', 'in', 'none', 'out', 'in', 'none'];
export function build(shots, reset) {
  E.setSeed(1234);
  const out = shots.map((s, i) => {
    const o = { ...s, at: i === 0 ? 0 : wi(s.l, s.k || 0) };
    if (!o.move) o.move = CYCLE[i % CYCLE.length];
    if (!o.amt) o.amt = o.move === 'in' ? 1.06 + E.rnd() * .06 : 1.07 + E.rnd() * .06;
    return o;
  });
  // plafonner les push-in à 44 % (référence: 43 %) en passant les plus courts en plan fixe
  const ins = out.map((o, i) => [o, i]).filter(([o]) => o.move === 'in'); const maxIn = Math.floor(out.length * .44);
  if (ins.length > maxIn) ins.map(([o, i]) => [o, (out[i + 1]?.at ?? 1e9) - o.at]).sort((a, b) => a[1] - b[1]).slice(0, ins.length - maxIn).forEach(([o]) => o.move = 'none');
  for (let i = 1; i < out.length; i++) if (out[i].at <= out[i - 1].at) console.error('shot order', i, out[i].l, out[i].k);
  install(out, reset);
}
// posture: personnage qui marche d'un point à un autre sur la durée du plan
export function walk(c, a, b, u, o = {}) { const x = lerp(a[0], b[0], u), z = lerp(a[2], b[2], u); E.pose(c, { x, z, ry: Math.atan2(b[0] - a[0], b[2] - a[2]), walk: E.TT * (o.run ? 14 : 9), amt: 1, run: o.run, ...o }); }
export const face = (c, from, to, o = {}) => E.pose(c, { x: from[0], z: from[2], ry: Math.atan2(to[0] - from[0], to[2] - from[2]), ...o });
