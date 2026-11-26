"""The courtrooms and the CBI podium (gags/court.gd)."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("court", 0.0)
PX, EX, DX = 20.0, 40.0, 60.0
LOOK = indoor(ambient="#3c3644", energy=0.26, haze=0.025, haze_col="#c8bca8")
LOOK_DK = indoor(ambient="#a8b4c0", energy=0.45, haze=0.006, haze_col="#d8e0e8", contrast=1.12, sat=0.96)


def actor(i, character, pos, face, first, after, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": first}, {"shot": after}]], "cues": cues or []}
    a.update(kw)
    return a


ACTORS = [
    actor("pk_judge1", "toon_pur_judge", (0.1, 0.0, -0.8), (0.0, 0.0, 3.0), "court_stamp", "marga_house",
          cues=[{"t": 0.0, "expression": "determined"}]),
    actor("pk_cbi", "toon_pur_official", (PX, 0.3, -0.55), (PX, 0.0, 3.0), "denied", "empty_table", action="shake_head",
          cues=[{"t": 0.0, "expression": "deadpan"}, {"t": W("l22a", "false.", 0.0), "expression": "angry"}]),
    *[actor(f"pk_dk{k}", ch, (DX - 1.15 + k * 1.15, 0.15, -1.15), (DX - 0.5 + k * 0.5, 0.0, 3.0), first, after,
            cues=[{"t": 0.0, "expression": face, "head": [10 if first == "dk_judges" else 0, 0, 0]},
                  *([{"t": W("l25b", "come.", -0.1 + 0.1 * k), "expression": "thinking", "head": [0, 0, 0]}]
                    if first == "dk_judges" else [])])
      for first, after in [("dk_gavel", "dk_steps"), ("dk_judges", "map_plane")]
      for k, (ch, face) in enumerate([("toon_pur_judge", "deadpan"), ("toon_pur_official", "side_eye"),
                                      ("toon_pur_judge", "neutral")])],
]
# ids must be unique across the two sittings
for _n, _a in enumerate(a for a in ACTORS if a["id"].startswith("pk_dk")):
    _a["id"] = f"pk_dk{_n}"

GAGS = [{"id": "court_set", "script": "gags/court.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "stamp": W("l19a", "ruled", 0.15), "denied": W("l22a", "false.", -0.05),
    "refuse": [W("l24b", "refused", 0.05), W("l24b", "send", 0.05)],
    "close": W("l25b", "come.", 0.0), "pending": W("l25b", offset=-0.1),
}}]

REVEALS = [
    {"id": "n_q4", "t": W("l19a", offset=0.0), "until": {"shot": "marga_house"}, "text": "WHO WERE THEY FOR?",
     "color": "#ffe9b0", "at": P(0.0, 2.12, -1.6), "size": 0.14, "enter": "pop"},
]

SHOTS = {
    "court_stamp": {"look": LOOK, "camera": move(
        cam(P(0.25, 2.35, 2.2), P(0.0, 1.35, -0.4), 32),
        cam(P(0.18, 2.1, 1.75), P(0.02, 1.25, -0.3), 33), "out"),
        "shake": [{"t": W("l19a", "ruled", 0.17), "amount": 0.4}]},
    "denied": {"look": LOOK, "camera": move(
        cam(P(PX + 0.35, 1.65, 3.0), P(PX, 1.65, -0.6), 33),
        cam(P(PX + 0.2, 1.6, 2.45), P(PX, 1.68, -0.6), 35), "in_out"),
        "shake": [{"t": W("l22a", "false.", -0.03), "amount": 0.4}]},
    "empty_table": {"look": LOOK, "camera": move(
        cam(P(EX + 0.0, 2.35, 2.6), P(EX, 1.35, 0.0), 32),
        cam(P(EX + 0.0, 1.75, 1.5), P(EX, 1.05, 0.05), 34), "in_out")},
    "dk_gavel": {"look": LOOK_DK, "camera": move(
        cam(P(DX + 0.4, 2.5, 3.2), P(DX, 1.25, 0.1), 32),
        cam(P(DX + 0.15, 2.15, 2.6), P(DX, 1.15, 0.35), 33), "in_out"),
        "shake": [{"t": W("l24b", "refused", 0.07), "amount": 0.35}]},
    "dk_judges": {"look": LOOK_DK, "camera": move(
        cam(P(DX, 1.75, 2.9), P(DX, 1.6, -1.0), 30),
        cam(P(DX, 1.65, 3.3), P(DX, 1.55, -1.0), 30), "in_out")},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "reveals": REVEALS, "shots": SHOTS}
