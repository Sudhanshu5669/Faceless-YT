"""The plane in the air (gags/sky.gd): the drop at night, the drift, the flight back, the MiG."""
from .common import W, frame, cam, move
from .looks import NIGHT

P = frame("sky", 0.0)

HIGH_NIGHT = dict(NIGHT, fog={"begin": 400, "end": 2500, "curve": 1.4, "volumetric": 0.0, "color": "#1c2a4a",
                              "anisotropy": 0.6, "length": 100},
                  ambient={"color": "#4a5c8c", "energy": 0.55, "sky": 0.3})

GOLDEN = {
    "base": "day", "time": "17:20",
    "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.25, "wind": 0.2},
    "sun": {"elevation": 12, "azimuth": 120, "color": "#ffb070", "energy": 3.0, "softness": 0.5, "visible": True,
            "size": 1.8, "glow": 1.8, "shadows": True},
    "sky": {"top": "#344c86", "horizon": "#f09a72", "clouds": 0.2},
    "ambient": {"color": "#a8849a", "energy": 0.5, "sky": 0.5},
    "fog": {"begin": 300, "end": 2500, "curve": 1.4, "volumetric": 0.0, "color": "#e8a088", "anisotropy": 0.6, "length": 100},
    "glow": {"enabled": True, "intensity": 0.75, "bloom": 0.06, "threshold": 1.1},
    "ssao": True,
    "grade": {"contrast": 1.15, "saturation": 1.08, "vignette": 0.42, "grain": 0.035},
}

GAGS = [{"id": "sky_set", "script": "gags/sky.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "stream": [W("l2b", offset=-0.05), W("l2b", "sky.", 2.0)],
    "drift": [W("l8a", offset=-0.05), W("l8a", offset=4.0)],
    "cruise": [W("l10b", offset=-0.05), W("l11a", "down", 3.0)],
    "intercept": W("l11a", "Force", 0.1),
}}]

SHOTS = {
    # Hundreds of them: under the tail, chutes pouring off the ramp and snapping open toward the lens.
    "h_sky": {"look": HIGH_NIGHT, "camera": move(
        cam(P(17.0, 101.0, 44.0), P(0.0, 113.0, 9.0), 26),
        cam(P(14.0, 97.0, 50.0), P(0.0, 109.0, 12.0), 26), "out")},
    # From above: the canopies drifting away over a lamp-lit village and its white building.
    "drift_top": {"look": dict(HIGH_NIGHT, ambient={"color": "#7088c0", "energy": 1.0, "sky": 0.3}), "camera": move(
        cam(P(196.0, 104.0, 40.0), P(200.0, 42.0, -6.0), 30),
        cam(P(199.0, 98.0, 34.0), P(202.0, 40.0, -6.0), 32), "linear")},
    # Golden hour, the same plane head-on over a sea of cloud.
    "return_sky": {"look": GOLDEN, "camera": move(
        cam(P(-17.0, 125.5, -34.0), P(0.0, 120.0, -3.0), 30),
        cam(P(-10.0, 123.0, -31.0), P(0.0, 120.2, -3.0), 30), "in_out")},
    # The MiG slides up under its wing.
    "jet": {"look": GOLDEN, "camera": move(
        cam(P(-27.0, 122.0, 24.0), P(-4.0, 117.5, -2.0), 30),
        cam(P(-25.0, 118.0, 16.0), P(-5.0, 117.0, -4.0), 32), "out"),
        "shake": [{"t": W("l11a", "Force", 0.05), "amount": 0.4}]},
}

PLACE = {"gags": GAGS, "actors": [], "shots": SHOTS}
