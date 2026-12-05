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
    "l4": ("If it ever leaks, it won't rise.", "It will roll through the streets."),
    "l5": ("In 1982,", "a local reporter, Rajkumar Keswani,", "warns the city in print. Three times."),
    "l6": ("\"Bhopal is sitting", "at the mouth of a volcano.\""),
    "l7": ("Nobody listens.", "His own friends", "call him crazy."),
    "l8": ("The second of December, 1984:", "water gets into tank 610."),
    "l10": ("Safety system one was meant to keep it cold.", "To save money, it's been switched off."),
    "l11": ("At eleven,", "the pressure gauge reads five times normal."),
    "l13": ("Just after half past twelve,", "a safety valve bursts.", "The gas pours out."),
    "l14": ("Safety system two, the scrubber", "that should neutralise it,", "is on standby."),
    "l15": ("Safety system three,", "the flare tower that should burn it,", "is waiting for a new pipe."),
    "l16": ("Safety system four, the water sprays,", "can't reach the top of the stack."),
    "l17": ("At ten to one,", "the siren sounds.", "Then someone switches it off."),
    "l18": ("The cloud slides over", "the sleeping city, low,", "just as Keswani wrote it would."),
    "l19": ("He ties wet handkerchiefs", "over his family's faces", "and gets them out on two scooters."),
    "l20": ("More than half a million", "people breathe it."),
    "l21": ("Officially, 3,787 die.", "Other counts", "pass sixteen thousand."),
    "l22": ("The next year,", "Keswani becomes the youngest person ever", "to win a national journalism award."),
    "l23": ("He says he might be the first to win it", "for such a spectacular failure."),
    "l24": ("Twenty-five years later,", "seven of the company's Indian officials", "are convicted."),
    "l25": ("Two years each.", "Out on bail", "the same day."),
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
    "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.04, "threshold": 1.5},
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


# --- the night: lines 8-17 (each safeguard fails on its own line; its lamp dies on the panel) --------------------
CLK = (-15.725, 2.6, PZ)               # the wall clock above the safety column (night.gd)
GAUGE = (FX + 0.09, 1.92, PZ - 0.68)   # E610's pressure gauge on the board
TEMP = (X610 - 0.9, 3.55, CZ - 1.6)    # E610's temperature gauge on the mound
STACK = (-14.8, 33.0, -9.6)
SCRUB = (-17.0, 0.0, -9.0)
FLARE = (-30.0, 0.0, -22.0)
SWITCH = (-2.16, 0.78, 23.3)


def panel_cam(x=1.45, y=1.42, z=0.55, look_y=1.15, mm=31):
    return cam((FX + x, y, PZ + z), (FX, look_y, PZ), mm, dof={"strength": 0.15})


def night():
    N = NIGHT
    shots = [
        {"name": "w_cal", "duration": "fit", "look": N,
         "camera": move(cam((-12.6, 1.45, 24.6), (-12.9, 1.72, 26.3), 34), cam((-12.75, 1.55, 25.0), (-12.9, 1.74, 26.3), 38))},
        {"name": "w_hose", "duration": "fit", "look": N,
         "camera": move(cam((3.6, 0.6, 11.8), (-1.5, 1.05, 9.4), 26), cam((1.0, 0.85, 10.7), (-1.5, 1.15, 9.45), 30))},
        {"name": "w_heat", "duration": "fit", "look": N,
         "camera": move(cam((TEMP[0] + 0.25, TEMP[1] + 0.02, TEMP[2] + 0.75), (TEMP[0], TEMP[1] - 0.12, TEMP[2]), 40),
                        cam((TEMP[0] + 0.15, TEMP[1] + 0.02, TEMP[2] + 0.6), (TEMP[0], TEMP[1] - 0.1, TEMP[2]), 42))},
        {"name": "c_fridge", "duration": "fit", "look": N,
         "camera": move(cam((-4.0, 1.35, 34.2), (-1.0, 0.95, 29.4), 26), cam((-3.3, 1.15, 32.6), (-0.9, 0.95, 29.2), 28))},
        {"name": "c_lamp1", "duration": "fit", "look": N,   # lamp 1 (top) dies on "off"; tiles kept above the captions
         "camera": move(panel_cam(1.5, 1.4, 0.45, 1.22), panel_cam(1.3, 1.42, 0.4, 1.26))},
        {"name": "g_clock", "duration": "fit", "look": N,
         "camera": move(cam((CLK[0] + 0.95, 2.45, PZ + 0.3), CLK, 40), cam((CLK[0] + 0.8, 2.48, PZ + 0.25), CLK, 42))},
        {"name": "g_gauge", "duration": "fit", "look": N,
         "camera": move(cam((GAUGE[0] + 0.8, 1.9, GAUGE[2] + 0.3), (GAUGE[0], 1.76, GAUGE[2]), 40),
                        cam((GAUGE[0] + 0.66, 1.91, GAUGE[2] + 0.24), (GAUGE[0], 1.78, GAUGE[2]), 42))},
        {"name": "g_op", "duration": "fit", "look": N, "hold": 0.3,
         # he faces the camera (-z), the board on his left: taps the gauge with his left hand, deadpan
         "camera": move(cam((FX + 1.25, 1.5, PZ - 2.5), (FX + 0.5, 1.32, PZ - 0.5), 28),
                        cam((FX + 1.2, 1.5, PZ - 2.3), (FX + 0.5, 1.32, PZ - 0.5), 30))},
        {"name": "b_clock", "duration": "fit", "look": N,
         "camera": move(cam((CLK[0] + 0.8, 2.48, PZ - 0.3), CLK, 42), cam((CLK[0] + 0.7, 2.5, PZ - 0.25), CLK, 44))},
        {"name": "b_valve", "duration": "fit", "look": N, "shake": [{"t": W("l13_2", "bursts."), "amount": 0.8}],
         # side-on at the mound top, long lens: the red relief valve jolts and the jet goes up against the night
         "camera": move(cam((X610 + 1.4, 3.6, CZ - 1.2), (X610 - 1.2, 4.6, CZ - 3.5), 38),
                        cam((X610 + 1.6, 3.55, CZ - 1.0), (X610 - 1.2, 5.0, CZ - 3.5), 34))},
        {"name": "b_plume", "duration": "fit", "look": N,
         "camera": move(cam((4, 37, 10), (-14, 31, -8), 26, far=3000), cam((3, 35, 9), (-12, 29, -6), 25, far=3000))},
        {"name": "s_crane", "duration": "fit", "look": N,   # the scrubber column and its stack, the gas above
         "camera": move(cam((-27, 1.6, -17), (-16.5, 10, -9), 22, far=3000), cam((-27, 2.2, -17.5), (-15.5, 24, -9.3), 22, far=3000))},
        {"name": "s_through", "duration": "fit", "look": N,   # its caustic pump stands idle, the flow gauge at zero
         "camera": move(cam((-13.6, 1.0, -4.6), (-15.5, 0.9, -6.6), 30), cam((-14.0, 1.05, -4.9), (-15.45, 1.0, -6.5), 34))},
        {"name": "s_lamp2", "duration": "fit", "look": N, "camera": move(panel_cam(1.45, 1.4, 0.35, 1.2), panel_cam(1.28, 1.4, 0.3, 1.22))},
        {"name": "f_tower", "duration": "fit", "look": N,
         "camera": move(cam((-23.5, 1.5, -12.5), (-30, 6, -22), 22, far=3000), cam((-23.5, 1.6, -12.5), (-30, 26, -22), 22, far=3000))},
        {"name": "f_tip", "duration": "fit", "look": N,   # past the dead flare tip: the gas pours out of the stack beyond
         "camera": move(cam((-35.5, 36.2, -24.0), (-14.8, 31.0, -9.6), 28, far=3000),
                        cam((-35.0, 36.4, -23.6), (-14.8, 30.5, -9.6), 30, far=3000))},
        {"name": "f_lamp3", "duration": "fit", "look": N, "camera": move(panel_cam(1.42, 1.38, 0.25, 1.18), panel_cam(1.25, 1.38, 0.2, 1.2))},
        {"name": "p_sprays", "duration": "fit", "look": N,   # behind the hose crews: the arcs go up toward the stack
         "camera": move(cam((-28.5, 1.4, -15.5), (-16, 7, -9.6), 22, far=3000), cam((-28.0, 1.7, -15.0), (-15.5, 12, -9.6), 22, far=3000))},
        {"name": "p_short", "duration": "fit", "look": N,     # the whole height: water tops out a third of the way up
         "camera": move(cam((-38, 4, -2), (-15.5, 15, -9.6), 24, far=3000), cam((-37, 5, -3), (-15.5, 20, -9.6), 24, far=3000))},
        {"name": "x_panel", "duration": "fit", "look": N,     # the clock at 12:50 above the board, lamp 4 dies
         "camera": move(cam((FX + 2.2, 2.3, PZ + 0.45), (FX, 2.0, PZ), 26), cam((FX + 2.0, 2.32, PZ + 0.4), (FX, 2.05, PZ), 27))},
        {"name": "x_siren", "duration": "fit", "look": N,   # up the pole to the horn, trembling as it wails
         "camera": move(cam((-9.5, 6.5, 73.5), (-6, 11.4, 69), 26, far=3000), cam((-9.0, 8.0, 73.0), (-6, 12.4, 69), 30, far=3000))},
        {"name": "x_switch", "duration": "fit", "look": N, "hold": 0.3,   # side-on: his right hand finds the lever, pulls it down
         "camera": move(cam((SWITCH[0] - 0.5, 1.35, SWITCH[2] + 2.3), (SWITCH[0] - 0.2, 1.05, SWITCH[2]), 28),
                        cam((SWITCH[0] - 0.45, 1.33, SWITCH[2] + 2.05), (SWITCH[0] - 0.18, 1.05, SWITCH[2]), 30))},
    ]
    lines = {"l8_1": "w_cal", "l8_2": "w_hose", "l9": "w_heat", "l10_1": "c_fridge", "l10_2": "c_lamp1",
             "l11_1": "g_clock", "l11_2": "g_gauge", "l12": "g_op", "l13_1": "b_clock", "l13_2": "b_valve",
             "l13_3": "b_plume", "l14_1": "s_crane", "l14_2": "s_through", "l14_3": "s_lamp2", "l15_1": "f_tower",
             "l15_2": "f_tip", "l15_3": "f_lamp3", "l16_1": "p_sprays", "l16_2": "p_short", "l17_1": "x_panel",
             "l17_2": "x_siren", "l17_3": "x_switch"}
    night_on = {"shot": "w_cal"}
    gags = [
        {"id": "night", "script": "gags/night.gd", "t": night_on, "at": P(0, 0, 0),
         "shown": [[night_on, {"shot": "escape"}]],
         "params": {
             "clock": [[night_on, "21:40"], [{"shot": "g_clock"}, "23:00"], [{"shot": "b_clock"}, "00:40"],
                       [{"shot": "x_panel"}, "00:50"]],
             "pressure": [[{"shot": "g_gauge"}, 2], [W("l11_2", "five"), 2], [W("l11_2", "normal."), 10],
                          [{"shot": "b_clock"}, 40], [W("l13_2", "bursts."), 55]],
             "temperature": [[{"shot": "w_heat"}, 15], [W("l9", "up.", 0.3), 32]],
             "burst": W("l13_2", "bursts."),
             "plume": {"from": W("l13_2", "bursts.", 0.2)},
             "flush": [{"shot": "w_hose"}, {"shot": "w_heat"}],
             "sprays": [{"shot": "p_sprays"}, {"shot": "x_panel"}],
             "siren": [W("l17_2", "siren"), W("l17_3", "off.", 0.15)],
             "switch_off": W("l17_3", "switches", 0.12),
             "hands": [                       {"actor": "op_a", "target": "lever", "side": "r", "from": {"shot": "x_switch"}, "to": W("l17_3", "off.", 0.3)}],
         }},
        {"id": "calendar_1984", "script": "library:display", "t": night_on, "at": P(-12.9, 1.72, 26.3),
         "face": P(-12.9, 1.72, 20), "shown": [[night_on, {"shot": "w_hose"}]],
         "params": {"kind": "calendar", "size": 0.55,
                    "pages": [{"top": "DECEMBER 1984", "big": "1"}, {"top": "DECEMBER 1984", "big": "2"}],
                    "flips": {"from": W("l8_1", "second"), "land": W("l8_1", "December,")}}},
    ]
    actors = [
        # clear of the console (it reaches 0.5 m out from the board; user: "he is clipping into it"): he looks up at
        # the gauge, then shakes his head
        {"id": "op_b", "character": "toon_bhopal_op_b", "at": P(FX + 0.85, 0, PZ - 0.45), "facing": P(FX + 0.95, 0, PZ - 3.0),
         "action": "idle", "shown": [[{"shot": "g_gauge"}, {"shot": "b_clock"}]],
         "cues": [{"t": {"shot": "g_op"}, "expression": "neutral", "head": [-25, 55, 0], "head_turn": 0.35},
                  {"t": W("l12", "gauge", -0.1), "expression": "thinking"},
                  {"t": W("l12", "broken.", -0.2), "action": "shake_head", "expression": "deadpan", "head": [0, 0, 0],
                   "head_turn": 0.3}]},
        {"id": "op_a", "character": "toon_bhopal_op_a", "at": P(SWITCH[0] - 0.45, 0, SWITCH[2] - 0.1),
         "facing": P(SWITCH[0], 0, SWITCH[2] + 0.05), "action": "idle",
         "shown": [[{"shot": "x_switch"}, {"shot": "cloud"}]], "cues": [{"t": {"shot": "x_switch"}, "expression": "neutral"}]},
        {"id": "hose_man", "character": "toon_bhopal_worker_a", "at": P(-3.4, 0, 10.7), "facing": P(-1.5, 0, 9.4),
         "action": "idle", "shown": [[{"shot": "w_hose"}, {"shot": "w_heat"}]]},
        {"id": "looker", "character": "toon_bhopal_worker_b", "at": P(-11.2, 0, -2.4), "facing": P(-14.8, 30, -9.6),
         "action": "look_up_shock", "shown": [[{"shot": "s_through"}, {"shot": "s_lamp2"}]]},
    ]
    crews = [(-21.0, -12.5, "toon_bhopal_worker_a"), (-23.2, -10.0, "toon_bhopal_worker_c"), (-20.4, -15.2, "toon_bhopal_worker_b")]
    for i, (x, z, ch) in enumerate(crews):
        actors.append({"id": f"crew_{i}", "character": ch, "at": P(x, 0, z), "facing": P(STACK[0], 0, STACK[2]),
                       "action": "idle", "shown": [[{"shot": "p_sprays"}, {"shot": "x_panel"}]]})
    return shots, lines, gags, actors


# --- 1982: Keswani's warning, lines 4-7 (bright, old Bhopal) ----------------------------------------------------------
DAY82 = dict(DAY, time="10:30", sun={"elevation": 38, "azimuth": 20, "color": "#fff0d6", "energy": 1.5, "shadows": True})
DR = (300.0, 0.0, 300.0)            # Keswani's room (gags/desk.gd), away from the plant
CH = (-6.0, 0.0, 76.0)              # the chai stall (gags/chai.gd), in front of the basti across the road from the gate


def R(x, y, z):
    return (DR[0] + x, DR[1] + y, DR[2] + z)


def C(x, y, z):
    return (CH[0] + x, CH[1] + y, CH[2] + z)


def warn():
    D = DAY82
    shots = [
        {"name": "k_pen1", "duration": "fit", "look": D,     # top-down macro: the pen draws the lane, the plant, a plume that hooks down
         "camera": move(cam(R(-0.12, 1.16, -0.72), R(-0.12, 0.76, -0.86), 50), cam(R(-0.12, 1.12, -0.73), R(-0.12, 0.76, -0.86), 52))},
        {"name": "k_pen2", "duration": "fit", "look": D,     # the cloud rolls down the sketched lane; rise to the whole page
         "camera": move(cam(R(-0.12, 1.12, -0.74), R(-0.12, 0.76, -0.88), 52), cam(R(-0.12, 1.22, -0.66), R(-0.12, 0.76, -0.86), 46))},
        {"name": "k_cal", "duration": "fit", "look": D,      # the wall calendar flips 1981 -> 1982
         "camera": move(cam(R(0.85, 1.6, -0.75), R(1.45, 1.72, -1.83), 38), cam(R(0.95, 1.65, -0.95), R(1.45, 1.74, -1.83), 42))},
        {"name": "k_man", "duration": "fit", "look": D,      # the reporter at his desk, the sunlit lane behind; he looks up
         "camera": move(cam(R(0.9, 1.2, 1.3), R(-0.05, 0.98, -1.1), 30), cam(R(0.7, 1.18, 0.95), R(-0.05, 1.0, -1.15), 32))},
        {"name": "k_issues", "duration": "fit", "look": D,   # three issues of Rapat slap down, one per beat
         "camera": move(cam(R(0.12, 1.5, 0.3), R(0.1, 0.62, -0.5), 34), cam(R(0.1, 1.42, 0.22), R(0.1, 0.62, -0.52), 36))},
        {"name": "v_head", "duration": "fit", "look": D,     # over the reader's left shoulder, down onto the headline
         "camera": move(cam(C(0.7, 1.12, 0.8), C(1.12, 0.89, 0.38), 38, dof={"strength": 0.2}),
                        cam(C(0.76, 1.08, 0.74), C(1.12, 0.9, 0.38), 42, dof={"strength": 0.2}))},
        {"name": "v_plant", "duration": "fit", "look": D,    # crane up off the paper, over the wall: the plant beyond
         "camera": move(cam(C(0.8, 1.1, 0.76), C(1.18, 0.92, 0.3), 36), cam(C(0.9, 4.6, 1.6), (-8.0, 14.0, 18.0), 28, far=3000))},
        {"name": "v_toss", "duration": "fit", "look": D,     # the reader tosses the paper onto the seat between them
         "camera": move(cam(C(1.9, 1.25, -2.35), C(1.96, 0.78, 0.55), 29), cam(C(1.9, 1.2, -2.25), C(1.96, 0.78, 0.55), 29))},
        {"name": "v_laugh", "duration": "fit", "look": D,    # both friends laugh, looking toward Keswani off camera
         "camera": move(cam(C(1.55, 1.38, -2.6), C(1.98, 0.95, 0.62), 30), cam(C(1.62, 1.34, -2.45), C(1.98, 0.95, 0.62), 30))},
        {"name": "v_hurt", "duration": "fit", "look": D,     # the reverse: Keswani takes it, then sets his jaw
         "camera": move(cam(C(2.85, 1.36, -0.18), C(1.0, 1.17, -0.2), 34, dof={"strength": 0.25}),
                        cam(C(2.69, 1.34, -0.15), C(1.0, 1.17, -0.2), 35, dof={"strength": 0.25}))},
    ]
    lines = {"l4_1": "k_pen1", "l4_2": "k_pen2", "l5_1": "k_cal", "l5_2": "k_man", "l5_3": "k_issues",
             "l6_1": "v_head", "l6_2": "v_plant", "l7_1": "v_toss", "l7_2": "v_laugh", "l7_3": "v_hurt"}
    room = [[{"shot": "k_pen1"}, {"shot": "v_head"}]]
    stall = [[{"shot": "v_head"}, {"shot": "w_cal"}]]
    gags = [
        {"id": "desk", "script": "gags/desk.gd", "t": 0, "at": P(*DR), "shown": room + [[{"shot": "a_cal"}, {"shot": "a_hall"}]],
         "params": {"writer": "keswani",
                    "draw": {"lane": [{"shot": "k_pen1"}, W("l4_1", "leaks,", 0.1)],
                             "plant": [W("l4_1", "it", 0.0), W("l4_1", "won't")],
                             "plume": [W("l4_1", "won't"), W("l4_1", "rise.", 0.3)],
                             "cloud": [W("l4_2", "roll", -0.15), W("l4_2", "streets.", 0.35)]},
                    "write_until": {"shot": "k_cal"},
                    "issues": [W("l5_3", "print."), W("l5_3", "Three"), W("l5_3", "times.")]}},
        {"id": "calendar_1982", "script": "library:display", "t": 0, "at": P(*R(1.45, 1.74, -1.82)),
         "face": P(*R(1.45, 1.74, 0)), "shown": room,
         "params": {"kind": "calendar", "size": 0.5,
                    "pages": [{"top": "DECEMBER", "big": "1981"}, {"top": "SEPTEMBER", "big": "1982"}],
                    "flips": {"from": W("l5_1", "In", -0.1), "land": W("l5_1", "1982,", 0.1)}}},
        {"id": "chai", "script": "gags/chai.gd", "t": 0, "at": P(*CH), "shown": stall,
         "params": {"reader": "friend_a", "toss": {"from": W("l7_1", "Nobody", -0.05), "to": W("l7_1", "listens.", 0.2)}}},
    ]
    actors = [
        {"id": "keswani", "character": "toon_keswani", "at": P(*R(-0.05, 0, -1.27)), "facing": P(*R(-0.05, 0, 2)),
         "action": "sit", "shown": room,
         "cues": [{"t": {"shot": "k_pen1"}, "expression": "thinking", "head": [22, 0, 0], "head_turn": 0.2},
                  {"t": W("l5_2", "Keswani,", -0.2), "expression": "determined", "head": [-6, 8, 0], "head_turn": 0.35}]},
        {"id": "keswani_82", "character": "toon_keswani", "at": P(*C(1.0, 0, -0.2)), "facing": P(*C(1.9, 0, 0.6)),
         "action": "idle", "shown": [[{"shot": "v_head"}, {"shot": "v_toss"}], [{"shot": "v_hurt"}, {"shot": "w_cal"}]],
         "cues": [{"t": {"shot": "v_head"}, "expression": "determined"},
                  {"t": W("l7_3", "call", -0.1), "expression": "sad"},
                  {"t": W("l7_3", "crazy.", 0.2), "expression": "determined"}]},
        {"id": "friend_a", "character": "toon_bhopal_friend_a", "at": P(*C(1.55, 0, 0.62)), "facing": P(*C(1.55, 0, -3)),
         "action": "sit", "shown": stall,
         "cues": [{"t": {"shot": "v_head"}, "expression": "neutral", "head": [18, 0, 0], "head_turn": 0.2},
                  {"t": W("l7_1", "Nobody", -0.1), "expression": "deadpan", "head": [0, 0, 0], "head_turn": 0.3},
                  {"t": W("l7_2", "friends"), "expression": "laugh", "head": [-8, -30, 0], "head_turn": 0.25}]},
        {"id": "friend_b", "character": "toon_bhopal_friend_b", "at": P(*C(2.43, 0, 0.62)), "facing": P(*C(2.43, 0, -3)),
         "action": "sit", "shown": stall,
         "cues": [{"t": {"shot": "v_head"}, "expression": "smug"},
                  {"t": W("l7_2", "His"), "expression": "laugh", "head": [-10, -35, 0], "head_turn": 0.25}]},
        {"id": "chaiwala", "character": "toon_bhopal_chaiwala", "at": P(*C(-0.15, 0, 1.05)), "facing": P(*C(-0.15, 0, -2)),
         "action": "interact", "shown": stall},
    ]
    # the road between the basti and the plant wall is alive: people walking past both ways
    walkers = [("walk_a", "toon_market_man", -14.0, 10.0, 73.6, 0.0), ("walk_b", "toon_market_woman", 12.0, -14.0, 74.4, 1.0),
               ("walk_c", "toon_market_elder", -18.0, 6.0, 74.9, 0.0), ("walk_d", "toon_market_kid", 9.0, -16.0, 73.9, 2.0)]
    for wid, ch, x0, x1, z, st in walkers:
        actors.append({"id": wid, "character": ch, "at": P(x0, 0, z), "shown": stall,
                       "route": {"via": [P(x1, 0, z)], "start": st}})
    return shots, lines, gags, actors


LANE_X = -14.75   # the north-south lane in the basti that looks up at the vent stack (gags/cloud.gd)


def cloud():
    """l18: the cloud spills over the wall, rolls low over the roofs, and comes down the lane the way he drew it."""
    N = NIGHT
    shots = [
        {"name": "cloud", "duration": "fit", "look": N,       # from the basti: it spills over the plant wall
         "camera": move(cam((LANE_X + 2.2, 1.6, 94.0), (LANE_X, 6.5, 62.0), 24), cam((LANE_X + 1.8, 1.9, 91.0), (LANE_X, 7.0, 62.0), 25))},
        {"name": "cloud_roofs", "duration": "fit", "look": N,  # high wide: low over the sleeping roofs
         "camera": move(cam((16.0, 17.0, 134.0), (-14.0, 1.0, 92.0), 28), cam((13.0, 15.5, 128.0), (-14.0, 1.0, 94.0), 28))},
        {"name": "cloud_lane", "duration": "fit", "look": N, "hold": 0.3,   # the sketch's framing: down the lane, stack at the end
         "camera": move(cam((LANE_X + 0.5, 1.35, 150.0), (LANE_X, 3.2, 80.0), 30), cam((LANE_X + 0.45, 1.3, 146.0), (LANE_X, 3.1, 80.0), 31))},
    ]
    lines = {"l18_1": "cloud", "l18_2": "cloud_roofs", "l18_3": "cloud_lane"}
    gags = [{"id": "cloud", "script": "gags/cloud.gd", "t": {"shot": "cloud"}, "at": P(0, 0, 0),
             "shown": [[{"shot": "cloud"}, {"shot": "escape"}], [{"shot": "dawn"}, {"shot": "d_ledger"}]],
             "params": {"front": [[{"shot": "cloud"}, 58.0], [{"shot": "cloud_roofs"}, 80.0],
                                  [{"shot": "cloud_lane"}, 102.0], [W("l18_3", "would.", 0.4), 128.0],
                                  [{"shot": "dawn"}, 113.0]],
                        "top": 6.0, "dawn": [{"shot": "dawn"}, {"shot": "dawn", "offset": 0.01}],
                        "empty": {"shot": "dawn"}}}]
    return shots, lines, gags, []


EL = (500.0, 0.0, 300.0)   # Keswani's lane in old Bhopal (gags/escape.gd; local = world - EL)


def E(x, y, z):
    return (EL[0] + x, y, EL[2] + z)


def escape():
    """l19 (research K8): wet handkerchiefs at his door, then two scooters out of the lane."""
    N = NIGHT
    shots = [
        {"name": "escape", "duration": "fit", "look": N,       # backlit by the open door: he knots hers from behind
         "camera": move(cam(E(0.35, 1.25, 1.3), E(2.15, 1.12, 0.35), 30, dof={"strength": 0.2}),
                        cam(E(0.6, 1.22, 1.1), E(2.15, 1.13, 0.35), 34, dof={"strength": 0.2}))},
        {"name": "e_faces", "duration": "fit", "look": N,      # a track along the family, eyes over the cloths
         "camera": move(cam(E(0.55, 1.12, -0.9), E(2.3, 1.04, -1.3), 32), cam(E(0.55, 1.12, -3.4), E(2.3, 1.04, -3.9), 32))},
        {"name": "e_ride", "duration": "fit", "look": N, "hold": 0.3,   # they come at us out of the haze
         "camera": move(cam(E(-1.2, 1.0, -13.0), E(-1.3, 1.0, -2.0), 28), cam(E(-1.2, 2.4, -16.5), E(-1.35, 0.9, -7.0), 28))},
    ]
    lines = {"l19_1": "escape", "l19_2": "e_faces", "l19_3": "e_ride"}
    on = [[{"shot": "escape"}, {"shot": "e_ride"}]]
    ride = [[{"shot": "e_ride"}, {"shot": "dawn"}]]
    out = P(*E(-50.0, 0.0, 0.0))
    actors = [
        {"id": "kes_e", "character": "toon_keswani", "at": P(*E(2.45, 0, 0.5)), "facing": out, "shown": on,
         "cues": [{"t": {"shot": "escape"}, "expression": "determined"}]},
        {"id": "wife", "character": "toon_keswani_wife", "at": P(*E(1.95, 0, 0.3)), "facing": out, "shown": on,
         "cues": [{"t": {"shot": "escape"}, "expression": "shocked"}, {"t": W("l19_1", "handkerchiefs"), "expression": "sad"}]},
        {"id": "father", "character": "toon_keswani_father", "at": P(*E(2.3, 0, -1.1)), "facing": out, "shown": on,
         "cues": [{"t": {"shot": "escape"}, "expression": "shocked"}]},
        {"id": "mother", "character": "toon_keswani_mother", "at": P(*E(2.3, 0, -1.9)), "facing": out, "shown": on,
         "cues": [{"t": {"shot": "escape"}, "expression": "sad"}]},
        {"id": "brother", "character": "toon_keswani_brother", "at": P(*E(2.25, 0, -2.8)), "facing": out, "shown": on,
         "cues": [{"t": {"shot": "escape"}, "expression": "determined"}]},
        {"id": "sister", "character": "toon_keswani_sister", "at": P(*E(1.95, 0, -3.8)), "facing": out, "shown": on,
         "cues": [{"t": {"shot": "escape"}, "expression": "shocked"}]},
        {"id": "kes_t", "character": "toon_keswani", "at": P(*E(2.4, 0, -3.8)), "facing": out,
         "shown": [[{"shot": "e_faces"}, {"shot": "e_ride"}]], "cues": [{"t": {"shot": "e_faces"}, "expression": "determined"}]},
    ]
    riders = [("kes_r", "toon_keswani", 0), ("wife_r", "toon_keswani_wife", 0), ("sister_r", "toon_keswani_sister", 0),
              ("brother_r", "toon_keswani_brother", 1), ("father_r", "toon_keswani_father", 1),
              ("mother_r", "toon_keswani_mother", 1)]
    for rid, ch, sc in riders:
        x = -0.7 if sc == 0 else -2.0
        actors.append({"id": rid, "character": ch, "at": P(*E(x, 0, -1.6 if sc == 0 else -3.0)), "facing": P(*E(x, 0, -200.0)),
                       "action": "sit", "shown": ride,
                       "cues": [{"t": {"shot": "e_ride"}, "expression": "determined" if rid in ("kes_r", "brother_r") else "sad"}]})
    for i, (wid, ch, x, z0) in enumerate([("run_a", "toon_market_man", -1.4, 6.0), ("run_b", "toon_market_woman", 0.9, 9.0),
                                          ("run_c", "toon_market_vendor", -2.0, 13.0), ("run_d", "toon_market_woman_b", 0.2, 16.0)]):
        actors.append({"id": wid, "character": ch, "at": P(*E(x, 0, z0)), "shown": ride,
                       "route": {"via": [P(*E(x + 0.3, 0, -30.0))], "gait": "run", "start": {"shot": "e_ride"}}})
    cl = [{"actor": a, "from": {"shot": "escape"}} for a in ("father", "mother", "brother")]
    cl += [{"actor": "wife", "from": W("l19_1", "handkerchiefs", -0.15)}, {"actor": "sister", "from": W("l19_2", "faces", -0.1)}]
    cl += [{"actor": rid, "from": {"shot": "e_ride"}} for rid, _, _ in riders]
    gags = [{"id": "escape", "script": "gags/escape.gd", "t": {"shot": "escape"}, "at": P(*EL),
             "shown": [[{"shot": "escape"}, {"shot": "dawn"}]],
             "params": {"cloths": cl,
                        "tie": {"actor": "kes_e", "target": "wife", "from": W("l19_1", "ties", -0.2), "to": {"shot": "e_faces"}},
                        "tie2": {"actor": "kes_t", "target": "sister", "from": {"shot": "e_faces"}, "to": {"shot": "e_ride"}},
                        "ride": [{"scooter": 0, "from": W("l19_3", "gets", -0.15), "to": W("l19_3", "scooters.", 0.6), "dist": 9.0,
                                  "riders": ["kes_r", "wife_r", "sister_r"]},
                                 {"scooter": 1, "from": W("l19_3", "and", -0.1), "to": W("l19_3", "scooters.", 0.5), "dist": 9.5,
                                  "riders": ["brother_r", "father_r", "mother_r"]}]}}]
    return shots, lines, gags, actors


# The morning of 3 December: a pale pink sun through the haze.
DAWN = {
    "base": "toon_bright", "time": "06:55",
    "sun": {"elevation": 5, "azimuth": 80, "color": "#ffb59a", "energy": 0.9, "shadows": True},
    "ambient": {"color": "#e6d2d6", "energy": 0.7, "sky": 0.4},
    "fog": {"begin": 30, "end": 400, "curve": 1.0, "volumetric": 0.005, "color": "#e8c9c4", "anisotropy": 0.6, "length": 64},
    "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.05, "threshold": 1.2},
    "grade": {"contrast": 1.04, "saturation": 0.85, "vignette": 0.18, "grain": 0.0},
}
RR = (700.0, 0.0, 300.0)   # the records office (gags/records.gd)


def Q(x, y, z):
    return (RR[0] + x, y, RR[2] + z)


def dawn():
    """l20-l21: the haze lying in the lanes at dawn, people walking out of it; then the counts (F21-F22)."""
    shots = [
        {"name": "dawn", "duration": "fit", "look": DAWN,    # high over the basti: the haze lies in every lane
         "camera": move(cam((30.0, 30.0, 176.0), (-12.0, 0.0, 104.0), 26), cam((25.0, 34.0, 168.0), (-12.0, 0.0, 102.0), 26))},
        {"name": "d_lane", "duration": "fit", "look": DAWN, "hold": 0.2,   # the lane from the sketch, cots empty
         "camera": move(cam((LANE_X + 0.6, 1.25, 128.0), (LANE_X, 1.35, 108.0), 30), cam((LANE_X + 0.55, 1.27, 126.5), (LANE_X, 1.35, 108.0), 32))},
        {"name": "d_ledger", "duration": "fit", "look": DAY,   # the register's total rolls to the official figure
         "camera": move(cam(Q(0.0, 1.2, 0.55), Q(0.02, 0.77, 0.16), 36), cam(Q(0.04, 1.12, 0.47), Q(0.04, 0.77, 0.17), 40))},
        {"name": "d_count", "duration": "fit", "look": DAY,    # the other counts: lists pile up on the desk and the floor
         "camera": move(cam(Q(-0.3, 1.6, 2.4), Q(0.9, 0.45, -0.2), 26), cam(Q(-0.5, 2.1, 2.9), Q(0.9, 0.4, -0.3), 26))},
        {"name": "d_tally", "duration": "fit", "look": DAY, "hold": 0.4,   # the hand tally runs on past 16,000
         "camera": move(cam(Q(0.42, 1.08, 0.42), Q(0.42, 0.78, 0.1), 40), cam(Q(0.42, 1.02, 0.36), Q(0.42, 0.78, 0.11), 44))},
    ]
    lines = {"l20_1": "dawn", "l20_2": "d_lane", "l21_1": "d_ledger", "l21_2": "d_count", "l21_3": "d_tally"}
    gags = [{"id": "records", "script": "gags/records.gd", "t": {"shot": "d_ledger"}, "at": P(*RR),
             "shown": [[{"shot": "d_ledger"}, {"shot": "a_cal"}]],
             "params": {"official": {"from": W("l21_1", "Officially,", -0.1), "to": W("l21_1", "3,787", 0.45), "value": 3787},
                        "others": {"from": W("l21_2", "Other", -0.1), "to": W("l21_3", "thousand.", -0.05), "value": 16000},
                        "piles": {"from": {"shot": "d_count"}, "to": {"shot": "d_tally"}},
                        "writer": "clerk"}}]
    walk = [[{"shot": "d_lane"}, {"shot": "d_ledger"}]]
    actors = [{"id": "clerk", "character": "toon_bhopal_clerk", "at": P(*Q(0.0, 0, -0.62)), "facing": P(*Q(0.0, 0, 3.0)),
               "action": "sit", "shown": [[{"shot": "d_ledger"}, {"shot": "a_cal"}]],
               "cues": [{"t": {"shot": "d_ledger"}, "expression": "deadpan"}]}]
    for wid, ch, x, z0, z1 in [("dw_a", "toon_market_elder", LANE_X - 0.5, 113.5, 126.0),
                               ("dw_b", "toon_market_man", LANE_X - 0.1, 113.0, 126.0),
                               ("dw_c", "toon_market_woman", LANE_X + 0.7, 116.5, 127.0),
                               ("dw_d", "toon_market_kid", LANE_X + 1.0, 117.5, 127.0)]:
        actors.append({"id": wid, "character": ch, "at": P(x, 0, z0), "shown": walk,
                       "route": {"via": [P(x, 0, z1)], "start": {"shot": "d_lane"}}})
    return shots, lines, gags, actors


AH = (900.0, 0.0, 300.0)   # the award hall (gags/award.gd); the stage floor is 0.75 m up
STAGE_Y = 0.75
AWARD = {
    "base": "night_fog", "time": "20:00", "weather": {"fog": 0.1, "wind": 0.0},
    "ambient": {"color": "#ffe0bd", "energy": 0.55, "sky": 0.0},
    "fog": {"begin": 0, "end": 300, "curve": 1.0, "volumetric": 0.035, "color": "#d9b48c", "anisotropy": 0.7, "length": 24},
    "glow": {"enabled": True, "intensity": 0.55, "bloom": 0.06, "threshold": 1.1},
    "grade": {"contrast": 1.08, "saturation": 1.1, "vignette": 0.25},
}


def H(x, y, z):
    return (AH[0] + x, y, AH[2] + z)


def award():
    """l22-l23 (research K9): the calendar turns to 1985 in his room; the award hall; the plaque; 'spectacular failure'."""
    mark = (0.0, STAGE_Y, -3.0)
    shots = [
        {"name": "a_cal", "duration": "fit", "look": DAY82,    # the same wall calendar: December 1984 -> 1985
         "camera": move(cam(R(0.85, 1.6, -0.75), R(1.45, 1.72, -1.83), 38), cam(R(0.95, 1.65, -0.95), R(1.45, 1.74, -1.83), 42))},
        {"name": "a_hall", "duration": "fit", "look": AWARD,   # from the back of the hall: the stage in the light
         "camera": move(cam(H(2.6, 4.6, 9.8), H(0.0, 1.9, -3.5), 24), cam(H(2.0, 3.9, 7.6), H(0.0, 1.9, -3.5), 26))},
        {"name": "a_take", "duration": "fit", "look": AWARD,   # over the front row: the plaque passes to him
         "camera": move(cam(H(0.95, 1.75, 1.4), H(-0.35, 1.72, -3.0), 30), cam(H(0.8, 1.78, 0.7), H(-0.3, 1.74, -3.0), 32))},
        {"name": "a_speech", "duration": "fit", "look": AWARD,
         "camera": move(cam(H(-0.35, 1.9, -0.9), H(0.1, 1.85, -3.0), 34), cam(H(-0.3, 1.9, -1.15), H(0.1, 1.86, -3.0), 37))},
        {"name": "a_fail", "duration": "fit", "look": AWARD, "hold": 0.5,   # he looks down at it, not at the room
         "camera": move(cam(H(-0.6, 1.7, -1.5), H(0.0, 1.72, -3.0), 32, dof={"strength": 0.2}),
                        cam(H(-0.55, 1.72, -1.7), H(0.0, 1.72, -3.0), 35, dof={"strength": 0.2}))},
    ]
    lines = {"l22_1": "a_cal", "l22_2": "a_hall", "l22_3": "a_take", "l23_1": "a_speech", "l23_2": "a_fail"}
    hall = [[{"shot": "a_hall"}, {"shot": "verdict"}]]   # until the court
    gags = [
        {"id": "calendar_1985", "script": "library:display", "t": 0, "at": P(*R(1.45, 1.74, -1.82)),
         "face": P(*R(1.45, 1.74, 0)), "shown": [[{"shot": "a_cal"}, {"shot": "a_hall"}]],
         "params": {"kind": "calendar", "size": 0.5,
                    "pages": [{"top": "DECEMBER", "big": "1984"}, {"top": "JANUARY", "big": "1985"}],
                    "flips": {"from": W("l22_1", "The", -0.05), "land": W("l22_1", "year,", 0.1)}}},
        {"id": "award", "script": "gags/award.gd", "t": 0, "at": P(*AH), "shown": hall,
         "params": {"giver": "presenter", "taker": "kes_a",
                    "handover": {"from": W("l22_3", "national", -0.1), "to": W("l22_3", "award.", 0.1)},
                    "low": W("l23_2", "for", -0.1)}},
    ]
    actors = [
        {"id": "kes_a", "character": "toon_keswani", "at": P(*H(*mark)), "keep_y": True, "facing": P(*H(0.0, STAGE_Y, 10.0)),
         "shown": hall,
         "cues": [{"t": {"shot": "a_hall"}, "expression": "neutral"},
                  {"t": {"shot": "a_speech"}, "action": "talk", "expression": "deadpan"},
                  {"t": W("l23_2", "for", -0.15), "action": "idle", "expression": "sad", "head": [32, 0, 0], "head_turn": 0.5}]},
        {"id": "presenter", "character": "toon_bhopal_presenter", "at": P(*H(-0.75, STAGE_Y, -3.05)), "keep_y": True,
         "facing": P(*H(0.6, STAGE_Y, -2.4)), "shown": hall,
         "cues": [{"t": {"shot": "a_hall"}, "expression": "happy"}]},
    ]
    crowd = ["toon_market_man", "toon_market_elder", "toon_market_woman", "toon_bhopal_friend_a", "toon_parsi_gent",
             "toon_market_woman_b", "toon_bhopal_friend_b", "toon_bhopal_clerk", "toon_market_vendor", "toon_official"]
    k = 0
    for row in range(5):
        for col in range(8):
            if (row * 8 + col) % 5 == 3 or (row == 4 and col % 2):
                continue      # an empty chair here and there
            gap = 1.2 if col >= 4 else 0.0
            x, z = -4.6 + col * 1.05 + gap, 0.6 + row * 1.15
            actors.append({"id": f"aud_{row}_{col}", "character": crowd[k % len(crowd)], "at": P(*H(x, 0, z)),
                           "facing": P(*H(x, 0, z - 10.0)), "action": "sit", "shown": hall})
            k += 1
    return shots, lines, gags, actors


CT = (1100.0, 0.0, 300.0)   # the CJM court, Bhopal (gags/court.gd); its steps are at +60 x
DAIS_Y = 0.6
STEP_TOP = 6 * 0.17
TODAY = dict(DAY, time="11:00", grade={"contrast": 1.05, "saturation": 0.8, "vignette": 0.22, "grain": 0.0})


def T(x, y, z):
    return (CT[0] + x, y, CT[2] + z)


def verdict():
    """l24-l25 (research A4): 7 June 2010, seven convicted, two years each, bail the same day; the panel today."""
    room = [[{"shot": "verdict"}, {"shot": "v_bail"}]]
    out = [[{"shot": "v_bail"}, {"shot": "v_end"}]]
    shots = [
        {"name": "verdict", "duration": "fit", "look": DAY,    # the court calendar riffles through 25 years
         "camera": move(cam(T(1.5, 3.25, -4.4), T(2.2, 3.3, -5.8), 38), cam(T(1.6, 3.3, -4.6), T(2.2, 3.32, -5.8), 42))},
        {"name": "v_court", "duration": "fit", "look": DAY,    # from the public benches: seven old men before the bench
         "camera": move(cam(T(0.0, 2.65, 4.5), T(0.0, 1.45, -2.6), 24), cam(T(0.0, 2.55, 4.2), T(0.0, 1.45, -2.6), 25))},
        {"name": "v_seven", "duration": "fit", "look": DAY,    # along the row: they hear it
         "camera": move(cam(T(-1.5, 1.3, -3.45), T(0.6, 1.15, -2.0), 28), cam(T(-1.35, 1.3, -3.5), T(0.8, 1.15, -2.0), 30))},
        {"name": "v_order", "duration": "fit", "look": DAY,    # the order: two years, seven times
         "camera": move(cam(T(0.12, 1.8, -4.1), T(0.12, 1.39, -4.5), 40), cam(T(0.12, 1.75, -4.15), T(0.12, 1.39, -4.5), 44))},
        {"name": "v_bail", "duration": "fit", "look": DAY,     # the same afternoon: down the steps through the flashes
         "camera": move(cam(T(60.1, 2.7, 6.5), T(60.0, 1.05, 0.0), 34), cam(T(60.1, 2.55, 6.1), T(60.0, 1.05, 0.35), 35))},
        {"name": "v_end", "duration": "fit", "look": TODAY, "hold": 1.5,   # the panel today: four dead lamps under dust
         "camera": move(cam((FX + 1.95, 1.35, PZ + 0.75), (FX, 1.2, PZ), 28, dof={"strength": 0.15}),
                        cam((FX + 1.75, 1.37, PZ + 0.68), (FX, 1.2, PZ), 29, dof={"strength": 0.15}))},
    ]
    lines = {"l24_1": "verdict", "l24_2": "v_court", "l24_3": "v_seven", "l25_1": "v_order", "l25_2": "v_bail", "l25_3": "v_end"}
    years = ["1985", "1989", "1992", "1996", "1999", "2003", "2007", "2010"]
    gags = [
        {"id": "court", "script": "gags/court.gd", "t": 0, "at": P(*CT), "shown": [[{"shot": "verdict"}, {"shot": "v_end"}]],
         "params": {"order": {"from": W("l25_1", "Two", -0.15), "to": W("l25_1", "each.", 0.15)}, "writer": "judge",
                    "flashes": [{"shot": "v_bail"}, {"shot": "v_end"}]}},
        {"id": "calendar_2010", "script": "library:display", "t": 0, "at": P(*T(2.2, 3.3, -5.82)), "face": P(*T(2.2, 3.3, 0)),
         "shown": room,
         "params": {"kind": "calendar", "size": 0.55,
                    "pages": [{"top": "JANUARY" if y == "1985" else ("JUNE" if y == "2010" else "—"), "big": y} for y in years],
                    "flips": {"from": W("l24_1", "Twenty-five", -0.05), "land": W("l24_1", "later,", 0.1)}}},
        {"id": "dust", "script": "gags/dust.gd", "t": 0, "at": P(FX, 0, PZ), "shown": [[{"shot": "v_end"}, 999]]},
    ]
    actors = [{"id": "judge", "character": "toon_bhopal_judge", "at": P(*T(0.0, DAIS_Y, -4.95)), "keep_y": True,
               "facing": P(*T(0.0, DAIS_Y, 5.0)), "action": "sit", "shown": room,
               "cues": [{"t": {"shot": "verdict"}, "expression": "deadpan"}]}]
    pub = ["toon_market_man", "toon_market_woman", "toon_market_elder", "toon_market_woman_b", "toon_market_vendor",
           "toon_bhopal_friend_a", "toon_bhopal_friend_b"]
    n = 0
    for row in range(4):
        for sx in (-1.0, 1.0):
            for c in range(4):
                if (row + c) % 3 == 2:
                    continue
                x = sx * (1.2 + c * 0.95)
                actors.append({"id": f"pub_{row}_{n}", "character": pub[n % len(pub)], "at": P(*T(x, 0, 1.45 + row * 1.0)),
                               "facing": P(*T(x, 0, -8.0)), "action": "sit", "shown": room})
                n += 1
    for i, (lx, lz, fx) in enumerate([(-2.6, -0.6, -2.4), (-1.9, -0.7, -1.7), (2.3, -0.6, 2.0)]):
        actors.append({"id": f"law_{i}", "character": "toon_bhopal_lawyer", "at": P(*T(lx, 0, lz)), "facing": P(*T(fx, 0, -5.0)),
                       "shown": room})
    faces = ["deadpan", "sad", "neutral", "deadpan", "sad", "neutral", "deadpan"]
    for i, k in enumerate("abcdefg"):
        x = -2.1 + i * 0.7
        actors.append({"id": f"acc_{k}", "character": f"toon_bhopal_accused_{k}", "at": P(*T(x, 0, -2.0)),
                       "facing": P(*T(x, 0, -6.0)), "shown": room,
                       "cues": [{"t": {"shot": "verdict"}, "expression": "neutral"},
                                {"t": W("l24_3", "convicted.", -0.1 + 0.04 * i), "expression": faces[i],
                                 "head": [18 if i % 2 else 8, 0, 0], "head_turn": 0.4}]})
        # the same men on the steps that afternoon, walking down through the press
        sx, sz = (i % 3 - 1) * 0.75 + (i // 3) * 0.14, -2.35 - (i // 3) * 0.7
        actors.append({"id": f"out_{k}", "character": f"toon_bhopal_accused_{k}", "at": P(*T(60 + sx, STEP_TOP, sz)), "keep_y": True,
                       "shown": out, "route": {"via": [P(*T(60 + sx, STEP_TOP, -1.2)), P(*T(60 + sx * 1.2, 0.0, 1.4)),
                                                       P(*T(60 + sx * 1.4, 0.0, 4.0))],
                                               "start": {"shot": "v_bail", "offset": -5.55}},
                       "cues": [{"t": {"shot": "v_bail"}, "expression": "deadpan" if i % 3 else "neutral"}]})
    for i, (px, pz) in enumerate([(57.6, 3.2), (58.6, 2.8), (61.4, 2.9), (62.3, 3.3), (57.9, 5.2), (62.1, 5.4)]):
        actors.append({"id": f"press_{i}", "character": ["toon_market_man", "toon_bhopal_friend_a", "toon_market_vendor",
                                                         "toon_bhopal_friend_b", "toon_market_woman", "toon_official"][i],
                       "at": P(*T(px, 0, pz)), "facing": P(*T(60.0, 0, -1.0)), "action": "phone", "shown": out})
    for i, px in enumerate([58.3, 61.7]):
        actors.append({"id": f"cop_{i}", "character": "toon_pur_police", "at": P(*T(px, 0, 1.6)), "facing": P(*T(60.0, 0, 8.0)),
                       "shown": out})
    actors.append({"id": "crowd_out", "character": "toon_market_man", "at": P(*T(60.0, 0, 7.6)), "facing": P(*T(60.0, 0, -2.0)),
                   "shown": out, "crowd": {"count": 14, "area": [12.0, 1.4], "spacing": 0.8,
                                           "characters": ["toon_market_man", "toon_market_woman", "toon_market_elder",
                                                          "toon_market_woman_b", "toon_market_vendor", "toon_market_kid"]}})
    return shots, lines, gags, actors


def plant_gag():
    return {"id": "plant", "script": "gags/plant.gd", "t": 0, "at": P(0, 0, 0),
            "shown": [[0, {"shot": "k_pen1"}], [{"shot": "v_head"}, 999]],     # not while we are in Keswani's room
            "params": {
                "night": [[{"shot": "h_night"}, {"shot": "t_plate"}], [{"shot": "w_cal"}, {"shot": "escape"}]],
                "tile_spans": [
                    [[W("l1_2", "had"), W("l2_2", "not")], [{"shot": "w_cal"}, W("l10_2", "off.")]],
                    [[W("l1_2", "four"), W("l2_2", "not")], [{"shot": "w_cal"}, W("l14_3", "standby.")]],
                    [[W("l1_2", "safety"), W("l2_2", "not")], [{"shot": "w_cal"}, W("l15_3", "pipe.")]],
                    [[W("l1_2", "systems"), W("l2_2", "not")], [{"shot": "w_cal"}, W("l17_1", "one,", -0.25)]],
                ],
                "tiles_on": [W("l1_2", "had"), W("l1_2", "four"), W("l1_2", "safety"), W("l1_2", "systems")],
                "tiles_off": W("l2_2", "not"),
                "cutaway": [[W("l3_1", "610", -0.1), {"shot": "t_gas"}]],
                "open": {"from": W("l3_1", "610", -0.1), "to": W("l3_1", "610", 0.55)},
                "fill": {"from": {"shot": "t_counter"}, "to": W("l3_2", "tonnes", 0.2)},
                "counter": {"from": {"shot": "t_counter"}, "to": W("l3_2", "tonnes", 0.2), "value": 42},
                "gas": {"from": W("l3_4", "a", -0.9), "to": W("l3_4", "air.", -0.1)},
                "abandoned": [[{"shot": "v_end"}, 999]],
                "hide": {"store_shade": [[{"shot": "t_plate"}, {"shot": "k_pen1"}], [{"shot": "w_cal"}, {"shot": "escape"}]]},
            }}


def sound_mix() -> tuple[list, list]:
    """Quiet room and plant beds, with audible changes at the physical actions."""
    effects = [
        ("thud", {"shot": "h_wide"}, -20),
        ("tick", W("l1_2", "had"), -17),
        ("tick", W("l1_2", "four"), -17),
        ("tick", W("l1_2", "safety"), -17),
        ("tick", W("l1_2", "systems"), -17),
        ("click", W("l2_2", "not"), -12),
        ("creak", {"shot": "t_plate", "offset": 0.55}, -20),
        ("ding", W("l3_2", "forty-two"), -23),
        ("rip", {"shot": "k_pen1", "offset": 0.35}, -27),
        ("rip", {"shot": "k_pen2", "offset": 0.3}, -28),
        ("rip", {"shot": "k_cal", "offset": 0.5}, -23),
        ("thud", W("l5_3", "print."), -21),
        ("thud", W("l5_3", "Three"), -20),
        ("thud", W("l5_3", "times."), -20),
        ("rip", {"shot": "v_toss", "offset": 0.18}, -19),
        ("thud", {"shot": "v_toss", "offset": 0.63}, -25),
        ("rip", {"shot": "w_cal", "offset": 0.5}, -23),
        ("pop", {"shot": "w_hose", "offset": 0.25}, -23),
        ("pop", {"shot": "w_hose", "offset": 0.6}, -26),
        ("pop", {"shot": "w_hose", "offset": 0.9}, -25),
        ("click", W("l10_2", "off."), -15),
        ("tick", {"shot": "g_clock", "offset": 0.2}, -20),
        ("tick", {"shot": "g_gauge", "offset": 0.25}, -23),
        ("tick", {"shot": "g_gauge", "offset": 0.56}, -23),
        ("tick", {"shot": "b_clock", "offset": 0.25}, -19),
        ("tick", {"shot": "b_clock", "offset": 1.25}, -20),
        ("glass_bang", W("l13_2", "bursts."), -13),
        ("whoosh", W("l13_2", "bursts.", 0.12), -19),
        ("whoosh", {"shot": "b_plume", "offset": 0.2}, -22),
        ("click", W("l14_3", "standby."), -17),
        ("click", W("l15_3", "pipe."), -18),
        ("whoosh", {"shot": "p_sprays", "offset": 0.35}, -24),
        ("click", W("l17_3", "switches", 0.12), -11),
        ("whoosh", {"shot": "cloud", "offset": 0.45}, -25),
        ("whoosh", {"shot": "cloud_lane", "offset": 0.4}, -24),
        ("rip", W("l19_1", "ties"), -26),
        ("rip", W("l21_1", "Officially,"), -23),
        ("ding", W("l21_1", "3,787", 0.45), -29),
        ("thud", {"shot": "d_count", "offset": 0.40}, -22),
        ("ding", W("l21_3", "thousand.", -0.05), -29),
        ("rip", W("l22_1", "year,"), -23),
        ("cheer", W("l22_3", "award.", 0.11), -27),
        ("rip", {"shot": "verdict", "offset": 0.1}, -21),
        ("rip", {"shot": "verdict", "offset": 0.5}, -24),
        ("rip", {"shot": "verdict", "offset": 0.82}, -24),
        ("rip", W("l25_1", "Two"), -27),
        ("click", {"shot": "v_bail", "offset": 0.1}, -25),
        ("click", {"shot": "v_bail", "offset": 0.35}, -24),
    ]
    sfx = [{"sound": sound, "at": at, "gain": gain, "salt": i}
           for i, (sound, at, gain) in enumerate(effects)]
    sfx.extend([
        {"file": "audio/siren.wav", "at": W("l17_2", "siren"), "gain": -15},
        {"file": "audio/scooters.wav", "at": {"shot": "e_ride", "offset": -0.3}, "gain": -15},
    ])
    ambience = [
        {"sound": "room_tone", "gain": -27, "duck": 0.45},
        {"sound": "drone", "gain": -25, "duck": 0.55, "curve": [
            [0.0, 0.55], [{"shot": "h_night"}, 0.78], [{"shot": "k_pen1"}, 0.13],
            [{"shot": "w_cal"}, 0.52], [{"shot": "b_valve"}, 0.80], [{"shot": "x_siren"}, 0.88],
            [{"shot": "cloud"}, 1.0], [{"shot": "e_ride"}, 0.64], [{"shot": "dawn"}, 0.40],
            [{"shot": "a_cal"}, 0.19], [{"shot": "v_end"}, 0.48],
            [{"shot": "v_end", "offset": 2.16}, 0.0],
        ]},
        {"sound": "heartbeat", "gain": -26, "duck": 0.55, "curve": [
            [0.0, 0.0], [{"shot": "w_cal"}, 0.0], [{"shot": "g_gauge"}, 0.45],
            [{"shot": "x_siren"}, 0.60], [{"shot": "x_switch"}, 0.0],
        ]},
    ]
    return sfx, ambience


def build() -> dict:
    hook_shots, hook_lines = hook()
    tank_shots, tank_lines = tank()
    night_shots, night_lines, night_gags, night_actors = night()
    warn_shots, warn_lines, warn_gags, warn_actors = warn()
    cloud_shots, cloud_lines, cloud_gags, cloud_actors = cloud()
    esc_shots, esc_lines, esc_gags, esc_actors = escape()
    dawn_shots, dawn_lines, dawn_gags, dawn_actors = dawn()
    aw_shots, aw_lines, aw_gags, aw_actors = award()
    v_shots, v_lines, v_gags, v_actors = verdict()
    assigned = {**hook_lines, **tank_lines, **warn_lines, **night_lines, **cloud_lines, **esc_lines, **dawn_lines, **aw_lines,
                **v_lines}
    built = {x["name"]: x for x in hook_shots + tank_shots + warn_shots + night_shots + cloud_shots + esc_shots + dawn_shots
             + aw_shots + v_shots}
    edit_lines = [
        (f"{lid}_{i}" if lid in LINE_CUTS else lid, piece, style if i == 1 else "", shot)
        for lid, text, style, shot in SCRIPT
        for i, piece in enumerate(LINE_CUTS.get(lid, (text,)), 1)
    ]
    for lid, pieces in LINE_CUTS.items():
        full = next(t for i, t, _, _ in SCRIPT if i == lid)
        assert " ".join(pieces) == full, f"LINE_CUTS[{lid}] does not join back to the line"
    shots, lines, seen = [], [], set()
    for lid, text, style, shot in edit_lines:      # shots in script order; unbuilt beats get a placeholder
        name = assigned.get(lid, shot)
        if name not in seen:
            seen.add(name)
            shots.append(built.get(name) or {"name": name, "duration": "fit", "look": DAY,
                                             "camera": cam((0, 30, 90), (0, 8, 0), 28)})
        lines.append({"id": lid, "shot": name, "at": 0.0, "text": text, "style": style})
    narration = dict(NARRATION, script=[t for _, t, _, _ in edit_lines], script_styles=[s for _, _, s, _ in edit_lines])
    sfx, ambience = sound_mix()
    return {
        "schema_version": "0.1", "id": "bhopal",
        "title": "Every Safeguard Was Off: the Night of Bhopal",
        "description": "On the night of 2-3 December 1984, methyl isocyanate leaked from Union Carbide's pesticide plant "
                       "in Bhopal. Four safety systems failed; a local reporter had warned the city two years earlier.",
        "set": "specs/sets/bhopal.json", "look": "toon_bright",
        "format": {"resolution": [1080, 1920], "fps": 60, "motion_blur": 2},
        "narration": narration,
        "sfx": sfx,
        "ambience": ambience,
        "captions": {"enabled": True, "max_words": 2, "style": "toon"},
        "gags": [plant_gag()] + warn_gags + night_gags + cloud_gags + esc_gags + dawn_gags + aw_gags + v_gags,
        "actors": warn_actors + night_actors + cloud_actors + esc_actors + dawn_actors + aw_actors + v_actors,
        "lines": lines, "shots": shots,
    }


if __name__ == "__main__":
    out = HERE / "episode.json"
    out.write_text(json.dumps(build(), indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("wrote", out)
