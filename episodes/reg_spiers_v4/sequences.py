"""Shot order, cast and sound cues for the continuous Reg Spiers setups."""
from places.common import W, cam, frame
from places.looks import BOMBAY_NOON, indoor

WORKSHOP = indoor("#9f9b87", 0.45, 0.012, "#a58b6b", sat=1.04)
LODGING = indoor("#8c9fac", 0.40, 0.011, "#839ea4", sat=0.93)
FREIGHT = indoor("#83a5a6", 0.59, 0.013, "#9ebeb5", sat=1.04)
HOLD = indoor("#8d9ca3", 0.40, 0.011, "#a27a62", sat=0.97)
HEAT = indoor("#9c7558", 0.36, 0.012, "#d4a173", sat=1.00)
DAY = {
    "base": "day", "time": "15:40",
    "sun": {"elevation": 32, "azimuth": 145, "color": "#ffe4b6", "energy": 1.6},
    "ambient": {"color": "#c9d4c3", "energy": 0.46, "sky": 0.22},
    "grade": {"contrast": 1.08, "saturation": 0.96, "vignette": 0.15, "grain": 0.013},
}

# A range is inclusive. Every line within it plays against the same shot clock.
ORDER = (
    ("birthday", "lodging", "l2a", "l2b", 36, LODGING),
    ("freight", "shed", "l3a", "l3b", 29, FREIGHT),
    ("build_box", "workshop", "l4", "l5b", 31, WORKSHOP),
    ("packing", "workshop", "l6a", "l6c", 35, WORKSHOP),
    ("waybill", "workshop", "l7a", "l7b", 39, WORKSHOP),
    ("delay", "shed", "l8", "l8", 32, LODGING),
    ("cargo_hold", "hold", "l9a", "l10c", 32, HOLD),
    ("paris", "paris", "l11a", "l11b", 35, DAY),
    ("bombay_flip", "bombay", "l12a", "l13b", 34, {**BOMBAY_NOON,
        "sun": {**BOMBAY_NOON["sun"], "energy": 2.0, "glow": 1.2},
        "grade": {**BOMBAY_NOON["grade"], "contrast": 1.09, "vignette": 0.20}}),
    ("heat", "crate_in", "l14", "l15b", 34, HEAT),
    ("bond_shed", "perth", "l16", "l17b", 34, WORKSHOP),
    ("home", "road", "l17c", "l18a", 33, DAY),
    ("unpaid", "insert", "l18b", "l18b", 42, WORKSHOP),
    ("calling", "workshop", "l19", "l20b", 40, WORKSHOP),
    ("press", "adelaide", "l21", "l22b", 34, DAY),
)

EVENTS = {
    "birthday": {"empty": W("l2a", "broke,"), "photo": W("l2b", "daughter's"), "birthday": W("l2b", "birthday")},
    "freight": {"weigh": W("l3a", "cargo,"), "fly": W("l3b", "fly"), "stamp": W("l3b", "paid")},
    "build_box": {"hammer": W("l4", "builds"), "measure": W("l5a", "one."), "fold": W("l5b", "five")},
    "packing": {"items": [W("l6a", word) for word in ("food,", "torch,", "blanket", "bottles.")],
                "water": W("l6b", "water."), "empty": W("l6c", "afterwards.")},
    "waybill": {"paint": W("l7a", "paint,"), "fake": W("l7b", "exist.")},
    "delay": {"delay": W("l8", "delayed"), "day": W("l8", "day."), "sleep": W("l8", "lies")},
    "cargo_hold": {"climb": W("l9a", "climbs"), "relief": W("l9b", "can,"),
                   "can": W("l9c", "crate."), "pitch": W("l10a", "land."),
                   "dive": W("l10b", "in."), "slide": W("l10c", "doesn't.")},
    "paris": {"find": W("l11a", "find"), "blame": W("l11b", "English.")},
    "bombay_flip": {"safe": W("l12a", "safe."), "flash": W("l12b", "Bombay."),
                    "flip": W("l13a", "sun"), "hours": W("l13b", "hours.")},
    "heat": {"gravity": W("l14", "upside"), "shush": W("l15a", "shout."), "cloth": W("l15b", "strip")},
    "bond_shed": {"drop": W("l16", "dumped"), "door": W("l17a", "stop,"), "escape": W("l17b", "out")},
    "home": {"ride": W("l17c", "ride."), "change": W("l18a", offset=0.02), "hug": W("l18a", "home")},
    "unpaid": {"bill": W("l18b", "pays")},
    "calling": {"quiet": W("l19", "nothing."), "mark": W("l20a", "killed"), "call": W("l20b", "calls")},
    "press": {"door": W("l21", "reporters."), "reg": W("l22a", "mailed"), "word": W("l22b", "word.")},
}

# position, action and timed expressions, in each setup's local stage frame
ACTORS = {
    "birthday": [
        ("reg", "toon_reg_spiers", (0, 0, -0.29), "idle", "sad", {"photo": "love"}),
    ],
    "freight": [
        ("reg", "toon_reg_spiers_cargo", (0, 0, -2.30), "walk", "happy", {"fly": "surprised", "stamp": "scheming"}),
        *[(f"crew{i}", "toon_reg_loader", (x, 0, z), "walk", "neutral", {}) for i, (x, z) in enumerate(
            [(-2.6, -0.4), (2.7, -1.1), (-3.4, -2.3), (3.5, -3.0), (-4.0, -3.9), (1.8, -5.6),
             (2.6, -7.2), (-2.9, -8.2), (3.1, -9.0), (-4.1, -8.9)]
        )],
    ],
    "build_box": [
        ("john", "toon_reg_john", (-0.44, 0, -0.41), "idle", "determined", {"hammer": "grin", "fold": "side_eye"}),
        ("reg", "toon_reg_spiers", (0.32, 0, -0.43), "idle", "thinking", {"measure": "smug"}),
        ("folded", "toon_reg_spiers", (0.04, 0.12, -0.10), "sit", "nervous", {"fold": "deadpan"}),
    ],
    "packing": [
        ("reg", "toon_reg_spiers", (0.04, 0.10, -0.12), "sit", "thinking", {"water": "happy", "empty": "side_eye"}),
        ("john", "toon_reg_john", (-0.63, 0, -0.36), "idle", "neutral", {"empty": "wink"}),
    ],
    "waybill": [
        ("john", "toon_reg_john", (0, 0, -0.34), "idle", "thinking", {"fake": "smug"}),
    ],
    "delay": [
        ("reg", "toon_reg_spiers", (0, 0.23, -0.16), "sit", "sad", {"sleep": "sleepy"}),
    ],
    "cargo_hold": [
        ("reg", "toon_reg_spiers", (0, 0, -0.15), "idle", "nervous",
         {"climb": "happy", "relief": "side_eye", "can": "smug", "pitch": "shocked", "dive": "panic"}),
    ],
    "paris": [
        ("lead", "toon_reg_french", (-0.27, 0, -0.24), "idle", "thinking", {"find": "surprised", "blame": "angry"}),
        ("mate", "toon_reg_loader", (0.38, 0, -0.29), "idle", "neutral", {"blame": "side_eye"}),
    ],
    "bombay_flip": [
        ("reg", "toon_reg_spiers_hot", (0, 0.08, -0.12), "sit", "happy", {"flash": "shocked"}),
        ("left", "toon_reg_loader", (-0.55, 0, -0.48), "idle", "determined", {"flip": "neutral"}),
        ("right", "toon_reg_loader", (0.56, 0, -0.39), "idle", "determined", {"flip": "neutral"}),
    ],
    "heat": [
        ("reg", "toon_reg_spiers_hot", (0, 0.02, -0.10), "sit", "panic", {"shush": "shocked", "cloth": "sleepy"}),
    ],
    "bond_shed": [
        ("porter", "toon_reg_loader", (0, 0, -0.43), "walk", "neutral", {}),
        ("reg", "toon_reg_spiers", (0, 0.10, -0.14), "sit", "determined", {"escape": "happy"}),
    ],
    "home": [
        ("thumb", "toon_reg_spiers", (0, 0, -0.20), "idle", "nervous", {"ride": "happy"}),
        ("reg", "toon_reg_spiers", (-0.26, 0, -0.16), "idle", "happy", {"hug": "love"}),
        ("daughter", "toon_reg_daughter", (0.40, 0, 0.11), "walk", "happy", {"hug": "love"}),
    ],
    "unpaid": [
        ("clerk", "toon_reg_loader", (0, 0, -0.32), "idle", "thinking", {"bill": "deadpan"}),
    ],
    "calling": [
        ("john", "toon_reg_john", (0, 0, -0.32), "idle", "nervous", {"quiet": "sad", "mark": "panic", "call": "determined"}),
    ],
    "press": [
        ("mum", "toon_reg_mum", (0.04, 0, -0.56), "idle", "neutral", {"door": "shocked"}),
        ("reg", "toon_reg_spiers", (0.40, 0, -0.82), "idle", "nervous", {"reg": "side_eye"}),
        ("john", "toon_reg_john", (0, 0, -0.32), "idle", "sad", {"word": "deadpan"}),
        *[(f"press{i}", "toon_agent", position, "idle", "happy", {}) for i, position in enumerate(
            [(-0.49, 0, 0.79), (0.49, 0, 0.89), (0.05, 0, 1.12), (-0.98, 0, 1.72), (0.89, 0, 1.61)]
        )],
    ],
}

EFFECTS = {
    "birthday": [("cloth", "empty", -11), ("paper", "photo", -13)],
    "freight": [("latch", "weigh", -16), ("whoosh", "fly", -10), ("paper", "stamp", -9)],
    "build_box": [("wood_hit", "hammer", -7), ("click", "measure", -13), ("creak", "fold", -14)],
    "waybill": [("paper", "paint", -13), ("paper", "fake", -14)],
    "delay": [("clock_tick", "day", -18), ("cloth", "sleep", -19)],
    "cargo_hold": [("creak", "climb", -14), ("water", "relief", -19), ("click", "can", -9),
                   ("boom_far", "pitch", -17), ("wood_hit", "dive", -9), ("metal_slam", "slide", -19)],
    "paris": [("latch", "find", -15), ("paper", "blame", -14)],
    "bombay_flip": [("metal_slam", "flash", -14), ("thud", "flip", -8), ("clock_tick", "hours", -19)],
    "heat": [("drop", "gravity", -22), ("cloth", "shush", -17), ("cloth", "cloth", -14)],
    "bond_shed": [("thud", "drop", -7), ("metal_slam", "door", -12), ("latch", "escape", -11)],
    "home": [("whoosh", "ride", -13), ("cloth", "hug", -17)],
    "unpaid": [("paper", "bill", -12)],
    "calling": [("clock_tick", "quiet", -19), ("latch", "mark", -13), ("phone", "call", -11)],
    "press": [("walla", "door", -21), ("click", "reg", -10), ("phone", "word", -10)],
}

SYNTHS = {"click", "creak"}
IMPACTS = {"build_box": (("hammer", 0.16),), "cargo_hold": (("pitch", 0.28), ("dive", 0.17)),
           "bombay_flip": (("flip", 0.38),), "bond_shed": (("drop", 0.29), ("door", 0.13))}
ROLL = {"cargo_hold": -3.0, "heat": 6.0}


def append_episode(episode, source_lines):
    names = ["postcard_hook", *(row[0] for row in ORDER)]
    positions = {line["id"]: n for n, line in enumerate(source_lines)}
    for index, (name, place, first, last, lens, look) in enumerate(ORDER, 1):
        loc = frame(place)
        tones = EVENTS[name]
        after = {"shot": names[index + 1]} if index + 1 < len(names) else W(last, edge="end", offset=5)
        shown = [[{"shot": name}, after]]
        episode["lines"].extend({**line, "shot": name} for line in source_lines[positions[first]:positions[last] + 1])
        episode["shots"].append({
            "name": name, "duration": "fit", "look": look,
            "camera": cam(f"{name}_scene.lens", f"{name}_scene.aim", lens, roll=ROLL.get(name, 0.0),
                          dof={"strength": 0.26 if name in {"freight", "bombay_flip", "press"} else 0.39}),
            **({"shake": [{"t": tones[event], "amount": strength} for event, strength in IMPACTS[name]]}
               if name in IMPACTS else {}),
            **({"hold": 0.38} if name in {"cargo_hold", "home", "press"} else {}),
        })
        episode["gags"].append({
            "id": f"{name}_scene", "script": "gags/sequences.gd", "t": 0,
            "at": loc(0, 0, 0), "shown": shown,
            "params": {"sequence": name, "place": place, "start": {"shot": name}, "end": W(last, edge="end"), **tones},
        })
        for role, character, position, action, face, changes in ACTORS.get(name, []):
            x, y, z = position
            episode["actors"].append({
                "id": f"{name}_{role}", "character": character, "at": loc(*position),
                "facing": loc(x, y, z + 2.4), "keep_y": True, "action": action, "shown": shown,
                "cues": [{"t": {"shot": name}, "expression": face},
                         *({"t": tones[event], "expression": expression} for event, expression in changes.items())],
            })
        for effect, event, gain in EFFECTS.get(name, []):
            file = {"sound": effect} if effect in SYNTHS else {"file": f"audio/lib/sfx/{effect}.wav"}
            episode["sfx"].append({**file, "at": tones[event], "gain": gain})
    for event, effect, gain in zip(EVENTS["packing"]["items"], ("thud", "latch", "cloth", "drop"), (-15, -15, -11, -21)):
        episode["sfx"].append({"file": f"audio/lib/sfx/{effect}.wav", "at": event, "gain": gain})
    episode["music"] = [
        {"file": "audio/lib/music/unraveling.wav", "at": {"shot": "birthday"}, "offset": 30.0,
         "gain": -20, "fade_in": 0.8, "fade_out": 0.65, "duck": 0.70},
        {"file": "audio/lib/sfx/plane_cabin.wav", "at": {"shot": "cargo_hold"},
         "until": {"shot": "paris"}, "gain": -18, "fade_in": 0.32, "fade_out": 0.30, "duck": 0.58},
        {"file": "audio/lib/sfx/wind_heat.wav", "at": {"shot": "bombay_flip"},
         "until": {"shot": "bond_shed"}, "gain": -27, "fade_in": 0.35, "fade_out": 0.39, "duck": 0.65},
    ]
    episode["sfx"].append({"file": "audio/lib/sfx/whistle.wav", "at": {"shot": "freight", "at": 0.17}, "gain": -20})
