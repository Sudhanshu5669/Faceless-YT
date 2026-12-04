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

## Next

1. ~~Script approval~~ done.
2. ~~`beats.md`~~ done, with the header (the plant's night is the spine, Keswani the human thread; running device: the four
   safety lamps; also his weekly and pen sketch (line 4 → line 18), the gauge and wall clock; light curve: bright
   1982 old Bhopal, dark from line 8).
3. ~~Download and import~~ done. Next: look at photos of the plant and E610 (check "half-buried"), then
   build the plant in Blender and the cast (`toon_keswani` from his photos).
4. ~~Voice~~ done (97 s). Hook look-test rendered in Blender: wait for the user's verdict, then shot `tank`.
5. Decide how the toon actors get into Blender (port the toon rig, or render actors in Godot and composite).

Tone: restraint. Real deaths; no jokes or puns, no gags except observed life in the places.
