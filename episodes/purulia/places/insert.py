"""The insert stage (gags/insert.gd): calendar, question marks, the question cards and the route map."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("insert", 0.0)
BX, MX = 20.0, 40.0
LOOK = indoor(ambient="#3c3440", energy=0.25, haze=0.03, haze_col="#c8b0a0", sat=1.05)
LOOK_MAP = indoor(ambient="#6a7a98", energy=0.5, haze=0.0, contrast=1.15)

GAGS = [{"id": "insert_set", "script": "gags/insert.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "years": [W("l3a", offset=0.05), W("l3a", "later,", 0.0)],
    "qmark": W("l3b", offset=0.0),
    "card1": [W("l4a", offset=-0.05), W("l4b", offset=0.0)], "rewind": W("l4a", offset=0.0),
    "card2": [W("l10a", offset=-0.05), W("l10b", offset=0.0)],
    "leaves": [W("l10a", offset=0.2), W("l10a", offset=0.34), W("l10a", offset=0.48), W("l10a", "later,", 0.05)],
    "route": [W("l26a", offset=-0.1), W("l26a", "through,", 0.35)],
    "endq": W("l26b", offset=-0.05),
}}]

REVEALS = [
    {"id": "n_india", "t": W("l26a", offset=-0.1), "until": {"shot": "end_qmark"}, "shape": "india",
     "at": P(MX, 0.02, 0.0), "size": 4.4, "color": "#c8a060", "enter": "none"},
]

SHOTS = {
    "h_calendar": {"look": LOOK, "camera": move(
        cam(P(0.2, 1.7, 3.9), P(0.0, 1.8, 0.0), 36),
        cam(P(0.05, 1.75, 3.2), P(0.0, 1.75, 0.0), 36), "out")},
    "h_qmark": {"look": LOOK, "camera": move(
        cam(P(-0.3, 0.9, 4.4), P(0.0, 1.75, -0.4), 32),
        cam(P(0.1, 1.0, 3.8), P(0.05, 1.75, -0.4), 32), "in_out"),
        "shake": [{"t": W("l3b", "open.", -0.25), "amount": 0.25}]},
    "q1_card": {"look": LOOK, "camera": move(
        cam(P(BX + 0.15, 1.8, 4.3), P(BX, 1.95, -0.8), 34),
        cam(P(BX + 0.0, 1.75, 3.7), P(BX, 1.9, -0.8), 34), "out")},
    "q2_card": {"look": LOOK, "camera": move(
        cam(P(BX - 0.15, 1.8, 4.3), P(BX, 1.95, -0.8), 34),
        cam(P(BX + 0.0, 1.75, 3.7), P(BX, 1.9, -0.8), 34), "out")},
    # Straight down on the map as the line draws itself.
    "map_plane": {"look": LOOK_MAP, "camera": move(
        cam(P(MX + 0.28, 12.2, 5.6), P(MX + 0.24, 0.0, 0.35), 34),
        cam(P(MX + 0.28, 11.4, 4.8), P(MX + 0.24, 0.0, 0.35), 34), "in_out")},
    "end_qmark": {"look": LOOK, "camera": move(
        cam(P(0.3, 2.4, 4.6), P(0.05, 1.7, -0.4), 32),
        cam(P(-0.1, 1.2, 3.9), P(0.05, 1.85, -0.4), 32), "in_out"),
        "shake": [{"t": W("l26b", "in?", -0.1), "amount": 0.3}]},
}

PLACE = {"gags": GAGS, "actors": [], "reveals": REVEALS, "shots": SHOTS}
