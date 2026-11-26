"""The interview chair and what is claimed behind it (gags/studio.gd)."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("studio", 0.0)
SX = 20.0
LOOK = indoor(ambient="#34364a", energy=0.22, haze=0.035, haze_col="#b8b0b8")


def actor(i, character, pos, face, first, after, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": first}, {"shot": after}]], "cues": cues or []}
    a.update(kw)
    return a


ACTORS = [
    actor("ps_davy", "toon_pur_davy_old", (0.0, 0.04, 0.0), (0.0, 0.0, 4.0), "interview", "shutters", action="sit_talk",
          cues=[{"t": 0.0, "expression": "determined"}, {"t": W("l20a", "militia,", 0.0), "expression": "smug"},
                {"t": W("l20b", "topple", 0.0), "expression": "determined"}]),
    # The street: a mother pulls her child in as the shutters close.
    actor("ps_woman", "toon_market_woman", (SX - 0.22, 0.4, -1.75), (SX, 0.0, 3.0), "shutters", "interview_push",
          cues=[{"t": 0.0, "expression": "nervous"}, {"t": W("l20c", "self-defence.", -0.1), "expression": "panic"}]),
    actor("ps_kid", "toon_market_kid", (SX + 0.35, 0.55, -1.7), (SX, 0.0, 3.0), "shutters", "interview_push",
          cues=[{"t": 0.0, "expression": "surprised"}]),
    actor("ps_davy2", "toon_pur_davy_old", (0.0, 0.04, 0.0), (0.0, 0.0, 4.0), "interview_push", "denied", action="sit",
          cues=[{"t": 0.0, "expression": "deadpan"}, {"t": W("l21a", "further.", -0.1), "expression": "scheming"},
                {"t": W("l21b", "government", 0.0), "expression": "determined"}]),
]

GAGS = [{"id": "studio_set", "script": "gags/studio.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "militia": [W("l20a", "aim", -0.1), W("l20b", offset=-0.05)],
    "topple": [W("l20b", offset=-0.05), W("l20c", offset=0.0), W("l20b", "topple", 0.1)],
    "shutter": W("l20c", "self-defence.", 0.75),
    "shadows": [W("l21b", offset=0.15), W("l22a", offset=0.0)],
}}]

SHOTS = {
    "interview": {"look": LOOK, "camera": move(
        cam(P(-0.35, 1.45, 3.3), P(0.0, 1.2, -0.4), 32),
        cam(P(-0.2, 1.4, 2.8), P(0.0, 1.25, -0.5), 32), "in_out")},
    "secretariat": {"look": LOOK, "camera": move(
        cam(P(0.5, 1.3, 2.9), P(0.0, 2.6, -3.5), 27),
        cam(P(0.35, 1.15, 2.4), P(0.0, 3.0, -4.0), 28), "in_out")},
    "shutters": {"look": LOOK, "camera": move(
        cam(P(SX + 0.3, 1.6, 2.7), P(SX, 1.6, -1.4), 32),
        cam(P(SX + 0.1, 1.55, 2.0), P(SX, 1.58, -1.4), 34), "in_out")},
    "interview_push": {"look": LOOK, "camera": move(
        cam(P(0.2, 1.2, 2.0), P(0.0, 1.08, 0.0), 40, dof={"strength": 0.3}),
        cam(P(0.08, 1.15, 1.4), P(0.0, 1.1, 0.0), 44, dof={"strength": 0.35}), "out")},
    "shadows": {"look": LOOK, "camera": move(
        cam(P(0.1, 0.85, 2.9), P(0.0, 1.6, -1.4), 29),
        cam(P(0.05, 0.6, 2.5), P(0.0, 2.15, -2.2), 28), "in_out")},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS}
