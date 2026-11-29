# mona_lisa · handoff (for Codex, Claude or anyone continuing)

*Last updated 2026-11-30 by Claude. Read this whole file, then `AGENTS.md` (the user's standing rules) and the
`toon-short` skill (`.agents/skills/toon-short/SKILL.md`, the same as `.claude/skills/toon-short/`).*

## 1. The video and the vision

**"He Built the Mona Lisa's Glass Case. Then He Stole Her."** The true story of the 1911 Mona Lisa theft as a vertical
YouTube Short (1080x1920), told in the second person: *you* are Vincenzo Peruggia, the Italian glazier who helped glaze
the Louvre's paintings and then walked out with the Mona Lisa. Narration is 84 s; the approved script is
`script_v4.md` (sources and fact flags inside). Beat sheet, places and cast: `beats.md`.

**The user's brief for this episode (2026-11-29). This is the vision, so build to it:**

> "make this one's animation grand and nice as well and make it look as if we are really watching a movie with the
> small details given attention to as well like people walking around. the video should make us feel we are really
> watching it happening in front of us, not just gags all over the place in every short. kinda like the casino video
> we had analysed"

What that means in practice (also the skill's standing rule 13, "Feels like a film, not a gag reel"):
- **Every place is alive.** Visitors, guards, workers and passers-by walk their own routes in foreground, midground
  and background. Horse cabs roll past, pigeons peck and fly, dust drifts in sunbeams, the barge moves, the flag waves.
  Never an empty set with one actor.
- **Small, true details of the real place.** Build from the reference photos (`incoming/paintings_monalisa/ref_*`).
  Examples: the four iron pegs, the brass post under the painting, the carved dado, the salon hang frame to frame, the
  plaque on the gate.
- **Film coverage.** Open a new place with a grand wide (often a crane down through the space), then go in. Use
  eyelines, cut on action, and keep light, props and people continuous across cuts.
- **Gags only where the true story is funny** (the plumber who holds the door, "your left" thumb, the detective
  leaning on the table with her under it, Napoleon). Play them straight, inside the scene, then a reaction face.
  No pop-in objects, no floating text, no emoji everywhere.
- **Grand and bright** (AGENTS.md rules 5 and 11): big real-scale places, visible light (shafts in haze), warm saturated
  colour. Darkness only at the story's turn (line 15, the two years in the trunk).
- **Every payoff still lands on its word** (a contact, a reveal, an expression change on the spoken word).

**The quality bar is the approved hook** (`h_crane`, `h_glass`). The user called it "amazing". Watch
`review/shot_loop/00_h_crane.mp4` and `01_h_glass.mp4` before building anything, and match or beat them: a crane
through the Salon Carré's light shafts past 30 visitors in period dress to Peruggia at the Mona Lisa, then the glass
seating, his knuckle tap with a sheen across the pane, a turn and a wink.

## 2. State

| Lines | Shots | Status |
|---|---|---|
| l01a-l01b (hook) | `h_crane`, `h_glass` | **Approved** by the user ("the two shots are amazing"), with sound |
| l02a-l02b | `q_walk`, `q_gate` | Built and rendered; **waiting for the user's verdict** (`tf shot mona_lisa --status`). Known weak points: the façade is cleaner and simpler than the gallery, the guard faces away from us as he shuts the gate, and the horse cab only shows in the high frames |
| l03-l26b | `v_l03` ... `v_l26b` | Placeholder stills (one per line). Replace them, following section 4 |

## 3. How this episode is built (read before editing)

- **Generate, don't hand-edit:** `python episodes/mona_lisa/make_episode.py` writes `episode.json`. Edit the
  Python, never the JSON.
- **Always run the pipeline with the Gemini key unset:** `env -u GEMINI_API_KEY python pipeline/tf.py ...` (PowerShell:
  `$env:GEMINI_API_KEY=""` first). The narration is one cached take (Charon, flash-lite, speed 1.1). The free tier
  allows ~10 requests a day, and a cache miss must fail loudly, not re-record.
  **Never change the words or styles in `LINES`** (that re-records). If you need to cut mid-line, split a line into
  pieces at a word boundary so the joined text stays identical, as `episodes/reg_spiers_v4/make_episode.py` does with
  `SPLITS`.
- **Coordinates are world points.** `P(x, y, z)` = a world point. The gallery bay sits at the world origin and the
  `salon_carre` gag is unrotated there, so gag-local = world. Do **not** use `{"anchor", "offset"}` for actors: offsets
  are `[right, up, forward]` with right = −x, which caused confusion. Each place gets its own far-away origin so sets
  never see each other: gallery = origin, quay = `Q` = z 6000 (helpers `QP`, `qcam`). Use z 12000, 18000... for new
  places (float precision is fine there).
- **One gag per place**, in `gags/`: `salon_carre.gd` (gallery) and `quai.gd` (the Louvre quay). Each gag has a header
  comment with its params and anchors. Scene life (fiacres, pigeons, barge, dust) lives in the gag; people are actors
  in `make_episode.py` (routes with `speed` and `start`, crowds with `area`).
- **Visibility windows:** every gag and actor has `shown: [[from, until]]` (until = the next place's first shot), so
  places don't overlap in time. When you add a shot after a place, update the `until`.
- **Timing refs:** `W(line, word, offset)` → `{"line", "word", "offset"}`, e.g. `W("l01a", "case", -0.05)`. A route
  that must begin when its shot begins: `"start": {"shot": "q_walk"}` (otherwise the walker started at scene time 0 and
  was long gone).
- **Narration times** (scene seconds; they shift slightly if holds are added):

```
 0.12 l01a  You helped build the Mona Lisa's glass case.      42.02 l13a You left a thumbprint on the glass.
 3.44 l01b  So you know exactly how to get her out.           43.66 l13b Your left.
 6.25 l02a  You're Vincenzo Peruggia, a handyman in Paris.    44.35 l13c Police only file right thumbs.
 9.58 l02b  And on Mondays, the Louvre is closed.             45.84 l14a They even question you at home.
12.35 l03   So you walk in with the workers, in the same...   47.24 l14b She's right there.
15.27 l04   You lift her off four iron pegs.                  47.95 l14c They leave.
17.41 l05a  On the back stairs, you ditch her frame,          48.48 l15a But you can't sell her.
19.46 l05b  and your glass,                                   49.74 l15b So for two years, she lives in your trunk.
20.38 l05c  and wrap her in your smock.                       52.19 l16a Then you write to an art dealer in Florence,
21.72 l06   But the door at the bottom is locked.             54.06 l16b and sign it "Leonard V."
23.23 l07a  You're unscrewing the doorknob                    55.35 l17a You'll bring her home to Italy.
24.53 l07b  when a plumber walks up,                          56.81 l17b For half a million lire.
26.11 l07c  and opens it for you.                             58.25 l18  He brings the Uffizi's director to your hotel.
27.52 l08a  He thinks you work there.                         60.27 l19a You lift the trunk's false bottom,
28.53 l08b  You stroll into Paris with a Leonardo.            62.07 l19b and there she is, wrapped in red silk.
30.72 l09a  Nobody notices until the next day.                64.32 l20a They take her "to examine her."
32.32 l09b  The guards think she's being photographed.        66.01 l20b The next knock is the police.
34.19 l10a  Paris panics.                                     67.49 l21a Your excuse?
35.29 l10b  The Louvre shuts for a week.                      68.34 l21b Napoleon stole her from Italy.
36.49 l11   When it reopens, thousands queue ... empty wall.  69.83 l21c You just brought her back.
39.85 l12a  Police arrest a poet.                             70.80 l22  Except Leonardo carried her to France himself.
40.95 l12b  They question Picasso.                            72.98 l23  You serve about seven months.
                                                              74.44 l24  Back in the Louvre, 120,000 people ... two days.
                                                              78.34 l25  Your heist made her the most famous painting...
                                                              80.78 l26a Today she sits behind bulletproof glass.
                                                              83.09 l26b And this time, you didn't build it.
```

- **Sound:** `python episodes/mona_lisa/make_audio.py` builds `audio/lib/` (git-ignored) from
  `incoming/sonniss_gdc2026` (licence: commercial use, no credit, never commit the WAVs), a synthesised glass tink,
  and the music. `MUSIC` (beds and ambiences with `at`/`until`) and `SFX` (one-shots on words) are lists in
  `make_episode.py`. Add an ambience per place (street: `street_amb`; church bells for Florence) and 1.5-2 effects per
  second (footsteps, cloth, latches, paper, door, whoosh on whips). Target −14 LUFS (check with ffmpeg `ebur128`).
  Music: "Sneaky Snitch" (Kevin MacLeod, CC BY 4.0) runs from the first word. **Its credit line must go in the YouTube
  description**: `incoming/music_monalisa/LICENSE.txt`.

## 4. What to build next, beat by beat

Build in order, a place at a time. For each new place: storyboard (`tf storyboard mona_lisa --shots a,b`), look at
`preview/storyboard.png`, fix, then render the clips (`tf shot mona_lisa <name>`) and check the strips in
`review/shot_loop/`. **Show the user the first shots of every new place** before building more of it (rule 1). Once
they approve a place's look, build its remaining shots and present them together. You cannot send push
notifications: tell the user in your reply that shots are waiting at `tf shot mona_lisa --serve`
(http://127.0.0.1:8770/).

1. **l03, workers' entrance at dawn** (quay set, `quai.gd`: the `ENTRÉE DU SERVICE` door at `DOOR_X`, anchor
   `quai.door_service`). Same quay, Monday 7 a.m.: low golden light, long shadows, a few early carts, a sweeper. Four
   workers in smocks and flat caps (`toon_ml_worker_a/b/c`) file in with ladders and buckets; Peruggia
   (`toon_ml_peruggia_cap`) slips into the line matching their stride; the porter in the lit lodge window yawns. Camera:
   low beside the line, slow push, the lodge window in the foreground. Lands on "smock" (everyone in the same smock).
2. **l04, the empty Monday gallery** (`salon_carre.gd`, no visitors, `mona: "hung"` until "lift", then the box is gone).
   The same hall in silence: dust in the shafts, no people. Peruggia glances both ways and lifts the box off the wall
   (the gag needs a `lift` param: the box rises off the pegs into his arms). Wide from the doorway, then a 60 mm insert of
   the **four bare pegs** on "pegs" (they already exist under the box: `salon.pegs`).
3. **l05a-l07c, the service stair (new gag `gags/stair.gd`, origin z 12000).** A narrow stone stair (the Visconti
   stair) with an iron rail, worn treads, a window of morning light, the landing stacked with students' canvases, and a
   locked glazed door at the bottom. Stage it as **one continuous action across the lines** (rule 3): on the landing he
   unscrews the box and leans the frame and **his glass** against the wall (the glass flashes in the window light on
   "glass"), and wraps the panel in his smock ("smock"). He goes down and the door won't open ("locked": handle rattle,
   sweat drop). He kneels and unscrews the knob, which comes off in his hand ("doorknob"). Footsteps: a plumber
   (`coverall` blue, flat cap, a tool bag; make `toon_ml_plumber`) comes down behind him (stack vertically: plumber
   above, Peruggia below) and **opens the door with his pliers** on "opens". They nod (l08a: Peruggia's frozen polite
   smile is the reaction).
4. **l08b, out into Paris** (quay set again). Cut on action as the door swings into daylight: a grand high wide of the
   quay with him small in the crowd, the bundle under his arm, a fiacre passing, pigeons, the river. Lands on
   "Leonardo".
5. **l09a-l09b, next day** (gallery, visitors back, `mona: "empty"`). Louis Béroud (`toon_ml_copyist`) sets up his
   easel, looks at the gap and points. A guard shrugs toward the photographers' studio. Cut to the studio's empty camera
   on its tripod (a small new set, or a corner of the gallery). The time jump: a calendar insert MARDI 22 AOÛT 1911
   (`library:display` `calendar`).
6. **l10-l11, panic and the empty wall** (quay: gendarmes run, whistles, the gates clang shut on "shuts" using the
   existing `gate` close param; newsboys). Then a crane up over a queue snaking along the façade ("thousands"), and
   inside, faces looking up at the four pegs while a woman lays flowers ("empty wall").
7. **l12-l14, the hunt.** Apollinaire (caricature: big round face, slicked hair, a pipe) is led out of a Paris doorway
   by gendarmes. Picasso (dark fringe, round dark eyes, striped shirt) sits before a magistrate. The police evidence
   room: a magnifier over the glass, and the thumbprint fills the frame ("thumbprint", "left"); clerks flip index cards
   of right thumbs. **Peruggia's room (the hub, `gags/room.gd`)**: iron bed, an oilcloth table, the trunk, a window over
   zinc roofs, a wall calendar and a map. A detective in a bowler writes his notes leaning on the table; the camera
   sinks under it to a gilded corner peeking from the cloth ("right there"); they leave; Peruggia slides down the door.
8. **l15, the turn: the only dark part.** The same room at night by one candle, winter at the window, the calendar
   shedding 1912 and 1913. He opens the trunk and she smiles up at him.
9. **l16-l20, Florence** (new places): the map line Paris → Florence; the Duomo with the Italian tricolour; Alfredo
   Geri's gallery (the letter signed "Leonard V.", 500.000 lire on the page); the HOTEL TRIPOLI-ITALIA stairs; the trunk's
   false bottom, the red silk, her face; the knock, two carabinieri (`hat: bicorne`).
10. **l21-l23, the courtroom and the Alps cutaway:** Peruggia proud in the dock; old Leonardo (long white beard) with a
    mule cart crossing an Alpine pass, the panel strapped on; the judge's eyebrow; seven calendar pages in a cell.
11. **l24-l26b, the payoff and the loop:** the Salon Carré packed in January 1914 (`mona: "back"`, gendarmes holding a
    line, a turnstile counter landing on 120,000 on "120,000"); a crane up over the sea of heads ("most famous"); a whip
    to today's Salle des États (bulletproof glass, phones up, Veronese's *Wedding at Cana* opposite); push into the
    glass until Peruggia's toon reflection appears over her and winks. That loops to the first shot.

## 5. Lessons and pitfalls from building the first two places

- **Godot typed GDScript:** `var x := expr` fails to compile when `expr` involves a loop variable or an array element
  (Variant). Write `var x: float = ...` or `var s: String = ...`. The pipeline prints `Parse Error: Cannot infer the
  type`.
- **Toons are big-headed with short arms.** A person facing a wall can only be shot in profile: stand them beside the
  object, turned three-quarters to the room, and work with the near hand (how `h_glass` works). From inside an object,
  the head fills the lens.
- **Buildings need depth** (the first quay pass looked like a cardboard cut-out with sky through the arches). Pale
  limestone = plaster albedo + an ashlar normal map. Window glass in daylight needs roughness ~0.55 or it mirrors the
  sky and reads as a hole.
- **Hold the payoff** with a shot `hold` (~0.5 s) when the contact lands on the last word.
- **Camera `near`** (new, docs/CAMERA_SPEC.md) for a lens pressed against something.
- **Period costumes are vocabulary** (docs/TOON_SPEC.md): hats `flatcap bowler boater kepi bicorne widehat beret
  tophat`, outfits `smock uniform longdress`. The cast is `library/characters/toon_ml_*.json`. Add new people the same way.
- A transient ffmpeg failure in `tf shot` (a missing `raw/<shot>.mp4`) went away on a rerun.
- `python pipeline/tf.py test` before every commit (Godot + Python, 46+ tests, including the skills mirror). Commit
  on `main`. Don't commit unrelated uncommitted work from other sessions.

## 6. Assets (all approved by the user, 2026-11-29)

- `incoming/polyhaven_monalisa/`: Poly Haven CC0 models (gilt frames, mirror, iron bed, oil lamp, clocks, chairs,
  tables, cabinets, a trunk `treasure_chest`, a suitcase, street lamps, a bust...), textures (parquet, marble,
  limestone, slate, damask, velvet, plaster, cobbles, monastery stone for the stair, old wood floor), and 2 HDRIs
  (partly cloudy sky; museum interior). LICENSE.txt and URLS.txt are inside.
- `incoming/paintings_monalisa/`: public-domain paintings from Wikimedia Commons (`SOURCES.md`), with texture-size
  copies in `tex/`. `ref_*` are reference photos only: the 1911 empty wall, Peruggia's police photo, the 1875 Salon
  Carré.
- `incoming/quaternius_horse/horse.glb` (CC0, Walk/Gallop/Idle/Eating; `quai.gd` shows how to sync the walk to speed).
- `incoming/music_monalisa/` (Sneaky Snitch, CC BY 4.0: **credit line required**).
- Need something else? Search first (`python pipeline/tf.py props <words>`), then ask the user before any download
  (name, source, size, licence). The user's split: the agent opens the page and clicks Download, the user clicks Save.
  Files then land in the root of `incoming/`: move them into their own folder with a LICENSE.txt.
