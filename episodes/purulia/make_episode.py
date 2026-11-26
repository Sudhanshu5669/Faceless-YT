"""Generates episodes/purulia/episode.json (edit this file, not the JSON).

    python episodes/purulia/make_episode.py

"Who Dropped Hundreds of AK-47s on an Indian Village?": the Purulia arms drop, 17 December 1995, told as a mystery.
Script: script.md (v2, with the topple motive; the user said "start making the video", 2026-11-26). Handoff:
HANDOFF.md.

Every place is a gag script in gags/ on one stage set (specs/sets/purulia.json), described by places/<name>.py:
field (Purulia village, night and dawn, the white building, the postman's road), sky (the plane in flight, the
fighter), apron (Karachi and Mumbai), hold (cargo hold and cockpit), cell, office, radar, court, studio (the
interview chair), denmark, insert (calendar, map, question marks).
"""
import importlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

PLACE_NAMES = ["field", "sky", "apron", "hold", "cell", "office", "radar", "court", "studio", "denmark", "insert"]
PLACE_MODULES = [m for m in PLACE_NAMES if (HERE / "places" / f"{m}.py").exists()]

# One single take on the lite model with one-word inline [tags] (performed silently; see the pokhran lesson). No
# leading style: the lite model reads it aloud.
NARRATION = {"model": "gemini-3.8-flash-lite-tts", "voice": "Charon", "single_take": True, "inline_tags": True,
             "max_pause": 0.3, "speed": 1.06, "style": ""}

# (line id, shot, place, text, delivery tag). One line starts every shot (single_take needs it).
LINES = [
    # HOOK
    ("l1a", "h_door", "field", "Villagers in Bengal once woke up", "tense"),
    ("l1b", "h_rifles", "field", "to AK-47s.", ""),
    ("l2a", "h_crane", "field", "Hundreds of them,", "serious"),
    ("l2b", "h_sky", "sky", "dropped from the sky.", ""),
    ("l3a", "h_calendar", "insert", "And 31 years later,", "serious"),
    ("l3b", "h_qmark", "insert", "big questions are still open.", "whispers"),
    # QUESTION ONE: WHO DROPPED THEM?
    ("l4a", "q1_card", "insert", "Go back one night.", "excited"),
    ("l4b", "k_apron", "apron", "December 1995.", ""),
    ("l5a", "k_takeoff", "apron", "A cargo plane leaves Karachi,", "tense"),
    ("l5b", "hold_boxes", "hold", "packed with rifles, rocket launchers", ""),
    ("l5c", "hold_grenades", "hold", "and grenades.", ""),
    ("l6a", "cockpit", "hold", "On board: a Latvian crew,", "serious"),
    ("l6b", "hold_bleach", "hold", "a British arms dealer,", ""),
    ("l6c", "hold_davy", "hold", "and a Dane calling himself Kim Davy.", "whispers"),
    ("l7a", "flyover", "field", "Around 11 at night, it comes in low,", "tense"),
    ("l7b", "ramp_push", "hold", "and shoves the crates out.", "excited"),
    ("l8a", "drift_top", "sky", "But investigators believe", "serious"),
    ("l8b", "white_house", "field", "they miss their target.", ""),
    ("l9a", "crowd_box", "field", "So the villagers get them.", "excited"),
    ("l9b", "bury", "field", "Some bury them.", ""),
    ("l9c", "well", "field", "Some drop them down wells.", ""),
    ("l9d", "sell", "field", "Some sell them.", "mischievously"),
    # QUESTION TWO: HOW DID HE ESCAPE?
    ("l10a", "q2_card", "insert", "Four days later,", "tense"),
    ("l10b", "return_sky", "sky", "the same plane flies back across India.", ""),
    ("l11a", "jet", "sky", "The Air Force forces it down", "shouting"),
    ("l11b", "touchdown", "apron", "in Mumbai.", ""),
    ("l12a", "argue", "apron", "On the ground, Davy argues about the landing fees.", "serious"),
    ("l12b", "stroll", "apron", "Then he goes off to pay them.", ""),
    ("l13", "empty_door", "apron", "He never returns.", "whispers"),
    ("l14a", "arrest", "apron", "The others are arrested.", "serious"),
    ("l14b", "train", "field", "He, investigators say, slips away to Pune,", ""),
    ("l14c", "mountain", "denmark", "then Nepal.", ""),
    # QUESTION THREE: WHO KNEW?
    ("l15a", "cell_lean", "cell", "Then the arms dealer, Peter Bleach, says something huge:", "tense"),
    ("l15b", "phone", "office", "he told British officials about this months earlier.", "whispers"),
    ("l16a", "desks", "office", "Spy agencies in several countries had been tipped off.", "serious"),
    ("l16b", "teacup", "office", "That part isn't disputed.", ""),
    ("l17a", "postman_ride", "field", "A warning from Delhi to Bengal", "tense"),
    ("l17b", "postman_door", "field", "reportedly arrived too late.", "sighs"),
    ("l18a", "switch", "radar", "And Bleach claims a key Air Force radar was switched off.", "serious"),
    ("l18b", "radar_dark", "radar", "That night only.", "whispers"),
    # QUESTION FOUR: WHO WERE THEY FOR?
    ("l19a", "court_stamp", "court", "A court ruled they were meant", "serious"),
    ("l19b", "marga_house", "field", "for a religious group called Ananda Marga.", ""),
    ("l20a", "interview", "studio", "Davy has said the aim was to arm a militia,", "tense"),
    ("l20b", "secretariat", "studio", "and topple Bengal's Communist government.", ""),
    ("l20c", "shutters", "studio", "He also calls it self-defence.", "serious"),
    ("l21a", "interview_push", "studio", "Then he goes further.", "whispers"),
    ("l21b", "shadows", "studio", "He claims India's own government backed the drop.", "tense"),
    ("l22a", "denied", "court", "The CBI says that's false.", "serious"),
    ("l22b", "empty_table", "court", "And no proof has come out.", ""),
    # TODAY
    ("l23a", "cell_slam", "cell", "The crew and Bleach got life,", "serious"),
    ("l23b", "release", "cell", "but all were free by 2004.", ""),
    ("l24a", "dk_street", "denmark", "Davy surfaced in Denmark,", "tense"),
    ("l24b", "dk_gavel", "court", "where courts have refused to send him to India.", ""),
    ("l25a", "dk_steps", "denmark", "This November, he was in court again.", "serious"),
    ("l25b", "dk_judges", "court", "The verdict hasn't come.", "whispers"),
    # LOOP
    ("l26a", "map_plane", "insert", "So did this plane slip through,", "tense"),
    ("l26b", "end_qmark", "insert", "or did someone let it in?", "serious"),
    ("l26c", "loop_door", "field", "All we know for sure is...", "whispers"),
]

SHOTS = [(l[1], l[2]) for l in LINES]


def _fx(name, at, gain=-6.0, **kw):
    d = {"file": f"audio/lib/sfx/{name}.wav", "at": at, "gain": gain}
    d.update(kw)
    return d


def placeholder_camera(place):
    return {"at": {"anchor": place, "offset": [0, 1.6, 6]}, "look_at": {"anchor": place, "offset": [0, 1.2, 0]},
            "lens_mm": 35}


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
    """Each place's gags and actors are drawn only during the place's own shots. An item's own "shown" spans (shot
    references) are clipped to its place's shots."""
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
                stop = idx[sp[1]["shot"]] if isinstance(sp[1], dict) and sp[1].get("shot") else len(order)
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
        own = set(place["shots"])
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
    for name, place in SHOTS:
        s = {"name": name, "camera": placeholder_camera(place), "duration": {"fit": True, "min": 0.9, "tail": 0.1}}
        s.update(overrides.get(name, {}))
        shots.append(s)
    lines = []
    for lid, shot, _place, text, style in LINES:
        ln = {"id": lid, "shot": shot, "at": 0.0, "text": text}
        if style:
            ln["style"] = style
        lines.append(ln)
    return {
        "schema_version": "0.1",
        "id": "purulia",
        "title": "Who Dropped Hundreds of AK-47s on an Indian Village?",
        "description": "The Purulia arms drop, West Bengal, 17 December 1995.",
        "set": "specs/sets/purulia.json",
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": NARRATION,
        "captions": {"enabled": True, "max_words": 2, "position": 0.87},
        "ambience": [{"sound": "drone", "gain": -28, "duck": 0.5,
                      "curve": [[0, 0.0], [{"shot": "q1_card"}, 0.0], [{"shot": "q1_card", "at": 1.0}, 1.0]]}],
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
