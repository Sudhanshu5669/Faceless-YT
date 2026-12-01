# sindoor_shield: handoff

*Last updated 2026-12-01 (review revisions). Read this whole file before touching the episode, then `script.md`,
`beats.md`, `ASSETS.md`, `SOURCES.md`, AGENTS.md and the `toon-short` skill.*

**What:** a Short (77.7 s) explaining how India's layered air defence caught Pakistan's drones and missiles in
Operation Sindoor (7-10 May 2025). Ping-pong structure: each Pakistani attempt, then the Indian layer that caught it.
Hook and loop = the Adampur S-400 paradox. Phonk bed: NCS "Montagem Toma" (licensed for monetised use, SOURCES.md).

## Final export (2026-12-01)

The user: "the operation sindhoor final video is done, make the final render and then make the thumbnail".

- All 20 shots are approved. `renders/sindoor_shield.mp4`: 1080x1920, 60 fps, motion blur 2, 78.35 s, -14.0 LUFS,
  peak -1.6 dBFS; framing check clean; no black or frozen stretches.
- Thumbnails: `thumbnail/make_thumbnail.py` -> `sindoor_shorts_cover.png` and `sindoor_youtube_thumbnail.png`
  ("S-400 DESTROYED?", Modi smiling in front of the raised launcher). **Awaiting the user's verdict.**
- Title, description and required credits: `POST.md`.
- The sections below are the history of the build.

## Shot 02 reference pass

The user linked [Nintendo Fighting Meme Template](https://youtu.be/Qe8_ikj5EUo) for the duel at
`02 · ops_room`. The new cut opens on each soldier in turn, establishes the pair, then compresses six
attacks and deflections into the voice-over's middle beat. The movement trails frame the final held clash
and ink frame on “catching.” The sequence uses the episode's original toon staging.
The shot and [updated full review cut](preview/review_cut/sindoor_shield_review_v3.mp4) are live on
the Windows review server. The shot rendered at 60 fps with two motion samples per frame.

The next pass responds to “can you make it look even faster?” The introductions are shorter,
the middle packs in fourteen fast exchanges with shorter windups, and the cuts, hand smears,
moving speed lines and staggered foley carry that rhythm through to the held catch.

## First review revisions

The user asked for “cinema level quality no matter how much hardwork this takes.” The nine notes are in
`review/shot_decisions.json` and remain the current verdicts.

- `ops_room`: visual metaphor staged as an exchange between two soldiers. Three quick attacks lead to the held deflection and ink frame on “catching.”
- `night_one_map` and `akashteer`: push alongside the formation with strong depth and speed lines. Pull back from the corresponding aerial footage to the monitor, then bring in graphic tracking brackets on “Akashteer.”
- `amritsar_fire`: close Akash launch with a rapidly rising motor, trailing smoke and camera recoil. Split across the frame on “L-70” and show the gun firing below. The old firing thud is removed.
- `lpu_watch` and `lpu_flash`: keep the balcony establishing shot, cut to a macro eye insert on “watch,” and let the incoming lights sweep through its reflection. Cut into the three aerial contacts, see them again from wider coverage on “one after another,” and return to the balcony for the cheer.
- `guns_jam`: follow the leading drone and the formation. The lead is hit on “spit,” subsequent shots land one by one, and the other drones tumble down.
- `night_three` and `sirsa`: speed-lines chase coverage for the incoming missile. Retain the opening ground setup at Sirsa, return to the chase angle on “four hundred kilometres,” and break up the missile on “shot down.”

The [revised review cut](preview/review_cut/sindoor_shield_review_v2.mp4) is 78.35 s at −14.0 LUFS.
The Windows host review server at `http://127.0.0.1:8780/` serves the cut and all 20 clips.
The nine revised clips are 60 fps with two motion samples per frame. All eleven other shots have approval.
The word-cue frame checks, framing check and 71 tests passed. Get the new verdicts before the production export.

## Session 2 status

The user said: “YES, DO IT. look for cool impact frame and impact techniques to make it feel like the impact is real, like slow mo for a split second etc etc to make it look cool af. now continue”

- The 15 remaining beats have been built. Three extra coverage cuts bring the sequence to 20 shots. The additional cuts are the first-night map, radar truck, and second-night swarm.
- The first two decision fingerprints still match the user's approvals. The new shots are rendered at 1080×1920 and 30 fps for the batch review. The 60 fps final remains gated on approval.
- `impacts` uses the unwarped narration clock and lasts two or three delivered frames. The strongest hits use a 110–120 ms burst of slow motion, then warm light, camera recoil, sparks and drifting smoke. The LPU trio escalates from two dark ink frames to an inverted third hit. The first flash aligns with the existing phonk drop.
- Motion-blur export now samples the end of each shutter interval so the averaging stays within each output frame. A 60 fps study checked the ink frames with two samples per frame. References: [Masahiro Sakurai on hit stop](https://www.youtube.com/watch?v=OdVkEOzdCPw) and [Junya Motomura's Guilty Gear Xrd animation talk](https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf#page=27).
- Next is batch feedback and any revisions, then the 60 fps final render and posting kit. The user reviews the [cut](preview/review_cut/sindoor_shield_animatic.mp4) or the per-shot clips in `tf shot sindoor_shield --serve`.

## The user's instructions, word for word (2026-12-01, in order)

Typos are the user's own; keep these quotes exact.

1. Brief: "bro lets make an explanation video on how indian missiles and security systems saved us from the pakistani
   missiles and weapons during this recent india pakistan war"
2. Music + script: "we will use a phonk song behind it which will be cool af. write a script on it."
3. Script v1 notes: "its good but still a bit confusing. make it go back and forth between pakistan's attempts and how
   india saved us from them all. also include the LPU story where students saw pakistani missiles coming to their
   college in the air, but each and every one was getting intercepted by the defence systems and getting destoryed.
   the children were cheating." ("cheating" = cheering.)
4. "check for some good, good phonk hard music that is free to use and wont affect monetization"
5. "https://youtu.be/eBaGlo1b3ZY use this bro. check if this will get us a copyright claim"
6. "yes download it, script approved."
7. "yes approved, downloading them now. build the L-70 in blender."
8. **The look brief (read before every shot):**
   > "this video must be full of aura, epic and grand animation, cinematic shots, highly detailed sets, creative
   > camera placing, impact frames, etc. everything. note my wordings exactly in the episode notes that you always
   > read in each session. also, you dont need the LPU video, the story as i read it is fine. i just want to see the
   > shot where the the missiles are coming towards college students and suddenly our defence systems intercept them"
9. "also yeah download the models. i will save them incoming, or do it yourself, and sort them yourself"
10. "i think s-400 is untexuted, i want you to texture it properly if im correct. also, the downloaded models are in"
11. "go ahead, build the MRSAM and keep going"
12. On the first two shots (the look): **"i like it."** Then: "write a handoff with my exact instructions so we can
    continue in the next session"

### What these mean in practice

- **Script v2 is approved** (`script.md`): don't change the wording without asking. Facts stay attributed ("the
  Army says"); no claim that nothing got through (Poonch shelling killed civilians).
- **LPU (lines 8-9):** no clip needed, on the user's call. Stage the moment they asked for: students on the hostel
  balconies, missiles and drones streaking in over the campus straight at them, then suddenly the defences intercept
  every one overhead, and the students cheer. The narration stays as written (it does not say the college was the
  target).
- **The look is approved** (hook_tv + adampur_hook, both `--decide approved`). Per the standing rules, build the rest
  autonomously from here, self-review every shot, and present them together (storyboard stills first, clips last;
  memory "batch after look approved"). Push a notification when a batch is ready.
- **Apply the brief to every shot:**
  - **Aura:** heroes low and backlit (the jawan at the L-70 against tracer-lit sky, Modi against the S-400), slow-mo
    holds on hero moments, haze with visible beams, the phonk drop on the hero action.
  - **Epic, grand animation:** full-scale launches (Akash and MRSAM motors lighting the field, smoke columns),
    sky-filling swarms, tracer streams, interceptions blooming into fireballs and debris rain. Motion by
    docs/MOTION_SPEC.md (anticipation → action → contact → settle), shake by impact tier.
  - **Cinematic shots:** an establishing high wide for every place, then in; cut on action; continuity of light.
  - **Highly detailed sets:** every place dressed like the real place and alive in every layer (rule 13): the temple's
    sarovar and parikrama with the sangat, Adampur's shelters and apron, the Punjab fields, the hostel blocks.
  - **Creative camera placing:** POV from inside the L-70 housing, through the radar dish, from a drone's nose as it
    dives, under the launcher rails, a reflection in the sarovar, the barrel tracking past the lens, top-down on the
    map.
  - **Impact frames:** on every interception and big hit, 2-3 frames of an anime-style impact frame (the silhouette
    inverted black-on-white / white-on-black, radial speed lines), then the fireball, then shake. **This is new
    engine work:** build it once (a shot/overlay effect or library gag) and reuse it everywhere.

## Built (all committed on main)

- **Script and sound:** `script.md` (v2, one source per line), `SOURCES.md` (music + model credits for the
  description), `make_audio.py` (fetches the NCS track into `audio/lib/`, git-ignored), narration recorded and
  timed (`tf voice`: Gemini lite, Charon, speed 1.1; tags only tense / excited / whispers / sighs / mischievously,
  because "serious" and "proud" were read aloud).
- **Music** (`make_episode.py` MUSIC): cue A from 0, offset 5.95 s: drop 1 on "India kept *catching*", the breakdown
  right after "The Golden Temple", the build under Amritsar and LPU, drop 2 on "*Flash*. Flash. Flash.", cut on
  "ceasefire". Cue B from l16a, offset 79.07 s: the breakdown under the briefing, drop 3 on "stood right in *front*
  of it". **Re-derive both offsets after any retake** (the formula is in the comment).
- **Models**, ready in `incoming/sindoor_shield/blender/` (table in ASSETS.md "Ready for Godot"):
  - Built in Blender: `l70.glb` (`blender/l70.py`, nodes `traverse` / `elevate`) and `mrsam.glb` (`blender/mrsam.py`,
    node `erector`).
  - `s400.glb` (`blender/s400_texture.py`): the downloaded model textured, real size 14.6 m, node `erector`.
  - These three share one baked weathering in their vertex colours. In Godot call `Kit.use_vertex_colors(node)`.
  - Cleaned or slimmed downloads:
    - `mig29_iaf/` (`mig_repaint.py`: IAF roundels)
    - `ram_uav_clean/` (`drone_repaint.py`: lettering removed)
    - `akash.glb` and `golden_temple.glb` (`decimate.py`)
  - Used as downloaded: the FPV quadcopter and the P-15 radar (`incoming/sindoor_shield/sketchfab/`).
- **Textures:** `make_textures.py` writes `incoming/sindoor_shield/tex/` (git-ignored): `tv_claim.png` (the dhaba TV
  bulletin) and `flag_india.png`.
- **Cast** (`library/characters/toon_ss_*`):
  - `toon_ss_modi`: silver hair and beard so they read on the white toon head
  - `toon_ss_airman_a..d`: IAF blue-grey fatigues, beret
  - `toon_ss_iaf_officer`
  - `toon_ss_trucker_a/b`: turban, beard
  - `toon_ss_dhaba_owner`
  - Existing toons reused: `toon_jawan_a..d`.
- **Set:** `specs/sets/sindoor_shield.json` (one empty stage bay). Places are gags at world coordinates far apart:
  Adampur at the origin, the dhaba at x 3000.

## Shots

| # | Shot | Lines | Place / gag | State |
|---|---|---|---|---|
| 0 | hook_tv | 1 | dhaba (`gags/dhaba.gd`, x 3000): night, bulbs, tandoor, steam, highway; the camera pushes from the wide shed to the TV | **approved** ("i like it") |
| 1 | adampur_hook | 2 | Adampur (`gags/adampur.gd`, origin): the S-400 raised 86° behind the dais, MiG-29, shelters, flag, honour line, airmen blocks; low crane up on Modi, sun visible behind the canisters | **approved** |
| 2-16 | ops_room … adampur_end | 3-17 | placeholders (`make_episode.py` gives them a dummy camera) | to build, per beats.md |

Known polish for the approved two (do only if it doesn't change the look):
- the truckers are seen from behind, so the "shocked" face is unseen
- Adampur's apron is plain grey
- the shelter fronts are plain walls
- the S-400's raised canisters show baked "upward" dust on their sides

## Session 1 build plan (historical)

1. **Impact-frame effect** (engine): 2-3 frames of inverted silhouette and radial speed lines on a word, then the
   flash and shake. A test in a small shot first.
2. **Places to build** (one gag each, dressed and alive; beats.md has the per-line plan):
   - the air defence ops room (Akashteer screens and the big wall map, using the official India map in
     `library/maps/india.json`)
   - the border sky at night with drone swarms (Turkish-type drones: RAM UAV, FPV quad)
   - a radar site (P-15)
   - the Golden Temple at night (temple model + sarovar, causeway, parikrama, sangat, lights)
   - the Akash battery and L-70 guns in the fields outside Amritsar
   - the LPU hostel blocks
   - a Jammu gun position with an anti-drone jammer
   - the desert launch of the ballistic missile (build a slim missile body)
   - the MRSAM and S-400 sites and the sky over Sirsa (debris falling on fields)
   - the dhaba TV again (callback, line 14)
   - a gun position at sunset (ceasefire)
   - the 12 May briefing room in New Delhi (Air Marshal A.K. Bharti caricature; the debris on screen)
   - Adampur again for the loop (line 17, the same frame as line 2)
3. Build the shots in order, `tf storyboard sindoor_shield` and look at every row, then render clips. Run
   `tf framing` and `tf test` before showing. Present the batch together and notify the user.
4. Sound: effects (launch roars, 40 mm thumps, booms, drone buzz, jammer, crowd cheer) at 1.5-2 per second; ambience
   per place. Ask before downloading any sound pack.
5. Final render, then thumbnail (memory: thumbnail formula), title, and a description with the NCS credit and every
   CC BY model credit from SOURCES.md.

## Gotchas met

- `godot/.godot` (the import cache) was wiped on 2026-12-01, so every actor and Quaternius model failed to load.
  Rebuild it with `"E:/AgentTools/Godot_v4.7.2-stable_win64_console.exe" --headless --path godot --import`
  (about 5 minutes).
- Godot's glTF import ignores COLOR_0. Use `Kit.use_vertex_colors(model)` for the baked models.
- Gag `pose()` anchors are read as **world** positions: add `ctx["holder"].position`.
- In Godot the S-400 and MRSAM `erector` raises with **+rotation.z**. The S-400 hinge is at model x = 3.06.
- The 9:16 frame is narrow: a 1.5 m TV needs about 3 m of camera distance to fit.
- Vertex bakes: subdivide the mesh (`densify`) first. Bake AO with Cycles' AO pass into a blurred layer; the AO
  shader node makes dark triangles.
- Sketchfab downloads go through the user's browser (Chrome blocks reading the signed links).
- Don't name a helper `inspect.py` next to scripts that import scipy (it shadows the stdlib).
