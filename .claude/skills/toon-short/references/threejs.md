# three.js mode and forma: when and how

The engine reference is `docs/THREE_SPEC.md` (commands, the `tf` scene API, looks, the episode `"three"` key).
This page is the director's side: when to reach for three.js, how to get the 3D pixel-art diorama look, and how
to model with forma. Added 2026-12-05 at the user's request, after they shared @eddietree's three.js diorama
(a girl at a CRT in an overgrown rail yard, shared by @threejs on 2026-12-04).

## Which camera films the shot

| Godot (default) | three.js (`"three"` on the shot) |
|---|---|
| toon actors, faces, Kimodo motions, crowds | no actors yet (no toon bridge): props, places, vehicles, nature, light |
| sets from specs, gags, reveals, counters, `tf framing` | a stylised insert you build in one JS file |
| the realistic-world house look | a different look on purpose: **pixel diorama**, a filmic hero object, a map/explainer |

Use three.js for a shot that should **look different on purpose**: a time-skip or "meanwhile, far away" diorama,
the establishing tile of a place seen like a model, a flashback, a hero shot of one machine, an explainer map.
Cut to it like any other shot; keep the sound continuous across the cut. Don't use it to dodge building a place
that needs actors: rule 9 (every beat in its own place) and rule 13 (alive) still apply.

## How the reference video is made (what to copy)

Read from the frames of the 25 s clip (the posts themselves weren't readable; this is what the picture shows):

1. **Native low resolution, hard pixels.** The scene is rendered small and scaled up with nearest-neighbour, so
   every pixel is a crisp square. Ours: `pixel_diorama` renders 270x480 for a Short (pixel 4).
2. **An orthographic iso camera on a diorama tile.** The world is a cut-out block with visible soil sides, floating
   in a soft backdrop. Ours: `tf.iso` + `tf.clip(rect)` + a slab under the ground. The camera barely moves (slow push,
   tiny drift), and it **snaps to the pixel grid** so nothing shimmers.
3. **Density of small things.** Thousands of grass blades and leaves, cables, ivy, rust, a dozen props. In pixel
   art, density *is* the detail: `tf.grass` (~900 blades/m²) and `tf.foliage` (2-3k leaves per crown).
4. **Everything breathes.** Grass and leaves sway, motes drift through the light, screens flicker, lamps blink. Pure
   functions of t, so any frame can be rendered alone.
5. **Light you can see.** Low warm sun from behind, soft shafts, emissive screens and lamps that bloom, and
   coloured light spilling from them onto nearby surfaces (`tf.screen({light})`, `tf.lamp`).
6. **One muted grade.** A single family of hues (the reference: teal-green with warm highlights), a gentle vignette, colour
   steps (`grade.posterize`). Ours should follow rule 5: one dominant hue per place, warm and readable.
7. **Edges.** Depth and normal edges give pixel art its outline highlights (`edges`); keep them subtle.

## Pixel diorama checklist

- [ ] Tile sized for 9:16: about 10 x 16 m, `yaw` 20-30 (so "up" and "along the tile" don't project the same way:
      a lowered boom and a raised one must look different), `pitch` 40-55, the whole tile inside the frame at
      the first and the last frame.
- [ ] Ortho `size` so one pixel is ~5-6 cm: thin things (rails, poles, booms) at least 2 px wide.
- [ ] A slab under the ground; `tf.clip` with the tile rect; vehicles enter and leave through the tile edges.
- [ ] Sun low and behind (backlit), hemisphere fill so the shadow side isn't mud, 2-4 shafts, dust in them.
- [ ] Emissives (windows, lamps, headlights, screens) above 1 so they bloom; one warm practical light in frame.
- [ ] Ambient motion everywhere (grass, leaves, motes, blinking lamps); the event (train, boom, door) on its word.
- [ ] Look at a contact sheet (`tf three still SCENE --times ...`) and one full-size still before the clip.

## Filmic hero checklist (reference: `library/three/scenes/lambretta_rain.js`)

- [ ] Photographic surfaces: Poly Haven CC0 scans via `tf.pbr` (listed in `library/three/assets.json`, fetched by
      `pipeline/three/fetch_assets.py`; ask the user before adding downloads), one tinted plaster per house.
- [ ] Real geometry, not blocks: `tf.wall` with openings (arched windows, shop fronts), sills, chajjas, grilles,
      shutters, drain pipes, meters, cables, clothes on balconies; a lit room behind some windows.
- [ ] Light like a cinematographer: one motivated key (a sodium lamp), a cool fill (HDRI / sky), a practical in the
      background (an open shop) that backlights the hero; nothing blown to white (shops ~5-10 intensity).
- [ ] Wet = dark glossy ground + `tf.puddles` where they reflect the hero and the lit shop; rain lit by the lights.
- [ ] Lens: depth of field focused on the hero each frame, light bloom, `aberration` ~0.0025, grain, vignette.
- [ ] Before judging the shot, look at the whole set from a debug camera (`--params '{"cam":"wide","rain":0}'`):
      black blocks, floating slabs, buried rooms and dry-looking ground show up there first.

## Modelling with forma

Order of preference stays: catalog (`tf props`) → download (rule 8, ask first) → **forma** → Blender → code
primitives. forma is fast enough to iterate like code (a model evaluates in ~20 ms), and its GLBs load in both
three.js and Godot.

1. Write `library/forma/NAME.forma` (Z-up, metres; front of the model faces -Y, it becomes +Z in the engines).
   Real dimensions from a reference (an ICF coach is 21.3 m x 3.2 m; a road barrier boom ~5 m).
2. `tf forma NAME`, then **look at `library/forma/NAME.png`** (an iso preview) before using it.
3. Name parts that will move (`arm`, `door`, `wheel_l`) and find them with `getObjectByName` to animate.
4. Colour and materials in the script (`mat(...)`). Keep the silhouette true: proportions sell the object more
   than detail does, especially in pixel looks.

Built so far: `crossing_hut` (gatekeeper's hut), `icf_coach` (IR ICF coach, blue/cream), `wdm_loco` (IR diesel,
red/cream). Demo scene: `library/three/scenes/level_crossing.js`; example episode: `episodes/three_demo`.

## Review

three.js shots go through the same loop: `tf storyboard` (their stills are filmed by three.js), `tf shot`, then the
user's verdict. `tf framing` can't see inside them: check edges by eye on the first and last frames.
