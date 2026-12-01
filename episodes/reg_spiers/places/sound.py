"""Effects on their words and ambience beds per place (see make_audio.py)."""
from .common import W


def fx(name, at, gain=-8.0, **kw):
    d = {"file": f"audio/lib/sfx/{name}.wav", "at": at, "gain": gain}
    d.update(kw)
    return d


def bed(name, first, after, gain=-21.0, fade=0.35, folder="sfx"):
    return {"file": f"audio/lib/{folder}/{name}.wav", "at": {"shot": first}, "until": {"shot": after}, "gain": gain,
            "fade_in": fade, "fade_out": fade, "duck": 0.58}


SFX = [
    # hook
    fx("drop", W("l1a", "afford", 0.0), -5.0),
    fx("latch", W("l1b", "mailed", -0.06), -6.0),
    fx("metal_slam", W("l1b", "mailed", 0.02), -8.0),
    fx("whoosh", W("l1b", "there.", -0.15), -7.0),
    fx("latch", W("l6a", "torch,"), -16.0),
    fx("cloth", W("l6a", "blanket"), -12.0),
    fx("drop", W("l6a", "bottles."), -20.0),
    fx("clock_tick", W("l8", "day."), -19.0),
    # bombay
    fx("thud", W("l13a", "sun", -0.05), -6.0),
    fx("boom_mid", W("l13b", "Upside", -0.05), -8.0),
    fx("drop", W("l14", "noon?", 0.0), -8.0),
    fx("phone", W("l22b", "word."), -12.0),
]

MUSIC = [
    {"file": "audio/lib/music/unraveling.wav", "at": W("l1a", offset=0.0), "offset": 32.0, "gain": -18.0,
     "fade_in": 0.6, "fade_out": 1.2, "duck": 0.55},
    bed("walla", "h_stamp", "h_shut", -26.0, 0.25),
    bed("rain_ext", "h_shut", "rain_pockets", -18.0, 0.25),
    bed("rain_ext", "rain_pockets", "photo_cal", -19.0, 0.25),
    bed("rain_int", "cargo_heave", "john_build", -25.0),
    bed("plane_cabin", "hold_open", "paris_find", -17.0, 0.5),
    bed("wind_heat", "b_flip", "perth_dump", -24.0, 0.35),
    bed("walla", "mum_press", "loop_crate", -20.0, 0.3),
]
