# mona_lisa · handoff

"He Built the Mona Lisa's Glass Case. Then He Stole Her." The 1911 theft told in the second person: you are Vincenzo
Peruggia. Script v4 (`script_v4.md`) was written by Claude and approved by the user (2026-11-29); v3 (`script.md`) was
ChatGPT's draft. Beat sheet and place list: `beats.md`.

**The user's brief for this one (2026-11-29):** grand, and it should feel like *watching a film happen*: living places,
people walking around, small details. Not gags everywhere. Model: the afterhour casino video
(`docs/research/afterhour_casino_breakdown_2026-11-29.md`).

**Build:** `python episodes/mona_lisa/make_episode.py` writes `episode.json`. Run the pipeline with
`env -u GEMINI_API_KEY ...` from now on: the narration take is cached (Charon, flash-lite, speed 1.1, 84.2 s), and
without the key a cache miss fails loudly instead of spending quota. The script is split into 48 pieces (`LINES`); the
words and styles must not change, or the take is re-recorded.

**Assets (all approved by the user 2026-11-29):**
- `incoming/polyhaven_monalisa/`: Poly Haven CC0 models (frames, furniture, lamps, trunk...), textures, 2 HDRIs. See its
  LICENSE.txt and URLS.txt.
- `incoming/paintings_monalisa/`: public-domain paintings from Wikimedia Commons (SOURCES.md), downscaled copies in
  `tex/`. `ref_*` = the 1911 empty-wall photo, Peruggia's police photo, the 1875 painting of the Salon Carré (study only).
- `incoming/quaternius_horse/horse.glb`: Quaternius "Horse" (poly.pizza/m/qvTrSG9pZF, CC0, animated). Not the blocky
  Cube World horse (D3hAeqeDBE) first proposed: that one clashes with the realistic sets.
- `incoming/music_monalisa/Sneaky Snitch.mp3`: Kevin MacLeod, CC BY 4.0. **Credit line in the description** (in its
  LICENSE.txt).
- Sound library: `python episodes/mona_lisa/make_audio.py` builds `audio/lib/` (Sonniss cuts, a synthesised glass
  tink, the music as WAV).
- Sounds: the Sonniss GDC 2026 bundle already in `incoming/sonniss_gdc2026/` (antique clocks, luggage, locks, paper,
  crowds, church bells).

**Engine additions made for this episode:** toon hats (`flatcap bowler boater kepi bicorne widehat beret tophat`) and
outfits (`smock uniform longdress`) in `godot/scripts/actors/toon.gd` (docs/TOON_SPEC.md); a camera `near` clip
(docs/CAMERA_SPEC.md). Cast: `library/characters/toon_ml_*.json` (Peruggia, guard, workers, copyist, 1911 visitors).

**Sets:** bays in `specs/sets/mona_lisa.json` (all empty anchors; places are gags). `gags/salon_carre.gd` is the Salon
Carré: red cloth walls hung frame to frame (hand-placed pictures in `HANG`, the rest filled deterministically), dado
with lozenges, gilded cornice and cove, glass roof with sun shafts and dust, benches, the brass post and rail, the
Mona Lisa in her walnut box on four pegs, the pane Peruggia fits (`glass_in`, `tap`), the Grande Galerie through the
east and south doors. Params: `mona` hung | empty | back (for later beats).

**State (2026-11-29):** the hook (line 1) is **approved by the user** ("the two shots are amazing"), with sound: Sneaky
Snitch from the first word, the gallery murmur, the latch as the pane seats, the glass tink on "out" (-13.5 LUFS). It is
two shots, rendered for review in `review/shot_loop/`:
`h_crane` (a crane down through the light shafts to Peruggia at the Mona Lisa, the hall full of visitors) and `h_glass`
(close on the glass: the pane seats, he taps it on "out", a sheen runs across, he turns and winks). All other lines are
still placeholder stills (`v_l..`).

`gags/quai.gd` is the Quai du Louvre (origin `Q` = world z 6000, far from the gallery): the Louvre's river front in pale
limestone (plaster colour + ashlar relief), arcades, pedimented windows, mansard with dormers, a domed pavilion with
the tricolour, the Guichets (three vaulted passages onto the Cour du Carrousel, iron gates that swing shut on `gate`,
the plaque LE MUSÉE EST FERMÉ LE LUNDI), the workers' ENTRÉE DU SERVICE door (for line 3), plane trees, gas lamps,
bouquinistes, the Seine with a barge, the Pont des Arts, the Left Bank (procedural Haussmann fronts), the Institut de
France dome, the Eiffel Tower far downriver; fiacres pulled by the Quaternius horse (walk cycle synced to speed),
pigeons that burst up on `lift`.

Line 2 is built as `q_walk` (crane from over the road down to Peruggia in his flat cap walking along the arcade; a
fiacre rolls under the crane; pigeons lift on "Peruggia") and `q_gate` (the guard swings the Guichets gate shut on
"closed" beside the plaque). Rendered for review, **waiting for the user's verdict**.

**Next:** after the verdict, line 3 (the workers' door at dawn, same set), then lines 4-8 in the gallery (mona: empty)
and the service stair (new gag), following `beats.md`.
**Known softness:** in `h_glass` his left hand on the glass is small in frame (short toon arms); the sheen and the
wink carry the beat. The ceiling cove's painted panels barely show.
