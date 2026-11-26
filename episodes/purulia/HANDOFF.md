# Purulia: handoff (read this first to continue the video)

*Last updated 2026-11-26. Also read `AGENTS.md` (the user's standing rules) and the `toon-short` skill.*

**The video:** "Who Dropped Hundreds of AK-47s on an Indian Village?", a 9:16 Short (~99 s, 58 shots) on the 17
December 1995 Purulia arms drop, told as a mystery. Target upload ~17 December.

## Where we stopped

All 58 shots built and rendered as review clips (30 fps, `review/shot_loop/`); joined preview
`preview/purulia_preview.mp4` (98.5 s, -13.9 LUFS; rebuild: ffmpeg concat of `build/preview_list.txt`). Sound and
captions in, `tf framing` clean, tests pass. Next: **the user's verdicts**
(`python pipeline/tf.py shot purulia --serve`), fixes, then the final render (`tf render purulia`; it refuses until
every shot is approved; do not `--force`; check `BatteryStatus` 2 first).

2026-11-26 evening: the AK-47 model went in (`gags/common.gd` `rifle()`; pass `sling = false` for packed or racked
rifles). The user's first verdicts: 51 approved, 7 changes. **All 7 fixed, re-rendered and awaiting a new verdict:**
train (newspaper now sits in his hands), postman_ride (on the saddle, pedalling a toon-sized red roadster), interview,
secretariat and shadows (sit on the chair, not in it), dk_steps (standing on the treads; camera moved a little),
map_plane (correct official map of India, `library/maps/india.json`). `interview_push` was approved before but shares
the chair, so it was re-rendered too: ask the user to glance at it.

## The user's decisions

- 2026-11-26: "make it like a big mystery"; "include the topple motive too. and start making the video and dont stop
  till u are done". Built autonomously.
- 2026-11-26: "yes download" for the five proposed models. Only the AK-47 is usable so far; see `ASSETS.md` (two
  pages showed the uploader is not the maker, one is a game rip, the bicycle was not saved). The An-26 is on disk
  but **unused until the user decides**.
- Chrome asks "Save as" for every download: the user has to click Save (into `incoming/`).

## Before publishing

- The user (2026-11-26): viewers complained last time about a wrong India map. Only `library/maps/india.json`.
- **The Danish High Court ruling** on Holck's extradition (hearing ended 26 Nov 2026) can change lines l3a/l3b,
  l24b-l25b. Check, and check again on upload day.
- Open the 1997 judgment before relying on the Ananda Marga line (read only through Wikipedia).
- Likenesses (Davy, Bleach) are generic styling, not checked against photos.
- Credits: "'Unraveling' by Scott Buckley - released under CC-BY 4.0. www.scottbuckley.com.au". Sonniss effects need
  none. Poly Haven textures and models are CC0. The jeep is our own Blender build.

## Voice

One Gemini lite take (cached), 58 lines (one per shot), 98.8 s. Changing line text costs a new take. The take check in
`pipeline/episode_audio.py` now compares the first four words fuzzily (it failed on "in Bengal" heard as "AND
BINGAL").

## Places

Edit `make_episode.py`, `places/*.py`, `gags/*.gd`; never `episode.json`. `python episodes/purulia/make_audio.py`
rebuilds `audio/lib/` (git-ignored). Each gag's params are in its header comment.

| Gag | Shots |
|---|---|
| field (village, white building, postman, train) | h_door h_rifles h_crane flyover white_house crowd_box bury well sell train postman_ride postman_door marga_house loop_door |
| sky | h_sky drift_top return_sky jet |
| apron (Karachi, Mumbai) | k_apron k_takeoff touchdown argue stroll empty_door arrest |
| hold (hold, cockpit) | hold_boxes hold_grenades cockpit hold_bleach hold_davy ramp_push |
| insert | h_calendar h_qmark q1_card q2_card map_plane end_qmark |
| cell | cell_lean cell_slam release |
| office | phone desks teacup |
| radar | switch radar_dark |
| court | court_stamp denied empty_table dk_gavel dk_judges |
| studio | interview secretariat shutters interview_push shadows |
| denmark | mountain dk_street dk_steps |

## Lessons and traps

- Seated toons: actor `perch()` + `place_hips()` + `aim_foot()` (docs/GAGS_SPEC.md); a held sheet is placed from
  the hand bones. Check legs, seats and steps close up: the user spots clipping.
- Values from the runtime-loaded helper (`C.…`) have no static type: write `var x = C.tex(...)` or an explicit type.
- Toon actors cannot stand inside a solid box: the hero hut uses `open_door` (a real doorway).
- Kimodo: `purulia_shove`, `purulia_argue`, `purulia_look_up` read well. The shovelling motion did **not** (the bent
  head hides the face), so `bury` uses the library `chop`.
- Danish courts use no gavel: `dk_gavel` is a REFUSED stamp (the shot name is only a name).
