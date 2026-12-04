# Doctor Doom: handoff (read this first to continue the video)

*Last updated 2026-11-25 (late; round-2 verdicts done, see "Where we stopped"). Update after every shot. Also read `AGENTS.md` (the user's standing
rules, incl. rule 11 "Make it grand") and the `toon-short` skill.*

**The video:** "Who is Doctor Doom, and why is Iron Man playing him?": the channel's first **long-form** video
(16:9, 1920x1080, 60 fps, ~8.5 min), for Avengers: Doomsday (US release 18 Dec 2026, premiere 14 Dec). Target upload
**Dec 12-15**. Pitch: `pitch.md`. Script + every fact's source: `script.md`. Assets + licences + credits: `ASSETS.md`.

## FINAL RENDER DONE (2026-11-25 17:25)

All 114 shots approved. **The upload file is `renders/doctor_doom_aligned.mp4`** (249 MB, 1920x1080, 60 fps,
458.18 s; audio 458.20 s = the mix; -14.0 LUFS integrated, -1.2 dBTP; all 7 overlays + captions checked on stills).
`renders/doctor_doom.mp4` (17:11) is an aborted encode with no moov atom: unplayable, ignore/delete it.
- **Pipeline bug (not fixed in code):** `tf.py` `_episode_frames` and the Godot timeline round each shot's duration to
  frames on its own (`round(duration * 120)` with motion blur 2), so 114 shots came out 34 frames (0.57 s) longer than
  the narration. The fix for this video was a one-off ffmpeg pass that drops one frame at 34 shot cuts
  (`select=not(eq(n,...))`) before the overlays/captions. Fix properly before the next long render: derive each shot's
  frame range from the cumulative time (`round(t_end*fps) - round(t_start*fps)`, a multiple of `blur`).
- Upload package: `youtube.md` (title, description with chapters and every credit, tags). Four 1280x720 thumbnails
  in `thumbnail/` from `thumbnail/create_thumbnails.gd` (frames of the picture file; PNGs git-ignored):
  A "WHY HIM?" (Hall H unmask), B "NEW MASK. / SAME TASK." (Iron Man helmet | Doom split), C clean Doom close-up,
  D "HE FIGHTS THE DEVIL / EVERY YEAR." (hell). The user didn't like round 1 -> round 2 (`create_thumbnails_v2.gd`,
  `thumb_sheet_v2.png`): E One World Under Doom, F Scientist/Sorcerer/King (throne), G Most Dangerous Man (door of
  light), H Iron Man's Dark Mirror (helmet + shadow), I He Stole a God's Power (galaxy), J He Took Over the World.
  Georgia Bold "cinema" style vs Impact "punch" style. Waiting on the user's pick.

## Where we stopped (2026-11-25)

All 114 shots are built and have review clips. The user is reviewing in the shot UI
(`python pipeline/tf.py shot doctor_doom --serve`, http://127.0.0.1:8770/). Verdicts: `review/shot_decisions.json`
(`tf shot doctor_doom --status`; it is slow on 114 shots, give it a few minutes).

- **First round of verdicts (66 approved)** were all addressed and re-rendered (see "Verdict fixes" below). The user
  has NOT yet re-reviewed those re-rendered clips; their statuses still read `changes` from round one.
- **Realistic rigged Doom** (VLTXD, see below) was swapped in and 22 shots re-rendered on 2026-11-25.
- **Session 2026-11-25 (later):** `castle_gates` rendered (Doom now a silhouette in the door). Soft spots fixed and
  storyboarded: Marvel Studios logo on the Hall H screens (downloaded); hell_fight rebuilt (Devil 2x, unlit black, fog
  thinned, glow tightened, worm's-eye camera from behind Doom on the ledge); board_news reframed (Feige on the left
  third, the euronews card takes the right half); lab_blast camera moved to the console's end (we see Victor's face
  when it blows up). **Z-fighting fix:** the bays sit 20-220 km out where a float resolves only 4-16 mm, so posters
  1.5 mm proud of their backing flickered black (board posters, reel posters, shop comic covers). Keep layered decals
  >= 2 cm apart at 40 km and >= 6 cm at 200 km. 29 review clips re-rendered (the four above + every non-approved
  board/shop/reels shot).

- **Round 2 (2026-11-25):** the "shaking" was float precision (cameras stepped 1-2 cm at 100-220 km out). Places now
  sit within 7.2 km of the origin (`P = frame(...)` in places/*.py) and every gag/actor is drawn only in its own place's
  shots (gag `shown` spans, added to the pipeline + gags.gd; make_episode.py `_shown_in` / `_actors_in`). Actor IK now
  maps bone names through the retarget (aim_hand did nothing on the realistic Doom). Fixed: shop_stack, castle_king
  (Doom stands before the throne), doom_hands (real gauntlets: reactor + spell), beyonder_hand (cups the galaxy),
  reels_mcmahon (posters thrown on a table), lat_chest/lat_vow/mirror_scar/bw_heal (precision).
- **Waiting on the user:** Kang's photo for the Kang Dynasty card (board_crack/ticket/blank/flip/plan; the download of
  the Jonathan Majors premiere photo, Wikimedia CC BY-SA 2.0, was blocked pending their OK); hell_fight rigged Devil
  (candidate: amaraha "Free Rigged Devil", itch.io, CC BY 4.0); bw_throne God Emperor Doom model (only a paid,
  editorial-only RenderHub model found); optionally a better throne.

- **Later on 2026-11-25 (all rendered, on the review page, awaiting the user's verdicts):** Kang Dynasty card = the
  fan-made Kang poster the user supplied (`posters/kang_dynasty_fan.jpg`, logged as fan art); Latverian witches
  (VLTXD, CC BY 4.0; ASSETS.md): Cynthia = `witch_green` in lat_wagon, `witch_purple`/`witch_orange` at the camp fire;
  cinema_ticket = the real Doomsday logo on the screen + "DECEMBER 18"; cinema_2019 = the Endgame title logo
  (`posters/endgame_logo_silver.svg`, Commons PD, fills swapped) on a purple screen. Screen modes in cinema.gd:
  `title`, `logo` (additive image, `aspect`, `bg` tint), `poster` (opaque one-sheet), `white`, `trailer`.
- castle_throne: Doom now stands before the throne like castle_king (same actor `doom_stand`; the seated
  `doom_throne` only appears from throne_wide on). Rendered, awaiting the verdict.
- reels_kebbell: the same table as reels_mcmahon; the FF (2015) one-sheet is thrown onto the pile on "2015."
  (misc.gd `thrown` takes three times). Shot 93 (`reels_past`) opens in the cinema and lights up the 2005 poster
  on "big screen" before shot 94 uses the same artwork on the table.
- All 20 board review clips re-rendered with the Kang poster on the wall (the old clips showed the purple placeholder).
- **Rejected for licence:** the Sketchfab "Avengers: Doomsday Title" (CC BY-NC-SA, non-commercial).
- **Open questions for the user (ask again):** (1) hell_fight Devil: amaraha "Free Rigged Devil" (itch.io, CC BY 4.0)?
  (2) God Emperor Doom: polish the white/gold Doom (only a paid, editorial-only RenderHub model exists)?
  (3) build a spiked iron throne in Blender for the castle? (4) Kimodo (NVIDIA text-to-motion): needs ~17 GB VRAM by
  default (Llama-3-8B text encoder); options: local with Llama 8-bit on CPU (~17 GB download, HF token + Meta licence),
  a rented cloud GPU, or after Doom ships. Weights: SOMA variants "NVIDIA Open Model" licence (read the full text before
  relying on it); avoid the SMPL-X variant (R&D licence). Output is NPZ (77-joint SOMA): needs a retarget converter.
- **Tools added:** `tpose_character.py` takes an optional armature name (multi-character files) and
  `TF_STRIP_BONE_SUFFIX=1`; rig map `gta_ped_clean`; cast.gd uses the model's first Skeleton3D when a rig has no path.
- **Power rule:** check `(Get-CimInstance Win32_Battery).BatteryStatus` = 2 BEFORE (not alongside) any render.

## Next steps

1. The user re-reviews in the shot UI; fix their next verdicts the same way (storyboard, look, render the clip, notify).
   Shot 96 now follows the collector clearing the three film posters and drawing Fantastic Four #5 into the desk light.
   Shots 80–81 now stage the ivory rigged Doom at the world-tree throne, then show Reed and hold on Victor's face
   as he lifts the mask. The old stretching arm was removed from the healing beat.
   The user accepted shot 85's ICU staging. Shots 86–87 use Alex Maleev's original Infamous Iron Man #1 cover in the
   comic shop, cutting from the split-mask artwork to the full issue. The original narration and shot IDs are still used.
2. Still open: the boardroom window HDRI (a river and a bridge) is not Burbank; needs a downloaded CC0 HDRI (ask first).
3. Unreviewed shots ("-") besides board/shop: lat_castle/healer/flee/freeze, mirror_warp, tibet_mask, emp_globe,
   hosp_helmet.
4. When every shot is approved: **final render** `python pipeline/tf.py render doctor_doom` (1920x1080, 60 fps, motion
   blur 2, music + 71 effects + 7 overlays + captions, -14 LUFS). Rebuild the git-ignored inputs first if missing:
   `python episodes/doctor_doom/make_audio.py` (audio/lib) and `python episodes/doctor_doom/make_overlays.py`
   (overlays/out). **Never render on battery** (check `(Get-CimInstance Win32_Battery).BatteryStatus` = 2).
   The render takes a while (7.6 min of 60 fps); a 114-shot `tf shot` batch once stopped at shot 105, so split big
   batches.
5. Then: thumbnail (16:9), title, description with **all credits** (below), chapters (timestamps from the overlays).

## Credits for the description (required)

- Latverian Witch Avengers Doomsday Low Poly by VLTXD (CC BY 4.0): Cynthia + two camp witches (ASSETS.md).

- Music: each Scott Buckley track used - `'<Track>' by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au`
  (Eyes In The Void, Anabasis I, Convergence, Penumbra, Aphelion, Starfire; `incoming/music_doom/LICENSE.txt`).
- Iron-Man Helmet (MK3) by Ritesh/designpill, Doctor Doom's Mask by Nicolas_Laube, Doctor Doom Avengers Doomsday Low
  Poly by VLTXD: exact credit lines in `ASSETS.md` (all CC BY 4.0).
- Sound effects: Sonniss GDC 2026 bundle (no credit required). Ships: Quaternius (CC0). Poly Haven (CC0).
- Posters/covers/logos/headlines: commentary use; sources in `library/logos/SOURCES.md` and `script.md`.

## The user's decisions for this video (binding)

- Title "Who is Doctor Doom, and why is Iron Man playing him?". Demo look approved: "this is the level of grand I am
  looking for" -> rule 11 "Make it grand" (AGENTS.md + toon-short skill, cinematics.md section 10).
- Script v1 approved; v1.1 = +10 lines for length (the user chose "make it longer, option 1"). 114 shot lines in
  `lines.py`; narration single take **458.2 s** (Charon, gemini-3.8-flash-lite-tts; cached, do not regenerate casually).
- Professional grade: downloaded SFX (Sonniss), copyright-free music (Scott Buckley, CC BY), posters instead of title
  cards ("i want posters here"), real comic covers as props.
- Realistic downloaded models are wanted for Iron Man's helmet and Doom (the user chose them). Toon people otherwise.
- **The user downloads Sketchfab files themselves** (needs their login): open the exact page + target folder for them
  (`Start-Process <url>; Start-Process explorer.exe <folder>`), then they say "downloaded".
- Check licences AND provenance: "Dr Doom V2" (VisiionLovesYou) was rejected - skeleton `sv_doctordoom01_S01` points
  to a game extraction; parked in `incoming/doom_v2_rejected/`, never used (deleted 2026-12-04). Game rips (Fortnite, MUA, Marvel Chaos)
  are out even if tagged CC BY.

## Verdict fixes made 2026-11-24/25 (what changed, so you don't redo it)

- "Shaking" was not the camera: the `Sitting_Idle` pose + idle breathing in close-ups. Seated/close-up actors now have
  `"freeze": 0.35` (faces still change).
- Posters: board cards (`boardroom.gd` CARDS + `_poster`), the rebuilt wall (Doomsday poster + Secret Wars logo), film
  reels (FF 2005/2007/2015 posters), the shop stack (Avengers #1, ASM #1, Iron Man #1, Daredevil #1). Files in
  `library/logos/doom/posters/` (fetched slowly from Wikipedia; it rate-limits hard). The Kang Dynasty has no poster
  (cancelled) and stays a title card.
- No card flip; Feige without glasses; throne seat; chest glow; mountain snow caps (z-fighting); hammer rests on the
  plate and the monk holds it; cinema_ticket = the screen lights "AVENGERS: DOOMSDAY · DEC 18"; shop comic cover
  visible, drops to the floor, shop_meet looks down at it; shop_rise = comic racks + the Bleeding Cool headline
  overlay (`news_rise`); board_contract (rejected) -> RDJ swims in a cash heap (`library:cash_stream`) with a
  $80,000,000+ counter landing on "million"; emp_cloak; city_ironman = Doom wearing the real Iron Man helmet
  (misc.gd `ironhead`); mirror reframed; the storm sky moved to z -6000 so its clouds don't show in space.
- Gallery: the Iron Man helmet is the downloaded MK3; Doom's shadow is a cut-out silhouette that looms; the right
  plinth holds the downloaded Doom bust; gal_eye = the eyes kindle green on "different".

## Realistic rigged Doom (how it works)

- Pack `vltxd_doom` (`pipeline/asset_packs.json`, from `incoming/vltxd_doom.zip`). The GTA-SA rig was re-posed from
  A-pose to a T-pose facing +Z at 1.83 m by `pipeline/blender/tpose_character.py` (reusable for other A-pose rigs).
- Retarget map `gta_ped` in `library/rigs.json` (bone names keep their leading spaces); character
  `library/characters/doom_realistic.json`.
- Used for the suited Doom: castle (doom_walk, doom_throne, doom_gate, doombot_0..6), cosmos (doom_surfer, doom_void,
  doom_emp), misc (doom_hell, doom_hosp), doom62 (doom62, doom62_b). Still toon: God Emperor (white/gold), the Iron
  Man-helmet Doom (head swap), Hall H performers + RDJ, young Victor.

## How the places work

- `make_episode.py` builds episode.json from `lines.py` (lines + shot->place map), `places/*.py` (actors, gags, shots
  per place), `sound.py` (music cues, effects, overlay times). Edit those, never episode.json.
- Each place is a gag on the "board" bay, kilometres apart (z 40000 board, 60000 gallery, 80000 cinema, 100000 shop,
  120000 castle, 140000 latveria, 160000 tibet, 180000 cosmos, 200000 doom62, 220000 misc). **Never name a gag after
  its bay** (the id becomes an anchor and shadows the bay's).
- Gag scripts load from source at runtime: no `preload` of files outside `godot/`; load library gags via
  `GDScript.new()` + `source_code` (see `suit()` in gallery.gd).
- Pipeline changes this session: stills/frames globs handle 100+ shots; recorded `music` cues in the mixer; `overlays`
  (HyperFrames renders with alpha) composited in the final render (AUDIO_SPEC.md).
- GLSL gotchas: `smoothstep(a, b, x)` needs a < b; `pow(x, y)` with x < 0 is NaN; heredocs in bash mangle `\n` and
  backslashes, so patch GDScript with the Edit tool or a .py file.
