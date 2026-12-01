# sindoor_shield: handoff

**What:** a Short explaining how India's layered air defence stopped Pakistan's drones and missiles in Operation
Sindoor (7-10 May 2025). Ping-pong structure (each Pakistani attempt, then the Indian layer that caught it), the
Adampur S-400 paradox as hook and loop. Phonk bed: NCS "Montagem Toma" (licensed, see SOURCES.md).

## The user's brief for this video (exact words, 2026-12-01; read before every shot)

> "this video must be full of aura, epic and grand animation, cinematic shots, highly detailed sets, creative camera
> placing, impact frames, etc. everything."

How we apply it, every shot:
- **Aura:** heroes framed low and backlit (the jawan at the L-70 against the tracer-lit sky, Modi against the S-400),
  slow-motion holds on the hero moment, haze with visible light beams, the phonk drop landing on the hero action.
- **Epic, grand animation:** full-scale launches (Akash and MRSAM motors lighting the field, smoke columns), sky-filling
  swarms, tracer streams, interceptions that bloom into fireballs and debris rain; motion by docs/MOTION_SPEC.md
  (anticipation → action → contact → settle), camera shake by impact tier.
- **Cinematic shots:** an establishing high wide for every place, then in; cut on action; continuity of light.
- **Highly detailed sets:** every place dressed to the real place (the temple's sarovar and parikrama with the
  sangat, the Adampur shelters and apron, the Punjab fields, the hostel blocks), alive in every layer (rule 13).
- **Creative camera placing:** POV from inside the L-70 housing, through the radar dish, from the drone's nose as it
  dives, under the launcher rails, a reflection in the sarovar, the barrel tracking past the lens, a top-down on
  the map.
- **Impact frames:** on every interception and every big hit, 2-3 frames of an anime-style impact frame (the
  silhouette inverted to black on white / white on black, radial speed lines), then the fireball, then shake.

## The user's verdicts
- 2026-12-01: angle C+A; "make it go back and forth between pakistan's attempts and how india saved us"; add the LPU
  students. Script v2 **approved**.
- 2026-12-01, LPU (lines 8-9): "you dont need the LPU video, the story as i read it is fine. i just want to see the
  shot where the the missiles are coming towards college students and suddenly our defence systems intercept them."
  The user's call: lines 8-9 stay as written, no clip. Stage it: students on the hostel balconies, threats streaking
  in over the campus toward them, then the interceptions overhead. The narration stays as written (it does not claim
  the college was the target).
- Music: the user picked NCS "Montagem Toma" (https://youtu.be/eBaGlo1b3ZY); licence checked, approved.
- Assets: the Sketchfab list in ASSETS.md **approved**; the user is downloading them into
  `incoming/sindoor_shield/sketchfab/`. The L-70 built in Blender (user's call).

## Built
- script.md (v2, sources per line), SOURCES.md, make_audio.py (fetches + converts the track), beats.md (draft 1),
  ASSETS.md, blender/l70.py (-> incoming/sindoor_shield/blender/l70.glb).

## Shots

| Shot | Lines | Place | State |
|---|---|---|---|
| hook_tv | 1 | dhaba (gags/dhaba.gd, world x 3000): night, bulbs, tandoor, steam, highway; push into the TV (tex/tv_claim.png) | built, waiting for the user's first look |
| adampur_hook | 2 | Adampur (gags/adampur.gd, origin): apron, shelters, S-400 raised 86 deg behind the dais, MiG-29 IAF, flag, honour line, airmen blocks; low crane up on Modi (toon_ss_modi), sun visible behind the canisters | built, waiting for the user's first look |

Engine notes: `Kit.use_vertex_colors(node)` (gag_kit.gd) makes the Blender weathering bakes show (Godot's glTF
import ignores COLOR_0 otherwise). `godot/.godot` had been wiped on 2026-12-01: rebuild with
`Godot --headless --path godot --import` (~5 min) if actors or Quaternius models fail to load.

## Next
1. All hero models are ready (ASSETS.md "Ready for Godot"); gags load them at runtime with
   `Kit.model("incoming/sindoor_shield/blender/<file>")` like pokhran. Check in Godot that COLOR_0 shows.
2. `tf voice sindoor_shield` (Gemini TTS, ~190 wpm, energetic but factual), then set the music offsets so drops land on
   "Akashteer", "Night two" and the last line.
3. First shot for approval: the hook (lines 1-2: dhaba TV → Adampur, Modi in front of the S-400).
4. Missile body (primitives), the ops room with the wall map (official India map), the Golden Temple set.
