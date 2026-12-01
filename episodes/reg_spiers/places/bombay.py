"""Bombay (Santacruz) 1964 tarmac: grand high-wide on the tiny upside-down crate baking in the noon sun."""
from .common import W, frame, cam, move, span
from .looks import BOMBAY_NOON

P = frame("bombay", 0.0)

GAGS = [{
    "id": "bombay_set", "script": "gags/bombay.gd", "t": 0, "at": P(0, 0, 0),
    "params": {
        "rattle": W("l13b", "Upside", 0.0),
        "flip": W("l13a", "sun"),
    },
}]

SHOTS = {
    "b_flip": {
        "look": BOMBAY_NOON,
        "camera": move(
            cam(P(1.10, 1.43, 3.30), P(0.0, 0.92, -0.06), 37),
            cam(P(0.72, 1.27, 3.02), P(0.0, 0.86, -0.05), 37),
        ),
        "shake": [{"t": W("l13a", "sun"), "amount": 0.25}],
    },
    "b_sun": {
        "look": BOMBAY_NOON,
        "camera": move(
            cam(P(0.73, 0.68, 2.81), P(0.0, 0.61, -0.10), 36),
            cam(P(1.5, 2.95, 5.10), P(0.0, 0.89, -1.10), 31),
            "in_out",
        ),
        "shake": [{"t": W("l13b", "Upside", 0.0), "amount": 0.25}],
    },
}

ACTORS = [
    {"id": actor_id, "character": "toon_reg_loader", "at": P(x, 0, z), "keep_y": True,
     "facing": P(0.12, 0, 0.42), "action": "idle", "shown": [span("b_flip")],
     "cues": [{"t": {"shot": "b_flip"}, "expression": "determined"},
              {"t": W("l13a", "sun"), "expression": "neutral"}]}
    for actor_id, x, z in [("bombay_a", -0.50, -0.56), ("bombay_b", 0.52, -0.46)]
]
PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS}
