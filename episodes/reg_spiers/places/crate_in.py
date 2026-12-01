"""Inside the crate in Bombay: inverted camera (roll 180) so Reg and sweat droplets fall upward."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("crate_in", 0.0)
LOOK = indoor(ambient="#66361e", energy=0.36, haze=0.04, haze_col="#f2c482", contrast=1.22, sat=1.18)

ACTORS = [
    {"id": "reg_in", "character": "toon_reg_spiers_hot", "at": P(0.0, 0.02, -0.15), "keep_y": True,
     "facing": P(0.0, 0.0, 2.0), "action": "sit",
     "shown": [[{"shot": "inside_upside"}, {"shot": "shush_lips"}]],
     "cues": [
         {"t": 0.0, "expression": "panic"},
         {"t": W("l14", "upside", 0.0), "expression": "deadpan"},
     ]},
]

GAGS = [{
    "id": "crate_in_set", "script": "gags/crate_in.gd", "t": 0, "at": P(0, 0, 0),
    "params": {"reg": "reg_in", "flash": W("l12b", "Bombay.")},
}]

SHOTS = {
    "inside_upside": {
        "look": LOOK,
        "camera": move(
            cam(P(0.08, 0.56, 1.24), P(0.0, 0.56, -0.15), 29, roll=174, dof={"strength": 0.22}),
            cam(P(-0.04, 0.58, 1.12), P(0.0, 0.58, -0.15), 32, roll=180, dof={"strength": 0.26}),
            "in_out",
        ),
    },
}

PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS,
         "coverage": ["bombay_calm", "bombay_flash", "inside_upside", "shush_lips", "strip_clothes"]}
