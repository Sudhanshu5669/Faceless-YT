# nirma_surf: handoff

*Last updated 2026-12-02. Read this, then `script.md`, `beats.md`, AGENTS.md and the `toon-short` skill.*

**What:** a Short, "Imagine you're the man behind Nirma": Karsanbhai Patel sells detergent at about ₹3 a kilo from a
bicycle against Hindustan Lever's Surf at about ₹13; ends on the brand's name, his daughter Nirupama. ~63 s.
Picked by the user on 2026-12-02 as a "Jio-like" topic (famous Indian name, a bet against a giant, a price contrast).

## The user's instructions, word for word (2026-12-02)

1. "lets try the format like "imagine you're mukesh ambani""
2. "actually, try to find more topics like jio's one"
3. "make on Nirma vs Surf." (= "make one on Nirma vs Surf")
4. "script approved, keep all three lines" (line 6 money-back, line 14 STING/Wheel, line 17 daughter's name)
5. "Yes download" (answering the asset request in `beats.md`: Kenney Furniture Kit, Kenney City Kit Commercial, the logos, and building the bicycle in Blender)

## State

- Script v1 approved (`script.md`, 17 numbered lines, split into 27 narration phrases in `make_episode.py`).
- Narration recorded and timed (Gemini lite, Charon, speed 1.1): 63.3 s. Re-run `tf voice nirma_surf` only if the
  wording changes (free TTS quota is ~10 requests/day/model).
- `beats.md` written. Assets approved and **downloaded and imported 2026-12-02**: `kenney_furniture` and `kenney_commercial` (both CC0,
  `tf props television` / `skyscraper` find them), logos in `library/logos/nirma_surf/` (Nirma; today's Surf Excel, fair use; no Wheel or
  old Hindustan Lever file exists, so letter them). **The bicycle is built** (`blender/bicycle.py` -> `incoming/nirma_surf/blender/bicycle.glb`, nodes and anchors in `ASSETS.md`). **Next: shot 1 (`scale`).**
- **Shot 1 `scale` is built (2026-12-02), awaiting the user's verdict**: `gags/counter.gd` (the kirana counter, the brass
  balance whose beam swings on every weight, Surf and Nirma packets, 13 + 3 coins, the price board, a ceiling fan, dust),
  `toon_shopkeeper` and `toon_nirma_patel` standing on the shop's raised platform (their faces clear the pans), a camera driven
  from the gag (crane down from a high wide, push in, drift toward Patel's laugh on "three"). Clip: `review/shot_loop/00_scale.mp4`.
  Sound: thud on each packet, a click per coin, a ding per price. Not yet used: the dust shaft is faint.
- **Shot 1 `scale` approved by the user (2026-12-02, in chat).** Shots 2-16 were then built in one autonomous batch on the user's
  "Keep going making shots further" and self-reviewed (contact sheets, framing check clean, `tf test` 71 passed). **All 16 shots
  are built and wait for the user's verdicts**; the whole draft cut is `preview/animatic/nirma_surf_animatic.mp4` (63.3 s, 132 sound
  effects, no ambience bed yet).
- Gags (`gags/`): `counter.gd` (the kirana: modes hook / queue / name), `lab.gd` (modes intro / quit), `backyard.gd`, `lane.gd` (the lane
  and the doorstep, one gag under two shots), `giant.gd`, `tv_ad.gd`, `hum.gd`, `stock.gd`, `chart.gd`, `sting.gd`, `empire.gd` (map room
  + cement plant 60 m along), `tower.gd`, `common.gd` (packets, motes). Characters: `toon_nirma_patel`, `_lab`, `_80s`, `_old`, `toon_nirma_girl`.
- Places by world x: kirana 0, lab 200, backyard 400, lane 600, giant 800, TV room 1000, street 1200, godown 1400, office 1600,
  boardroom 1800, map room 2000 (plant at +60), tower 2400.
- Known polish (none blocks a review): the queue shot's first customer is large in frame; the boardroom executives are small behind
  the table; the tower plaza is a bit hazy; the dust shafts are faint; the map-room Patel looks pale; the pull-back at the end shows
  the crowd's bubbles only at its end; no ambience beds yet (fan, crickets, street); no real thumbnail yet.
- **FINAL RENDERED (2026-12-02):** all 16 shots approved by the user (shot 1 and 2 in chat, 3-16 on the review page); a room-tone bed
  was added; `renders/nirma_surf.mp4` is 1080x1920, 60 fps, 63.3 s, -13.9 LUFS, peak -1.4 dBFS, no black or frozen frames.
  Thumbnails: `thumbnail/make_thumbnail.py` -> `nirma_shorts_cover.png`, `nirma_youtube_thumbnail.png` ("HE BEAT SURF"). `POST.md` has the
  draft title and description (the Earth-map CC BY credit is required). Not done: music, a richer ambience, any fixes to the known polish.
- (Older note) Next: the user's verdicts per shot (`tf shot nirma_surf --serve`, or in chat), then fixes, the ambience beds, the **final render**
  (`tf render nirma_surf`, needs every shot approved), the thumbnail (the thumbnail formula: one big toon, few huge words) and the
  posting kit (`POST.md` has a draft; the Earth-map CC BY credit is required).
- Lessons: a toon's "r" hand is the screen's LEFT when he faces the camera; keep a camera orbit inside the room's walls; the 9:16 frame
  is 1.38 x the distance tall and 0.78 x wide (lens 26), so stack subjects in depth (queue, TV above family) instead of side by side;
  faces must turn toward the camera (a profile walk hides the face); a gag file loads shared helpers through
  `load(Paths.repo_path(...))`, not `res://episodes/...`; avoid `:=` on ternaries and on values returned by loaded scripts.

## Facts to keep straight

- Sources disagree on the launch price (₹3 or ₹3.50) and on Surf's (₹13, or ₹10-15): the narration says "about".
- No market-share numbers (38% vs 60% across sources).
- STING and Wheel 1988 rest on case decks, not a primary source (the user kept the line knowingly).
- Her age, the year and the cause of Nirupama's death are not in any source: "She died in an accident" only.
