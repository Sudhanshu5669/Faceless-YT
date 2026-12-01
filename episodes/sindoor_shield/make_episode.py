"""Generates episodes/sindoor_shield/episode.json (run after editing; never hand-edit the JSON).

    python episodes/sindoor_shield/make_episode.py

Stage 0 (2026-12-01): narration + lines + one placeholder shot per beat, enough for `tf voice` to record and time the
approved script v2 (script.md). Shots get their places, gags and cameras as they are built, one at a time.
"""
import json
from pathlib import Path
import revisions

HERE = Path(__file__).resolve().parent

# (line id, text, inline style tag, shot). Tags: only tense / excited / whispers / sighs / mischievously:
# "serious" and "proud" were read aloud by the TTS on 2026-12-01.
# One beat = one shot name (beats.md); a beat's sentences are split into
# phrases so each can carry its own delivery and so captions and cues can point at them.
SCRIPT = [
    ("l1", "Pakistan said it destroyed India's S-400.", "", "hook_tv"),
    ("l2", "Three days later, Modi stood right in front of it.", "mischievously", "adampur_hook"),
    ("l3a", "Because for three nights,", "tense", "ops_room"),
    ("l3b", "Pakistan kept firing,", "", "ops_room"),
    ("l3c", "and India kept catching.", "excited", "ops_room"),
    ("l4a", "Night one.", "tense", "night_one"),
    ("l4b", "Drones and missiles at fifteen Indian military bases,", "", "night_one_map"),
    ("l4c", "from Srinagar to Bhuj.", "", "night_one_map"),
    ("l5a", "India's radars see every one.", "", "radar"),
    ("l5b", "The Army's network, Akashteer,", "excited", "akashteer"),
    ("l5c", "hands each target to the nearest gun.", "", "akashteer"),
    ("l6a", "Then Pakistan aims at something that isn't a base at all.", "tense", "golden_temple"),
    ("l6b", "The Golden Temple.", "whispers", "golden_temple"),
    ("l7a", "Over Amritsar, Akash missiles, made in India,", "excited", "amritsar_fire"),
    ("l7b", "and L-70 guns fire into the dark.", "excited", "amritsar_fire"),
    ("l7c", "The Army says every drone and missile came down.", "", "amritsar_fire"),
    ("l8", "Near Jalandhar, students at LPU watch from their hostel as lights race across the sky.", "tense", "lpu_watch"),
    ("l9a", "Flash. Flash. Flash.", "excited", "lpu_flash"),
    ("l9b", "Blown apart in the air, one after another.", "", "lpu_flash"),
    ("l9c", "And the students are cheering.", "excited", "lpu_flash"),
    ("l10a", "Night two.", "tense", "night_two"),
    ("l10b", "Three to four hundred drones, at thirty-six places,", "", "night_two"),
    ("l10c", "from Leh to Sir Creek.", "", "night_two_sky"),
    ("l10d", "Many of them Turkish.", "", "night_two_sky"),
    ("l11a", "Guns from a 1950s design spit five shells a second.", "excited", "guns_jam"),
    ("l11b", "Other drones are jammed until they fall.", "", "guns_jam"),
    ("l12a", "Night three.", "tense", "night_three"),
    ("l12b", "A ballistic missile streaks toward Delhi.", "", "night_three"),
    ("l13a", "India's long-range layer is waiting:", "", "sirsa"),
    ("l13b", "MRSAM, and the S-400, which reaches four hundred kilometres.", "", "sirsa"),
    ("l13c", "The missile is shot down over Sirsa.", "excited", "sirsa"),
    ("l14", "So Pakistan announces it destroyed that S-400, at Adampur.", "mischievously", "claim_tv"),
    ("l15", "That evening: ceasefire.", "sighs", "ceasefire"),
    ("l16a", "Two days later, the Air Force lays out what it shot down.", "", "briefing"),
    ("l16b", "Turkish drones. Pieces of a Chinese missile.", "", "briefing"),
    ("l17a", "And that destroyed S-400?", "mischievously", "adampur_end"),
    ("l17b", "Modi went to Adampur, and stood right in front of it.", "excited", "adampur_end"),
]

NARRATION = {
    "model": "gemini-3.8-flash-lite-tts",
    "voice": "Charon",
    "single_take": True,
    "inline_tags": True,
    "max_pause": 0.25,
    "speed": 1.1,
    "style": "",
    "script": [t for _, t, _, _ in SCRIPT],
    "script_styles": [s for _, _, s, _ in SCRIPT],
}


# Music: NCS "Montagem Toma" (130 BPM). Track landmarks (s): drop 1 14.52, breakdown 30.92, drop 2 43.42, breakdown
# 74.77, drop 3 87.48. Word times from the 2026-12-01 take: "catching" 8.57, "Flash" 37.11, "ceasefire" 67.95,
# l16a 68.67, "front" (l17b) 77.08. Re-derive both offsets after any retake.
#   cue A from 0, offset 14.52 - 8.57 = 5.95: drop 1 on "catching", the breakdown right after "The Golden Temple",
#     the build under Amritsar and the LPU students, drop 2 on "Flash" (43.42 - 5.95 = 37.47), cut on "ceasefire".
#   cue B from l16a, offset 87.48 - (77.08 - 68.67) = 79.07: the breakdown under the briefing, drop 3 on "front".
MUSIC = [
    {"file": "audio/lib/music/montagem_toma.wav", "at": 0.0, "offset": 5.95,
     "until": {"line": "l15", "word": "ceasefire", "edge": "end", "offset": 0.15},
     "gain": -13, "fade_in": 0.0, "fade_out": 0.35, "duck": 0.55},
    {"file": "audio/lib/music/montagem_toma.wav", "at": {"line": "l16a"}, "offset": 79.07,
     "gain": -13, "fade_in": 0.6, "fade_out": 0.8, "duck": 0.55},
]


def P(x, y, z):
    return {"world": [x, y, z]}


def W(line, word=None, offset=0.0, occurrence=1):
    r = {"line": line}
    if word is not None:
        r["word"] = word
    if offset:
        r["offset"] = offset
    if occurrence != 1:
        r["occurrence"] = occurrence
    return r


def cam(at, look, mm, dof=0.0, **kw):
    c = {"at": P(*at), "look_at": P(*look), "lens_mm": mm, **kw}
    if dof:
        c["dof"] = {"strength": dof}
    return c


# --- places (world origins far apart so no place sees another) -----------------------------------------------------
ADAMPUR = (0.0, 0.0, 0.0)
DHABA = (3000.0, 0.0, 0.0)
HOSTEL = (360.0, 0.0, 0.0)
OPS = (180.0, 0.0, 0.0)
TEMPLE = (540.0, 0.0, 0.0)


def at(origin, x, y, z):
    return (origin[0] + x, origin[1] + y, origin[2] + z)


# Adampur, morning of 13 May: high bright sun from behind the S-400 (south-east, toward the camera's left) so the
# canisters and Modi carry a rim; warm haze over the apron for depth; saturated, high key (toon_bright).
ADAMPUR_LOOK = {
    "base": "toon_bright", "time": "10:20",
    "sun": {"elevation": 30, "azimuth": 195, "color": "#ffe9c8", "energy": 1.7, "shadows": True, "visible": True},
    "ambient": {"color": "#ffe2c2", "energy": 0.62, "sky": 0.22},
    "weather": {"clouds": 0.3, "wind": 0.35},
    "fog": {"begin": 40, "end": 260, "curve": 1.2, "volumetric": 0.004, "color": "#f3dcb6", "anisotropy": 0.6, "length": 40},
    "glow": {"enabled": True, "intensity": 0.5, "bloom": 0.04, "threshold": 1.2},
    "ssao": True,
    "grade": {"contrast": 1.08, "saturation": 1.25, "vignette": 0.12, "grain": 0.0},
}
# The dhaba, night of 10 May: deep blue night, the shed lit warm, the TV cool. Colourful, never murky.
DHABA_LOOK = {
    "base": "toon_drama", "time": "22:40",
    "ambient": {"color": "#8fa4d8", "energy": 0.42, "sky": 0.15},
    "fog": {"begin": 12, "end": 70, "curve": 1.1, "volumetric": 0.02, "color": "#6f7fa8"},
    "glow": {"enabled": True, "intensity": 0.7, "bloom": 0.06, "threshold": 1.0},
    "grade": {"contrast": 1.06, "saturation": 1.25, "vignette": 0.16, "grain": 0.0},
    "exposure": 1.12,
}
HOSTEL_LOOK = {
    "base": "toon_drama", "time": "20:10",
    "moon": {"visible": False},
    "ambient": {"color": "#92a9e2", "energy": 0.65, "sky": 0.3},
    "fog": {"begin": 15, "end": 180, "curve": 1.35, "volumetric": 0.006, "color": "#526a9f"},
    "weather": {"clouds": 0.18, "wind": 0.16},
    "glow": {"enabled": True, "intensity": 0.66, "bloom": 0.06, "threshold": 1.05},
    "grade": {"contrast": 1.04, "saturation": 1.17, "vignette": 0.14, "grain": 0.0},
    "exposure": 1.1,
}


def hook():
    """Lines 1-2: the claim on a dhaba TV, then through the screen to Adampur, where Modi stands before the S-400."""
    D = lambda x, y, z: at(DHABA, x, y, z)
    A = lambda x, y, z: at(ADAMPUR, x, y, z)
    tv = D(0.6, 2.55, -2.45)
    shots = [
        # Over the trucker's shoulder, pushing into the TV until the screen fills the frame (we go through it).
        {"name": "hook_tv", "duration": "fit", "look": DHABA_LOOK,
         "camera": {"from": cam(D(2.7, 1.85, 4.6), D(0.0, 1.7, -2.2), 24, 0.18),
                    "to": cam(D(0.6, 2.42, 0.55), tv, 30, 0.12), "ease": "in"}},
        # Low behind the airmen's berets, craning up past Modi on the dais to the raised canisters behind him.
        # The famous frame: low in the corridor between the airmen, Modi on the dais facing us, the raised canisters
        # towering straight up behind him; the camera sinks and tilts up as he is named, landing on "in front of it".
        {"name": "adampur_hook", "duration": "fit", "look": ADAMPUR_LOOK, "flash_in": 0.16, "hold": 0.35,
         "camera": {"from": cam(A(0.35, 1.35, 7.2), A(0.0, 1.9, 0.0), 26, 0.2),
                    "to": cam(A(0.15, 0.66, 2.9), A(0.05, 4.0, -6.0), 20, 0.12), "ease": "in_out"}},
    ]
    gags = [
        {"id": "dhaba", "script": "gags/dhaba.gd", "t": 0, "at": P(*DHABA), "params": {"flicker": 0.12}},
        {"id": "adampur", "script": "gags/adampur.gd", "t": 0, "at": P(*ADAMPUR), "params": {"raise": 86, "key": [0.0, 1.5, 0.3]}},
    ]
    actors = [
        # The dhaba: two truckers watching, the owner at his stove.
        {"id": "trucker", "character": "toon_ss_trucker_a", "at": P(*D(1.05, 0, 1.35)), "facing": P(*D(0.6, 0, -2.4)),
         "action": "idle", "shown": [[0.0, {"shot": "adampur_hook"}]],
         "cues": [{"t": 0.0, "expression": "neutral"}, {"t": W("l1", "destroyed"), "expression": "shocked"}]},
        {"id": "trucker_2", "character": "toon_ss_trucker_b", "at": P(*D(-0.9, 0, 0.6)), "facing": P(*D(0.6, 0, -2.4)),
         "action": "fold_arms", "shown": [[0.0, {"shot": "adampur_hook"}]],
         "cues": [{"t": 0.0, "expression": "side_eye"}]},
        {"id": "owner", "character": "toon_ss_dhaba_owner", "at": P(*D(-2.3, 0, -1.25)), "facing": P(*D(-2.2, 0, -1.9)),
         "action": "interact", "shown": [[0.0, {"shot": "adampur_hook"}]]},
        # Adampur: Modi on the dais, an officer beside him, the airmen filling the apron in front.
        {"id": "modi", "character": "toon_ss_modi", "at": P(*A(0.0, 0.46, 0.3)), "keep_y": True, "facing": P(*A(0.5, 0.46, 10)),
         "action": "idle_formal", "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]],
         "cues": [{"t": {"shot": "adampur_hook"}, "expression": "determined"},
                  {"t": W("l2", "front", -0.1), "expression": "smug"}]},
        {"id": "officer", "character": "toon_ss_iaf_officer", "at": P(*A(-2.0, 0.46, -0.3)), "keep_y": True,
         "facing": P(*A(-1.5, 0.46, 10)), "action": "idle_formal",
         "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]},
    ]
    # An honour line at attention behind the dais, and the launcher crew by the S-400.
    for i in range(10):
        x = -6.4 + i * 1.42 + (0.0 if i < 5 else 0.0)
        if abs(x) < 1.2:
            continue
        actors.append({"id": f"guard_{i}", "character": ["toon_ss_airman_a", "toon_ss_airman_b", "toon_ss_airman_c", "toon_ss_airman_d"][i % 4],
                       "at": P(*A(x, 0, -3.4)), "facing": P(*A(x, 0, 10)), "action": "idle_formal",
                       "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]})
    for i, (x, z, fx, fz) in enumerate([(4.0, -6.0, 6.0, -8.0), (7.2, -5.6, 8.0, -8.0), (-3.0, -6.4, -1.0, -9.0)]):
        actors.append({"id": f"crew_{i}", "character": "toon_jawan_" + "abc"[i], "at": P(*A(x, 0, z)),
                       "facing": P(*A(fx, 0, fz)), "action": "idle", "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]})
    # Two blocks of airmen either side of a corridor (the camera's path), facing the dais.
    for i, (x0, z0, w, d, n) in enumerate([(-8.0, 3.2, 6.6, 7.5, 30), (1.4, 3.2, 6.6, 7.5, 30)]):
        actors.append({"id": f"airmen_{i}", "character": "toon_ss_airman_a", "at": P(*A(x0 + w / 2, 0, z0 + d / 2)),
                       "facing": P(*A(0, 0, 0)), "action": "idle_formal",
                       "crowd": {"count": n, "area": [w, d], "spacing": 1.1,
                                 "characters": ["toon_ss_airman_a", "toon_ss_airman_b", "toon_ss_airman_c", "toon_ss_airman_d"]},
                       "shown": [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]})
    return shots, gags, actors


def operations():
    def point(x, y, z):
        return at(OPS, x, y, z)

    look = {"base": "toon_drama", "time": "20:00", "sun": {"energy": 0.0, "visible": False},
            "ambient": {"color": "#94b8df", "energy": 0.44, "sky": 0.12},
            "fog": {"begin": 4, "end": 33, "curve": 1.5, "color": "#294a60", "volumetric": 0.012},
            "grade": {"contrast": 1.05, "saturation": 1.16, "vignette": 0.12}}
    shot_in = {"shot": "ops_room"}
    shot_out = {"shot": "golden_temple"}
    shown = [[shot_in, shot_out], [{"shot": "night_two"}, {"shot": "night_two_sky"}]]
    shots = {
        "ops_room": {"name": "ops_room", "duration": "fit", "look": look, "whip_in": "in",
                     "camera": {"from": cam(point(-0.7, 3.95, 6.1), point(0, 2.5, -4.9), 20, 0.12),
                                "to": cam(point(-0.6, 2.66, 1.75), point(-0.25, 2.88, -5.43), 27, 0.06),
                                "ease": "in_out"}},
        "night_one_map": {"name": "night_one_map", "duration": "fit", "look": look,
                      "camera": {"from": cam(point(-0.6, 2.66, 1.75), point(-0.25, 2.88, -5.43), 27),
                                 "to": cam(point(1.05, 3.11, 1.45), point(0.29, 2.89, -5.43), 26),
                                 "ease": "in_out"}},
        "akashteer": {"name": "akashteer", "duration": "fit", "look": look,
                      "camera": {"from": cam(point(-0.62, 2.0, 1.6), point(-2.85, 1.43, 2.13), 29, 0.12),
                                 "to": cam(point(-1.31, 1.94, 1.5), point(-2.95, 1.51, 2.12), 27, 0.08),
                                 "ease": "in_out"}},
        "night_two": {"name": "night_two", "duration": "fit", "look": look, "whip_in": "in",
                      "camera": {"from": cam(point(0.59, 2.84, 1.65), point(0.19, 2.8, -5.44), 27),
                                 "to": cam(point(-0.52, 3.17, 2.67), point(-0.18, 2.73, -5.44), 25, 0.11),
                                 "ease": "in_out"}},
    }
    gags = [{"id": "operations", "script": "gags/ops_room.gd", "t": shot_in, "shown": shown, "at": P(*OPS),
             "params": {"incoming": W("l3b", "firing"), "catch": W("l3c", "catching"),
                        "stations": W("l4b", "fifteen"), "night_two": W("l10a"),
                        "regions": W("l10b", "thirty-six"), "drones": W("l10b", "hundred")}}]
    actors = []
    for i, (x, z) in enumerate([(-2.58, 0.04), (2.68, 0.07), (-2.95, 2.2), (2.8, 2.25), (-3.09, 4.41), (3.22, 4.4)]):
        char = "toon_ss_airman_" + "abcd"[i % 4]
        actors.append({"id": f"ops_crew_{i}", "character": char,
                       "at": P(*point(x, 0.0, z)), "facing": P(*point(x - 0.12, 0.0, z - 1.2)),
                       "action": "interact" if i % 2 == 0 else "idle_formal", "phase": i * 0.21, "shown": shown})
    sfx = [{"sound": "click", "at": W("l3b", "firing"), "gain": -13},
           {"sound": "ding", "at": W("l3c", "catching"), "gain": -9},
           {"sound": "ding", "at": W("l4b", "fifteen"), "gain": -13}]
    return shots, gags, actors, sfx


def lpu():
    def point(x, y, z):
        return at(HOSTEL, x, y, z)

    # The third flash holds the contact briefly. The world's clock is only
    # 0.028 s past contact when the three ink frames give way to colour.
    words = [W("l9a", "Flash", occurrence=i) for i in (1, 2, 3)]
    bursts = [W("l9a", "Flash", offset, i) for i, offset in enumerate((0.035, 0.035, 0.024), 1)]
    shot_in = {"shot": "lpu_watch"}
    shot_out = {"shot": "night_two"}
    shots = {
        "lpu_watch": {"name": "lpu_watch", "duration": "fit", "look": HOSTEL_LOOK,
                      "camera": {"from": cam(point(10.6, 13.0, 20.7), point(-1, 7.3, -3.7), 28),
                                 "to": cam(point(4.5, 9.5, 10.6), point(-0.8, 10.7, -3.7), 29, 0.07),
                                 "ease": "in_out"}},
        "lpu_flash": {"name": "lpu_flash", "duration": "fit", "look": HOSTEL_LOOK,
                      "camera": {"from": cam(point(4.5, 9.5, 10.6), point(-0.8, 10.7, -3.7), 29, 0.07),
                                 "to": cam(point(2.0, 7.2, 4.7), point(-0.4, 7.35, -3.7), 31, 0.18),
                                 "start": W("l9b"), "end": W("l9c", "cheering", 0.58), "ease": "in_out"},
                      "impacts": [
                          {"t": words[0], "frames": 2, "center": [0.33, 0.32], "invert": False, "threshold": 0.24},
                          {"t": words[1], "frames": 2, "center": [0.58, 0.30], "invert": False, "threshold": 0.24},
                          {"t": words[2], "frames": 3, "center": [0.76, 0.27], "invert": True, "threshold": 0.28},
                      ],
                      "slowmo": {"from": words[2], "to": W("l9a", "Flash", 0.12, 3), "rate": 0.22},
                      "shake": [{"t": t, "amount": strength} for t, strength in zip(bursts, (0.34, 0.49, 0.79))]},
    }
    gags = [{"id": "hostel", "script": "gags/hostel.gd", "t": shot_in, "until": shot_out,
             "at": P(*HOSTEL), "params": {"arrival": W("l8", "race", -0.8), "hits": bursts}}]
    for i, (t, x, y, size) in enumerate(zip(bursts, (-3.2, -0.6, 2.0), (15.2, 15.85, 15.2), (0.84, 1.0, 1.38))):
        gags.append({"id": f"hostel_burst_{i}", "script": "library:impact_burst", "t": shot_in,
                     "until": shot_out, "at": P(*point(x, y, -11)),
                     "params": {"hit": t, "size": size, "light": 2.4}})
    actors = []
    cast = ("toon_nerd", "toon_founder", "toon_market_man", "toon_club_a")
    for floor_index in (1, 2, 3):
        for j, x in enumerate((-2.4, -1.3, -0.12, 1.03, 2.13)):
            ad = (j + floor_index) % 4
            y, z = floor_index * 3.1, -2.62
            actors.append({"id": f"student_{floor_index}_{j}", "character": cast[ad],
                           "at": P(*point(x - 0.5, y, z)), "keep_y": True,
                           "facing": P(*point(x - 0.38, y, z + 5.0)), "action": "idle", "phase": 0.37 * j,
                           "shown": [[shot_in, shot_out]],
                           "cues": [{"t": W("l8", "race", 0.1 * ad), "expression": "shocked",
                                     **({"action": "look_up_shock"} if ad == 1 else {})},
                                    {"t": W("l9c", "cheering", 0.1 + 0.05 * j), "expression": "happy",
                                     "action": "jump" if ad in (1, 3) else "call_out"}]})
    sfx = [{"sound": "whoosh", "at": W("l8", "race", -0.18), "gain": -10}]
    for i, gain in enumerate((-8, -6, -3), 1):
        sfx.extend([{"sound": "glass_bang", "at": W("l9a", "Flash", 0.05, i), "gain": gain - 3, "salt": i},
                    {"sound": "thud", "at": W("l9a", "Flash", 0.069, i), "gain": gain, "salt": i}])
    sfx.append({"sound": "cheer", "at": W("l9c", "cheering", 0.04), "gain": -10})
    return shots, gags, actors, sfx


def exteriors():
    night = {**HOSTEL_LOOK, "time": "20:50",
             "ambient": {"color": "#93a9ef", "energy": 0.60, "sky": 0.28}}
    amber = {"base": "toon_bright", "time": "17:00",
             "sun": {"elevation": 8, "azimuth": 172, "color": "#ffa767", "energy": 1.38, "visible": True},
             "ambient": {"color": "#eec5ad", "energy": 0.74, "sky": 0.28},
             "fog": {"begin": 13, "end": 110, "curve": 1.4, "color": "#d5a48c", "volumetric": 0.008},
             "grade": {"saturation": 1.14, "contrast": 1.07, "vignette": 0.13}}
    shots, gags, actors, sfx = {}, [], [], []

    def path(start, end, a, b, size=1.0, arc=1.0):
        return {"start": start, "end": end, "a": a, "b": b, "size": size, "arc": arc}

    def field(name, stop, place, origin, start_camera, end_camera, paths=(), hit=None,
              hit_at=(0.0, 12.0, -18.0), impact_center=(0.5, 0.30), size=1.5, **options):
        def frame(pos, subject, lens, dof=0.0):
            return cam(at(origin, *pos), at(origin, *subject), lens, dof)

        start = {"shot": name}
        end = {"shot": stop}
        params = {"place": place, "paths": list(paths)}
        if place == "ceasefire":
            params["settle"] = W("l15", "ceasefire")
        gags.append({"id": f"set_{name}", "script": "gags/field.gd", "t": start, "until": end,
                     "at": P(*origin), "params": params})
        shots[name] = {"name": name, "duration": "fit", "look": night,
                       "camera": {"from": frame(*start_camera), "to": frame(*end_camera), "ease": "in_out"}, **options}
        if hit:
            bursts = {"line": hit["line"], "word": hit["word"], "offset": 0.026}
            shots[name]["impacts"] = [{"t": hit, "frames": 3, "center": list(impact_center), "threshold": 0.29}]
            shots[name]["slowmo"] = {"from": hit, "to": {**hit, "offset": 0.11}, "rate": 0.24}
            shots[name]["shake"] = [{"t": bursts, "amount": 0.76}]
            gags.append({"id": f"burst_{name}", "script": "library:impact_burst", "t": start, "until": end,
                         "at": P(*at(origin, *hit_at)), "params": {"hit": bursts, "size": size}})
            sfx.extend([{"sound": "glass_bang", "at": {**hit, "offset": 0.053}, "gain": -9},
                        {"sound": "thud", "at": {**hit, "offset": 0.07}, "gain": -4},
                        {"sound": "rip", "at": {**hit, "offset": 0.22}, "gain": -17}])

    def jawans(name, stop, origin, marks):
        for i, (x, y, z) in enumerate(marks):
            actors.append({"id": f"{name}_jawan_{i}", "character": "toon_jawan_" + "abcd"[i % 4],
                           "at": P(*at(origin, x, y, z)), "facing": P(*at(origin, x + 0.8, y, z + 2.1)),
                           "action": "idle_formal" if i % 2 else "idle", "phase": 0.3 * i,
                           "shown": [[{"shot": name}, {"shot": stop}]]})

    temple_start = {"shot": "golden_temple"}
    temple_end = {"shot": "amritsar_fire"}
    gags.append({"id": "sarovar", "script": "gags/sarovar.gd", "t": temple_start, "until": temple_end, "at": P(*TEMPLE)})
    shots["golden_temple"] = {
        "name": "golden_temple", "duration": "fit", "look": night, "dissolve_in": 0.26,
        "camera": {"from": cam(at(TEMPLE, 21, 24, 49), at(TEMPLE, 0, 5.8, 6), 28),
                   "to": cam(at(TEMPLE, 9, 4.4, 33), at(TEMPLE, 0, 6.3, 0), 25, 0.12), "ease": "in_out"}}
    for i in range(16):
        x = (-1.0 if i % 2 else 1.0) * (1.25 + (i % 3) * 0.21)
        z = 17.0 + i * 2.1
        start, end = (z, z + 21) if i % 2 else (z, z - 13)
        actors.append({"id": f"sangat_{i}", "character": ("toon_ss_trucker_a", "toon_ss_trucker_b", "toon_monk")[i % 3],
                       "at": P(*at(TEMPLE, x, 0.49, start)), "keep_y": True,
                       "route": {"via": [P(*at(TEMPLE, x, 0.49, end))], "gait": "walk", "start": temple_start},
                       "action": "walk", "phase": i * 0.31, "shown": [[temple_start, temple_end]]})

    amritsar, swarm, jammu = (720.0, 0.0, 0.0), (900.0, 0.0, 0.0), (1080.0, 0.0, 0.0)
    desert, sirsa, sunset = (1260.0, 0.0, 0.0), (1440.0, 0.0, 0.0), (1620.0, 0.0, 0.0)
    field("night_one", "night_one_map", "swarm", swarm,
          ((-1.1, 1.6, 6.5), (0.0, 9.0, -17.0), 25),
          ((-0.4, 2.2, 5.7), (-0.8, 12.5, -18.0), 27),
          [path(W("l4a", "Night"), W("l4a", "one", 0.29), (4.2, 11.0, -36), (-3.8, 15.0, -11), 1.1, 0.9)])
    field("radar", "akashteer", "radar", (1980.0, 0.0, 0.0),
          ((1.5, 2.65, 8.3), (0.1, 2.4, -4.5), 28, 0.1),
          ((-3.2, 1.8, 3.1), (0.05, 2.65, -4.95), 29, 0.06))
    sfx.append({"sound": "ding", "at": W("l5a", "radars"), "gain": -13})
    first = W("l7a", "Akash")
    tracer = W("l7b", "guns")
    field("amritsar_fire", "lpu_watch", "amritsar", amritsar,
          ((-5.3, 2.1, 10.8), (-2.0, 3.4, -3.3), 24, 0.08),
          ((1.8, 1.8, 10.2), (-0.50, 7.3, -9.6), 27, 0.1),
          [path(first, W("l7a", "Akash", 1.30), (-3.5, 2.9, -4), (-8.1, 19.0, -26), 1.12, 2.6),
           *(path(W("l7b", "guns", j * 0.19), W("l7b", "guns", 0.36 + j * 0.19),
                  (3.2, 2.25, -6.2), (j * 0.2 - 2.0, 12.0 + j * 0.35, -24.0), 0.31, 0.65) for j in range(6))],
          hit=W("l7c", "down"), hit_at=(-0.65, 12.6, -21.0), size=1.86)
    jawans("amritsar_fire", "lpu_watch", amritsar, [(0.7, 0, -1.5), (2.45, 0, -4.4), (-4.43, 0, 0.8)])
    sfx.extend([{"sound": "whoosh", "at": first, "gain": -6},
                {"sound": "thud", "at": tracer, "repeat": 6, "every": 0.19, "gain": -10}])
    swarm_look = {**night, "time": "19:35",
                  "ambient": {"color": "#adc2ff", "energy": 1.28, "sky": 0.43},
                  "grade": {"contrast": 1.03, "saturation": 1.2, "vignette": 0.10},
                  "exposure": 1.24}
    field("night_two_sky", "guns_jam", "swarm", swarm,
          ((-0.65, 4.4, 9.8), (0.0, 8.5, -14), 29),
          ((-1.5, 6.3, 8.2), (0.15, 9.1, -9), 31), look=swarm_look, whip_in="in")
    sfx.append({"sound": "whoosh", "at": W("l10d", "Turkish", -0.18), "gain": -10})
    field("guns_jam", "night_three", "jammu", jammu,
          ((2.2, 1.4, 6.6), (0.2, 1.7, -1.1), 29, 0.14),
          ((-2.9, 2.25, 7.6), (0.8, 6.0, -5.6), 26, 0.09),
          [path(W("l11a", "five", j * 0.20), W("l11a", "five", 0.31 + j * 0.20),
                (-0.2, 2.0, -2.2), (-3.6 + j * 0.24, 12.0 + 0.29 * j, -17.0), 0.29, 0.8)
           for j in range(8)] +
          [path(W("l11b", "jammed", -0.28), W("l11b", "fall", 0.35),
                (3.3, 11.0, -13.0), (0.8, 2.0, -6.1), 0.38, 1.2)])
    jawans("guns_jam", "night_three", jammu, [(1.7, 0, 0.6), (-2.4, 0, -2.2)])
    sfx.extend([{"sound": "thud", "at": W("l11a", "five"), "repeat": 8, "every": 0.2, "gain": -9},
                {"sound": "rip", "at": W("l11b", "jammed"), "gain": -11}])
    field("night_three", "sirsa", "desert", desert,
          ((-7.3, 3.6, 17.1), (0.8, 3.4, -8.7), 30),
          ((-4.5, 3.3, 14.5), (-0.9, 13.0, -13.6), 27),
          [path(W("l12b", "missile", -0.22), W("l12b", "Delhi", 0.48), (1.5, 0.6, -9.2), (-1.7, 21.8, -22), 1.8, 2.6)])
    sfx.append({"sound": "whoosh", "at": W("l12b", "missile", -0.11), "gain": -3})
    field("sirsa", "claim_tv", "sirsa", sirsa,
          ((-8.2, 2.5, 13.6), (-0.7, 3.2, -4.1), 25, 0.09),
          ((1.3, 3.2, 13.2), (0.5, 10.3, -17.0), 27, 0.08),
          [path(W("l13b", "MRSAM"), W("l13b", "MRSAM", 1.37), (-4.2, 2.8, -2.0), (-3.7, 25.0, -25), 1.32, 3.2),
           path(W("l13c", "missile", -0.12), W("l13c", "down", 0.026), (9.5, 23.0, -40), (0.8, 16.0, -24.0), 1.02, 1.16)],
          hit=W("l13c", "down"), hit_at=(0.8, 16.0, -24.0), size=2.8)
    jawans("sirsa", "claim_tv", sirsa, [(-4.6, 0, 1.3), (1.8, 0, -0.6)])
    sfx.append({"sound": "whoosh", "at": W("l13b", "MRSAM"), "gain": -7})
    field("ceasefire", "briefing", "ceasefire", sunset,
          ((-2.1, 1.3, 7.0), (0, 2.7, -4), 31, 0.14),
          ((-2.9, 2.1, 11.2), (0, 2.6, -4), 29, 0.09),
          look=amber, dissolve_in=0.35)
    jawans("ceasefire", "briefing", sunset, [(2.0, 0, -1.7), (-2.3, 0, -3.4), (4.3, 0, -5.2)])
    return shots, gags, actors, sfx


def ending():
    centre = (1800.0, 0.0, 0.0)
    briefing = {"shot": "briefing"}
    ending_shot = {"shot": "adampur_end"}
    shots = {
        "claim_tv": {"name": "claim_tv", "duration": "fit", "look": DHABA_LOOK, "whip_in": "in",
                     "camera": {"from": cam(at(DHABA, 0.62, 2.45, 1.41), at(DHABA, 0.60, 2.55, -2.46), 29, 0.14),
                                "to": cam(at(DHABA, 0.60, 2.43, 0.55), at(DHABA, 0.60, 2.55, -2.46), 30, 0.1),
                                "ease": "in_out"}},
        "briefing": {"name": "briefing", "duration": "fit", "look": ADAMPUR_LOOK,
                     "camera": {"from": cam(at(centre, 0.8, 2.9, 10.0), at(centre, 0.0, 2.85, -3.4), 25),
                                "to": cam(at(centre, 0.32, 2.89, 2.34), at(centre, 0.0, 1.27, -0.64), 30, 0.16),
                                "ease": "in_out", "start": W("l16a", "Force"), "end": W("l16b", "Chinese", 0.25)}},
    }
    gags = [{"id": "press", "script": "gags/briefing.gd", "t": briefing, "until": ending_shot,
             "at": P(*centre), "params": {"flash": W("l16a", "Force")}}]
    actors = []
    for i, char in enumerate(("toon_official", "toon_jawan_a", "toon_ss_iaf_officer", "toon_official")):
        x = (i - 1.5) * 1.85
        actors.append({"id": f"briefing_officer_{i}", "character": char,
                       "at": P(*at(centre, x, 0.58, -4.03)), "keep_y": True,
                       "facing": P(*at(centre, x, 0.35, 0.8)), "action": "idle_formal",
                       "shown": [[briefing, ending_shot]]})
    for i in range(8):
        x = (-1 if i % 2 else 1) * (1.9 + (i % 3) * 0.65)
        z = 1.4 + i * 0.69
        actors.append({"id": f"press_guest_{i}", "character": ("toon_analyst", "toon_market_man", "toon_cynthia")[i % 3],
                       "at": P(*at(centre, x, 0.0, z)), "facing": P(*at(centre, 0, 0.0, -3.4)),
                       "action": "idle", "phase": i * 0.32, "shown": [[briefing, ending_shot]]})
    sfx = [{"sound": "click", "at": W("l16a", "Force"), "repeat": 4, "every": 0.19, "gain": -11},
           {"sound": "ding", "at": W("l16b", "drones"), "gain": -15},
           {"sound": "thud", "at": W("l17b", "front"), "gain": -9}]
    return shots, gags, actors, sfx


def build() -> dict:
    hook_shots, gags, actors = hook()
    directed_shots, sfx = {}, []
    for sequence in (operations, lpu, exteriors, ending):
        seq_shots, seq_gags, seq_cast, seq_sfx = sequence()
        directed_shots.update(seq_shots)
        gags.extend(seq_gags)
        actors.extend(seq_cast)
        sfx.extend(seq_sfx)
    revisions.apply(directed_shots, gags, actors, sfx, P=P, W=W, at=at, hostel=HOSTEL, night=HOSTEL_LOOK)
    directed_shots["adampur_end"] = {**hook_shots[1], "name": "adampur_end", "flash_in": 0.13}
    for actor in actors:
        if actor["shown"] == [[{"shot": "adampur_hook"}, {"shot": "ops_room"}]]:
            actor["shown"].append([{"shot": "adampur_end"}, {"line": "l17b", "edge": "end", "offset": 0.5}])
            if actor["id"] == "modi":
                actor["cues"].append({"t": W("l17b", "front", -0.1), "expression": "smug"})
        elif actor["id"] in ("trucker", "trucker_2", "owner"):
            actor["shown"].append([{"shot": "claim_tv"}, {"shot": "ceasefire"}])
    shots, seen = list(hook_shots), {s["name"] for s in hook_shots}
    for _, _, _, shot in SCRIPT:
        if shot not in seen:
            seen.add(shot)
            shots.append(directed_shots[shot])
    return {
        "schema_version": "0.1",
        "id": "sindoor_shield",
        "title": "India's sky has layers (Operation Sindoor air defence)",
        "set": "specs/sets/sindoor_shield.json",
        "look": {"base": "toon_bright", "time": "13:00"},
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": NARRATION,
        "lines": [{"id": i, "text": t, "style": s, "shot": sh} for i, t, s, sh in SCRIPT],
        "captions": {"style": "toon", "max_words": 2, "position": 0.78},
        "music": MUSIC,
        "sfx": sfx,
        "ambience": [
            {"sound": "room_tone", "gain": -23, "duck": 0.4},
            {"sound": "drone", "gain": -26, "duck": 0.35,
             "curve": [[0, 0], [W("l4a"), 0.63], [W("l6b"), 0.14], [W("l8"), 0.53],
                       [W("l12a"), 0.66], [W("l15", "ceasefire"), 0.0]]},
        ],
        "actors": actors,
        "gags": gags,
        "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
