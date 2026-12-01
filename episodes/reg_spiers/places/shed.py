"""Heathrow 1964 cargo shed and rainy apron."""
from .common import W, frame, cam, move
from .looks import LONDON_RAIN

P = frame("shed", 0.0)

ACTORS = [
    {"id": "reg_h2", "character": "toon_reg_spiers", "at": P(0.0, 0.16, 0.25), "keep_y": True,
     "facing": P(0.0, 0.0, 2.0), "action": "sit",
     "shown": [[{"shot": "h_shut"}, {"shot": "rain_pockets"}]],
     "cues": [
         {"t": 0.0, "expression": "nervous"},
         {"t": W("l1b", "so", 0.1), "expression": "wink"},
     ]},
]

GAGS = [{
    "id": "shed_set", "script": "gags/shed.gd", "t": 0, "at": P(0, 0, 0),
    "params": {
        "reg2": "reg_h2",
        "hook_end": {"shot": "rain_pockets"},
        "lid_open": W("l1b", offset=0.0),
        "lid_shut": W("l1b", "mailed", 0.02),
        "roll_start": W("l1b", "mailed", 0.08),
    },
}]

SHOTS = {
    "h_shut": {
        "look": LONDON_RAIN,
        "camera": move(
            cam(P(0.28, 1.82, 1.32), P(0.0, 0.88, 0.22), 34, dof={"strength": 0.25}),
            cam(P(1.55, 1.72, -0.20), "shed_set.crate", 26, dof={"strength": 0.14}),
            "in_out",
            start=W("l1b", "mailed", 0.0),
            end=W("l1b", "there.", 0.15),
        ),
        "shake": [{"t": W("l1b", "mailed", 0.02), "amount": 0.45}],
    },
}

PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS,
         "coverage": ["h_shut", "cargo_heave", "cod_stamp", "delay_board"]}
