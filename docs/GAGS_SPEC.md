# Gags: custom scripted set pieces

The vocabulary (sets, actors, cues, reveals, cameras) covers a lot, but the best ideas are
specific: Zuckerberg hauling a nuclear power plant on a cord, a cash cannon that buries a man in
money, a photocopier that clones a rival. **When an idea needs something the vocabulary lacks, the
director writes a gag**: a small GDScript file that builds the thing and animates it from time.
This is how the model making a video invents and implements its own effects for that video.

## In the episode

```json
"gags": [
  { "id": "cannon", "script": "gags/cash_cannon.gd",
    "t": {"line": "n8d"}, "until": {"line": "n9a"},
    "at": {"anchor": "office", "offset": [-0.25, 0, 2.5]}, "face": "rep",
    "params": {"roll_in": {"line": "n8d", "word": "you"},
               "shots": {"from": {"line": "n8d", "word": "buy"}, "until": {"line": "n8d", "word": "percent"}, "every": 0.14}} },
  { "id": "cash", "script": "library:cash_stream", "t": {"line": "n8d"},
    "at": {"anchor": "office", "offset": [0, 0, -1.0]},
    "params": {"from": "cannon.muzzle", "fire": {"line": "n8d", "word": "buy"}, "count": 360} }
]
```

| Key | Meaning |
|---|---|
| `id` | Unique, no dots. Also an anchor (where the gag stands), plus `<id>.<name>` for the anchors the script returns. |
| `script` | `gags/<file>.gd` relative to the episode folder, or `library:<name>` for `library/gags/<name>.gd`. |
| `t`, `until` | Shown from / until (word references like everywhere else). |
| `at`, `face` | Where it stands and what it faces (any point: anchor, `{anchor, offset}`, actor anchor, reveal or another gag's anchor). |
| `params` | Free-form, for the script. Time references inside (`{"line", "word"}`) are resolved to scene seconds. |

Order matters: a gag can use the anchors of gags listed before it (`cash` fires from `cannon.muzzle`).

## Writing a gag script

```gdscript
extends RefCounted
const Toon = preload("res://scripts/actors/toon.gd")   # engine helpers are available

func validate(g: Dictionary) -> Array:      # optional: param errors (the episode won't render)
    return []

func build(g: Dictionary) -> Node3D:        # once: make the nodes (meshes, materials)
    ...

func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
    # every frame, in ANY order (renders seek): set everything from t alone
    var p := g.get("params", {})
    var target: Dictionary = ctx["point"].call("rep.chest")   # resolve any point now
    ...
    return {"muzzle": some_world_position}   # becomes the anchor "<id>.muzzle"
```

Rules (the same as the rest of the engine):

- **Pure function of time.** No state carried between frames, no `randf()`. For randomness, seed a
  `RandomNumberGenerator` from `g["id"]` (+ an index): the same frame always looks the same.
- **Toon look.** Use `Toon.material(color, Toon.OUTLINE * 0.7)` (outline + sheen), `Toon.sphere`,
  rounded shapes, bright saturated colours, and an emissive accent where light should pop.
- **Cheap.** Hundreds of copies: one `MultiMesh` (see `library/gags/cash_stream.gd`). Reuse meshes.
- **Readable in 9:16.** Keep the action on the vertical axis; return anchors the camera can follow.
- **Animate by the motion rules** (docs/MOTION_SPEC.md): `const Motion = preload("res://scripts/timeline/motion.gd")`
  gives phases, easings, arcs, volume-keeping squash, impact/wobble settles, follow-through and shake.
  Block the action (anticipation → action → contact → settle) and put the contact on the narration word.
- `ctx`: `point` (Callable, resolves a point at this moment), `age` (t - g.t), `holder` (the node
  placed at `at`; the content is its child "content").
- `ctx.actor` looks up an actor by ID when a cast exists. A gag can call
  `aim_hand("l" or "r", world_target, weight)` for a timed contact after the actor's normal pose.
  Query `bone_world("hand_l")` or `bone_world("hand_r")` for the resulting hand position.
  `tilt_head(pitch, yaw)` (radians; pitch > 0 nods down) turns the head after the pose: a seated nod, a glance.
  For a toon playing the seated action, `sit_on_floor(drop, floor_y)` lowers the body and
  folds the legs at floor level before the hand targets are applied.
  **A seated toon sinks into whatever it sits on** (its torso hangs below the clip's pelvis): on a chair,
  saddle or stool, call `perch(seat_top, lean)` (rests the torso's underside there), then
  `place_hips(point, spread)` (legs leave from under it), then `aim_foot` for the feet or pedals. Build the
  prop to toon size: short seats, handlebars within 0.4 m of the shoulders.
  A held sheet (newspaper, sign) floats unless it is placed **from the hands**: aim the hands first, then
  put the prop between `bone_world("hand_l")` and `bone_world("hand_r")`.

## The library

`library/gags/` holds gags worth reusing (with a header comment: what it does, params, anchors).
When an episode's gag turns out generic, move it there and reference it as `library:<name>`.

| Gag | What it does |
|---|---|
| `balloon` | A balloon on a string held by someone; slips away on `release` and floats up, carrying any shape (a dream slipping away). Anchors: `balloon`, `hand`. |
| `balance_scale` | A brass balance whose beam tilts on cue keys with a damped swing; pans carry items (any shape + label). Anchors: `left`, `right`. |
| `snail` | A snail inching along (real inchworm squash/stretch, lagging shell and eye stalks) dragging cargo on a string: a rolling `film_reel` (video). Anchors: `snail`, `cargo`. |
| `beard` | A beard that grows from a toon's chin to the floor on a word (time-lapse ease, lands with a squash and curl, sways), + moustache, + optional cobweb. Anchors: `tip`, `web`. |
| `doom_suit` | Doctor Doom's costume on any toon: riveted faceplate with eye slits (the drawn eyes act through them), hood, mantle, cloak, tunic and belt; `unmask` lifts the mask off and drops the hood. Anchors: `<actor>_mask`. |
| `cash_stream` | Bills fly in arcs from a source and pile up into a growing heap (cash cannons, money rain, burying someone). Anchors: `top`, `landing`. |
| `display` | **Numbers on real objects** (a number never floats): `kind` `led_board` (LED board with bulbs; can hang), `calendar` (pages flip to the spoken year/month), `phone` (counter on the screen, screen states like a green NOW, buzzes, REC), `stopwatch` (hand sweeps to 0.25 s), `tv_chart` (draws a line chart, turns red and dives), `scale` (needle swings to 75 kg). `count` lands on its word; `then` swaps in the unit ("$10,000 / DAY"). Anchors: `top`, `screen`, `hook`. |
| `emote` | Manga emotion symbols by a head (`at: "<actor>.head"`): `question`, `exclaim`, `notes` (whistling innocently), `sweat`, `shake` (buzzing, shivering), `sparkle` (smug win), `anger` (the vein mark). Pops in, stays alive, gone at `until`. Anchor: `top`. |
| `clip_screen` | A **real video clip** playing on a `tablet`, `phone`, `tv` or `bare` screen, frame-exact with time. Cut it with `python pipeline/tf.py clip <ep> <name> <video> --from S --to E --credit "..."` (frames in `episodes/<id>/clips/<name>/`, git-ignored; sound in `audio/clip_<name>.wav` for an sfx). Credit every clip in SOURCES.md and the description. Anchors: `screen`, `top`. |

An `impact_burst` adds light on nearby surfaces, outward sparks and drifting smoke. Set
`params.hit` to the scene time or narration reference and `params.size` to the visual radius
in metres. Pair it with the shot's `impacts` cue when the hit needs an ink frame.

Example of an episode gag: `episodes/jio_story/gags/cash_cannon.gd` (rolls in, recoils and flashes
on each shot; anchors `muzzle`, `breech`).
