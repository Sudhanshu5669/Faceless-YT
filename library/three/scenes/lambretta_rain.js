// A professional-grade three.js shot: a Lambretta parked in a rain-washed Old Delhi lane at blue hour.
//
// Assets (library/three/SOURCES.md): "Lambretta" by Antonio_Adams (Sketchfab, CC-BY-4.0: credit in the video
// description), "Cardboard box" by macriciox and "Garbage Bin & Trash Bags" by Glowbox3D (Fab, CC-BY-4.0), Poly Haven
// CC0 scans (plaster, brick, asphalt, corrugated iron, planks, concrete) and the HDRI cobblestone_street_night
// (fetch: python pipeline/three/fetch_assets.py).
// Built here: houses with real arched window openings, grilles, shutters, lit rooms, chajjas, balconies, drain pipes,
// meters, a cable tangle, exposed brick and rain streaks; the one shop still open; a sodium lamp lighting the rain;
// rain, eave drips, puddle ripples disturbing the reflections; AO, bloom, depth of field, lens aberration, grain.
//
//   python pipeline/tf.py three still lambretta_rain --times 0,4,7.9
//   python pipeline/tf.py three render lambretta_rain

export const meta = {
  look: { base: "filmic", tone: "agx", exposure: 1.15,
          ao: { radius: 0.5, intensity: 1.0 },
          bloom: { strength: 0.5, radius: 0.55, threshold: 0.72 },
          dof: { focus: 3.0, aperture: 0.0024, maxblur: 0.007 },
          grade: { saturation: 1.1, contrast: 1.07, lift: [0.0, 0.012, 0.03], gain: [1.02, 0.99, 0.95],
                   vignette: 0.38, grain: 0.03, aberration: 0.0025 } },
  seconds: 8,
  description: "Lambretta in a rain-washed Old Delhi lane at blue hour: scanned textures, real facades, sodium lamp in the rain, shallow focus",
};

const HERO = [0.35, 0, -1.7];          // where the scooter stands
const LAMP = [-2.1, 4.7, -5.6];        // sodium lamp on a wall bracket (left wall)
const LANE = 2.6;                      // half width of the lane (wall line)
const PH = "../polyhaven/";
let rainU, dripU, shopZ = 0;

// ---------------------------------------------------------------- canvas helpers (seeded)

function canvasTex(THREE, w, h, draw, { srgb = true } = {}) {
  const cv = document.createElement("canvas");
  cv.width = w; cv.height = h;
  draw(cv.getContext("2d"), w, h);
  const t = new THREE.CanvasTexture(cv);
  t.colorSpace = srgb ? THREE.SRGBColorSpace : THREE.NoColorSpace;
  t.anisotropy = 8;
  return t;
}

function blobMask(THREE, R) {          // an irregular patch where plaster has fallen off
  return canvasTex(THREE, 256, 256, (g, w, h) => {
    g.fillStyle = "#000"; g.fillRect(0, 0, w, h);
    g.filter = "blur(3px)"; g.fillStyle = "#fff"; g.beginPath();
    const n = 14;
    for (let i = 0; i <= n; i++) { const a = (i / n) * Math.PI * 2, r = R.range(55, 118); g.lineTo(128 + Math.cos(a) * r, 128 + Math.sin(a) * r * 0.8); }
    g.fill();
  }, { srgb: false });
}

function streakMask(THREE, R) {        // dark rain streaks running down from a ledge
  return canvasTex(THREE, 256, 512, (g, w, h) => {
    g.fillStyle = "#000"; g.fillRect(0, 0, w, h);
    for (let i = 0; i < 26; i++) {
      const x = R.range(0, w), wd = R.range(3, 16), len = R.range(0.3, 1) * h;
      const grd = g.createLinearGradient(0, 0, 0, len);
      grd.addColorStop(0, `rgba(255,255,255,${R.range(0.4, 0.9)})`); grd.addColorStop(1, "rgba(255,255,255,0)");
      g.fillStyle = grd; g.fillRect(x, 0, wd, len);
    }
  }, { srgb: false });
}

function roomTex(THREE, R, warm) {     // what you see through a lit window: wall colour, a curtain, a fan, a tube light
  return canvasTex(THREE, 128, 192, (g, w, h) => {
    const grd = g.createLinearGradient(0, 0, 0, h);
    grd.addColorStop(0, warm ? "#ffd9a0" : "#d8ecff"); grd.addColorStop(1, warm ? "#a8643a" : "#5d7896");
    g.fillStyle = grd; g.fillRect(0, 0, w, h);
    g.fillStyle = warm ? "#fff4dc" : "#ffffff"; g.fillRect(w * 0.2, h * 0.06, w * 0.6, 5);           // tube light
    g.strokeStyle = "rgba(40,30,25,0.8)"; g.lineWidth = 4; g.beginPath();                            // ceiling fan
    g.moveTo(w * 0.5, 0); g.lineTo(w * 0.5, h * 0.18); g.moveTo(w * 0.15, h * 0.2); g.lineTo(w * 0.85, h * 0.16); g.stroke();
    const c = R.pick(["#b0303a", "#3a6ea5", "#d9a520", "#5b8c3a", "#8a3f8f"]);
    g.fillStyle = c; g.globalAlpha = 0.85;                                                           // curtain, half drawn
    const cw = R.range(0.3, 0.6) * w;
    for (let x = 0; x < cw; x += 8) g.fillRect(x, 0, 6, h);
    g.globalAlpha = 1;
  });
}

function signTex(THREE, top, bottom, bg, fg) {
  return canvasTex(THREE, 1024, 256, (g, w, h) => {
    const grd = g.createLinearGradient(0, 0, 0, h); grd.addColorStop(0, bg[0]); grd.addColorStop(1, bg[1]);
    g.fillStyle = grd; g.fillRect(0, 0, w, h);
    g.strokeStyle = fg[1]; g.lineWidth = 10; g.strokeRect(12, 12, w - 24, h - 24);
    g.fillStyle = fg[0]; g.textAlign = "center";
    g.font = "bold 96px 'Nirmala UI', sans-serif"; g.fillText(top, w / 2, 122);
    g.font = "bold 50px Arial, sans-serif"; g.fillText(bottom, w / 2, 205);
  });
}

// ---------------------------------------------------------------- the set

export async function setup(tf) {
  const { THREE } = tf;
  const R = tf.rng("lane");
  tf.renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  tf.backdrop("#0a1530", "#2a4a6c");
  tf.fog("#1c2b43", 0.048);

  // ---- light: the night-street HDRI for ambient light and reflections, then the practicals
  await tf.hdri(PH + "cobblestone_street_night/cobblestone_street_night_2k.hdr", { intensity: 0.22, rotation: 140 });
  tf.sky({ top: "#4a6fa8", ground: "#1a140f", intensity: 0.32 });
  const moon = tf.sun({ azimuth: 200, elevation: 58, color: "#8fb0ff", intensity: 0.45, target: HERO, shadow: 6, mapSize: 2048 });
  moon.shadow.bias = -0.0002;
  const lamp = new THREE.SpotLight(new THREE.Color("#ff9440"), 170, 16, THREE.MathUtils.degToRad(42), 0.6, 1.7);
  lamp.position.set(...LAMP); lamp.target.position.set(LAMP[0] + 2.4, 0, LAMP[2] + 2.2);
  lamp.castShadow = true; lamp.shadow.mapSize.set(2048, 2048); lamp.shadow.bias = -0.0003; lamp.shadow.radius = 4;
  tf.add(lamp, lamp.target);

  // ---- materials: scanned surfaces in real-world scale
  const [asph, brick, iron, planks, conc, plasterA, plasterB] = await Promise.all([
    tf.pbr(PH + "asphalt_02", { tile: 3, rough: 0.26, normal: 0.8, env: 1.8, tint: "#3a3836" }),
    tf.pbr(PH + "brick_4", { tile: 1.2, tint: "#c9a08a" }),
    tf.pbr(PH + "corrugated_iron_02", { tile: 1.6, maps: ["diff", "nor", "rough"], metal: 0.45, tint: "#a7b1b8" }),
    tf.pbr(PH + "weathered_brown_planks", { tile: 1.2, maps: ["diff", "nor", "rough"] }),
    tf.pbr(PH + "cracked_concrete_wall", { tile: 2.5, maps: ["diff", "nor", "rough"], tint: "#8c857a" }),
    tf.pbr(PH + "painted_plaster_wall", { tile: 2.2 }),
    tf.pbr(PH + "white_plaster_02", { tile: 2.2, maps: ["diff", "nor", "rough"] }),
  ]);
  const tints = ["#7fb6ae", "#e0b56c", "#d9959a", "#ece3cf", "#93b8d0", "#bccb8f", "#e3a067", "#c7b3d9"];
  const plaster = (i) => { const m = (i % 2 ? plasterB : plasterA).clone(); m.color.set(tints[i % tints.length]); return m; };
  const shutterPaint = ["#2f6f6a", "#3c5f8c", "#6b3a2a", "#2f5a2f"].map((c) => { const m = planks.clone(); m.color.set(c); return m; });
  // rolling shutters: the corrugation runs across (horizontal slats), not up and down
  const shutterIron = iron.clone();
  for (const k of ["map", "normalMap", "roughnessMap"]) { shutterIron[k] = iron[k].clone(); shutterIron[k].rotation = Math.PI / 2; shutterIron[k].repeat.set(1 / 0.9, 1 / 0.9); shutterIron[k].needsUpdate = true; }
  shutterIron.metalness = 0.3; shutterIron.normalScale.set(0.7, 0.7);
  const ironBar = tf.mat("#1a1a1a", { rough: 0.45, metal: 0.7 });
  const darkRoom = tf.mat("#0e0c0b", { rough: 1 });
  const pvc = tf.mat("#8d8f8c", { rough: 0.45 });

  // ---- the lane: rippled mirror under wet scanned asphalt with puddles cut through it
  tf.puddles({ size: [LANE * 2 + 0.6, 50], at: [0, 0, -12], tint: "#8c919b", rain: 1.0 });
  const puddleMask = canvasTex(THREE, 256, 1024, (g, w, h) => {
    const PR = tf.rng("puddles");
    g.fillStyle = "#fff"; g.fillRect(0, 0, w, h); g.filter = "blur(5px)"; g.fillStyle = "#000";
    for (let i = 0; i < 26; i++) {
      const cx = PR.range(0.1, 0.9) * w, cy = PR.range(0, 1) * h, big = PR.range(0.6, 1.6);
      for (let j = 0; j < 6; j++) { g.beginPath(); g.ellipse(cx + PR.range(-0.08, 0.08) * w * big, cy + PR.range(-0.02, 0.02) * h * big, PR.range(0.03, 0.09) * w * big, PR.range(0.006, 0.018) * h * big, PR.range(0, 3), 0, 7); g.fill(); }
    }
    // canvas (u, v) for a lane point: u across the lane, v down it (the plane is centred at z -12, 50 m long)
    const at = (x, z) => [(x + LANE + 0.3) / (LANE * 2 + 0.6) * w, (1 - (13 - z) / 50) * h];
    const pool = (x, z, rx, rz, n) => { for (let j = 0; j < n; j++) { const [u, v] = at(x + PR.range(-rx, rx) * 0.4, z + PR.range(-rz, rz) * 0.4); g.beginPath(); g.ellipse(u, v, PR.range(0.5, 1) * rx / (LANE * 2 + 0.6) * w, PR.range(0.5, 1) * rz / 50 * h, 0, 0, 7); g.fill(); } };
    pool(0.4, -1.4, 1.3, 1.6, 9);          // under the scooter: its reflection
    pool(-1.5, -8, 0.8, 4.5, 14);          // along the shop's kerb: the tube light in the water
    pool(1.2, -5, 0.9, 1.4, 6);
    // the lane's crown sheds water to the sides: wet strips along the kerbs
    g.fillRect(0, 0, w * 0.06, h); g.fillRect(w * 0.94, 0, w * 0.06, h);
  }, { srgb: false });
  const roadMat = asph.clone();
  roadMat.alphaMap = puddleMask; roadMat.transparent = true;
  const rg = new THREE.PlaneGeometry(LANE * 2 + 0.6, 50);
  const ruv = rg.attributes.uv; for (let i = 0; i < ruv.count; i++) ruv.setXY(i, ruv.getX(i) * (LANE * 2 + 0.6), ruv.getY(i) * 50);
  puddleMask.repeat.set(1 / (LANE * 2 + 0.6), 1 / 50);
  const road = new THREE.Mesh(rg, roadMat);
  road.rotation.x = -Math.PI / 2; road.position.set(0, 0.004, -12); road.receiveShadow = true;
  tf.add(road);
  for (const s of [-1, 1]) {                                            // kerb + open drain with a grate
    tf.tbox([0.32, 0.14, 50], conc, { at: [s * (LANE - 0.16), 0.07, -12] });
    tf.tbox([0.18, 0.02, 50], tf.mat("#0b0b0b", { rough: 0.3 }), { at: [s * (LANE - 0.42), 0.012, -12] });
  }

  // ---- houses on both sides
  const RS = { win: tf.rng("windows") };
  const house = async (s, z0, len, h, idx, shop) => {
    const back = R.range(0, 0.3), face = s * (LANE + back), t = 0.22, o = -s;   // o: outward normal (toward the lane), x sign
    const W = (u, y, d = 0) => [face + o * d, y, s < 0 ? z0 - u : z0 - len + u];   // wall coords -> world (d: out of the wall)
    const ry = s < 0 ? 90 : -90;
    const floors = Math.max(2, Math.floor((h - 3.2) / 3.0) + 1);
    const holes = [];
    // ground floor: the shop opening
    holes.push({ x: 0.5, y: 0.0, w: len - 1.0, h: 2.7 });
    // upper floors: arched windows
    const wins = [];
    for (let f = 1; f < floors; f++) {
      const y = 3.2 + (f - 1) * 3.0 + 0.75, n = len > 4.4 ? 2 : 1;
      for (let k = 0; k < n; k++) {
        const wu = len * (k + 1) / (n + 1), ww = R.range(0.85, 1.05), wh = R.range(1.55, 1.8);
        holes.push({ x: wu - ww / 2, y, w: ww, h: wh, arch: R.chance(0.7) });
        wins.push({ u: wu, y, w: ww, h: wh, f, arch: holes[holes.length - 1].arch });
      }
    }
    const top = 3.2 + (floors - 1) * 3.0 + 0.4;
    const wm = plaster(idx);
    tf.wall({ len, h: top, t, holes, mat: wm, at: [face + (s < 0 ? -t : t), 0, s < 0 ? z0 : z0 - len], ry });
    // mass behind the facade, starting behind the window rooms (and behind the shop when there is one)
    const m0 = shop ? 2.6 : 0.45;
    tf.tbox([4 - m0, top, len], darkRoom, { at: [face + s * (m0 + (4 - m0) / 2), top / 2, z0 - len / 2], shadow: false });

    // floor bands, parapet, plinth
    for (let f = 1; f < floors; f++) tf.tbox([0.14, 0.18, len], conc, { at: W(len / 2, 3.2 + (f - 1) * 3.0 - 0.05, 0.07) });
    tf.tbox([0.2, 0.9, len], wm, { at: W(len / 2, top + 0.45, -0.1) });
    tf.tbox([0.08, 0.12, len + 0.1], conc, { at: W(len / 2, top + 0.92, 0) });
    tf.tbox([0.05, 0.45, len], tf.mat("#3a2c24", { rough: 0.9 }), { at: W(len / 2, 0.22, 0.025) });

    // windows: recess, lit room or dark, grille, shutters, sill, chajja, rain streaks under the sill
    for (const w of wins) {
      const lit = RS.win.chance(s < 0 ? 0.55 : 0.4);
      const back = W(w.u, w.y + w.h / 2, -0.24);
      if (lit) {
        const tex = roomTex(THREE, RS.win, RS.win.chance(0.7));
        const m = new THREE.Mesh(new THREE.PlaneGeometry(w.w, w.h), new THREE.MeshBasicMaterial({ map: tex, toneMapped: true }));
        m.material.color.setScalar(RS.win.range(1.4, 2.6));
        m.position.set(...back); m.rotation.y = s < 0 ? Math.PI / 2 : -Math.PI / 2;
        tf.add(m);
      } else {
        tf.tbox([0.04, w.h, w.w], darkRoom, { at: back, shadow: false });
      }
      for (let b = 1; b < 6; b++) tf.box([0.025, w.h - (w.arch ? w.w / 2 : 0.05), 0.025], { mat: ironBar, at: W(w.u - w.w / 2 + b * w.w / 6, w.y + (w.h - (w.arch ? w.w / 2 : 0)) / 2, -0.12) });
      tf.box([0.025, 0.025, w.w], { mat: ironBar, at: W(w.u, w.y + 0.55, -0.12) });
      tf.tbox([0.2, 0.07, w.w + 0.3], conc, { at: W(w.u, w.y - 0.035, 0.08) });                       // sill
      tf.tbox([0.55, 0.06, w.w + 0.6], conc, { at: W(w.u, w.y + w.h + 0.28, 0.27), rot: [0, 0, s < 0 ? -10 : 10] });  // chajja
      const sp = shutterPaint[RS.win.int(0, 3)];
      for (const side of [-1, 1]) {                                     // two shutters, opened to different angles
        const hinge = new THREE.Group();
        hinge.position.set(...W(w.u + side * w.w / 2, w.y, 0.02));
        hinge.rotation.y = (s < 0 ? Math.PI / 2 : -Math.PI / 2);
        tf.add(hinge);
        const leaf = tf.tbox([w.w / 2 - 0.02, w.h - (w.arch ? w.w / 2 : 0.05), 0.04], sp, { parent: hinge, at: [side * (w.w / 4), (w.h - (w.arch ? w.w / 2 : 0.05)) / 2, 0] });
        const a = lit ? RS.win.range(0.1, 0.7) : RS.win.chance(0.5) ? Math.PI - 0.03 : RS.win.range(0.3, 1.2);
        const pivot = new THREE.Group(); hinge.add(pivot); pivot.add(leaf);
        pivot.rotation.y = -side * a;
      }
      if (RS.win.chance(0.7)) {                                         // rain streaks staining the plaster under the sill
        const m = new THREE.MeshStandardMaterial({ color: "#1f1a15", transparent: true, opacity: 0.55, alphaMap: streakMask(THREE, RS.win), depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2 });
        const pl = new THREE.Mesh(new THREE.PlaneGeometry(w.w + 0.4, 1.4), m);
        pl.position.set(...W(w.u, w.y - 0.75, 0.003)); pl.rotation.y = s < 0 ? Math.PI / 2 : -Math.PI / 2;
        tf.add(pl);
      }
    }
    // balconies on some floors: slab, brackets, iron railing
    for (let f = 2; f < floors; f++) {
      if (!R.chance(0.4)) continue;
      const y = 3.2 + (f - 1) * 3.0 - 0.1, bl = Math.min(2.8, len - 0.8);
      tf.tbox([0.85, 0.12, bl], conc, { at: W(len / 2, y, 0.42) });
      for (const k of [-1, 1]) tf.tbox([0.6, 0.35, 0.12], conc, { at: W(len / 2 + k * (bl / 2 - 0.2), y - 0.24, 0.3) });
      for (let k = 0; k <= 12; k++) tf.box([0.025, 0.95, 0.025], { mat: ironBar, at: W(len / 2 - bl / 2 + 0.05 + k * (bl - 0.1) / 12, y + 0.53, 0.82) });
      tf.box([0.05, 0.05, bl], { mat: ironBar, at: W(len / 2, y + 1.0, 0.82) });
      if (R.chance(0.6)) {                                              // clothes drying on the railing
        for (let k = 0; k < 5; k++) tf.box([0.02, R.range(0.4, 0.7), R.range(0.3, 0.5)], { color: R.pick(["#c0392b", "#2e86c1", "#f1c40f", "#ffffff", "#8e44ad", "#16a085"]), at: W(len / 2 - bl / 2 + 0.4 + k * (bl - 0.6) / 5, y + 0.7, 0.86), rough: 0.9 });
      }
    }
    // exposed brick where plaster has fallen
    for (let k = 0; k < (R.chance(0.7) ? 2 : 1); k++) {
      const m = brick.clone(); m.alphaMap = blobMask(THREE, R); m.transparent = true; m.polygonOffset = true; m.polygonOffsetFactor = -1;
      const bw = R.range(0.8, 1.8), bh = R.range(0.6, 1.2);
      const g = new THREE.PlaneGeometry(bw, bh); const uv = g.attributes.uv; for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) * bw, uv.getY(i) * bh);
      m.alphaMap.repeat.set(1 / bw, 1 / bh);
      const pl = new THREE.Mesh(g, m);
      pl.position.set(...W(R.range(0.6, len - 0.6), R.range(3.4, top - 0.8), 0.004)); pl.rotation.y = s < 0 ? Math.PI / 2 : -Math.PI / 2;
      pl.receiveShadow = true; tf.add(pl);
    }
    // drain pipe down one end, electric meter + wires
    const pu = R.chance(0.5) ? 0.18 : len - 0.18;
    tf.cyl(0.055, 0.055, top, { mat: pvc, at: W(pu, top / 2, 0.1) });
    tf.cyl(0.055, 0.055, 0.3, { mat: pvc, at: W(pu, 0.15, 0.25), rot: [s < 0 ? 0 : 0, 0, 90] });
    if (R.chance(0.6)) {
      tf.box([0.12, 0.45, 0.35], { color: "#c9c4b6", at: W(len - 0.5, 2.95, 0.06) });
      tf.box([0.02, 0.1, 0.18], { color: "#20262b", at: W(len - 0.5, 3.0, 0.125) });
    }

    // the ground floor: a rolled-down shutter, or the open shop with its light
    const sw = len - 1.0, sc = len / 2;
    if (shop) {
      const inner = (d) => W(sc, 0, -d);
      const shopWall = plasterB.clone(); shopWall.color.set("#6f9c94");   // the green-blue distemper of a kirana
      tf.tbox([0.1, 2.7, sw], shopWall, { at: [inner(2.4)[0], 1.35, inner(2.4)[2]] });             // back wall
      tf.tbox([2.4, 0.1, sw], conc, { at: [inner(1.2)[0], 0.05, inner(1.2)[2]] });                // floor
      tf.tbox([2.4, 0.1, sw], shopWall, { at: [inner(1.2)[0], 2.72, inner(1.2)[2]] });            // ceiling
      for (let k = 0; k < 4; k++) tf.tbox([0.4, 0.04, sw - 0.6], planks, { at: [inner(2.15)[0], 0.5 + k * 0.55, inner(2.15)[2]] });
      for (let k = 0; k < 4 * 22; k++) {                                // goods packed on the shelves
        const row = k % 4, col = Math.floor(k / 4), pz = W(0.75 + col * (sw - 0.5) / 22, 0, -2.15);
        tf.box([0.2, R.range(0.16, 0.34), 0.14], { color: R.pick(["#e63946", "#f1c40f", "#2a9d8f", "#3d5a80", "#f4a261", "#ffffff", "#e76f51"]), at: [pz[0], 0.62 + row * 0.55 + 0.08, pz[2]], rough: 0.5 });
      }
      tf.tbox([0.6, 0.95, sw * 0.55], planks, { at: [inner(0.7)[0], 0.475, W(sc - sw * 0.15, 0)[2]] });        // counter
      const nStrips = Math.floor((sw - 0.2) / 0.16);                    // sachet strips hanging across the whole front
      for (let k = 0; k < nStrips; k++) {
        const L = R.range(0.6, 1.1);
        tf.box([0.015, L, 0.11], { color: R.pick(["#f4d35e", "#ee964b", "#f95738", "#0d3b66", "#e63946", "#2a9d8f", "#ffffff"]), at: W(0.6 + k * 0.16, 2.62 - L / 2, -0.3), rough: 0.35 });
      }
      for (let k = 0; k < 3; k++) for (let c = 0; c < 14; c++) {        // jars and tins along the counter top and a side rack
        tf.cyl(0.07, 0.07, R.range(0.16, 0.26), { color: R.pick(["#e9c46a", "#f4a261", "#e76f51", "#2a9d8f", "#ffffff", "#d62828"]), at: W(sc - sw * 0.38 + c * 0.13, 1.0 + k * 0.0, -0.55 - k * 0.15), rough: 0.25 });
      }
      // a glass-door cooler by the door: lit back panel, bottles, glass
      const cu = sw + 0.1;
      tf.box([0.04, 1.5, 0.55], { color: "#cfe9f7", emissive: "#8cc8ea", emissiveIntensity: 0.3, at: W(cu, 0.95, -0.92) });
      for (const e of [-1, 1]) tf.box([0.68, 1.75, 0.05], { color: "#a3161f", rough: 0.35, metal: 0.1, at: W(cu + e * 0.3, 0.875, -0.6) });
      tf.box([0.68, 0.22, 0.6], { color: "#b3202a", rough: 0.4, at: W(cu, 1.83, -0.6) });
      tf.box([0.68, 0.2, 0.6], { color: "#3d4449", rough: 0.6, at: W(cu, 0.1, -0.6) });
      for (let k = 0; k < 4; k++) for (let c = 0; c < 5; c++) tf.cyl(0.035, 0.035, 0.24, { color: R.pick(["#c1121f", "#ff9f1c", "#2ec4b6", "#3a86ff", "#7bd389"]), at: W(cu - 0.22 + c * 0.11, 0.42 + k * 0.34, -0.6), rough: 0.2 });
      const glass = new THREE.MeshStandardMaterial({ color: "#bfe3f5", transparent: true, opacity: 0.22, roughness: 0.05, metalness: 0, envMapIntensity: 2 });
      tf.box([0.02, 1.5, 0.55], { mat: glass, at: W(cu, 0.95, -0.3) });
      tf.box([0.05, 0.05, 1.2], { color: "#ffffff", emissive: "#e8f6ff", emissiveIntensity: 7, at: [inner(1.0)[0], 2.62, inner(1.0)[2]] });
      const L1 = new THREE.PointLight(new THREE.Color("#e4f3ff"), 7, 8, 1.6); L1.position.set(inner(1.1)[0], 2.2, inner(1.1)[2]); tf.add(L1);
      const L2 = new THREE.PointLight(new THREE.Color("#ffc285"), 5, 6, 1.7); L2.position.set(inner(1.8)[0], 1.4, W(sc + 1, 0)[2]); tf.add(L2);
      // the tube light spilling out of the doorway onto the wet lane
      const spill = new THREE.SpotLight(new THREE.Color("#dcefff"), 26, 9, THREE.MathUtils.degToRad(48), 0.9, 1.5);
      spill.position.set(inner(0.6)[0], 2.6, inner(0.6)[2]); spill.target.position.set(...W(sc, 0, 2.6));
      tf.add(spill, spill.target);
      const sgw = Math.min(len - 0.6, 3.4);
      const sg = new THREE.Mesh(new THREE.PlaneGeometry(sgw, sgw / 4), new THREE.MeshStandardMaterial({
        map: signTex(THREE, "शर्मा जनरल स्टोर", "SHARMA GENERAL STORE  •  Est. 1974", ["#c81d25", "#8e1118"], ["#fff6d8", "#f4d35e"]),
        roughness: 0.45, emissive: new THREE.Color("#ffffff") }));
      sg.material.emissiveMap = sg.material.map; sg.material.emissiveIntensity = 0.35;
      sg.position.set(...W(sc, 3.02 + sgw / 8, 0.2)); sg.rotation.y = s < 0 ? Math.PI / 2 : -Math.PI / 2;
      tf.add(sg);
      tf.tbox([0.3, 0.3, sw + 0.1], iron, { at: W(sc, 2.85, 0.12) });            // shutter rolled up into its box
    } else {
      const up = R.chance(0.25) ? R.range(0.6, 1.3) : 0;                // some shutters half up, light leaking out
      tf.tbox([0.05, 2.7 - up, sw], shutterIron, { at: W(sc, up + (2.7 - up) / 2, -0.05) });
      if (up > 0) tf.tbox([0.04, up, sw], tf.mat("#ffcf8f", { emissive: "#ffb060", emissiveIntensity: 1.6 }), { at: W(sc, up / 2, -0.8), shadow: false });
      tf.tbox([0.35, 0.35, sw + 0.1], iron, { at: W(sc, 2.85, 0.12) });
    }
  };

  const plan = [];
  for (const s of [-1, 1]) {
    let z = 4, i = s < 0 ? 0 : 3;
    while (z > -36) {
      const len = R.range(3.8, 5.8), h = R.range(9.5, 13.5);
      plan.push([s, z, len, h, i++, s < 0 && z <= -5.5 && !plan.some((q) => q[5])]);
      z -= len;
    }
  }
  for (const p of plan) await house(...p);

  // ---- the sodium lamp on its bracket, with halo and the light shaft through the rain
  tf.box([0.9, 0.06, 0.06], { color: "#222", metal: 0.7, at: [LAMP[0] - 0.4, LAMP[1] + 0.2, LAMP[2]] });
  tf.box([0.42, 0.12, 0.26], { color: "#2a2a2a", metal: 0.6, at: [LAMP[0], LAMP[1] + 0.12, LAMP[2]] });
  tf.box([0.34, 0.04, 0.2], { color: "#ffb060", emissive: "#ff9440", emissiveIntensity: 9, at: [LAMP[0], LAMP[1] + 0.04, LAMP[2]] });
  const haloTex = canvasTex(THREE, 128, 128, (g) => { const grd = g.createRadialGradient(64, 64, 0, 64, 64, 64); grd.addColorStop(0, "rgba(255,170,90,0.9)"); grd.addColorStop(0.3, "rgba(255,140,60,0.25)"); grd.addColorStop(1, "rgba(255,120,40,0)"); g.fillStyle = grd; g.fillRect(0, 0, 128, 128); });
  const halo = new THREE.Sprite(new THREE.SpriteMaterial({ map: haloTex, blending: THREE.AdditiveBlending, depthWrite: false, transparent: true }));
  halo.position.set(LAMP[0], LAMP[1] - 0.05, LAMP[2]); halo.scale.set(2.4, 2.4, 1);
  tf.add(halo);
  if (!tf.params.noshaft) tf.shaft({ from: [LAMP[0], LAMP[1] - 0.05, LAMP[2]], to: [LAMP[0] + 1.8, 0, LAMP[2] + 1.5], r0: 0.18, r1: 2.1, color: "#ffad66", intensity: 0.3, flicker: 0.05 });

  // ---- overhead cables: the tangle across and along the lane
  const cableMat = tf.mat("#0d0d0d", { rough: 0.5 });
  for (let i = 0; i < 34; i++) {
    const z0 = R.range(-28, 3), z1 = z0 + R.range(-3, 3), y0 = R.range(4.0, 8.0), y1 = y0 + R.range(-0.8, 0.8);
    const a = new THREE.Vector3(-LANE - 0.1, y0, z0), b = new THREE.Vector3(LANE + 0.1, y1, z1);
    const mid = a.clone().lerp(b, 0.5); mid.y -= R.range(0.3, 1.2);
    tf.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.QuadraticBezierCurve3(a, mid, b), 24, R.range(0.008, 0.02), 5), cableMat));
  }
  for (let i = 0; i < 7; i++) {
    const s = R.chance(0.5) ? -1 : 1, y = R.range(3.6, 6.5);
    const pts = []; for (let k = 0; k <= 8; k++) pts.push(new THREE.Vector3(s * (LANE - 0.12), y - Math.sin(k / 8 * Math.PI * 4) * 0.25, 3 - k * 4));
    tf.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), 64, 0.022, 5), cableMat));
  }

  // ---- street clutter (Fab scans, CC-BY): cartons by the open shop, a bin with bags on the right
  const fit = async (path, size, at, ry) => {
    const o = await tf.load(path, { at: [0, 0, 0] });
    const sz = new THREE.Box3().setFromObject(o).getSize(new THREE.Vector3());
    o.scale.setScalar(size / Math.max(sz.x, sz.z));
    const bb2 = new THREE.Box3().setFromObject(o);
    o.position.set(at[0], at[1] - bb2.min.y, at[2]); o.rotation.y = THREE.MathUtils.degToRad(ry);
    return o;
  };
  const sz0 = plan.find((q) => q[5])[1];                                 // the shop's near end
  await fit("../../../godot/assets/fab_cardboard_box/cardboard_box.glb", 0.55, [-2.05, 0.14, sz0 - 0.1], 12);
  await fit("../../../godot/assets/fab_cardboard_box/cardboard_box.glb", 0.5, [-2.1, 0.42, sz0 - 0.05], -20);
  await fit("../../../godot/assets/fab_cardboard_box/cardboard_box.glb", 0.6, [-2.0, 0.14, sz0 + 0.55], 40);
  await fit("../../../godot/assets/fab_garbage_bin/garbage_bin_trash_bags.glb", 1.5, [1.95, 0.0, -8.5], -90);

  // ---- the hero: Lambretta (CC-BY Antonio_Adams), wet
  const hero = await tf.load("../../../godot/assets/sketchfab_lambretta/lambretta.glb", { at: HERO, rot: [0, 72, 0] });
  hero.traverse((o) => {
    if (!o.isMesh) return;
    o.material = o.material.clone();
    o.material.roughness = Math.max(0.05, (o.material.roughness ?? 0.5) * 0.6);
    o.material.envMapIntensity = 1.8;
  });
  const rim = new THREE.PointLight(new THREE.Color("#ffb066"), 6, 6, 1.8);
  rim.position.set(-0.9, 1.5, -3.8);
  tf.add(rim);

  // ---- rain: streaks lit by the lamp and the shop; eave drips; mist
  const rainMat = (u) => new THREE.ShaderMaterial({
    uniforms: u, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `uniform float uTime, uLen; uniform vec3 uLamp, uShop; attribute vec4 aOff; attribute float aTop; varying float vB; varying float vV;
      void main() {
        vec3 p = aOff.xyz; p.y = mod(aOff.y - uTime * 9.0 * aOff.w, aTop); p.x += (aTop - p.y) * 0.05;
        vec3 wp = p + vec3(position.x, position.y, 0.0);
        float dl = distance(wp, uLamp), ds = distance(wp, uShop);
        vB = 0.012 + 2.4 / (1.0 + dl * dl * 0.3) + 0.5 / (1.0 + ds * ds * 0.6);
        vV = position.y / uLen + 0.5;
        gl_Position = projectionMatrix * viewMatrix * vec4(wp, 1.0);
      }`,
    fragmentShader: `uniform float uK; varying float vB; varying float vV; void main() { float a = vV * uK * vB; gl_FragColor = vec4(vec3(1.0, 0.84, 0.66) * a, a); }`,
  });
  const shopP = plan.find((q) => q[5]);
  shopZ = shopP[1] - shopP[2] / 2;
  const shopLight = new THREE.Vector3(-LANE + 0.2, 1.8, shopP[1] - shopP[2] / 2);
  const makeRain = (n, w, len, pick, k) => {
    const off = new Float32Array(n * 4), top = new Float32Array(n), RR = tf.rng("rain" + n);
    for (let i = 0; i < n; i++) { const [x, z, tp] = pick(RR); off.set([x, RR.range(0, tp), z, RR.range(0.8, 1.2)], i * 4); top[i] = tp; }
    const g = new THREE.InstancedBufferGeometry().copy(new THREE.PlaneGeometry(w, len));
    g.instanceCount = n;
    g.setAttribute("aOff", new THREE.InstancedBufferAttribute(off, 4));
    g.setAttribute("aTop", new THREE.InstancedBufferAttribute(top, 1));
    const u = { uTime: { value: 0 }, uLamp: { value: new THREE.Vector3(...LAMP) }, uShop: { value: shopLight }, uLen: { value: len }, uK: { value: k } };
    const m = new THREE.Mesh(g, rainMat(u)); m.frustumCulled = false; m.renderOrder = 20; tf.add(m);
    return u;
  };
  const RAIN = tf.params.rain ?? 1;    // debug: {"rain": 0} hides the rain to inspect the set
  rainU = makeRain(8000, 0.006, 0.42, (RR) => [RR.range(-LANE, LANE), RR.range(-16, 0.8), 10], 0.3 * RAIN);
  // drips: thicker, brighter streams falling off the chajjas and shutter boxes along both walls
  dripU = makeRain(320, 0.01, 0.55, (RR) => { const s = RR.chance(0.6) ? -1 : 1; return [s * (LANE - 0.45 + RR.range(-0.05, 0.05)), RR.range(-14, 2), RR.pick([3.0, 3.0, 5.6, 8.6])]; }, 0.35 * RAIN);
  tf.dust({ name: "mist", box: [-LANE, 0.2, -10, LANE, 4, 1], count: 240, color: "#ffc58a", size: 2, rise: 0.02, drift: 0.3, opacity: 0.32 });
}

export function update(tf, t) {
  rainU.uTime.value = t;
  dripU.uTime.value = t;
  // a slow low dolly arcing in on the scooter, with a breath of handheld; focus stays on it
  const k = tf.phase(t, 0, 8, tf.ease.inOut);
  const hx = Math.sin(t * 0.9) * 0.012 + Math.sin(t * 2.3 + 1.3) * 0.005, hy = Math.sin(t * 1.3 + 0.4) * 0.008;
  const pos = [tf.lerp(1.9, 1.05, k) + hx, tf.lerp(0.5, 0.72, k) + hy, tf.lerp(2.7, 2.0, k)];
  const target = [tf.lerp(-0.3, -0.15, k), tf.lerp(1.55, 1.45, k) + hy * 0.5, tf.lerp(-3.2, -3.0, k)];
  if (tf.params.cam === "shop") { tf.persp({ fov: 55, pos: [1.6, 1.5, shopZ + 1.5], target: [-3.5, 1.3, shopZ], near: 0.05, far: 120 }); return; }   // debug: into the shop
  if (tf.params.cam === "wide") { tf.persp({ fov: 60, pos: [0, 6, 9], target: [0, 3, -6], near: 0.05, far: 120 }); return; }   // debug overview
  tf.persp({ fov: 40, pos, target, near: 0.05, far: 120 });
  const c = tf.camera.position, h = new tf.THREE.Vector3(HERO[0], 0.55, HERO[2]);
  if (tf.passes.dof) tf.passes.dof.uniforms.focus.value = c.distanceTo(h);
}
