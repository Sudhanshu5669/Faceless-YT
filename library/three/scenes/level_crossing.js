// Demo for the three.js mode: a rural Indian level crossing at golden hour as a 3D pixel-art diorama
// (look pixel_diorama). The crossing lamps start flashing, both booms drop (anticipation, ease, overshoot,
// settle) and a diesel with ICF coaches thunders through toward the camera. Models: library/forma/*.forma.
//
//   python pipeline/tf.py three still library/three/scenes/level_crossing.js --times 0,1.5,2.6,4.6,5.5,7.5
//   python pipeline/tf.py three render library/three/scenes/level_crossing.js

export const meta = {
  look: "pixel_diorama",
  seconds: 8,
  description: "Rural Indian level crossing at golden hour, pixel diorama: lamps flash, booms drop, a diesel passes",
};

const TILE = [-5, -8, 5, 8];          // diorama tile [x0, z0, x1, z1]
const TRACK_X = 1.2;                  // track runs along Z
const ROAD_Z = 1.0;                   // road runs along X
const SPEED = 16;                     // m/s (~58 km/h)
const T_ARRIVE = 3.9;                 // the loco's nose crosses the back edge of the tile
const SUN = { azimuth: 215, elevation: 22 };

let train, boomA, boomB, shakeT = 0;

export async function setup(tf) {
  const { THREE } = tf;
  tf.backdrop("#4d6f99", "#f2ad74");
  tf.clip([TILE[0], TILE[1], TILE[2], TILE[3]]);
  tf.sky({ top: "#a9c4e6", ground: "#b07a4a", intensity: 1.5 });
  tf.sun({ ...SUN, color: "#ffb36b", intensity: 4.2, target: [0, 0, 0], shadow: 13, mapSize: 2048 });

  // ---- the tile: laterite earth on a soil slab
  tf.box([10, 1.4, 16], { color: "#4a3022", at: [0, -0.7, 0], shadow: false });
  tf.box([10, 0.06, 16], { color: "#a0683d", at: [0, 0.0, 0] });

  // ---- road (across X) with dusty shoulders
  tf.box([10, 0.05, 3.4], { color: "#403c3a", rough: 0.95, at: [0, 0.03, ROAD_Z] });
  tf.box([10, 0.04, 4.6], { color: "#b08458", at: [0, 0.015, ROAD_Z] });
  for (let i = 0; i < 9; i++) tf.box([0.5, 0.012, 0.09], { color: "#e8dfc8", at: [-4.5 + i * 1.1, 0.06, ROAD_Z] }); // centre line

  // ---- track (along Z): ballast, sleepers, rails; crossing planks where the road meets it
  tf.box([3.2, 0.25, 16], { color: "#7d7670", rough: 1, at: [TRACK_X, 0.12, 0] });
  for (let i = 0; i < 27; i++) tf.box([2.6, 0.1, 0.24], { color: "#8f8a82", at: [TRACK_X, 0.29, -7.8 + i * 0.6] });
  for (const dx of [-0.84, 0.84]) tf.box([0.08, 0.16, 16], { color: "#9a9590", metal: 0.85, rough: 0.35, at: [TRACK_X + dx, 0.42, 0] });
  tf.box([3.4, 0.2, 3.4], { color: "#3e3a38", at: [TRACK_X, 0.3, ROAD_Z] });

  // ---- overhead line masts along the track (Indian Railways electrified section)
  for (const z of [-6.8, -1.5, 4.6]) {
    tf.box([0.18, 6.2, 0.18], { color: "#6e6a62", metal: 0.6, at: [TRACK_X - 2.3, 3.1, z] });
    tf.box([2.6, 0.08, 0.08], { color: "#6e6a62", metal: 0.6, at: [TRACK_X - 1.1, 5.6, z] });
  }
  tf.box([0.025, 0.025, 16], { color: "#222", metal: 0.6, at: [TRACK_X, 5.45, 0], shadow: false });

  // ---- gatekeeper's hut (forma) with its warm window
  await tf.load("../../forma/crossing_hut.glb", { at: [-3.0, 0, -3.6] });
  tf.lamp({ at: [-3.5, 1.5, -2.4], color: "#ffb35a", intensity: 1.2, range: 4 });

  // ---- booms: a post, a red/white arm that pivots at the post, two flashing lamps
  const boom = (x, z, dir) => {
    tf.box([0.22, 1.2, 0.22], { color: "#d9d2c4", at: [x, 0.6, z] });
    const pivot = new THREE.Group();
    pivot.position.set(x, 1.1, z);
    tf.add(pivot);
    for (let i = 0; i < 9; i++) {
      tf.box([0.12, 0.12, 0.5], { color: i % 2 ? "#f4efe6" : "#c8261d", parent: pivot, at: [0, 0, dir * (0.25 + i * 0.5)] });
    }
    tf.box([0.3, 0.3, 0.4], { color: "#2b2b2b", parent: pivot, at: [0, 0, -dir * 0.3] }); // counterweight
    const lamps = [0, 1].map((k) => tf.lamp({
      at: [x + (k ? 0.18 : -0.18), 1.45, z], color: "#ff2a12", radius: 0.07, intensity: 1.4, range: 4,
      power: (t) => (t < 1.0 ? 0 : (Math.floor((t - 1.0) * 2.2) % 2 === k ? 1 : 0.04)),
    }));
    return { pivot, lamps };
  };
  boomA = boom(-1.4, ROAD_Z - 2.3, +1);
  boomB = boom(3.8, ROAD_Z + 2.3, -1);

  // ---- neem tree behind the hut, a bush by the road
  tf.cyl(0.14, 0.26, 3.6, { color: "#4e3b2c", at: [3.6, 1.8, -5.6], rot: [0, 0, -6] });
  tf.cyl(0.08, 0.12, 1.8, { color: "#4e3b2c", at: [3.2, 3.6, -5.4], rot: [0, 0, 28] });
  tf.foliage({ name: "neem", center: [3.4, 4.9, -5.6], radius: [2.3, 1.3, 2.0], count: 2600, leaf: 0.2,
               colors: ["#4c6a24", "#5f7d2c", "#3c5a1e", "#7f8f35"] });
  tf.foliage({ name: "bush", center: [-3.9, 0.6, 5.6], radius: [1.0, 0.65, 0.9], count: 700, leaf: 0.17,
               colors: ["#55732a", "#6f8a32", "#3f5c22"] });

  // ---- tall dry grass everywhere except the road, the ballast and the hut
  const clear = (x, z) => {
    if (Math.abs(z - ROAD_Z) < 2.3) return 0.05;
    if (Math.abs(x - TRACK_X) < 1.75) return 0.0;
    if (x > -4.5 && x < -1.5 && z > -5.0 && z < -2.2) return 0.0;
    return 1;
  };
  tf.grass({ name: "grass", rect: TILE, density: 900, height: [0.25, 0.75], width: 0.05, mask: clear,
             colors: ["#8c8a3c", "#a7a04c", "#c2b062", "#6e7f34", "#9c7d43"], sway: 0.1, speed: 1.4 });

  // ---- light you can see: shafts through the neem, dust in the air
  const d = sunDir(THREE);
  for (const [gx, gz, r] of [[2.4, -3.9, 0.6], [4.1, -3.2, 0.45], [1.6, -2.6, 0.4], [3.3, -2.1, 0.5]]) {
    const k = 5.6 / d.y;  // start the beam just above the crown, not in the sky
    tf.shaft({ from: [gx + d.x * k, 5.6, gz + d.z * k], to: [gx, 0, gz], r0: r * 0.6, r1: r * 1.4,
               color: "#ffcf8a", intensity: 0.75, name: `shaft${gx}` });
  }
  tf.dust({ name: "motes", box: [0.5, 0.3, -6, 5, 4.5, -1], count: 160, color: "#ffe2b0", size: 2, rise: 0.06 });

  // ---- the train: WDM-style diesel + three ICF coaches, cab leading toward the camera (+Z)
  train = new THREE.Group();
  tf.add(train);
  await tf.load("../../forma/wdm_loco.glb", { parent: train, rot: [0, -90, 0], at: [0, 0, 0] });
  for (let i = 0; i < 3; i++) {
    await tf.load("../../forma/icf_coach.glb", { parent: train, rot: [0, -90, 0], at: [0, 0, -(9.0 + 0.6 + 10.5) - i * 21.6] });
  }
  const head = tf.lamp({ at: [0, 2.6, 9.2], color: "#fff1c8", radius: 0.12, intensity: 6, range: 18 });
  train.add(head);
  head.position.set(0, 2.6, 9.2);
}

function sunDir(THREE) {
  const a = THREE.MathUtils.degToRad(SUN.azimuth), e = THREE.MathUtils.degToRad(SUN.elevation);
  return new THREE.Vector3(Math.sin(a) * Math.cos(e), Math.sin(e), Math.cos(a) * Math.cos(e));
}

// Boom angle: up (90) -> down (0) between t0 and t1: a small lift first (anticipation), eased fall, overshoot, settle.
function boomAngle(tf, t, t0, t1) {
  if (t < t0) return 88;
  const u = (t - t0) / (t1 - t0);
  if (u < 0.12) return 88 + 4 * tf.ease.out(u / 0.12);                 // anticipation: lift a touch
  if (u < 0.7) return 92 - 94 * tf.ease.in((u - 0.12) / 0.58);         // fall, accelerating
  const k = Math.min(1, (u - 0.7) / 0.3);                                           // land: bounce off the rest and settle
  return -2 + 2 * k + Math.sin(k * Math.PI * 3) * 5 * (1 - k);
}

export function update(tf, t) {
  // arms rotate about X; A points +Z when down, B points -Z
  const THREE = tf.THREE;
  boomA.pivot.rotation.x = -THREE.MathUtils.degToRad(boomAngle(tf, t, 1.4, 2.6));
  boomB.pivot.rotation.x = THREE.MathUtils.degToRad(boomAngle(tf, t, 1.55, 2.75));

  // loco nose is ~9.2 m ahead of its centre; it reaches the tile's back edge at T_ARRIVE
  const z = TILE[1] - 9.2 + (t - T_ARRIVE) * SPEED;
  train.position.set(TRACK_X, 0.5, z);
  train.visible = z + 9.2 > TILE[1] - 2 && z - 80 < TILE[3];

  // camera: a slow push in; a rumble while the loco is on the tile
  const push = tf.phase(t, 0, 8, tf.ease.inOut);
  const rumble = t > T_ARRIVE + 0.4 ? Math.min(1, (t - T_ARRIVE - 0.4) * 2) * 0.06 : 0;
  tf.iso({
    target: [0.6 + Math.sin(t * 37) * rumble, 1.6 - 0.4 * push + Math.cos(t * 41) * rumble * 0.6, -0.3],
    yaw: 24, pitch: 50, size: 28 - 2 * push,
  });
}
