"""Opening beat at a period London Airport passenger ticket counter."""
from .common import W, cam, frame, move
from .looks import LONDON_RAIN

P = frame("terminal")
COIN_LANDS = W("l1a", "afford")
LOOK = {
    **LONDON_RAIN,
    "ambient": {"color": "#80889d", "energy": 0.42, "sky": 0.18},
    "grade": {"contrast": 1.08, "saturation": 0.92, "vignette": 0.24, "grain": 0.018},
}

PLACE = {
    "actors": [{
        "id": "reg_fare", "character": "toon_reg_spiers", "at": P(0, 0, -0.36),
        "keep_y": True, "facing": P(0, 0, 2), "action": "idle",
        "cues": [
            {"t": 0, "expression": "nervous"},
            {"t": COIN_LANDS, "expression": "sad"},
        ],
    }],
    "gags": [{
        "id": "ticket_counter", "script": "gags/terminal.gd", "t": 0,
        "at": P(0, 0, 0), "params": {"actor": "reg_fare", "coin_lands": COIN_LANDS},
    }],
    "shots": {
        "h_stamp": {
            "look": LOOK,
            "camera": move(
                cam(P(0.43, 1.74, 2.19), P(0, 1.15, -0.10), 40),
                cam(P(0.20, 1.83, 1.99), P(0, 1.16, 0.03), 40),
                "in_out",
            ),
        },
    },
}
