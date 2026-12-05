# three.js mode (THREE_SPEC)

A second camera next to Godot. A **three.js scene** is a JavaScript module; `tf` films it frame by frame
in headless Chrome on the GPU and streams the frames into ffmpeg, exactly like Godot's frame stream. Use it for
shots whose look Godot does not give us cheaply: 3D pixel-art dioramas (the @eddietree technique), stylised
inserts, maps and explainers, hero shots of one object with heavy post. Godot stays the engine for toon actors,
sets, crowds and gags. Models for either engine can be made with **forma** (below).

Added 2026-12-05 at the user's request ("make a three.js mode too to make our videos look better").

## Commands

```bash
python pipeline/tf.py three still SCENE [--t 2.5]            # one still   -> output/three/<scene>_<t>.png
python pipeline/tf.py three still SCENE --times 0,2,4,6      # contact sheet -> output/three/<scene>_sheet.png
python pipeline/tf.py three render SCENE [--seconds 8] [--fps 30]   # clip -> output/three/<scene>.mp4
#   common: --size 1080x1920  --seed N  --params '{"k": 1}'  --look pixel_diorama | '{"base": "filmic", ...}'  --out FILE
python pipeline/tf.py forma NAME [NAME...] | --all           # library/forma/NAME.forma -> NAME.glb (+ NAME.png preview)
```

SCENE is a repo path (`library/three/scenes/level_crossing.js`, `episodes/<id>/three/hook.js`) or a bare name in
`library/three/scenes/`. Speed on the RTX 4050: ~57 frames/s for the 270x480 pixel look, a few frames/s at full HD
with AO. The first run installs `pipeline/three/node_modules` (three, puppeteer-core; git-ignored). Chrome is
found automatically; set `"chrome"` (and `"node"`) in `config.local.json` to override. The driver forces the
discrete GPU and prints which one it got; a software renderer prints a warning.

## In an episode

Any shot can be filmed by three.js instead of Godot:

```json
{"name": "crossing", "duration": 5.0, "camera": {...},
 "three": {"scene": "three/crossing.js", "t0": 1.0, "params": {}, "look": "pixel_diorama", "seed": 1}}
```

- `scene`: relative to the episode folder, or repo-relative when it starts with `library/`.
- `t0`: scene time at the shot's first frame (the shot shows `t0 .. t0 + duration`).
- `params`, `look`, `seed`: passed to the scene (optional).

`tf storyboard`, `tf shot` and `tf render` film these shots with three.js at the shot's exact frame count and
resolution and splice them in; sound, captions and transitions are added over the picture as usual. Godot still
needs a `camera` for the shot (the episode schema requires one) and still renders its own picture, which is thrown
away. `tf framing` does not see into three.js shots: check them by eye. Example: `episodes/three_demo`.

## Writing a scene

```js
export const meta = { look: "pixel_diorama", seconds: 8, description: "one line" };

export async function setup(tf, params) {          // build the world once
  tf.backdrop("#4d6f99", "#f2ad74");               // sky gradient behind everything
  tf.sun({ azimuth: 215, elevation: 22, color: "#ffb36b", intensity: 4 });
  tf.sky({ top: "#a9c4e6", ground: "#b07a4a", intensity: 1.5 });
  await tf.load("../../forma/crossing_hut.glb", { at: [-3, 0, -3.6] });
  tf.grass({ rect: [-5, -8, 5, 8], density: 900 });
}

export function update(tf, t) {                     // pose everything for scene time t
  tf.iso({ target: [0, 1, 0], yaw: 24, pitch: 50, size: 26 });
}
```

Rules (the engine's rules 1-2 applied to JS):
- `update(tf, t)` is a **pure function of t**. Stills and storyboards ask for any t in any order.
- Randomness only via `tf.rng("stream")` (seeded per scene + seed + stream). Never `Math.random`, `Date`, `performance.now`.
- Metres, Y up. Positions live in the scene file, like a gag script; episodes only name the scene.
- Paths in `tf.load` / `tf.url` are relative to the scene file. Everything must live inside the repository.

### The `tf` object

| | |
|---|---|
| `THREE`, `scene`, `camera`, `renderer`, `size` (render size), `look`, `passes`, `params`, `seed` | raw access |
| `rng(stream)` | `.next() .range(a,b) .int(a,b) .pick(arr) .chance(p)` |
| `ease.{linear,in,out,inOut,backOut,backIn,elasticOut}`, `phase(t, t0, t1, ease)`, `lerp`, `lerp3`, `clamp01` | motion (docs/MOTION_SPEC.md) |
| `iso({target, yaw, pitch, size, distance, snap=true, roll})` | orthographic camera; `size` = metres visible vertically; `snap` locks it to the pixel grid in pixel looks (no shimmer when it moves) |
| `persp({fov, pos, target})` | perspective camera |
| `backdrop(top, bottom)`, `sky({top, ground, intensity})`, `sun({azimuth, elevation, color, intensity, target, shadow, mapSize})`, `fog(color, density)` | world light |
| `box([w,h,d], o)`, `cyl(rTop, rBot, h, o)`, `sphere(r, o)` | primitives; `o = {color, at, rot (deg), scale, rough, metal, emissive, parent, shadow}` |
| `mat(color, {rough, metal, emissive, emissiveIntensity, flat, side, opacity})` | cached material |
| `load(path, {at, rot, scale, parent, shadow})` | GLB (forma output, a catalog model); returns a fresh clone |
| `grass({name, rect, density, height, width, colors, mask(x,z), y, sway, speed})` | instanced wind-blown blades |
| `foliage({name, center, radius, count, leaf, colors, sway, shell})` | tree crowns, bushes, ivy: instanced leaves |
| `dust({name, box, count, color, size, rise, drift})` | motes / fireflies |
| `shaft({from, to, r0, r1, color, intensity, flicker})` | a visible light beam (light you can see) |
| `lamp({at, color, radius, intensity, range, power(t)})` | glowing bulb + point light; `power(t)` blinks / fades it |
| `screen({w, h, px, at, rot, draw(g, t, w, h), glow, scanlines, light})` | emissive canvas screen (CRT, phone, sign) |
| `clip([x0, z0, x1, z1])` | diorama edges: everything outside is cut (a train enters through the tile edge) |
| `pbr(dir, {tile, tint, rough, normal, metal, ao, maps, env})` | async: a scanned PBR material from a texture-set folder (`diff/nor/rough/ao.jpg`, e.g. `../polyhaven/brick_4`); `tile` = metres one repeat covers |
| `texture(rel, {srgb})` | async: a cached, repeat-wrapped texture |
| `hdri(rel, {intensity, rotation, background, blur})` | async: light and reflections from an equirectangular `.hdr` |
| `tbox([w,h,d], mat, {at, rot, shadow, parent})` | a box whose UVs are in metres on every face, so a `pbr()` texture keeps its real size |
| `wall({len, h, t, holes:[{x, y, w, h, arch}], mat, at, ry})` | a wall slab with real openings (arched or square): windows you can see into, shop fronts |
| `puddles({size, at, tint, res, rain, density})` | a planar mirror with raindrop ripples disturbing the reflection; lay a wet ground texture with an `alphaMap` over it to cut puddles |
| `onFrame(fn(t))`, `add(obj)`, `url(rel)` | hooks |

### Looks

| look | what it is |
|---|---|
| `pixel_diorama` | 3D pixel art: renders at width/4 (270x480 for a Short), depth + normal edge highlights, bloom on emissives, colour steps (`posterize`), nearest-neighbour upscale. Pair with `tf.iso`. |
| `filmic` | full resolution, MSAA, GTAO contact shadows, highlight bloom, optional depth of field, grain, vignette |
| `toon_bright` | the house bright look (AGENTS.md rule 5): AgX, saturated, high key, light vignette |

Override any part: `{"base": "filmic", "dof": {"focus": 12, "aperture": 0.002, "maxblur": 0.01}, "grade": {"saturation": 1.2}}`.
Keys: `pixel, edges{normal, depth}, ao{radius, intensity}, bloom{strength, radius, threshold}, dof{focus, aperture,
maxblur}, tone (aces|agx|neutral|none), exposure, grade{saturation, contrast, lift, gain, vignette, grain, posterize, aberration}`
(`aberration` ≈ 0.002-0.003: lateral colour fringing toward the frame edge, like a real lens).
Unknown keys are errors. A scene can drive a pass per frame through `tf.passes` (e.g. rack focus on `tf.passes.dof`).
See-through things (sprites, points, additive or non-depth-writing transparents, `userData.noEdges`) are kept out of the
pixel edge pass, the GTAO normal pass and the Bokeh depth pass; otherwise a glow halo or light shaft renders as a
solid black block in AO and pulls focus. Shafts and dust are flagged already; for your own see-through objects use
additive blending / `depthWrite: false`, or set `obj.userData.noEdges = true`.

## Photographic assets (Poly Haven)

Scanned CC0 textures and HDRIs from Poly Haven make a filmic set read as real: plaster, brick, asphalt, corrugated
iron, planks; a night-street HDRI for reflections. They are listed in `library/three/assets.json` (id, type, maps, res)
and fetched by `python pipeline/three/fetch_assets.py` (`--dry` lists files and sizes; ask the user before a new
download) into `library/three/polyhaven/<id>/` (git-ignored). Record every asset in `library/three/SOURCES.md`.
In a scene: `const brick = await tf.pbr("../polyhaven/brick_4", {tile: 1.2})`, then `tf.tbox([...], brick)` or
`tf.wall({..., mat: brick})`. Tint one plaster scan per house (`m.clone(); m.color.set(...)`) for a colourful street.

Lessons from `lambretta_rain.js` (the reference filmic scene):
- Hollow facades: a `wall()` with openings plus a dark mass *behind* the window rooms (not touching them), or the
  rooms and the shop vanish inside it.
- Rolling shutters: the corrugation runs across (rotate the texture 90°), or it moirés at a grazing angle.
- Practical lights inside a small room blow out fast: a shop needs ~5-10 intensity, not 40.
- Wet ground = dark, glossy asphalt plus puddles placed where they reflect something (under the hero, along a lit shopfront).
- Debug views: give the scene params like `{"rain": 0, "cam": "wide"}` and look at the whole set before judging the shot.

## forma (modelling)

[forma](https://github.com/wrong-nebula/forma) (GPL-3.0 tool; its output models are ours) is a headless,
agent-first modeller: a model is a short text script (Forma-Pipe), evaluated in ~20 ms to a watertight GLB. We run
the pinned `forma-3d@0.4.5` through `npx` (WASM, no Rust needed). Use it when the catalog (`tf props`) and the
download-first search (AGENTS.md rule 8) have nothing that fits, before Blender or primitives in code.

```
# library/forma/crossing_hut.forma  (Z-up, metres; GLB export turns it Y-up: forma -Y (front) -> three.js/Godot +Z)
walls = box(2.4, 2.0, 2.3) | align_z0(0) | cut(box(0.9, 0.5, 1.9), at=(0.55, -1.0, 0.95)) | mat("whitewash", color=(0.93, 0.89, 0.80), roughness=0.95)
_rib = box(0.04, 2.8, 0.05) | rot(8, 0, 0) | mat("tin_rib", color=(0.36, 0.30, 0.27), metallic=0.7)
ribs = inst(_rib, at=[(-1.4 + i * 0.2, 0.05, 2.53) for i in range(15)])
```

- Every named part becomes a named GLB node (find it with `getObjectByName`); `_name` parts are helpers, not exported.
- `inst(proto, at=[...])` for repeats; comprehensions only take `range(n)` and no `%`: write explicit lists otherwise.
- `emissive=(r, g, b)` above 1 blooms (lit windows, headlights). `npx -y forma-3d@0.4.5 spec` prints the language;
  `spec --topic scene|curves|deform|uv|remesh` for the rest.
- `tf forma NAME` writes `NAME.glb` (committed, small) and `NAME.png` (an iso preview, git-ignored): look at the PNG.

## Files

```
pipeline/three/render.mjs        the driver: static server, headless Chrome (puppeteer-core), frames -> ffmpeg
pipeline/three/runtime/tf.js     the runtime: looks, post stack, rng, helpers (everything a scene calls)
pipeline/three/runtime/page.html the page (import map: three, three/addons/, tf)
pipeline/three_mode.py           tf three / tf forma, episode hooks (render, shot, storyboard)
library/three/scenes/            reusable scenes (level_crossing.js pixel demo, diwali_rooftop.js, lambretta_rain.js filmic reference)
library/three/assets.json        Poly Haven textures / HDRIs a scene needs (fetch: pipeline/three/fetch_assets.py)
library/three/SOURCES.md         every three.js asset: source, licence, credit
library/forma/                   .forma model scripts + their GLBs
```
