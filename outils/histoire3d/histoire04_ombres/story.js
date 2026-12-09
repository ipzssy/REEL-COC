import * as E from './engine.js';
const { V, pose, camAt, makeChar, mode, aimSun, talk, lerp, ease, eo, clamp, box, cyl, sph, M, THREE, scene, canvasTex, textPlane, FX, hold, MAIRIE_Z, rnd, setSeed } = E;

// ---------- characters ----------
const noe = makeChar('noe', { skin: 0xf1c7a1, shirt: 0x7fe0c8, pants: 0x2f3e6b, hair: 0x5a3720, hairStyle: 'curly', hoodie: 1, freckles: 1, scale: .9 });
const lea = makeChar('lea', { skin: 0xf3cfb3, shirt: 0xff9ec4, pants: 0x3b4a7a, hair: 0x8a4b22, hairStyle: 'long', scale: .98 });
const leaG = makeChar('leaG', { skin: 0xf3cfb3, shirt: 0xff9ec4, pants: 0x3b4a7a, hair: 0x8a4b22, hairStyle: 'long', scale: .98 });
const mom = makeChar('mom', { skin: 0xe9b995, shirt: 0xf6c85f, pants: 0x4b3b6b, hair: 0x3a2418, hairStyle: 'bun', apron: 1, scale: 1.02 });
const vil = makeChar('vil', { skin: 0xdba57f, shirt: 0xc0504d, pants: 0x30343f, hair: 0x2b2b2b, hairStyle: 'short', beard: 0x2b2b2b, scale: 1.05 });
const vilG = makeChar('vilG', { skin: 0xdba57f, shirt: 0xc0504d, pants: 0x30343f, hair: 0x2b2b2b, hairStyle: 'short', beard: 0x2b2b2b, scale: 1.05 });
const k1 = makeChar('k1', { skin: 0xf0c8a0, shirt: 0xffd166, pants: 0x264653, hair: 0x2b1a10, hairStyle: 'short', scale: .82 });
const k2 = makeChar('k2', { skin: 0x8d5a3b, shirt: 0x9b5de5, pants: 0x22223b, hair: 0x111111, hairStyle: 'bun', scale: .8 });
const k3 = makeChar('k3', { skin: 0xf6d5b8, shirt: 0x06d6a0, pants: 0x3a3a5a, hair: 0xd9a441, hairStyle: 'long', scale: .8 });
const teach = makeChar('teach', { skin: 0xe7b590, shirt: 0x5c7cfa, pants: 0x333344, hair: 0x6b4423, hairStyle: 'bun', glasses: 1, longSleeve: 1, scale: 1.05 });
const maire = makeChar('maire', { skin: 0xe2b08c, shirt: 0xffffff, pants: 0x1b1b1b, hair: 0x9a9a9a, hairStyle: 'old', mustache: 0x6b6b6b, jacket: 0x1b1b1b, longSleeve: 1, scale: 1.08 });
cyl(.36, .36, .7, 0x111111, 0, 1.22, -.02, maire.neck); cyl(.58, .58, .06, 0x111111, 0, .9, -.02, maire.neck);
const kid31 = makeChar('kid31', { skin: 0xf0c8a0, shirt: 0xe9e4d4, pants: 0x5a4a3a, hair: 0x3a2a1a, hairStyle: 'short', scale: .78 });
const grey = makeChar('grey', { skin: 0x9a9a9a, shirt: 0x7d7d7d, pants: 0x5d5d5d, hair: 0x4d4d4d, hairStyle: 'short', scale: .78 });
const greyC = makeChar('greyC', { skin: 0xf0c8a0, shirt: 0xe9e4d4, pants: 0x5a4a3a, hair: 0x3a2a1a, hairStyle: 'short', scale: .78 });
for (const c of [leaG, vilG]) { c.mats.forEach(m => { m.transparent = true; m.opacity = .5; m.depthWrite = false; }); c.face.material.opacity = .4; c.root.traverse(o => o.castShadow = false); }

// shadow people: black, white glowing eyes
const eyeM = new THREE.MeshBasicMaterial({ color: 0xffffff });
function shadowify(c, op = .9) {
  c.mats.forEach(m => { m.color.set(0x0c0c16); m.transparent = op < 1; m.opacity = op; });
  c.face.visible = false; for (const s of [-1, 1]) { const e = new THREE.Mesh(new THREE.BoxGeometry(.13, .17, .02), eyeM); e.position.set(s * .17, .48, .41); c.neck.add(e); }
  c.root.traverse(o => o.castShadow = false); return c;
}
const SHD = []; const styles = ['short', 'long', 'curly', 'bun', 'side'];
setSeed(11);
for (let i = 0; i < 18; i++) SHD.push(shadowify(makeChar('sh' + i, { skin: 0, shirt: 0, pants: 0, hair: 0, shoe: 0, hairStyle: styles[i % 5], scale: .75 + rnd() * .4 })));
const sNoe = shadowify(makeChar('sNoe', { skin: 0, shirt: 0, pants: 0, hair: 0, shoe: 0, hairStyle: 'curly', hoodie: 0, scale: .32 }));
const sLea = shadowify(makeChar('sLea', { skin: 0, shirt: 0, pants: 0, hair: 0, shoe: 0, hairStyle: 'long', scale: 1.25 }));
const sKid = shadowify(makeChar('sKid', { skin: 0, shirt: 0, pants: 0, hair: 0, shoe: 0, hairStyle: 'short', scale: .78 }));

// ---------- props ----------
const lantern = new THREE.Group(); scene.add(lantern);
box(.34, .44, .34, new THREE.MeshStandardMaterial({ color: 0xfff1b0, emissive: 0xffc94d, emissiveIntensity: 2.2 }), 0, 0, 0, lantern, .04);
box(.42, .07, .42, 0x2b2b2b, 0, .25, 0, lantern); box(.42, .07, .42, 0x2b2b2b, 0, -.25, 0, lantern); cyl(.02, .02, .25, 0x2b2b2b, 0, .4, 0, lantern, 6);
const lampLight = new THREE.PointLight(0xffc46b, 0, 14, 1.6); scene.add(lampLight);
const dog = new THREE.Group(); scene.add(dog);
{ const fur = 0xc98a4b; box(1.1, .5, .5, fur, 0, .62, 0, dog, .1); box(.5, .45, .5, fur, .62, .95, 0, dog, .1); box(.25, .18, .3, 0x8a5a2b, .92, .88, 0, dog, .05); sph(.06, 0x111111, 1.04, .92, 0, dog, 1);
  for (const [x, z] of [[-.4, -.18], [-.4, .18], [.4, -.18], [.4, .18]]) box(.15, .4, .15, fur, x, .2, z, dog, .04);
  for (const s of [-1, 1]) { box(.12, .22, .1, 0x8a5a2b, .55, 1.22, s * .2, dog, .03); box(.05, .08, .02, 0x111111, .88, 1.02, s * .16, dog); }
  const t = box(.1, .4, .1, fur, -.6, .9, 0, dog, .03); t.rotation.z = .6; }
const photo = new THREE.Group(); scene.add(photo);
function drawPhoto(g, w, h, eyes) {
  g.fillStyle = '#f4ecd8'; g.fillRect(0, 0, w, h); g.fillStyle = '#d9cdb0'; g.fillRect(24, 24, w - 48, h * .62);
  g.fillStyle = '#8c7a5b'; g.fillRect(24, 24 + h * .62, w - 48, h * .3 - 48 + 24);
  g.fillStyle = '#4a3b2a'; g.font = '700 34px Inter'; g.textAlign = 'center'; g.fillText('CLASSE DE CM2 – ÉCOLE DU VILLAGE', w / 2, h - 30);
  const cols = ['#ffd166', '#9b5de5', '#06d6a0', '#ef476f', '#118ab2', '#f78c6b', '#7fe0c8', '#c0504d'], skins = ['#f0c8a0', '#8d5a3b', '#f6d5b8', '#d9a47c', '#e8b48c'];
  const rows = [[11, 200, .78], [10, 330, .9], [10, 470, 1.0]]; let n = 0; setSeed(5);
  for (const [cnt, y, s] of rows) for (let i = 0; i < cnt + (cnt === 11 ? 1 : 0); i++) {
    const x = 90 + i * ((w - 180) / (cnt === 11 ? 11 : cnt - 1)) * (cnt === 11 ? 1 : 1); const ex = cnt === 11 && i === 11;
    // shadow on wall
    g.fillStyle = 'rgba(25,20,30,.55)'; g.fillRect(x + 14 * s, y - 40 * s, 40 * s, 40 * s); g.fillRect(x + 6 * s, y, 56 * s, 64 * s);
    if (ex) { if (eyes) { g.fillStyle = '#fff'; g.fillRect(x + 22 * s, y - 28 * s, 8 * s, 10 * s); g.fillRect(x + 38 * s, y - 28 * s, 8 * s, 10 * s); } continue; }
    g.fillStyle = cols[Math.floor(rnd() * cols.length)]; g.fillRect(x - 28 * s, y + 10 * s, 56 * s, 66 * s);
    g.fillStyle = skins[Math.floor(rnd() * skins.length)]; g.fillRect(x - 22 * s, y - 36 * s, 44 * s, 44 * s);
    g.fillStyle = '#2a2422'; g.fillRect(x - 11 * s, y - 20 * s, 6 * s, 9 * s); g.fillRect(x + 5 * s, y - 20 * s, 6 * s, 9 * s);
    g.fillStyle = ['#3a2418', '#111', '#d9a441', '#5a3720'][Math.floor(rnd() * 4)]; g.fillRect(x - 24 * s, y - 42 * s, 48 * s, 12 * s); n++;
  }
}
const photoTexA = canvasTex(1200, 760, (g, w, h) => drawPhoto(g, w, h, false));
const photoTexB = canvasTex(1200, 760, (g, w, h) => drawPhoto(g, w, h, true));
const photoMat = new THREE.MeshStandardMaterial({ map: photoTexA, roughness: .9 });
{ const p = new THREE.Mesh(new THREE.PlaneGeometry(1.2, .76), photoMat); photo.add(p); }
// big photo for close-up (underground stage)
const bigPhoto = new THREE.Group(); bigPhoto.position.set(0, -60, 0); scene.add(bigPhoto);
const bigMat = new THREE.MeshBasicMaterial({ map: photoTexA }); { const p = new THREE.Mesh(new THREE.PlaneGeometry(12, 7.6), bigMat); bigPhoto.add(p); box(12.6, 8.2, .1, 0x5a3b22, 0, 0, -.08, bigPhoto); }
// newspaper
const paperTex = canvasTex(900, 1200, (g, w, h) => {
  g.fillStyle = '#efe4c8'; g.fillRect(0, 0, w, h); g.fillStyle = '#2a2218'; g.textAlign = 'center';
  g.font = '900 78px Inter'; g.fillText('LE PETIT VILLAGEOIS', w / 2, 110); g.fillRect(40, 135, w - 80, 6);
  g.font = '700 40px Inter'; g.fillText('31 octobre 1931', w / 2, 190);
  g.font = '900 70px Inter'; g.fillText('LE MAIRE NE', w / 2, 300); g.fillText('VIEILLIT PLUS', w / 2, 380);
  g.font = '600 34px Inter'; g.fillText('Un enfant du village a perdu', w / 2, 450); g.fillText('son ombre la même nuit…', w / 2, 495);
  g.fillStyle = '#b9ab88'; g.fillRect(90, 540, w - 180, 420); g.fillStyle = '#3a3024'; g.fillRect(330, 640, 110, 260); g.fillRect(345, 560, 80, 80); g.fillRect(460, 760, 70, 140); g.fillStyle = '#111'; g.fillRect(560, 740, 70, 160); g.fillRect(570, 690, 50, 50);
  g.fillStyle = '#6b5e45'; for (let y = 1000; y < 1160; y += 26) { g.fillRect(60, y, 360, 10); g.fillRect(480, y, 360, 10); }
});
const paper = new THREE.Mesh(new THREE.PlaneGeometry(.9, 1.2), new THREE.MeshStandardMaterial({ map: paperTex, roughness: .95, side: THREE.DoubleSide })); scene.add(paper);
// signs for prices
const signLamp = new THREE.Group(); scene.add(signLamp);
{ const s = textPlane('LAMPE : 900 000 €', 3.2, .8, { bg: '#fff7e0', color: '#b3261e', fs: 62, cw: 640, ch: 160 }, signLamp); s.position.set(0, 2.2, 0); cyl(.05, .05, 1.8, 0x6b4226, 0, .9, -.03, signLamp, 6); }
const signHouse = new THREE.Group(); scene.add(signHouse);
{ const s = textPlane('MAISON À VENDRE : 150 000 €', 3.8, .7, { bg: '#ffffff', color: '#1f3b73', fs: 46, cw: 760, ch: 140 }, signHouse); s.position.set(0, 1.9, 0); cyl(.05, .05, 1.6, 0x6b4226, 0, .8, -.03, signHouse, 6); }
// clock override 00:12 on mairie
const clockTex = canvasTex(256, 256, (c) => { c.fillStyle = '#fffaf0'; c.beginPath(); c.arc(128, 128, 124, 0, 7); c.fill(); c.strokeStyle = '#333'; c.lineWidth = 12; c.stroke(); for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; c.fillStyle = '#333'; c.fillRect(128 + Math.cos(a) * 100 - 5, 128 + Math.sin(a) * 100 - 5, 10, 10); } c.lineWidth = 12; c.lineCap = 'round'; c.beginPath(); c.moveTo(128, 128); c.lineTo(128 + Math.sin(.06 * Math.PI * 2) * 56, 128 - Math.cos(.06 * Math.PI * 2) * 56); c.stroke(); c.lineWidth = 7; c.beginPath(); c.moveTo(128, 128); c.lineTo(128 + Math.sin(.2 * Math.PI * 2) * 90, 128 - Math.cos(.2 * Math.PI * 2) * 90); c.stroke(); c.fillStyle = '#c0392b'; c.beginPath(); c.arc(128, 128, 10, 0, 7); c.fill(); });
let clockPlane; { const cp = new THREE.Mesh(new THREE.CircleGeometry(1.6, 40), new THREE.MeshStandardMaterial({ map: clockTex, emissive: 0xffffff, emissiveMap: clockTex, emissiveIntensity: .0 })); cp.position.set(0, 12.3, MAIRIE_Z + .2); scene.add(cp); clockPlane = cp; }

// ---------- indoor sets ----------
function room(x0, wallC, floorC) {
  const g = new THREE.Group(); g.position.set(x0, 0, 0); scene.add(g);
  box(16, .2, 16, floorC, 0, .1, 0, g); box(16, 7, .3, wallC, 0, 3.5, -8, g); box(.3, 7, 16, wallC, -8, 3.5, 0, g); box(.3, 7, 16, wallC, 8, 3.5, 0, g); box(16, .3, 16, 0xf5f5f0, 0, 7, 0, g);
  return g;
}
const KX = 300, LX = -300;
const kitchen = room(KX, 0xf6e7c1, 0xb07a4a);
box(4.6, .2, 2.4, 0x8b5a2b, 0, 1.6, -1, kitchen, .04); for (const [x, z] of [[-2, -2], [2, -2], [-2, 0], [2, 0]]) box(.2, 1.5, .2, 0x6b4226, x, .8, z, kitchen);
for (const x of [-1.4, 0, 1.4]) { cyl(.38, .38, .04, 0xffffff, x, 1.73, -.6, kitchen, 24); }
const momPlate = cyl(.38, .38, .04, 0xffffff, 0, 1.73, -1.6, scene, 24);
for (const x of [-1.4, 1.4]) { box(1, .15, 1, 0xc0392b, x, 1.0, .6, kitchen, .04); box(1, 1.3, .15, 0xc0392b, x, 1.7, 1.05, kitchen, .04); }
E.windowAt(-3, 3.6, -7.8, 0, kitchen, true); E.windowAt(3, 3.6, -7.8, 0, kitchen, true);
box(3, 2.4, 1.2, 0xffffff, -5.5, 1.2, -7, kitchen, .05);
const kLight = new THREE.PointLight(0xfff0d0, 0, 30, 1.2); kLight.position.set(KX, 6, 2); scene.add(kLight);
const library = room(LX, 0x8e6b4e, 0x6b4a32);
setSeed(21);
for (const sx of [-5.5, -2, 2, 5.5]) { const sg = new THREE.Group(); sg.position.set(sx, 0, -7.4); library.add(sg); box(3.2, 6, .8, 0x5a3b22, 0, 3, 0, sg, .03);
  for (let y = .7; y < 6; y += 1.15) { box(3, .08, .7, 0x4a2f1a, 0, y - .45, .05, sg); let x = -1.4; while (x < 1.35) { const bw = .14 + rnd() * .12, bh = .6 + rnd() * .3; box(bw, bh, .55, [0xa93226, 0x1f618d, 0x196f3d, 0xb7950b, 0x6c3483, 0xd35400][Math.floor(rnd() * 6)], x + bw / 2, y - .41 + bh / 2, .1, sg); x += bw + .02; } } }
box(4, .2, 2.2, 0x7b4a2a, 0, 1.5, -1.5, library, .04); for (const [x, z] of [[-1.8, -2.4], [1.8, -2.4], [-1.8, -.6], [1.8, -.6]]) box(.2, 1.4, .2, 0x5a3b22, x, .75, z, library);
cyl(.25, .3, .5, 0x2e7d32, 1.4, 1.85, -1.8, library, 12); sph(.3, 0xfff3c4, 1.4, 2.3, -1.8, library);
const lLight = new THREE.PointLight(0xffd59a, 0, 25, 1.3); lLight.position.set(LX + 1.4, 3.2, -1); scene.add(lLight);

// ---------- helpers ----------
const SH = [];
const night = () => { mode('night'); };
function reset() { lantern.visible = false; lantern.scale.setScalar(1); lampLight.intensity = 0; dog.visible = false; photo.visible = false; paper.visible = false; signLamp.visible = false; signHouse.visible = false; momPlate.visible = false; kLight.intensity = 0; lLight.intensity = 0; clockPlane.material.emissiveIntensity = 0; bigMat.map = photoTexA; photoMat.map = photoTexA; }
function holdLantern(c, on = 1) { lantern.visible = true; lantern.position.copy(E.wp(c, 'armR', 0, -1.25, .1)); lantern.rotation.set(0, 0, 0); lampLight.position.copy(lantern.position); lampLight.intensity = 9 * on; }
const ARM_FWD = [-1.1, 0], ARM_UP = [-2.6, 0];
function shadowWalk(list, x0, z0, dir, T, spd = 1.4, spread = 2.2) {
  list.forEach((c, i) => { const ox = ((i * 37) % 7 - 3) * spread * .5, oz = Math.floor(i / 3) * 2.6 + ((i * 13) % 5) * .3; pose(c, { x: x0 + ox, z: z0 - oz - T * spd * dir, ry: dir > 0 ? Math.PI : 0, walk: T * 7 + i, amt: 1 }); });
}

// 0 hook: night, shadows leave the houses
SH[0] = (u, T) => { night(); aimSun(V(0, 0, 0)); camAt(V(lerp(10, 6, u), lerp(14, 11, u), 26), V(0, 1.5, -2), 44);
  SHD.slice(0, 9).forEach((c, i) => { const side = i % 2 ? 1 : -1; const k = clamp(u * 1.4 - i * .05); pose(c, { x: side * lerp(10, 2.5, eo(k)) + (i % 3 - 1) * .6, z: 16 - i * 3.2 - u * 4, ry: side > 0 ? -Math.PI / 2 - .6 * k : Math.PI / 2 + .6 * k, walk: T * 7 + i, amt: 1 }); });
  pose(noe, { x: -6.2, z: 18, ry: .9, e: 'scared', look: 1 }); };
// 1 transparent villager at dawn
SH[1] = (u, T) => { mode('dusk'); aimSun(V(0, 0, 10), V(-40, 10, -20)); camAt(V(lerp(2.2, 1.4, u), 3.4, lerp(19.5, 18.3, u)), V(0, 2.6, 10), 40);
  pose(vilG, { x: 0, z: 10, ry: 'cam', e: 'scared', armL: [-.4, -.3], armR: [-1.6, .2], hx: .2, lookY: 1 }); pose(vil, { x: 0, z: -400 }); vil.root.visible = false; };
// 2 lamps cost more than houses
SH[2] = (u, T) => { mode('day'); aimSun(V(-6, 0, 8)); camAt(V(lerp(3.5, 2.6, u), 3.6, lerp(21.5, 19.5, u)), V(-4.6, 2.4, 5.5), 46);
  signLamp.visible = true; signLamp.position.set(-2.5, 0, 6.5); signLamp.rotation.y = .15; signHouse.visible = true; signHouse.position.set(-8.5, 0, 3.5); signHouse.rotation.y = .45;
  pose(vil, { x: -4.4, z: 8, ry: .5, e: 'happy', armR: ARM_FWD }); holdLantern(vil, 0); lantern.scale.setScalar(1.6); lantern.position.copy(E.wp(vil, 'armR', 0, -1.25, .2)); };
// 3 school: shadows on a leash
SH[3] = (u, T) => { mode('day'); aimSun(V(-4, 0, 0)); camAt(V(6.5, 3.4, lerp(10, 7, u)), V(-4.5, 1.6, -2), 46);
  [k1, k2, k3].forEach((k, i) => { const z = 4 - i * 3.2 - u * 3; pose(k, { x: -4.5, z, ry: Math.PI, walk: T * 7 + i, amt: .8, armL: [-.6, 0] }); pose(SHD[i], { x: -4.5, z: z + 1.6, ry: Math.PI, walk: T * 7 + i + 1, amt: .8, armR: [-.5, 0] }); SHD[i].root.scale.setScalar(.8); });
  pose(teach, { x: -6.2, z: -7 - u * 3, ry: 0, e: 'smile', armR: [-2.2, .2], mouth: talk(T) * .7 }); };
// 4 Noé, tiny shadow
SH[4] = (u, T) => { mode('day'); aimSun(V(-12, 0, 2)); camAt(V(lerp(-10.6, -10.9, u), 2.3, lerp(7.6, 6.6, u)), V(-12.2, 1.8, 2), 40);
  pose(noe, { x: -12, z: 2.2, ry: 'cam', ryo: -.2, e: u < .45 ? 'happy' : 'neutral', armR: u < .45 ? [-2.6, .3] : [0, 0], look: u > .5 ? -1 : 0 });
  pose(sNoe, { x: -13.1, z: 1.8, ry: 'cam' }); sNoe.root.scale.setScalar(.32); };
// 5 dog ignores Noé
SH[5] = (u, T) => { mode('day'); aimSun(V(-5, 0, 4)); camAt(V(2, 3, 12), V(-4.8, 1.6, 3), 44);
  pose(noe, { x: -4.6, z: 3, ry: .9, e: u < .6 ? 'happy' : 'sad', armR: [-2.6 - Math.sin(T * 12) * .3 * (u < .6), .3] });
  dog.visible = true; dog.position.set(lerp(-1, -8.5, u), 0, 4.3 + Math.sin(T * 4) * .05); dog.rotation.y = Math.PI; dog.position.y = Math.abs(Math.sin(T * 9)) * .08; };
// 6 Léa, the most beautiful shadow
SH[6] = (u, T) => { mode('dusk'); aimSun(V(3, 0, 6), V(-35, 12, 30)); camAt(V(lerp(-1, -.4, u), 3.1, lerp(31, 29.5, u)), V(3.4, 3, 20), 44);
  pose(lea, { x: 3.6, z: 20.6, ry: 'cam', e: 'joy', armL: [-.3, -.9], armR: [-2.8, .3], tilt: Math.sin(T * 2) * .05 });
  pose(sLea, { x: 3.6, z: 18, ry: 'cam', armL: [-.3, -.9], armR: [-2.8, .3], tilt: Math.sin(T * 2) * .05 }); sLea.root.scale.setScalar(1.3); };
// 7 her shadow walks away and never comes back
SH[7] = (u, T) => { night(); aimSun(V(0, 0, -20)); camAt(V(5.6, 2.7, 27.5), V(-.5, 2.4, 2), 44);
  pose(lea, { x: 3.4, z: 21.5, ry: Math.PI - .2, e: 'worried' }); pose(sLea, { x: lerp(2, -.6, u), z: lerp(17, -6, u), ry: Math.PI, walk: T * 6, amt: 1 }); sLea.root.scale.setScalar(1.15); };
// 8 kitchen: transparent Léa, mom sets her plate
SH[8] = (u, T) => { mode('indoor'); kLight.intensity = 40; camAt(V(KX + lerp(.8, .4, u), 3.4, lerp(6.6, 5.6, u)), V(KX, 2.1, -1), 44);
  pose(leaG, { ...E.sitPose({ x: KX + 1.4, z: .6, ry: Math.PI, seat: 1.05 }), e: 'sad', hx: .25 }); pose(noe, { ...E.sitPose({ x: KX - 1.4, z: .6, ry: Math.PI + .3, seat: 1.05 }), e: 'sad', look: 1 });
  const k = eo(clamp(u * 1.8)); pose(mom, { x: KX + lerp(-2.6, -.6, k), z: -2.7, ry: 0, e: 'sad', armL: ARM_FWD, armR: ARM_FWD, walk: k < 1 ? T * 6 : 0, amt: k < 1 ? .7 : 0 });
  momPlate.visible = true; momPlate.position.copy(E.wp(mom, 'armR', -.4, -1.15, .3)); if (k >= 1) momPlate.position.set(KX + 0 * 1, 1.73, -1.6); momPlate.position.x = k >= 1 ? KX - .1 : momPlate.position.x; };
// 9 Noé starts noticing
SH[9] = (u, T) => { mode('dusk'); aimSun(V(-6, 0, 8)); camAt(V(-6.2, 2.35, lerp(11.6, 10.6, u)), V(-6, 2.25, 8), lerp(40, 32, u));
  pose(noe, { x: -6, z: 8, ry: 'cam', e: 'determined', look: Math.sin(T * 1.5) > 0 ? 1 : -1, armR: [-.3, 0] }); holdLantern(noe, .8); };
// 10 clock stopped at 00:12
SH[10] = (u, T) => { night(); aimSun(V(0, 0, MAIRIE_Z)); clockPlane.material.emissiveIntensity = .55; camAt(V(lerp(2, .6, u), lerp(9, 10.5, u), MAIRIE_Z + lerp(16, 9, ease(u))), V(0, 12, MAIRIE_Z), 40); };
// 11 all shadows go the same way
SH[11] = (u, T) => { night(); aimSun(V(0, 0, -40)); camAt(V(3, 4.6, lerp(-3, -6, u)), V(0, 1.6, -26), 46);
  shadowWalk(SHD.slice(0, 15), 0, -16, 1, u * 3.1, 1.6, 2.4); };
// 12 library, newspaper 1931
SH[12] = (u, T) => { mode('indoor'); lLight.intensity = 30; paper.visible = true;
  pose(noe, { ...E.sitPose({ x: LX, z: .1, ry: Math.PI, seat: 1.05 }), e: 'surprised', hx: .35, armL: [-1.2, .2], armR: [-1.2, -.2] });
  paper.position.set(LX, 1.73, -1.05); paper.rotation.set(-Math.PI / 2, 0, 0);
  if (u < .4) camAt(V(LX + 2.4, 3.6, -5.2), V(LX, 1.9, -.6), 44);
  else { const k = ease((u - .4) / .6); camAt(V(LX, lerp(4.2, 3.0, k), lerp(-.3, -.75, k)), V(LX, 1.73, -1.05), 42); } };
// 13 flashback 1931 (sepia): the mayor steals a child's shadow
SH[13] = (u, T) => { mode('dusk'); FX.sepia = 1; aimSun(V(0, 0, -60)); camAt(V(lerp(.6, 0, u), 2.6, -55.2), V(0, 1.8, -63.6), 44);
  pose(kid31, { x: 1.4, z: -63, ry: -.6, e: u > .5 ? 'sad' : 'scared', tear: u > .5, armL: [-1.6, 0], armR: [-1.6, 0] });
  const k = eo(clamp(u * 1.3)); pose(maire, { x: -1.6, z: -63.5, ry: .7, e: 'smug', armR: [-1.6, -.2], armL: [-.4, 0] });
  pose(sKid, { x: lerp(1.2, -1.2, k), z: lerp(-64.8, -64.2, k), ry: lerp(-.6, -2.6, k), lean: .2 * (1 - k), armL: [-1.9, 0], armR: [-1.9, 0] }); };
// 14 the lonely little shadow walks every year
SH[14] = (u, T) => { night(); aimSun(V(-3, 0, 0)); const kz = lerp(6, 1, u); camAt(V(-.6, 1.7, kz - 5), V(-2, 1.3, kz), 44);
  pose(sKid, { x: -2, z: kz, ry: Math.PI, walk: T * 6, amt: .8, hy: Math.sin(T * 1.7) * .6 }); };
// 15 Noé follows the shadows to the clock tower
SH[15] = (u, T) => { night(); aimSun(V(0, 0, -40)); camAt(V(2.6, 2.6, lerp(-20, -26, u) + 12), V(0, 2.4, -44), 44);
  const z0 = lerp(-20, -27, u); pose(noe, { x: .4, z: z0 + 4, ry: Math.PI, walk: T * 6.5, amt: .9, armR: [-.5, 0] }); holdLantern(noe);
  shadowWalk(SHD.slice(0, 9), 0, z0 - 4, 1, 0, 0, 2.2); SHD.slice(0, 9).forEach(c => c.root.position.z -= u * 0); };
// 16 hundreds of shadows, a grey crying boy in the middle
const ring = []; setSeed(4); for (let i = 0; i < 18; i++) { const a = i / 18 * Math.PI * 2 + rnd() * .2, r = 3.4 + (i % 3) * 1.9; ring.push([Math.cos(a) * r, Math.sin(a) * r]); }
SH[16] = (u, T) => { night(); aimSun(V(0, 0, -66)); const cz = -66;
  SHD.forEach((c, i) => { const [x, z] = ring[i]; pose(c, { x, z: cz + z, ry: Math.atan2(-x, -z), still: 1 }); c.root.scale.setScalar(.9); });
  pose(grey, { x: 0, z: cz, ry: 'cam', e: 'sad', tear: 1, hx: .25 });
  if (u < .5) camAt(V(lerp(9, 7, u * 2), lerp(14, 11, u * 2), cz + 16), V(0, 1.5, cz), 44);
  else camAt(V(.4, 1.9, cz + lerp(5.2, 4.2, (u - .5) * 2)), V(0, 1.7, cz), 40); };
// 17 Noé gives his lamp: the boy gets his shadow back
SH[17] = (u, T) => { night(); aimSun(V(0, 0, -66)); const cz = -66; const k = clamp((u - .45) / .2);
  camAt(V(1, 2.4, cz + 7), V(.6, 1.6, cz), 42);
  pose(noe, { x: 1.4, z: cz + .4, ry: -1.2, e: 'smile', armR: u < .45 ? [-1.4, 0] : [0, 0] });
  if (u < .45) holdLantern(noe); else { lantern.visible = true; lampLight.intensity = 14; lantern.position.copy(E.wp(k < 1 ? grey : greyC, 'armR', 0, -1.25, .1)); lampLight.position.copy(lantern.position); }
  const b = u < .6 ? grey : greyC; pose(b, { x: 0, z: cz, ry: 1.2, e: u < .6 ? 'surprised' : 'joy', armR: u < .45 ? [-1.1, 0] : [-1.2, 0] });
  pose(sKid, { x: lerp(-2.5, -.3, eo(u * 1.6)), z: cz - lerp(2.5, .6, eo(u * 1.6)), ry: 1.2, armR: [-1.2, 0] });
  FX.flash = u > .55 && u < .75 ? Math.sin((u - .55) / .2 * Math.PI) * .9 : 0; };
// 18 dawn: Léa is back
SH[18] = (u, T) => { mode('day'); aimSun(V(3.5, 0, 10)); camAt(V(lerp(-1.6, -.8, u), 3.2, lerp(30, 28, u)), V(3.4, 2.4, 20.5), 42);
  const k = eo(clamp(u * 1.6)); pose(lea, { x: lerp(5.6, 4.2, k), z: 20.4, ry: -.9, e: 'joy', mouth: u < .6 ? talk(T) : 0, armL: [-2.4, -.6], armR: [-2.4, .6], walk: k < 1 ? T * 7 : 0, amt: .7 * (1 - k) });
  pose(noe, { x: 2, z: 21.6, ry: .9, e: 'joy', armL: [-2.6, -.3], armR: [-2.6, .3], bob: Math.abs(Math.sin(T * 8)) * .2 });
  pose(sLea, { x: lerp(5.6, 4.2, k) + 1.2, z: 18.6, ry: -.9 }); sLea.root.scale.setScalar(1.0); };
// 19 the class photo
SH[19] = (u, T) => { mode('day'); aimSun(V(-4, 0, 6)); camAt(V(-3.7, 2.5, lerp(10.8, 9.8, u)), V(-4, 2.0, 6), 40);
  pose(noe, { x: -4, z: 6, ry: 'cam', e: u > .5 ? 'worried' : 'neutral', hx: .45, armL: [-1.3, .35], armR: [-1.3, -.35], lookY: 1 });
  photo.visible = true; const a = E.wp(noe, 'armL', 0, -.95, .15), b = E.wp(noe, 'armR', 0, -.95, .15); photo.position.copy(a.add(b).multiplyScalar(.5)).add(V(0, .18, .12)); photo.rotation.set(-.45, 0, 0); };
// 20 31 pupils, 32 shadows
SH[20] = (u, T) => { mode('day'); const k = ease(clamp(u / .8)); bigMat.map = u > .62 ? photoTexB : photoTexA;
  const px = lerp(0, 5.3, k), py = lerp(0, 1.65, k); camAt(V(px, -60 + py, lerp(11.5, 3.6, k)), V(px, -60 + py, 0), 42); };

SH[12].noCut = SH[20].noCut = SH[10].noCut = 1;
E.install(SH, reset);
