const SH = []; const BKX = 300, VTX = 600;

// ============ STORY 3 : le croissant du banc ============
const kid = makeChar('kid', { skin: 0xe6b08a, shirt: 0x3a86ff, pants: 0x22333b, hair: 0x5a3a1e, hairStyle: 'short', hoodie: 1, eye: '#4a2e14', scale: .72, shoe: 0xffffff });
const baker = makeChar('baker', { skin: 0xf0c4a0, shirt: 0xf4f1ea, pants: 0x4a4a52, hair: 0x2a1a10, hairStyle: 'short', apron: 1, mustache: 0x2a1a10, thickBrow: 1, scale: 1.05 });
const teen = makeChar('teen', { skin: 0xf0c4a0, shirt: 0x6b6f75, pants: 0x3a3a3a, hair: 0x2a1a10, hairStyle: 'short', hoodie: 1, scale: .92 });
const stranger = makeChar('stranger', { skin: 0xc68e6a, shirt: 0x5a5f66, pants: 0x2f2f33, hair: 0x1a1a1a, hairStyle: 'short', hoodie: 1, coat: 1, scale: 1.0 });
const NEWC = [kid, baker, teen, stranger]; ALL.push(...NEWC);
// old man's holes (patches) and apron
old.patch = new THREE.Group(); old.body.add(old.patch);
box(.22, .18, .03, M(0x3a2c20), .25, 1.25, .3, old.patch); box(.16, .2, .03, M(0x3a2c20), -.3, 1.7, .285, old.patch); box(.2, .14, .03, M(0x2a2018), -.2, .8, .3, old.patch);
old.apr = new THREE.Group(); old.body.add(old.apr); box(.9, 1.2, .05, M(0xfafafa), 0, 1.25, .33, old.apr); box(.5, .14, .04, M(0xfafafa), 0, 1.93, .31, old.apr);
// street additions: bench under lamp facing bakery, trash bin
const B2 = { x: 6.0, z: 3.5 }; bench(B2.x, B2.z, -Math.PI / 2);
const bin = new THREE.Group(); bin.position.set(4.9, .2, .6); scene.add(bin);
box(.75, 1.1, .75, 0x2e6b3a, 0, .55, 0, bin, .06); box(.82, .1, .82, 0x255a30, 0, 1.13, 0, bin, .04); for (const s of [-1, 1]) { const w = cyl(.1, .1, .06, 0x111111, s * .3, .1, -.38, bin, 8); w.rotation.z = Math.PI / 2; }
// paper bag
const bag = new THREE.Group(); scene.add(bag); box(.34, .42, .2, 0xc8a26a, 0, .21, 0, bag, .02); box(.34, .06, .2, 0xb08b55, 0, .44, 0, bag, .01);
const coins = new THREE.Group(); scene.add(coins); for (let i = 0; i < 3; i++) cyl(.09, .09, .025, new THREE.MeshStandardMaterial({ color: 0xffcf4a, metalness: .8, roughness: .3 }), i * .05, i * .03, 0, coins, 12);
const dough = sph(.32, 0xf3e3c4, 0, 0, 0, scene, 1); dough.scale.set(1, .55, 1);
// new shop sign
const newSign = textPlane('LUCIEN & FILS', 4.8, .9, { bg: '#8c2f39', color: '#ffe9b0', fs: 120, cw: 1024, ch: 192 }); newSign.position.set(-7.25, 3.62, 0); newSign.rotation.y = Math.PI / 2;
// lights for night
const lampLight = new THREE.PointLight(0xffc77a, 0, 16, 1.4); lampLight.position.set(4.6, 4.4, 3); scene.add(lampLight);
const shopLight = new THREE.PointLight(0xffd59a, 0, 14, 1.4); shopLight.position.set(-6.2, 2.2, 0); scene.add(shopLight);
// snow
const SNOWN = 700; const snow = new THREE.InstancedMesh(new THREE.SphereGeometry(.035, 5, 3), new THREE.MeshBasicMaterial({ color: 0xffffff }), SNOWN); scene.add(snow); snow.visible = false;
const snowD = []; seed = 5; for (let i = 0; i < SNOWN; i++) snowD.push([rnd() * 14 - 7, rnd() * 9, rnd() * 14 - 7, .5 + rnd() * .6, rnd() * 6]);
function updSnow(T, c) { snow.visible = true; const m = new THREE.Matrix4(); snowD.forEach((d, i) => { const y = ((d[1] - T * d[3]) % 9 + 9) % 9; m.makeTranslation(c.x + d[0] + Math.sin(T + d[4]) * .3, y, c.z + d[2]); snow.setMatrixAt(i, m); }); snow.instanceMatrix.needsUpdate = true; }
const snowCover = box(.6, .05, 2.3, 0xffffff, B2.x + .02, .89, B2.z); snowCover.rotation.y = 0;
// hospital room (x=900)
const HX = 900; const HP = new THREE.Group(); HP.position.set(HX, 0, 0); scene.add(HP);
box(14, .1, 14, 0xd9e4ea, 0, .05, 0, HP); box(14, 6, .2, 0xeaf2f5, 0, 3, -4, HP); box(.2, 6, 14, 0xe2ecf0, -4, 3, 0, HP); box(.2, 6, 14, 0xe2ecf0, 4.2, 3, 0, HP);
box(2.6, .1, 1.6, new THREE.MeshBasicMaterial({ color: 0xcfe8ff }), 1.2, 3.2, -3.88, HP).rotation.x = Math.PI / 2;
box(2.6, .1, 1.6, new THREE.MeshBasicMaterial({ color: 0xcfe8ff }), 1.2, 3.2, -3.88, HP).rotation.x = Math.PI / 2;
box(1.6, .6, 3, 0xbfc8cf, -1.5, .5, -1.6, HP, .05); box(1.5, .25, 2.9, 0xffffff, -1.5, .92, -1.6, HP, .1); box(1.1, .22, .5, 0xffffff, -1.5, 1.12, -2.75, HP, .1); box(1.55, .12, 1.8, 0x8fb6d9, -1.5, 1.08, -1.0, HP, .05);
box(.5, .4, .2, 0x2a2f36, -.2, 2.0, -3.7, HP); box(.42, .3, .03, new THREE.MeshStandardMaterial({ color: 0x113, emissive: 0x33ff88, emissiveIntensity: 1.5 }), -.2, 2.0, -3.59, HP);
box(1.45, .28, 1.9, 0x8fb6d9, -1.5, 1.42, -.9, HP, .08);
const hpLight = new THREE.PointLight(0xeaf6ff, 0, 22, 1.2); hpLight.position.set(0, 5, 1); HP.add(hpLight);
const LB = { t22: labelSprite('22:00', '#ffe14d'), s1: labelSprite('SOIR 1', '#ff5a5a'), s2: labelSprite('SOIR 2', '#ff5a5a'), s3: labelSprite('SOIR 3', '#ff5a5a'), x2: labelSprite('x2', '#7dffb0'), m: labelSprite('+1 MOIS', '#ffe14d') };
function md(m) {
  mode(m === 'night' ? 'day' : m === 'hosp' ? 'bakery' : m);
  lampLight.intensity = 0; shopLight.intensity = 0; hpLight.intensity = 0;
  if (m === 'night') {
    scene.background = SKY.dark; scene.fog.color.set(0x0a0e1a); scene.fog.near = 25; scene.fog.far = 90;
    hemi.color.set(0x7d8cff); hemi.groundColor.set(0x1a1820); hemi.intensity = .3; sun.color.set(0x9fb4ff); sun.intensity = .3; renderer.toneMappingExposure = 1.0;
    winGlow.forEach(w => w.emissiveIntensity = 1.1); lampHeads.forEach(h => h.material.emissiveIntensity = 3);
    lampLight.intensity = 6; shopLight.intensity = 5;
  }
  if (m === 'hosp') { scene.background = new THREE.Color(0xeef4f7); bkLight.intensity = 0; bkLight2.intensity = 0; hemi.intensity = 1.0; hemi.color.set(0xeef6ff); hpLight.intensity = 40; }
}
function reset3() {
  [bag, coins, dough].forEach(p => p.visible = false); snow.visible = false; snowCover.visible = false; Object.values(LB).forEach(l => l.visible = false);
  newSign.visible = false; old.patch.visible = true; old.apr.visible = false; old.root.rotation.x = 0;
  bkCr.forEach(c => c.visible = true); FX.sepia = 0;
  ALL.forEach(c => c.mats.forEach(m => m.color.copy(m.userData.base)));
}
const crowd = (n) => bkCr.forEach((c, i) => c.visible = i < n);
const onBag = () => { bag.visible = true; bag.position.set(B2.x - .1, .86, B2.z - .5); bag.rotation.set(0, .3, 0); };
const sit = (c, o = {}) => pose(c, { x: B2.x - .1, y: .35, z: B2.z, ry: -Math.PI / 2, legL: -1.5, legR: -1.5, ...o });
const BX = BKX;

SH[0] = (u, T) => { // street, push to bakery
  md('day'); aimSun(V(-6, 0, 0));
  const v = ease(u); camAt(V(lerp(3.5, 1.0, v), lerp(9, 3.6, v), lerp(26, 6.5, v)), V(-7, lerp(3, 3.4, v), lerp(-2, 0, v)), 44);
  const P = [[-5.5, 14, 0], [5.6, 10, Math.PI], [-5.2, -4, 0], [5.4, 22, Math.PI], [-5.9, -14, 0]];
  P.forEach(([x, z0, ry], i) => pose(EX[i], { x, z: z0 + (ry ? -1 : 1) * T * 1.4, ry, walk: T * 8 + i, amt: 1 }));
};
SH[1] = (u, T) => { // a client begs, then offers double
  md('bakery'); const X = BX; crowd(1);
  pose(baker, { x: X - 2.2, z: -1.3, ry: .25, e: 'determined', armL: [-.9, .55], armR: [-.9, -.55], hy: Math.sin(T * 9) * .25 * clamp(u * 3) });
  const k = clamp((u - .45) * 4);
  pose(EX[4], { x: X - 2.6, z: 1.4, ry: Math.PI - .25, e: u < .45 ? 'sad' : 'happy', armL: [-1.3, .35 - k * .3], armR: [-1.3, -.35], mouth: talk(T) });
  if (u > .45) { coins.visible = true; coins.position.copy(wp(EX[4], 'armL', 0, -.95, .15)); showLabel(LB.x2, V(X - 2.4, 3.2, 1.0), (u - .5) / .5); }
  camAt(V(X + 6.0, 2.4, .1), V(X - 2.4, 1.8, .05), 40);
};
SH[2] = (u, T) => { // neighbors gossip: radin
  md('day'); aimSun(V(-5, 0, 6));
  const pts = [[-5.0, 3.0, .7], [-3.6, 4.0, -.6], [-5.4, 4.9, .3]];
  pts.forEach(([x, z, ryo], i) => pose(EX[i + 1], { x, z, ry: 'cam', ryo, e: i === 1 ? 'smug' : 'angry', mouth: i === (Math.floor(T * 1.5) % 3) ? talk(T) : 0, armR: i === 0 ? [-1.5, -.2] : [0, 0] }));
  camAt(V(-1.0, 2.4, 10.5), V(-4.7, 1.9, 3.9), 40);
};
SH[3] = (u, T) => { // me, 10 years old
  md('day'); aimSun(V(0, 0, 6));
  pose(kid, { x: .3, z: 6, ry: 'cam', e: u < .5 ? 'neutral' : 'determined', mouth: talk(T) * .6 });
  const v = ease(u); camAt(V(.6, lerp(2.2, 1.9, v), lerp(12, 9.2, v)), V(.3, 1.6, 6), 36);
};
SH[4] = (u, T) => { // night, hiding behind the bin
  md('night'); aimSun(V(0, 0, 0), V(-20, 30, 20));
  pose(kid, { x: 5.6, z: lerp(.95, 1.2, ease(u)), y: -.25, ry: -Math.PI / 2 - .2, legL: -.9, legR: -.9, lean: .35, e: 'scared', look: -.4 });
  camAt(V(1.5, 1.6, .2), V(5.4, 1.0, 1.0), 40);
};
SH[5] = (u, T) => { // 22h: he comes out with the bag
  md('night'); const k = ease(clamp(u * 1.3));
  pose(baker, { x: lerp(-6.6, -4.4, k), z: .9, ry: Math.PI / 2 - .2, walk: T * 7, amt: u < .75 ? 1 : 0, e: 'neutral', armR: [-.5, -.1] });
  hold(baker, 'armR', bag, 0, -.95, .1); bag.rotation.set(0, 0, 0);
  showLabel(LB.t22, V(-5, 4.2, .9), u / .9);
  camAt(V(2.2, 2.0, 4.6), V(-5.2, 1.8, .6), 40);
};
SH[6] = (u, T) => { // crosses to the bench under the lamp
  md('night'); const k = ease(u);
  pose(baker, { x: lerp(-3.8, 5.0, k), z: lerp(1.2, 3.4, k), ry: Math.PI / 2 - .15, walk: T * 7, amt: u < .95 ? 1 : 0, armR: [-.5, -.1] });
  hold(baker, 'armR', bag, 0, -.95, .1);
  camAt(V(lerp(-1, 2, k), 3.2, 13.5), V(lerp(-1.5, 4, k), 1.8, 2.5), 42);
};
SH[7] = (u, T) => { // puts the bag, leaves without looking back
  md('night'); const k = clamp((u - .35) / .65);
  if (u < .35) { pose(baker, { x: 5.0, z: 3.0, ry: Math.PI / 2, lean: .4 * Math.sin(u / .35 * Math.PI), armR: [-1.1, -.1] }); hold(baker, 'armR', bag, 0, -.95, .1); }
  else { onBag(); pose(baker, { x: lerp(5.0, 1.0, ease(k)), z: lerp(3.0, 1.5, k), ry: -Math.PI / 2 - .3, walk: T * 7, amt: 1, e: 'sad' }); }
  camAt(V(3.6, 1.4, 6.2), V(5.4, 1.1, 3.1), 40);
};
SH[8] = (u, T) => { // old man arrives; torn coat, grey beard
  md('night'); onBag();
  if (u < .55) { const k = ease(u / .55); pose(old, { x: 5.2, z: lerp(12, 4.6, k), ry: Math.PI, walk: T * 5, amt: .7, e: 'sad', lean: .12 }); camAt(V(6.0, 2.4, -.6), V(5.0, 1.9, 7), 40); }
  else { pose(old, { x: 5.2, z: 4.4, ry: 'cam', e: 'sad', hx: .1, lean: .1 }); camAt(V(3.4, 2.7, 2.2), V(5.2, 2.4, 4.4), 34); }
};
SH[9] = (u, T) => { // eats while looking at the window
  md('night');
  sit(old, { e: 'sad', armR: [-1.6 + Math.abs(Math.sin(T * 2)) * .25, .25], hx: -.05, tear: u > .5 });
  hold(old, 'armR', heldCroissant, 0, -.95, .25);
  if (u < .5) camAt(V(3.6, 2.6, 4.6), V(5.9, 2.3, 3.5), 40);
  else camAt(V(7.0, 2.6, 4.3), V(-6.5, 2.2, .2), 38);
};
SH[10] = (u, T) => { // next day, I confess
  md('bakery'); const X = BX; crowd(9);
  pose(kid, { x: X - 1.0, z: 1.2, ry: Math.PI - .2, e: 'sad', mouth: talk(T), armL: [-.4, .1] });
  pose(baker, { x: X - 1.4, z: -1.2, ry: .15, e: u > .5 ? 'surprised' : 'neutral', lean: .1 });
  camAt(V(X + 1.2, 2.2, 3.6), V(X - 1.2, 1.7, 0), 40);
};
SH[11] = (u, T) => { // he smiles: that man was my boss
  md('bakery'); const X = BX; crowd(9);
  pose(baker, { x: X - 1.4, z: -1.2, ry: .15, e: u < .35 ? 'smile' : 'talk', mouth: u > .35 ? talk(T) : 0, hx: .1 });
  pose(kid, { x: X - 1.0, z: 1.2, ry: Math.PI - .2, e: 'surprised' });
  camAt(V(X - .9, 2.7, 1.4), V(X - 1.45, 2.55, -1.2), 34);
};
SH[12] = (u, T) => { // flashback: sleeping outside, he opened his door
  md('night'); FX.sepia = 1;
  pose(teen, { x: -6.9, y: -.35, z: 2.1, ry: Math.PI / 2, legL: -1.4, legR: -1.4, lean: .25, e: u < .5 ? 'sad' : 'surprised', hx: u < .5 ? .35 : -.15, armL: [-.6, .5], armR: [-.6, -.5] });
  if (u > .4) pose(old, { x: lerp(-7.2, -6.6, ease((u - .4) * 3)), z: .7, ry: Math.PI / 2 + .6, e: 'smile', armR: [-1.4 * ease((u - .45) * 3), -.2] });
  old.patch.visible = false;
  camAt(V(-1.8, 2.2, -3.6), V(-6.8, 1.4, 1.4), 40);
};
SH[13] = (u, T) => { // taught everything, then lost everything
  md('bakery'); const X = BX; FX.sepia = 1;
  if (u < .5) {
    crowd(14); old.patch.visible = false;
    pose(old, { x: X - 1.4, z: -1.0, ry: .1, e: 'happy', armL: [-.8, .3], armR: [-1.0, -.2] });
    pose(teen, { x: X - .2, z: -1.0, ry: -.2, e: 'joy', armL: [-1.0, .25], armR: [-1.0, -.25] });
    dough.visible = true; dough.position.set(X - .7, 1.28, -.3);
    camAt(V(X - .5, 2.4, 3.2), V(X - .8, 1.8, -.8), 40);
  } else {
    crowd(0); bkLight.intensity = 10; bkLight2.intensity = 0;
    pose(old, { x: X - 1.0, z: -1.0, ry: .2, e: 'sad', tear: true, hx: .35, lean: .1 });
    camAt(V(X + .5, 2.2, 2.2), V(X - 1.0, 2.0, -1), 36);
  }
};
SH[14] = (u, T) => { // too proud to enter; every night I give back
  md('night'); onBag();
  sit(old, { e: 'smile', hy: -.15 }); hold(old, 'armR', heldCroissant, 0, -.95, .25);
  pose(baker, { x: -6.9, z: 1.2, ry: Math.PI / 2 + .3, e: 'smile', armL: [-.3, .1] });
  if (u < .5) camAt(V(8.0, 2.6, 5.4), V(-6.6, 2.0, 1.0), 36);
  else camAt(V(-5.2, 2.6, -.6), V(-6.8, 2.5, 1.2), 34);
};
SH[15] = (u, T) => { // kept the secret for years (I grow)
  md('night'); onBag();
  sit(old, { e: 'neutral' }); hold(old, 'armR', heldCroissant, 0, -.95, .25);
  pose(kid, { x: 4.6, z: -2.6, ry: .2, e: 'smile' }); kid.root.scale.setScalar(lerp(.72, .95, ease(u)));
  camAt(V(2.6, 2.2, -5.5), V(5.4, 1.5, 2.6), 42);
};
SH[16] = (u, T) => { // winter: bench empty three nights
  md('night'); onBag(); updSnow(T, V(5, 0, 3)); snowCover.visible = true;
  scene.background = SKY.dark; hemi.color.set(0xa8b8ff);
  const n = Math.min(2, Math.floor(u * 3)); showLabel([LB.s1, LB.s2, LB.s3][n], V(B2.x - .2, 2.6, B2.z), (u * 3 - n));
  camAt(V(lerp(2.2, 2.8, u), 2.3, 3.5), V(6.0, 1.0, 3.5), 50);
};
SH[17] = (u, T) => { // closes shop, searches the whole city
  md('morning'); aimSun(V(0, 0, 0)); updSnow(T, V(cam.position.x, 0, cam.position.z - 5));
  const z = lerp(4, -30, u);
  pose(baker, { x: 2.0, z, ry: Math.PI, walk: T * 11, amt: 1.2, e: 'scared', sweat: 1, lean: .15, hy: Math.sin(T * 2) * .5 });
  camAt(V(3.6, 2.6, z - 6.5), V(2.0, 1.8, z), 42);
};
SH[18] = (u, T) => { // found him at the hospital, alone
  md('hosp'); const X = HX;
  pose(old, { x: X - 1.5, y: 1.0, z: -2.1, ry: 0, e: u > .5 ? 'smile' : 'sad', blink: u < .4 }); old.root.rotation.x = -Math.PI / 2; old.root.scale.setScalar(.85); old.root.position.set(X - 1.5, 1.2, -.3); old.patch.visible = false;
  pose(baker, { x: lerp(X + 3.0, X + .8, ease(u * 1.6)), z: lerp(2.0, -.6, ease(u * 1.6)), ry: -Math.PI / 2 - .3, walk: T * 7, amt: u < .6 ? 1 : 0, e: u > .5 ? 'smile' : 'scared' });
  camAt(V(X - 1.5, 3.6, 2.6), V(X - 1.5, 1.4, -1.6), 44);
};
SH[19] = (u, T) => { // a month later, a new name on the window
  md('day'); aimSun(V(-7, 0, 0));
  newSign.visible = true; const k = ease(clamp((u - .25) / .5)); newSign.scale.set(Math.max(.001, k), 1, 1);
  showLabel(LB.m, V(-5.5, 5.0, 0), u / .8);
  camAt(V(lerp(-1.2, -1.8, u), 3.0, lerp(2.9, 2.5, u)), V(-7.3, 3.5, 0), 50);
};
SH[20] = (u, T) => { // Lucien was the old man
  md('day'); aimSun(V(-7, 0, 0)); newSign.visible = true;
  old.patch.visible = false; old.apr.visible = true;
  if (u < .4) camAt(V(-1.8, 3.0, 2.5), V(-7.3, 3.5, 0), 50);
  else { pose(old, { x: -6.4, z: .9, ry: 'cam', e: 'joy' }); camAt(V(-3.6, 2.6, 2.6), V(-6.4, 2.4, .9), 34); }
};
SH[21] = (u, T) => { // behind the counter, giving change
  md('bakery'); const X = BX; crowd(12); old.patch.visible = false; old.apr.visible = true;
  pose(old, { x: X - 1.0, z: -1.1, ry: .2, e: 'happy', armR: [-1.35, -.15], mouth: talk(T) * .5 });
  pose(baker, { x: X - 2.4, z: -1.1, ry: .4, e: 'smile', armL: [-.5, .4] });
  pose(EX[5], { x: X - .2, z: 1.5, ry: Math.PI + .5, e: 'smile', armL: [-1.2, .2] });
  coins.visible = true; coins.position.copy(V(X - .8, 1.3, .2)).lerp(wp(old, 'armR', 0, -.95, .12), 1 - ease(clamp((u - .3) * 2)));
  camAt(V(X - 3.2, 2.4, 3.6), V(X - 1.0, 1.9, -.6), 40);
};
SH[22] = (u, T) => { // still a croissant on the bench every night
  md('night'); onBag();
  const v = ease(u); camAt(V(lerp(2.0, 3.6, v), lerp(3.0, 1.6, v), lerp(9, 5.4, v)), V(B2.x, 1.0, B2.z - .4), 40);
};
SH[23] = (u, T) => { // for the next one who needs it
  md('night');
  const k = ease(clamp(u * 1.6));
  if (u < .55) onBag();
  pose(stranger, { x: 5.0, z: lerp(10, 4.3, k), ry: u < .6 ? Math.PI : -Math.PI / 2, walk: T * 6, amt: u < .6 ? .8 : 0, e: u > .6 ? 'surprised' : 'sad', armR: u > .55 ? [-1.0, -.1] : [0, 0] });
  if (u > .55) hold(stranger, 'armR', bag, 0, -.95, .1);
  pose(old, { x: -6.8, z: .4, ry: Math.PI / 2 + .3, e: 'smile', armR: [-2.6 + Math.sin(T * 8) * .3, -.3] }); old.patch.visible = false; old.apr.visible = true;
  pose(baker, { x: -6.8, z: 1.6, ry: Math.PI / 2 + .4, e: 'smile', armL: [-2.6 + Math.sin(T * 8 + 1) * .3, .3] });
  camAt(V(1.6, 2.6, -3.5), V(5.2, 1.6, 3.4), 44);
};

// ---------- captions & render ----------
function caption(T) {
  let wi = -1; for (let i = 0; i < WORDS.length; i++) if (T >= WORDS[i].t) wi = i; if (wi < 0) return;
  const w = WORDS[wi]; const nt = wi + 1 < WORDS.length ? WORDS[wi + 1].t : w.t + 1.2; if (T > Math.max(nt, w.t + .5) + .6) return;
  const age = T - w.t; const sc = age < .07 ? lerp(.65, 1.12, age / .07) : age < .14 ? lerp(1.12, 1, (age - .07) / .07) : 1;
  octx.save(); octx.translate(W / 2, H * .66); octx.scale(sc, sc);
  let fs = 124; octx.font = `${fs}px Lucky`; while (octx.measureText(w.w).width > W * .86) { fs -= 6; octx.font = `${fs}px Lucky`; }
  octx.textAlign = 'center'; octx.textBaseline = 'middle'; octx.lineJoin = 'round';
  octx.shadowColor = 'rgba(0,0,0,.45)'; octx.shadowOffsetY = 8; octx.shadowBlur = 6; octx.lineWidth = 20; octx.strokeStyle = '#111'; octx.strokeText(w.w, 0, 0);
  octx.shadowColor = 'transparent'; octx.fillStyle = /^\d+$/.test(w.w) ? '#7dffb0' : '#ffe14d'; octx.fillText(w.w, 0, 0);
  octx.restore();
}
window.render = (f) => {
  const T = f / SPEC.fps; TT = T;
  let i = 0; for (let k = 0; k < STARTS.length; k++) if (T >= STARTS[k]) i = k;
  const s0 = STARTS[i], s1 = i + 1 < STARTS.length ? STARTS[i + 1] : SPEC.dur; const u = clamp((T - s0) / (s1 - s0));
  for (let r = 0; r < 2; r++) { reset(); reset3(); SH[i](u, T); }
  renderer.render(scene, cam);
  octx.filter = FX.sepia ? 'sepia(.75) contrast(1.05) brightness(1.05)' : 'none';
  octx.drawImage(glc, 0, 0); octx.filter = 'none';
  const g = octx.createRadialGradient(W / 2, H / 2, H * .3, W / 2, H / 2, H * .75); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, `rgba(0,0,0,${.28 + (FX.sepia ? .25 : 0)})`); octx.fillStyle = g; octx.fillRect(0, 0, W, H);
  const fi = 1 - clamp(T / .4); const fo = clamp((T - (SPEC.dur - .9)) / .9); const fa = Math.max(fi, fo); if (fa > 0) { octx.fillStyle = `rgba(0,0,0,${fa})`; octx.fillRect(0, 0, W, H); }
  caption(T);
  return out.toDataURL('image/jpeg', .93);
};
window.READY = true;
