"""Karachi's floodlit apron and Mumbai airport (gags/apron.gd)."""
from .common import W, frame, cam, move
from .looks import NIGHT

P = frame("apron", 0.0)
TX = 60.0

APRON_NIGHT = dict(NIGHT, fog={"begin": 90, "end": 520, "curve": 1.4, "volumetric": 0.012, "color": "#7a7e98",
                               "anisotropy": 0.5, "length": 90})
EVENING = {
    "base": "day", "time": "17:55",
    "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.15, "wind": 0.2},
    "sun": {"elevation": 16, "azimuth": 215, "color": "#ffb878", "energy": 2.6, "softness": 0.6, "visible": False,
            "size": 1.4, "glow": 1.4, "shadows": True},
    "sky": {"top": "#42568a", "horizon": "#eea078", "clouds": 0.15},
    "ambient": {"color": "#9a8896", "energy": 0.45, "sky": 0.5},
    "fog": {"begin": 80, "end": 600, "curve": 1.4, "volumetric": 0.004, "color": "#dca892", "anisotropy": 0.6, "length": 80},
    "glow": {"enabled": True, "intensity": 0.75, "bloom": 0.06, "threshold": 1.1},
    "ssao": True,
    "grade": {"contrast": 1.15, "saturation": 1.06, "vignette": 0.45, "grain": 0.035},
}


def actor(i, character, pos, face, first, after, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": first}, {"shot": after}]], "cues": cues or []}
    a.update(kw)
    return a


ACTORS = [
    # The argument by the nose.
    actor("pa_davy", "toon_pur_davy", (-0.7, 0.0, -18.0), (0.45, 0.0, -18.6), "argue", "stroll", action="argue",
          cues=[{"t": 0.0, "expression": "angry"}, {"t": W("l12a", "argues", -1.35), "action": "argue"},
                {"t": W("l12a", "fees.", 0.0), "expression": "furious"}]),
    actor("pa_mgr", "toon_pur_manager", (0.72, 0.0, -18.05), (-0.5, 0.0, -18.7), "argue", "stroll",
          cues=[{"t": 0.0, "expression": "deadpan"}, {"t": W("l12a", "landing", 0.0), "expression": "side_eye"}]),
    # He strolls off, waving, past the others.
    actor("pa_davy2", "toon_pur_davy", (0.0, 0.0, -17.6), (0.0, 0.0, -30.0), "stroll", "empty_door", action="walk_wave",
          cues=[{"t": 0.0, "expression": "grin"}, {"t": W("l12b", offset=-0.75), "action": "walk_wave"},
                {"t": W("l12b", "pay", 0.0), "expression": "wink"}]),
    actor("pa_mgr2", "toon_pur_manager", (1.5, 0.0, -16.0), (0.2, 0.0, -24.0), "stroll", "empty_door",
          cues=[{"t": 0.0, "expression": "neutral"}]),
    actor("pa_waitc", "toon_pur_crew_a", (-1.45, 0.0, -15.2), (0.0, 0.0, -24.0), "stroll", "empty_door",
          action="fold_arms", cues=[{"t": 0.0, "expression": "side_eye"}]),
    # Waiting at the door that has swung shut behind nobody.
    actor("pa_door_mgr", "toon_pur_manager", (TX + 1.35, 0.0, -4.4), (TX - 0.2, 0.0, -5.8), "empty_door", "arrest",
          cues=[{"t": 0.0, "expression": "nervous"}, {"t": W("l13", "returns.", 0.0), "expression": "shocked"}]),
    actor("pa_door_crew", "toon_pur_crew_c", (TX - 1.35, 0.0, -4.1), (TX + 0.3, 0.0, -5.8), "empty_door", "arrest",
          cues=[{"t": 0.0, "expression": "neutral", "head": [-15, 0, 0]}, {"t": W("l13", "returns.", 0.1), "expression": "surprised"}]),
    # The arrest: the crew and Bleach, hands up; police close in.
    *[actor(f"pa_arr{k}", ch, pos, (-4.5, 0.0, -24.0), "arrest", "train",
            cues=[{"t": 0.0, "expression": "surprised"}, {"t": W("l14a", offset=-0.55 + 0.07 * k), "action": "look_up_shock"},
                  {"t": W("l14a", "arrested.", 0.0), "expression": "panic" if k % 2 else "sad"}])
      for k, (ch, pos) in enumerate([("toon_pur_bleach", (-1.9, 0.0, -15.6)), ("toon_pur_crew_a", (-3.1, 0.0, -14.6)),
                                     ("toon_pur_crew_b", (-0.65, 0.0, -14.7))])],
    *[actor(f"pa_cop{k}", "toon_pur_police", pos, (-1.9, 0.0, -15.0), "arrest", "train", action="pistol_aim" if k == 9 else "idle",
            cues=[{"t": 0.0, "expression": "determined"}])
      for k, pos in enumerate([(-3.35, 0.0, -16.1), (-0.15, 0.0, -16.0)])],
]

GAGS = [{"id": "apron_set", "script": "gags/apron.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "night": [0, W("l6a", offset=0.0)],
    "takeoff": W("l5a", "leaves", 0.25),
    "touch": W("l11b", offset=0.12), "land": [W("l11b", offset=-0.05), W("l12a", offset=-0.05)],
    "door": W("l13", offset=-0.35), "spin": W("l13", offset=-0.1),
    "jeep": W("l14a", offset=0.35), "manager": "pa_mgr",
}}]

SHOTS = {
    # Grand: the transport alone under the floodlights, haze, hangars behind.
    "k_apron": {"look": APRON_NIGHT, "camera": move(
        cam(P(-18.0, 1.8, -30.0), P(0.0, 5.4, -3.0), 31),
        cam(P(-14.0, 1.5, -25.0), P(0.0, 5.0, -4.0), 32), "out")},
    # It thunders toward the lens and lifts away (the camera tracks it).
    "k_takeoff": {"look": APRON_NIGHT, "camera": move(
        cam(P(-16.0, 1.2, -30.0), "apron_set.plane", 27),
        cam(P(-16.0, 1.2, -30.0), "apron_set.plane", 30), "in_out"),
        "shake": [{"t": W("l5a", "leaves", 0.2), "amount": 0.35}]},
    # Wheels hit the runway in a burst of smoke.
    "touchdown": {"look": EVENING, "camera": move(
        cam(P(-21.0, 1.0, -22.0), "apron_set.plane", 30),
        cam(P(-21.0, 1.0, -24.0), "apron_set.plane", 31), "linear"),
        "shake": [{"t": W("l11b", offset=0.15), "amount": 0.6}]},
    "argue": {"look": EVENING, "camera": move(
        cam(P(0.65, 1.35, -23.4), P(0.0, 1.25, -18.0), 40),
        cam(P(0.2, 1.2, -22.4), P(0.0, 1.15, -18.0), 42), "in_out")},
    "stroll": {"look": EVENING, "camera": move(
        cam(P(1.1, 1.15, -22.9), P(0.1, 1.1, -18.5), 38),
        cam(P(1.4, 1.15, -23.8), P(0.0, 1.05, -19.8), 38), "in_out")},
    "empty_door": {"look": EVENING, "camera": move(
        cam(P(TX - 0.5, 1.5, 2.4), P(TX, 2.4, -6.0), 27),
        cam(P(TX - 0.15, 1.7, 0.9), P(TX, 2.55, -6.0), 29), "in_out")},
    "arrest": {"look": EVENING, "camera": move(
        cam(P(-1.4, 2.0, -22.4), P(-2.0, 1.05, -14.6), 37),
        cam(P(-1.6, 1.7, -21.2), P(-2.0, 1.05, -14.8), 38), "out"),
        "shake": [{"t": W("l14a", offset=0.35), "amount": 0.3}]},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS}
