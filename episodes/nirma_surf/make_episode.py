"""Generates episodes/nirma_surf/episode.json (run after editing; never hand-edit the JSON).

    python episodes/nirma_surf/make_episode.py

Stage 0 (2026-12-02): narration + lines + one placeholder shot per beat, enough for `tf voice` to record and time the
approved script v1 (script.md; the user approved it and kept the three flagged lines 6, 14 and 17).
Shots get their places, gags and cameras as they are built, one at a time.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent

# (line id, text, inline style tag, shot). Tags: only tense / excited / whispers / sighs / mischievously
# ("serious" and "proud" were read aloud by the TTS). One beat = one shot name (beats.md); a beat's sentences are
# split into phrases so each can carry its own delivery and so captions and cues can point at them.
SCRIPT = [
    ("l1", "Imagine you're the man behind Nirma.", "", "scale"),
    ("l2a", "Surf costs about thirteen rupees a kilo.", "", "scale"),
    ("l2b", "Yours costs three.", "mischievously", "scale"),
    ("l3", "It's 1969. You're Karsanbhai Patel, a government lab technician in Gujarat.", "", "lab"),
    ("l4", "After office, you mix a yellow powder in your backyard.", "", "backyard"),
    ("l5", "Then you load the packets on a bicycle, and knock on doors.", "", "lane"),
    ("l6", "And if it doesn't clean? Your money back.", "", "guarantee"),
    ("l7", "Three years later, you quit your job.", "", "quit"),
    ("l8a", "Your price is about a quarter of Surf's.", "", "giant"),
    ("l8b", "Surf belongs to a giant: Hindustan Lever.", "tense", "giant"),
    ("l9", "Then, in the early 1980s, a little girl in a white frock twirls on TV, and a jingle plays.", "excited", "tv_ad"),
    ("l10", "The whole country hums it.", "", "hum"),
    ("l11a", "But shops start paying late.", "tense", "stock"),
    ("l11b", "So you pull ninety percent of your stock, while the ads keep running.", "", "stock"),
    ("l12", "Demand builds. When the stock returns, it outsells Surf.", "excited", "queue"),
    ("l13", "Through most of the 1980s, you stay ahead of Hindustan Lever.", "", "chart"),
    ("l14a", "The giant fights back.", "tense", "sting"),
    ("l14b", "Its plan has a name: Operation STING.", "", "sting"),
    ("l14c", "Strategy To Inhibit Nirma's Growth.", "", "sting"),
    ("l14d", "In 1988, it launches its own cheap powder, Wheel.", "", "sting"),
    ("l15a", "So you move on.", "", "empire"),
    ("l15b", "Soda ash from America in 2007.", "", "empire"),
    ("l15c", "Then in 2016, Lafarge's cement business in India, for 1.4 billion dollars.", "excited", "empire"),
    ("l16", "The man who sold detergent from a bicycle is now a billionaire.", "", "tower"),
    ("l17a", "And Nirma?", "tense", "name"),
    ("l17b", "It's your daughter's name. Nirupama. She died in an accident.", "whispers", "name"),
    ("l17c", "Now the whole country says it.", "", "name"),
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
KIRANA = (0.0, 0.0, 0.0)
LAB = (200.0, 0.0, 0.0)
BACKYARD = (400.0, 0.0, 0.0)
LANE = (600.0, 0.0, 0.0)
GIANT = (800.0, 0.0, 0.0)
TVROOM = (1000.0, 0.0, 0.0)
STREET = (1200.0, 0.0, 0.0)
GODOWN = (1400.0, 0.0, 0.0)
OFFICE = (1600.0, 0.0, 0.0)
BOARDROOM = (1800.0, 0.0, 0.0)
MAPROOM = (2000.0, 0.0, 0.0)
PLANT = (2200.0, 0.0, 0.0)
TOWER = (2400.0, 0.0, 0.0)
END_OF_EPISODE = {"line": "l17c", "edge": "end", "offset": 2.0}

# Gujarati kirana shop, a late-afternoon shaft through the window: warm, bright, colourful (toon_bright), dust in the
# light (volumetric fog), a plank ceiling so the sun only comes in by the window spot.
KIRANA_LOOK = {
    "base": "toon_bright", "time": "16:20",
    "sun": {"energy": 0.0, "visible": False},
    "ambient": {"color": "#ffe5bd", "energy": 1.05, "sky": 0.1},
    "fog": {"begin": 6, "end": 42, "curve": 1.2, "volumetric": 0.02, "color": "#f6dba6", "anisotropy": 0.6, "length": 24},
    "glow": {"enabled": True, "intensity": 0.5, "bloom": 0.04, "threshold": 1.1},
    "grade": {"contrast": 1.08, "saturation": 1.22, "vignette": 0.16, "grain": 0.0},
    "exposure": 1.12,
}

# The government lab, late morning: bright, cool mint and white, window light with dust, fluorescent tubes.
LAB_LOOK = {
    "base": "toon_bright", "time": "11:00",
    "sun": {"energy": 0.0, "visible": False},
    "ambient": {"color": "#eaf4ff", "energy": 1.0, "sky": 0.1},
    "fog": {"begin": 6, "end": 40, "curve": 1.2, "volumetric": 0.014, "color": "#e4f0ea", "anisotropy": 0.5, "length": 24},
    "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.04, "threshold": 1.1},
    "grade": {"contrast": 1.07, "saturation": 1.2, "vignette": 0.14, "grain": 0.0},
    "exposure": 1.1,
}

# Patel's backyard at dusk: a low orange sun behind the tub, a deep blue sky above, golden dust in the light.
BACKYARD_LOOK = {
    "base": "toon_bright", "time": "18:10",
    "sun": {"elevation": 7, "azimuth": 210, "color": "#ffb868", "energy": 1.0, "visible": True, "shadows": False},
    "sky": {"top": "#1d4fb8", "horizon": "#ffa24a", "clouds": 0.35},
    "ambient": {"color": "#ffd8a8", "energy": 0.85, "sky": 0.25},
    "fog": {"begin": 10, "end": 90, "curve": 1.2, "volumetric": 0.01, "color": "#f6c88c", "anisotropy": 0.7, "length": 30},
    "glow": {"enabled": True, "intensity": 0.55, "bloom": 0.05, "threshold": 1.05},
    "grade": {"contrast": 1.1, "saturation": 1.3, "vignette": 0.2, "grain": 0.0},
    "exposure": 1.05,
}
# The lane on a bright afternoon: high warm sun, colourful old houses.
LANE_LOOK = {
    "base": "toon_bright", "time": "15:30",
    "sun": {"elevation": 42, "azimuth": 160, "color": "#fff0d2", "energy": 1.5, "visible": False, "shadows": True},
    "ambient": {"color": "#ffe9c8", "energy": 0.8, "sky": 0.3},
    "fog": {"begin": 14, "end": 120, "curve": 1.2, "volumetric": 0.004, "color": "#f6e0b8", "anisotropy": 0.6, "length": 30},
    "glow": {"enabled": True, "intensity": 0.4, "bloom": 0.03, "threshold": 1.15},
    "grade": {"contrast": 1.08, "saturation": 1.28, "vignette": 0.16, "grain": 0.0},
    "exposure": 1.05,
}

GIANT_LOOK = {
    "base": "toon_bright", "time": "13:00",
    "sun": {"elevation": 58, "azimuth": 200, "color": "#fff3dc", "energy": 1.6, "visible": False, "shadows": True},
    "ambient": {"color": "#e8f2ff", "energy": 0.85, "sky": 0.35},
    "fog": {"begin": 22, "end": 160, "curve": 1.2, "volumetric": 0.002, "color": "#dbe8f6", "anisotropy": 0.6, "length": 40},
    "glow": {"enabled": True, "intensity": 0.4, "bloom": 0.03, "threshold": 1.15},
    "grade": {"contrast": 1.08, "saturation": 1.25, "vignette": 0.15, "grain": 0.0},
    "exposure": 1.05,
}
# The 1980s living room in the evening: warm lamp light, the cool flicker of the set.
TV_LOOK = {
    "base": "toon_bright", "time": "20:10",
    "sun": {"energy": 0.0, "visible": False},
    "ambient": {"color": "#ffe3bd", "energy": 0.95, "sky": 0.1},
    "fog": {"begin": 6, "end": 40, "curve": 1.2, "volumetric": 0.012, "color": "#f2dcb4", "anisotropy": 0.5, "length": 24},
    "glow": {"enabled": True, "intensity": 0.5, "bloom": 0.04, "threshold": 1.1},
    "grade": {"contrast": 1.08, "saturation": 1.22, "vignette": 0.18, "grain": 0.0},
    "exposure": 1.1,
}
GODOWN_LOOK = {
    "base": "toon_bright", "time": "14:00",
    "sun": {"energy": 0.0, "visible": False},
    "ambient": {"color": "#f4f2ea", "energy": 1.0, "sky": 0.1},
    "fog": {"begin": 8, "end": 50, "curve": 1.2, "volumetric": 0.01, "color": "#ece8dc", "anisotropy": 0.5, "length": 24},
    "glow": {"enabled": True, "intensity": 0.4, "bloom": 0.03, "threshold": 1.15},
    "grade": {"contrast": 1.08, "saturation": 1.2, "vignette": 0.16, "grain": 0.0},
    "exposure": 1.08,
}


BOARD_LOOK = {**GODOWN_LOOK, "ambient": {"color": "#f0e4cc", "energy": 0.62, "sky": 0.1}, "exposure": 0.98,
              "fog": {"begin": 8, "end": 50, "curve": 1.2, "volumetric": 0.006, "color": "#e6d8bc", "anisotropy": 0.5, "length": 24}}
PLAZA_LOOK = {**GIANT_LOOK, "ambient": {"color": "#e8f0ff", "energy": 0.55, "sky": 0.3}, "exposure": 0.9,
              "fog": {"begin": 40, "end": 200, "curve": 1.2, "volumetric": 0.0, "color": "#dbe8f6", "anisotropy": 0.6, "length": 40}}


def counter():
    """Shot 1 (lines 1-2): the balance at a kirana counter, Surf against Nirma."""
    shots = {"scale": {"name": "scale", "duration": "fit", "look": KIRANA_LOOK,
                       "camera": {"at": "counter.camera", "look_at": "counter.focus", "lens_mm": 26,
                                  "dof": {"strength": 0.12}}}}
    gags = [{"id": "counter", "script": "gags/counter.gd", "t": {"shot": "scale"}, "until": {"shot": "lab"},
             "at": P(*KIRANA),
             "params": {"surf": W("l2a", "Surf"), "thirteen": W("l2a", "thirteen"), "yours": W("l2b", "Yours"),
                        "three": W("l2b", "three"), "move_end": W("l2b", "three", 0.8),
                        "shopkeeper": "shopkeeper", "patel": "patel"}}]
    shown = [[{"shot": "scale"}, {"shot": "lab"}]]
    actors = [
        {"id": "shopkeeper", "character": "toon_shopkeeper", "at": P(-0.56, 0.29, -0.62), "keep_y": True, "facing": P(0.2, 0.29, 3.0),
         "action": "idle", "shown": shown,
         "cues": [{"t": 0.0, "expression": "neutral"}, {"t": W("l2a", "Surf"), "expression": "smug"}]},
        {"id": "patel", "character": "toon_nirma_patel", "at": P(0.56, 0.29, -0.62), "keep_y": True, "facing": P(-0.2, 0.29, 3.0),
         "action": "idle", "shown": shown,
         "cues": [{"t": 0.0, "expression": "neutral"}, {"t": W("l2b", "Yours"), "expression": "determined"},
                  {"t": W("l2b", "three"), "expression": "laugh"}]},
    ]
    sfx = [{"sound": "thud", "at": W("l2a", "Surf"), "gain": -10},
           {"sound": "click", "at": W("l2a", "thirteen"), "repeat": 13, "every": 0.04, "gain": -15},
           {"sound": "ding", "at": W("l2a", "thirteen", 0.5), "gain": -14},
           {"sound": "thud", "at": W("l2b", "Yours"), "gain": -10},
           {"sound": "click", "at": W("l2b", "three"), "repeat": 3, "every": 0.07, "gain": -15},
           {"sound": "ding", "at": W("l2b", "three", 0.2), "gain": -12}]
    return shots, gags, actors, sfx


def lab():
    """Shot 2 (line 3): the government lab, 1969; Patel in his lab coat lifts a flask to the window light."""
    L = lambda x, y, z: (LAB[0] + x, LAB[1] + y, LAB[2] + z)
    here = {"shot": "lab"}
    shots = {"lab": {"name": "lab", "duration": "fit", "look": LAB_LOOK, "whip_in": "left",
                     "camera": {"at": "lab_set.camera", "look_at": "lab_set.focus", "lens_mm": 28,
                                "dof": {"strength": 0.12}}}}
    gags = [
        {"id": "lab_set", "script": "gags/lab.gd", "t": here, "until": {"shot": "backyard"}, "at": P(*LAB),
         "params": {"name": W("l3", "Patel"), "lift": W("l3", "government"), "swirl": W("l3", "technician"),
                    "end": W("l3", "Gujarat", 0.3), "patel": "patel_lab"}},
        {"id": "lab_calendar", "script": "library:display", "t": here, "until": {"shot": "backyard"},
         "at": P(*L(-0.3, 1.78, -1.72)), "face": P(*L(-0.3, 1.78, 0.0)),
         "params": {"kind": "calendar", "size": 0.72, "header": "DEC", "header_color": "#7a2a22",
                    "pages": ["1968", "1969"], "flips": {"from": here, "land": W("l3", "1969")}}},
    ]
    actors = [
        {"id": "patel_lab", "character": "toon_nirma_patel_lab", "at": P(*L(0.0, 0.0, -0.55)),
         "facing": P(*L(0.0, 0.0, 3.0)), "action": "idle", "shown": [[here, {"shot": "backyard"}]],
         "cues": [{"t": here, "expression": "sleepy"}, {"t": W("l3", "Patel"), "expression": "neutral"},
                  {"t": W("l3", "technician"), "expression": "thinking"}]},
    ]
    sfx = [{"sound": "tick", "at": W("l3"), "repeat": 4, "every": 0.2, "gain": -16},
           {"sound": "ding", "at": W("l3", "technician"), "gain": -17}]
    return shots, gags, actors, sfx


def backyard():
    """Shot 3 (line 4): after office he mixes yellow powder in his backyard, the dusk sun behind the tub."""
    B = lambda x, y, z: (BACKYARD[0] + x, BACKYARD[1] + y, BACKYARD[2] + z)
    here = {"shot": "backyard"}
    shots = {"backyard": {"name": "backyard", "duration": "fit", "look": BACKYARD_LOOK, "dissolve_in": 0.3,
                          "camera": {"at": "backyard_set.camera", "look_at": "backyard_set.focus", "lens_mm": 28,
                                     "dof": {"strength": 0.12}}}}
    gags = [{"id": "backyard_set", "script": "gags/backyard.gd", "t": here, "until": {"shot": "lane"}, "at": P(*BACKYARD),
             "params": {"word": W("l4", "yellow"), "patel": "patel_yard"}}]
    actors = [{"id": "patel_yard", "character": "toon_nirma_patel", "at": P(*B(-0.55, 0.0, 0.1)),
               "facing": P(*B(1.0, 0.0, 0.1)), "action": "idle", "shown": [[here, {"shot": "lane"}]],
               "cues": [{"t": here, "expression": "determined"}]}]
    sfx = [{"sound": "pop", "at": W("l4", "yellow"), "gain": -17},
           {"sound": "tick", "at": W("l4", "mix"), "repeat": 3, "every": 0.22, "gain": -18}]
    return shots, gags, actors, sfx


def lane():
    """Shots 4 and 5 (lines 5-6): loading the bicycle, wheeling it to a door, the door opens; the doorstep."""
    L = lambda x, y, z: (LANE[0] + x, LANE[1] + y, LANE[2] + z)
    lane_shot, guarantee = {"shot": "lane"}, {"shot": "guarantee"}
    cam = {"at": "lane_set.camera", "look_at": "lane_set.focus", "dof": {"strength": 0.1}}
    shots = {"lane": {"name": "lane", "duration": "fit", "look": LANE_LOOK, "whip_in": "left",
                      "camera": {**cam, "lens_mm": 28}},
             "guarantee": {"name": "guarantee", "duration": "fit", "look": LANE_LOOK,
                           "camera": {**cam, "lens_mm": 32}}}
    gags = [{"id": "lane_set", "script": "gags/lane.gd", "t": lane_shot, "until": {"shot": "quit"}, "at": P(*LANE),
             "params": {"load": W("l5", "load"), "packets": W("l5", "packets"), "push": W("l5", "bicycle"),
                        "knock": W("l5", "knock"), "doors": W("l5", "doors"), "cut": guarantee,
                        "money": W("l6", "money"), "end": W("l6", "back", 0.3),
                        "patel": "patel_lane", "woman": "woman"}}]
    actors = [
        {"id": "patel_lane", "character": "toon_nirma_patel", "at": P(*L(0.45, 0.0, 0.0)), "facing": P(*L(6.0, 0.0, 0.0)),
         "action": "idle", "shown": [[lane_shot, {"shot": "quit"}]],
         "route": {"via": [P(*L(1.0, 0.0, 0.0)), P(*L(0.95, 0.0, -0.85))], "gait": "walk",
                   "start": W("l5", "bicycle"), "arrive": guarantee, "then_facing": P(*L(1.6, 0.0, -1.3))},
         "cues": [{"t": lane_shot, "expression": "neutral"}, {"t": W("l5", "knock"), "expression": "happy"}]},
        {"id": "woman", "character": "toon_market_woman", "at": P(*L(1.6, 0.0, -1.3)), "facing": P(*L(1.6, 0.0, 3.0)),
         "action": "idle", "shown": [[W("l5", "doors"), {"shot": "quit"}]],
         "cues": [{"t": W("l5", "doors"), "expression": "nervous"}, {"t": W("l6", "money", 0.5), "expression": "happy"}]},
    ]
    sfx = [{"sound": "click", "at": W("l5", "load"), "gain": -14},
           {"sound": "ding", "at": W("l5", "bicycle"), "gain": -14},
           {"sound": "thud", "at": W("l5", "knock"), "repeat": 3, "every": 0.14, "gain": -11},
           {"sound": "creak", "at": W("l5", "doors"), "gain": -15},
           {"sound": "cash", "at": W("l6", "money"), "gain": -16}]
    return shots, gags, actors, sfx


def quit_shot():
    """Shot 6 (line 7): the lab three years on: his coat on a peg, the calendar running to 1972, a bell."""
    L = lambda x, y, z: (LAB[0] + x, LAB[1] + y, LAB[2] + z)
    here = {"shot": "quit"}
    shots = {"quit": {"name": "quit", "duration": "fit", "look": LAB_LOOK, "dissolve_in": 0.3,
                      "camera": {"at": "lab_quit.camera", "look_at": "lab_quit.focus", "lens_mm": 28,
                                 "dof": {"strength": 0.12}}}}
    gags = [
        {"id": "lab_quit", "script": "gags/lab.gd", "t": here, "until": {"shot": "giant"}, "at": P(*LAB),
         "params": {"mode": "quit", "end": W("l7", "job", 0.2)}},
        {"id": "lab_quit_calendar", "script": "library:display", "t": here, "until": {"shot": "giant"},
         "at": P(*L(-0.3, 1.78, -1.72)), "face": P(*L(-0.3, 1.78, 0.0)),
         "params": {"kind": "calendar", "size": 0.72, "header": "DEC", "header_color": "#7a2a22",
                    "pages": ["1969", "1970", "1971", "1972"], "flips": {"from": here, "land": W("l7", "later")}}},
    ]
    sfx = [{"sound": "tick", "at": W("l7"), "repeat": 5, "every": 0.17, "gain": -16},
           {"sound": "ding", "at": W("l7", "quit"), "gain": -13}]
    return shots, gags, [], sfx


def giant():
    """Shot 7 (line 8): Hindustan Lever towering over Patel's bicycle; the price bars; the roof packet looms."""
    G = lambda x, y, z: (GIANT[0] + x, GIANT[1] + y, GIANT[2] + z)
    here = {"shot": "giant"}
    shots = {"giant": {"name": "giant", "duration": "fit", "look": GIANT_LOOK, "whip_in": "left",
                       "camera": {"at": "giant_set.camera", "look_at": "giant_set.focus", "lens_mm": 24,
                                  "dof": {"strength": 0.08}}}}
    gags = [{"id": "giant_set", "script": "gags/giant.gd", "t": here, "until": {"shot": "tv_ad"}, "at": P(*GIANT),
             "params": {"quarter": W("l8a", "quarter"), "giant": W("l8b", "giant")}}]
    actors = [{"id": "patel_giant", "character": "toon_nirma_patel", "at": P(*G(0.0, 0.0, 3.6)),
               "facing": P(*G(0.5, 0.0, 9.0)), "action": "idle", "shown": [[here, {"shot": "tv_ad"}]],
               "cues": [{"t": here, "expression": "neutral"}, {"t": W("l8b", "giant"), "expression": "shocked"}]}]
    sfx = [{"sound": "pop", "at": W("l8a", "quarter"), "gain": -14},
           {"sound": "whoosh", "at": W("l8b", "giant", -0.4), "gain": -12},
           {"sound": "thud", "at": W("l8b", "giant"), "gain": -8}]
    return shots, gags, actors, sfx


def tv_ad():
    """Shot 8 (line 9): the 1980s living room; the set lights up and a girl in a white frock twirls on it."""
    T = lambda x, y, z: (TVROOM[0] + x, TVROOM[1] + y, TVROOM[2] + z)
    here = {"shot": "tv_ad"}
    shots = {"tv_ad": {"name": "tv_ad", "duration": "fit", "look": TV_LOOK, "dissolve_in": 0.35,
                       "camera": {"at": "tv_set.camera", "look_at": "tv_set.focus", "lens_mm": 26,
                                  "dof": {"strength": 0.1}}}}
    family = ["dad", "mum", "kid_a", "kid_b"]
    gags = [{"id": "tv_set", "script": "gags/tv_ad.gd", "t": here, "until": {"shot": "hum"}, "at": P(*TVROOM),
             "params": {"on": W("l9", "girl"), "twirl": W("l9", "twirls"), "family": family, "girl": "tv_girl"}}]
    watch = P(*T(-0.2, 0.0, -1.75))
    shown = [[here, {"shot": "hum"}]]

    def person(ident, char, x, z, expr):
        return {"id": ident, "character": char, "at": P(*T(x, 0.0, z)), "facing": watch, "action": "idle", "shown": shown,
                "cues": [{"t": here, "expression": "neutral"}, {"t": W("l9", "girl", 0.3), "expression": "happy"},
                         {"t": W("l9", "twirls"), "expression": expr}]}

    actors = [person("dad", "toon_market_man", -0.55, 0.55, "laugh"), person("mum", "toon_market_woman", 0.6, 0.6, "happy"),
              person("kid_a", "toon_market_kid", -0.15, -0.15, "cheer"), person("kid_b", "toon_school_kid_c", 0.3, -0.1, "laugh"),
              {"id": "tv_girl", "character": "toon_nirma_girl", "at": P(*T(-0.17, 1.14, -1.75)), "keep_y": True,
               "facing": P(*T(-0.17, 1.14, 3.0)), "action": "dance", "shown": [[W("l9", "girl"), {"shot": "hum"}]],
               "cues": [{"t": W("l9", "girl"), "expression": "happy"}]}]
    sfx = [{"sound": "pop", "at": W("l9", "girl"), "gain": -14}]
    for i in range(10):
        sfx.append({"sound": "whistle", "at": W("l9", "girl", 0.15 + i * 0.4), "gain": -17,
                    "salt": [3, 7, 5, 9, 3, 8, 6, 2, 4, 7][i]})
    return shots, gags, actors, sfx


def hum():
    """Shot 9 (line 10): a pan across tea stall, schoolkids and taxi, each humming with notes by the head."""
    H = lambda x, y, z: (STREET[0] + x, STREET[1] + y, STREET[2] + z)
    here = {"shot": "hum"}
    shots = {"hum": {"name": "hum", "duration": "fit", "look": LANE_LOOK, "whip_in": "right",
                     "camera": {"at": "street_set.camera", "look_at": "street_set.focus", "lens_mm": 26,
                                "dof": {"strength": 0.08}}}}
    gags = [{"id": "street_set", "script": "gags/hum.gd", "t": here, "until": {"shot": "stock"}, "at": P(*STREET),
             "params": {"start": here, "end": W("l10", "it", 0.1)}}]
    shown = [[here, {"shot": "stock"}]]
    actors = [
        {"id": "tea", "character": "toon_market_vendor", "at": P(*H(-2.7, 0.0, -1.45)), "facing": P(*H(-2.7, 0.0, 3.0)),
         "action": "idle", "shown": shown, "cues": [{"t": here, "expression": "happy"}]},
        {"id": "kid_x", "character": "toon_school_kid_a", "at": P(*H(-0.4, 0.0, 0.2)), "facing": P(*H(0.3, 0.0, 3.0)),
         "action": "idle", "shown": shown, "cues": [{"t": here, "expression": "happy"}]},
        {"id": "kid_y", "character": "toon_school_kid_b", "at": P(*H(0.35, 0.0, 0.1)), "facing": P(*H(-0.3, 0.0, 3.0)),
         "action": "idle", "shown": shown, "cues": [{"t": here, "expression": "cheer"}]},
        {"id": "driver", "character": "toon_auto_driver", "at": P(*H(2.0, 0.0, 0.3)), "facing": P(*H(1.2, 0.0, 3.0)),
         "action": "idle", "shown": shown,
         "cues": [{"t": here, "expression": "smug"}, {"t": W("l10", "hums"), "expression": "happy"}]},
    ]
    face = P(*H(0, 1.5, 6))
    gags += [
        {"id": "note_tea", "script": "library:emote", "t": here, "until": {"shot": "stock"}, "at": "tea.head", "face": face,
         "params": {"kind": "notes", "size": 1.0, "side": 0}},
        {"id": "note_kids", "script": "library:emote", "t": W("l10", "whole", 0.05), "until": {"shot": "stock"},
         "at": "kid_x.head", "face": face, "params": {"kind": "notes", "size": 1.0, "side": 0}},
        {"id": "note_driver", "script": "library:emote", "t": W("l10", "country", 0.1), "until": {"shot": "stock"},
         "at": "driver.head", "face": face, "params": {"kind": "notes", "size": 1.0, "side": 0}},
    ]
    sfx = [{"sound": "whistle", "at": W("l10", "The", 0.0), "gain": -17, "salt": 3},
           {"sound": "whistle", "at": W("l10", "whole", 0.0), "gain": -17, "salt": 7},
           {"sound": "whistle", "at": W("l10", "country", 0.0), "gain": -17, "salt": 5},
           {"sound": "whistle", "at": W("l10", "hums", 0.0), "gain": -17, "salt": 9}]
    return shots, gags, actors, sfx


def stock():
    """Shot 10 (lines 11a-b): the godown; ninety percent of the stock leaves while the TV runs the advert."""
    S = lambda x, y, z: (GODOWN[0] + x, GODOWN[1] + y, GODOWN[2] + z)
    here = {"shot": "stock"}
    shots = {"stock": {"name": "stock", "duration": "fit", "look": GODOWN_LOOK, "whip_in": "left",
                       "camera": {"at": "godown_set.camera", "look_at": "godown_set.focus", "lens_mm": 26,
                                  "dof": {"strength": 0.1}}}}
    gags = [
        {"id": "godown_set", "script": "gags/stock.gd", "t": here, "until": {"shot": "queue"}, "at": P(*GODOWN),
         "params": {"late": W("l11a", "paying"), "pull": W("l11b", "pull"), "percent": W("l11b", "percent"),
                    "patel": "patel_godown", "keepers": ["owner_a", "owner_b"]}},
        {"id": "stock_board", "script": "library:display", "t": here, "until": {"shot": "queue"},
         "at": P(*S(-1.9, 2.75, -2.25)), "face": P(*S(-1.9, 2.75, 3.0)),
         "params": {"kind": "led_board", "size": 1.45, "title": "STOCK LEFT", "suffix": "%", "color": "#ffd24a",
                    "land_color": "#ff5a3c",
                    "count": {"keys": [[here, 100], [W("l11b", "pull"), 100], [W("l11b", "percent"), 10]]}}},
    ]
    shown = [[here, {"shot": "queue"}]]
    actors = [
        {"id": "patel_godown", "character": "toon_nirma_patel", "at": P(*S(-0.2, 0.0, -0.6)),
         "facing": P(*S(-3.0, 0.0, -1.7)), "action": "idle", "shown": shown,
         "cues": [{"t": here, "expression": "nervous"}, {"t": W("l11b", "pull"), "expression": "determined"}]},
        {"id": "owner_a", "character": "toon_shopkeeper", "at": P(*S(1.0, 0.0, 0.7)), "facing": P(*S(0.2, 0.0, 4.0)),
         "action": "idle", "shown": shown,
         "cues": [{"t": here, "expression": "neutral"}, {"t": W("l11a", "paying"), "expression": "nervous"}]},
        {"id": "owner_b", "character": "toon_market_man", "at": P(*S(1.9, 0.0, 0.5)), "facing": P(*S(0.6, 0.0, 4.0)),
         "action": "idle", "shown": shown,
         "cues": [{"t": here, "expression": "neutral"}, {"t": W("l11a", "paying"), "expression": "nervous"}]},
    ]
    sfx = [{"sound": "whoosh", "at": W("l11b", "pull", -0.1), "gain": -14},
           {"sound": "thud", "at": W("l11b", "pull", 0.2), "repeat": 10, "every": 0.2, "gain": -13},
           {"sound": "ding", "at": W("l11b", "percent"), "gain": -12}]
    return shots, gags, actors, sfx


KIRANA_GOLD = {**KIRANA_LOOK, "time": "17:40",
               "ambient": {"color": "#ffd49a", "energy": 1.0, "sky": 0.1},
               "fog": {"begin": 6, "end": 42, "curve": 1.2, "volumetric": 0.03, "color": "#f6c47e", "anisotropy": 0.7, "length": 24},
               "grade": {"contrast": 1.1, "saturation": 1.28, "vignette": 0.22, "grain": 0.0}}


def queue():
    """Shot 11 (line 12): the kirana again; yellow packets fly to a queue of customers, the blue stack slumps."""
    K = lambda x, y, z: (KIRANA[0] + x, KIRANA[1] + y, KIRANA[2] + z)
    here = {"shot": "queue"}
    shots = {"queue": {"name": "queue", "duration": "fit", "look": KIRANA_LOOK, "whip_in": "left",
                       "camera": {"at": "queue_set.camera", "look_at": "queue_set.focus", "lens_mm": 26,
                                  "dof": {"strength": 0.1}}}}
    folks = ["q0", "q1", "q2", "q3", "q4"]
    gags = [{"id": "queue_set", "script": "gags/counter.gd", "t": here, "until": {"shot": "chart"}, "at": P(*KIRANA),
             "params": {"mode": "queue", "first": W("l12", "builds"), "gap": 0.26, "slump": W("l12", "outsells"),
                        "patel": "patel_q", "customers": folks}}]
    shown = [[here, {"shot": "chart"}]]
    toward = P(*K(0.05, 0.0, -3.0))
    chars = ["toon_market_man", "toon_market_woman", "toon_school_kid_c", "toon_market_elder", "toon_market_woman_b"]
    spots = [(0.1, 1.55), (-0.4, 2.45), (0.34, 3.35), (-0.24, 4.25), (0.3, 5.15)]
    actors = [{"id": "patel_q", "character": "toon_nirma_patel", "at": P(*K(0.62, 0.29, -0.55)), "keep_y": True,
               "facing": P(*K(0.1, 0.29, 3.0)), "action": "idle", "shown": shown,
               "cues": [{"t": here, "expression": "happy"}]}]
    for ident, char, (x, z) in zip(folks, chars, spots):
        actors.append({"id": ident, "character": char, "at": P(*K(x, 0.0, z)), "facing": toward, "action": "idle",
                       "shown": shown, "cues": [{"t": here, "expression": "neutral"}, {"t": W("l12", "builds", 0.2), "expression": "happy"}]})
    sfx = [{"sound": "pop", "at": W("l12", "builds", 0.3 + i * 0.26), "gain": -16} for i in range(6)]
    sfx += [{"sound": "thud", "at": W("l12", "outsells"), "gain": -12}, {"sound": "cheer", "at": W("l12", "outsells"), "gain": -22}]
    return shots, gags, actors, sfx


def chart():
    """Shot 12 (line 13): Patel's 1980s office; the yellow line climbs past the blue one."""
    O = lambda x, y, z: (OFFICE[0] + x, OFFICE[1] + y, OFFICE[2] + z)
    here = {"shot": "chart"}
    shots = {"chart": {"name": "chart", "duration": "fit", "look": KIRANA_LOOK, "dissolve_in": 0.3,
                       "camera": {"at": "office_set.camera", "look_at": "office_set.focus", "lens_mm": 26,
                                  "dof": {"strength": 0.1}}}}
    gags = [
        {"id": "office_set", "script": "gags/chart.gd", "t": here, "until": {"shot": "sting"}, "at": P(*OFFICE),
         "params": {"ahead": W("l13", "ahead"), "end": W("l13", "Lever", 0.2)}},
        {"id": "office_calendar", "script": "library:display", "t": here, "until": {"shot": "sting"},
         "at": P(*O(-1.0, 2.75, -1.72)), "face": P(*O(-1.0, 2.75, 0.0)),
         "params": {"kind": "calendar", "size": 0.7, "header": "DEC", "header_color": "#7a2a22",
                    "pages": ["1981", "1985"], "flips": {"from": here, "land": W("l13", "1980s")}}},
    ]
    actors = [{"id": "patel_80s", "character": "toon_nirma_patel_80s", "at": P(*O(0.75, 0.0, -0.55)),
               "facing": P(*O(0.1, 0.0, 3.0)), "action": "idle", "shown": [[here, {"shot": "sting"}]],
               "cues": [{"t": here, "expression": "smug"}, {"t": W("l13", "ahead"), "expression": "laugh"}]}]
    sfx = [{"sound": "tick", "at": here, "repeat": 6, "every": 0.18, "gain": -18}, {"sound": "ding", "at": W("l13", "ahead"), "gain": -10}]
    return shots, gags, actors, sfx


def sting():
    """Shot 13 (lines 14a-d): the Hindustan Lever boardroom; STING spelled out, then the Wheel packet."""
    B = lambda x, y, z: (BOARDROOM[0] + x, BOARDROOM[1] + y, BOARDROOM[2] + z)
    here = {"shot": "sting"}
    shots = {"sting": {"name": "sting", "duration": "fit", "look": BOARD_LOOK, "whip_in": "left",
                       "camera": {"at": "board_set.camera", "look_at": "board_set.focus", "lens_mm": 26,
                                  "dof": {"strength": 0.1}}}}
    gags = [
        {"id": "board_set", "script": "gags/sting.gd", "t": here, "until": {"shot": "empire"}, "at": P(*BOARDROOM),
         "params": {"sting": W("l14b", "STING"), "s": W("l14c", "Strategy"), "t": W("l14c", "To"), "i": W("l14c", "Inhibit"),
                    "n": W("l14c", "Nirma's"), "g": W("l14c", "Growth"), "wheel": W("l14d", "Wheel"), "end": W("l14d", "Wheel", 1.0)}},
        {"id": "board_calendar", "script": "library:display", "t": here, "until": {"shot": "empire"},
         "at": P(*B(3.0, 2.1, -2.3)), "face": P(*B(3.0, 2.1, 0.0)),
         "params": {"kind": "calendar", "size": 0.7, "header": "DEC", "header_color": "#7a2a22",
                    "pages": ["1985", "1988"], "flips": {"from": W("l14d", "In"), "land": W("l14d", "1988")}}},
    ]
    shown = [[here, {"shot": "empire"}]]
    execs = [("exec_a", "toon_official", -1.5, -1.25), ("exec_b", "toon_analyst", -1.1, -0.9),
             ("exec_c", "toon_official", 1.1, -0.9), ("exec_d", "toon_boss", 1.5, -1.25)]
    actors = []
    for ident, char, x, z in execs:
        actors.append({"id": ident, "character": char, "at": P(*B(x, 0.0, z)), "facing": P(*B(0.0, 0.0, 4.0)),
                       "action": "idle", "shown": shown,
                       "cues": [{"t": here, "expression": "angry"}, {"t": W("l14b", "plan"), "expression": "scheming"},
                                {"t": W("l14d", "Wheel"), "expression": "smug"}]})
    sfx = [{"sound": "pop", "at": W("l14b", "STING", 0.0), "gain": -12},
           {"sound": "tick", "at": W("l14c", "Strategy"), "gain": -14}, {"sound": "tick", "at": W("l14c", "To"), "gain": -14},
           {"sound": "tick", "at": W("l14c", "Inhibit"), "gain": -14}, {"sound": "tick", "at": W("l14c", "Nirma's"), "gain": -14},
           {"sound": "tick", "at": W("l14c", "Growth"), "gain": -14}, {"sound": "thud", "at": W("l14d", "Wheel", 0.7), "gain": -11},
           {"sound": "sting", "at": W("l14a", "giant"), "gain": -16}]
    return shots, gags, actors, sfx


def empire():
    """Shot 14 (lines 15a-c): the map room (America, 2007), then the cement plant gate (Lafarge to Nirma, $1.4 billion)."""
    M = lambda x, y, z: (MAPROOM[0] + x, MAPROOM[1] + y, MAPROOM[2] + z)
    here = {"shot": "empire"}
    cut = W("l15c")
    shots = {"empire": {"name": "empire", "duration": "fit", "look": PLAZA_LOOK, "whip_in": "left",
                        "camera": {"at": "empire_set.camera", "look_at": "empire_set.focus", "lens_mm": 26,
                                   "dof": {"strength": 0.08}}}}
    gags = [
        {"id": "empire_set", "script": "gags/empire.gd", "t": here, "until": {"shot": "tower"}, "at": P(*MAPROOM),
         "params": {"america": W("l15b", "America"), "india": W("l15c", "India"), "swap": W("l15c", "Lafarge's"),
                    "trolley": W("l15c", "dollars"), "cut": cut, "end": W("l15c", "dollars", 1.0),
                    "patel_map": "patel_map", "patel_gate": "patel_gate"}},
        {"id": "map_calendar", "script": "library:display", "t": here, "until": cut, "at": P(*M(2.55, 2.4, -1.84)),
         "face": P(*M(2.55, 2.4, 0.0)),
         "params": {"kind": "calendar", "size": 0.7, "header": "JUN", "header_color": "#7a2a22",
                    "pages": ["2006", "2007"], "flips": {"from": here, "land": W("l15b", "2007")}}},
        {"id": "plant_calendar", "script": "library:display", "t": cut, "until": {"shot": "tower"},
         "at": P(*M(55.2, 2.4, 2.4)), "face": P(*M(55.2, 2.4, 9.0)),
         "params": {"kind": "calendar", "size": 0.9, "header": "MAR", "header_color": "#7a2a22",
                    "pages": ["2007", "2016"], "flips": {"from": cut, "land": W("l15c", "2016")}}},
        {"id": "plant_board", "script": "library:display", "t": cut, "until": {"shot": "tower"},
         "at": P(*M(60.0, 5.6, 2.6)), "face": P(*M(60.0, 5.6, 9.0)),
         "params": {"kind": "led_board", "size": 1.9, "prefix": "$", "suffix": " BILLION", "decimals": 1, "color": "#ffd24a",
                    "land_color": "#7dff7a", "title": "LAFARGE INDIA",
                    "count": {"from": 0.0, "to": 1.4, "land": W("l15c", "billion")}}},
    ]
    actors = [
        {"id": "patel_map", "character": "toon_nirma_patel_old", "at": P(*M(-0.6, 0.0, -0.1)), "facing": P(*M(0.0, 0.0, 3.0)),
         "action": "idle", "shown": [[here, cut]],
         "cues": [{"t": here, "expression": "smug"}, {"t": W("l15b", "America"), "expression": "happy"}]},
        {"id": "patel_gate", "character": "toon_nirma_patel_old", "at": P(*M(61.4, 0.0, 5.2)), "facing": P(*M(60.0, 0.0, 12.0)),
         "action": "idle", "shown": [[cut, {"shot": "tower"}]],
         "cues": [{"t": cut, "expression": "smug"}, {"t": W("l15c", "billion"), "expression": "laugh"}]},
    ]
    sfx = [{"sound": "thud", "at": W("l15b", "America"), "gain": -12}, {"sound": "thud", "at": W("l15c", "India"), "gain": -12},
           {"sound": "tick", "at": here, "repeat": 4, "every": 0.2, "gain": -18},
           {"sound": "whoosh", "at": W("l15c", "Lafarge's"), "gain": -13}, {"sound": "cash", "at": W("l15c", "dollars"), "gain": -14},
           {"sound": "ding", "at": W("l15c", "billion"), "gain": -12}]
    return shots, gags, actors, sfx


def tower():
    """Shot 15 (line 16): the glass tower plaza; the old man walks past his bicycle; a sparkle on "billionaire"."""
    T = lambda x, y, z: (TOWER[0] + x, TOWER[1] + y, TOWER[2] + z)
    here = {"shot": "tower"}
    shots = {"tower": {"name": "tower", "duration": "fit", "look": PLAZA_LOOK, "dissolve_in": 0.3,
                       "camera": {"at": "tower_set.camera", "look_at": "tower_set.focus", "lens_mm": 24,
                                  "dof": {"strength": 0.08}}}}
    gags = [
        {"id": "tower_set", "script": "gags/tower.gd", "t": here, "until": {"shot": "name"}, "at": P(*TOWER),
         "params": {"word": W("l16", "billionaire"), "end": W("l16", "billionaire", 0.8)}},
        {"id": "sparkle", "script": "library:emote", "t": W("l16", "billionaire"), "until": {"shot": "name"}, "at": "patel_tower.head",
         "face": P(*T(0.5, 1.5, 9.0)), "params": {"kind": "sparkle", "size": 1.1, "side": 0}},
    ]
    actors = [{"id": "patel_tower", "character": "toon_nirma_patel_old", "at": P(*T(1.5, 0.0, -0.3)),
               "facing": P(*T(0.6, 0.0, 3.0)), "action": "idle", "shown": [[here, {"shot": "name"}]],
               "route": {"via": [P(*T(0.6, 0.0, 2.0))], "gait": "walk", "start": here, "arrive": W("l16", "billionaire", 0.1),
                         "then_facing": P(*T(0.5, 0.0, 9.0))},
               "cues": [{"t": here, "expression": "smug"}, {"t": W("l16", "billionaire"), "expression": "laugh"}]}]
    sfx = [{"sound": "whoosh", "at": here, "gain": -16}, {"sound": "ding", "at": W("l16", "billionaire"), "gain": -9},
           {"sound": "pop", "at": W("l16", "billionaire"), "gain": -14}]
    return shots, gags, actors, sfx


def name_shot():
    """Shot 16 (lines 17a-c): the kirana at golden hour, loop to the opening: NIRUPAMA becomes NIRMA; the country says it."""
    K = lambda x, y, z: (KIRANA[0] + x, KIRANA[1] + y, KIRANA[2] + z)
    here = {"shot": "name"}
    shots = {"name": {"name": "name", "duration": "fit", "look": KIRANA_GOLD, "dissolve_in": 0.4,
                      "camera": {"at": "name_set.camera", "look_at": "name_set.focus", "lens_mm": 26,
                                 "dof": {"strength": 0.1}}}}
    folks = ["n0", "n1", "n2", "n3", "n4", "n5"]
    gags = [{"id": "name_set", "script": "gags/counter.gd", "t": here, "at": P(*KIRANA),
             "params": {"mode": "name", "settle": W("l17a", "Nirma"), "written": W("l17b", "Nirupama"),
                        "fade": W("l17c", "Now"), "says": W("l17c", "says"), "customers": folks}}]
    shown = [[here, END_OF_EPISODE]]
    actors = [
        {"id": "patel_end", "character": "toon_nirma_patel_old", "at": P(*K(0.56, 0.29, -0.62)), "keep_y": True,
         "facing": P(*K(-0.2, 0.29, 3.0)), "action": "idle", "shown": shown,
         "cues": [{"t": here, "expression": "sad"}, {"t": W("l17c", "says"), "expression": "happy"}]},
        {"id": "keeper_end", "character": "toon_shopkeeper", "at": P(*K(-0.56, 0.29, -0.62)), "keep_y": True,
         "facing": P(*K(0.2, 0.29, 3.0)), "action": "idle", "shown": shown,
         "cues": [{"t": here, "expression": "neutral"}, {"t": W("l17c", "says"), "expression": "happy"}]},
    ]
    chars = ["toon_market_man", "toon_market_woman", "toon_school_kid_c", "toon_market_elder", "toon_market_woman_b", "toon_school_kid_a"]
    xs = [-2.1, -1.5, -0.95, 0.95, 1.5, 2.1]
    for ident, char, x in zip(folks, chars, xs):
        actors.append({"id": ident, "character": char, "at": P(*K(x, 0.0, 3.0 + abs(x) * 0.3)), "facing": P(*K(0.0, 0.0, -2.0)),
                       "action": "idle", "shown": [[W("l17c", "Now"), END_OF_EPISODE]], "cues": [{"t": here, "expression": "neutral"}, {"t": W("l17c", "says"), "expression": "cheer"}]})
    sfx = [{"sound": "ding", "at": W("l17a", "Nirma"), "gain": -18},
           {"sound": "tick", "at": W("l17b", "Nirupama"), "repeat": 8, "every": 0.07, "gain": -18},
           {"sound": "whoosh", "at": W("l17c", "Now"), "gain": -18},
           {"sound": "pop", "at": W("l17c", "says"), "repeat": 6, "every": 0.16, "gain": -16},
           {"sound": "cheer", "at": W("l17c", "says"), "gain": -18}]
    return shots, gags, actors, sfx


def build() -> dict:
    directed, gags, actors, sfx = {}, [], [], []
    for sequence in (counter, lab, backyard, lane, quit_shot, giant, tv_ad, hum, stock, queue, chart, sting, empire, tower, name_shot):
        seq_shots, seq_gags, seq_cast, seq_sfx = sequence()
        directed.update(seq_shots)
        gags.extend(seq_gags)
        actors.extend(seq_cast)
        sfx.extend(seq_sfx)
    shots, seen = [], set()
    for _, _, _, shot in SCRIPT:
        if shot not in seen:
            seen.add(shot)
            # A placeholder camera so the timing can be read; the real shots replace these one at a time.
            shots.append(directed.get(shot) or {"name": shot, "duration": "fit",
                                                  "camera": {"at": P(0, 1.5, 6), "look_at": P(0, 1.2, 0), "lens_mm": 30}})
    return {
        "schema_version": "0.1",
        "id": "nirma_surf",
        "title": "Imagine you're the man behind Nirma",
        "set": "specs/sets/nirma_surf.json",
        "look": {"base": "toon_bright", "time": "13:00"},
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": NARRATION,
        "lines": [{"id": i, "text": t, "style": s, "shot": sh} for i, t, s, sh in SCRIPT],
        "captions": {"style": "toon", "max_words": 2, "position": 0.78},
        "sfx": sfx,
        "ambience": [{"sound": "room_tone", "gain": -26, "duck": 0.45}],
        "actors": actors,
        "gags": gags,
        "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
