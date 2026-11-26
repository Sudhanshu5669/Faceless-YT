"""Effects on their words, ambience beds per place, and the score (see make_audio.py)."""
from .common import W


def fx(name, at, gain=-8.0, **kw):
    d = {"file": f"audio/lib/sfx/{name}.wav", "at": at, "gain": gain}
    d.update(kw)
    return d


def bed(name, first, after, gain=-22.0, fade=0.4, folder="sfx"):
    return {"file": f"audio/lib/{folder}/{name}.wav", "at": {"shot": first}, "until": {"shot": after}, "gain": gain,
            "fade_in": fade, "fade_out": fade, "duck": 0.6}


SFX = [
    # hook
    fx("latch", W("l1a", offset=0.25), -9.0), fx("wood_hit", W("l1b", "AK-47s.", -0.02), -6.0),
    fx("drop", W("l2a", offset=0.0), -10.0), fx("cloth", W("l2b", offset=0.15), -8.0),
    fx("paper", W("l3a", offset=0.1), -9.0), fx("paper", W("l3a", offset=0.65), -11.0),
    fx("boom_mid", W("l3b", "open.", -0.25), -8.0),
    # question 1
    fx("whoosh", W("l4a", offset=-0.12), -8.0), fx("clock_tick", W("l4a", offset=0.0), -7.0),
    fx("paper", W("l4b", offset=0.0), -14.0), fx("whoosh", W("l5a", "leaves", 0.35), -8.0),
    fx("switch", W("l5b", offset=0.0), -8.0), fx("latch", W("l5c", "grenades.", -0.2), -4.0),
    fx("switch", W("l6a", offset=0.0), -10.0), fx("suitcase", W("l6b", "arms", -0.1), -6.0),
    fx("drop", W("l6c", "Davy.", -0.2), -9.0),
    fx("jet", W("l7a", offset=0.2), -9.0), fx("boom_far", W("l7a", "low,", 0.0), -10.0),
    fx("thud", W("l7b", "shoves", 0.05), -7.0), fx("whoosh", W("l7b", "out.", 0.05), -5.0),
    fx("cloth", W("l8a", offset=0.2), -10.0), fx("thud", W("l8b", "target.", 0.1), -14.0),
    fx("latch", W("l9a", "get", -0.1), -7.0), fx("thud", W("l9b", "bury", 0.1), -13.0),
    fx("water", W("l9c", "wells.", 0.15), -3.0), fx("paper", W("l9d", "sell", 0.1), -8.0),
    # question 2
    fx("whoosh", W("l10a", offset=-0.12), -8.0), fx("paper", W("l10a", offset=0.2), -10.0),
    fx("paper", W("l10a", offset=0.48), -10.0),
    fx("jet", W("l11a", offset=-0.1), -6.0), fx("boom_mid", W("l11a", "Force", 0.1), -10.0),
    fx("skid", W("l11b", offset=0.12), -5.0), fx("thud", W("l11b", offset=0.15), -8.0),
    fx("paper", W("l12a", "landing", 0.0), -10.0), fx("whoosh", W("l12b", offset=0.0), -14.0),
    fx("latch", W("l13", offset=-0.3), -8.0), fx("clock_tick", W("l13", offset=0.0), -9.0),
    fx("skid", W("l14a", offset=-0.35), -8.0), fx("metal_slam", W("l14a", "arrested.", 0.0), -14.0),
    fx("train", W("l14b", offset=0.0), -9.0), fx("newspaper", W("l14b", "slips", 0.0), -9.0),
    fx("whoosh", W("l14c", offset=-0.1), -10.0),
    # question 3
    fx("braam_creepy", W("l15a", offset=0.0), -12.0), fx("phone", W("l15b", offset=-0.1), -5.0),
    fx("thud", W("l15b", "earlier.", -0.08), -12.0),
    fx("paper", W("l16a", "agencies", -0.05), -8.0), fx("paper", W("l16a", "countries", 0.0), -8.0),
    fx("paper", W("l16a", "tipped", 0.0), -8.0), fx("wood_hit", W("l16b", "disputed.", -0.04), -5.0),
    fx("latch", W("l17b", "arrived", 0.0), -9.0), fx("latch", W("l17b", "arrived", 0.28), -9.0),
    fx("latch", W("l17b", "arrived", 0.56), -11.0),
    fx("switch", W("l18a", "off.", -0.08), -2.0), fx("drop", W("l18a", "off.", 0.0), -5.0),
    # question 4
    fx("wood_hit", W("l19a", "ruled", 0.17), -4.0), fx("boom_far", W("l19b", "Ananda", 0.0), -14.0),
    fx("switch", W("l20a", "aim", -0.1), -9.0), fx("thud", W("l20b", "topple", 0.7), -12.0),
    fx("wood_hit", W("l20c", "self-defence.", 0.75), -10.0),
    fx("impact_sweep", W("l21b", offset=0.1), -9.0), fx("boom_mid", W("l21b", "government", 0.0), -12.0),
    fx("wood_hit", W("l22a", "false.", -0.04), -5.0), fx("drop", W("l22b", "proof", 0.0), -12.0),
    # today
    fx("metal_slam", W("l23a", "life,", -0.04), -3.0), fx("latch", W("l23b", "free", -0.2), -8.0),
    fx("newspaper", W("l24a", "Denmark,", -0.2), -9.0),
    fx("wood_hit", W("l24b", "refused", 0.05), -5.0), fx("paper", W("l24b", "send", 0.05), -9.0),
    fx("latch", W("l25a", offset=0.15), -10.0), fx("latch", W("l25a", "was", 0.1), -11.0),
    fx("latch", W("l25a", "court", 0.05), -10.0), fx("latch", W("l25a", "again.", 0.15), -11.0),
    fx("thud", W("l25b", "come.", 0.0), -10.0),
    fx("whoosh", W("l26a", offset=-0.1), -9.0), fx("jet", W("l26b", offset=0.15), -14.0),
    fx("boom_big", W("l26b", "in?", -0.1), -8.0),
    fx("latch", W("l26c", "is...", 0.3), -9.0),
]

MUSIC = [
    {"file": "audio/lib/music/unraveling.wav", "at": W("l1a", offset=0.0), "offset": 40.0, "gain": -17,
     "fade_in": 0.8, "fade_out": 1.5, "duck": 0.55},
    # village mornings
    bed("meadow", "h_door", "h_sky", -23.0, 0.2),
    bed("plane_cabin", "h_sky", "h_calendar", -17.0),
    bed("plane_cabin", "k_takeoff", "flyover", -17.0),
    bed("crickets", "flyover", "ramp_push", -21.0),
    bed("plane_cabin", "ramp_push", "white_house", -17.0),
    bed("meadow", "white_house", "q2_card", -22.0),
    bed("plane_cabin", "return_sky", "touchdown", -17.0),
    bed("walla", "argue", "train", -24.0),
    bed("crickets", "postman_ride", "switch", -20.0),
    bed("crickets", "marga_house", "interview", -22.0),
    bed("walla", "dk_street", "dk_gavel", -26.0),
    {"file": "audio/lib/sfx/meadow.wav", "at": {"shot": "loop_door"}, "gain": -23, "fade_in": 0.2, "fade_out": 0.2, "duck": 0.6},
]
