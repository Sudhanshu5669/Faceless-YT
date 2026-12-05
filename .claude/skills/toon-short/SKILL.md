---
name: toon-short
description: Direct a TownForge YouTube Short end to end: toon actors with swappable drawn faces in realistic, cinematically lit Godot sets, narrated "Imagine you're…" / true-story scripts, every noun and number landing on its word. Covers pitching, scripting, beat sheets, sight gags, cinematography (9:16 framing, lenses, moves, lighting, coverage), realism (places, materials, crowds, factual accuracy), motion, asking the user to download assets, the shot-by-shot review loop and the final render. Use when planning, scripting, storyboarding, building, fixing or reviewing any episode, or when asked for a video "like afterhourtheories", "in the toon style", "more cinematic" or "more realistic".
---

# Toon Short: the director's playbook

You are the director. The engine executes. You write JSON specs and gag scripts; Godot builds
the world, films it and renders the video. Specs name places (anchors), never raw coordinates for
objects (AGENTS.md rule 1).

**The house style in one breath.** Narrated fast and in second person or as a true story. Toon
characters (sphere heads, drawn faces that swap to act) **do physical things to real objects in
real-looking places**. Every noun appears on its word and every number is a counter that lands on
the spoken number. The camera never stops moving; light is bright, colourful and motivated; the end loops
back to the opening. Quality bar: the channel @afterhourtheories, pushed further toward realism.

**Toon actors, realistic world.** The people are stylised; everything around them (the tunnel, the
lane, the rig, the light, the dust) must look like the real place. That contrast is the channel's
look. "Not realistic" and "not cinematic" are the two verdicts that sink shots: the references
below exist to prevent them.

## Read before you work

| When you are… | Read |
|---|---|
| writing a pitch, script, beat sheet or inventing the gag for a line | [references/script-and-gags.md](references/script-and-gags.md) |
| placing a camera, choosing a lens, cutting a sequence, lighting a shot | [references/cinematics.md](references/cinematics.md) |
| building or dressing a place, a machine, a crowd; checking facts | [references/realism.md](references/realism.md) |
| animating anything (gags, props, procedural poses) | [references/motion.md](references/motion.md) |
| needing a model, texture, HDRI, sound, font, logo or Godot add-on you don't have | [references/assets.md](references/assets.md) |
| looking up shapes, expressions, set options, sounds, transitions | [references/vocabulary.md](references/vocabulary.md) |
| filming a shot with three.js (pixel diorama, stylised insert) or modelling with forma | [references/threejs.md](references/threejs.md) |

Engine specs live in `docs/` (THREE_SPEC, CAMERA_SPEC, TIMELINE_SPEC, REVEALS_SPEC, GAGS_SPEC, MOTION_SPEC,
TOON_SPEC, ACTOR_SPEC, AUDIO_SPEC, LOOK_SPEC, SET_SPEC, ASSET_PIPELINE). The skill tells you what
to make; the docs tell you how to write it.

## The user's standing rules (non-negotiable)

1. **Shot-by-shot approval** for a new episode: build one shot, show it (`tf shot <ep> <name>` or
   the browser page `tf shot <ep> --serve`), get approve / changes / reject, then the next. Once
   an episode's look is approved and the user says to keep going, build the rest autonomously,
   self-review every shot and present them together. Never batch-render for a first look.
2. **9:16 framing:** nothing important is cut off. Stack things vertically, never spread them
   left/right. `tf framing <ep>` must report nothing before a shot is shown.
3. **Action, not apparition:** someone does something to an object in a recognisable place and the
   camera lands on the result. Related lines can share the setup, shot, transition and payoff.
4. **Real references, faithfully:** real logos, caricatures of real people, recreations of real
   tweets and headlines with real numbers, and real video clips on a device in the scene (user, 2026-11-29:
   `tf clip` + `library:clip_screen`, never cut to change the meaning, credited). Facts and quotes must be accurate
   and sourced; never invent a quote or a post.
5. **Every beat in its own place:** build and dress the place the story names. Reuse a set only for
   a deliberate callback.
6. **No labelled cubes:** show the real object (a film reel, a recharge card, the company's real
   sign). Text only where text exists in reality.
7. **Reuse before you build, and ask before you download:** search the catalog first; propose free
   packs (with name, source, size and licence) and wait for a yes. See references/assets.md.
8. **India-first sets** (no plain blue grid or tile), bright and colourful light (user, 2026-11-29: the `toon_bright`
   look; darkness only for the story's turn), soft continuous motion, held
   props really held.
9. **No generative image or video services.** Everything is rendered by our own engines: Godot, or a three.js
   scene we write (`tf three`, docs/THREE_SPEC.md; user, 2026-12-05).
10. Commit directly on `main`.
11. **Make it grand** (user, 2026-11-24, on the Doctor Doom demo: "this is the level of grand I am looking for"):
    every place feels like a film set at full scale: a crowd that fills the hall, light you can see (beams and
    shafts in haze), the subject cut out by backlight, a camera that sells the size (a high wide before the
    close-up), and set pieces that pay off big (a portal that swirls, a wall that comes down). Never a small
    empty room with one lamp. How: references/cinematics.md section 10.
12. **Kimodo first for character animation** (user, 2026-11-26): if Kimodo can make the motion, generate it there
    before posing by code, downloading or reusing a clip. What counts as feasible: AGENTS.md rule 12; how:
    docs/ACTOR_SPEC.md "Generated motions".
13. **It should feel like watching a film, not a gag reel** (user, 2026-11-29, briefing the Mona Lisa Short: "make it
    look as if we are really watching a movie with the small details given attention to as well like people walking
    around... not just gags all over the place in every short. kinda like the casino video we had analysed"). The
    viewer should feel they are watching the story happen in front of them:
    - **Every place is alive** even when nobody in the story is moving: people walking their own routes in
      foreground, midground and background, a guard pacing, a copyist painting, horse cabs rolling past, pigeons,
      dust in the light, a barge on the river, a flag in the wind. Life fills the frame between the beats.
    - **Small, true details** sell the place: the four iron pegs, the brass post in the 1911 photograph, the plaque on
      the gate, the bookstalls on the quay, wear on the floor. Research the real place (references/realism.md).
    - **Cover it like a film:** an establishing wide (often a crane down through the place), then go in. Use eyelines,
      cut on action, keep continuity of light, props and people across cuts, and let the camera discover the action.
    - **Gags only where the true story is funny** (the plumber who holds the door, the left thumb, Napoleon). Play them
      straight, inside the scene, with a reaction. Everything else is observed action, not pop-ins or emoji.
    - **Every beat still has its payoff on its word** (rule 3); the payoff happens to the world, not on top of it.
    Model: the afterhour casino video (`docs/research/afterhour_casino_breakdown_2026-11-29.md`) and the approved
    Mona Lisa hook (`episodes/mona_lisa`: a crane through the Salon Carré's light shafts, then the glass close-up).
14. **Scripts written to go viral.** When the user asks for a script (or a script from another tool is weak), write it
    with references/script-and-gags.md: line one is the paradox with its reason in about 4 s, then a chain of "but /
    so", one picture per sentence, the worst complication late, the last line snapping back to the first. Every fact
    is sourced, and the length suits the story (the user accepts up to ~100 s when it makes a good Short).

## The workflow

1. **Pitch** three angles (hook, title, escalation, ending); the user picks one.
2. **Script** with the formula in references/script-and-gags.md. Check every fact and number and
   keep the sources. The user approves the script.
3. **Beat sheet** (`episodes/<id>/beats.md`): group the lines that belong to one action. For each
   setup, record the place, the word-anchored actions and reactions, and what motivates each cut.
4. **Places, cast and assets.** List every place, character and hero prop the beats need. Run
   `python pipeline/tf.py props <words>` and `tf library`. For anything missing, prepare an asset
   request (references/assets.md) and ask the user **once, batched**, before building.
5. **Voice first:** `tf voice <id>` (one take for the whole script; words timed by forced
   alignment). Shot timing comes from the real narration, never from guesses.
6. **Build each shot:** the set or gag (`episodes/<id>/gags/*.gd`), actors and cues, the camera
   (references/cinematics.md), light and atmosphere (references/realism.md), motion phases
   (references/motion.md). Generate `episode.json` from `episodes/<id>/make_episode.py`.
7. **Self-review, then show:** `tf shot <id> <name>`; look at 8 evenly spaced frames, one frame at
   full size and one brightened; `tf framing`; `tf test`. Fix what you see before the user sees it.
   Record the user's verdict with `tf shot <id> <name> --decide …`.
8. **Final render** once every shot is approved: `tf render <id>` (1080×1920, 60 fps, motion blur).
   Watch samples of the finished MP4. Then the thumbnail, title and description (with CC-BY credit
   lines for any pack that needs them).
9. **Grow the library:** save good looks (`tf look save`), shot templates (`library/shots/`),
   generic gags (`library/gags/`), and add new lessons to this skill's references.

## Shot checklist (before the user sees anything)

- [ ] The action reads from three stills (start, contact, settle) with no effects or captions.
- [ ] Someone causes what happens; contacts land on their words; the payoff holds ≥ 0.4 s, still alive.
- [ ] The place is the one the story names, dressed with real objects, signage and wear.
- [ ] Bright and colourful (`toon_bright`, bays `"mood": "bright"`): soft motivated key, warm fill, a gentle rim,
      one dominant hue per place, subject brightest, readable on a phone; dark only at the story's turn.
- [ ] The camera moves with purpose; the lens suits the shot; there is foreground/midground/background depth.
- [ ] Faces are readable (grey with shading, not a white disc) and fill 15 %+ of the frame in character beats.
- [ ] Nothing important is cut off in 9:16 or hidden under the captions (lower third) or the Shorts UI (right edge).
- [ ] Facts, counts, dates, logos and quotes are accurate and sourced.
- [ ] `tf framing` is clean and `tf test` passes.
- [ ] Compared side by side with an approved shot of the same episode: no less depth, contrast or motion.
- [ ] Grand (rule 11): scale you can feel, visible light, backlit subjects, a payoff that fills the frame.
- [ ] Alive (rule 13): people with their own business in every layer, ambient motion (cabs, birds, dust, flags),
      true small details of the place; it reads as a scene being filmed, not a gag pasted on a set.

## Episode checklist

- [ ] The hook lands in the first 2 s. A new action, reveal or reaction keeps the frame alive.
- [ ] Related lines share coverage when the action keeps developing. Longer takes and transitions earn their time by revealing something or changing the viewer's point of view.
- [ ] Counters land on the spoken number, then `ding`.
- [ ] Faces swap every ~0.4–1.5 s in character beats and match the line's emotion.
- [ ] The ending loops to the opening set (transformed) or lands a clear final image.
- [ ] Sound: a bed under everything plus 1.5-2 effects per second (a whoosh on every whip); no gap over 150 ms; −14 LUFS.
- [ ] 3-4 recurring devices (calendar, map, the lair, the metaphor object) planned in the beat sheet; every number on a real display.
- [ ] Nearly every payoff is followed by a 0.5-1 s reaction face.
- [ ] Every downloaded asset has its LICENSE kept and its credit line in the video description.
