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
    ("l04", "You lift her off four iron pegs.", "whispers"),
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
                      "tap": W("l01b", "out", -0.02), "sun": [18, 56], "shafts": 0.12, "stool": [-0.74, -6.98]},
           "shown": [[0.0, {"shot": "v_l02a"}]]}
    lines = {"l01a": "h_crane", "l01b": "h_glass"}
    return shots, [gag], lines


# --- sound ----------------------------------------------------------------------------------------------------------
# Built by make_audio.py into audio/lib/ (git-ignored). The music bed runs under everything; ambiences follow the places.
LIB = "audio/lib/"
MUSIC = [
    {"file": LIB + "music/sneaky_snitch.wav", "at": {"line": "l01a"}, "offset": 0.0, "gain": -19.0,
     "fade_in": 0.4, "fade_out": 1.5, "duck": 0.55},
    {"file": LIB + "sfx/gallery_amb.wav", "at": {"shot": "h_crane"}, "until": {"shot": "v_l02a"}, "gain": -21.0,
     "fade_in": 0.2, "fade_out": 0.3, "duck": 0.6},
]
SFX = [
    {"file": LIB + "sfx/cloth.wav", "at": W("l01a", "helped"), "gain": -16.0},
    {"file": LIB + "sfx/latch.wav", "at": W("l01a", "case", -0.05), "gain": -9.0},
    {"file": LIB + "sfx/glass_tink.wav", "at": W("l01b", "out", -0.02), "gain": -8.0},
    {"file": LIB + "sfx/cloth.wav", "at": W("l01b", "out", 0.18), "gain": -15.0},
]


def build():
    hook_shots, gags, assigned = hook()
    shots, lines = [], []
    shots.extend(hook_shots)
    for lid, text, style in LINES:
        if lid in assigned:
            lines.append({"id": lid, "shot": assigned[lid], "at": 0.0, "text": text, "style": style})
            continue
        name = f"v_{lid}"
        shots.append({"name": name, "duration": "fit",
                      "camera": cam((0, 1.6, 6), (0, 1.4, 0), 30)})
        lines.append({"id": lid, "shot": name, "at": 0.0, "text": text, "style": style})
    narration = dict(NARRATION, script=[t for _, t, _ in LINES], script_styles=[s for _, _, s in LINES])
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
        "actors": gallery_actors({"shot": "v_l02a"}),
        "gags": gags,
        "lines": lines, "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
