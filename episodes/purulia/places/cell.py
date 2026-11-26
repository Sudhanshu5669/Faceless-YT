"""The prison cell (gags/cell.gd)."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("cell", 0.0)
LOOK = indoor(ambient="#3a4058", energy=0.3, haze=0.035, haze_col="#a8b4d0", sat=1.0)


def actor(i, character, pos, face, first, after, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": first}, {"shot": after}]], "cues": cues or []}
    a.update(kw)
    return a


MEN = [("toon_pur_bleach", (0.0, 0.0, 0.15)), ("toon_pur_crew_a", (-0.82, 0.0, -0.2)), ("toon_pur_crew_b", (0.84, 0.0, -0.25)),
       ("toon_pur_crew_c", (-0.45, 0.0, -1.05)), ("toon_pur_crew_a", (0.42, 0.0, -1.1)), ("toon_pur_crew_b", (1.25, 0.0, -1.2))]

ACTORS = [
    # Bleach on the bench, lifting his face into the light.
    actor("pc_bleach", "toon_pur_bleach", (-0.42, 0.04, -1.55), (0.15, 0.0, 2.0), "cell_lean", "phone", action="sit",
          cues=[{"t": 0.0, "expression": "sad", "head": [24, 0, 0]},
                {"t": W("l15a", "Bleach,", -0.25), "expression": "determined", "head": [-6, 0, 0], "head_turn": 0.6},
                {"t": W("l15a", "huge:", -0.05), "expression": "surprised"}]),
    *[actor(f"pc_in{k}", ch, pos, (pos[0] * 0.5, 0.0, 4.0), "cell_slam", "release",
            cues=[{"t": 0.0, "expression": "nervous"},
                  {"t": W("l23a", "life,", 0.05 + 0.04 * k), "expression": ["shocked", "sad", "crying", "sad", "shocked", "sad"][k]}])
      for k, (ch, pos) in enumerate(MEN)],
    # Free: the crew first, Bleach last.
    *[actor(f"pc_out{k}", ch, (pos[0], 0.0, pos[2]), (pos[0] * 0.6, 0.0, 4.0), "release", "dk_street",
            cues=[{"t": 0.0, "expression": "sad"},
                  {"t": W("l23b", "free", 0.05 * k) if k else W("l23b", "2004.", 0.0), "expression": "cheer" if k % 2 else "happy"}],
            **({"route": {"via": [P(pos[0] * 0.8, 0.0, pos[2] + 2.4)], "gait": "walk", "speed": 0.95,
                          "start": W("l23b", "free", 0.08 * k) if k else W("l23b", "2004.", -0.2)}}))
      for k, (ch, pos) in enumerate(MEN)],
]

GAGS = [{"id": "cell_set", "script": "gags/cell.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "question": [W("l15a", offset=-0.05), W("l15b", offset=0.0)],
    "slam": W("l23a", "life,", -0.05), "open": W("l23b", "free", -0.2),
}}]

REVEALS = [
    {"id": "n_years", "t": W("l23b", offset=0.0), "until": {"shot": "dk_street"}, "at": P(-0.2, 2.45, 0.7), "size": 0.34,
     "counter": {"from": 1997, "to": 2004, "land": W("l23b", "2004.", 0.05), "commas": False}, "color": "#ffe9b0",
     "sound": "ding"},
]

SHOTS = {
    "cell_lean": {"look": LOOK, "camera": move(
        cam(P(0.15, 1.35, 0.8), P(-0.45, 1.45, -2.0), 28),
        cam(P(-0.2, 1.25, 0.25), P(-0.45, 1.42, -2.0), 31), "in_out")},
    "cell_slam": {"look": LOOK, "camera": move(
        cam(P(0.1, 1.5, 4.9), P(0.05, 1.25, 0.0), 32),
        cam(P(0.05, 1.4, 4.2), P(0.05, 1.2, 0.0), 33), "out"),
        "shake": [{"t": W("l23a", "life,", -0.03), "amount": 0.55}]},
    "release": {"look": LOOK, "camera": move(
        cam(P(-0.2, 1.55, 4.6), P(0.0, 1.45, 0.0), 28),
        cam(P(-0.2, 1.55, 5.3), P(0.0, 1.35, 0.4), 28), "in_out")},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "reveals": REVEALS, "shots": SHOTS}
