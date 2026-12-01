"""Generates episodes/reg_spiers/episode.json (edit this file, not the JSON).

    python episodes/reg_spiers/make_episode.py

"He Mailed Himself to Australia": Reg Spiers, 1964. Approved script: script.md.
"""
import importlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

PLACE_NAMES = ["terminal", "shed", "bombay", "crate_in", "coverage"]
PLACE_MODULES = [m for m in PLACE_NAMES if (HERE / "places" / f"{m}.py").exists()]

# One single take on the lite model with one-word inline [tags].
NARRATION = {"model": "gemini-3.8-flash-lite-tts", "voice": "Charon", "single_take": True, "inline_tags": True,
             "max_pause": 0.25, "speed": 1.08, "style": ""}

# (line id, shot, place, text, delivery tag). Matches script.md verbatim.
LINES = [
    # HOOK
    ("l1a", "h_stamp", "terminal", "He couldn't afford a flight to Australia,", "tense"),
    ("l1b", "h_shut", "shed", "so he mailed himself there.", "excited"),
    # WHY AND HOW
    ("l2a", "rain_pockets", "london", "Reg Spiers is stuck in London, broke,", "serious"),
    ("l2b", "photo_cal", "lodging", "and his daughter's birthday is coming.", "sighs"),
    ("l3a", "cargo_heave", "shed", "But he works in airport cargo,", "tense"),
    ("l3b", "cod_stamp", "shed", "where a crate can fly now and be paid for later.", "mischievously"),
    ("l4", "john_build", "workshop", "So his friend John builds him one.", "excited"),
    ("l5a", "height_comp", "workshop", "Reg is six foot one.", "serious"),
    ("l5b", "fold_in", "workshop", "The box is five feet long.", ""),
    ("l6a", "pack_items", "workshop", "In go tinned food, a torch, a blanket and two bottles.", "tense"),
    ("l6b", "bottle_water", "workshop", "One for water.", ""),
    ("l6c", "bottle_empty", "workshop", "One for afterwards.", "whispers"),
    ("l7a", "paint_label", "workshop", "The label says paint,", "serious"),
    ("l7b", "fake_map", "workshop", "for a shoe company that doesn't exist.", "mischievously"),
    # THE TRIP
    ("l8", "delay_board", "shed", "Then his flight is delayed a whole day. He just lies there.", "sighs"),
    ("l9a", "hold_open", "hold", "In the air, he climbs out,", "tense"),
    ("l9b", "hold_pee", "hold", "pees into a can,", "whispers"),
    ("l9c", "hold_can", "hold", "and leaves it on the crate.", ""),
    ("l10a", "hold_tilt", "hold", "The plane starts to land.", "tense"),
    ("l10b", "hold_dive", "hold", "He dives back in.", "excited"),
    ("l10c", "hold_orphan_can", "hold", "The can doesn't.", "whispers"),
    ("l11a", "paris_find", "paris", "In Paris, the baggage handlers find it,", "serious"),
    ("l11b", "paris_fist", "paris", "and blame the English.", "shouting"),
    # BOMBAY
    ("l12a", "bombay_calm", "crate_in", "He's safe.", "whispers"),
    ("l12b", "bombay_flash", "crate_in", "Until Bombay.", "tense"),
    ("l13a", "b_flip", "bombay", "There, his crate sits in the sun", "serious"),
    ("l13b", "b_sun", "bombay", "for four hours. Upside down.", "tense"),
    ("l14", "inside_upside", "crate_in", "Ever sat in a parked car at noon? Now try it upside down.", "serious"),
    ("l15a", "shush_lips", "crate_in", "He can't shout.", "whispers"),
    ("l15b", "strip_clothes", "crate_in", "All he can do is strip naked and wait.", "sighs"),
    # HOME AND PAYOFF
    ("l16", "perth_dump", "perth", "Almost three days later, he's dumped in a cargo shed in Perth.", "serious"),
    ("l17a", "perth_voices", "perth", "When the voices stop,", "whispers"),
    ("l17b", "perth_cut", "perth", "he cuts his way out", "tense"),
    ("l17c", "perth_hitch", "road", "and hitches a ride.", "excited"),
    ("l18a", "adelaide_hug", "adelaide", "He makes it home to Adelaide.", "excited"),
    ("l18b", "unpaid_bill", "insert", "He never pays for the shipping.", "mischievously"),
    ("l19", "john_phone", "workshop", "But back in London, John has heard nothing.", "serious"),
    ("l20a", "john_cal", "workshop", "Sure he's killed his mate,", "tense"),
    ("l20b", "john_call", "workshop", "John calls a newspaper.", "excited"),
    ("l21", "mum_press", "adelaide", "And that's how Reg's mum finds a street full of reporters.", "tense"),
    ("l22a", "reg_wince", "adelaide", "Her son had mailed himself across the world,", "serious"),
    ("l22b", "loop_crate", "workshop", "and never sent John a word.", "whispers"),
]

SHOTS = [(l[1], l[2]) for l in LINES]


def _runs(order, keep):
    """[from, to] shot-ref spans covering the shots of `order` whose index is in `keep`."""
    spans, i = [], 0
    while i < len(order):
        if i in keep:
            j = i
            while j + 1 in keep:
                j += 1
            end = {"shot": order[j + 1]} if j + 1 < len(order) else {"line": LINES[-1][0], "edge": "end", "offset": 30.0}
            spans.append([{"shot": order[i]}, end])
            i = j + 1
        else:
            i += 1
    return spans


def _shown_in(items, own):
    """Each place's gags and actors are drawn only during the place's own shots."""
    order = [s[0] for s in SHOTS]
    idx = {n: k for k, n in enumerate(order)}
    mine = {idx[n] for n in own if n in idx}
    out = []
    for a in items:
        a = dict(a)
        cover = mine
        if "shown" in a:
            cover = set()
            for sp in a["shown"]:
                stop = idx[sp[1]["shot"]] + bool(sp[1].get("next")) if isinstance(sp[1], dict) and sp[1].get("shot") else len(order)
                cover |= set(range(idx[sp[0]["shot"]], stop))
            cover &= mine
        if not cover:
            continue
        a["shown"] = _runs(order, cover)
        out.append(a)
    return out


def build():
    gags, actors, reveals, overrides, sfx, music = [], [], [], {}, [], []
    for mod in PLACE_MODULES:
        place = importlib.import_module("places." + mod).PLACE
        own = set(place.get("coverage", place["shots"]))
        gags += _shown_in(place["gags"], own)
        actors += _shown_in(place["actors"], own)
        reveals += place.get("reveals", [])
        sfx += place.get("sfx", [])
        overrides.update(place["shots"])
    sound = HERE / "places" / "sound.py"
    if sound.exists():
        mod = importlib.import_module("places.sound")
        sfx += mod.SFX
        music += mod.MUSIC
    shots = []
    for name, _place in SHOTS:
        s = {"name": name, "duration": {"fit": True, "min": 0.9, "tail": 0.1}}
        s.update(overrides[name])
        shots.append(s)
    lines = []
    for lid, shot, _place, text, style in LINES:
        ln = {"id": lid, "shot": shot, "at": 0.0, "text": text}
        if style:
            ln["style"] = style
        lines.append(ln)
    return {
        "schema_version": "0.1",
        "id": "reg_spiers",
        "title": "He Mailed Himself to Australia in a Box",
        "description": "In October 1964, Australian athlete Reg Spiers shipped himself C.O.D. from London to Perth in a wooden crate.",
        "set": "specs/sets/reg_spiers.json",
        "look": "toon_drama",
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": NARRATION,
        "captions": {"enabled": True, "max_words": 2, "style": "toon"},
        "ambience": [{"sound": "room_tone", "gain": -30, "duck": 0.5}],
        "music": music,
        "sfx": sfx,
        "lines": lines,
        "actors": actors,
        "gags": gags,
        "reveals": reveals,
        "shots": shots,
    }


def main():
    episode = build()
    (HERE / "episode.json").write_text(json.dumps(episode, indent=1) + "\n", encoding="utf-8")
    print(f"wrote episode.json: {len(episode['shots'])} shots, {len(episode['lines'])} lines")


if __name__ == "__main__":
    main()
