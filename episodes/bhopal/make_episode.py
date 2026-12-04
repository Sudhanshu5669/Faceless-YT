"""Generates episodes/bhopal/episode.json (run after editing; never hand-edit the JSON).

    python episodes/bhopal/make_episode.py

Script v2 (angle B, approved 2026-12-04). Filmed in **Godot**: the plant and control room are modelled in Blender
(blender/plant.py, control_room.py) and exported by blender/export.py; gags/plant.gd loads and animates them. (The
episode was first rendered in Blender, 2026-12-04; dropped 2026-12-05 for render time, see HANDOFF.md.)

Pace (user, 2026-12-05: "a lot of cuts"): lines are split at word boundaries (LINE_CUTS) into one shot per piece, a
new camera every ~1.2-2 s. The pieces join back to the recorded take, so the narration cache is reused.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent

# (line id, text, inline style tag, shot). Tags used sparingly: restraint, real deaths. Only tense / whispers / sighs
# (other tags have been read aloud by the TTS). One beat = one shot (beats.md).
SCRIPT = [
    ("l1", "The Bhopal pesticide plant had four safety systems to stop a poison gas leak.", "", "hook"),
    ("l2", "The night it leaked, not one of them worked.", "tense", "hook"),
    ("l3", "Inside tank 610 sit forty-two tonnes of methyl isocyanate, a gas twice as heavy as air.", "", "tank"),
    ("l4", "If it ever leaks, it won't rise. It will roll through the streets.", "", "sketch"),
    ("l5", "In 1982, a local reporter, Rajkumar Keswani, warns the city in print. Three times.", "", "sketch"),
    ("l6", "\"Bhopal is sitting at the mouth of a volcano.\"", "", "volcano"),
    ("l7", "Nobody listens. His own friends call him crazy.", "", "volcano"),
    ("l8", "The second of December, 1984: water gets into tank 610.", "tense", "water"),
    ("l9", "The gas starts to heat up.", "", "water"),
    ("l10", "Safety system one was meant to keep it cold. To save money, it's been switched off.", "", "cooling"),
    ("l11", "At eleven, the pressure gauge reads five times normal.", "tense", "gauge"),
    ("l12", "The operators decide the gauge is broken.", "", "gauge"),
    ("l13", "Just after half past twelve, a safety valve bursts. The gas pours out.", "tense", "burst"),
    ("l14", "Safety system two, the scrubber that should neutralise it, is on standby.", "", "scrubber"),
    ("l15", "Safety system three, the flare tower that should burn it, is waiting for a new pipe.", "", "flare"),
    ("l16", "Safety system four, the water sprays, can't reach the top of the stack.", "", "sprays"),
    ("l17", "At ten to one, the siren sounds. Then someone switches it off.", "tense", "siren"),
    ("l18", "The cloud slides over the sleeping city, low, just as Keswani wrote it would.", "whispers", "cloud"),
    ("l19", "He ties wet handkerchiefs over his family's faces and gets them out on two scooters.", "", "escape"),
    ("l20", "More than half a million people breathe it.", "", "dawn"),
    ("l21", "Officially, 3,787 die. Other counts pass sixteen thousand.", "", "dawn"),
    ("l22", "The next year, Keswani becomes the youngest person ever to win a national journalism award.", "", "award"),
    ("l23", "He says he might be the first to win it for such a spectacular failure.", "sighs", "award"),
    ("l24", "Twenty-five years later, seven of the company's Indian officials are convicted.", "", "verdict"),
    ("l25", "Two years each. Out on bail the same day.", "", "verdict"),
]

# Editorial cuts inside a recorded line (the pieces must join back to the line's text exactly).
LINE_CUTS = {
    "l1": ("The Bhopal pesticide plant", "had four safety systems", "to stop a poison gas leak."),
    "l2": ("The night it leaked,", "not one of them worked."),
    "l3": ("Inside tank 610", "sit forty-two tonnes", "of methyl isocyanate,", "a gas twice as heavy as air."),
}

NARRATION = {
    "model": "gemini-3.8-flash-lite-tts",
    "voice": "Charon",
    "single_take": True,
    "inline_tags": True,
    "max_pause": 0.35,
    "speed": 1.05,
    "style": "",
    "script": [t for _, t, _, _ in SCRIPT],
    "script_styles": [s for _, _, s, _ in SCRIPT],
}


def P(x, y, z):
    """A world point: the plant gag sits at the origin (Godot = Blender (x, z, -y), see gags/plant.gd)."""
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


def move(a, b, ease="in_out"):
    return {"from": a, "to": b, "ease": ease}


# A December morning in Bhopal: low warm sun from the south-east (the +Z side, where the gate and the mound faces are),
# dry haze. Bright and colourful (toon_bright), the turn to night at l2.
DAY = {
    "base": "toon_bright", "time": "08:40",
    "sun": {"elevation": 22, "azimuth": 35, "color": "#ffe2b8", "energy": 1.4, "shadows": True},
    "ambient": {"color": "#dfe6f2", "energy": 0.85, "sky": 0.35},
    "fog": {"begin": 60, "end": 900, "curve": 1.0, "volumetric": 0.004, "color": "#f2dcc0", "anisotropy": 0.5,
            "length": 64},
    "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.04, "threshold": 1.2},
    "ssao": True,
    "grade": {"contrast": 1.08, "saturation": 1.2, "vignette": 0.12, "grain": 0.0},
}
NIGHT = {
    "base": "night_fog", "time": "00:45", "weather": {"fog": 0.25, "wind": 0.1},
    "glow": {"enabled": True, "intensity": 0.7, "bloom": 0.08, "threshold": 1.0},
    "grade": {"contrast": 1.12, "saturation": 1.1, "vignette": 0.3},
}
FX, PZ = -15.255, 22.55          # the panel face (x) and the safety tiles (z), from plant_anchors.json
X610, LIP, CZ = 5.0, 32.8, 26.0  # E610's x, the mound's south face (z), the cut plane (z)
VX = 5.9                         # the sampling valve's x


def hook():
    shots = [
        {"name": "h_wide", "duration": "fit", "look": DAY,
         "camera": move(cam((-6, 30, 112), (-2, 13, 8), 24, far=3000), cam((-13, 12, 64), (-6, 7, 18), 27, far=3000))},
        {"name": "h_tiles", "duration": "fit", "look": DAY,
         "camera": move(cam((FX + 1.95, 1.35, PZ + 0.75), (FX, 1.2, PZ), 28, dof={"strength": 0.15}),
                        cam((FX + 1.6, 1.4, PZ + 0.6), (FX, 1.2, PZ), 30, dof={"strength": 0.15}))},
        {"name": "h_stop", "duration": "fit", "look": DAY,
         # tilt up the vent gas scrubber and its stack, the flare tower behind: the systems that should stop a leak
         "camera": move(cam((-8.5, 1.7, 4.5), (-16.5, 8, -8.5), 22, far=3000), cam((-9, 1.6, 4.0), (-18.5, 26, -11), 21, far=3000))},
        {"name": "h_night", "duration": "fit", "look": NIGHT,
         "camera": move(cam((-34, 20, 44), (-6, 9, 4), 26, far=3000), cam((-30, 16, 38), (-6, 9, 4), 28, far=3000))},
        {"name": "h_dark", "duration": "fit", "look": NIGHT, "hold": 0.3,
         "camera": move(cam((FX + 1.55, 1.42, PZ + 0.62), (FX, 1.15, PZ), 30, dof={"strength": 0.15}),
                        cam((FX + 1.3, 1.45, PZ + 0.5), (FX, 1.15, PZ), 32, dof={"strength": 0.15}))},
    ]
    lines = {"l1_1": "h_wide", "l1_2": "h_tiles", "l1_3": "h_stop", "l2_1": "h_night", "l2_2": "h_dark"}
    return shots, lines


def tank():
    shots = [
        # start on E610 (the plate), then the block over its south half sinks away: the empty tank in section
        {"name": "t_plate", "duration": "fit", "look": DAY,
         "camera": move(cam((X610 + 5.0, 1.0, LIP + 4.2), (X610 + 1.2, 2.0, LIP), 27),
                        cam((X610 + 0.3, 2.3, LIP + 2.4), (X610, 1.6, CZ), 30))},
        # the section fills with MIC as the level indicator above it rolls to 42 (both in frame, stacked)
        {"name": "t_counter", "duration": "fit", "look": DAY,
         "camera": move(cam((X610 + 1.3, 3.1, CZ + 5.0), (X610, 2.6, CZ), 30),
                        cam((X610 + 1.0, 3.0, CZ + 4.6), (X610, 2.55, CZ), 31))},
        {"name": "t_section", "duration": "fit", "look": DAY,
         "camera": move(cam((X610 + 0.1, 2.1, CZ + 4.0), (X610, 2.1, CZ), 29),
                        cam((X610 + 0.15, 2.05, CZ + 4.8), (X610, 2.05, CZ), 28))},
        {"name": "t_gas", "duration": "fit", "look": DAY, "hold": 0.3,
         "camera": move(cam((VX + 0.2, 1.0, LIP + 4.2), (VX, 2.7, LIP), 32),
                        cam((VX + 0.25, 0.95, LIP + 4.0), (VX, 1.05, LIP + 0.8), 30))},
    ]
    lines = {"l3_1": "t_plate", "l3_2": "t_counter", "l3_3": "t_section", "l3_4": "t_gas"}
    return shots, lines


def plant_gag():
    return {"id": "plant", "script": "gags/plant.gd", "t": 0, "at": P(0, 0, 0),
            "params": {
                "night": [[{"shot": "h_night"}, {"shot": "t_plate"}]],
                "tiles_on": [W("l1_2", "had"), W("l1_2", "four"), W("l1_2", "safety"), W("l1_2", "systems")],
                "tiles_off": W("l2_2", "not"),
                "cutaway": [[W("l3_1", "610", -0.1), {"shot": "t_gas"}]],
                "open": {"from": W("l3_1", "610", -0.1), "to": W("l3_1", "610", 0.55)},
                "fill": {"from": {"shot": "t_counter"}, "to": W("l3_2", "tonnes", 0.2)},
                "counter": {"from": {"shot": "t_counter"}, "to": W("l3_2", "tonnes", 0.2), "value": 42},
                "gas": {"from": W("l3_4", "a", -0.9), "to": W("l3_4", "air.", -0.1)},
                "hide": {"store_shade": [[{"shot": "t_plate"}, {"shot": "sketch"}]]},
            }}


def build() -> dict:
    hook_shots, hook_lines = hook()
    tank_shots, tank_lines = tank()
    assigned = {**hook_lines, **tank_lines}
    shots = hook_shots + tank_shots
    edit_lines = [
        (f"{lid}_{i}" if lid in LINE_CUTS else lid, piece, style if i == 1 else "", shot)
        for lid, text, style, shot in SCRIPT
        for i, piece in enumerate(LINE_CUTS.get(lid, (text,)), 1)
    ]
    for lid, pieces in LINE_CUTS.items():
        full = next(t for i, t, _, _ in SCRIPT if i == lid)
        assert " ".join(pieces) == full, f"LINE_CUTS[{lid}] does not join back to the line"
    lines, seen = [], set(assigned.values())
    for lid, text, style, shot in edit_lines:
        name = assigned.get(lid, shot)
        if name not in seen:
            seen.add(name)
            shots.append({"name": name, "duration": "fit", "look": DAY, "camera": cam((0, 30, 90), (0, 8, 0), 28)})
        lines.append({"id": lid, "shot": name, "at": 0.0, "text": text, "style": style})
    narration = dict(NARRATION, script=[t for _, t, _, _ in edit_lines], script_styles=[s for _, _, s, _ in edit_lines])
    return {
        "schema_version": "0.1", "id": "bhopal",
        "title": "Every Safeguard Was Off: the Night of Bhopal",
        "description": "On the night of 2-3 December 1984, methyl isocyanate leaked from Union Carbide's pesticide plant "
                       "in Bhopal. Four safety systems failed; a local reporter had warned the city two years earlier.",
        "set": "specs/sets/bhopal.json", "look": "toon_bright",
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": narration,
        "captions": {"enabled": True, "max_words": 2, "style": "toon"},
        "gags": [plant_gag()],
        "lines": lines, "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
