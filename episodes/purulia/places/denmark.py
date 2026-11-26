"""The mountain road, the canal street and the court steps (gags/denmark.gd)."""
from .common import W, frame, cam, move

P = frame("denmark", 0.0)
SX, CX = 60.0, 120.0

MOUNTAIN = {
    "base": "day", "time": "06:40",
    "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.2, "wind": 0.4},
    "sun": {"elevation": 16, "azimuth": 70, "color": "#ffc8a0", "energy": 2.2, "softness": 0.5, "visible": False,
            "size": 1.2, "glow": 1.0, "shadows": True},
    "sky": {"top": "#3a5a94", "horizon": "#d8b0b0", "clouds": 0.15},
    "ambient": {"color": "#8090b8", "energy": 0.5, "sky": 0.5},
    "fog": {"begin": 60, "end": 420, "curve": 1.3, "volumetric": 0.01, "color": "#a8b4d0", "anisotropy": 0.5, "length": 80},
    "glow": {"enabled": True, "intensity": 0.7, "bloom": 0.05, "threshold": 1.15},
    "ssao": True,
    "grade": {"contrast": 1.14, "saturation": 1.02, "vignette": 0.44, "grain": 0.035},
}
NOVEMBER = {
    "base": "day", "time": "15:20",
    "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.85, "wind": 0.4},
    "sun": {"elevation": 18, "azimuth": 130, "color": "#d8e0f0", "energy": 0.9, "softness": 1.0, "visible": False,
            "size": 1.0, "glow": 0.4, "shadows": True},
    "sky": {"top": "#5a6a80", "horizon": "#a8b0bc", "clouds": 0.8},
    "ambient": {"color": "#a8b2c8", "energy": 0.75, "sky": 0.5},
    "fog": {"begin": 40, "end": 380, "curve": 1.3, "volumetric": 0.008, "color": "#9aa4b4", "anisotropy": 0.4, "length": 60},
    "glow": {"enabled": True, "intensity": 0.8, "bloom": 0.06, "threshold": 1.05},
    "ssao": True,
    "grade": {"contrast": 1.16, "saturation": 0.94, "vignette": 0.46, "grain": 0.04},
}


def actor(i, character, pos, face, first, after, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": first}, {"shot": after}]], "cues": cues or []}
    a.update(kw)
    return a


ACTORS = [
    # Walking away up the road into the mist.
    actor("pm_walk", "toon_pur_davy", (0.15, 0.0, -2.2), (0.0, 0.0, -40.0), "mountain", "cell_lean",
          route={"via": [P(0.0, 0.0, -9.0)], "gait": "walk", "speed": 1.5, "start": W("l14c", offset=-1.0)},
          cues=[{"t": 0.0, "expression": "neutral"}]),
    # Years later, at a cafe table by the tall houses.
    actor("pm_reader", "toon_pur_davy_old", (SX + 0.0, 0.0, 0.0), (SX + 0.4, 0.0, 4.0), "dk_street", "dk_gavel",
          cues=[{"t": 0.0, "expression": "neutral"}, {"t": W("l24a", "Denmark,", -0.05), "expression": "smug"}]),
    # On the court steps this November.
    actor("pm_court", "toon_pur_davy_old", (CX, 0.66, -2.2), (CX + 0.1, 0.0, 4.0), "dk_steps", "dk_judges",
          cues=[{"t": 0.0, "expression": "determined"}, {"t": W("l25a", "court", 0.0), "expression": "deadpan"}]),
    actor("pm_lawyer", "toon_pur_official", (CX + 1.05, 0.44, -1.7), (CX + 0.2, 0.0, 3.0), "dk_steps", "dk_judges",
          cues=[{"t": 0.0, "expression": "neutral"}]),
]

GAGS = [{"id": "denmark_set", "script": "gags/denmark.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "reader": "pm_reader", "lower": W("l24a", "Denmark,", -0.2),
    "flash": [W("l25a", offset=0.15), W("l25a", "was", 0.1), W("l25a", "court", 0.05), W("l25a", "again.", 0.15)],
}}]

REVEALS = []

SHOTS = {
    "mountain": {"look": MOUNTAIN, "camera": move(
        cam(P(0.6, 1.6, 3.2), P(0.0, 3.6, -14.0), 26),
        cam(P(0.5, 1.7, 2.4), P(0.0, 4.2, -16.0), 26), "out")},
    "dk_street": {"look": NOVEMBER, "camera": move(
        cam(P(SX - 0.2, 1.6, 3.8), P(SX + 0.15, 1.9, -3.0), 28),
        cam(P(SX - 0.05, 1.35, 2.6), P(SX + 0.1, 1.4, -2.0), 32), "in_out")},
    "dk_steps": {"look": NOVEMBER, "camera": move(
        cam(P(CX + 0.3, 1.3, 4.6), P(CX, 3.1, -4.0), 27),
        cam(P(CX + 0.15, 1.5, 1.8), P(CX + 0.15, 2.05, -3.0), 31), "in_out")},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "reveals": REVEALS, "shots": SHOTS}
