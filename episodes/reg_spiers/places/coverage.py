"""Timed setups for the story between the four principal camera setups."""
from .common import W, cam, frame, move, span
from .looks import LONDON_RAIN, indoor
from .sound import fx, bed

AMBER = indoor(ambient="#7b6658", energy=0.44, haze=0.014, haze_col="#c8a17b", sat=0.88)
HOLD = indoor(ambient="#585875", energy=0.42, haze=0.012, haze_col="#9b7c78", sat=0.86)
HEAT = indoor(ambient="#835944", energy=0.43, haze=0.016, haze_col="#d7a37a", sat=0.95)
DAY = {
    "base": "day", "time": "15:40",
    "sun": {"elevation": 30, "azimuth": 160, "energy": 1.8, "color": "#ffdfb4"},
    "grade": {"contrast": 1.08, "saturation": 0.92, "vignette": 0.21, "grain": 0.016},
}
LOOKS = {
    "london": {**LONDON_RAIN, "ambient": {"color": "#697485", "energy": 0.50, "sky": 0.14},
               "grade": {"contrast": 1.08, "saturation": 0.91, "vignette": 0.25, "grain": 0.017}},
    "lodging": AMBER, "shed": LONDON_RAIN, "workshop": AMBER,
    "hold": HOLD, "paris": {**LONDON_RAIN, "time": "06:15"}, "crate_in": HEAT,
    "perth": AMBER, "road": DAY, "adelaide": DAY, "insert": AMBER,
}
CAST = {
    "r": "toon_reg_spiers", "hot": "toon_reg_spiers_hot", "j": "toon_reg_john",
    "l": "toon_reg_loader", "f": "toon_reg_french", "m": "toon_reg_mum",
    "d": "toon_reg_daughter", "p": "toon_agent",
}

# Each setup supplies the camera origin, aim and lens. Distances are metres in its own bay.
# The expression pairs mark the actor's reaction before and after the contact word.
SETUPS = {
    "rain_pockets": ("london", "l2a", "broke,", (0.68, 1.48, 2.54), (0, 0.98, 0), 39, "r", "nervous", "sad", "cloth"),
    "photo_cal": ("lodging", "l2b", "birthday", (0.41, 1.77, 1.46), (0, 0.84, 0.12), 40, "r", "sad", "love", "paper"),
    "cargo_heave": ("shed", "l3a", "cargo,", (0.90, 1.38, 2.92), (0, 0.87, -0.06), 38, "r", "determined", "thinking", "thud"),
    "cod_stamp": ("shed", "l3b", "paid", (-0.49, 1.74, 1.47), (0, 0.85, 0.16), 46, "l", "neutral", "determined", "wood_hit"),
    "john_build": ("workshop", "l4", "builds", (-0.07, 1.80, 2.73), (0.04, 1.04, 0.09), 34, "j", "determined", "grin", "wood_hit"),
    "height_comp": ("workshop", "l5a", "one.", (0.27, 1.39, 2.74), (0.28, 1.14, -0.20), 38, "r", "neutral", "smug", "latch"),
    "fold_in": ("workshop", "l5b", "five", (0.98, 1.96, 2.55), (0.23, 0.83, 0.01), 33, "r", "nervous", "deadpan", "wood_hit"),
    "pack_items": ("workshop", "l6a", "food,", (0.43, 2.34, 2.16), (0.12, 0.66, 0.10), 33, "r", "surprised", "happy", "thud"),
    "bottle_water": ("workshop", "l6b", "water.", (0.18, 1.40, 1.80), (0, 0.91, 0), 39, "r", "happy", "happy", "drop"),
    "bottle_empty": ("workshop", "l6c", "afterwards.", (-0.35, 1.39, 1.66), (0, 0.86, 0), 40, "r", "neutral", "side_eye", "latch"),
    "paint_label": ("workshop", "l7a", "paint,", (-0.88, 1.24, 1.67), (0, 0.62, 0.25), 41, "j", "neutral", "smug", "paper"),
    "fake_map": ("workshop", "l7b", "exist.", (0.67, 1.97, 1.73), (0, 0.86, 0.19), 45, "r", "thinking", "scheming", "paper"),
    "delay_board": ("shed", "l8", "delayed", (0.43, 1.83, 2.40), (0, 0.88, 0.16), 39, "r", "sad", "sleepy", "metal_slam"),
    "hold_open": ("hold", "l9a", "climbs", (0.60, 1.58, 2.81), (0.19, 0.89, 0), 32, "r", "nervous", "happy", "latch"),
    "hold_pee": ("hold", "l9b", "can,", (-0.69, 1.40, 2.09), (0, 0.95, 0), 39, "r", "nervous", "happy", "water"),
    "hold_can": ("hold", "l9c", "crate.", (0.49, 1.53, 1.93), (0.10, 0.95, 0.08), 43, "r", "neutral", "smug", "latch"),
    "hold_tilt": ("hold", "l10a", "land.", (0.94, 1.60, 2.93), (0, 0.99, -0.12), 34, "r", "neutral", "shocked", "boom_far"),
    "hold_dive": ("hold", "l10b", "in.", (-0.56, 1.84, 2.64), (0.22, 0.83, 0.04), 34, "r", "panic", "panic", "wood_hit"),
    "hold_orphan_can": ("hold", "l10c", "doesn't.", (0.03, 1.13, 1.62), (-0.05, 0.90, 0.20), 46, "", "", "", "metal_slam"),
    "paris_find": ("paris", "l11a", "find", (0.38, 1.48, 2.95), (0.27, 0.99, -0.09), 35, "f", "thinking", "surprised", "latch"),
    "paris_fist": ("paris", "l11b", "English.", (-0.44, 1.63, 2.95), (0.23, 1.02, -0.10), 36, "f", "side_eye", "angry", "paper"),
    "bombay_calm": ("crate_in", "l12a", "safe.", (0.18, 0.79, 1.52), (0, 0.62, -0.12), 32, "hot", "nervous", "happy", "cloth"),
    "bombay_flash": ("crate_in", "l12b", "Bombay.", (0.17, 0.79, 1.53), (0, 0.62, -0.11), 32, "hot", "happy", "shocked", "metal_slam"),
    "shush_lips": ("crate_in", "l15a", "shout.", (0.10, 0.77, 1.51), (0, 0.63, -0.12), 33, "hot", "nervous", "panic", "cloth"),
    "strip_clothes": ("crate_in", "l15b", "strip", (-0.14, 0.91, 1.59), (0, 0.51, -0.08), 31, "hot", "deadpan", "sleepy", "cloth"),
    "perth_dump": ("perth", "l16", "dumped", (0.83, 1.05, 3.11), (0, 0.58, 0.01), 32, "l", "determined", "neutral", "thud"),
    "perth_voices": ("perth", "l17a", "stop,", (-0.50, 1.28, 3.25), (0, 0.90, -0.83), 33, "", "", "", "metal_slam"),
    "perth_cut": ("perth", "l17b", "out", (0.31, 1.42, 2.00), (0, 0.76, 0.15), 38, "r", "determined", "happy", "latch"),
    "perth_hitch": ("road", "l17c", "ride.", (-0.51, 1.39, 3.32), (0, 0.88, -0.35), 34, "r", "nervous", "happy", "whoosh"),
    "adelaide_hug": ("adelaide", "l18a", "home", (0.27, 1.47, 3.04), (0, 0.94, -0.03), 37, "r", "happy", "love", "cloth"),
    "unpaid_bill": ("insert", "l18b", "pays", (0.41, 1.90, 1.55), (0, 0.85, 0.14), 44, "l", "thinking", "deadpan", "paper"),
    "john_phone": ("workshop", "l19", "nothing.", (0.69, 1.64, 2.38), (0, 0.96, 0.04), 41, "j", "nervous", "sad", "clock_tick"),
    "john_cal": ("workshop", "l20a", "killed", (-0.38, 1.93, 1.52), (0, 0.86, 0.14), 47, "j", "nervous", "panic", "latch"),
    "john_call": ("workshop", "l20b", "calls", (-0.44, 1.43, 2.20), (0, 1.05, -0.02), 42, "j", "nervous", "determined", "phone"),
    "mum_press": ("adelaide", "l21", "reporters.", (0.58, 1.73, -2.26), (0, 1.19, 1.17), 29, "m", "neutral", "shocked", "walla"),
    "reg_wince": ("adelaide", "l22a", "mailed", (-0.22, 1.44, 2.45), (0.05, 1.06, -0.13), 37, "r", "nervous", "side_eye", "latch"),
    "loop_crate": ("workshop", "l22b", "word.", (0.51, 1.75, 1.71), (0, 0.86, 0.14), 43, "j", "sad", "deadpan", "drop"),
}
SHAKE = {"john_build": 0.16, "hold_tilt": 0.24, "hold_dive": 0.27, "bombay_flash": 0.25, "perth_dump": 0.34}
SECOND = {
    "cargo_heave": ("l", 0.57, -0.34, "determined"),
    "john_build": ("r", 0.52, -0.26, "thinking"),
    "height_comp": ("j", 0.55, -0.42, "neutral"),
    "fold_in": ("j", 0.58, -0.38, "thinking"),
    "pack_items": ("j", 0.60, -0.31, "happy"),
    "paris_find": ("f", 0.55, -0.20, "shocked"),
    "paris_fist": ("f", 0.55, -0.23, "side_eye"),
    "adelaide_hug": ("d", 0.49, -0.02, "love"),
    "reg_wince": ("m", -0.27, -0.02, "shocked"),
}
SIT = {"fold_in", "pack_items", "bottle_water", "bottle_empty", "delay_board", "bombay_calm", "bombay_flash",
       "shush_lips", "strip_clothes", "perth_cut"}
HOLDS = {"hold_orphan_can": 0.19, "mum_press": 0.40}


def actor(shot, place, tag, suffix, x, z, before, after, hit, action="idle", y=0):
    p = frame(place)
    return {
        "id": f"{shot}_{suffix}", "character": CAST[tag], "at": p(x, y, z), "keep_y": True,
        "facing": p(x - 0.10, y, z + 2.0), "action": action, "shown": [span(shot)],
        "cues": [{"t": {"shot": shot}, "expression": before}, {"t": hit, "expression": after}],
    }


def build():
    actors, gags, shots, sfx = [], [], {}, []
    for place in ("london", "lodging", "workshop", "hold", "paris", "perth", "road", "adelaide", "insert"):
        gags.append({
            "id": f"{place}_scenery", "script": "gags/scenery.gd", "t": 0,
            "at": frame(place)(0, 0, 0), "params": {"place": place},
            "shown": [span(name) for name, row in SETUPS.items() if row[0] == place],
        })
    for shot, row in SETUPS.items():
        place, line, word, origin, focus, lens, role, before, after, sound = row
        p = frame(place)
        hit = W(line, word)
        x, y, z = origin
        ax, ay, az = focus
        direction = -1 if z < az else 1
        end = p(x * 0.74 - 0.10, y - 0.04, z - 0.25 * direction)
        shots[shot] = {
            "look": LOOKS[place],
            "camera": move(cam(p(*origin), p(*focus), lens), cam(end, p(ax, ay + 0.02, az), lens)),
        }
        if shot in HOLDS:
            shots[shot]["hold"] = HOLDS[shot]
        if shot == "hold_tilt":
            shots[shot]["camera"]["to"]["roll"] = -8
        if shot in SHAKE:
            shots[shot]["shake"] = [{"t": hit, "amount": SHAKE[shot]}]
        if role:
            actor_z = 0.08 if shot in SIT else -0.34
            seated_y = 0.09 if shot in SIT else 0
            if shot == "mum_press":
                actor_z = -0.43
            actor_x = -0.13 if shot == "john_build" else 0
            if shot == "john_build":
                actor_z = -0.18
            actors.append(actor(shot, place, role, "lead", actor_x, actor_z, before, after, hit,
                                "sit" if shot in SIT else "idle", seated_y))
        if shot in SECOND:
            tag, sx, sz, face = SECOND[shot]
            actors.append(actor(shot, place, tag, "other", sx, sz, face, face, hit))
        if shot == "mum_press":
            for index, (sx, sz) in enumerate([(-0.58, 0.66), (0.61, 0.84), (0.10, 1.18),
                                               (-1.06, 1.52), (0.98, 1.78), (-0.18, 2.14)]):
                reporter = actor(shot, place, "p", f"press{index}", sx, sz, "determined", "surprised", hit)
                reporter["facing"] = p(0, 0, -0.5)
                actors.append(reporter)
        if shot == "perth_voices":
            for index, sx in enumerate((-0.43, 0.47)):
                loader = actor(shot, place, "l", f"walk{index}", sx, -1.45 - index * 0.32,
                               "neutral", "neutral", hit, "walk")
                loader["facing"] = p(sx, 0, -6)
                actors.append(loader)
        params = {"beat": shot, "hit": hit, "start": W(line), "end": W(line, edge="end")}
        if shot == "pack_items":
            params["items"] = [W(line, item) for item in ("food,", "torch,", "blanket", "bottles.")]
        gags.append({
            "id": f"beat_{shot}", "script": "gags/coverage.gd", "t": 0,
            "at": p(0, 0, 0), "params": params, "shown": [span(shot)],
        })
        sfx.append(fx(sound, hit, -14 if sound in {"metal_slam", "boom_far", "walla"} else -11))
    return {
        "gags": gags, "actors": actors, "shots": shots, "sfx": sfx,
        "coverage": shots.keys(),
    }


PLACE = build()
