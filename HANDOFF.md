# Handoff: where TownForge is, and what to do next

*Last updated 2026-11-30. Read this first in a new session (Claude, Codex or anyone), then
`AGENTS.md` and the `toon-short` skill. Keep this file short: current state and next steps only.
Older session notes (detailed per-shot history, plans, gotchas) are in
[`docs/history/handoff-log-2026-11.md`](docs/history/handoff-log-2026-11.md).*

## State

- **Repository:** pushed to `github.com/Sudhanshu5669/Faceless-YT` (`origin`, branch `main`).
  The working tree is clean; commit directly on `main`.
- **Skill:** `.claude/skills/toon-short/` was reorganised on 2026-11-18 into `SKILL.md` (workflow,
  standing rules, checklists) plus `references/` (cinematics, realism, assets, motion,
  script-and-gags, vocabulary). Add new lessons to the matching reference file.
- **House style updated (2026-11-29)** after a second frame-by-frame breakdown of @afterhourtheories
  ([`docs/research/afterhour_casino_breakdown_2026-11-29.md`](docs/research/afterhour_casino_breakdown_2026-11-29.md)).
  The user decided: **bright and colourful** (`toon_bright` look, stage bays `"mood": "bright"`; darkness only at the
  story's turn) and **real video clips are allowed** (credited). New engine vocabulary: `dissolve_in`, `flash_in`,
  whip `in`/`out` push-throughs, `hud: cctv`; library gags `display` (LED board, flip calendar, phone, stopwatch,
  TV chart, scale), `emote` (manga symbols by a head), `clip_screen` + `tf clip`. The beat-sheet template in
  `references/script-and-gags.md` now plans the running metaphor, recurring devices and light curve first.

## Episodes

| Episode | State | Next |
|---|---|---|
| `bhopal` | **Filmed in Godot, plant modelled in Blender (2026-12-05; the full-Blender trial was too slow)**; script v2 approved, voice 97 s, hook + tank (9) and the night (22) approved, 1982 Keswani (l4-l7, 10 shots) rendered for review, l18-l25 (cloud, escape, dawn, award, verdict: 22 shots) built and storyboarded, not yet rendered. The user picked angle B "Every safeguard was off" (four safety systems fail one by one on the night), ~100 s, with reporter Rajkumar Keswani (who warned Bhopal in print in 1982) as the human thread; `research.md`, `script_craft.md`, `pitch.md`, `script.md` (v1, angle A: `script_v1.md`). [Episode handoff](episodes/bhopal/HANDOFF.md). | User's verdict on l4-l7 and g_op; render + review l18-l25 (exact steps in the episode handoff, Next 4a-d). |
| `spartan_480bc` | **Script v2 + research written (2026-12-03)**, waiting for the user's approval. "Would a Spartan Survive a Zombie Apocalypse?" set in **480 BC** (the user's first date, 900 BC, was a guess; renamed from `spartan_900bc`), ~10 min, 16:9 assumed: episode 1 of the survival channel. `research.md` (F1-F38, primary texts), `script_craft.md` (9 niche transcripts), `script.md` (121 lines, 1,706 words). **Full handoff: [`episodes/spartan_480bc/HANDOFF.md`](episodes/spartan_480bc/HANDOFF.md).** | Script approval and its 4 open questions; then beats, the character-look decision, a look-test shot of the Carneia festival. |
| `sindoor_shield` | **Final rendered (2026-12-01).** All 20 shots approved; `renders/sindoor_shield.mp4` 1080x1920, 60 fps, 78.4 s, -14.0 LUFS. Thumbnails in `thumbnail/`, posting kit in `POST.md`. | The user's verdict on the thumbnail, then upload. [Episode handoff](episodes/sindoor_shield/HANDOFF.md). |
| `nirma_surf` | **Final rendered (2026-12-02).** All 16 shots approved; `renders/nirma_surf.mp4` 1080x1920, 60 fps, 63.3 s, -13.9 LUFS. Thumbnails in `thumbnail/` ("HE BEAT SURF"), draft posting kit `POST.md`. **Full handoff: [`episodes/nirma_surf/HANDOFF.md`](episodes/nirma_surf/HANDOFF.md).** | The user's verdict on the final and the thumbnail, then upload (the Earth-map CC BY credit is required). |
| `silkyara_rescue` | All 55 shots approved; final render done at 60 fps (`renders/silkyara_rescue.mp4`, 134.5 s, −14.1 LUFS). Thumbnail scripts in `thumbnail/`. | The user reviews the final MP4. Open accuracy flag: the approved `demolition` shows a two-storey facade; reporting describes Hasan's house as single-storey (tell the user before changing an approved shot). **Before publishing:** `audio/` (cough, mountain_wind, rockfall, underground) has no SOURCES.md; find where these recordings came from and confirm their licence. |
| `jio_story` | Final rendered (`renders/jio_story.mp4`, 129.6 s, 60 fps). Some early shots still have labelled-cube debt (see the history log, "No generic labelled cubes"). | Only if the user asks for a v2. |
| `mumbai_lunch` | First shot (`00_kitchen`) built with local Qwen narration and recorded effects; plan in `beats.md`. | Wait for the user's verdict on the kitchen shot, then the Dadar lane shot. |
| `dream_town` | Script drafts (`script.md`, `script_long_draft.md`), set `specs/sets/dream_town_opening.json`, an opening gag. | Pitch/script approval with the user before building shots. |
| `pokhran` | **Final rendered (2026-11-24).** All 58 shots approved; `renders/pokhran.mp4` 1080x1920, 60 fps, 162.2 s, -14 LUFS. Posting kit: `POST.md`; thumbnails in `thumbnail/`. **Full handoff: [`episodes/pokhran/HANDOFF.md`](episodes/pokhran/HANDOFF.md)** (state, the user's binding decisions for this video, the fast storyboard loop, every gag param, lessons, notes for the next shots). | Read the pokhran handoff and continue with the lid shots (the user's notes are in it). **Do not render when the user says so or on battery/power cuts.** |
| `doctor_doom` | **Long-form (16:9, ~8.5 min) for Avengers: Doomsday, upload Dec 12-15.** All 114 shots built; round 2 of verdicts fixed (shaking = float precision, fixed at the root: places near the origin + per-shot gag visibility), witches, Kang poster, cinema logos. **Full handoff: [`episodes/doctor_doom/HANDOFF.md`](episodes/doctor_doom/HANDOFF.md).** | The user reviews round 2 in `tf shot doctor_doom --serve`; answer the 4 open questions in the episode handoff (Devil, God Emperor Doom, throne, Kimodo); then the final render. |
| `mangalyaan` | **Final rendered (2026-11-19).** All 49 shots approved (21 in the shot loop, the rest by the user in chat). `renders/mangalyaan.mp4`: 1080x1920, 60 fps, motion blur 2, 154.1 s, -14.0 LUFS, Gemini single take (Charon). Effects are the built-in synthesised ones (no recorded audio to license). | Description credits: "Planet textures: Solar System Scope (solarsystemscope.com), CC BY 4.0" and "Curiosity and MAVEN 3D models: NASA/JPL-Caltech". Thumbnail, title and description if the user asks. |
| `bombay_gold` | **New Short (2026-11-25):** "It rained gold on Bombay" (1944 Fort Stikine explosion). Research, pitch and script v1 done. **Full handoff: [`episodes/bombay_gold/HANDOFF.md`](episodes/bombay_gold/HANDOFF.md).** | User approves the script; then beats, asset request, voice, hook shot. |
| `adani` | **Script v3 written (2026-11-26)**, a rewrite the user asked for: `script.md` (34 lines, three-blow structure, brisk 165 wpm, sources, omissions; v2 in `script_v2.md`). `motions.json` has two Kimodo prompts whose first results were weak (not imported). **Parked (2026-11-26):** the user found it boring; Purulia replaces it. Research: `docs/research/replacement_scan_2026-11-26.md`. | Only if the user asks. |
| `reg_spiers_v2` | Deleted 2026-11-30 (superseded by v4). The original 42-shot cut remains at `episodes/reg_spiers/renders/reg_spiers.mp4`. | None. |
| `reg_spiers_v3` | Deleted 2026-11-30 (superseded by v4). v4 now carries its `sequences.py` and `freight_audio.py`. | None. |
| `purulia` | **Final rendered (2026-11-29).** 58 shots approved; `renders/purulia.mp4` 1080x1920, 60 fps, 98.8 s, -14 LUFS. Posting kit `POST.md`, thumbnails in `thumbnail/`. [Episode handoff](episodes/purulia/HANDOFF.md). Other researched topics: `docs/TOPIC_BACKLOG.md`. | The user picks a thumbnail and uploads **before 18 Dec** (reported date of the Danish ruling; check on upload day). |
| `mona_lisa` | **Final rendered (2026-11-30).** 38 shots, 1080×1920, 60 fps, 97.11 s, −14.2 LUFS. The [episode handoff](episodes/mona_lisa/HANDOFF.md) records the user's direction and the sources. | [Watch the completed Short](episodes/mona_lisa/renders/mona_lisa.mp4). |
| `chasnala` | Dropped (2026-11-26): the user found the story not interesting enough. | — |
| `supermarket_silence`, `blackwood_333` | Early pipeline tests, parked. | — |

## Practical notes

- **Kimodo works** (`E:\AgentTools\kimodo`, tested 2026-11-26; supersedes the "won't build" note in the Bombay
  Gold handoff). Models are in `E:\AgentTools\kimodo\hf` (17 GB). Run
  `venv\Scripts\python.exe -m kimodo.scripts.generate "<prompt>" --model Kimodo-SOMA-RP-v1.2 --duration 4 --bvh
  --output <path>` with `HF_HOME` set to that folder, `HF_HUB_OFFLINE=1`, `TEXT_ENCODER_DEVICE=cpu`,
  `TEXT_ENCODER_MODE=local`. No compression needed: a 4 s clip took 161 s (diffusion ~12 s), peak 19.4 GB private
  memory, 1.4 GB GPU, with other apps closed. Drain its output as UTF-8 (a stalled pipe hangs it). Sample:
  `test_out\walk_wave.bvh` / `_strip.png`. It plays on toons
  (`pipeline/import_motion.py`, `godot/scripts/actors/mocap.gd`, test clip `episodes/mocap_test/`; see
  docs/ACTOR_SPEC.md "Generated motions"). The model card allows
  commercial use (checked 2026-11-26). The user approved the test clip ("i love it") and made Kimodo the first
  choice for character motion (AGENTS.md rule 12).

- Run `python pipeline/tf.py test` before committing (42 Godot + 20 Python tests). If the sandbox
  temp dir causes `os.replace` errors on Windows, set TEMP/TMP to `output/test_temp`.
- Edit an episode's `make_episode.py`, not its `episode.json` (the script generates it).
- Narration is one cached take per episode; Gemini's free tier allows about 10 TTS requests a day
  per model, so don't regenerate casually.
- Power cuts happen: after a restart, check JSON and Python files parse and run `git status`.
- Write long text and patch scripts with file tools, not bash heredocs (quotes break them).
