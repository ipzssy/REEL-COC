// Corps humain 3D stylisé, fait de formes simples (une par muscle), à faire tourner à 360° et à toucher.
import * as THREE from "./vendor/three.module.min.js";

const BACK = new Set(["trap", "lat", "low", "glute", "ham", "calf", "tri"]); // muscles que l'on voit surtout de dos

export function createAnatomy({ onPick }) {
  const wrap = document.createElement("div"); wrap.className = "anat-wrap";
  const canvas = document.createElement("canvas"); wrap.appendChild(canvas);
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: "low-power" });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  const scene = new THREE.Scene(), cam = new THREE.PerspectiveCamera(32, 1, 0.1, 50);
  scene.add(new THREE.HemisphereLight(0xffffff, 0x3a3560, 1.25));
  const key = new THREE.DirectionalLight(0xffffff, 1.6); key.position.set(2, 3, 4); scene.add(key);
  const rim = new THREE.DirectionalLight(0x9aa6ff, 0.9); rim.position.set(-3, 2, -3); scene.add(rim);
  const body = new THREE.Group(); scene.add(body);

  const pal = { base: new THREE.Color("#8d93ab"), recent: new THREE.Color("#e3a63a"), sel: new THREE.Color("#a78bfa"), neutral: new THREE.Color("#2b2940") };
  const mats = {}, groups = {}, parts = [];
  const matOf = (k) => (mats[k] = mats[k] || new THREE.MeshStandardMaterial({ color: pal.base, roughness: 0.5, metalness: 0.05, emissive: 0x000000 }));
  const neutralMat = new THREE.MeshStandardMaterial({ color: pal.neutral, roughness: 0.75 });
  const sph = new THREE.SphereGeometry(1, 28, 20);
  const add = (geo, mat, x, y, z, o = {}) => {
    const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); if (o.s) m.scale.set(...o.s); if (o.rz) m.rotation.z = o.rz; if (o.rx) m.rotation.x = o.rx; body.add(m); parts.push(m); return m;
  };
  const ell = (k, rx, ry, rz, x, y, z, o = {}) => { const m = add(sph, k ? matOf(k) : neutralMat, x, y, z, { ...o, s: [rx, ry, rz] }); if (k) { m.userData.key = k; (groups[k] = groups[k] || []).push(m); } return m; };
  const cap = (k, r, len, x, y, z, o = {}) => { const m = add(new THREE.CapsuleGeometry(r, len, 8, 18), k ? matOf(k) : neutralMat, x, y, z, o); if (k) { m.userData.key = k; (groups[k] = groups[k] || []).push(m); } return m; };

  for (const sd of [-1, 1]) {
    // gabarit neutre (os, tronc, bassin, extrémités)
    cap(null, 0.036, 0.2, sd * 0.255, 1.2, 0, { rz: sd * 0.05 }); cap(null, 0.032, 0.2, sd * 0.275, 0.93, 0); ell(null, 0.03, 0.06, 0.022, sd * 0.28, 0.76, 0);
    cap(null, 0.06, 0.3, sd * 0.095, 0.62, 0); cap(null, 0.04, 0.2, sd * 0.09, 0.26, 0.005); ell(null, 0.042, 0.03, 0.095, sd * 0.09, 0.03, 0.045);
    // épaules, dos, bras
    ell("delt", 0.075, 0.09, 0.08, sd * 0.225, 1.4, 0);
    ell("trap", 0.12, 0.065, 0.045, sd * 0.085, 1.47, -0.06, { rz: -sd * 0.28 });
    ell("lat", 0.1, 0.16, 0.042, sd * 0.125, 1.2, -0.078, { rz: sd * 0.14 });
    ell("low", 0.1, 0.075, 0.036, sd * 0.06, 1.02, -0.075);
    cap("bi", 0.043, 0.14, sd * 0.262, 1.22, 0.022, { rz: sd * 0.05 }); cap("tri", 0.044, 0.15, sd * 0.262, 1.22, -0.026, { rz: sd * 0.05 });
    cap("fore", 0.038, 0.17, sd * 0.285, 0.94, 0.0);
    // poitrine, ventre
    ell("pec", 0.1, 0.078, 0.048, sd * 0.1, 1.31, 0.068);
    for (const y of [1.2, 1.12, 1.04]) ell("abs", 0.046, 0.034, 0.03, sd * 0.05, y, 0.078);
    // jambes
    ell("glute", 0.098, 0.1, 0.09, sd * 0.085, 0.9, -0.06);
    cap("quad", 0.072, 0.3, sd * 0.098, 0.62, 0.022); cap("ham", 0.068, 0.3, sd * 0.098, 0.62, -0.03);
    ell("calf", 0.055, 0.14, 0.06, sd * 0.09, 0.3, -0.026);
  }
  ell(null, 0.17, 0.36, 0.088, 0, 1.15, 0); ell(null, 0.165, 0.1, 0.09, 0, 0.94, 0); ell(null, 0.115, 0.115, 0.115, 0, 1.69, 0.005); cap(null, 0.05, 0.08, 0, 1.56, 0);

  let selected = null, status = {}, rotY = 0.5, rotX = 0.08, dist = 3.7, target = null, auto = true, vel = 0, dirty = true, running = false, raf = 0;
  const target0 = new THREE.Vector3(0, 0.95, 0);
  function paint() {
    for (const k in mats) {
      const m = mats[k], sel = selected === k;
      m.color.copy(sel ? pal.sel : status[k] === "y" ? pal.recent : pal.base); m.emissive.copy(sel ? pal.sel : new THREE.Color(0)); m.emissiveIntensity = sel ? 0.45 : 0;
      m.opacity = selected && !sel ? 0.5 : 1; m.transparent = !!(selected && !sel);
    }
    dirty = true;
  }
  function size() {
    const w = wrap.clientWidth || 320, h = wrap.clientHeight || 400; renderer.setSize(w, h, false); cam.aspect = w / h; cam.updateProjectionMatrix(); dirty = true;
  }
  function frame() {
    raf = 0; if (!running) return;
    if (!wrap.isConnected) { running = false; return; }
    if (target !== null) { let d = target - rotY; d = Math.atan2(Math.sin(d), Math.cos(d)); rotY += d * 0.16; if (Math.abs(d) < 0.002) target = null; dirty = true; }
    else if (Math.abs(vel) > 0.0004) { rotY += vel; vel *= 0.94; dirty = true; }
    else if (auto && !down) { rotY += 0.006; dirty = true; }
    if (dirty) {
      body.rotation.set(rotX, rotY, 0); cam.position.set(0, 1.0 + rotX * 0.2, dist); cam.lookAt(target0); renderer.render(scene, cam); dirty = false;
    }
    raf = requestAnimationFrame(frame);
  }
  const start = () => { if (running && raf) return; running = true; size(); if (!raf) raf = requestAnimationFrame(frame); };
  new ResizeObserver(() => size()).observe(wrap);

  // doigts / souris : glisser = tourner, pincer ou molette = zoom, toucher = choisir un muscle
  const ptrs = new Map(); let down = false, moved = 0, t0 = 0, pinch = 0;
  const ray = new THREE.Raycaster(), ndc = new THREE.Vector2();
  canvas.style.touchAction = "none";
  canvas.addEventListener("pointerdown", (e) => { canvas.setPointerCapture(e.pointerId); ptrs.set(e.pointerId, { x: e.clientX, y: e.clientY }); down = true; auto = false; moved = 0; t0 = performance.now(); vel = 0; target = null; if (ptrs.size === 2) { const [a, b] = [...ptrs.values()]; pinch = Math.hypot(a.x - b.x, a.y - b.y); } });
  canvas.addEventListener("pointermove", (e) => {
    const p = ptrs.get(e.pointerId); if (!p) return;
    if (ptrs.size === 2) { p.x = e.clientX; p.y = e.clientY; const [a, b] = [...ptrs.values()], d = Math.hypot(a.x - b.x, a.y - b.y); if (pinch) dist = Math.min(7, Math.max(2.4, dist * (pinch / d))); pinch = d; moved = 99; dirty = true; return; }
    const dx = e.clientX - p.x, dy = e.clientY - p.y; p.x = e.clientX; p.y = e.clientY; moved += Math.abs(dx) + Math.abs(dy);
    rotY += dx * 0.011; vel = dx * 0.011; rotX = Math.max(-0.35, Math.min(0.5, rotX + dy * 0.004)); dirty = true;
  });
  const up = (e) => {
    const had = ptrs.delete(e.pointerId); if (!had) return; if (!ptrs.size) { down = false; pinch = 0; }
    if (e.type === "pointerup" && moved < 8 && performance.now() - t0 < 500) pick(e.clientX, e.clientY);
  };
  canvas.addEventListener("pointerup", up); canvas.addEventListener("pointercancel", up);
  canvas.addEventListener("wheel", (e) => { e.preventDefault(); dist = Math.min(7, Math.max(2.4, dist * (1 + e.deltaY * 0.001))); dirty = true; }, { passive: false });
  function pick(cx, cy) {
    const r = canvas.getBoundingClientRect(); ndc.set(((cx - r.left) / r.width) * 2 - 1, -((cy - r.top) / r.height) * 2 + 1); body.updateMatrixWorld(); cam.updateMatrixWorld(); ray.setFromCamera(ndc, cam);
    const hit = ray.intersectObjects(parts, false)[0]; const k = hit?.object.userData.key; if (k) onPick(k);
  }
  return {
    el: wrap, start, stop() { running = false; },
    set(k, st) { selected = k; status = st || {}; paint(); },
    focus(k) { target = BACK.has(k) ? Math.PI : 0; auto = false; dirty = true; },
    spin(on) { auto = on; },
    setColors(sel) { if (sel) pal.sel.set(sel); paint(); },
    get auto() { return auto; },
    snapshot() { body.rotation.set(rotX, rotY, 0); cam.position.set(0, 1.0, dist); cam.lookAt(target0); renderer.render(scene, cam); return canvas.toDataURL("image/png"); },
  };
}
