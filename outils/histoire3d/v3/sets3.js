// Décors v3 (style référence 2) : ville aérienne, place, mairie, café (dehors/dedans), rue, chambre, cave aux bocaux, gros plan poignet.
import * as E from './engine3.js';
const { THREE, box, cyl, sph, plane, group, M, T, rep, ctex, label, emis, rnd, setSeed, scene, regSet } = E;
setSeed(42);
const pendants = [];
export function pendant(x, y, z, p, light = true, col = 0xffc477, k = 18) { const g = group(x, y, z, p); cyl(.05, .05, 3, M(0x111111), 0, 1.5, 0, g, 6); const sh = new THREE.Mesh(new THREE.ConeGeometry(1.1, .9, 24, 1, true), M(0x1d1d1d, { side: THREE.DoubleSide, metalness: .5, roughness: .4 })); sh.position.y = -.1; g.add(sh); sph(.38, E.emis(0xffd59a, 6), 0, -.45, 0, g, 2); if (light) { const L = new THREE.PointLight(col, k, 22, 1.6); L.position.y = -.8; g.add(L); } pendants.push(g); return g; }

// ========== VILLE (x≈0) ==========
const town = group(0, 0, 0); regSet('town', town);
const ground = plane(1400, 1400, new THREE.MeshStandardMaterial({ map: rep(T.grass, 220, 220), roughness: .95 }), 0, 0, 0, town, -Math.PI / 2);
plane(46, 46, new THREE.MeshStandardMaterial({ map: rep(T.pave, 14, 14), roughness: .9 }), 0, .02, 0, town, -Math.PI / 2);
plane(12, 260, new THREE.MeshStandardMaterial({ map: rep(T.asphalt, 3, 60), roughness: .9 }), 0, .025, 150, town, -Math.PI / 2);
for (let z = 30; z < 280; z += 8) plane(.35, 3.4, M(0xf2f2f2), 0, .04, z, town, -Math.PI / 2);
for (const sx of [-1, 1]) { box(3, .3, 260, M(0xb9b2a6), sx * 7.5, .15, 150, town); }
const ROOF = [0xc2512f, 0xb6472a, 0xd0623a, 0xa94428], WALL = [0xeee0c6, 0xe7d2b0, 0xf1e8d8, 0xe8cfb8, 0xd9c6a8];
const winTex = ctex(128, 192, (g) => { g.fillStyle = '#f4f1ea'; g.fillRect(0, 0, 128, 192); g.fillStyle = '#2a3b55'; g.fillRect(14, 14, 100, 140); g.fillStyle = '#f4f1ea'; g.fillRect(61, 14, 6, 140); g.fillRect(14, 80, 100, 6); g.fillStyle = 'rgba(255,255,255,.18)'; g.fillRect(20, 20, 36, 56); });
const winM = new THREE.MeshStandardMaterial({ map: winTex, roughness: .4 });
const winLit = new THREE.MeshStandardMaterial({ map: winTex, emissive: 0xffb45a, emissiveIntensity: 0, roughness: .4 }); export const WINLIT = winLit;
export function house(x, z, ry, w, d, h, p = town, detail = true) {
  const g = group(x, 0, z, p, ry); const wc = WALL[Math.floor(rnd() * WALL.length)], rc = ROOF[Math.floor(rnd() * ROOF.length)];
  box(w, h, d, new THREE.MeshStandardMaterial({ map: rep(T.stucco, w / 8, h / 8), color: wc, roughness: .9 }), 0, h / 2, 0, g);
  const roof = new THREE.Mesh(new THREE.CylinderGeometry(.01, w * .74, h * .45, 4, 1), M(rc, { roughness: .8 })); roof.rotation.y = Math.PI / 4; roof.scale.set(1, 1, d / w); roof.position.y = h + h * .225; roof.castShadow = true; g.add(roof);
  if (detail) { const n = Math.max(1, Math.floor(w / 4)); for (let fl = 0; fl < Math.floor(h / 4.5); fl++) for (let i = 0; i < n; i++) { const wx = -w / 2 + (i + .5) * w / n; const m = new THREE.Mesh(new THREE.PlaneGeometry(1.7, 2.5), rnd() < .3 ? winLit : winM); m.position.set(wx, 2.6 + fl * 4.5, d / 2 + .02); g.add(m); box(2, .25, .5, M(0xc65a45), wx, 1.3 + fl * 4.5, d / 2 + .25, g); for (let k = 0; k < 3; k++) sph(.22, M([0xff6b7a, 0xffd25a, 0xff9a4a][k]), wx - .6 + k * .6, 1.55 + fl * 4.5, d / 2 + .3, g, 1); } }
  return g;
}
export function tree(x, z, s = 1, p = town) { const g = group(x, 0, z, p); cyl(.35 * s, .45 * s, 3 * s, M(0x6a4528), 0, 1.5 * s, 0, g, 7); const c = new THREE.Mesh(new THREE.IcosahedronGeometry(2.4 * s, 1), new THREE.MeshStandardMaterial({ color: 0x4f9e35, flatShading: true, roughness: .85 })); c.position.y = 4.6 * s; c.castShadow = true; g.add(c); return g; }
export function lamp(x, z, p = town) { const g = group(x, 0, z, p); cyl(.12, .16, 7, M(0x1f2a24, { metalness: .5, roughness: .4 }), 0, 3.5, 0, g, 8); const b = sph(.45, E.emis(0xffe0a8, 4), 0, 7.3, 0, g, 2); g.bulb = b; return g; }
// pavillons autour (vue aérienne)
for (let i = 0; i < 170; i++) { const a = rnd() * Math.PI * 2, r = 40 + rnd() * 150; const x = Math.cos(a) * r, z = Math.sin(a) * r; if (Math.abs(x) < 16 && z > 20) continue; house(x, z, Math.round(rnd() * 4) * Math.PI / 2, 8 + rnd() * 4, 7 + rnd() * 3, 5 + rnd() * 3, town, false); if (rnd() < .5) tree(x + 7, z + 5, .8 + rnd() * .5); }
// rue (côté sud de la place) : maisons mitoyennes
for (let z = 32; z < 200; z += 11) for (const sx of [-1, 1]) { house(sx * 15, z, sx * -Math.PI / 2, 10.6, 9, 9 + (rnd() < .5 ? 4.5 : 0)); }
for (let z = 34; z < 200; z += 16) for (const sx of [-1, 1]) lamp(sx * 8.4, z);
// mairie (nord de la place)
export const MAIRIE = group(0, 0, -30, town);
{ const g = MAIRIE; box(30, 1.2, 10, M(0xe9e4da), 0, .6, 6, g); box(30, .8, 8, M(0xe9e4da), 0, 1.6, 4, g); box(28, 14, 10, new THREE.MeshStandardMaterial({ map: rep(T.stucco, 3, 2), color: 0xf3efe6 }), 0, 9, -2, g);
  for (let i = 0; i < 6; i++) { cyl(.75, .85, 11, M(0xf6f3ec), -10 + i * 4, 7.5, 3.6, g, 20); box(2, .6, 2, M(0xf6f3ec), -10 + i * 4, 2.3, 3.6, g); box(2, .6, 2, M(0xf6f3ec), -10 + i * 4, 13.2, 3.6, g); }
  box(26, 1.4, 3, M(0xf0ebe0), 0, 14.2, 3.6, g); const tri = new THREE.Shape(); tri.moveTo(-14, 0); tri.lineTo(14, 0); tri.lineTo(0, 4.2); tri.closePath(); const ped = new THREE.Mesh(new THREE.ExtrudeGeometry(tri, { depth: 2.4, bevelEnabled: false }), M(0xf3efe6)); ped.position.set(0, 14.9, 2.2); ped.castShadow = true; g.add(ped);
  const sgn = label('MAIRIE', 9, 1.6, { bg: '#1f3d7a', color: '#f2d27a', fs: 170 }, g); sgn.position.set(0, 10.6, 3.1);
  const door = box(4.5, 7, .3, new THREE.MeshStandardMaterial({ map: rep(T.wood, 1, 2), roughness: .6 }), 0, 5.6, 3.05, g); MAIRIE.door = door;
  for (const sx of [-1, 1]) { cyl(.08, .08, 7, M(0x888888), sx * 12, 16, 3.5, g, 6); const fl = box(2.6, 1.6, .05, M(sx < 0 ? 0x2b4fa3 : 0xc4161c), sx * 12 + 1.3, 18.6, 3.5, g); }
  const mw = []; for (let i = 0; i < 5; i++) { const m = new THREE.Mesh(new THREE.PlaneGeometry(2, 3.6), winLit); m.position.set(-10 + i * 5, 10.5, 3.02); g.add(m); mw.push(m); }
}
// café de la place (ouest), façade bleu nuit + store rayé
export const CAFE = group(-22, 0, -2, town, Math.PI / 2);
{ const g = CAFE; box(18, 12, 8, new THREE.MeshStandardMaterial({ map: rep(T.stucco, 2, 2), color: 0xeadcc4 }), 0, 6, -4, g);
  box(18, 6.2, .4, M(0x16233f, { roughness: .5 }), 0, 3.1, .1, g); const glass = new THREE.Mesh(new THREE.PlaneGeometry(10, 4.2), new THREE.MeshStandardMaterial({ color: 0x1a1208, emissive: 0xffa74a, emissiveIntensity: 1.2, roughness: .2 })); glass.position.set(-2.5, 3.1, .32); g.add(glass); g.glass = glass;
  box(3, 5, .2, new THREE.MeshStandardMaterial({ color: 0x0d1424, emissive: 0xffa74a, emissiveIntensity: .6 }), 5.2, 2.6, .35, g);
  const aw = ctex(512, 128, (c) => { for (let i = 0; i < 16; i++) { c.fillStyle = i % 2 ? '#f3efe5' : '#1d3f86'; c.fillRect(i * 32, 0, 32, 128); } }); const awn = new THREE.Mesh(new THREE.BoxGeometry(18.6, .15, 3.4), new THREE.MeshStandardMaterial({ map: aw })); awn.position.set(0, 6.9, 1.6); awn.rotation.x = .32; awn.castShadow = true; g.add(awn);
  const sg = label('CAFÉ DE LA PLACE', 12, 1.5, { color: '#f2cf72', fs: 120, emissive: 1.4 }, g); sg.position.set(0, 8.2, .25);
  for (const x of [-6, 0, 6]) { const t = group(x, 0, 5, g); cyl(.9, .9, .1, M(0xddd6c8, { metalness: .2 }), 0, 2.4, 0, t, 18); cyl(.08, .08, 2.4, M(0x222222), 0, 1.2, 0, t, 6); }
}
// lampadaires de la place + arbres
for (const [x, z] of [[-14, 14], [14, 14], [-14, -14], [14, -14]]) { lamp(x, z); tree(x * 1.25, z * 1.25, 1.1); }
export const PLACE = { x: 0, z: 0 };

// ========== CAFÉ, INTÉRIEUR (x = 300) ==========
export const IN = group(300, 0, 0); regSet('cafe', IN);
{ const g = IN; plane(22, 18, new THREE.MeshStandardMaterial({ map: rep(T.checker, 5.5, 4.5), roughness: .35, metalness: .05 }), 0, .01, 0, g, -Math.PI / 2);
  const tileM = new THREE.MeshStandardMaterial({ map: rep(T.tiles, 5, 1.2), roughness: .3 }), upM = M(0xe9dfcc, { roughness: .9 });
  for (const [w, x, z, ry] of [[22, 0, -9, 0], [18, -11, 0, Math.PI / 2], [18, 11, 0, -Math.PI / 2]]) { plane(w, 4.5, tileM, x, 2.25, z, g, 0, ry); plane(w, 6, upM, x, 7.5, z, g, 0, ry); }
  plane(22, 18, M(0x2a1c12), 0, 10.5, 0, g, Math.PI / 2); for (let x = -9; x <= 9; x += 4.5) box(.7, .7, 18, new THREE.MeshStandardMaterial({ map: rep(T.wood, 1, 4), roughness: .7 }), x, 10.1, 0, g);
  // comptoir
  box(14, 4, 2.4, new THREE.MeshStandardMaterial({ map: rep(T.wood, 3, 1), roughness: .55 }), -1, 2, -4.5, g, .05); box(14.4, .3, 2.8, M(0xf1ede6, { roughness: .2 }), -1, 4.15, -4.5, g, .05);
  box(3, 2.4, 1.8, M(0xb8bcc2, { metalness: .85, roughness: .25 }), 3.5, 5.5, -4.8, g, .15); for (let i = 0; i < 2; i++) cyl(.18, .18, .6, M(0x222222), 2.9 + i * 1.2, 4.6, -4.1, g, 10);
  for (let i = 0; i < 5; i++) { cyl(.35, .3, .6, M(0xf4f2ec, { roughness: .3 }), -6 + i * .9, 4.6, -4.3, g, 14); }
  // étagères murales + tasses + bocaux
  for (const y of [6, 7.8]) { box(14, .2, 1, new THREE.MeshStandardMaterial({ map: rep(T.wood, 3, 1) }), -1, y, -8.4, g); for (let i = 0; i < 12; i++) cyl(.3, .26, .55, M([0xf4f2ec, 0xc2512f, 0x2b4f8f][i % 3]), -7 + i * 1.1, y + .38, -8.3, g, 12); }
  // tables
  for (const [x, z] of [[-6, 3], [3, 4], [7.5, -1]]) { const t = group(x, 0, z, g); cyl(1.3, 1.3, .14, M(0xf0ece4, { roughness: .2 }), 0, 3, 0, t, 24); cyl(.12, .12, 3, M(0x1a1a1a, { metalness: .6 }), 0, 1.5, 0, t, 8); cyl(.7, .7, .08, M(0x1a1a1a), 0, .04, 0, t, 16); for (const a of [0, 2.2, 4.2]) { const c = group(Math.cos(a) * 2, 0, Math.sin(a) * 2, t, -a); box(1.3, .2, 1.3, M(0x6b3f22), 0, 1.9, 0, c, .05); box(1.3, 1.8, .15, M(0x6b3f22), 0, 2.9, -.6, c, .05); for (const [lx, lz] of [[-.5, -.5], [.5, -.5], [-.5, .5], [.5, .5]]) box(.12, 1.9, .12, M(0x1a1a1a), lx, .95, lz, c); } cyl(.3, .26, .5, M(0xf4f2ec), .3, 3.3, .2, t, 12); }
  // vitrine (fond bleu soir)
  const win = new THREE.Mesh(new THREE.PlaneGeometry(10, 5), new THREE.MeshBasicMaterial({ color: 0x3a4c7a })); win.position.set(10.95, 5, 2); win.rotation.y = -Math.PI / 2; g.add(win);
  for (const [x, z] of [[-5, -2], [1, -2], [6, 2], [-3, 4]]) pendant(x, 9.2, z, g, true, 0xffc070, 22);
  const kL = new THREE.PointLight(0xffb060, 6, 30, 1.5); kL.position.set(0, 7, 6); g.add(kL);
}
// ========== CHAMBRE DU PÈRE (x = 400) ==========
export const BED = group(400, 0, 0); regSet('bed', BED);
{ const g = BED; plane(14, 12, new THREE.MeshStandardMaterial({ map: rep(T.wood, 3, 3), roughness: .6 }), 0, .01, 0, g, -Math.PI / 2); for (const [w, x, z, ry] of [[14, 0, -6, 0], [12, -7, 0, Math.PI / 2], [12, 7, 0, -Math.PI / 2]]) plane(w, 9, M(0x6c5a8a, { roughness: .9 }), x, 4.5, z, g, 0, ry);
  box(5.5, 1.6, 8, M(0x5a3a24), -2.5, .8, -1.5, g, .1); box(5.2, .7, 7.6, M(0xf1ece2), -2.5, 1.9, -1.5, g, .2); box(5.3, .9, 5, M(0x3d5c9a), -2.5, 2.35, -.4, g, .3); box(3, .7, 1.5, M(0xffffff), -2.5, 2.6, -4.6, g, .3); box(5.5, 3, .5, M(0x5a3a24), -2.5, 2.5, -5.6, g, .1);
  box(1.6, 2, 1.6, M(0x5a3a24), 2, 1, -4.5, g, .05); const lp = group(2, 2, -4.5, g); cyl(.2, .3, 1, M(0x222222), 0, .5, 0, lp); const sh = cyl(.6, .9, .9, E.emis(0xffcf8a, 1.6), 0, 1.4, 0, lp, 16); const L = new THREE.PointLight(0xffb870, 10, 16, 1.5); L.position.set(2, 4.2, -3.6); g.add(L);
  const win = new THREE.Mesh(new THREE.PlaneGeometry(3.4, 3.4), new THREE.MeshBasicMaterial({ color: 0x1c2a55 })); win.position.set(4, 5, -5.98); g.add(win); box(3.8, .25, .2, M(0xeeeeee), 4, 5, -5.9, g); box(.25, 3.8, .2, M(0xeeeeee), 4, 5, -5.9, g);
}
// ========== CAVE AUX BOCAUX (x = 600, couloir vers -z) ==========
export const CAVE = group(600, 0, 0); regSet('cave', CAVE);
{ const g = CAVE; const LEN = 240;
  plane(14, LEN, new THREE.MeshStandardMaterial({ map: rep(T.checker, 3.5, 60), roughness: .25, metalness: .1 }), 0, .01, -LEN / 2 + 10, g, -Math.PI / 2);
  plane(14, LEN, M(0x0d0906), 0, 16, -LEN / 2 + 10, g, Math.PI / 2);
  const shelfM = new THREE.MeshStandardMaterial({ map: rep(T.wood, 1, 1), color: 0x7a4a2a, roughness: .7 });
  for (const sx of [-1, 1]) { box(1.2, 16, LEN, M(0x24160d), sx * 7.6, 8, -LEN / 2 + 10, g); for (let y = 1.6; y < 15; y += 2.2) box(1.6, .18, LEN, shelfM, sx * 6.4, y, -LEN / 2 + 10, g); }
  // bocaux : instanciés, ambre/cyan lumineux
  const jarG = new THREE.CylinderGeometry(.42, .42, 1.25, 10); const jarM = new THREE.MeshBasicMaterial({ color: 0xffffff, toneMapped: false });
  const N = 2 * 6 * Math.floor(LEN / 1.05); const im = new THREE.InstancedMesh(jarG, jarM, N); const m4 = new THREE.Matrix4(); const col = new THREE.Color(); let n = 0;
  for (const sx of [-1, 1]) for (let row = 0; row < 6; row++) for (let z = 8; z > -LEN + 10; z -= 1.05) { m4.makeTranslation(sx * 6.4, 1.6 + row * 2.2 + .72, z); im.setMatrixAt(n, m4); const r = rnd(); col.setRGB(...(r < .78 ? [1.6, .9, .32] : r < .92 ? [.35, 1.4, 1.5] : [1.5, .35, .3])).multiplyScalar(.55 + rnd() * .5); im.setColorAt(n, col); n++; }
  im.count = n; g.add(im); CAVE.jars = im;
  for (let z = 4; z > -LEN + 20; z -= 12) { const ch = group(0, 14.6, z, g); sph(.55, E.emis(0xffd08a, 5), 0, 0, 0, ch, 1); for (let k = 0; k < 6; k++) sph(.22, E.emis(0xffe2b0, 4), Math.cos(k) * 1.1, -.3, Math.sin(k) * 1.1, ch, 1); }
  for (let z = 0; z > -90; z -= 22) { const L = new THREE.PointLight(0xffb05a, 30, 34, 1.6); L.position.set(0, 13, z); g.add(L); }
  // la machine au fond (z = -60)
  const MZ = -60; const mc = group(0, 0, MZ, g); CAVE.machine = mc;
  box(10, 9, 4, M(0x1b1d22, { metalness: .7, roughness: .35 }), 0, 4.5, 0, mc, .2); box(10.4, .5, 4.4, M(0xb08a3a, { metalness: .9, roughness: .3 }), 0, 9.2, 0, mc);
  for (let i = 0; i < 7; i++) sph(.32, E.emis(0x3ff3e6, 5), -3.6 + i * 1.2, 7.2, 2.05, mc, 1);
  for (let i = 0; i < 3; i++) { const d = cyl(1.1, 1.1, .2, M(0xd9c28a, { metalness: .8, roughness: .3 }), -3 + i * 3, 4.6, 2.05, mc, 24); d.rotation.x = Math.PI / 2; const f = cyl(.95, .95, .05, E.emis(0xfff1c8, 1.2), -3 + i * 3, 4.6, 2.16, mc, 24); f.rotation.x = Math.PI / 2; }
  for (const sx of [-1, 1]) for (let k = 0; k < 3; k++) cyl(.3, .3, 12, M(0xb08a3a, { metalness: .9, roughness: .3 }), sx * (3.6 + k * .5), 14, -1.2 - k * .4, mc, 10);
  const lever = group(4.2, 3.4, 2.4, mc); cyl(.16, .16, 2.6, M(0x999999, { metalness: .9, roughness: .3 }), 0, 1.3, 0, lever, 10); sph(.42, M(0xc4161c, { roughness: .3 }), 0, 2.7, 0, lever, 2); lever.rotation.x = -.5; CAVE.lever = lever;
  box(1.2, 1.2, 1.2, M(0x444444, { metalness: .8 }), 4.2, 3.4, 2.3, mc, .1);
  const glowL = new THREE.PointLight(0x3ff3e6, 18, 16, 1.6); glowL.position.set(0, 7, 4); mc.add(glowL); CAVE.glow = glowL;
  // grand bocal du maire derrière la machine
  const gj = cyl(2.6, 2.6, 9, new THREE.MeshStandardMaterial({ color: 0xffb04a, emissive: 0xff8a20, emissiveIntensity: 2.2, transparent: true, opacity: .85, roughness: .1 }), 0, 4.5, -5, mc, 32); CAVE.bigjar = gj; cyl(2.9, 2.9, .6, M(0xb08a3a, { metalness: .9, roughness: .3 }), 0, 9.3, -5, mc, 32); cyl(2.9, 2.9, .6, M(0xb08a3a, { metalness: .9 }), 0, .3, -5, mc, 32);
  // escalier d'entrée (vers +z)
  for (let i = 0; i < 8; i++) box(8, .6, 1.4, M(0x3a2a1e), 0, .3 + i * .6, 12 + i * 1.4, g);
  CAVE.MZ = MZ;
}
// ========== GROS PLAN POIGNET (x = 900) ==========
export const PROP = group(900, 0, 0); regSet('prop', PROP);
{ const g = PROP; const s = 4; // avant-bras géant posé sur une surface
  PROP.surf = { checker: new THREE.MeshStandardMaterial({ map: rep(T.checker, 6, 6), roughness: .3 }), grass: new THREE.MeshStandardMaterial({ map: rep(T.grass, 4, 4), roughness: .95 }), wood: new THREE.MeshStandardMaterial({ map: rep(T.wood, 3, 3), roughness: .6 }), counter: M(0xf1ede6, { roughness: .2 }), sheet: M(0xe8e0d0, { roughness: .9 }) };
  PROP.floor = plane(80, 80, PROP.surf.checker, 0, 0, 0, g, -Math.PI / 2);
  const arm = group(0, 2.2, 0, g); PROP.arm = arm; PROP.sleeve = box(4.2, 4, 16, M(0x2b4f8f), 0, 0, 8, arm, .35);
  PROP.hand = box(4.1, 3.8, 3.4, M(E.SKIN), 0, -.1, -1.7, arm, .5); box(3.9, 3.6, 4, M(E.SKIN), 0, -.05, 1.6, arm, .4);
  box(4.6, 1.2, 3.2, M(0x101214, { roughness: .3 }), 0, 1.9, 1.6, arm, .35); const bezel = box(4.3, .2, 2.7, M(0x2a8f8a, { metalness: .6, roughness: .2 }), 0, 2.52, 1.6, arm, .1); PROP.bezel = bezel;
  const scr = new THREE.Mesh(new THREE.PlaneGeometry(3.9, 2.3), new THREE.MeshBasicMaterial({ color: 0 })); scr.rotation.x = -Math.PI / 2; scr.rotation.z = Math.PI / 2; scr.position.set(0, 2.64, 1.6); arm.add(scr); PROP.scr = scr;
  const L = new THREE.PointLight(0x43f3e4, 12, 14, 1.5); L.position.set(0, 5, 1.6); arm.add(L); PROP.L = L;
}
export function propSet(txt, col = '#43f3e4', surf = 'checker', sleeve = 0x2b4f8f) { PROP.scr.material = new THREE.MeshBasicMaterial({ map: E.counterTex(txt, col), toneMapped: false }); PROP.floor.material = PROP.surf[surf]; PROP.sleeve.material = M(sleeve); PROP.L.color.set(col); PROP.bezel.material = M(new THREE.Color(col).multiplyScalar(.6).getHex(), { metalness: .6, roughness: .2 }); }
