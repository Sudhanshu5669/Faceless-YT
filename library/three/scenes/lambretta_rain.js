// A professional-grade three.js shot: a Lambretta parked in a rain-washed Old Delhi lane at blue hour.
// Hero asset: "Lambretta" by Antonio_Adams (Sketchfab, CC-BY-4.0; credit in godot/assets/sketchfab_lambretta/LICENSE.txt
// and in any video description). Everything else is built here: plaster facades with grime, shop shutters, a
// Devanagari sign, a tangle of overhead cables, a sodium lamp lighting the rain, a tube light, mirror puddles
// (planar reflection), rain streaks and splashes on the GPU, image-based light from a built "blue hour" environment,
// AO, bloom, depth of field. Camera: a slow low dolly arcing in on the scooter.
//
//   python pipeline/tf.py three still lambretta_rain --times 0,4,7.9
//   python pipeline/tf.py three render lambretta_rain

import { Reflector } from "three/addons/objects/Reflector.js";

export const meta = {
  look: { base: "filmic", tone: "agx", exposure: 1.25,
          ao: { radius: 0.45, intensity: 1.0 },
          bloom: { strength: 0.55, radius: 0.55, threshold: 0.7 },
          dof: { focus: 3.0, aperture: 0.0026, maxblur: 0.007 },
          grade: { saturation: 1.12, contrast: 1.06, lift: [0.0, 0.012, 0.03], gain: [1.02, 0.99, 0.95], vignette: 0.38, grain: 0.028 } },
  seconds: 8,
  description: "Lambretta in a rain-washed Old Delhi lane at blue hour: wet reflections, sodium lamp in the rain, shallow focus",
};

const HERO = [0.35, 0, -1.7];          // where the scooter stands
const LAMP = [-2.15, 4.6, -5.2];       // sodium lamp on a wall bracket
const LANE = 2.6;                      // half width of the lane (wall line)
let rainU, splashU, hero;

// ---------------------------------------------------------------- procedural textures (seeded)

function canvasTex(THREE, w, h, draw, { srgb = true, repeat = [1, 1] } = {}) {
  const cv = document.createElement("canvas");
  cv.width = w; cv.height = h;
  draw(cv.getContext("2d"), w, h);
  const t = new THREE.CanvasTexture(cv);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace;
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.repeat.set(...repeat);
  t.anisotropy = 8;
  return t;
}

function plaster(THREE, R, base) {
  // lime-washed plaster: mottled paint, darker plinth splash, rain streaks from the top, flaking patches
  return canvasTex(THREE, 512, 512, (g, w, h) => {
    g.fillStyle = base; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 900; i++) {
      g.fillStyle = `rgba(${R.chance(0.5) ? "255,255,240" : "40,30,20"},${R.range(0.02, 0.07)})`;
      const r = R.range(6, 40); g.beginPath(); g.arc(R.range(0, w), R.range(0, h), r, 0, 7); g.fill();
    }
    for (let i = 0; i < 70; i++) {                                    // rain streaks
      const x = R.range(0, w), len = R.range(60, 380), wd = R.range(2, 9);
      const grd = g.createLinearGradient(0, 0, 0, len);
      grd.addColorStop(0, "rgba(30,25,20,0.35)"); grd.addColorStop(1, "rgba(30,25,20,0)");
      g.fillStyle = grd; g.fillRect(x, 0, wd, len);
    }
    for (let i = 0; i < 14; i++) {                                    // flaked paint showing brick
      g.fillStyle = `rgba(150,82,58,${R.range(0.35, 0.7)})`;
      g.beginPath(); const cx = R.range(0, w), cy = R.range(0, h);
      for (let k = 0; k < 7; k++) g.lineTo(cx + R.range(-28, 28), cy + R.range(-18, 18));
      g.fill();
    }
    const grd = g.createLinearGradient(0, h * 0.82, 0, h);            // splash-back grime at the foot
    grd.addColorStop(0, "rgba(25,20,15,0)"); grd.addColorStop(1, "rgba(25,20,15,0.6)");
    g.fillStyle = grd; g.fillRect(0, h * 0.82, w, h * 0.18);
  });
}

function shutter(THREE, R) {
  return canvasTex(THREE, 256, 256, (g, w, h) => {
    for (let y = 0; y < h; y += 8) {
      const v = 120 + (y % 16 ? 25 : -20);
      g.fillStyle = `rgb(${v},${v + 4},${v + 8})`; g.fillRect(0, y, w, 8);
    }
    for (let i = 0; i < 40; i++) { g.fillStyle = `rgba(110,60,30,${R.range(0.1, 0.4)})`; g.fillRect(R.range(0, w), R.range(0, h), R.range(4, 30), R.range(3, 20)); }
    g.fillStyle = "rgba(200,40,40,0.8)"; g.font = "bold 40px 'Nirmala UI', sans-serif"; g.fillText("॥ शुभ ॥", 60, 140);
  });
}

function asphalt(THREE, R) {
  // colour (wet dark asphalt with repair patches), roughness (wet sheen), alpha (puddles cut through to the mirror)
  const patches = Array.from({ length: 16 }, () => [R.range(0, 1), R.range(0, 1), R.range(0.05, 0.16), R.range(0.04, 0.12)]);
  const puddles = Array.from({ length: 22 }, () => [R.range(0.05, 0.95), R.range(0, 1), R.range(0.03, 0.12), R.range(0.02, 0.07)]);
  const rep = [1.6, 10];
  const map = canvasTex(THREE, 512, 1024, (g, w, h) => {
    g.fillStyle = "#2b2b2e"; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 9000; i++) { const v = R.int(20, 70); g.fillStyle = `rgb(${v},${v},${v + 3})`; g.fillRect(R.range(0, w), R.range(0, h), 2, 2); }
    for (const [x, y, a, b] of patches) { g.fillStyle = "rgba(15,15,17,0.55)"; g.fillRect(x * w, y * h, a * w, b * h); }
    g.strokeStyle = "rgba(10,10,10,0.7)"; g.lineWidth = 2;
    for (let i = 0; i < 18; i++) { g.beginPath(); let x = R.range(0, w), y = R.range(0, h); g.moveTo(x, y); for (let k = 0; k < 6; k++) { x += R.range(-25, 25); y += R.range(5, 40); g.lineTo(x, y); } g.stroke(); }
  }, { repeat: rep });
  const rough = canvasTex(THREE, 256, 512, (g, w, h) => {
    g.fillStyle = "rgb(105,105,105)"; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 400; i++) { const v = R.int(60, 150); g.fillStyle = `rgba(${v},${v},${v},0.5)`; g.beginPath(); g.arc(R.range(0, w), R.range(0, h), R.range(3, 18), 0, 7); g.fill(); }
  }, { srgb: false, repeat: rep });
  const alpha = canvasTex(THREE, 256, 512, (g, w, h) => {
    g.fillStyle = "#fff"; g.fillRect(0, 0, w, h);
    g.filter = "blur(4px)";
    for (const [x, y, a, b] of puddles) { g.fillStyle = "#000"; g.beginPath(); g.ellipse(x * w, y * h, a * w, b * h, R.range(0, 3), 0, 7); g.fill(); }
  }, { srgb: false, repeat: rep });
  return { map, rough, alpha };
}

function sign(THREE) {
  return canvasTex(THREE, 1024, 256, (g, w, h) => {
    const grd = g.createLinearGradient(0, 0, 0, h); grd.addColorStop(0, "#c81d25"); grd.addColorStop(1, "#8e1118");
    g.fillStyle = grd; g.fillRect(0, 0, w, h);
    g.strokeStyle = "#f4d35e"; g.lineWidth = 10; g.strokeRect(12, 12, w - 24, h - 24);
    g.fillStyle = "#fff6d8"; g.textAlign = "center";
    g.font = "bold 92px 'Nirmala UI', sans-serif"; g.fillText("शर्मा जनरल स्टोर", w / 2, 118);
    g.font = "bold 50px 'Arial', sans-serif"; g.fillText("SHARMA GENERAL STORE  •  Est. 1974", w / 2, 200);
  });
}

// ---------------------------------------------------------------- the set

export async function setup(tf) {
  const { THREE } = tf;
  const R = tf.rng("lane");
  const r = tf.renderer;
  r.shadowMap.type = THREE.PCFSoftShadowMap;
  tf.backdrop("#0b1630", "#2c4c6e");
  tf.fog("#1d2c44", 0.05);

  // ---- image-based light: a built blue-hour environment (sky above, dark walls, warm shop glows, the lamp)
  const env = new THREE.Scene();
  const envMat = (c, k = 1) => new THREE.MeshBasicMaterial({ color: new THREE.Color(c).multiplyScalar(k), side: THREE.BackSide });
  env.add(new THREE.Mesh(new THREE.SphereGeometry(50, 32, 16), envMat("#22385a", 1.0)));
  const glow = (c, k, at, s) => { const m = new THREE.Mesh(new THREE.PlaneGeometry(...s), new THREE.MeshBasicMaterial({ color: new THREE.Color(c).multiplyScalar(k), side: THREE.DoubleSide })); m.position.set(...at); m.lookAt(0, 1, 0); env.add(m); };
  glow("#4f78b0", 1.6, [0, 30, -10], [40, 18]);             // open sky strip above the lane
  glow("#ff9a3c", 6, [-6, 6, -8], [3, 2]);                  // the sodium lamp
  glow("#fff1d6", 3, [6, 2, -4], [6, 1.5]);                 // shop tube light
  glow("#ffb070", 2, [-6, 3, 6], [5, 3]);                   // warm windows behind the camera
  const pmrem = new THREE.PMREMGenerator(r);
  tf.scene.environment = pmrem.fromScene(env, 0.035).texture;
  tf.scene.environmentIntensity = 0.55;

  // ---- light: faint moon/sky key, the sodium lamp (shadows), the tube light from the open shop
  tf.sky({ top: "#3a5a88", ground: "#1a140f", intensity: 0.25 });
  const moon = tf.sun({ azimuth: 200, elevation: 55, color: "#8fb0ff", intensity: 0.35, target: HERO, shadow: 6, mapSize: 2048 });
  moon.shadow.bias = -0.0002;
  const lamp = new THREE.SpotLight(new THREE.Color("#ff9440"), 220, 22, THREE.MathUtils.degToRad(48), 0.55, 1.6);
  lamp.position.set(...LAMP); lamp.target.position.set(LAMP[0] + 2.2, 0, LAMP[2] + 1.6);
  lamp.castShadow = true; lamp.shadow.mapSize.set(2048, 2048); lamp.shadow.bias = -0.0003; lamp.shadow.radius = 4;
  tf.add(lamp, lamp.target);
  const tube = new THREE.PointLight(new THREE.Color("#dff2ff"), 18, 7, 1.6);
  tube.position.set(LANE + 0.7, 2.5, -3.6);
  tf.add(tube);
  const rim = new THREE.PointLight(new THREE.Color("#ffb066"), 10, 9, 1.8);   // warm back-rim from a doorway behind the scooter
  rim.position.set(-0.8, 1.6, -4.5);
  tf.add(rim);

  // lamp head, bracket and halo
  tf.box([0.9, 0.06, 0.06], { color: "#222", metal: 0.7, at: [LAMP[0] - 0.4, LAMP[1] + 0.2, LAMP[2]] });
  tf.box([0.42, 0.12, 0.26], { color: "#2a2a2a", metal: 0.6, at: [LAMP[0], LAMP[1] + 0.12, LAMP[2]] });
  tf.box([0.34, 0.04, 0.2], { color: "#ffb060", emissive: "#ff9440", emissiveIntensity: 9, at: [LAMP[0], LAMP[1] + 0.04, LAMP[2]] });
  const haloTex = canvasTex(THREE, 128, 128, (g) => { const grd = g.createRadialGradient(64, 64, 0, 64, 64, 64); grd.addColorStop(0, "rgba(255,170,90,0.9)"); grd.addColorStop(0.3, "rgba(255,140,60,0.25)"); grd.addColorStop(1, "rgba(255,120,40,0)"); g.fillStyle = grd; g.fillRect(0, 0, 128, 128); });
  const halo = new THREE.Sprite(new THREE.SpriteMaterial({ map: haloTex, blending: THREE.AdditiveBlending, depthWrite: false, transparent: true }));
  halo.position.set(LAMP[0], LAMP[1] - 0.05, LAMP[2]); halo.scale.set(2.4, 2.4, 1);
  tf.add(halo);
  tf.shaft({ from: [LAMP[0], LAMP[1] - 0.05, LAMP[2]], to: [LAMP[0] + 1.6, 0, LAMP[2] + 1.2], r0: 0.18, r1: 2.0, color: "#ffad66", intensity: 0.32, flicker: 0.05 });

  // ---- the street: a mirror under wet asphalt with puddle holes
  const mirror = new Reflector(new THREE.PlaneGeometry(LANE * 2 + 0.4, 50), {
    textureWidth: Math.round(tf.size[0] * 0.6), textureHeight: Math.round(tf.size[1] * 0.6), color: 0x8a8f99, clipBias: 0.002 });
  mirror.rotation.x = -Math.PI / 2; mirror.position.set(0, 0.0, -12);
  tf.add(mirror);
  const A = asphalt(THREE, tf.rng("asphalt"));
  const road = new THREE.Mesh(new THREE.PlaneGeometry(LANE * 2 + 0.4, 50), new THREE.MeshStandardMaterial({
    map: A.map, roughnessMap: A.rough, roughness: 0.55, metalness: 0.0, alphaMap: A.alpha, transparent: true, envMapIntensity: 1.4 }));
  road.rotation.x = -Math.PI / 2; road.position.set(0, 0.004, -12); road.receiveShadow = true;
  tf.add(road);
  // kerb / open drain along both walls
  for (const s of [-1, 1]) tf.box([0.35, 0.12, 50], { color: "#5d5a55", rough: 0.7, at: [s * (LANE - 0.17), 0.06, -12] });

  // ---- facades: Old Delhi houses on both sides, setbacks, floors of windows, balconies, AC units
  const palette = ["#6fa5a0", "#d8b26a", "#c98b8b", "#e4dccb", "#8fb3c9", "#b7c48d", "#d99a5b"];
  const texCache = palette.map((c) => plaster(THREE, tf.rng("plaster" + c), c));
  const darkWin = tf.mat("#120f0d", { rough: 0.9 });
  const frame = tf.mat("#3b2a1e", { rough: 0.7 });
  const iron = tf.mat("#1c1c1c", { rough: 0.5, metal: 0.6 });
  for (const s of [-1, 1]) {
    let z = 4;
    while (z > -34) {
      const len = R.range(3.4, 6), h = R.range(7.5, 13), back = R.range(0, 0.35);
      const tex = texCache[R.int(0, palette.length - 1)].clone();
      tex.needsUpdate = true; tex.repeat.set(len / 4, h / 4);
      const m = new THREE.MeshStandardMaterial({ map: tex, roughness: 0.92 });
      const x = s * (LANE + back + 2);
      const open = s === 1 && z < -1.5 && z > -6;                       // the one shop still open in the rain
      const y0 = open ? 2.9 : 0;                                        // an open shop: hollow ground floor
      const b = new THREE.Mesh(new THREE.BoxGeometry(4, h - y0, len), m);
      b.position.set(x, y0 + (h - y0) / 2, z - len / 2); b.castShadow = true; b.receiveShadow = true;
      tf.add(b);
      const face = s * (LANE + back);                                   // inner facade plane
      for (let f = 1; f * 3.1 < h - 1.5; f++) {                         // upper floors
        const y = f * 3.1 + 0.9;
        const n = len > 4.5 ? 2 : 1;
        for (let k = 0; k < n; k++) {
          const wz = z - len * (k + 1) / (n + 1);
          const lit = R.chance(0.35);
          tf.box([0.12, 1.4, 0.95], { mat: lit ? tf.mat("#ffcf8a", { emissive: R.pick(["#ff9e4d", "#ffd08a", "#9fd3ff"]), emissiveIntensity: R.range(1.2, 3) }) : darkWin, at: [face + s * 0.02, y, wz], shadow: false });
          tf.box([0.06, 1.56, 0.1], { mat: frame, at: [face - s * 0.04, y, wz - 0.52] });
          tf.box([0.06, 1.56, 0.1], { mat: frame, at: [face - s * 0.04, y, wz + 0.52] });
          tf.box([0.18, 0.08, 1.15], { mat: frame, at: [face - s * 0.06, y + 0.8, wz] });  // chajja (sunshade)
          if (R.chance(0.3)) tf.box([0.5, 0.45, 0.75], { color: "#d9d6cf", rough: 0.6, at: [face - s * 0.27, y - 0.95, wz + 0.2] }); // AC unit
        }
        if (R.chance(0.45)) {                                           // balcony with railing
          const bz = z - len / 2;
          tf.box([0.9, 0.12, Math.min(2.6, len - 0.6)], { color: "#9a958c", at: [face - s * 0.45, y - 0.85, bz] });
          for (let k = 0; k < 9; k++) tf.box([0.03, 0.9, 0.03], { mat: iron, at: [face - s * 0.88, y - 0.35, bz - 1.1 + k * 0.275] });
          tf.box([0.04, 0.04, Math.min(2.6, len - 0.6)], { mat: iron, at: [face - s * 0.88, y + 0.1, bz] });
        }
      }
      // ground floor: a rolled-down shop shutter, or the open shop with its tube light
      if (open) {
        const zc = z - len / 2, room = tf.mat("#e9e3d2", { rough: 0.9 });
        tf.box([0.1, 2.9, len], { mat: room, at: [face + s * 2.4, 1.45, zc] });                       // back wall
        for (const e of [z - 0.05, z - len + 0.05]) tf.box([2.4, 2.9, 0.1], { mat: room, at: [face + s * 1.2, 1.45, e] });  // side walls
        tf.box([2.4, 0.1, len], { color: "#5a4a3a", at: [face + s * 1.2, 0.05, zc] });                // floor
        tf.box([0.06, 0.05, 1.2], { color: "#fff", emissive: "#e8f6ff", emissiveIntensity: 14, at: [face + s * 0.6, 2.75, zc] });  // tube light
        for (let k = 0; k < 4; k++) tf.box([0.35, 0.04, len - 1], { color: "#6b4a2c", at: [face + s * 2.15, 0.5 + k * 0.55, zc] });  // shelves
        for (let k = 0; k < 40; k++) tf.box([0.2, R.range(0.15, 0.32), 0.16], { color: R.pick(["#e63946", "#f1c40f", "#2a9d8f", "#3d5a80", "#f4a261", "#ffffff"]), at: [face + s * 2.15, 0.62 + (k % 4) * 0.55 + 0.08, z - 0.7 - Math.floor(k / 4) * ((len - 1.4) / 10)] });
        tf.box([0.6, 0.9, len * 0.5], { color: "#7a5a3a", at: [face + s * 0.7, 0.45, zc + len * 0.15] });  // counter
        for (let k = 0; k < 5; k++) tf.box([0.3, 0.02, 0.03], { color: "#d4c9a8", at: [face + s * 0.45, 2.3 - k * 0.12, zc - len * 0.3] });  // hanging sachets strip
        const sg = new THREE.Mesh(new THREE.PlaneGeometry(len - 0.4, (len - 0.4) / 4), new THREE.MeshStandardMaterial({ map: sign(THREE), roughness: 0.5, emissive: new THREE.Color("#ffffff"), emissiveMap: sign(THREE), emissiveIntensity: 0.25 }));
        sg.position.set(face - s * 0.05, 3.0, z - len / 2); sg.rotation.y = -s * Math.PI / 2;
        tf.add(sg);
      } else {
        const sh = new THREE.Mesh(new THREE.PlaneGeometry(len - 0.6, 2.5), new THREE.MeshStandardMaterial({ map: shutter(THREE, tf.rng("sh" + z)), roughness: 0.55, metalness: 0.5 }));
        sh.position.set(face - s * 0.01, 1.25, z - len / 2); sh.rotation.y = -s * Math.PI / 2; sh.receiveShadow = true;
        tf.add(sh);
      }
      z -= len;
    }
  }

  // ---- overhead cables: the tangle across and along the lane
  const cableMat = tf.mat("#0d0d0d", { rough: 0.5 });
  for (let i = 0; i < 26; i++) {
    const z0 = R.range(-26, 2), z1 = z0 + R.range(-3, 3), y0 = R.range(4.2, 7.5), y1 = y0 + R.range(-0.8, 0.8);
    const a = new THREE.Vector3(-LANE - 0.1, y0, z0), b = new THREE.Vector3(LANE + 0.1, y1, z1);
    const mid = a.clone().lerp(b, 0.5); mid.y -= R.range(0.3, 1.1);
    tf.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.QuadraticBezierCurve3(a, mid, b), 24, R.range(0.008, 0.018), 5), cableMat));
  }
  for (let i = 0; i < 6; i++) {                                         // bundles running along the wall
    const s = R.chance(0.5) ? -1 : 1, y = R.range(3.6, 6.5);
    const pts = []; for (let k = 0; k <= 8; k++) pts.push(new THREE.Vector3(s * (LANE - 0.15), y - Math.sin(k / 8 * Math.PI * 4) * 0.25, 3 - k * 4));
    tf.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), 64, 0.02, 5), cableMat));
  }

  // ---- the hero: Lambretta (CC-BY Antonio_Adams), made wet
  hero = await tf.load("../../../godot/assets/sketchfab_lambretta/lambretta.glb", { at: HERO, rot: [0, 72, 0] });
  hero.traverse((o) => {
    if (!o.isMesh) return;
    o.material = o.material.clone();
    o.material.roughness = Math.max(0.05, (o.material.roughness ?? 0.5) * 0.65);
    o.material.envMapIntensity = 1.6;
  });

  // ---- rain: streaks on the GPU, brighter where the lamp and the tube light hit them; splashes on the ground
  const N = 7000, RR = tf.rng("rain");
  const off = new Float32Array(N * 4);
  for (let i = 0; i < N; i++) off.set([RR.range(-LANE, LANE), RR.range(0, 9), RR.range(-16, 3), RR.range(0.75, 1.25)], i * 4);
  const rg = new THREE.InstancedBufferGeometry().copy(new THREE.PlaneGeometry(0.006, 0.42));
  rg.instanceCount = N;
  rg.setAttribute("aOff", new THREE.InstancedBufferAttribute(off, 4));
  rainU = { uTime: { value: 0 }, uLamp: { value: new THREE.Vector3(...LAMP) }, uTube: { value: tube.position.clone() } };
  const rain = new THREE.Mesh(rg, new THREE.ShaderMaterial({
    uniforms: rainU, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `uniform float uTime; uniform vec3 uLamp, uTube; attribute vec4 aOff; varying float vB; varying float vV;
      void main() {
        vec3 p = aOff.xyz; p.y = mod(aOff.y - uTime * 9.0 * aOff.w, 9.0); p.x += (9.0 - p.y) * 0.06;
        vec3 wp = p + vec3(position.x, position.y, 0.0) + vec3(0.0, 0.0, 0.0);
        float dl = distance(wp, uLamp), dt = distance(wp, uTube);
        vB = 0.015 + 2.6 / (1.0 + dl * dl * 0.3) + 0.35 / (1.0 + dt * dt * 0.8);
        vV = position.y / 0.42 + 0.5;
        gl_Position = projectionMatrix * viewMatrix * vec4(wp, 1.0);
      }`,
    fragmentShader: `varying float vB; varying float vV; void main() { float a = vV * 0.4 * vB; gl_FragColor = vec4(vec3(1.0, 0.82, 0.62) * a, a); }`,
  }));
  rain.frustumCulled = false; rain.renderOrder = 20;
  tf.add(rain);

  const S = 600, so = new Float32Array(S * 3);
  for (let i = 0; i < S; i++) so.set([RR.range(-LANE + 0.3, LANE - 0.3), RR.range(-12, 2.5), RR.range(0, 1)], i * 3);
  const sgeo = new THREE.InstancedBufferGeometry().copy(new THREE.PlaneGeometry(1, 1).rotateX(-Math.PI / 2));
  sgeo.instanceCount = S;
  sgeo.setAttribute("aS", new THREE.InstancedBufferAttribute(so, 3));
  splashU = { uTime: { value: 0 }, uLamp: rainU.uLamp };
  const splash = new THREE.Mesh(sgeo, new THREE.ShaderMaterial({
    uniforms: splashU, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `uniform float uTime; attribute vec3 aS; varying vec2 vUv; varying float vK; varying float vB; uniform vec3 uLamp;
      void main() { float ph = fract(uTime * 2.2 + aS.z); float r = 0.02 + ph * 0.14; vK = ph; vUv = uv;
        vec3 wp = vec3(aS.x, 0.012, aS.y) + position * r * 2.0;
        float dl = distance(wp, uLamp); vB = 0.15 + 3.0 / (1.0 + dl * dl * 0.25);
        gl_Position = projectionMatrix * viewMatrix * vec4(wp, 1.0); }`,
    fragmentShader: `varying vec2 vUv; varying float vK; varying float vB;
      void main() { float d = length(vUv - 0.5) * 2.0; float ring = smoothstep(0.75, 0.9, d) * smoothstep(1.0, 0.9, d);
        float a = ring * (1.0 - vK) * 0.5 * vB; gl_FragColor = vec4(vec3(1.0, 0.85, 0.7) * a, a); }`,
  }));
  splash.frustumCulled = false;
  tf.add(splash);
  tf.dust({ name: "mist", box: [-LANE, 0.2, -10, LANE, 4, 1], count: 220, color: "#ffc58a", size: 2, rise: 0.02, drift: 0.3, opacity: 0.35 });
}

export function update(tf, t) {
  rainU.uTime.value = t;
  splashU.uTime.value = t;
  // slow low dolly that arcs in on the scooter; focus stays on it
  const k = tf.phase(t, 0, 8, tf.ease.inOut);
  const pos = [tf.lerp(1.9, 1.05, k), tf.lerp(0.5, 0.72, k), tf.lerp(2.7, 2.0, k)];
  const target = [tf.lerp(-0.3, -0.15, k), tf.lerp(1.55, 1.45, k), tf.lerp(-3.2, -3.0, k)];
  tf.persp({ fov: 40, pos, target, near: 0.05, far: 120 });
  const c = tf.camera.position, h = new tf.THREE.Vector3(HERO[0], 0.55, HERO[2]);
  if (tf.passes.dof) tf.passes.dof.uniforms.focus.value = c.distanceTo(h);
}
