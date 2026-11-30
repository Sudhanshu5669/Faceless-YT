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
    shown = [[start, {"shot": "v_l14a"}]]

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
    gags = gags + q_gags + [stair_gag, parcel, address, office, evidence]
    assigned = {**assigned, **q_lines, "l04": "h_lift", "l04_pegs": "h_pegs"}
    assigned.update(stair_lines)
    assigned["l08b"] = "q_escape"
    assigned.update(discovery_lines)
    assigned.update(reopen_lines)
    assigned["l12a"] = "r_arrest"
    assigned["l12b"] = "m_picasso"
    assigned.update({line: "e_thumbprint" for line in ("l13a", "l13b", "l13c")})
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
                   + arrest_actors + magistrate_actors + evidence_actors),
        "gags": gags,
        "lines": lines, "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
