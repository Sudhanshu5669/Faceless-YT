// Showcase for the three.js mode (filmic look): Diwali night from an old-city rooftop. Diyas flicker on the
// parapet, a string of lights chases, the city's windows glow into the haze, and rockets climb and burst over the
// skyline: ~4000 sparks animated on the GPU (pure function of t), each burst flashing coloured light on the roofs.
//
//   python pipeline/tf.py three still diwali_rooftop --times 0,2,3.5,5,6.5,7.9
//   python pipeline/tf.py three render diwali_rooftop

export const meta = {
  look: { base: "filmic", bloom: { strength: 0.95, radius: 0.55, threshold: 0.55 }, exposure: 1.05,
          grade: { saturation: 1.15, vignette: 0.32, grain: 0.03 } },
  seconds: 8,
  description: "Diwali night over an Indian old city: rooftop diyas, chasing lights, GPU fireworks lighting the haze",
};

const BURSTS = [
  // t0 (burst time), [x, y, z], colour, second colour
  [1.3, [-8, 30, -85], "#ffcc55", "#ff6a1a"],
  [2.1, [7, 35, -95], "#ff3d7f", "#ffd1e0"],
  [2.8, [-1, 26, -70], "#59e0ff", "#ffffff"],
  [3.6, [12, 31, -80], "#9dff5a", "#ffe066"],
  [4.3, [-13, 37, -100], "#ff8a2a", "#ffef9a"],
  [5.0, [2, 41, -90], "#c46bff", "#ff6ad5"],
  [5.5, [-6, 29, -75], "#ffd84a", "#ffffff"],
  [6.2, [10, 34, -88], "#ff4433", "#ffbb55"],
  [6.9, [-2, 33, -82], "#7af0ff", "#d0a0ff"],
];
const SPARKS = 460, TRAIL = 14, RISE = 1.1;

let flashes = [];

export async function setup(tf) {
  const { THREE } = tf;
  const R = tf.rng("city");
  tf.backdrop("#060a1c", "#1f1b3a");
  tf.fog("#1a1733", 0.011);
  tf.sky({ top: "#28305a", ground: "#140f12", intensity: 0.35 });
  const moon = tf.sun({ azimuth: 160, elevation: 35, color: "#9fb2ff", intensity: 0.35, shadow: 10 });
  moon.shadow.camera.far = 200;

  // ---- the rooftop we stand on: lime-washed concrete, a parapet, a black water tank, a clothesline
  tf.box([14, 0.3, 9], { color: "#8d8577", at: [0, -0.15, -1.5], rough: 0.95 });
  tf.box([14, 0.9, 0.25], { color: "#b9a88c", at: [0, 0.45, -5.9] });
  tf.box([14.2, 0.08, 0.4], { color: "#cdbb9c", at: [0, 0.94, -5.9] });
  tf.box([0.25, 0.9, 9], { color: "#b9a88c", at: [-6.9, 0.45, -1.5] });
  tf.cyl(0.75, 0.75, 1.5, { color: "#151515", rough: 0.6, at: [-5.2, 0.75, -4.4], segs: 24 });
  tf.cyl(0.35, 0.4, 0.15, { color: "#1b1b1b", at: [-5.2, 1.55, -4.4] });

  // ---- diyas along the parapet: clay cups with flickering flames
  for (let i = 0; i < 12; i++) {
    const x = -5.6 + i * 1.05, ph = R.range(0, 20);
    tf.cyl(0.07, 0.045, 0.05, { color: "#8a3f1f", at: [x, 1.0, -5.85] });
    tf.lamp({ at: [x, 1.07, -5.85], color: "#ffa640", radius: 0.025, intensity: i % 3 === 0 ? 0.9 : 0, range: 2.5,
              power: (t) => 0.8 + 0.2 * Math.sin(t * 13 + ph) * Math.sin(t * 7.3 + ph * 1.7) });
  }

  // ---- a string of lights sagging between two bamboo poles, chasing in three colours
  const poleA = [-6.4, 0, -3], poleB = [5.5, 0, -5.4];
  for (const p of [poleA, poleB]) tf.cyl(0.04, 0.05, 2.6, { color: "#7a6440", at: [p[0], 1.3, p[2]] });
  const bulbs = 40, cols = ["#ff3b3b", "#ffd23b", "#3bff7a", "#3bb8ff"];
  const geo = new THREE.SphereGeometry(0.035, 8, 6);
  const mats = cols.map((c) => new THREE.MeshBasicMaterial({ color: new THREE.Color(c), toneMapped: false }));
  const lights = [];
  for (let i = 0; i < bulbs; i++) {
    const u = i / (bulbs - 1);
    const m = new THREE.Mesh(geo, mats[i % 4].clone());
    m.position.set(tf.lerp(poleA[0], poleB[0], u), 2.55 - Math.sin(u * Math.PI) * 0.7, tf.lerp(poleA[2], poleB[2], u));
    tf.add(m);
    lights.push({ m, base: new THREE.Color(cols[i % 4]), i });
  }
  tf.onFrame((t) => {
    for (const L of lights) {
      const on = (Math.floor(t * 6) + L.i) % 4 === 0 ? 2.0 : 0.55;
      L.m.material.color.copy(L.base).multiplyScalar(on);
    }
  });

  // ---- the old city below: hundreds of flat-roofed houses, pastel walls, warm windows into the haze
  const N = 1400;
  const box = new THREE.BoxGeometry(1, 1, 1).translate(0, 0.5, 0);
  const houses = new THREE.InstancedMesh(box, new THREE.MeshStandardMaterial({ roughness: 0.9 }), N);
  const win = new THREE.InstancedMesh(new THREE.PlaneGeometry(0.55, 0.75), new THREE.MeshBasicMaterial({ toneMapped: false }), N * 12);
  const deco = [];
  const pastel = ["#c98a6a", "#d4b48a", "#8fa7b8", "#c77f8f", "#a9b58a", "#d9c7a0", "#9a8fc0"].map((c) => new THREE.Color(c));
  const warm = ["#ffb35c", "#ffd08a", "#ff9a4a", "#fff0c8", "#8fd0ff"].map((c) => new THREE.Color(c));
  const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), col = new THREE.Color();
  let w = 0;
  for (let i = 0; i < N; i++) {
    const z = -16 - R.range(0, 1) ** 0.7 * 190, x = R.range(-1, 1) * (16 + (-z) * 0.85);
    const h = R.range(3, 9) + (R.chance(0.06) ? 7 : 0), sx = R.range(3, 6), sz = R.range(3, 6);
    const y = -11 - (-z) * 0.03;  // we stand above the rooftops; the city falls away gently
    m4.compose(new THREE.Vector3(x, y, z), q.identity(), new THREE.Vector3(sx, h, sz));
    houses.setMatrixAt(i, m4);
    houses.setColorAt(i, col.copy(R.pick(pastel)).multiplyScalar(R.range(0.25, 0.5)));
    for (let k = 0; k < 12 && w < N * 12; k++) {
      if (!R.chance(0.7)) continue;
      const wx = x + R.range(-0.4, 0.4) * sx, wy = y + R.range(0.15, 0.85) * h;
      m4.compose(new THREE.Vector3(wx, wy, z + sz / 2 + 0.02), q.identity(), new THREE.Vector3(1, 1, 1));
      win.setMatrixAt(w, m4);
      win.setColorAt(w, col.copy(R.pick(warm)).multiplyScalar(R.range(1.0, 2.6)));
      w++;
    }
    // every house is dressed for Diwali: a run of fairy lights along its roof edge
    if (R.chance(0.7)) {
      const c = R.pick(["#ff4d4d", "#ffd54d", "#5dff8a", "#5dc8ff", "#ff7af0", "#ffffff"]);
      for (let k = 0; k < 8; k++) deco.push(x - sx / 2 + (k + 0.5) * sx / 8, y + h + 0.05, z + sz / 2 + 0.05, c, R.range(0, 30));
    }
  }
  win.count = w;
  const dp = [], dc = [], dph = [];
  for (let i = 0; i < deco.length; i += 5) {
    dp.push(deco[i], deco[i + 1], deco[i + 2]);
    const c = new THREE.Color(deco[i + 3]); dc.push(c.r, c.g, c.b); dph.push(deco[i + 4]);
  }
  const dg = new THREE.BufferGeometry();
  dg.setAttribute("position", new THREE.Float32BufferAttribute(dp, 3));
  dg.setAttribute("aColor", new THREE.Float32BufferAttribute(dc, 3));
  dg.setAttribute("aPh", new THREE.Float32BufferAttribute(dph, 1));
  const du = { uTime: { value: 0 } };
  const decoPts = new THREE.Points(dg, new THREE.ShaderMaterial({
    uniforms: du, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `uniform float uTime; attribute vec3 aColor; attribute float aPh; varying vec3 vC;
      void main() { vec4 mv = modelViewMatrix * vec4(position, 1.0); gl_Position = projectionMatrix * mv;
        float tw = 0.55 + 0.45 * sin(uTime * 3.0 + aPh); vC = aColor * tw;
        gl_PointSize = clamp(260.0 / -mv.z, 1.5, 6.0); }`,
    fragmentShader: `varying vec3 vC; void main() { float d = length(gl_PointCoord - 0.5);
      float s = smoothstep(0.5, 0.0, d); gl_FragColor = vec4(vC * 2.2 * s, s); }`,
  }));
  decoPts.frustumCulled = false;
  tf.add(decoPts);
  tf.onFrame((t) => { du.uTime.value = t; });
  houses.receiveShadow = true;
  tf.add(houses, win);
  // a temple shikhara on the skyline, lit for the night
  tf.cyl(0.4, 4.5, 14, { color: "#e0c9a0", at: [9, -2, -70], segs: 8, emissive: "#ff9d4a", emissiveIntensity: 0.12 });
  tf.cyl(0, 0.5, 2, { color: "#ffcf6a", at: [9, 6, -70], segs: 8, emissive: "#ffb030", emissiveIntensity: 0.8 });

  // ---- fireworks: one Points cloud, every spark's flight computed in the vertex shader from uTime
  const pos = [], vel = [], tim = [], clr = [], kind = [];
  const RS = tf.rng("sparks");
  for (const [t0, p, c1, c2] of BURSTS) {
    const a = new THREE.Color(c1), b = new THREE.Color(c2);
    const launch = [p[0] * 0.8 + RS.range(-3, 3), -8, p[2] + 20];
    for (let i = 0; i < SPARKS; i++) {
      const u = RS.range(-1, 1), th = RS.range(0, Math.PI * 2), s = Math.sqrt(1 - u * u);
      const sp = RS.range(10, 17) * (RS.chance(0.2) ? 0.6 : 1);
      pos.push(...p); vel.push(s * Math.cos(th) * sp, u * sp, s * Math.sin(th) * sp);
      tim.push(t0, RS.range(1.6, 2.6)); const c = RS.chance(0.7) ? a : b; clr.push(c.r, c.g, c.b); kind.push(0);
    }
    for (let k = 0; k < TRAIL; k++) {  // the rocket and its trail
      pos.push(...launch); vel.push(p[0] - launch[0], p[1] - launch[1], p[2] - launch[2]);
      tim.push(t0, k * 0.035); clr.push(1.0, 0.75, 0.4); kind.push(1);
    }
    const fl = new THREE.PointLight(a, 0, 160, 1.2);
    fl.position.set(p[0], p[1] - 10, p[2] + 30);
    tf.add(fl);
    flashes.push({ fl, t0 });
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute("aVel", new THREE.Float32BufferAttribute(vel, 3));
  g.setAttribute("aTime", new THREE.Float32BufferAttribute(tim, 2));
  g.setAttribute("aColor", new THREE.Float32BufferAttribute(clr, 3));
  g.setAttribute("aKind", new THREE.Float32BufferAttribute(kind, 1));
  const uniforms = { uTime: { value: 0 }, uScale: { value: tf.size[1] * 0.5 / Math.tan(THREE.MathUtils.degToRad(21)) } };
  const fw = new THREE.Points(g, new THREE.ShaderMaterial({
    uniforms, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    vertexShader: `
      uniform float uTime, uScale; attribute vec3 aVel, aColor; attribute vec2 aTime; attribute float aKind;
      varying vec3 vColor; varying float vA;
      void main() {
        float t0 = aTime.x; vec3 p = position; float a = 0.0; float size = 0.0;
        if (aKind < 0.5) {                       // spark: drag + gravity after the burst, fade + crackle at the end
          float age = uTime - t0;
          if (age > 0.0 && age < aTime.y) {
            float k = 1.6; p += aVel * (1.0 - exp(-k * age)) / k; p.y -= 2.8 * age * age;
            float life = age / aTime.y;
            a = (1.0 - life) * (1.0 - life) * (0.75 + 0.25 * sin(age * 47.0 + aVel.x * 9.0));
            a *= 0.3 + 0.7 * smoothstep(0.04, 0.35, age);   // no white-out while all sparks still overlap
            size = mix(0.5, 0.22, life);
          }
        } else {                                 // rocket: climbs for ${RISE} s, its trail lagging behind
          float u = (uTime - (t0 - ${RISE.toFixed(2)}) - aTime.y) / ${RISE.toFixed(2)};
          if (u > 0.0 && u < 1.0) {
            float e = 1.0 - (1.0 - u) * (1.0 - u);
            p += aVel * e + vec3(sin(u * 18.0) * 0.4, 0.0, 0.0);
            a = (1.0 - aTime.y * 2.0) * 0.9; size = 0.32;
          }
        }
        vec4 mv = modelViewMatrix * vec4(p, 1.0);
        gl_Position = projectionMatrix * mv;
        gl_PointSize = a > 0.0 ? size * uScale / -mv.z : 0.0;
        vColor = aColor; vA = a;
      }`,
    fragmentShader: `
      varying vec3 vColor; varying float vA;
      void main() { float d = length(gl_PointCoord - 0.5); float s = smoothstep(0.5, 0.0, d);
        gl_FragColor = vec4(vColor * (1.3 + 2.2 * s * s) * s * vA, s * vA); }`,
  }));
  fw.frustumCulled = false;
  tf.add(fw);
  tf.onFrame((t) => { uniforms.uTime.value = t; });

  // smoke from the bursts hangs in the air: slow motes lit by the flashes
  tf.dust({ name: "smoke", box: [-40, 25, -110, 40, 65, -60], count: 500, color: "#9a8fb8", size: 3, rise: 0.15, drift: 1.2, opacity: 0.25 });
}

export function update(tf, t) {
  for (const { fl, t0 } of flashes) {
    const age = t - t0;
    fl.intensity = age > 0 ? 900 * Math.exp(-age * 2.4) : 0;
  }
  // crane: start on the diyas and the lights, rise and tilt up to the sky as the show builds
  const k = tf.phase(t, 0.2, 6.5, tf.ease.inOut);
  tf.persp({
    fov: 42,
    pos: [tf.lerp(-0.6, 0.4, k), tf.lerp(1.75, 2.4, k), tf.lerp(-4.3, -3.6, k)],
    target: [tf.lerp(0.6, 1.0, k), tf.lerp(-6.5, 15, k), tf.lerp(-30, -80, k)],
    far: 400,
  });
}
