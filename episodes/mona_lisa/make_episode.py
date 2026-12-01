"""Mona Lisa (1911 theft): builds episode.json. Script v4 (approved 2026-11-29), beat sheet in beats.md.

    python episodes/mona_lisa/make_episode.py

Voice first: the narration is split into pieces at word boundaries so shots can cut on words; the spoken text is the
whole script in one Gemini take (`single_take`), so re-splitting later reuses the cached take as long as the words and
styles stay the same.
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

# (id, text, style). Styles become Gemini inline tags.
LINES = [
    ("l01a", "You helped build the Mona Lisa's glass case.", "mischievously"),
    ("l01b", "So you know exactly how to get her out.", "whispers"),
    ("l02a", "You're Vincenzo Peruggia, a handyman in Paris.", ""),
    ("l02b", "And on Mondays, the Louvre is closed.", "mischievously"),
    ("l03", "So you walk in with the workers, in the same white smock.", ""),
    ("l04", "You lift her off four iron", "whispers"),
    ("l04_pegs", "pegs.", ""),
    ("l05a", "On the back stairs, you ditch her frame,", "tense"),
    ("l05b", "and your glass,", ""),
    ("l05c", "and wrap her in your smock.", ""),
    ("l06", "But the door at the bottom is locked.", "tense"),
    ("l07a", "You're unscrewing the doorknob", "tense"),
    ("l07b", "when a plumber walks up,", ""),
    ("l07c", "and opens it for you.", "mischievously"),
    ("l08a", "He thinks you work there.", "mischievously"),
    ("l08b", "You stroll into Paris with a Leonardo.", "excited"),
    ("l09a", "Nobody notices until the next day.", "serious"),
    ("l09b", "The guards think she's being photographed.", "mischievously"),
    ("l10a", "Paris panics.", "excited"),
    ("l10b", "The Louvre shuts for a week.", ""),
    ("l11", "When it reopens, thousands queue just to stare at the empty wall.", ""),
    ("l12a", "Police arrest a poet.", "serious"),
    ("l12b", "They question Picasso.", ""),
    ("l13a", "You left a thumbprint on the glass.", "tense"),
    ("l13b", "Your left.", ""),
    ("l13c", "Police only file right thumbs.", "mischievously"),
    ("l14a", "They even question you at home.", "tense"),
    ("l14b", "She's right there.", "whispers"),
    ("l14c", "They leave.", ""),
    ("l15a", "But you can't sell her.", "serious"),
    ("l15b", "So for two years, she lives in your trunk.", "sighs"),
    ("l16a", "Then you write to an art dealer in Florence,", ""),
    ("l16b", "and sign it \"Leonard V.\"", "mischievously"),
    ("l17a", "You'll bring her home to Italy.", ""),
    ("l17b", "For half a million lire.", "excited"),
    ("l18", "He brings the Uffizi's director to your hotel.", ""),
    ("l19a", "You lift the trunk's false bottom,", "tense"),
    ("l19b", "and there she is, wrapped in red silk.", "whispers"),
    ("l20a", "They take her \"to examine her.\"", "mischievously"),
    ("l20b", "The next knock is the police.", "serious"),
    ("l21a", "Your excuse?", ""),
    ("l21b", "Napoleon stole her from Italy.", "proud"),
    ("l21c", "You just brought her back.", ""),
    ("l22", "Except Leonardo carried her to France himself.", "serious"),
    ("l23", "You serve about seven months.", ""),
    ("l24", "Back in the Louvre, 120,000 people come to see her in two days.", "excited"),
    ("l25", "Your heist made her the most famous painting on Earth.", ""),
    ("l26a", "Today she sits behind bulletproof glass.", "serious"),
    ("l26b", "And this time, you didn't build it.", "mischievously"),
]

# Editorial cuts inside a cached narration line. The joined words and original styles stay identical.
LINE_CUTS = {"l11": ("When it reopens, thousands queue", "just to stare at the empty wall.")}

NARRATION = {
    "model": "gemini-3.8-flash-lite-tts", "voice": "Charon", "single_take": True, "inline_tags": True,
    "max_pause": 0.25, "speed": 1.1,
    "style": "",
}


def P(x, y, z):
    """A world point (the gallery bay sits at the world origin; the salon gag is unrotated there)."""
    return {"world": [x, y, z]}


def W(line, word=None, offset=0.0):
    r = {"line": line}
    if word is not None:
        r["word"] = word
    if offset:
        r["offset"] = offset
    return r


def cam(at, look, mm, **kw):
    return {"at": P(*at), "look_at": P(*look), "lens_mm": mm, **kw}


# --- looks ----------------------------------------------------------------------------------------------------------

# The Salon Carré on an August morning: sun high behind the camera (from +z) through the glass roof, so the shafts
# fall toward the Mona Lisa wall. Bright and warm (toon_bright), a little haze for the beams.
SALON = {
    "base": "toon_bright", "time": "10:40",
    "sun": {"elevation": 56, "azimuth": 18, "color": "#fff0d8", "energy": 1.35, "shadows": True, "visible": False},
    "ambient": {"color": "#ffe6c8", "energy": 0.95, "sky": 0.25},
    "fog": {"begin": 30, "end": 200, "curve": 1.2, "volumetric": 0.006, "color": "#f6dcb4", "anisotropy": 0.55, "length": 24},
    "glow": {"enabled": True, "intensity": 0.5, "bloom": 0.04, "threshold": 1.2},
    "ssao": True,
    "grade": {"contrast": 1.07, "saturation": 1.22, "vignette": 0.14, "grain": 0.0},
}
SALON_MONDAY = {
    **SALON, "time": "07:10",
    "sun": {**SALON["sun"], "color": "#ffdfb0", "energy": 1.12},
}

# --- the gallery cast (hook) ----------------------------------------------------------------------------------------

def gallery_actors(t_end):
    """Peruggia at the Mona Lisa, and the room alive around him: a guard pacing the rail, visitors drifting, a copyist."""
    show = [[0.0, t_end]] if isinstance(t_end, (int, float)) else [[0.0, t_end]]
    A = []
    A.append({"id": "peruggia", "character": "toon_ml_peruggia", "at": P(-0.74, 0.475, -6.98), "keep_y": True,
              "facing": P(3.0, 0.475, -6.95), "action": "idle", "shown": show,
              "cues": [{"t": 0.0, "expression": "determined"},
                       {"t": W("l01a", "case", 0.1), "expression": "smug"},
                       {"t": W("l01b", "exactly"), "expression": "scheming"},
                       {"t": W("l01b", "out", 0.15), "expression": "wink"}]})
    A.append({"id": "guard", "character": "toon_ml_guard", "at": P(-6.5, 0, -4.3), "facing": 90, "shown": show,
              "route": {"via": [P(6.0, 0, -4.3)], "gait": "walk_formal", "speed": 0.7}})
    A.append({"id": "lady", "character": "toon_ml_visitor_w1", "at": P(10.5, 0, 0.6), "shown": show,
              "route": {"via": [P(4.0, 0, -1.6), P(-2.0, 0, -2.4)], "gait": "walk", "speed": 0.75}})
    A.append({"id": "boy", "character": "toon_ml_child", "at": P(11.3, 0, 1.3), "shown": show,
              "route": {"via": [P(4.8, 0, -0.9), P(-1.2, 0, -1.7)], "gait": "walk", "speed": 0.78}})
    A.append({"id": "gent_correggio", "character": "toon_ml_visitor_m2", "at": P(2.6, 0, -4.9), "shown": show,
              "facing": P(2.2, 1.6, -9.0), "action": "idle_formal"})
    A.append({"id": "couple_m", "character": "toon_ml_visitor_m1", "at": P(-9.4, 0, 4.5), "shown": show,
              "route": {"via": [P(-9.4, 0, -3.0)], "gait": "walk", "speed": 0.6}})
    A.append({"id": "couple_w", "character": "toon_ml_visitor_w2", "at": P(-8.6, 0, 4.9), "shown": show,
              "route": {"via": [P(-8.6, 0, -2.6)], "gait": "walk", "speed": 0.6}})
    A.append({"id": "cana_gent", "character": "toon_ml_visitor_m3", "at": P(-8.2, 0, 0.2), "shown": show,
              "facing": P(-12.0, 4.0, 0.0), "action": "idle"})
    A.append({"id": "talker_w", "character": "toon_ml_visitor_w3", "at": P(5.6, 0, -3.2), "shown": show,
              "facing": P(4.6, 0, -3.4), "action": "talk"})
    A.append({"id": "talker_m", "character": "toon_ml_visitor_m4", "at": P(4.6, 0, -3.4), "shown": show,
              "facing": P(5.6, 0, -3.2), "action": "idle"})
    A.append({"id": "copyist", "character": "toon_ml_copyist", "at": P(-8.4, 0, 3.4), "shown": show,
              "facing": P(-8.4, 0, 2.2), "action": "idle"})
    A.append({"id": "far_w", "character": "toon_ml_visitor_w4", "at": P(9.5, 0, 5.8), "shown": show,
              "route": {"via": [P(2.0, 0, 5.8)], "gait": "walk", "speed": 0.55}})
    extra = [
        ("stroller_1", "toon_ml_visitor_m4", (-3.0, 0, 3.8), [(-3.0, 0, -3.6)], 0.62),
        ("stroller_2", "toon_ml_visitor_w4", (7.5, 0, -1.2), [(1.0, 0, -5.0)], 0.6),
        ("near_pass_1", "toon_ml_visitor_m2", (6.5, 0, -3.0), [(-1.5, 0, -3.6)], 0.72),
        ("near_pass_2", "toon_ml_visitor_w2", (7.2, 0, -2.6), [(-0.8, 0, -3.3)], 0.7),
        ("back_1", "toon_ml_visitor_m1", (-6.0, 0, 6.0), [(-6.0, 0, -1.0)], 0.5),
        ("back_2", "toon_ml_visitor_w3", (1.0, 0, 6.6), [(8.0, 0, 6.0)], 0.55),
        ("door_1", "toon_ml_visitor_m3", (16.0, 0, 0.3), [(7.0, 0, 0.3), (6.0, 0, -2.0)], 0.6),
    ]
    for aid, ch, at, via, sp in extra:
        A.append({"id": aid, "character": ch, "at": P(*at), "shown": show,
                  "route": {"via": [P(*v) for v in via], "gait": "walk", "speed": sp}})
    for aid, ch, at, look, act in [
        ("bench_w", "toon_ml_visitor_w1", (4.2, 0, 2.3), (4.2, 3.0, -8.0), "idle_formal"),
        ("pointer", "toon_ml_visitor_m1", (-4.4, 0, -4.4), (-4.7, 2.8, -8.0), "talk"),
        ("pointer_w", "toon_ml_visitor_w4", (-3.6, 0, -4.2), (-4.7, 2.8, -8.0), "idle"),
        ("charles_fan", "toon_ml_visitor_m4", (-8.4, 0, -5.0), (-8.6, 3.4, -9.0), "idle"),
        ("guard_2", "toon_ml_guard", (11.2, 0, -1.9), (0.0, 0, -1.9), "idle_formal"),
    ]:
        A.append({"id": aid, "character": ch, "at": P(*at), "facing": P(*look), "action": act, "shown": show})
    A.append({"id": "flow_a", "character": "toon_ml_visitor_m1", "at": P(9.0, 0, 3.2), "shown": show,
              "crowd": {"count": 6, "area": [3.0, 1.6], "spacing": 1.0, "start_spread": 2.0,
                        "characters": ["toon_ml_visitor_m1", "toon_ml_visitor_m2", "toon_ml_visitor_w1", "toon_ml_visitor_w2",
                                       "toon_ml_visitor_w3", "toon_ml_child"]},
              "route": {"via": [P(-9.0, 0, 3.6)], "gait": "walk", "speed": 0.62}})
    A.append({"id": "flow_b", "character": "toon_ml_visitor_m3", "at": P(-10.0, 0, -1.0), "shown": show,
              "crowd": {"count": 5, "area": [2.4, 1.4], "spacing": 1.0, "start_spread": 2.0,
                        "characters": ["toon_ml_visitor_m3", "toon_ml_visitor_m4", "toon_ml_visitor_w4", "toon_ml_visitor_w2"]},
              "route": {"via": [P(8.0, 0, -1.6)], "gait": "walk", "speed": 0.55}})
    return A


def hook():
    """Line 1: the grand wide down through the light into the hall, then the close-up on the glass."""
    shots = [
        {"name": "h_crane", "duration": "fit", "look": SALON,
         "camera": {"from": cam((3.6, 9.0, 6.5), (0.0, 1.2, -7.4), 20, dof={"strength": 0.18}),
                    "to": cam((3.3, 2.3, -4.6), (0.1, 1.9, -7.2), 28, dof={"strength": 0.18}), "ease": "in_out"}},
        {"name": "h_glass", "duration": "fit", "look": SALON,
         # Close on the glass: her face behind the pane on the right, his three-quarter face on the left as he taps it.
         "hold": 0.55,
         "camera": {"from": cam((1.3, 1.98, -5.3), (-0.55, 1.86, -7.1), 29, dof={"strength": 0.22}),
                    "to": cam((1.08, 1.95, -5.55), (-0.55, 1.86, -7.1), 32, dof={"strength": 0.22}), "ease": "in_out"}},
    ]
    gag = {"id": "salon", "script": "gags/salon_carre.gd", "t": 0, "at": P(0, 0, 0),
           "params": {"mona": "hung", "peruggia": "peruggia", "glass_in": W("l01a", "case", -0.05),
                      "tap": W("l01b", "out", -0.02), "sun": [18, 56], "shafts": 0.12, "stool": [-0.74, -6.98],
                      "lift": {"actor": "peruggia_lift", "start": {"shot": "h_lift"}, "off": W("l04", "off")}},
           "shown": [[0.0, {"shot": "q_walk"}], [{"shot": "h_lift"}, {"shot": "s_landing"}]]}
    lines = {"l01a": "h_crane", "l01b": "h_glass"}
    return shots, [gag], lines


def gallery_lift():
    shots = [
        {"name": "h_lift", "duration": "fit", "look": SALON_MONDAY,
         "camera": {"from": cam((2.1, 2.5, -3.8), (-0.18, 1.91, -7.1), 25, dof={"strength": 0.14}),
                    "to": cam((1.55, 2.23, -4.48), (-0.52, 1.85, -7.2), 26, dof={"strength": 0.16}),
                    "ease": "in_out"}},
        {"name": "h_pegs", "duration": "fit", "look": SALON_MONDAY, "hold": 0.55,
         "camera": {"from": cam((0.77, 2.32, -3.88), (0.04, 1.90, -7.47), 54),
                    "to": cam((0.68, 2.25, -3.97), (0.04, 1.90, -7.47), 57), "ease": "in_out"}},
    ]
    actor = {"id": "peruggia_lift", "character": "toon_ml_peruggia_cap", "at": P(-0.76, 0.475, -6.98),
             "keep_y": True, "facing": P(3.0, 0.475, -8.3), "action": "idle",
             "shown": [[{"shot": "h_lift"}, {"shot": "s_landing"}]],
             "cues": [{"t": {"shot": "h_lift"}, "expression": "side_eye"},
                      {"t": W("l04", "lift"), "expression": "effort"},
                      {"t": W("l04_pegs", "pegs"), "expression": "determined"}]}
    return shots, actor


def gallery_discovery(salon):
    start = {"shot": "h_discovery"}
    assumption = {"shot": "h_assumption"}
    end = {"shot": "q_shutdown"}
    shown = [[start, end]]
    salon["shown"].extend(shown)
    salon["params"]["discovery"] = {
        "start": start, "notice": W("l09a", "day", -0.27), "guard": W("l09b", "photographed", -0.31),
    }
    shots = [
        {"name": "h_discovery", "duration": "fit", "look": SALON,
         "camera": {"from": cam((2.5, 3.55, -0.61), (-0.18, 1.52, -5.85), 24),
                    "to": cam((0.97, 2.38, -2.91), (-0.17, 1.66, -5.85), 23), "ease": "in_out"}},
        {"name": "h_assumption", "duration": "fit", "look": SALON, "hold": 0.32,
         "camera": {"from": cam((-0.07, 1.94, -3.25), (0.73, 1.32, -5.43), 23, dof={"strength": 0.12}),
                    "to": cam((0.18, 1.89, -3.44), (0.90, 1.37, -5.44), 24, dof={"strength": 0.12}),
                    "ease": "in_out"}},
    ]
    actors = [
        {"id": "beroud", "character": "toon_ml_copyist", "at": P(-0.59, 0, -4.31),
         "shown": shown, "facing": P(0.24, 0, -5.08), "action": "idle",
         "cues": [{"t": start, "expression": "thinking"},
                  {"t": W("l09a", "day", -0.25), "expression": "surprised"},
                  {"t": assumption, "expression": "nervous"}]},
        {"id": "discovery_guard", "character": "toon_ml_guard", "at": P(1.10, 0, -5.55),
         "shown": shown, "facing": P(-0.72, 0, -3.74), "action": "idle",
         "cues": [{"t": start, "expression": "neutral"},
                  {"t": W("l09b", "think"), "expression": "side_eye"}]},
    ]
    for i, (character, x, z, destination, speed) in enumerate([
        ("toon_ml_visitor_w1", -2.5, -2.6, 5.4, 0.76),
        ("toon_ml_visitor_m2", -2.8, -2.1, 5.9, 0.82),
        ("toon_ml_visitor_w2", 5.0, -6.12, -3.2, 0.70),
        ("toon_ml_visitor_m3", 5.1, -4.82, -5.3, 0.87),
        ("toon_ml_visitor_w3", 2.2, -0.92, -6.0, 0.69),
        ("toon_ml_visitor_m4", -6.2, -4.1, -4.2, 0.66),
    ]):
        actors.append({"id": f"discovery_visitor_{i}", "character": character, "at": P(x, 0, z), "shown": shown,
                       "route": {"via": [P(destination, 0, z)], "start": start, "speed": speed}})
    return shots, actors, {"l09a": "h_discovery", "l09b": "h_assumption"}


# --- line 2: the Quai du Louvre -----------------------------------------------------------------------------------

Q = (0.0, 0.0, 6000.0)      # the quay set's origin (far from the gallery so neither sees the other)


def QP(x, y, z):
    return P(Q[0] + x, Q[1] + y, Q[2] + z)


def qcam(at, look, mm, **kw):
    return {"at": QP(*at), "look_at": QP(*look), "lens_mm": mm, **kw}


QUAY = {
    "base": "toon_bright", "time": "10:30",
    "sun": {"elevation": 42, "azimuth": 160, "color": "#ffe2b4", "energy": 1.65, "shadows": True},
    "sky": {"panorama": "incoming/polyhaven_monalisa/hdris/kloofendal_48d_partly_cloudy_puresky_4k.hdr",
            "panorama_energy": 1.0, "panorama_yaw": 40},
    "ambient": {"color": "#ffe8cc", "energy": 0.8, "sky": 0.4},
    "fog": {"begin": 160, "end": 3000, "curve": 1.1, "volumetric": 0.0, "color": "#e4dccf"},
    "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.03, "threshold": 1.3},
    "ssao": True,
    "grade": {"contrast": 1.1, "saturation": 1.32, "vignette": 0.12, "grain": 0.0},
}
QUAY_PAVEMENT = 0.14  # Raised stone pavements in gags/quai.gd.
QUAY_DAWN = {
    **QUAY, "time": "07:00",
    "sun": {**QUAY["sun"], "elevation": 15, "azimuth": 125, "color": "#ffd39b"},
    "ambient": {**QUAY["ambient"], "color": "#ffecd7", "energy": 0.9},
}


def quay_sequence():
    shots = [
        # A crane from high over the road down to him walking along the Louvre's arcade; pigeons burst up on his name.
        {"name": "q_walk", "duration": "fit", "look": QUAY,
         "camera": {"from": qcam((10.0, 10.5, -2.0), (-2.0, 3.0, -15.0), 22, far=6000),
                    "to": qcam((4.0, 1.79, -9.4), (-0.4, 1.54, -13.6), 40, far=6000, dof={"strength": 0.15}),
                    "ease": "in_out"}},
        # The Guichets: the guard swings the iron gate shut beside the plaque.
        {"name": "q_gate", "duration": "fit", "look": QUAY, "hold": 0.25,
         "camera": {"from": qcam((-10.1, 1.95, -9.0), (-11.35, 2.8, -16.0), 20, far=6000, dof={"strength": 0.12}),
                    "to": qcam((-9.65, 1.85, -9.6), (-11.35, 2.65, -16.0), 20, far=6000, dof={"strength": 0.12}),
                    "ease": "in_out"}},
        # Dolly alongside the queue as Peruggia falls into step and passes the lodge.
        {"name": "q_service", "duration": "fit", "look": QUAY_DAWN, "hold": 0.35,
         "camera": {"from": qcam((24.7, 2.1, -9.1), (20.8, 1.9, -14.1), 21, far=6000),
                    "to": qcam((23.55, 1.8, -10.1), (21.0, 1.65, -14.1), 22, far=6000),
                    "ease": "in_out"}},
    ]
    show = [[{"shot": "q_walk"}, {"shot": "q_service"}]]
    service = {"shot": "q_service"}
    gag = {"id": "quai", "script": "gags/quai.gd", "t": 0, "at": QP(0, 0, 0),
           "shown": [[{"shot": "q_walk"}, {"shot": "h_lift"}]],
           "params": {"pigeons": [-0.4, -13.0], "lift": W("l02a", "Peruggia", -0.25),
                      "gate": {"close": W("l02b", "Louvre", -0.3)}, "notice": True,
                      "service": service,
                      "fiacres": [[-16.8, 0, 3.2, 0.0], [21.2, 1, 2.8, 0.4], [-80.0, 0, 3.0, 0.7], [60.0, 1, 3.4, 0.2]]}}
    A = []
    pavement = QUAY_PAVEMENT
    A.append({"id": "peruggia_q", "character": "toon_ml_peruggia_cap", "at": QP(-3.6, pavement, -13.6), "shown": show,
              "facing": 90, "route": {"via": [QP(9.0, pavement, -13.4)], "gait": "walk", "speed": 0.95, "start": {"shot": "q_walk"}},
              "cues": [{"t": 0.0, "expression": "smug"},
                       {"t": W("l02a", "Peruggia", 0.2), "expression": "grin"},
                       {"t": W("l02a", "handyman"), "expression": "scheming"}]})
    A.append({"id": "guard_q", "character": "toon_ml_guard", "at": QP(-10.9, pavement, -15.3), "shown": show,
              "facing": QP(-11.6, pavement, -16.1), "action": "idle_formal",
              "cues": [{"t": W("l02b", "on", 0.0), "action": "push"}, {"t": W("l02b", "closed", 0.3), "action": "idle_formal"}]})
    walkers = [
        ("q_w1", "toon_ml_visitor_w1", 14.0, -20.0, -13.9, 0.85),
        ("q_m1", "toon_ml_visitor_m2", 16.0, -20.0, -14.6, 0.95),
        ("q_m2", "toon_ml_visitor_m1", -14.0, 20.0, -14.2, 0.9),
        ("q_w2", "toon_ml_visitor_w3", -34.0, 20.0, -13.7, 0.8),
        ("q_c1", "toon_ml_child", -33.0, 20.0, -13.2, 0.85),
        ("q_far1", "toon_ml_visitor_m3", 20.0, -20.0, 4.6, 0.8),
        ("q_far2", "toon_ml_visitor_w2", -20.0, 20.0, 5.2, 0.75),
        ("q_far3", "toon_ml_visitor_m4", 8.0, -20.0, 3.8, 0.9),
        ("q_wk1", "toon_ml_worker_b", -12.0, 20.0, -12.8, 1.0),
    ]
    for aid, ch, x_from, x_to, z, speed in walkers:
        A.append({"id": aid, "character": ch, "at": QP(x_from, pavement, z), "shown": show,
                  "route": {"via": [QP(x_to, pavement, z)], "gait": "walk", "speed": speed}})
    for aid, ch, x, z in [("q_book", "toon_ml_visitor_m3", 2.5, 7.3),
                           ("q_book2", "toon_ml_visitor_w4", -6.0, 7.2)]:
        A.append({"id": aid, "character": ch, "at": QP(x, pavement, z), "facing": QP(x, 1.2, 9.0),
                  "action": "idle", "shown": show})
    crew_show = [[service, {"shot": "h_lift"}]]
    # The first two men turn into the doorway. Peruggia joins the same line from the curb.
    for aid, ch, start, corner, end, speed in [
        ("q_ladder", "toon_ml_worker_a", (21.0, -13.8), (20.9, -14.4), (20.65, -18.7), 1.24),
        ("q_bucket", "toon_ml_worker_c", (20.0, -13.2), (21.0, -14.35), (21.3, -18.2), 1.22),
        ("q_entry", "toon_ml_peruggia_cap", (18.95, -12.55), (20.8, -13.9), (20.98, -17.6), 1.23),
        ("q_tail", "toon_ml_worker_a", (17.7, -13.1), (20.7, -13.82), (21.0, -16.2), 1.02),
    ]:
        route = {"via": [QP(corner[0], pavement, corner[1]), QP(end[0], pavement, end[1])],
                 "gait": "walk", "speed": speed, "start": service}
        actor = {"id": aid, "character": ch, "at": QP(start[0], pavement, start[1]),
                 "shown": crew_show, "route": route}
        if aid == "q_entry":
            actor["cues"] = [{"t": service, "expression": "neutral"},
                             {"t": W("l03", "smock"), "expression": "scheming"}]
        A.append(actor)
    A.append({"id": "q_porter", "character": "toon_ml_worker_b", "at": QP(22.88, pavement, -15.36),
              "facing": QP(20.9, pavement, -12.4), "action": "idle", "shown": crew_show,
              "cues": [{"t": service, "expression": "sleepy"}, {"t": W("l03", "workers"), "expression": "surprised"},
                       {"t": W("l03", "same"), "expression": "sleepy"}]})
    lines = {"l02a": "q_walk", "l02b": "q_gate", "l03": "q_service"}
    # The quay is gag geometry. The stage ground sampler only knows about the flat base set.
    return shots, [gag], [{**actor, "keep_y": True} for actor in A], lines


# --- the Visconti stairs ------------------------------------------------------------------------------------------

STAIR_Z = 12000.0
STAIR_LOOK = {
    **SALON_MONDAY,
    "sun": {**SALON_MONDAY["sun"], "energy": 0.18},
    "ambient": {"color": "#f6e9ca", "energy": 0.91, "sky": 0.16},
    "fog": {**SALON["fog"], "begin": 17, "end": 75, "volumetric": 0.017, "anisotropy": 0.32},
    "grade": {**SALON["grade"], "saturation": 1.17, "vignette": 0.11},
}


def SP(x, y, z):
    return P(x, y, STAIR_Z + z)


def stair_camera(at, look, mm, **kw):
    return {"at": SP(*at), "look_at": SP(*look), "lens_mm": mm, **kw}


def stair_sequence():
    start = {"shot": "s_landing"}
    locked = {"shot": "s_locked"}
    knob = {"shot": "s_knob"}
    opens = {"shot": "s_opens"}
    end = {"shot": "q_escape"}
    shown = [[start, end]]
    shot = {"name": "s_landing", "duration": "fit", "look": STAIR_LOOK, "hold": 0.42,
            "camera": {"from": {"at": SP(1.10, 6.05, -2.70), "look_at": SP(-0.15, 3.42, 2.85), "lens_mm": 18},
                       "to": {"at": SP(0.76, 3.96, 0.20), "look_at": SP(-0.19, 3.50, 3.03), "lens_mm": 25,
                              "dof": {"strength": 0.14}}, "ease": "in_out"}}
    shots = [shot,
        {"name": "s_locked", "duration": "fit", "look": STAIR_LOOK,
         "camera": {"from": stair_camera((0.45, 2.36, -3.44), (2.34, 1.00, -3.09), 19),
                    "to": stair_camera((0.66, 1.94, -3.62), (2.20, 0.92, -4.25), 19), "ease": "in_out"}},
        {"name": "s_knob", "duration": "fit", "look": STAIR_LOOK,
         "camera": {"from": stair_camera((0.76, 1.48, -4.30), (2.28, 1.08, -4.44), 28),
                    "to": stair_camera((0.72, 1.69, -4.08), (2.28, 1.23, -4.48), 24), "ease": "in_out"}},
        {"name": "s_opens", "duration": "fit", "look": STAIR_LOOK,
         "camera": {"from": stair_camera((1.27, 2.12, -2.94), (2.18, 1.10, -4.82), 20),
                    "to": stair_camera((1.20, 1.89, -3.15), (2.17, 1.10, -4.69), 20), "ease": "in_out"}},
    ]
    gag = {"id": "stair", "script": "gags/stair.gd", "t": start, "at": SP(0, 0, 0), "shown": shown,
           "params": {"start": start, "frame": W("l05a", "frame"), "glass": W("l05b", "glass"),
                      "smock": W("l05c", "smock"), "lower": locked, "locked": W("l06", "locked"),
                      "knob": W("l07a", "doorknob"), "approach": W("l07b", "plumber"),
                      "open": W("l07c", "opens"), "nod": W("l08a", "work")}}
    actors = [
        {"id": "stair_peruggia", "character": "toon_ml_peruggia_shirt", "at": SP(-0.48, 2.32, 2.40),
         "facing": SP(0.39, 2.32, 2.29), "keep_y": True, "action": "idle", "shown": [[start, locked]],
         "cues": [{"t": start, "expression": "side_eye"}, {"t": W("l05a", "frame", -0.35), "expression": "effort"},
                  {"t": W("l05b", "glass"), "expression": "determined"},
                  {"t": W("l05c", "smock"), "expression": "scheming"}]},
        {"id": "stair_upper_worker", "character": "toon_ml_worker_b", "at": SP(-1.31, 5.0, 4.75),
         "keep_y": True, "shown": shown,
         "route": {"via": [SP(-4.55, 5.0, 4.75)], "gait": "walk", "speed": 0.91, "start": start}},
        {"id": "stair_carry", "character": "toon_ml_peruggia_shirt", "at": SP(2.28, 0.31, -2.89),
         "keep_y": True, "shown": [[locked, end]],
         "route": {"via": [SP(2.30, 0.0, -3.74), SP(2.32, 0.0, -4.37)], "gait": "walk_carry",
                   "start": locked, "arrive": W("l06", "locked", -0.26),
                   "then_facing": SP(2.05, 0.0, -4.68)},
         "cues": [{"t": locked, "expression": "determined"},
                  {"t": W("l06", "locked"), "expression": "nervous"},
                  {"t": knob, "expression": "effort"},
                  {"t": W("l07b", "plumber"), "expression": "surprised"},
                  {"t": W("l07c", "opens"), "expression": "neutral"},
                  {"t": W("l08a", "thinks"), "expression": "grin"}]},
        {"id": "stair_plumber", "character": "toon_ml_plumber", "at": SP(3.08, 0.0, -7.55),
         "keep_y": True, "shown": [[locked, end]],
         "route": {"via": [SP(1.87, 0.0, -5.34)], "gait": "walk_carry",
                   "start": W("l07a", "doorknob", -0.2), "arrive": W("l07c", "opens", -0.34),
                   "then_facing": SP(2.26, 0.0, -4.38)},
         "cues": [{"t": locked, "expression": "neutral"},
                  {"t": opens, "expression": "side_eye"},
                  {"t": W("l07c", "opens", 0.34), "expression": "grin"}]},
    ]
    lines = {line: "s_landing" for line in ("l05a", "l05b", "l05c")}
    lines.update(l06="s_locked", l07a="s_knob", l07b="s_knob", l07c="s_opens", l08a="s_opens")
    return shots, gag, actors, lines


def quay_escape(quay):
    start = {"shot": "q_escape"}
    end = {"shot": "h_discovery"}
    shown = [[start, end]]
    quay["shown"].extend(shown)
    quay["params"]["escape"] = {"start": start, "lift": W("l08b", "Leonardo", -0.12)}
    quay["params"]["fiacres"].append([104.0, 1, 3.1, 0.52, start])
    shot = {"name": "q_escape", "duration": "fit", "look": QUAY_DAWN, "hold": 0.35,
            "camera": {"from": qcam((23.8, 8.3, -5.8), (9.2, 2.4, -14.8), 24, far=6000),
                       "to": qcam((14.05, 3.40, -9.7), (8.40, 1.27, -13.65), 31, far=6000),
                       "ease": "in_out"}}
    parcel = {"id": "escape_parcel", "script": "gags/stair.gd", "t": start, "at": QP(0, 0, 0),
              "shown": shown, "params": {"carrier": "peruggia_escape"}}
    pavement = QUAY_PAVEMENT
    actors = [
        {"id": "peruggia_escape", "character": "toon_ml_peruggia_shirt", "at": QP(11.55, pavement, -13.56),
         "shown": shown, "keep_y": True,
         "route": {"via": [QP(6.91, pavement, -13.49)], "gait": "walk_carry", "start": start, "speed": 1.12},
         "cues": [{"t": start, "expression": "neutral"}, {"t": W("l08b", "Leonardo"), "expression": "smug"}]},
    ]
    for i, (character, x, z, destination, speed) in enumerate([
        ("toon_ml_visitor_w2", 4.2, -12.89, 17.0, 0.89),
        ("toon_ml_visitor_m2", 3.2, -13.02, 18.0, 0.91),
        ("toon_ml_visitor_w1", 17.5, -14.22, -2.0, 0.82),
        ("toon_ml_worker_c", 20.8, -14.6, 7.0, 1.03),
        ("toon_ml_visitor_m4", 20.8, 4.93, 3.0, 0.78),
        ("toon_ml_visitor_w3", 8.4, 4.08, 21.0, 0.80),
    ]):
        actors.append({"id": f"escape_passer_{i}", "character": character, "at": QP(x, pavement, z),
                       "shown": shown, "keep_y": True,
                       "route": {"via": [QP(destination, pavement, z)], "start": start, "speed": speed}})
    return shot, parcel, actors


def reopen_sequence(quay, salon):
    shutdown = {"shot": "q_shutdown"}
    queue = {"shot": "q_queue"}
    wall = {"shot": "h_empty_wall"}
    end = {"shot": "r_arrest"}
    quay["shown"].append([shutdown, wall])
    quay["params"]["crisis"] = {"start": shutdown, "close": W("l10b", "shuts"), "reopen": queue}
    salon["shown"].append([wall, end])
    salon["params"]["discovery"]["end"] = shutdown
    shots = [
        {"name": "q_shutdown", "duration": "fit", "look": QUAY, "hold": 0.24,
         "camera": {"from": qcam((-6.9, 2.70, -8.5), (-12.2, 1.95, -15.7), 23, far=6000),
                    "to": qcam((-9.9, 2.10, -12.02), (-12.12, 1.80, -15.85), 23, far=6000),
                    "ease": "in_out"}},
        {"name": "q_queue", "duration": "fit", "look": QUAY,
         "camera": {"from": qcam((8.9, 5.6, -9.4), (-9.9, 1.64, -14.2), 24, far=6000),
                    "to": qcam((14.0, 12.5, -4.7), (-8.1, 2.55, -14.1), 23, far=6000),
                    "ease": "in_out"}},
        {"name": "h_empty_wall", "duration": "fit", "look": SALON, "hold": 0.43,
         "camera": {"from": cam((0.54, 2.32, -2.94), (0.03, 1.90, -7.35), 29),
                    "to": cam((0.14, 2.44, -4.97), (0.02, 1.99, -7.45), 28), "ease": "in_out"}},
    ]
    actors = []
    panic = [[shutdown, queue]]
    pavement = QUAY_PAVEMENT
    for i, (character, x, z, dest_x, dest_z, gait, speed) in enumerate([
        ("toon_ml_guard", -9.2, -13.86, -12.6, -15.2, "jog", 1.88),
        ("toon_ml_guard", -8.3, -13.15, -10.7, -15.1, "jog", 1.84),
        ("toon_ml_visitor_m4", -14.9, -13.14, -10.0, -13.14, "walk", 1.28),
        ("toon_ml_visitor_w4", -16.2, -12.78, -8.0, -12.8, "walk", 1.21),
        ("toon_ml_visitor_m3", -6.6, -12.69, -11.0, -13.21, "walk", 1.10),
        ("toon_ml_visitor_w1", -19.0, -14.5, -13.6, -14.1, "walk", 1.12),
    ]):
        actors.append({"id": f"shutdown_{i}", "character": character, "at": QP(x, pavement, z),
                       "shown": panic, "keep_y": True,
                       "route": {"via": [QP(dest_x, pavement, dest_z)], "start": shutdown, "gait": gait, "speed": speed}})
    visitors = ("toon_ml_visitor_w1", "toon_ml_visitor_m2", "toon_ml_visitor_w4",
                "toon_ml_visitor_m3", "toon_ml_visitor_w2", "toon_ml_visitor_m1", "toon_ml_child")
    for row in range(3):
        for i in range(19):
            x = -11.35 + i * 1.1 + row * 0.36 + ((i * 7 + row * 3) % 9 - 4) * 0.041
            z = -14.66 + row * 0.88 + ((i * 5 + row) % 7 - 3) * 0.042
            actors.append({"id": f"queue_{row}_{i}", "character": visitors[(row * 2 + i * 3) % len(visitors)],
                           "at": QP(x, pavement, z), "facing": 270, "shown": [[queue, wall]], "keep_y": True,
                           "route": {"via": [QP(x - 0.8, pavement, z)], "start": {"shot": "q_queue", "offset": (i % 5) * 0.11},
                                     "gait": "walk", "speed": 0.43 + (i % 3) * 0.04, "then_facing": 270}})
    for i, (x, z) in enumerate([(-1.01, -5.43), (1.08, -5.59), (-1.61, -4.80), (1.68, -4.57),
                                (-1.02, -3.94), (1.06, -3.87), (-2.26, -4.26), (2.18, -4.15)]):
        actors.append({"id": f"wall_visitor_{i}", "character": visitors[i % len(visitors)], "at": P(x, 0, z),
                       "shown": [[wall, end]], "facing": P(0, 2.1, -7.5), "action": "idle_formal"})
    return shots, actors, {"l10a": "q_shutdown", "l10b": "q_shutdown", "l11_1": "q_queue", "l11_2": "h_empty_wall"}


def rue_gros():
    start = {"shot": "r_arrest"}
    shown = [[start, {"shot": "m_picasso"}]]

    def rp(x, y, z):
        return P(x, y, 18000.0 + z)

    look = {**QUAY, "time": "19:15",
            "sun": {**QUAY["sun"], "elevation": 11, "azimuth": 113, "color": "#ffd9a8", "energy": 1.35},
            "ambient": {**QUAY["ambient"], "color": "#e1e8ed", "energy": 0.88}}
    shot = {"name": "r_arrest", "duration": "fit", "look": look, "hold": 0.45,
            "camera": {"from": {"at": rp(1.61, 3.91, 5.00), "look_at": rp(-0.05, 2.13, -0.47), "lens_mm": 26},
                       "to": {"at": rp(0.48, 2.22, 4.17), "look_at": rp(0.15, 1.31, 0.41), "lens_mm": 26},
                       "ease": "in_out"}}
    gag = {"id": "rue_gros", "script": "gags/rue_gros.gd", "t": start, "at": rp(0, 0, 0), "shown": shown,
           "params": {"poet": W("l12a", "poet")}}
    actors = []
    for name, character, x, z, ex, ez, speed, expression in [
        ("apollinaire", "toon_ml_apollinaire", 0.04, -1.14, 0.02, 1.86, 1.24, "nervous"),
        ("arrest_robert", "toon_ml_inspector", 0.62, -0.81, 0.72, 1.96, 1.19, "deadpan"),
        ("arrest_coste", "toon_ml_visitor_m4", -0.65, -1.67, -0.76, 1.91, 1.22, "deadpan"),
        ("arrest_passer", "toon_ml_visitor_w4", 2.82, 1.74, -2.7, 1.74, 0.83, "side_eye"),
    ]:
        actors.append({"id": name, "character": character, "at": rp(x, 0, z), "keep_y": True, "shown": shown,
                       "route": {"via": [rp(ex, 0, ez)], "start": start, "speed": speed},
                       "cues": [{"t": start, "expression": expression}]})
    actors.append({"id": "arrest_concierge", "character": "toon_ml_visitor_w2", "at": rp(-0.51, 0, -3.21),
                   "facing": rp(0.04, 1.30, 0.42), "keep_y": True, "shown": shown, "action": "idle",
                   "cues": [{"t": start, "expression": "side_eye"}]})
    return shot, gag, actors


def magistrate():
    start = {"shot": "m_picasso"}
    shown = [[start, {"shot": "e_thumbprint"}]]

    def mp(x, y, z):
        return P(x, y, 24000.0 + z)

    look = {**SALON, "ambient": {"color": "#f5eada", "energy": 0.96, "sky": 0.22},
            "fog": {**SALON["fog"], "volumetric": 0.015, "color": "#dec9ae"}}
    shot = {"name": "m_picasso", "duration": "fit", "look": look, "hold": 0.5,
            "camera": {"from": {"at": mp(1.31, 2.25, -3.36), "look_at": mp(-0.17, 1.22, 0.24), "lens_mm": 25},
                       "to": {"at": mp(1.06, 1.87, -2.80), "look_at": mp(-0.17, 1.13, 0.34), "lens_mm": 26,
                              "dof": {"strength": 0.14}},
                       "ease": "in_out"}}
    gag = {"id": "magistrate", "script": "gags/magistrate.gd", "t": start, "at": mp(0, 0, 0), "shown": shown,
           "params": {"question": W("l12b", "question"), "recognition": W("l12b", "Picasso")}}
    actors = [
        {"id": "picasso", "character": "toon_ml_picasso", "at": mp(0.10, 0, 0.95), "shown": shown,
         "keep_y": True, "facing": 180, "action": "sit",
         "cues": [{"t": start, "expression": "thinking"}, {"t": W("l12b", "Picasso"), "expression": "nervous"}]},
        {"id": "drioux", "character": "toon_ml_drioux", "at": mp(-0.23, 0, -1.00), "shown": shown,
         "keep_y": True, "facing": 0, "action": "sit",
         "cues": [{"t": start, "expression": "thinking"}, {"t": W("l12b", "question"), "expression": "deadpan"}]},
        {"id": "magistrate_clerk", "character": "toon_ml_visitor_m2", "at": mp(-2.2, 0, 3.34), "shown": shown,
         "keep_y": True, "route": {"via": [mp(2.85, 0, 3.34)], "start": start, "speed": 1.06}},
        {"id": "magistrate_assistant", "character": "toon_ml_worker_b", "at": mp(2.34, 0, 3.91), "shown": shown,
         "keep_y": True, "facing": mp(2.0, 0, 4.69), "action": "idle_formal"},
    ]
    return shot, gag, actors


def evidence_room():
    start = {"shot": "e_thumbprint"}
    shown = [[start, {"shot": "p_questioned"}]]

    def ep(x, y, z):
        return P(x, y, 30000.0 + z)

    look = {**SALON, "ambient": {"color": "#e4eddf", "energy": 0.85, "sky": 0.28},
            "fog": {**SALON["fog"], "begin": 14, "end": 85, "volumetric": 0.019, "color": "#e7d9bb"}}
    shot = {"name": "e_thumbprint", "duration": "fit", "look": look, "hold": 0.42,
            "camera": {"from": {"at": ep(0.68, 2.17, 2.39), "look_at": ep(0.02, 1.01, -0.22), "lens_mm": 23},
                       "to": {"at": ep(0.10, 1.53, 0.57), "look_at": ep(0.04, 0.78, 0.085), "lens_mm": 27},
                       "ease": "in_out", "end": W("l13b", "left", -0.04)}}
    gag = {"id": "evidence", "script": "gags/evidence.gd", "t": start, "at": ep(0, 0, 0), "shown": shown,
           "params": {"print": W("l13a", "thumbprint"), "left": W("l13b", "left"), "file": W("l13c", "file")}}
    actors = [
        {"id": "evidence_examiner", "character": "toon_ml_inspector", "at": ep(-0.36, 0, -0.88),
         "shown": shown, "keep_y": True, "facing": ep(-0.05, 0, 0.04), "action": "idle",
         "cues": [{"t": start, "expression": "thinking"}, {"t": W("l13a", "thumbprint"), "expression": "side_eye"}]},
        {"id": "evidence_clerk", "character": "toon_ml_visitor_m2", "at": ep(0.65, 0, -0.81),
         "shown": shown, "keep_y": True, "facing": ep(0.23, 0, -0.13), "action": "idle"},
        {"id": "evidence_runner", "character": "toon_ml_worker_b", "at": ep(-1.48, 0, -3.45),
         "shown": shown, "keep_y": True,
         "route": {"via": [ep(2.65, 0, -3.22)], "start": start, "speed": 1.09}},
    ]
    return shot, gag, actors


def peruggia_room():
    start = {"shot": "p_questioned"}
    shown = [[start, {"shot": "p_night"}]]
    question = W("l14a", "question")
    leave = W("l14c", "leave")

    def pp(x, y, z):
        return P(x, y, 36000.0 + z)

    look = {**SALON, "ambient": {"color": "#f5e3c6", "energy": 0.82, "sky": 0.25},
            "fog": {**SALON["fog"], "volumetric": 0.018, "color": "#e9dbac"}}
    shot = {
        "name": "p_questioned", "duration": "fit", "hold": 0.75, "look": look,
        "camera": {
            "from": {"at": pp(0.91, 1.98, 2.33), "look_at": pp(-0.08, 1.15, -0.52), "lens_mm": 22},
            "to": {"at": pp(-0.93, 1.44, -1.63), "look_at": pp(-0.80, 1.16, -3.67), "lens_mm": 43,
                   "dof": {"strength": 0.22}},
            "ease": "in_out", "start": W("l14a", "question", -0.07), "end": W("l14c", "leave", 0.39),
        },
    }
    gag = {"id": "peruggia_lodging", "script": "gags/room.gd", "t": start, "at": pp(0, 0, 0), "shown": shown,
           "params": {"question": question, "leave": leave}}
    actors = [
        {"id": "room_peruggia", "character": "toon_ml_peruggia_shirt", "at": pp(-0.60, 0, 0.21),
         "shown": shown, "keep_y": True, "action": "idle", "facing": pp(0.70, 0, 0.25),
         "cues": [{"t": start, "expression": "nervous"}, {"t": question, "expression": "side_eye"},
                  {"t": leave, "expression": "neutral"}]},
        {"id": "room_inspector", "character": "toon_ml_inspector", "at": pp(0.52, 0, -0.54),
         "shown": shown, "keep_y": True, "action": "idle", "facing": pp(-0.27, 0, 0.87),
         "route": {"via": [pp(0.81, 0, -2.68), pp(0.83, 0, -3.57)], "start": W("l14c", "leave", -0.49),
                   "speed": 1.55},
         "cues": [{"t": start, "expression": "thinking"}, {"t": question, "expression": "deadpan"}]},
        {"id": "room_neighbor", "character": "toon_ml_worker_b", "at": pp(0.72, 0, -3.90),
         "shown": shown, "keep_y": True,
         "route": {"via": [pp(0.72, 0, -2.86), pp(1.18, 0, -2.78)], "start": start, "speed": 0.94}},
    ]
    return shot, gag, actors


def peruggia_room_night():
    start = {"shot": "p_night"}
    letter = {"shot": "p_letter"}
    shown = [[start, {"shot": "f_florence"}]]
    trunk = W("l15b", "trunk")
    signature = W("l16b", "Leonard")

    def pp(x, y, z):
        return P(x, y, 36000.0 + z)

    def frame(at, aim, lens, dof):
        return {"at": pp(*at), "look_at": pp(*aim), "lens_mm": lens, "dof": {"strength": dof}}

    look = {
        "base": "toon_drama", "time": "22:30",
        "ambient": {"color": "#9daed0", "energy": 0.37, "sky": 0.12},
        "fog": {"begin": 18, "end": 60, "curve": 1.1, "volumetric": 0.018, "color": "#9ba5b8"},
        "grade": {"contrast": 1.04, "saturation": 1.05, "vignette": 0.16, "grain": 0.0},
        "glow": {"enabled": True, "intensity": 0.60, "bloom": 0.045, "threshold": 1.1},
        "exposure": 1.08,
    }
    shots = [
        {"name": "p_night", "duration": "fit", "look": look,
         "camera": {"from": frame((0.91, 1.42, 1.97), (-0.50, 0.99, -0.04), 33, 0.18),
                    "to": frame((0.73, 1.31, 1.62), (-0.59, 0.99, -0.15), 35, 0.23), "ease": "in_out"}},
        {"name": "p_trunk", "duration": "fit", "hold": 0.66, "look": look,
         "camera": {"from": frame((0.27, 2.24, 0.04), (-1.36, 1.84, -0.85), 46, 0.14),
                    "to": frame((0.18, 2.04, 1.61), (-0.61, 0.38, 0.66), 34, 0.14),
                    "ease": "in_out", "start": W("l15b", "years", 0.15),
                    "end": W("l15b", "trunk", -0.22)}},
        {"name": "p_letter", "duration": "fit", "hold": 0.55, "look": look,
         "camera": {"from": frame((0.05, 1.94, 1.36), (0.57, 0.99, -0.10), 35, 0.17),
                    "to": frame((0.39, 1.41, 0.62), (0.54, 0.80, -0.006), 53, 0.22),
                    "ease": "in_out", "end": W("l16b", "Leonard", 0.27)}},
    ]
    gags = [
        {"id": "peruggia_lodging_night", "script": "gags/room.gd", "t": start, "shown": shown, "at": pp(0, 0, 0),
         "params": {"mode": "night", "trunk": trunk, "letter": letter, "signature": signature}},
        {"id": "lodging_calendar", "script": "library:display", "t": start, "shown": shown,
         "at": pp(-1.378, 1.52, -0.85), "face": pp(0, 1.52, -0.85),
         "params": {"kind": "calendar", "size": 0.78, "header": "PARIS", "header_color": "#624033",
                    "pages": ["1911", "1912", "1913"],
                    "flips": {"from": {"shot": "p_trunk"}, "land": W("l15b", "years")}}},
    ]
    actors = [
        {"id": "room_keeper", "character": "toon_ml_peruggia_shirt", "at": pp(-0.68, 0.10, -0.36),
         "facing": pp(-0.32, 0, 0.64), "shown": [[start, letter]], "keep_y": True, "action": "sit",
         "cues": [{"t": start, "expression": "thinking"}, {"t": W("l15a", "sell"), "expression": "sad"},
                  {"t": trunk, "expression": "deadpan"}]},
        {"id": "room_writer", "character": "toon_ml_peruggia_shirt", "at": pp(0.55, 0, -0.38),
         "facing": pp(0.39, 0, 0.27), "shown": [[letter, {"shot": "f_florence"}]], "keep_y": True, "action": "sit",
         "cues": [{"t": letter, "expression": "thinking"}, {"t": signature, "expression": "determined"}]},
    ]
    return shots, gags, actors


def florence_skyline():
    start = {"shot": "f_florence"}

    def fp(x, y, z):
        return P(x, y, 42000.0 + z)

    look = {
        **SALON, "time": "15:35",
        "sun": {"elevation": 31, "azimuth": 34, "color": "#ffe4b8", "energy": 1.31,
                "shadows": True, "visible": False},
        "ambient": {"color": "#e4edec", "energy": 0.81, "sky": 0.25},
        "grade": {"contrast": 1.05, "saturation": 1.14, "vignette": 0.10, "grain": 0.0},
    }
    shot = {"name": "f_florence", "duration": "fit", "hold": 0.37, "dissolve_in": 0.24, "look": look,
            "camera": {"from": {"at": fp(-0.24, 1.84, 5.23), "look_at": fp(-0.12, 2.20, -34.0), "lens_mm": 27},
                       "to": {"at": fp(0.28, 2.83, 4.69), "look_at": fp(0.18, 2.62, -34.0), "lens_mm": 27},
                       "ease": "in_out"}}
    gag = {"id": "florence_skyline", "script": "gags/florence.gd", "t": start, "at": fp(0, 0, 0),
           "shown": [[start, {"shot": "f_geri"}]], "params": {"italy": W("l17a", "Italy")}}
    return shot, gag


def geri_shop():
    start = {"shot": "f_geri"}
    shown = [[start, {"shot": "i_arrival"}]]
    price = W("l17b", "million")

    def shop(x, y, z):
        return P(x, y, 48000.0 + z)

    look = {
        **SALON, "time": "15:10",
        "ambient": {"color": "#fff0d4", "energy": 0.87, "sky": 0.25},
        "fog": {**SALON["fog"], "volumetric": 0.017, "color": "#e4cdae"},
    }
    shot = {"name": "f_geri", "duration": "fit", "hold": 0.57, "look": look,
            "camera": {
                "from": {"at": shop(1.18, 1.86, 2.63), "look_at": shop(-0.19, 1.09, -0.30), "lens_mm": 27},
                "to": {"at": shop(0.52, 1.75, 2.06), "look_at": shop(-0.26, 1.01, -0.29), "lens_mm": 26,
                       "dof": {"strength": 0.15}},
                "ease": "in_out", "end": W("l17b", "lire", 0.16),
            }}
    gag = {"id": "geri_dealer", "script": "gags/geri_shop.gd", "t": start, "shown": shown,
           "at": shop(0, 0, 0), "params": {"price": price}}
    actors = [
        {"id": "geri_counter", "character": "toon_ml_geri", "at": shop(0.23, 0, -0.65), "shown": shown,
         "keep_y": True, "action": "sit", "facing": shop(-0.29, 0, 0.52),
         "cues": [{"t": start, "expression": "thinking"}, {"t": price, "expression": "surprised"}]},
        {"id": "geri_peruggia", "character": "toon_ml_peruggia_shirt", "at": shop(-1.01, 0, -0.26), "shown": shown,
         "keep_y": True, "action": "idle", "facing": shop(0.24, 0, -0.24),
         "cues": [{"t": start, "expression": "neutral"}, {"t": price, "expression": "determined"}]},
        {"id": "geri_assistant", "character": "toon_ml_worker_b", "at": shop(-1.45, 0, -2.68), "shown": shown,
         "keep_y": True, "route": {"via": [shop(1.84, 0, -2.68)], "start": start, "speed": 0.87}},
        {"id": "geri_browser", "character": "toon_ml_visitor_w3", "at": shop(1.94, 0, -3.08), "shown": shown,
         "keep_y": True, "action": "idle", "facing": shop(2.48, 0, -3.68),
         "cues": [{"t": start, "expression": "thinking"}]},
    ]
    return shot, gag, actors


def tripoli_arrival():
    start = {"shot": "i_arrival"}
    shown = [[start, {"shot": "i_false_bottom"}]]

    def hotel(x, y, z):
        return P(x, y, 53000.0 + z)

    def route(x, speed):
        return {"via": [hotel(x, 0, -1.90), hotel(x, 0.16, -2.10), hotel(x, 0.32, -2.45),
                        hotel(x, 0.48, -2.80), hotel(x, 0.64, -3.15)],
                "start": start, "speed": speed}

    look = {
        **SALON, "time": "15:15",
        "sun": {"elevation": 29, "azimuth": 34, "color": "#ffe7c6", "energy": 1.18,
                "shadows": True, "visible": False},
        "ambient": {"color": "#f5e6d1", "energy": 0.87, "sky": 0.26},
        "fog": {**SALON["fog"], "volumetric": 0.014, "color": "#eed6b4"},
    }
    shot = {"name": "i_arrival", "duration": "fit", "hold": 0.61, "look": look,
            "camera": {"from": {"at": hotel(-1.64, 4.11, 6.70), "look_at": hotel(0.08, 2.37, -0.04), "lens_mm": 24},
                       "to": {"at": hotel(0.46, 2.93, 5.14), "look_at": hotel(0.02, 2.25, -0.62), "lens_mm": 27,
                              "dof": {"strength": 0.11}},
                       "ease": "in_out"}}
    gag = {"id": "tripoli_entrance", "script": "gags/tripoli_hotel.gd", "t": start, "shown": shown,
           "at": hotel(0, 0, 0), "params": {"director": W("l18", "director")}}
    actors = [
        {"id": "arrival_geri", "character": "toon_ml_geri", "at": hotel(-0.47, 0, 1.29), "shown": shown,
         "keep_y": True, "route": route(-0.47, 1.62)},
        {"id": "arrival_poggi", "character": "toon_ml_poggi", "at": hotel(0.41, 0, 1.89), "shown": shown,
         "keep_y": True, "route": route(0.41, 1.58)},
        {"id": "arrival_passer", "character": "toon_ml_visitor_w1", "at": hotel(1.57, 0, 2.08), "shown": shown,
         "keep_y": True, "route": {"via": [hotel(4.13, 0, 2.08)], "start": start, "speed": 1.08}},
        {"id": "arrival_attendant", "character": "toon_ml_worker_c", "at": hotel(0.79, 0.80, -3.48), "shown": shown,
         "keep_y": True, "facing": hotel(-0.25, 0, -1.08), "action": "idle_formal"},
    ]
    return shot, gag, actors


def room_twenty():
    start = {"shot": "i_false_bottom"}
    reveal = {"shot": "i_silk"}
    arrest = {"shot": "i_knock"}
    end = {"shot": "t_defence"}
    guests = [[start, arrest]]
    bottom = W("l19a", "bottom")
    silk = W("l19b", "is")
    take = W("l20a", "take", 0.15)
    knock = W("l20b", "knock")
    police = W("l20b", "police")

    def room(x, y, z):
        return P(x, y, 58500.0 + z)

    def frame(at, aim, lens, dof):
        return {"at": room(*at), "look_at": room(*aim), "lens_mm": lens, "dof": {"strength": dof}}

    look = {**SALON, "time": "15:15",
            "ambient": {"color": "#f6e6cd", "energy": 0.87, "sky": 0.24},
            "fog": {**SALON["fog"], "volumetric": 0.016, "color": "#ead5bd"}}
    next_day = {**look, "time": "16:00", "ambient": {"color": "#e8e5da", "energy": 0.84, "sky": 0.24}}
    shots = [
        {"name": "i_false_bottom", "duration": "fit", "hold": 0.20, "look": look,
         "camera": {"from": frame((1.21, 2.16, 2.62), (0.02, 1.13, -0.21), 25, 0.13),
                    "to": frame((0.96, 1.97, 1.82), (0.06, 1.00, 0.03), 28, 0.17),
                    "ease": "in_out"}},
        {"name": "i_silk", "duration": "fit", "hold": 0.42, "look": look,
         "camera": {"from": frame((1.17, 2.23, 1.05), (0.07, 0.79, 0.18), 37, 0.20),
                    "to": frame((0.91, 2.00, 0.90), (0.07, 0.76, 0.18), 40, 0.24),
                    "ease": "in_out"}},
        {"name": "i_handoff", "duration": "fit", "hold": 0.57, "look": look,
         "camera": {"from": frame((1.89, 1.87, 1.40), (0.48, 1.06, -0.44), 25, 0.13),
                    "to": frame((1.66, 1.81, 0.55), (0.76, 1.14, -2.00), 26, 0.15),
                    "ease": "in_out"}},
        {"name": "i_knock", "duration": "fit", "hold": 0.64, "look": next_day,
         "camera": {"from": frame((-0.20, 1.67, 0.07), (0.54, 1.27, -2.62), 28, 0.14),
                    "to": frame((0.14, 1.63, -0.16), (0.47, 1.22, -2.83), 26, 0.15),
                    "ease": "in_out"}},
    ]
    gag = {"id": "tripoli_room_20", "script": "gags/room_twenty.gd", "t": start, "shown": [[start, end]],
           "at": room(0, 0, 0), "params": {"bottom": bottom, "silk": silk, "take": take,
                                         "arrest": arrest, "knock": knock, "police": police}}
    actors = [
        {"id": "hotel_peruggia", "character": "toon_ml_peruggia_shirt", "at": room(-0.79, 0, -0.08),
         "shown": guests, "keep_y": True, "action": "idle", "facing": room(0.28, 0, 0.02),
         "cues": [{"t": start, "expression": "scheming"}, {"t": bottom, "expression": "effort"},
                  {"t": reveal, "expression": "thinking"}, {"t": silk, "expression": "smug"},
                  {"t": take, "expression": "neutral"}]},
        {"id": "hotel_geri", "character": "toon_ml_geri", "at": room(0.19, 0, -0.90), "shown": guests,
         "keep_y": True, "action": "idle", "facing": room(0.04, 0, 0.16),
         "route": {"via": [room(0.66, 0, -1.62), room(0.67, 0, -3.46), room(-0.82, 0, -3.72)],
                   "start": W("l20a", "take", -0.16), "speed": 1.65},
         "cues": [{"t": start, "expression": "thinking"}, {"t": silk, "expression": "surprised"}]},
        {"id": "hotel_poggi", "character": "toon_ml_poggi", "at": room(0.80, 0, -0.25), "shown": guests,
         "keep_y": True, "action": "idle", "facing": room(0.12, 0, 0.28),
         "route": {"via": [room(0.77, 0, -1.48), room(0.78, 0, -3.54), room(-0.60, 0, -3.71)],
                   "start": W("l20a", "take", 0.34), "speed": 1.72},
         "cues": [{"t": start, "expression": "thinking"}, {"t": silk, "expression": "surprised"},
                  {"t": take, "expression": "deadpan"}]},
        {"id": "hotel_arrested", "character": "toon_ml_peruggia_shirt", "at": room(-0.12, 0, -1.91),
         "shown": [[arrest, end]], "keep_y": True, "facing": room(0.55, 0, -2.59), "action": "idle",
         "cues": [{"t": arrest, "expression": "neutral"},
                  {"t": police, "expression": "shocked", "facing": room(0.54, 0, -1.30), "turn": 0.28}]},
        {"id": "hotel_officer_lead", "character": "toon_ml_carabiniere", "at": room(0.92, 0, -3.12),
         "shown": [[arrest, end]], "keep_y": True, "facing": room(-0.12, 0, -1.91), "action": "idle_formal",
         "route": {"via": [room(0.92, 0, -2.99)], "start": W("l20b", "police", 0.18), "speed": 0.79}},
        {"id": "hotel_officer_second", "character": "toon_ml_carabiniere", "at": room(0.42, 0, -3.39),
         "shown": [[arrest, end]], "keep_y": True, "facing": room(0.29, 0, -2.10), "action": "idle",
         "cues": [{"t": arrest, "expression": "side_eye"}]},
    ]
    return shots, gag, actors


def coda():
    defence, crossing, cell = ({"shot": name} for name in ("t_defence", "a_crossing", "t_cell"))
    returned, famous, today, loop = ({"shot": name} for name in ("h_return", "h_fame", "m_glass", "m_loop"))
    count = W("l24", "120,000")
    glass = W("l26a", "glass")
    wink = W("l26b", "it")

    def bp(bay, x, y, z):
        return P(x, y, bay + z)

    def frame(bay, at, aim, lens, dof=0.0):
        return {"at": bp(bay, *at), "look_at": bp(bay, *aim), "lens_mm": lens, "dof": {"strength": dof}}

    trial_z, alps_z, cell_z, modern_z = 65000.0, 71000.0, 15000.0, 83000.0
    trial_look = {**SALON, "time": "14:10",
                  "fog": {**SALON["fog"], "volumetric": 0.018, "color": "#d9c3a8"},
                  "ambient": {"color": "#f6e9d5", "energy": 0.88, "sky": 0.25}}
    alps_look = {**SALON, "time": "08:40",
                 "sun": {"elevation": 28, "azimuth": 138, "color": "#ffe6bd", "energy": 1.7,
                         "shadows": True, "visible": False},
                 "ambient": {"color": "#e1ebee", "energy": 1.0, "sky": 0.58},
                 "fog": {**SALON["fog"], "begin": 17, "end": 245, "volumetric": 0.006, "color": "#d9e4ee",
                         "length": 92},
                 "grade": {"contrast": 1.08, "saturation": 1.17, "vignette": 0.11, "grain": 0.0}}
    cell_look = {**trial_look, "ambient": {"color": "#e2e7e1", "energy": 0.62, "sky": 0.24}}
    modern_look = {**SALON, "time": "12:40",
                   "sun": {**SALON["sun"], "energy": 0.22},
                   "ambient": {"color": "#e1e8f1", "energy": 0.88, "sky": 0.26},
                   "fog": {**SALON["fog"], "volumetric": 0.004, "color": "#deebf1"},
                   "grade": {"contrast": 1.08, "saturation": 1.14, "vignette": 0.11, "grain": 0.0}}
    shots = [
        {"name": "t_defence", "duration": "fit", "hold": 0.45, "look": trial_look,
         "camera": {"from": frame(trial_z, (2.95, 4.05, 5.99), (0.00, 1.32, -1.05), 22, 0.10),
                    "to": frame(trial_z, (1.49, 1.91, 2.11), (-0.10, 1.30, 0.07), 29, 0.18),
                    "ease": "in_out"}},
        {"name": "a_crossing", "duration": "fit", "hold": 0.35, "look": alps_look, "dissolve_in": 0.18,
         "camera": {"from": frame(alps_z, (1.43, 5.12, 10.68), (0.32, 3.60, -3.21), 20),
                    "to": frame(alps_z, (3.29, 3.82, 8.20), (1.67, 2.68, -1.60), 21, 0.07),
                    "ease": "in_out"}},
        {"name": "t_cell", "duration": "fit", "hold": 0.49, "look": cell_look,
         "camera": {"from": frame(cell_z, (0.13, 1.82, 2.37), (-0.31, 1.28, -1.53), 24),
                    "to": frame(cell_z, (-0.21, 1.68, 1.47), (-0.28, 1.30, -1.91), 25, 0.11),
                    "ease": "in_out"}},
        {"name": "h_return", "duration": "fit", "hold": 0.51, "look": SALON, "dissolve_in": 0.21,
         "camera": {"from": cam((2.52, 4.36, 6.26), (0.12, 1.94, -5.61), 22),
                    "to": cam((0.27, 1.73, 3.76), (0.0, 1.41, 2.03), 34),
                    "ease": "in_out", "end": W("l24", "120,000", 0.11)}},
        {"name": "h_fame", "duration": "fit", "hold": 0.30, "look": SALON,
         "camera": {"from": cam((-0.44, 2.57, -0.48), (0.02, 1.93, -6.74), 26),
                    "to": cam((2.32, 7.43, 5.11), (0.0, 2.09, -5.48), 23), "ease": "in_out"}},
        {"name": "m_glass", "duration": "fit", "hold": 0.25, "look": modern_look, "dissolve_in": 0.25,
         "camera": {"from": frame(modern_z, (1.25, 3.16, -2.91), (0.04, 2.03, -10.14), 23, 0.12),
                    "to": frame(modern_z, (0.46, 2.22, -7.41), (0.0, 2.04, -10.05), 30, 0.13),
                    "ease": "in_out"}},
        {"name": "m_loop", "duration": "fit", "hold": 0.45, "look": modern_look,
         "camera": {"from": frame(modern_z, (0.39, 2.08, -7.46), (-0.19, 1.94, -10.06), 29, 0.17),
                    "to": frame(modern_z, (0.20, 2.10, -7.84), (-0.20, 1.98, -10.06), 31, 0.17),
                    "ease": "in_out"}},
    ]
    gags = [
        {"id": "florence_assizes", "script": "gags/florence_trial.gd", "at": bp(trial_z, 0, 0, 0),
         "t": defence, "shown": [[defence, crossing]], "params": {"mode": "court", "defence": W("l21b", "Napoleon")}},
        {"id": "journey_alps", "script": "gags/alpine_journey.gd", "at": bp(alps_z, 0, 0, 0),
         "t": crossing, "shown": [[crossing, cell]]},
        {"id": "florence_cell", "script": "gags/florence_trial.gd", "at": bp(cell_z, 0, 0, 0),
         "t": cell, "shown": [[cell, returned]], "params": {"mode": "cell"}},
        {"id": "cell_calendar", "script": "library:display", "at": bp(cell_z, 0.51, 1.19, -2.30),
         "t": cell, "shown": [[cell, returned]],
         "params": {"kind": "calendar", "size": 0.94, "header": "1913–1914", "header_color": "#594f42",
                    "pages": ["DIC.", "GEN.", "FEB.", "MAR.", "APR.", "MAG.", "GIU.", "LUG."],
                    "flips": {"from": cell, "land": W("l23", "months")}}},
        {"id": "salon_1914", "script": "gags/salon_carre.gd", "t": returned, "at": P(0, 0, 0),
         "shown": [[returned, today]], "params": {"mona": "back", "sun": [18, 56], "shafts": 0.13}},
        {"id": "visitor_tally", "script": "gags/louvre_coda.gd", "t": returned, "at": P(0.0, 0, 2.13),
         "shown": [[returned, today]], "params": {"mode": "tally", "count": count}},
        {"id": "salle_des_etats", "script": "gags/louvre_coda.gd", "t": today, "at": bp(modern_z, 0, 0, 0),
         "shown": [[today, 1000.0]], "params": {"mode": "modern", "glass": glass, "wink": wink}},
    ]
    actors = [
        {"id": "trial_peruggia", "character": "toon_ml_peruggia_shirt", "at": bp(trial_z, -0.13, 0, 0.10),
         "shown": [[defence, crossing]], "keep_y": True, "action": "idle", "facing": bp(trial_z, 1.03, 0, 0.37),
         "cues": [{"t": defence, "expression": "thinking"}, {"t": W("l21b", "Napoleon"), "expression": "determined"},
                  {"t": W("l21c", "back"), "expression": "smug"}]},
        {"id": "trial_chair", "character": "toon_ml_visitor_m3", "at": bp(trial_z, 0, 0.54, -5.61),
         "shown": [[defence, crossing]], "keep_y": True, "action": "sit",
         "facing": bp(trial_z, -0.13, 0, 0), "cues": [{"t": defence, "expression": "deadpan"}]},
        {"id": "trial_guard", "character": "toon_ml_carabiniere", "at": bp(trial_z, -1.35, 0, -0.07),
         "shown": [[defence, crossing]], "keep_y": True, "action": "idle_formal",
         "facing": bp(trial_z, -0.74, 0, 1.8)},
        {"id": "leonardo", "character": "toon_ml_leonardo", "at": bp(alps_z, -0.67, 0, 1.22),
         "shown": [[crossing, cell]], "keep_y": True,
         "route": {"start": crossing, "via": [bp(alps_z, 5.0, 0, 1.22)], "speed": 1.32},
         "cues": [{"t": crossing, "expression": "thinking"}, {"t": W("l22", "France"), "expression": "determined"}]},
        {"id": "peruggia_cell", "character": "toon_ml_peruggia_shirt", "at": bp(cell_z, -0.92, 0.08, -0.27),
         "shown": [[cell, returned]], "keep_y": True, "action": "sit", "facing": bp(cell_z, 0.45, 0, 1.26),
         "cues": [{"t": cell, "expression": "deadpan"}, {"t": W("l23", "months"), "expression": "sad"}]},
    ]
    period = ("toon_ml_visitor_w1", "toon_ml_visitor_m2", "toon_ml_visitor_w4", "toon_ml_visitor_m3",
              "toon_ml_visitor_w2", "toon_ml_visitor_m1", "toon_ml_child")
    for row in range(4):
        for i in range(8):
            x = (-5.13 + 0.94 * i) if i < 4 else (2.29 + 0.94 * (i - 4))
            z = -0.28 + row * 1.41
            actors.append({"id": f"trial_gallery_{row}_{i}", "character": period[(row * 3 + i) % len(period)],
                           "at": bp(trial_z, x, 0, z), "shown": [[defence, crossing]], "keep_y": True,
                           "facing": bp(trial_z, -0.13, 1.25, -1.68), "action": "sit"})
    for row in range(6):
        for i in range(11):
            x = (i - 5) * 0.99 + ((row * 3 + i * 7) % 9 - 4) * 0.056
            z = -5.94 + row * 1.00 + ((i * 3 + row * 5) % 7 - 3) * 0.057
            if abs(x) < 0.90 and z > -3.0:
                continue
            actors.append({"id": f"historic_louvre_{row}_{i}", "character": period[(i * 2 + row * 5) % len(period)],
                           "at": P(x, 0, z), "shown": [[returned, today]], "keep_y": True,
                           "route": {"start": {"shot": "h_return", "offset": (i % 7) * 0.23},
                                     "via": [P(x + (0.62 if row % 2 else -0.63), 0, z - 0.39)], "speed": 0.63},
                           "facing": P(0, 1.95, -7.4), "action": "idle"})
    for i, x in enumerate([-3.36, 3.36]):
        actors.append({"id": f"return_guard_{i}", "character": "toon_ml_guard", "at": P(x, 0, -6.11),
                       "shown": [[returned, today]], "keep_y": True,
                       "facing": P(0, 0, -4.42), "action": "idle_formal"})
    modern = ("toon_you", "toon_redhead", "toon_founder", "toon_boss", "toon_market_woman_b", "toon_scientist_b")
    for i, (x, z) in enumerate([(-1.94, -6.34), (-1.01, -6.57), (0.11, -6.42), (1.14, -6.56),
                                 (2.17, -6.32), (1.74, -4.97)]):
        actors.append({"id": f"modern_phone_{i}", "character": modern[i], "at": bp(modern_z, x, 0, z),
                       "shown": [[today, 1000.0]], "keep_y": True, "action": "idle",
                       "facing": bp(modern_z, 0, 1.95, -10.15)})
    for row in range(3):
        for i in range(7):
            x = (i - 3) * 1.28 + ((i * 3 + row) % 5 - 2) * 0.12
            z = -4.90 + row * 1.36
            if abs(x - 1.74) < 0.62 and row == 0:
                continue
            actors.append({"id": f"modern_louvre_{row}_{i}", "character": modern[(i * 5 + row + 1) % len(modern)],
                           "at": bp(modern_z, x, 0, z), "shown": [[today, 1000.0]], "keep_y": True,
                           "facing": bp(modern_z, 0, 1.95, -10.15),
                           "route": {"start": {"shot": "m_glass", "offset": (i % 4) * 0.21},
                                     "via": [bp(modern_z, x + 0.62, 0, z - 0.59)], "speed": 0.69}})
    lines = {"l21a": "t_defence", "l21b": "t_defence", "l21c": "t_defence", "l22": "a_crossing", "l23": "t_cell",
             "l24": "h_return", "l25": "h_fame", "l26a": "m_glass", "l26b": "m_loop"}
    return shots, gags, actors, lines


# --- sound ----------------------------------------------------------------------------------------------------------
# Built by make_audio.py into audio/lib/ (git-ignored). The music bed runs under everything; ambiences follow the places.
LIB = "audio/lib/"
MUSIC = [
    {"file": LIB + "music/sneaky_snitch.wav", "at": {"line": "l01a"}, "offset": 0.0, "gain": -19.0,
     "fade_in": 0.4, "fade_out": 1.5, "duck": 0.55},
    {"file": LIB + "sfx/gallery_amb.wav", "at": {"shot": "h_crane"}, "until": {"shot": "q_walk"}, "gain": -21.0,
     "fade_in": 0.2, "fade_out": 0.3, "duck": 0.6},
    {"file": LIB + "sfx/street_amb.wav", "at": {"shot": "q_walk"}, "until": {"shot": "q_service"}, "gain": -21.0,
     "fade_in": 0.2, "fade_out": 0.3, "duck": 0.6},
    {"file": LIB + "sfx/street_amb.wav", "at": {"shot": "q_service"}, "until": {"shot": "h_lift"}, "gain": -25.0,
     "fade_in": 0.2, "fade_out": 0.25, "duck": 0.6},
    {"file": LIB + "sfx/street_amb.wav", "at": {"shot": "q_escape"}, "until": {"shot": "h_discovery"}, "gain": -17.0,
     "fade_in": 0.15, "fade_out": 0.30, "duck": 0.55},
    {"file": LIB + "sfx/gallery_amb.wav", "at": {"shot": "h_discovery"}, "until": {"shot": "q_shutdown"}, "gain": -18.0,
     "fade_in": 0.12, "fade_out": 0.20, "duck": 0.55},
    {"file": LIB + "sfx/street_amb.wav", "at": {"shot": "q_shutdown"}, "until": {"shot": "h_empty_wall"}, "gain": -18.0,
     "fade_in": 0.08, "fade_out": 0.26, "duck": 0.50},
    {"file": LIB + "sfx/gallery_amb.wav", "at": {"shot": "h_empty_wall"}, "until": {"shot": "r_arrest"}, "gain": -20.0,
     "fade_in": 0.16, "fade_out": 0.20, "duck": 0.54},
    {"file": LIB + "sfx/street_amb.wav", "at": {"shot": "r_arrest"}, "until": {"shot": "m_picasso"}, "gain": -23.0,
     "fade_in": 0.08, "fade_out": 0.22, "duck": 0.55},
    {"file": LIB + "sfx/street_amb.wav", "at": {"shot": "i_arrival"}, "until": {"shot": "i_false_bottom"}, "gain": -22.5,
     "fade_in": 0.13, "fade_out": 0.26, "duck": 0.60},
    {"file": LIB + "sfx/street_amb.wav", "at": {"shot": "i_false_bottom"}, "until": {"shot": "t_defence"}, "gain": -32.0,
     "fade_in": 0.25, "fade_out": 0.24, "duck": 0.55},
    {"file": LIB + "sfx/gallery_amb.wav", "at": {"shot": "t_defence"}, "until": {"shot": "a_crossing"}, "gain": -24.0,
     "fade_in": 0.15, "fade_out": 0.19, "duck": 0.65},
    {"file": LIB + "sfx/gallery_amb.wav", "at": {"shot": "h_return"}, "gain": -17.0,
     "fade_in": 0.24, "fade_out": 0.68, "duck": 0.60},
]
SFX = [
    {"file": LIB + "sfx/cloth.wav", "at": W("l01a", "helped"), "gain": -16.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l01a", "case", -0.05), "gain": -9.0},
    {"file": LIB + "sfx/glass_tink.wav", "at": W("l01b", "out", -0.02), "gain": -8.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l01b", "out", 0.18), "gain": -15.0},
    {"sound": "thud", "at": W("l03", "walk"), "gain": -25.0},
    {"sound": "thud", "at": W("l03", "walk", 0.46), "gain": -27.0},
    {"sound": "click", "at": W("l03", "workers"), "gain": -23.0},
    {"sound": "thud", "at": W("l03", "same"), "gain": -25.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l03", "smock", -0.12), "gain": -19.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l04", "lift", -0.1), "gain": -21.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l04", "off"), "gain": -15.0},
    {"sound": "thud", "at": W("l05a", "stairs"), "gain": -25.0},
    {"sound": "thud", "at": W("l05a", "stairs", 0.46), "gain": -28.0},
    {"sound": "click", "at": W("l05a", "frame", -0.78), "gain": -26.0},
    {"sound": "creak", "at": W("l05a", "frame", -0.33), "gain": -23.0},
    {"sound": "thud", "at": W("l05a", "frame"), "gain": -20.0},
    {"file": LIB + "sfx/glass_tink.wav", "at": W("l05b", "glass"), "gain": -17.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l05c", "wrap", -0.02), "gain": -13.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l05c", "smock", -0.12), "gain": -20.0},
    {"sound": "thud", "at": {"shot": "s_locked", "offset": 0.13}, "gain": -23.0},
    {"sound": "thud", "at": {"shot": "s_locked", "offset": 0.48}, "gain": -25.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l06", "locked", -0.08), "gain": -12.0},
    {"sound": "click", "at": W("l07a", "unscrewing", 0.16), "gain": -20.0},
    {"sound": "click", "at": W("l07a", "doorknob"), "gain": -18.0},
    {"sound": "thud", "at": W("l07b", "plumber", -0.17), "gain": -25.0},
    {"sound": "thud", "at": W("l07b", "walks", 0.13), "gain": -22.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l07c", "opens", -0.18), "gain": -18.0},
    {"sound": "creak", "at": W("l07c", "opens"), "gain": -15.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l08a", "work"), "gain": -23.0},
    {"sound": "thud", "at": W("l08b", "stroll"), "gain": -25.0},
    {"sound": "thud", "at": W("l08b", "into", 0.08), "gain": -27.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l08b", "Leonardo", -0.09), "gain": -21.0},
    {"sound": "thud", "at": W("l09a", "notices", -0.14), "gain": -24.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l09a", "next", -0.13), "gain": -21.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l09b", "think"), "gain": -24.0},
    {"sound": "thud", "at": W("l10a", "Paris", 0.17), "gain": -20.0},
    {"sound": "thud", "at": W("l10a", "panics", 0.11), "gain": -22.0},
    {"sound": "creak", "at": W("l10b", "shuts", -0.41), "gain": -21.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l10b", "shuts"), "gain": -10.0},
    {"sound": "thud", "at": W("l11_1", "queue"), "gain": -26.0},
    {"sound": "thud", "at": W("l12a", "arrest"), "gain": -21.0},
    {"sound": "thud", "at": W("l12a", "poet", 0.12), "gain": -24.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l12b", "question", -0.04), "gain": -19.0},
    {"sound": "thud", "at": W("l12b", "question", 0.23), "gain": -28.0},
    {"file": LIB + "sfx/glass_tink.wav", "at": W("l13a", "glass", -0.04), "gain": -24.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l13b", "left", -0.16), "gain": -19.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l13c", "file", -0.13), "gain": -21.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l14a", "question", -0.13), "gain": -25.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l14a", "question", 0.21), "gain": -23.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l14b", "there", 0.07), "gain": -25.0},
    {"sound": "thud", "at": W("l14c", "leave", -0.24), "gain": -26.0},
    {"sound": "thud", "at": W("l14c", "leave", 0.21), "gain": -29.0},
    {"file": LIB + "sfx/clock_tick.wav", "at": {"shot": "p_night", "offset": 0.12}, "gain": -28.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l15a", "sell", -0.04), "gain": -25.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l15b", "two", -0.04), "gain": -23.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l15b", "years", -0.06), "gain": -20.0},
    {"sound": "creak", "at": W("l15b", "trunk", -0.27), "gain": -23.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l15b", "trunk", 0.33), "gain": -18.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l16a", "write", -0.05), "gain": -23.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l16b", "Leonard", 0.14), "gain": -27.0},
    {"file": LIB + "sfx/bell.wav", "at": W("l17a", "Italy", -0.07), "gain": -19.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l17b", "million", -0.15), "gain": -17.0},
    {"sound": "click", "at": W("l17b", "lire", 0.09), "gain": -26.0},
    {"sound": "thud", "at": W("l18", "director", -0.09), "gain": -22.0},
    {"sound": "thud", "at": W("l18", "director", 0.31), "gain": -25.0},
    {"sound": "thud", "at": W("l18", "hotel", 0.19), "gain": -24.0},
    {"sound": "creak", "at": W("l19a", "lift", 0.17), "gain": -24.0},
    {"sound": "thud", "at": W("l19a", "bottom", 0.44), "gain": -26.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l19b", "there", -0.06), "gain": -14.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l19b", "silk", -0.14), "gain": -24.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l20a", "take", 0.08), "gain": -16.0},
    {"sound": "thud", "at": W("l20a", "examine", -0.11), "gain": -24.0},
    {"sound": "thud", "at": W("l20a", "examine", 0.26), "gain": -26.0},
    {"sound": "thud", "at": W("l20b", "knock", -0.06), "gain": -11.0},
    {"sound": "thud", "at": W("l20b", "knock", 0.10), "gain": -14.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l20b", "police", -0.29), "gain": -15.0},
    {"sound": "creak", "at": W("l20b", "police", -0.15), "gain": -22.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l21b", "Napoleon", -0.13), "gain": -23.0},
    {"sound": "thud", "at": W("l21c", "back"), "gain": -23.0},
    {"file": LIB + "sfx/whoosh.wav", "at": {"shot": "a_crossing"}, "gain": -24.0},
    {"sound": "thud", "at": W("l22", "Leonardo", 0.06), "gain": -22.0},
    {"sound": "thud", "at": W("l22", "France", 0.05), "gain": -24.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l23", "seven", -0.11), "gain": -18.0},
    {"file": LIB + "sfx/paper.wav", "at": W("l23", "months", -0.04), "gain": -21.0},
    {"sound": "click", "at": W("l24", "120,000", -0.31), "gain": -20.0},
    {"sound": "click", "at": W("l24", "120,000"), "gain": -16.0},
    {"sound": "thud", "at": W("l25", "famous", -0.18), "gain": -28.0},
    {"file": LIB + "sfx/glass_tink.wav", "at": W("l26a", "glass"), "gain": -17.0},
    {"file": LIB + "sfx/glass_tink.wav", "at": W("l26b", "it", 0.04), "gain": -21.0},
]


def build():
    hook_shots, gags, assigned = hook()
    q_shots, q_gags, q_actors, q_lines = quay_sequence()
    lift_shots, lift_actor = gallery_lift()
    stair_shots, stair_gag, stair_actors, stair_lines = stair_sequence()
    escape_shot, parcel, escape_actors = quay_escape(q_gags[0])
    discovery_shots, discovery_actors, discovery_lines = gallery_discovery(gags[0])
    reopen_shots, reopen_actors, reopen_lines = reopen_sequence(q_gags[0], gags[0])
    arrest, address, arrest_actors = rue_gros()
    questioning, office, magistrate_actors = magistrate()
    thumbprint, evidence, evidence_actors = evidence_room()
    home_visit, lodging, lodging_actors = peruggia_room()
    night_shots, night_gags, night_actors = peruggia_room_night()
    skyline, florence = florence_skyline()
    price, antiques, shop_actors = geri_shop()
    arrival, tripoli, hotel_actors = tripoli_arrival()
    room_shots, hotel_room, room_actors = room_twenty()
    coda_shots, coda_gags, coda_actors, coda_lines = coda()
    gags = gags + q_gags + [stair_gag, parcel, address, office, evidence, lodging] + night_gags
    gags.extend([florence, antiques, tripoli, hotel_room])
    gags.extend(coda_gags)
    assigned = {**assigned, **q_lines, "l04": "h_lift", "l04_pegs": "h_pegs"}
    assigned.update(stair_lines)
    assigned["l08b"] = "q_escape"
    assigned.update(discovery_lines)
    assigned.update(reopen_lines)
    assigned["l12a"] = "r_arrest"
    assigned["l12b"] = "m_picasso"
    assigned.update({line: "e_thumbprint" for line in ("l13a", "l13b", "l13c")})
    assigned.update({line: "p_questioned" for line in ("l14a", "l14b", "l14c")})
    assigned.update({"l15a": "p_night", "l15b": "p_trunk", "l16a": "p_letter", "l16b": "p_letter"})
    assigned["l17a"] = "f_florence"
    assigned["l17b"] = "f_geri"
    assigned["l18"] = "i_arrival"
    assigned.update({"l19a": "i_false_bottom", "l19b": "i_silk", "l20a": "i_handoff", "l20b": "i_knock"})
    assigned.update(coda_lines)
    shots, lines = [], []
    shots.extend(hook_shots)
    shots.extend(q_shots)
    shots.extend(lift_shots)
    shots.extend(stair_shots)
    shots.append(escape_shot)
    shots.extend(discovery_shots)
    shots.extend(reopen_shots)
    shots.append(arrest)
    shots.append(questioning)
    shots.append(thumbprint)
    shots.append(home_visit)
    shots.extend(night_shots)
    shots.append(skyline)
    shots.extend([price, arrival])
    shots.extend(room_shots)
    shots.extend(coda_shots)
    edit_lines = [
        (f"{lid}_{i}" if lid in LINE_CUTS else lid, piece, style if i == 1 else "")
        for lid, text, style in LINES
        for i, piece in enumerate(LINE_CUTS.get(lid, (text,)), 1)
    ]
    for lid, text, style in edit_lines:
        if lid in assigned:
            lines.append({"id": lid, "shot": assigned[lid], "at": 0.0, "text": text, "style": style})
            continue
        name = f"v_{lid}"
        shots.append({"name": name, "duration": "fit",
                      "camera": cam((0, 1.6, 6), (0, 1.4, 0), 30)})
        lines.append({"id": lid, "shot": name, "at": 0.0, "text": text, "style": style})
    narration = dict(NARRATION, script=[t for _, t, _ in edit_lines], script_styles=[s for _, _, s in edit_lines])
    return {
        "schema_version": "0.1", "id": "mona_lisa",
        "title": "He Built the Mona Lisa's Glass Case. Then He Stole Her.",
        "description": "In August 1911 Vincenzo Peruggia, a glazier who had worked on the Louvre's glass cases, walked out "
                       "of the museum with the Mona Lisa.",
        "set": "specs/sets/mona_lisa.json", "look": "toon_bright",
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": narration,
        "captions": {"enabled": True, "max_words": 2, "style": "toon"},
        "ambience": [{"sound": "room_tone", "gain": -30, "duck": 0.5}],
        "music": MUSIC,
        "sfx": SFX,
        "actors": (gallery_actors({"shot": "q_walk"}) + q_actors + [lift_actor]
                   + stair_actors + escape_actors + discovery_actors + reopen_actors
                   + arrest_actors + magistrate_actors + evidence_actors + lodging_actors + night_actors
                   + shop_actors + hotel_actors + room_actors + coda_actors),
        "gags": gags,
        "lines": lines, "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
