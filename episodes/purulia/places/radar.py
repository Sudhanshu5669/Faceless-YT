"""The radar station (gags/radar.gd)."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("radar", 0.0)
LOOK = indoor(ambient="#34405a", energy=0.3, haze=0.012, haze_col="#a8c0d0")
LOOK = dict(LOOK, sky={"top": "#070c20", "horizon": "#233860", "clouds": 0.0, "stars": 0.8})

GAGS = [{"id": "radar_set", "script": "gags/radar.gd", "t": 0, "at": P(0, 0, 0),
         "params": {"off": W("l18a", "off.", -0.08)}}]

SHOTS = {
    # From the turning dish in the window, down to the hand on the switch.
    "switch": {"look": LOOK, "camera": move(
        cam(P(0.0, 1.4, 2.6), P(0.0, 4.3, -9.0), 30),
        cam(P(0.28, 1.65, 1.55), P(0.18, 1.52, -1.1), 31), "in_out"),
        "shake": [{"t": W("l18a", "off.", -0.05), "amount": 0.35}]},
    # The scope collapses to a dot.
    "radar_dark": {"look": LOOK, "camera": move(
        cam(P(0.1, 1.75, 1.5), P(-0.02, 1.55, -1.0), 34),
        cam(P(0.15, 1.52, 0.55), P(0.12, 1.4, -0.9), 38), "out")},
}

PLACE = {"gags": GAGS, "actors": [], "shots": SHOTS}
