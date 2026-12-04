# bhopal: handoff

*Updated 2026-12-04 (Blender hook look-test).*

## Brief (user, 2026-12-03)

"make a video on bhopal gas tragedy. research it well, and make a viral video on it. find out how other short videos
made on tragedies like these have written their scripts, so we can write ours in similar ways too to get viral"

## State

- `research.md`: fact sheet with sources and a confidence mark per fact (F = plant and night, K = Rajkumar Keswani,
  A = aftermath). Facts marked X must not be stated as fact.
- `script_craft.md`: how the viral tragedy Shorts are written (Dr Ben Miles' Bhopal 5.8M and Lake Nyos 14.2M,
  Hiroshima countdown 28.4M, Zack D. Films 21-47M, Violet Jessop 20M), and what we take from them.
- `pitch.md`: three angles; A recommended ("He predicted it": the reporter who warned Bhopal in 1982).
- `script_v1.md`: v1 of angle A (kept for reference).
- **User's answers (2026-12-04), word for word:** "B, keep 99 s, line 27 ok, caricature ok" (angle B; ~99 s; Keswani's
  "spectacular failure" as reported speech; Keswani as a toon caricature from his photos).
- `script.md`: **v2, angle B** "Every safeguard was off", 25 lines, 292 words, ~100 s. Keswani kept as the human thread
  (B had none). Device: four safety lamps on the control-room panel go dark one per line. Ending: his award, then the
  2010 convictions, "two years each, out on bail the same day" (bail checked 2026-12-04).
- **Script v2 approved (2026-12-04):** "script approved, go ahead with beats".
- `beats.md` written (2026-12-04): header (spine, the four-lamp device, light curve), 17 shots, places, cast, Kimodo
  candidates, and a **batched asset request** (PBR Industrial Asset Pack CC0, a CC BY Lambretta, the Union Carbide logo,
  two Freesound CC0 sounds: siren and two-stroke scooter).
- **Assets (2026-12-04):** the user said "yes for all"; all downloaded and imported (`ASSETS.md`): packs `oga_industrial`
  (CC0, 59 pieces) and `sketchfab_lambretta` (CC BY: credit line), the Union Carbide logo, Freesound siren (Prague) and
  scooter recordings. The same day the user had old files deleted: duplicate/rejected downloads in `incoming/` and the
  review/preview clips of finished episodes (2.5 GB; decisions JSON kept).
- **Voice (2026-12-04):** `tf voice bhopal` recorded the whole script in one take (Charon, speed 1.05): **97.0 s**. The
  aligner was unsure of "610" in lines 3 and 8 (read fast); the user should listen to it.
- **Rendered in Blender (user, 2026-12-04: "lets try this one in blender").** This episode's pictures are made in
  Blender 5.1 EEVEE, not Godot. `blender/`:
  - `timing.py` (system Python): narration word times -> `build/timing.json` + `build/narration.wav`.
  - `lib.py`: helpers inside Blender (`W(line, word)` word times, frames, materials with Poly Haven textures, primitives,
    cameras with cuts, sky, sun, lights, `haze_box`).
  - `plant.py`: the 1984 Union Carbide plant (MIC unit, VGS scrubber and stack, flare tower, storage deck with
    E610/E611/E619, control building, pipe racks, process blocks, sheds, gate and sign, basti, trees, grass, hills).
  - `control_room.py`: the control room and the safety panel (four tiles, gauges, mimic strip, desk, tube lights).
  - `shot_hook.py`: the hook. `render.py <shot>` renders the frames, encodes the clip with captions and narration into
    `review/shot_loop/` (so `tf shot bhopal --serve` shows it) and records it.
  - Blender gotcha: a **world volume renders the whole frame black** in EEVEE 5.1; use `lib.haze_box` (a volume cube).
- **Hook look-test (2026-12-04):** environment only (no toon actors yet; Keswani and the operators need a toon port to
  Blender, or Godot-rendered actors composited in, still to decide).

- **Hook approved (2026-12-04)** as the Blender look-test ("approved" on the review page).
- **Pace (user, 2026-12-05):** "make this video have a lot of cuts too. peope dont have this good attention span, we
  need to keep them stimulated". Every shot gets 2-4 camera setups, one every ~1.2-2 s (Mangalyaan averaged ~3.1 s per
  shot). `tank` has 4 (plate, level counter, section, the wisp). The hook (3 setups in 7.6 s) gets one or two more cuts
  in the polish pass.
- Shot `tank` built (2026-12-05): E610 now lies north-south in a 2.8 m concrete mound with a cutaway block; the level
  indicator reading "42 TONNES" is a diagrammatic device (the real E610 gauge read level), flag it to the user if asked.
  Gas = metaball volume (`clamp_volume_indirect = 0` is required, and no haze box in a shot with gas).

- **Back to Godot (user, 2026-12-05):** asked "is blender offering us any benefit? for the time it takes"; told ~5 s per
  frame (13 min for the 7.6 s hook, ~4-8 h for the video) for a modest gain and no actor pipeline, they said "yes do so
  and save in skill" (saved: toon-short references/assets.md, "Blender is the asset workshop, Godot is the camera").
  Now: Blender **models** the plant (`blender/plant.py`, `control_room.py`), `blender/export.py` writes
  `incoming/bhopal/models/plant.glb` + `plant_materials.json` + `plant_anchors.json` (rerun it after any change to
  the Blender scripts), and **`gags/plant.gd`** loads it in Godot, rebuilds every material (one world-triplanar
  shader: Poly Haven textures, grime, corrugation, emission) and animates tiles, night lights, the E610 cutaway, the
  level counter, the gas and hidden pieces. Set: `specs/sets/bhopal.json` (an empty stage; the plant is at the origin,
  Godot = Blender (x, z, -y)). The Blender shot scripts (`shot_hook.py`, `shot_tank.py`, `render.py`) are kept for
  reference only.
- **Fast cuts:** `make_episode.py` splits lines at words (`LINE_CUTS`, the narration cache is reused). Hook = 5 shots
  (`h_wide`, `h_tiles`, `h_stop`, `h_night`, `h_dark`), tank = 4 (`t_plate`, `t_counter`, `t_section`, `t_gas`), 1.1-2.1 s
  each. All 9 render in ~70 s (`tf shot bhopal h_wide,...`). The approved Blender hook is re-filmed in Godot to match.

- **Verdicts (2026-12-05):** approved `h_wide`, `h_tiles`, `h_stop`, `h_night`, `h_dark`, `t_section`, `t_gas`. Changes,
  word for word: `t_plate` "in start of shot show tank E610 and then show cross section of it" (now: the plate, then the
  block over E610 sinks into the ground, gag param `open`); `t_counter` "Fill the cross section of previous shot in this
  with number 42 showing" (now: section and counter in one frame, the MIC rises as the counter rolls to 42, `fill`).
  Both re-rendered; user: "good. go on" (both approved), so the rest is built autonomously and shown as a batch.

- **The night, lines 8-17, built (2026-12-05): 22 shots, ~1-2.4 s each**, `gags/night.gd` (new) around `plant.gd`:
  wall clock (Poly Haven `wall_clock`, hands keyed by `clock` [[t, "HH:MM"]]: 21:40, 23:00, 00:40, 00:50), E610
  pressure gauge on the board (`pressure` keys 2 → 10 psig on "five times normal", 40 → 55 at the burst; research F14,
  F16), E610 temperature gauge on the mound, the dead refrigeration unit (Poly Haven compressor + chiller shell,
  cobwebs), the idle caustic pump with its flow gauge at 0 (the scrubber on standby), the relief valve (`burst`: jolt +
  vapour jet + camera shake), the plume from the vent stack (`plume`: rises, bends toward the city, sinks), the
  flushing hose (`flush`), the cut-out corroded flare pipe on the ground, hose crews whose arcs peak ~11 m below a
  33 m stack (`sprays`, research F8), the siren pole and horn by the gate (`siren`), the SIREN power box whose lever
  drops (`switch_off`) under operator A's hand (`hands`: IK contacts; the toon's arm is short, so the box sits low).
  The four lamps: `plant.gd` param `tile_spans` (per-tile on/off spans); each dies on its line ("off." l10, "standby."
  l14, "pipe." l15, start of l17); a dead lamp turns dull grey at night. Calendar Dec 1 → 2 (`library:display`).
  Characters: `toon_bhopal_op_a/op_b` (operators), `toon_bhopal_worker_a/b/c` (hard hats). The flare has no beacon (a
  red light there read as a flame); the storage shade roof is hidden all night (it cluttered every tank angle).
  Clips: `review/shot_loop/11_w_cal` … `32_x_switch`. Waiting for the user's verdict.
  Known weak spots: `w_hose` water reads as beads; `x_siren` horn is small against the sky; the operators stand rather
  than act (g_op taps the gauge with the far hand, barely visible).

- **Verdicts on the night (2026-12-05):** all 22 approved except `g_op` ("he is clipping into it": he stood on the
  console, which reaches 0.5 m out from the board). Now he stands clear, looks up at the gauge, shakes his head.
- **1982, lines 4-7, built (2026-12-05): 10 shots.** `gags/desk.gd` (new): Keswani's room in old Bhopal (limewashed
  green walls, red-oxide floor, a barred window on a sunlit lane behind him, desk lamp, files in red tape, ceiling fan);
  the pen sketch draws itself (`draw`: lane, plant, plume hooking down, cloud loops rolling down the lane) and three
  *Rapat* issues slap down on "print." "Three" "times." with the three real headlines (research K4). Calendar 1981 →
  1982. `gags/chai.gd` (new): a chai stall in front of the basti across the road from the plant gate (awning with
  "चाय", kerosene stove and kettle with steam, glasses, rusk jars, bench); the reader holds the Rapat ("ज्वालामुखी के
  मुहाने बैठा भोपाल") and tosses it onto the bench on "Nobody listens."; the camera cranes up over the wall to the
  plant on "volcano"; friends laugh, then the reverse on Keswani (sad → set jaw). People walk past on the road.
  Characters: `toon_keswani` (from his 1985 award photo: bald crown, dark side hair, moustache, cream shirt),
  `toon_bhopal_friend_a/b`, `toon_bhopal_chaiwala`. The plant gag is hidden while we are in his room (`shown`).
  Engine fix: the `horseshoe` hair band no longer draws a line across the face.

- **l18-l25 built and storyboarded (2026-12-05), not yet rendered as clips or shown to the user.** 22 shots, all
  self-reviewed on storyboard stills (start/mid/end) and fixed once:
  - **cloud (l18, 3 cuts: `cloud`, `cloud_roofs`, `cloud_lane`)**: `gags/cloud.gd` (new): ~420 soft gas blobs, the front
    keyed in z (`front`), rolling low over the basti from the plant wall; dressing in the stack lane (sodium lamps,
    charpoys with sleepers under quilts, lit windows, a dog). `cloud_lane` copies the pen sketch's framing (lane, stack
    at the end). Blender: `plant.py` basti now leaves six north-south lanes open (`LANES`), the one at x -18.5..-11
    looks up at the vent stack; re-exported `plant.glb`.
  - **escape (l19: `escape`, `e_faces`, `e_ride`)**: `gags/escape.gd` (new) at EL (500, 0, 300): an old Bhopal lane at
    night (limewashed houses, jharokhas, shutters, a minaret, haze). He knots a wet handkerchief on his wife from
    behind (`tie`, hand IK); tracking along the family masked (`cloths`: pale blue/cream/green/rose, outlined);
    two Lambrettas pull away toward camera (`ride`: riders perched with `perch`/`place_hips`/`aim_foot`, the driver's
    hands on the bars), runners in the lane. Research K8: parents, brother, sister; his brother takes the parents,
    he takes his wife and sister. New characters `toon_keswani_wife/sister/brother/father/mother` (generic, no
    likeness). The Lambretta is CC BY (AAdams3112): credit line in the description.
  - **dawn (l20-l21: `dawn`, `d_lane`, `d_ledger`, `d_count`, `d_tally`)**: the cloud gag's `dawn` mode (a pale haze
    in the lanes) + `empty` (cots empty, quilts thrown on the ground: restraint, no bodies); people walk out of the haze.
    `gags/records.gd` (new) at RR (700, 0, 300): a government office; the register's total (योग) rolls to 3,787 on
    the word; bundles of hand-written lists pile up on the desk and floor; a ballpoint tally runs past 16,000 on
    "sixteen thousand" and keeps creeping (F21-F22). `toon_bhopal_clerk` (safari suit).
  - **award (l22-l23: `a_cal`, `a_hall`, `a_take`, `a_speech`, `a_fail`)**: his room's calendar turns December 1984 →
    January 1985 (the desk gag is shown again for `a_cal`); `gags/award.gd` (new) at AH (900, 0, 300): hall, stage
    (actors use `keep_y`), banner "B.D. GOENKA AWARD / FOR EXCELLENCE IN JOURNALISM · 1985" (K9), follow spots in haze,
    ~33 seated audience; the plaque passes from `toon_bhopal_presenter` to him on "award"; on "for such a spectacular
    failure" he holds it low and looks down (sad). Look `AWARD` (warm, volumetric haze).
  - **verdict (l24-l25: `verdict`, `v_court`, `v_seven`, `v_order`, `v_bail`, `v_end`)**: `gags/court.gd` (new) at CT
    (1100, 0, 300): CJM court (dais, long-rod fans, tube lights, files in red cloth, public on benches); the court
    calendar riffles 1985 → June 2010; seven accused (`toon_bhopal_accused_a..g`, generic elders, no likeness) hear it;
    the judge (`toon_bhopal_judge`, hand on the pen) writes "2 years" seven times on the ORDER sheet on "Two years
    each."; the court steps outside (`STEPS` = +60 x): the seven come out of the door past TV tripods, camera flashes,
    police and a crowd behind a rope with placards that carry no slogans (we do not invent text). `v_end`: the hook's
    `h_tiles` camera on the panel today: plant param `abandoned` (tubes off, tiles dull), `gags/dust.gd` (motes in a
    shaft, a grime film, cobwebs, a fallen ceiling board), hold 1.5 s. Look `TODAY` (desaturated).
  - Kit materials are **cached and shared**: never mutate one (`Kit.mat(...).duplicate()` first). Fixed in escape/court.

## Next

1. ~~Script approval~~ done.
2. ~~`beats.md`~~ done, with the header (the plant's night is the spine, Keswani the human thread; running device: the four
   safety lamps; also his weekly and pen sketch (line 4 → line 18), the gauge and wall clock; light curve: bright
   1982 old Bhopal, dark from line 8).
3. ~~Download and import~~ done. Next: look at photos of the plant and E610 (check "half-buried"), then
   build the plant in Blender and the cast (`toon_keswani` from his photos).
4. ~~Voice~~ done (97 s). ~~Hook + tank~~ approved. ~~Night (l8-l17)~~ approved (g_op fixed). 1982 (l4-l7, 10 shots):
   rendered, waiting for the user's verdict. l18-l25 (22 shots): storyboarded and self-reviewed. **Exact next steps:**
   a. Last open framing notes from the storyboard: `v_bail` still has a foreground head and a white bulb (a flash
      ball) in the lower third: lift the camera or move `press_4/5`; the seven should be further down the steps
      (route start offset). `v_court`: a seated head at the lower left. `v_end`: the dead tiles could read darker.
   b. `tf framing bhopal`; check AC power (BatteryStatus 2); `tf shot bhopal cloud,cloud_roofs,cloud_lane,escape,
      e_faces,e_ride,dawn,d_lane,d_ledger,d_count,d_tally,a_cal,a_hall,a_take,a_speech,a_fail,verdict,v_court,v_seven,
      v_order,v_bail,v_end`; watch strips (`ffmpeg -vf fps=4/dur,tile`); then push-notify the user for the batch.
   c. Remove stale clips in `review/shot_loop/` after renumbering (names stay, indices shift: script in the session
      log: delete `NN_name.mp4` whose `NN_name` is not in build/episode.resolved.json).
   d. Sound pass and final render after every shot is approved; description credits (Lambretta CC BY, Poly Haven CC0).
5. Life in the plant (rule 13): workers, a truck at the gate, operators in the control room (an operator looks up as
   the lamps die); the room should drop darker at night so the dead tiles read.

Tone: restraint. Real deaths; no jokes or puns, no gags except observed life in the places.
