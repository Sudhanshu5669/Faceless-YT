// TownForge three.js stage: the runtime every three.js scene runs inside.
//
// A scene is an ES module (library/three/scenes/*.js or episodes/<id>/three/*.js):
//
//   export const meta = { look: "pixel_diorama", seconds: 8 };   // look name, or { base: "filmic", ...overrides }
//   export async function setup(tf, params) { ...build the world with tf.* helpers... }
//   export function update(tf, t) { ...pose everything for scene time t (seconds)... }
//
// update(t) must be a pure function of t (like Godot's actor pose_at(t)): the renderer may ask for any t
// in any order (stills, storyboards). Randomness only through tf.rng("stream") (seeded): never Math.random,
// never Date. Same scene + seed + params -> identical frames (AGENTS.md rule 2).
// Units are metres, Y up (forma models are converted from Z-up on export).

import * as THREE from "three";
import { EffectComposer } from "three/addons/postprocessing/EffectComposer.js";
import { RenderPass } from "three/addons/postprocessing/RenderPass.js";
import { RenderPixelatedPass } from "three/addons/postprocessing/RenderPixelatedPass.js";
import { UnrealBloomPass } from "three/addons/postprocessing/UnrealBloomPass.js";
import { GTAOPass } from "three/addons/postprocessing/GTAOPass.js";
import { BokehPass } from "three/addons/postprocessing/BokehPass.js";
import { OutputPass } from "three/addons/postprocessing/OutputPass.js";
import { ShaderPass } from "three/addons/postprocessing/ShaderPass.js";
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js";
import { HDRLoader } from "three/addons/loaders/HDRLoader.js";
import { Reflector } from "three/addons/objects/Reflector.js";

export { THREE };

// ---------------------------------------------------------------- looks

// A look is the camera-side treatment: resolution (pixel), edges, AO, bloom, depth of field, tone and grade.
// The world (light, sky, fog) belongs to the scene.
export const LOOKS = {
  // 3D pixel art (the @eddietree technique): native low-res render, depth/normal edge highlights,
  // soft bloom on emissives, colour steps, nearest-neighbour upscale. Use an iso camera (tf.iso).
  pixel_diorama: {
    pixel: 4,
    edges: { normal: 0.35, depth: 0.45 },
    ao: null,
    bloom: { strength: 0.55, radius: 0.35, threshold: 0.85 },
    dof: null,
    tone: "aces", exposure: 1.0,
    grade: { saturation: 1.0, contrast: 1.06, lift: [0.015, 0.03, 0.035], gain: [1.0, 1.0, 0.96],
             vignette: 0.3, grain: 0.0, posterize: 28 },
  },
  // Full-resolution film look: MSAA, ground-contact AO, highlight bloom, optional depth of field, grain.
  filmic: {
    pixel: 0,
    edges: null,
    ao: { radius: 0.6, intensity: 1.0 },
    bloom: { strength: 0.35, radius: 0.5, threshold: 0.9 },
    dof: null,
    tone: "aces", exposure: 1.0,
    grade: { saturation: 1.05, contrast: 1.05, lift: [0.0, 0.0, 0.01], gain: [1.0, 0.99, 0.97],
             vignette: 0.28, grain: 0.035, posterize: 0, aberration: 0 },
  },
  // House bright look (AGENTS.md rule 5): high key, saturated, gentle bloom, no heavy vignette.
  toon_bright: {
    pixel: 0,
    edges: null,
    ao: { radius: 0.5, intensity: 0.8 },
    bloom: { strength: 0.25, radius: 0.4, threshold: 0.95 },
    dof: null,
    tone: "agx", exposure: 1.15,
    grade: { saturation: 1.22, contrast: 1.04, lift: [0.02, 0.02, 0.02], gain: [1.0, 1.0, 1.0],
             vignette: 0.12, grain: 0.015, posterize: 0 },
  },
};
const LOOK_KEYS = Object.keys(LOOKS.filmic);
const GRADE_KEYS = Object.keys(LOOKS.filmic.grade);
const META_KEYS = ["look", "seconds", "description"];

export function resolveLook(look) {
  if (typeof look === "string") look = { base: look };
  if (!look || typeof look !== "object") throw new Error("meta.look must be a look name or {base, ...overrides}");
  const base = look.base || "filmic";
  if (!LOOKS[base]) throw new Error(`unknown look '${base}' (known: ${Object.keys(LOOKS).join(", ")})`);
  const out = JSON.parse(JSON.stringify(LOOKS[base]));
  for (const [k, v] of Object.entries(look)) {
    if (k === "base") continue;
    if (!LOOK_KEYS.includes(k)) throw new Error(`look: unknown key '${k}' (known: base, ${LOOK_KEYS.join(", ")})`);
    if (k === "grade") {
      for (const g of Object.keys(v)) {
        if (!GRADE_KEYS.includes(g)) throw new Error(`look.grade: unknown key '${g}' (known: ${GRADE_KEYS.join(", ")})`);
      }
      out.grade = { ...out.grade, ...v };
    } else if (v && typeof v === "object" && !Array.isArray(v) && out[k]) {
      out[k] = { ...out[k], ...v };
    } else {
      out[k] = v;
    }
  }
  out.name = base;
  return out;
}

// ---------------------------------------------------------------- determinism

function fnv1a(str) {
  let h = 0x811c9dc5;
  for (let i = 0; i < str.length; i++) { h ^= str.charCodeAt(i); h = Math.imul(h, 0x01000193); }
  return h >>> 0;
}

/** Named, seeded random stream (mulberry32). rng(seed, "grass").next() in [0, 1). */
export function rng(seed, stream) {
  let a = fnv1a(`${seed}:${stream}`) || 1;
  const next = () => {
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  return {
    next,
    range: (lo, hi) => lo + (hi - lo) * next(),
    int: (lo, hi) => lo + Math.floor(next() * (hi - lo + 1)),
    pick: (arr) => arr[Math.floor(next() * arr.length)],
    chance: (p) => next() < p,
  };
}

// ---------------------------------------------------------------- motion (docs/MOTION_SPEC.md)

export const ease = {
  linear: (x) => x,
  in: (x) => x * x * x,
  out: (x) => 1 - Math.pow(1 - x, 3),
  inOut: (x) => (x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2),
  backOut: (x) => { const c = 1.70158; return 1 + (c + 1) * Math.pow(x - 1, 3) + c * Math.pow(x - 1, 2); },
  backIn: (x) => { const c = 1.70158; return (c + 1) * x * x * x - c * x * x; },
  elasticOut: (x) => (x === 0 || x === 1 ? x : Math.pow(2, -10 * x) * Math.sin((x * 10 - 0.75) * (2 * Math.PI) / 3) + 1),
};
export const clamp01 = (x) => Math.min(1, Math.max(0, x));
/** 0 before t0, 1 after t1, eased in between. */
export const phase = (t, t0, t1, fn = ease.inOut) => fn(clamp01((t - t0) / Math.max(1e-6, t1 - t0)));
export const lerp = (a, b, k) => a + (b - a) * k;
export const lerp3 = (a, b, k) => [lerp(a[0], b[0], k), lerp(a[1], b[1], k), lerp(a[2], b[2], k)];

// ---------------------------------------------------------------- shaders

const GradeShader = {
  uniforms: {
    tDiffuse: { value: null },
    saturation: { value: 1 }, contrast: { value: 1 },
    lift: { value: new THREE.Vector3() }, gain: { value: new THREE.Vector3(1, 1, 1) },
    vignette: { value: 0 }, grain: { value: 0 }, posterize: { value: 0 }, aberration: { value: 0 },
    frame: { value: 0 }, resolution: { value: new THREE.Vector2(1, 1) },
  },
  vertexShader: `varying vec2 vUv; void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }`,
  fragmentShader: `
    uniform sampler2D tDiffuse; uniform float saturation, contrast, vignette, grain, posterize, frame, aberration;
    uniform vec3 lift, gain; uniform vec2 resolution; varying vec2 vUv;
    float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
    void main() {
      vec3 c = texture2D(tDiffuse, vUv).rgb;
      if (aberration > 0.0) {   // lateral chromatic aberration: red out, blue in, growing to the frame's edge
        vec2 o = (vUv - 0.5) * aberration;
        c.r = texture2D(tDiffuse, vUv + o).r; c.b = texture2D(tDiffuse, vUv - o).b;
      }
      c = c * gain + lift * (1.0 - c);
      float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
      c = mix(vec3(l), c, saturation);
      c = (c - 0.5) * contrast + 0.5;
      vec2 d = vUv - 0.5; d.x *= resolution.x / resolution.y;
      c *= 1.0 - vignette * smoothstep(0.25, 0.85, length(d) * 1.15);
      if (grain > 0.0) c += (hash(floor(vUv * resolution) + frame * 17.0) - 0.5) * grain;
      if (posterize > 0.0) c = floor(c * posterize + 0.5) / posterize;
      gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
    }`,
};

// Wind sway for instanced blades and leaves: displaces by height^2 in the instance's local frame.
function addWind(material, { sway = 0.12, speed = 1.6, heightRef = 1 } = {}) {
  const uniforms = { uTime: { value: 0 }, uSway: { value: sway }, uSpeed: { value: speed }, uRef: { value: heightRef } };
  material.onBeforeCompile = (shader) => {
    Object.assign(shader.uniforms, uniforms);
    shader.vertexShader = shader.vertexShader
      .replace("#include <common>", "#include <common>\nuniform float uTime, uSway, uSpeed, uRef;")
      .replace("#include <begin_vertex>", `#include <begin_vertex>
        float tfH = clamp(position.y / uRef, 0.0, 1.0); tfH *= tfH;
        vec3 tfP = vec3(instanceMatrix[3][0], instanceMatrix[3][1], instanceMatrix[3][2]);
        float tfW = sin(uTime * uSpeed + tfP.x * 0.35 + tfP.z * 0.27) + 0.45 * sin(uTime * uSpeed * 2.3 + tfP.x * 1.3 - tfP.z * 0.9);
        transformed.x += uSway * tfW * tfH;
        transformed.z += uSway * 0.5 * cos(uTime * uSpeed * 0.8 + tfP.z * 0.5 + tfP.x * 0.2) * tfH;`);
  };
  material.customProgramCacheKey = () => "tf_wind";
  return uniforms;
}

// Screen-space passes (GTAO normals, Bokeh depth) render the scene with an override material, which turns glows
// (halo sprites, light shafts, rain, dust, decals) into solid surfaces: dark AO halos and wrong focus around them.
function seeThrough(o) {
  if (!o.visible) return false;
  if (o.isSprite || o.isPoints || o.isLine || o.isLine2 || o.userData.noEdges) return true;
  const m = o.material;
  return !!(m && !Array.isArray(m) && m.transparent && (m.depthWrite === false || m.blending === THREE.AdditiveBlending));
}
function withoutSeeThrough(scene, fn) {
  const hidden = [];
  scene.traverse((o) => { if (seeThrough(o)) { o.visible = false; hidden.push(o); } });
  try { return fn(); } finally { for (const o of hidden) o.visible = true; }
}
class TFGTAOPass extends GTAOPass {
  _overrideVisibility() {
    super._overrideVisibility();
    this.scene.traverse((o) => { if (seeThrough(o)) { o.visible = false; this._visibilityCache.push(o); } });
  }
}
class TFBokehPass extends BokehPass {
  render(...args) { return withoutSeeThrough(this.scene, () => super.render(...args)); }
}

// RenderPixelatedPass finds edges in a second render with a normal material. The sky backdrop and see-through
// effects (shafts, dust) must not take part, or their gradients read as edges: hide them for that render.
class PixelPass extends RenderPixelatedPass {
  render(renderer, writeBuffer) {
    const u = this._fsQuad.material.uniforms;
    u.normalEdgeStrength.value = this.normalEdgeStrength;
    u.depthEdgeStrength.value = this.depthEdgeStrength;
    renderer.setRenderTarget(this._beautyRenderTarget);
    renderer.render(this.scene, this.camera);
    const hidden = [];
    this.scene.traverse((o) => { if (o.userData.noEdges && o.visible) { o.visible = false; hidden.push(o); } });
    const bg = this.scene.background, ov = this.scene.overrideMaterial;
    this.scene.background = null;
    this.scene.overrideMaterial = this._normalMaterial;
    renderer.setRenderTarget(this._normalRenderTarget);
    renderer.render(this.scene, this.camera);
    this.scene.overrideMaterial = ov;
    this.scene.background = bg;
    for (const o of hidden) o.visible = true;
    u.tDiffuse.value = this._beautyRenderTarget.texture;
    u.tDepth.value = this._beautyRenderTarget.depthTexture;
    u.tNormal.value = this._normalRenderTarget.texture;
    renderer.setRenderTarget(this.renderToScreen ? null : writeBuffer);
    if (!this.renderToScreen && this.clear) renderer.clear();
    this._fsQuad.render(renderer);
  }
}

// ---------------------------------------------------------------- the stage

class Stage {
  constructor(opts, meta) {
    this.opts = opts;
    this.seed = opts.seed ?? 1;
    this.look = resolveLook(opts.look || meta.look || "filmic");
    const px = this.look.pixel || 0;
    this.out = [opts.width, opts.height];
    this.size = px > 0 ? [Math.floor(opts.width / px), Math.floor(opts.height / px)] : [opts.width, opts.height];
    this.aspect = this.size[0] / this.size[1];
    this._frameFns = [];
    this._cache = new Map();
    this._loader = new GLTFLoader();
    this.base = opts.sceneUrl;

    const r = new THREE.WebGLRenderer({ antialias: false, preserveDrawingBuffer: true, powerPreference: "high-performance" });
    r.setPixelRatio(1);
    r.setSize(this.size[0], this.size[1], false);
    r.shadowMap.enabled = true;
    r.shadowMap.type = px > 0 ? THREE.PCFShadowMap : THREE.PCFSoftShadowMap;
    r.toneMapping = { aces: THREE.ACESFilmicToneMapping, agx: THREE.AgXToneMapping, neutral: THREE.NeutralToneMapping,
                      none: THREE.NoToneMapping }[this.look.tone];
    if (r.toneMapping === undefined) throw new Error(`look.tone must be aces, agx, neutral or none (got '${this.look.tone}')`);
    r.toneMappingExposure = this.look.exposure;
    document.body.appendChild(r.domElement);
    this.renderer = r;

    this.scene = new THREE.Scene();
    this.camera = new THREE.PerspectiveCamera(35, this.aspect, 0.1, 500);
    this._isoState = null;
  }

  // -------- api handed to scenes
  api() {
    const s = this;
    return {
      THREE, ease, phase, lerp, lerp3, clamp01,
      get scene() { return s.scene; },
      get camera() { return s.camera; },
      get renderer() { return s.renderer; },
      get look() { return s.look; },
      get size() { return s.size; },
      get passes() { return s.passes; },
      seed: s.seed,
      params: s.opts.params || {},
      rng: (stream) => rng(s.seed, stream),
      url: (rel) => new URL(rel, s.base).href,
      onFrame: (fn) => s._frameFns.push(fn),
      add: (...objs) => { s.scene.add(...objs); return objs[0]; },
      persp: (o) => s.persp(o),
      iso: (o) => s.iso(o),
      backdrop: (top, bottom) => s.backdrop(top, bottom),
      sun: (o) => s.sun(o),
      sky: (o) => s.sky(o),
      fog: (color, density) => { s.scene.fog = new THREE.FogExp2(new THREE.Color(color), density); },
      mat: (color, o) => s.mat(color, o),
      box: (size, o) => s.prim(new THREE.BoxGeometry(...size), o),
      cyl: (rTop, rBot, h, o) => s.prim(new THREE.CylinderGeometry(rTop, rBot, h, o?.segs ?? 16), o),
      sphere: (r, o) => s.prim(new THREE.SphereGeometry(r, o?.segs ?? 16, Math.max(6, (o?.segs ?? 16) >> 1)), o),
      load: (rel, o) => s.load(rel, o),
      grass: (o) => s.grass(o),
      foliage: (o) => s.foliage(o),
      dust: (o) => s.dust(o),
      shaft: (o) => s.shaft(o),
      screen: (o) => s.screen(o),
      lamp: (o) => s.lamp(o),
      clip: (rect) => s.clip(rect),
      texture: (rel, o) => s.texture(rel, o),
      pbr: (dir, o) => s.pbr(dir, o),
      hdri: (rel, o) => s.hdri(rel, o),
      tbox: (size, mat, o) => s.tbox(size, mat, o),
      wall: (o) => s.wall(o),
      puddles: (o) => s.puddles(o),
    };
  }

  // -------- cameras
  persp({ fov = 35, pos = [8, 6, 8], target = [0, 1, 0], near = 0.1, far = 500 } = {}) {
    if (!(this.camera instanceof THREE.PerspectiveCamera)) this.camera = new THREE.PerspectiveCamera();
    const c = this.camera;
    Object.assign(c, { fov, near, far, aspect: this.aspect });
    c.position.set(...pos);
    c.lookAt(...target);
    c.updateProjectionMatrix();
    this._isoState = null;
    return c;
  }

  /** Orthographic iso camera. size = world units visible vertically. snap = lock to the pixel grid (no shimmer). */
  iso({ target = [0, 0, 0], yaw = 45, pitch = 30, size = 12, distance = 80, snap = true, roll = 0 } = {}) {
    if (!(this.camera instanceof THREE.OrthographicCamera)) this.camera = new THREE.OrthographicCamera();
    const c = this.camera;
    const hh = size / 2, hw = hh * this.aspect;
    Object.assign(c, { left: -hw, right: hw, top: hh, bottom: -hh, near: 0.1, far: distance * 2 + 200 });
    const yr = THREE.MathUtils.degToRad(yaw), pr = THREE.MathUtils.degToRad(pitch);
    const dir = new THREE.Vector3(Math.sin(yr) * Math.cos(pr), Math.sin(pr), Math.cos(yr) * Math.cos(pr));
    const tgt = new THREE.Vector3(...target);
    c.position.copy(tgt).addScaledVector(dir, distance);
    c.up.set(0, 1, 0);
    c.lookAt(tgt);
    if (roll) c.rotateZ(THREE.MathUtils.degToRad(roll));
    if (snap && this.look.pixel > 0) {
      // Move the camera in its own image plane so world-space texels land on whole pixels.
      c.updateMatrixWorld();
      const texel = size / this.size[1];
      const right = new THREE.Vector3().setFromMatrixColumn(c.matrixWorld, 0);
      const up = new THREE.Vector3().setFromMatrixColumn(c.matrixWorld, 1);
      const x = c.position.dot(right), y = c.position.dot(up);
      c.position.addScaledVector(right, Math.round(x / texel) * texel - x).addScaledVector(up, Math.round(y / texel) * texel - y);
    }
    c.updateProjectionMatrix();
    c.updateMatrixWorld();
    return c;
  }

  // -------- world
  /** Diorama edges: cut everything outside rect [x0, z0, x1, z1] (a train enters through the tile's edge). */
  clip(rect, pad = 0.02) {
    rect = [rect[0] - pad, rect[1] - pad, rect[2] + pad, rect[3] + pad];  // faces on the tile's edge stay
    const P = (nx, nz, d) => new THREE.Plane(new THREE.Vector3(nx, 0, nz), d);
    this.renderer.clippingPlanes = [P(1, 0, -rect[0]), P(-1, 0, rect[2]), P(0, 1, -rect[1]), P(0, -1, rect[3])];
  }

  backdrop(top, bottom) {
    // Painted at the render size (1 texel = 1 pixel, no mipmaps): a small gradient texture streaks when filtered.
    const [w, h] = this.size;
    const cv = document.createElement("canvas");
    cv.width = w; cv.height = h;
    const g = cv.getContext("2d");
    const grd = g.createLinearGradient(0, 0, 0, h);
    grd.addColorStop(0, top); grd.addColorStop(1, bottom ?? top);
    g.fillStyle = grd; g.fillRect(0, 0, w, h);
    const tex = new THREE.CanvasTexture(cv);
    tex.colorSpace = THREE.SRGBColorSpace;
    tex.generateMipmaps = false;
    tex.minFilter = tex.magFilter = THREE.NearestFilter;
    this.scene.background = tex;
  }

  sky({ top = "#9cc7ff", ground = "#6b5a45", intensity = 0.8 } = {}) {
    const h = new THREE.HemisphereLight(new THREE.Color(top), new THREE.Color(ground), intensity);
    this.scene.add(h);
    return h;
  }

  /** Directional sun. azimuth: degrees from +Z toward +X; elevation: degrees above the horizon. */
  sun({ azimuth = 135, elevation = 35, color = "#fff1d6", intensity = 3, target = [0, 0, 0], shadow = 14, mapSize = 2048 } = {}) {
    const l = new THREE.DirectionalLight(new THREE.Color(color), intensity);
    const a = THREE.MathUtils.degToRad(azimuth), e = THREE.MathUtils.degToRad(elevation);
    const d = new THREE.Vector3(Math.sin(a) * Math.cos(e), Math.sin(e), Math.cos(a) * Math.cos(e));
    l.target.position.set(...target);
    l.position.copy(l.target.position).addScaledVector(d, 60);
    if (shadow) {
      l.castShadow = true;
      Object.assign(l.shadow.camera, { left: -shadow, right: shadow, top: shadow, bottom: -shadow, near: 1, far: 160 });
      l.shadow.mapSize.set(mapSize, mapSize);
      l.shadow.bias = -0.0004;
      l.shadow.normalBias = 0.02;
    }
    this.scene.add(l, l.target);
    return l;
  }

  mat(color, { rough = 0.8, metal = 0, emissive = null, emissiveIntensity = 1, flat = false, side = null, opacity = 1 } = {}) {
    const key = JSON.stringify([color, rough, metal, emissive, emissiveIntensity, flat, side, opacity]);
    if (!this._cache.has(key)) {
      const m = new THREE.MeshStandardMaterial({ color: new THREE.Color(color), roughness: rough, metalness: metal, flatShading: flat });
      if (emissive) { m.emissive = new THREE.Color(emissive); m.emissiveIntensity = emissiveIntensity; }
      if (side === "double") m.side = THREE.DoubleSide;
      if (opacity < 1) { m.transparent = true; m.opacity = opacity; }
      this._cache.set(key, m);
    }
    return this._cache.get(key);
  }

  prim(geo, { color = "#cccccc", mat = null, at = [0, 0, 0], rot = [0, 0, 0], scale = null, shadow = true, parent = null, segs: _s, ...m } = {}) {
    const mesh = new THREE.Mesh(geo, mat || this.mat(color, m));
    mesh.position.set(...at);
    mesh.rotation.set(...rot.map(THREE.MathUtils.degToRad));
    if (scale) mesh.scale.set(...(Array.isArray(scale) ? scale : [scale, scale, scale]));
    mesh.castShadow = shadow; mesh.receiveShadow = true;
    (parent || this.scene).add(mesh);
    return mesh;
  }

  /** Load a GLB (forma output, catalog model). Paths are relative to the scene file. Returns a fresh clone. */
  async load(rel, { at = [0, 0, 0], rot = [0, 0, 0], scale = 1, shadow = true, parent = null } = {}) {
    const href = new URL(rel, this.base).href;
    if (!this._cache.has(href)) this._cache.set(href, this._loader.loadAsync(href));
    const gltf = await this._cache.get(href);
    const obj = gltf.scene.clone(true);
    obj.position.set(...at);
    obj.rotation.set(...rot.map(THREE.MathUtils.degToRad));
    obj.scale.setScalar(scale);
    obj.traverse((o) => { if (o.isMesh) { o.castShadow = shadow; o.receiveShadow = true; } });
    (parent || this.scene).add(obj);
    return obj;
  }

  _blade(segs = 4) {
    const pos = [], col = [], nor = [], idx = [];
    for (let i = 0; i <= segs; i++) {
      const y = i / segs, w = 0.5 * (1 - y) ** 0.9;
      pos.push(-w, y, 0, w, y, 0);
      const c = 0.35 + 0.65 * y;
      col.push(c, c, c, c, c, c);
      nor.push(0, 0.9, 0.44, 0, 0.9, 0.44);
      if (i < segs) { const a = i * 2; idx.push(a, a + 1, a + 2, a + 1, a + 3, a + 2); }
    }
    const g = new THREE.BufferGeometry();
    g.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3));
    g.setAttribute("normal", new THREE.Float32BufferAttribute(nor, 3));
    g.setAttribute("color", new THREE.Float32BufferAttribute(col, 3));
    g.setIndex(idx);
    return g;
  }

  /** Instanced wind-blown grass. rect = [x0, z0, x1, z1]; mask(x, z) -> 0..1 keeps a blade with that probability. */
  grass({ name = "grass", rect, density = 60, height = [0.25, 0.6], width = 0.05, colors = ["#6f8a3a", "#8a9a45", "#a9a35a", "#566f2e"],
          y = 0, mask = null, sway = 0.12, speed = 1.6, max = 120000 } = {}) {
    const R = rng(this.seed, name);
    const area = (rect[2] - rect[0]) * (rect[3] - rect[1]);
    const n = Math.min(max, Math.round(area * density));
    const mat = new THREE.MeshStandardMaterial({ vertexColors: true, side: THREE.DoubleSide, roughness: 0.9 });
    const wind = addWind(mat, { sway, speed, heightRef: 1 });
    const mesh = new THREE.InstancedMesh(this._blade(), mat, n);
    const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), col = new THREE.Color();
    const palette = colors.map((c) => new THREE.Color(c));
    let k = 0;
    for (let i = 0; i < n * 3 && k < n; i++) {
      const x = R.range(rect[0], rect[2]), z = R.range(rect[1], rect[3]);
      if (mask && R.next() > mask(x, z)) continue;
      const h = R.range(height[0], height[1]);
      e.set(R.range(-0.25, 0.25), R.range(0, Math.PI), R.range(-0.25, 0.25));
      m4.compose(new THREE.Vector3(x, typeof y === "function" ? y(x, z) : y, z), q.setFromEuler(e), new THREE.Vector3(width * R.range(0.7, 1.4), h, 1));
      mesh.setMatrixAt(k, m4);
      col.copy(R.pick(palette)).multiplyScalar(R.range(0.8, 1.15));
      mesh.setColorAt(k, col);
      k++;
    }
    mesh.count = k;
    mesh.receiveShadow = true;
    mesh.frustumCulled = false;
    this.scene.add(mesh);
    this._frameFns.push((t) => { wind.uTime.value = t; });
    return mesh;
  }

  /** Instanced leaves scattered in an ellipsoid (tree crowns, ivy, bushes), fluttering in the wind. */
  foliage({ name = "foliage", center = [0, 3, 0], radius = [1.5, 1.2, 1.5], count = 1500, leaf = 0.22,
            colors = ["#4f6b2a", "#3d5a22", "#6a7f34", "#2f4a1c"], sway = 0.05, speed = 2.2, shell = 0.6 } = {}) {
    const R = rng(this.seed, name);
    const geo = new THREE.PlaneGeometry(1, 1).translate(0, 0.5, 0);
    const mat = new THREE.MeshStandardMaterial({ side: THREE.DoubleSide, roughness: 0.85 });
    const wind = addWind(mat, { sway, speed, heightRef: 1 });
    const mesh = new THREE.InstancedMesh(geo, mat, count);
    const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), col = new THREE.Color();
    const palette = colors.map((c) => new THREE.Color(c));
    for (let i = 0; i < count; i++) {
      // Points biased to the outer shell so the crown reads as a mass, not a cloud.
      let v;
      do { v = new THREE.Vector3(R.range(-1, 1), R.range(-1, 1), R.range(-1, 1)); } while (v.lengthSq() > 1);
      const r = shell + (1 - shell) * Math.sqrt(v.length());
      v.normalize().multiplyScalar(r);
      const p = new THREE.Vector3(center[0] + v.x * radius[0], center[1] + v.y * radius[1], center[2] + v.z * radius[2]);
      e.set(R.range(-1.2, 1.2), R.range(0, Math.PI * 2), R.range(-1.2, 1.2));
      const s = leaf * R.range(0.7, 1.3);
      m4.compose(p, q.setFromEuler(e), new THREE.Vector3(s, s, s));
      mesh.setMatrixAt(i, m4);
      // Sunlit top, darker underside: fake crown self-shadowing.
      const shade = 0.55 + 0.45 * (v.y * 0.5 + 0.5);
      col.copy(R.pick(palette)).multiplyScalar(shade * R.range(0.85, 1.15));
      mesh.setColorAt(i, col);
    }
    mesh.castShadow = true; mesh.receiveShadow = true;
    mesh.frustumCulled = false;
    this.scene.add(mesh);
    this._frameFns.push((t) => { wind.uTime.value = t; });
    return mesh;
  }

  /** Dust motes / fireflies drifting in a box [x0, y0, z0, x1, y1, z1]; a pure function of t. */
  dust({ name = "dust", box, count = 300, color = "#fff2c8", size = 2, rise = 0.08, drift = 0.25, opacity = 0.8 } = {}) {
    const R = rng(this.seed, name);
    const base = new Float32Array(count * 3), ph = new Float32Array(count);
    for (let i = 0; i < count; i++) {
      base[i * 3] = R.range(box[0], box[3]); base[i * 3 + 1] = R.range(box[1], box[4]); base[i * 3 + 2] = R.range(box[2], box[5]);
      ph[i] = R.range(0, 100);
    }
    const geo = new THREE.BufferGeometry();
    const pos = new Float32Array(count * 3);
    geo.setAttribute("position", new THREE.BufferAttribute(pos, 3));
    const mat = new THREE.PointsMaterial({ color: new THREE.Color(color), size: this.look.pixel > 0 ? Math.max(1, Math.round(size / 2)) : size,
      sizeAttenuation: false, transparent: true, opacity, blending: THREE.AdditiveBlending, depthWrite: false });
    const pts = new THREE.Points(geo, mat);
    pts.frustumCulled = false;
    pts.userData.noEdges = true;
    this.scene.add(pts);
    const hgt = box[4] - box[1];
    this._frameFns.push((t) => {
      for (let i = 0; i < count; i++) {
        const p = ph[i];
        pos[i * 3] = base[i * 3] + Math.sin(t * 0.5 + p) * drift;
        pos[i * 3 + 1] = box[1] + ((base[i * 3 + 1] - box[1] + t * rise * (0.5 + (p % 1))) % hgt);
        pos[i * 3 + 2] = base[i * 3 + 2] + Math.cos(t * 0.4 + p * 1.3) * drift;
      }
      geo.attributes.position.needsUpdate = true;
    });
    return pts;
  }

  /** A visible light shaft (fake volumetric beam) from -> to, soft at the edges, fading along its length. */
  shaft({ from, to, r0 = 0.3, r1 = 1.2, color = "#ffe3a8", intensity = 0.35, flicker = 0.08, name = "shaft" } = {}) {
    const a = new THREE.Vector3(...from), b = new THREE.Vector3(...to);
    const len = a.distanceTo(b);
    const geo = new THREE.CylinderGeometry(r0, r1, len, 32, 8, true).translate(0, -len / 2, 0);
    const mat = new THREE.ShaderMaterial({
      transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide, clipping: true,
      uniforms: { uColor: { value: new THREE.Color(color) }, uI: { value: intensity }, uLen: { value: len } },
      vertexShader: `#include <clipping_planes_pars_vertex>
        varying float vY; varying vec3 vN; varying vec3 vV;
        void main() { vY = -position.y; vec4 mvPosition = modelViewMatrix * vec4(position, 1.0);
          vN = normalize(normalMatrix * normal); vV = isOrthographic ? vec3(0.0, 0.0, 1.0) : normalize(-mvPosition.xyz); gl_Position = projectionMatrix * mvPosition;
          #include <clipping_planes_vertex>
        }`,
      fragmentShader: `#include <clipping_planes_pars_fragment>
        uniform vec3 uColor; uniform float uI, uLen; varying float vY; varying vec3 vN; varying vec3 vV;
        void main() {
          #include <clipping_planes_fragment>
          float along = clamp(vY / uLen, 0.0, 1.0);
          float core = pow(abs(dot(normalize(vN), normalize(vV))), 1.6);
          float a = core * smoothstep(0.0, 0.08, along) * pow(1.0 - along, 1.3) * uI;
          gl_FragColor = vec4(uColor * a, a); }`,
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.position.copy(a);
    mesh.quaternion.setFromUnitVectors(new THREE.Vector3(0, -1, 0), b.clone().sub(a).normalize());
    mesh.renderOrder = 10;
    mesh.userData.noEdges = true;
    this.scene.add(mesh);
    const R = rng(this.seed, name), p = R.range(0, 10);
    if (flicker) this._frameFns.push((t) => { mat.uniforms.uI.value = intensity * (1 - flicker + flicker * (0.5 + 0.5 * Math.sin(t * 1.3 + p) * Math.sin(t * 0.7 + p * 2))); });
    return mesh;
  }

  /** An emissive canvas screen (CRT, signboard, phone). draw(g, t, w, h) paints it each frame. */
  screen({ w = 0.5, h = 0.4, px = [160, 120], at = [0, 1, 0], rot = [0, 0, 0], draw, glow = 2.0, scanlines = true, light = 0 } = {}) {
    const cv = document.createElement("canvas");
    cv.width = px[0]; cv.height = px[1];
    const g = cv.getContext("2d");
    const tex = new THREE.CanvasTexture(cv);
    tex.colorSpace = THREE.SRGBColorSpace;
    tex.magFilter = THREE.NearestFilter;
    const mat = new THREE.MeshBasicMaterial({ map: tex, toneMapped: false });
    mat.color.setScalar(glow);
    const mesh = new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat);
    mesh.position.set(...at);
    mesh.rotation.set(...rot.map(THREE.MathUtils.degToRad));
    this.scene.add(mesh);
    let pl = null;
    if (light) { pl = new THREE.PointLight(0xffffff, light, 3, 2); mesh.add(pl); pl.position.set(0, 0, 0.3); }
    this._frameFns.push((t) => {
      draw(g, t, px[0], px[1]);
      if (scanlines) { g.fillStyle = "rgba(0,0,0,0.25)"; for (let y = 0; y < px[1]; y += 2) g.fillRect(0, y, px[0], 1); }
      tex.needsUpdate = true;
      if (pl) {
        // the room glow takes the screen's average colour
        const d = g.getImageData(px[0] >> 1, px[1] >> 1, 1, 1).data;
        pl.color.setRGB(d[0] / 255, d[1] / 255, d[2] / 255, THREE.SRGBColorSpace);
      }
    });
    return mesh;
  }

  /** A glowing lamp: emissive bulb + point light; intensity can be a function of t (blink, fade on a cue). */
  lamp({ at, color = "#ffb45a", radius = 0.06, intensity = 2, range = 6, power = null, shadow = false } = {}) {
    const bulb = new THREE.Mesh(new THREE.SphereGeometry(radius, 12, 8), new THREE.MeshBasicMaterial({ color: new THREE.Color(color), toneMapped: false }));
    bulb.position.set(...at);
    const pl = new THREE.PointLight(new THREE.Color(color), intensity, range, 2);
    pl.castShadow = shadow;
    bulb.add(pl);
    this.scene.add(bulb);
    const base = new THREE.Color(color);
    if (power) this._frameFns.push((t) => {
      const k = power(t);
      pl.intensity = intensity * k;
      bulb.material.color.copy(base).multiplyScalar(0.15 + 2.5 * k);
    });
    else bulb.material.color.copy(base).multiplyScalar(2.5);
    return bulb;
  }

  // -------- photographic materials (PBR texture sets tiled in metres, HDRI light)
  async texture(rel, { srgb = true } = {}) {
    const href = new URL(rel, this.base).href;
    const key = "tex:" + href + srgb;
    if (!this._cache.has(key)) {
      this._cache.set(key, new THREE.TextureLoader().loadAsync(href).then((t) => {
        t.colorSpace = srgb ? THREE.SRGBColorSpace : THREE.NoColorSpace;
        t.wrapS = t.wrapT = THREE.RepeatWrapping;
        t.anisotropy = this.renderer.capabilities.getMaxAnisotropy();
        return t;
      }));
    }
    return this._cache.get(key);
  }

  /** A PBR material from a texture-set folder (diff.jpg, nor.jpg, rough.jpg, ao.jpg; missing maps are skipped).
   *  tile = metres one texture repeat covers (pair with tbox / wall, whose UVs are in metres). */
  async pbr(dir, { tile = 2, tint = "#ffffff", rough = 1, normal = 1, metal = 0, ao = 1, maps = ["diff", "nor", "rough", "ao"], env = 1 } = {}) {
    const d = dir.endsWith("/") ? dir : dir + "/";
    const get = async (m, srgb) => (maps.includes(m) ? (await this.texture(d + m + ".jpg", { srgb })).clone() : null);
    const [map, nor, rgh, occ] = await Promise.all([get("diff", true), get("nor", false), get("rough", false), get("ao", false)]);
    for (const t of [map, nor, rgh, occ]) if (t) { t.repeat.set(1 / tile, 1 / tile); t.needsUpdate = true; }
    const m = new THREE.MeshStandardMaterial({ color: new THREE.Color(tint), map, normalMap: nor, roughnessMap: rgh, aoMap: occ,
      roughness: rough, metalness: metal, aoMapIntensity: ao, envMapIntensity: env });
    if (nor) m.normalScale.set(normal, normal);
    return m;
  }

  /** Light (and optionally background) from an equirectangular .hdr. */
  async hdri(rel, { intensity = 1, rotation = 0, background = false, blur = 0 } = {}) {
    const href = new URL(rel, this.base).href;
    const tex = await new HDRLoader().loadAsync(href);
    tex.mapping = THREE.EquirectangularReflectionMapping;
    this.scene.environment = tex;
    this.scene.environmentIntensity = intensity;
    this.scene.environmentRotation.y = THREE.MathUtils.degToRad(rotation);
    if (background) { this.scene.background = tex; this.scene.backgroundBlurriness = blur; this.scene.backgroundRotation.y = THREE.MathUtils.degToRad(rotation); }
    return tex;
  }

  /** A box whose UVs are in metres on every face, so a pbr() texture keeps its real size on any box. */
  tbox(size, mat, { at = [0, 0, 0], rot = [0, 0, 0], shadow = true, parent = null } = {}) {
    const [w, h, d] = size;
    const g = new THREE.BoxGeometry(w, h, d);
    const uv = g.attributes.uv, dims = [[d, h], [d, h], [w, d], [w, d], [w, h], [w, h]];  // px nx py ny pz nz
    for (let f = 0; f < 6; f++) for (let k = 0; k < 4; k++) { const i = f * 4 + k; uv.setXY(i, uv.getX(i) * dims[f][0], uv.getY(i) * dims[f][1]); }
    const mesh = new THREE.Mesh(g, mat);
    mesh.position.set(...at); mesh.rotation.set(...rot.map(THREE.MathUtils.degToRad));
    mesh.castShadow = shadow; mesh.receiveShadow = true;
    (parent || this.scene).add(mesh);
    return mesh;
  }

  /** A wall slab (len x h, thickness t) with real openings: holes = [{x, y, w, h, arch}] in wall coordinates
   *  (x along the wall from its left end, y up from its foot); arch = true gives a semicircular head.
   *  UVs in metres. at = foot of the wall's left end; ry = rotation about Y (degrees). */
  wall({ len, h, t = 0.3, holes = [], mat, at = [0, 0, 0], ry = 0, parent = null }) {
    const shape = new THREE.Shape();
    shape.moveTo(0, 0); shape.lineTo(len, 0); shape.lineTo(len, h); shape.lineTo(0, h); shape.lineTo(0, 0);
    for (const o of holes) {
      const p = new THREE.Path();
      if (o.arch) {
        const r = o.w / 2, yb = o.y + o.h - r;
        p.moveTo(o.x, o.y); p.lineTo(o.x + o.w, o.y); p.lineTo(o.x + o.w, yb);
        p.absarc(o.x + r, yb, r, 0, Math.PI, false); p.lineTo(o.x, o.y);
      } else {
        p.moveTo(o.x, o.y); p.lineTo(o.x + o.w, o.y); p.lineTo(o.x + o.w, o.y + o.h); p.lineTo(o.x, o.y + o.h); p.lineTo(o.x, o.y);
      }
      shape.holes.push(p);
    }
    const g = new THREE.ExtrudeGeometry(shape, { depth: t, bevelEnabled: false, curveSegments: 12 });
    const mesh = new THREE.Mesh(g, mat);
    mesh.position.set(...at); mesh.rotation.y = THREE.MathUtils.degToRad(ry);
    mesh.castShadow = true; mesh.receiveShadow = true;
    (parent || this.scene).add(mesh);
    return mesh;
  }

  /** A planar mirror for wet ground / puddles with rain ripples disturbing the reflection (pure function of t). */
  puddles({ size = [6, 40], at = [0, 0, 0], tint = "#7a7f88", res = 0.6, rain = 1.0, density = 2.5 } = {}) {
    const shader = {
      name: "TFRippleReflector",
      uniforms: { color: { value: null }, tDiffuse: { value: null }, textureMatrix: { value: null },
                  uTime: { value: 0 }, uRain: { value: rain }, uDensity: { value: density } },
      vertexShader: `uniform mat4 textureMatrix; varying vec4 vUv; varying vec3 vW;
        #include <common>
        #include <logdepthbuf_pars_vertex>
        void main() { vUv = textureMatrix * vec4(position, 1.0); vW = (modelMatrix * vec4(position, 1.0)).xyz;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
          #include <logdepthbuf_vertex>
        }`,
      fragmentShader: `uniform vec3 color; uniform sampler2D tDiffuse; uniform float uTime, uRain, uDensity;
        varying vec4 vUv; varying vec3 vW;
        #include <logdepthbuf_pars_fragment>
        vec2 h2(vec2 p) { p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))); return fract(sin(p) * 43758.5453); }
        void main() {
          #include <logdepthbuf_fragment>
          vec2 p = vW.xz * uDensity, c = floor(p), off = vec2(0.0);
          for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {        // one raindrop ring per cell
            vec2 cell = c + vec2(float(i), float(j)), hp = h2(cell);
            float ph = fract(uTime * (0.9 + hp.x * 0.6) + hp.y);
            vec2 d = p - (cell + hp); float r = length(d);
            float ring = sin((r - ph * 0.9) * 38.0) * smoothstep(0.0, 0.05, ph * 0.9 - r + 0.05) * smoothstep(0.35, 0.0, r - ph * 0.9) * (1.0 - ph);
            off += (r > 1e-4 ? d / r : vec2(0.0)) * ring;
          }
          vec4 uv = vUv; uv.xy += off * 0.012 * uRain * uv.w;
          vec4 base = texture2DProj(tDiffuse, uv);
          gl_FragColor = vec4(base.rgb * color, 1.0);   // tint = how much the wet ground reflects
          #include <tonemapping_fragment>
          #include <colorspace_fragment>
        }`,
    };
    const m = new Reflector(new THREE.PlaneGeometry(size[0], size[1]), {
      textureWidth: Math.round(this.size[0] * res), textureHeight: Math.round(this.size[1] * res), color: new THREE.Color(tint), clipBias: 0.002, shader });
    m.rotation.x = -Math.PI / 2; m.position.set(...at);
    this.scene.add(m);
    this._frameFns.push((t) => { m.material.uniforms.uTime.value = t; });
    return m;
  }

  // -------- post
  build() {
    const L = this.look, [w, h] = this.size, r = this.renderer;
    const target = new THREE.WebGLRenderTarget(w, h, { type: THREE.HalfFloatType, samples: L.pixel > 0 ? 0 : 4 });
    const comp = new EffectComposer(r, target);
    comp.setPixelRatio(1);
    comp.setSize(w, h);
    this.passes = {};
    if (L.pixel > 0) {
      const p = new PixelPass(1, this.scene, this.camera, { normalEdgeStrength: L.edges?.normal ?? 0, depthEdgeStrength: L.edges?.depth ?? 0 });
      if (!L.edges) { p.normalEdgeStrength = 0; p.depthEdgeStrength = 0; }
      comp.addPass(this.passes.render = p);
    } else {
      comp.addPass(this.passes.render = new RenderPass(this.scene, this.camera));
    }
    if (L.ao) {
      const ao = new TFGTAOPass(this.scene, this.camera, w, h);
      ao.updateGtaoMaterial({ radius: L.ao.radius });
      ao.blendIntensity = L.ao.intensity;
      comp.addPass(this.passes.ao = ao);
    }
    if (L.dof) {
      comp.addPass(this.passes.dof = new TFBokehPass(this.scene, this.camera, { focus: L.dof.focus ?? 10, aperture: L.dof.aperture ?? 0.002, maxblur: L.dof.maxblur ?? 0.008 }));
    }
    if (L.bloom) comp.addPass(this.passes.bloom = new UnrealBloomPass(new THREE.Vector2(w, h), L.bloom.strength, L.bloom.radius, L.bloom.threshold));
    comp.addPass(new OutputPass());
    const grade = new ShaderPass(GradeShader);
    const G = L.grade, u = grade.uniforms;
    u.saturation.value = G.saturation; u.contrast.value = G.contrast;
    u.lift.value.set(...G.lift); u.gain.value.set(...G.gain);
    u.vignette.value = G.vignette; u.grain.value = G.grain; u.posterize.value = G.posterize;
    u.aberration.value = G.aberration ?? 0;
    u.resolution.value.set(w, h);
    comp.addPass(this.passes.grade = grade);
    this.composer = comp;
  }

  /** Pose the world for scene time t, render, return a PNG data URL of the (render-size) frame. */
  frame(t, update, api, index = 0) {
    for (const fn of this._frameFns) fn(t);
    if (update) update(api, t);
    // A scene may swap persp <-> iso in update(): keep the passes pointed at the live camera.
    for (const p of Object.values(this.passes)) if ("camera" in p) p.camera = this.camera;
    this.passes.grade.uniforms.frame.value = index % 997;
    this.composer.render();
    return this.renderer.domElement.toDataURL("image/png");
  }
}

// ---------------------------------------------------------------- entry (called by render.mjs)

export async function boot(opts) {
  const mod = await import(opts.sceneUrl);
  const meta = mod.meta || {};
  for (const k of Object.keys(meta)) if (!META_KEYS.includes(k)) throw new Error(`meta: unknown key '${k}' (known: ${META_KEYS.join(", ")})`);
  if (typeof mod.setup !== "function") throw new Error("scene must export async function setup(tf, params)");
  const stage = new Stage(opts, meta);
  const api = stage.api();
  await mod.setup(api, opts.params || {});
  stage.build();
  window.__tf = { frame: (t, i) => stage.frame(t, mod.update, api, i) };
  const gl = stage.renderer.getContext();
  const dbg = gl.getExtension("WEBGL_debug_renderer_info");
  return {
    gpu: dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : "unknown",
    size: stage.size, pixel: stage.look.pixel || 0, look: stage.look.name,
    seconds: meta.seconds ?? null, description: meta.description ?? "",
  };
}
