# reg_spiers_v4 · handoff

The v3 cinematic cut re-covered in the afterhour style (user, 2026-11-29: "rebuild reg_spiers in the new style").
v3 stays untouched in `episodes/reg_spiers_v3/`.

**Build:** `cd episodes/reg_spiers_v4 && python make_episode.py` (writes `episode.json`). Always run the pipeline
with `env -u GEMINI_API_KEY ...`: the script is split into finer lines at word boundaries, but the spoken text is
identical, so the cached take is reused; without the key a cache miss fails loudly instead of spending quota.

**What changed from v3:**
- 57 shots (mean 1.41 s) instead of 16 setups: each v3 setup gag (`gags/sequences.gd`, copied from v3) keeps
  animating the action, and `make_episode.py` (`SETUPS`) cuts it into shots that cut on words (`SPLITS`).
- Bright and colourful looks (`bright_in()`; mean storyboard luma 97, saturation 21; reference ~100 / 22).
- Emotes (`EMOTES`), displays (`_displays()`: the DEPARTURES board PERTH → DELAYED → +24 HRS, the Perth shed
  clock 0 → 63 HRS), transitions (whips between angles, push-through into the crate, dissolves on time and place
  jumps, flashes on "Bombay." and the press flashbulbs).
- `gags/sequences.gd`: the floating "FLIGHT DELAYED" text is hidden (the board says it); the reporters are there
  as the door opens (`reverse = door - 0.75`).
- Cameras aim at explicit points, not `<actor>.head`, for actors the sequence gag moves (v3 anchors are read
  before the gag moves them). The engine now refreshes them for gags placed on actors (emotes).

**State (2026-11-29):** all 56 shots rendered as clips in `review/shot_loop/` and self-reviewed at 4 fps; the joined
review cut is `review/shot_loop/full_review.mp4` (79.8 s, 30 fps, no motion blur). Fixed after review: press_2 (the
closed door filled the frame; now from the street over the reporters, Mum's face above them), heat_3 (the passing
shadow prop sat between camera and Reg), hold_2 (notes off frame).
**Next:** the user's verdicts (`tf shot reg_spiers_v4 --serve`); then the final render
(`env -u GEMINI_API_KEY python pipeline/tf.py render reg_spiers_v4`: 1080x1920, 60 fps, motion blur 2; it needs every
shot approved or `--force`).
**Known softness:** the pocket-turned-out gag on "broke," doesn't read from any angle, so it's a face + sweat shot;
the clerk's head partly covers the UNPAID bill at the start of unpaid_1.
