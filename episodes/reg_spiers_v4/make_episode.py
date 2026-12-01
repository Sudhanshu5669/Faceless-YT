"""Reg Spiers v4: the v3 setups re-covered in the afterhour style (2026-11-29).

Same approved narration take (the script is only split into finer pieces at word boundaries, so the spoken text and
the cached take are identical). Bright and colourful looks, ~56 shots instead of 16, numbers on real displays,
reactions with emotes, and the transition grammar (whips, push-throughs, dissolves for time/place jumps, flashes).
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ORIGINAL = HERE.parent / "reg_spiers"
sys.path.insert(0, str(ORIGINAL))

from places.common import W, frame                                   # noqa: E402
from places.looks import BOMBAY_NOON                                 # noqa: E402
from sequences import EVENTS, ACTORS, EFFECTS, SYNTHS, IMPACTS        # noqa: E402
from freight_audio import make_whistle                               # noqa: E402
sys.path.insert(0, str(HERE))
from fly_audio import make_buzz                                      # noqa: E402

OTHER = 16.0   # OTHER_ROOM offset (x) used by the sequences gag

# --- looks: bright and colourful (user, 2026-11-29); the heat is the story's hot turn -------------------------


def bright_in(tint, energy=1.0, sat=1.3, haze="#f2dcb8", contrast=1.06):
    """An enclosed room, lifted: a warm ambient fill under the set's own practical spots."""
    return {
        "base": "night_fog", "time": "22:00",
        "weather": {"fog": 0.0, "rain": 0.0, "clouds": 0.0, "wind": 0.0},
        "sun": {"elevation": -20, "azimuth": 0, "color": "#000000", "energy": 0.0, "visible": False, "shadows": False},
        "moon": {"elevation": -20, "visible": False, "energy": 0.0},
        "sky": {"top": "#16203a", "horizon": "#2a3550", "clouds": 0.0, "stars": 0.0},
        "ambient": {"color": tint, "energy": energy, "sky": 0.0},
        "fog": {"begin": 260, "end": 800, "curve": 1.5, "volumetric": 0.003, "color": haze, "anisotropy": 0.6, "length": 22},
        "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.03, "threshold": 1.3},
        "ssao": True,
        "grade": {"contrast": contrast, "saturation": sat, "vignette": 0.12, "grain": 0.0},
    }


LODGING = bright_in("#ffe2c4", 1.05)
FREIGHT = bright_in("#d6f0ea", 1.45, haze="#d8efe6", sat=1.35)
WORKSHOP = bright_in("#ffd9a8", 1.25)
SHED = bright_in("#cfe6ff", 1.2, haze="#d6e6f2")
HOLD = bright_in("#d8e4ff", 0.95, haze="#e0d6ff")
HEAT = bright_in("#ffb070", 0.7, sat=1.32, haze="#ffc890", contrast=1.08)
PERTH = bright_in("#cfe2f5", 1.0, haze="#d0e6f0")
DAY = {
    "base": "toon_bright", "time": "15:40",
    "sun": {"elevation": 34, "azimuth": 145, "color": "#fff0d4", "energy": 1.3},
}
BOMBAY = {**BOMBAY_NOON,
          "ambient": {"color": "#ffd9a0", "energy": 0.85, "sky": 0.5},
          "glow": {"enabled": True, "intensity": 0.5, "bloom": 0.04, "threshold": 1.25},
          "grade": {"contrast": 1.08, "saturation": 1.32, "vignette": 0.12, "grain": 0.0}}
LONDON = {"base": "toon_bright", "time": "14:20", "weather": {"clouds": 0.3, "wind": 0.15},
          "sun": {"elevation": 38, "azimuth": 200, "color": "#fff1dc", "energy": 1.35},
          "fog": {"begin": 60, "end": 420, "curve": 1.2, "volumetric": 0.0, "color": "#c9d6e4"}}
AIRPORT = {"base": "toon_bright", "time": "13:40", "weather": {"clouds": 0.35, "wind": 0.2},
           "sun": {"elevation": 40, "azimuth": 160, "color": "#fff1dc", "energy": 1.4},
           "fog": {"begin": 80, "end": 600, "curve": 1.2, "volumetric": 0.0, "color": "#cfdbe6"}}
HOOK_LOOK = {
    "base": "day", "time": "16:50",
    "sun": {"energy": 0.95, "azimuth": 157, "color": "#ffe2bd", "visible": False, "shadows": True},
    "ambient": {"color": "#fff0de", "energy": 0.95, "sky": 0.2},
    "fog": {"begin": 60, "end": 160, "volumetric": 0.002, "color": "#f0d8b8", "length": 16},
    "glow": {"enabled": True, "intensity": 0.45, "bloom": 0.03, "threshold": 1.3},
    "grade": {"contrast": 1.06, "saturation": 1.28, "vignette": 0.1, "grain": 0.0},
}

# --- the script, split at word boundaries so shots can cut on words ------------------------------------------

SPLITS = {
    "l2a": ["Reg Spiers is stuck in London,", "broke,"],
    "l2b": ["and his daughter's", "birthday is coming."],
    "l3b": ["where a crate can fly now", "and be paid for later."],
    "l6a": ["In go tinned food, a torch,", "a blanket and two bottles."],
    "l7b": ["for a shoe company", "that doesn't exist."],
    "l8": ["Then his flight is delayed", "a whole day.", "He just lies there."],
    "l11a": ["In Paris,", "the baggage handlers find it,"],
    "l12b": ["Until", "Bombay."],
    "l13b": ["for four hours.", "Upside down."],
    "l14": ["Ever sat in a parked car at noon?", "Now try it upside down."],
    "l16": ["Almost three days later,", "he's dumped in a cargo shed in Perth."],
    "l18a": ["He makes it home", "to Adelaide."],
    "l18b": ["He never pays", "for the shipping."],
    "l19": ["But back in London,", "John has heard nothing."],
    "l21": ["And that's how Reg's mum finds", "a street full of reporters."],
}


def _piece_ids(lid):
    return [f"{lid}_{k + 1}" for k in range(len(SPLITS[lid]))] if lid in SPLITS else [lid]


def _norm(w):
    return re.sub(r"[^a-z0-9']", "", w.lower().replace("’", "'"))


def make_lines(source):
    out = []
    for ln in source:
        if ln["id"] not in SPLITS:
            out.append({"id": ln["id"], "text": ln["text"], "style": ln.get("style", "")})
            continue
        pieces = SPLITS[ln["id"]]
        assert " ".join(pieces) == ln["text"], (ln["id"], pieces, ln["text"])
        for k, (pid, text) in enumerate(zip(_piece_ids(ln["id"]), pieces)):
            out.append({"id": pid, "text": text, "style": ln.get("style", "") if k == 0 else ""})
    return out


def remap(ref):
    """A time reference to an original line -> the same moment in the split lines."""
    if isinstance(ref, list):
        return [remap(r) for r in ref]
    if not isinstance(ref, dict):
        return ref
    if "line" not in ref:
        return {k: remap(v) for k, v in ref.items()}
    lid = ref["line"]
    if lid not in SPLITS:
        return dict(ref)
    ids, pieces = _piece_ids(lid), SPLITS[lid]
    r = dict(ref)
    if "word" in ref:
        w = ref["word"]
        if isinstance(w, int):
            for pid, text in zip(ids, pieces):
                n = len(text.split())
                if w < n:
                    r["line"], r["word"] = pid, w
                    return r
                w -= n
            raise ValueError(f"word index past the end of {lid}")
        for pid, text in zip(ids, pieces):
            if any(_norm(t) == _norm(w) for t in text.split()):
                r["line"] = pid
                return r
        raise ValueError(f"word {w!r} not in {lid}")
    r["line"] = ids[-1] if ref.get("edge") == "end" else ids[0]
    return r


def ws(line, word=None, offset=0.0, edge=None):
    """W() on the ORIGINAL line ids, remapped to the pieces."""
    return remap(W(line, word, offset, edge))


# --- coverage: every setup cut into shots (local stage coordinates, as in gags/sequences.gd) --------------------

def C(at, look, mm=35, **kw):
    """A camera: points are (x, y, z) in the setup's frame, or anchor strings ("<actor>.head")."""
    return {"at": at, "look": look, "mm": mm, **kw}


def M(a, b, ease="in_out"):
    return {"move": (a, b), "ease": ease}


# Each setup: (name, place, look, [shots]); a shot: (name, [line pieces], camera, extras)
# extras: whip_in / whip_out / dissolve_in / flash_in / roll / hold / dof
O = OTHER
SETUPS = [
    ("birthday", "london", LONDON, [
        ("birthday_1", ["l2a_1"], M(C((3.30, 1.35, 4.20), (4.00, 2.60, -3.00), 24), C((3.40, 1.30, 3.40), (4.00, 2.50, -3.00), 24)), {"whip_in": "right"}),
        ("birthday_2", ["l2a_2"], C((1.90, 1.25, -0.90), (4.55, 0.85, -0.90), 26), {}),
        ("birthday_3", ["l2b_1", "l2b_2"], M(C((3.00, 1.20, 0.35), (3.80, 1.02, -0.18), 48), C((3.12, 1.18, 0.27), (3.80, 1.04, -0.18), 52)), {"dof": 0.4, "whip_out": "left"}),
    ]),
    ("freight", "shed", AIRPORT, [
        ("freight_1", ["l3a"], M(C((-2.40, 2.30, 3.80), (1.00, 0.90, -7.00), 24), C((-2.10, 2.10, 3.40), (1.00, 0.90, -7.00), 24)), {"whip_in": "left"}),
        ("freight_2", ["l3b_1"], M(C((1.70, 1.00, 1.10), (-1.10, 1.70, -5.0), 24), C((1.60, 0.95, 0.90), (-1.10, 1.80, -5.0), 24)), {}),
        ("freight_3", ["l3b_2"], M(C((-0.15, 1.95, 0.90), (-0.05, 0.95, -0.15), 38), C((-0.10, 1.85, 0.70), (-0.05, 0.95, -0.15), 42)), {"dof": 0.4}),
    ]),
    ("build_box", "workshop", WORKSHOP, [
        ("build_1", ["l4"], M(C((2.30, 1.55, 0.70), (-1.50, 1.00, -0.60), 24), C((2.10, 1.50, 0.60), (-1.50, 1.00, -0.60), 24)), {"whip_in": "right"}),
        ("build_2", ["l5a"], M(C((1.50, 1.15, -1.10), (3.60, 1.20, -1.55), 24), C((1.65, 1.15, -1.15), (3.60, 1.20, -1.55), 24)), {}),
        ("build_3", ["l5b"], M(C((-0.60, 1.90, 2.30), (0.25, 0.85, 0.20), 26), C((-0.50, 1.85, 2.10), (0.25, 0.85, 0.20), 28)), {}),
    ]),
    ("packing", "workshop", WORKSHOP, [
        ("packing_1", ["l6a_1"], M(C((-0.31, 2.34, 2.55), (-0.06, 0.81, 0.03), 34), C((0.10, 2.30, 2.35), (0.0, 0.80, 0.08), 34)), {}),
        ("packing_2", ["l6a_2"], M(C((0.70, 1.95, 1.90), (0.05, 0.72, 0.15), 38), C((0.58, 2.05, 1.85), (0.05, 0.72, 0.15), 38)), {}),
        ("packing_3", ["l6b"], C((0.50, 1.15, 1.55), "packing_reg.head", 45), {"dof": 0.4}),
        ("packing_4", ["l6c"], M(C((0.20, 1.20, 1.60), "packing_reg.head", 50), C((0.18, 1.18, 1.40), "packing_reg.head", 52)), {"dof": 0.45}),
    ]),
    ("waybill", "workshop", WORKSHOP, [
        ("waybill_1", ["l7a"], M(C((-0.47, 1.05, 1.95), (-0.10, 0.55, 0.80), 42), C((-0.40, 1.00, 1.75), (-0.10, 0.55, 0.80), 45)), {"whip_in": "down"}),
        ("waybill_2", ["l7b_1"], C((0.85, 1.65, 0.75), (0.33, 0.81, 0.12), 42), {"dof": 0.45}),
        ("waybill_3", ["l7b_2"], M(C((0.55, 1.35, 1.40), "waybill_john.head", 42), C((0.45, 1.33, 1.20), "waybill_john.head", 45)), {}),
    ]),
    ("delay", "shed", SHED, [
        ("delay_1", ["l8_1"], M(C((1.24, 2.61, 5.35), (0.0, 1.80, -2.46), 26), C((1.00, 2.40, 4.60), (0.0, 1.90, -2.46), 28)), {"dissolve_in": 0.35}),
        ("delay_2", ["l8_2"], C((0.20, 2.30, 0.40), (0.0, 2.75, -4.80), 40), {}),
        ("delay_3", ["l8_3"], M(C((-0.24, 1.11, 1.93), (0.05, 0.87, 0.04), 40), C((-0.18, 1.02, 1.55), (0.05, 0.86, 0.04), 44)), {"whip_out": "in"}),
    ]),
    ("cargo_hold", "hold", HOLD, [
        ("hold_1", ["l9a"], M(C((0.30, 1.80, 3.30), (0.42, 1.10, -0.04), 30), C((0.60, 1.75, 3.10), (0.55, 1.15, -0.04), 30)), {"whip_in": "in"}),
        ("hold_2", ["l9b"], C((2.30, 1.30, 0.90), (1.05, 1.00, -0.11), 34), {}),
        ("hold_3", ["l9c"], M(C((0.70, 1.25, 1.40), (0.18, 0.86, 0.17), 48), C((0.60, 1.20, 1.25), (0.18, 0.86, 0.17), 50)), {"dof": 0.45}),
        ("hold_4", ["l10a"], C((1.15, 1.20, 2.66), (0.58, 1.01, -0.18), 30), {"roll": -7.0, "whip_in": "left"}),
        ("hold_5", ["l10b"], M(C((0.55, 2.03, 3.48), (0.49, 1.20, -0.06), 30), C((0.29, 1.67, 2.48), (0.20, 1.00, 0.10), 32)), {}),
        ("hold_6", ["l10c"], M(C((0.04, 0.97, 1.29), (-0.18, 0.90, 0.23), 45), C((-0.02, 0.95, 1.15), (-0.20, 0.90, 0.23), 48)), {"dof": 0.4}),
    ]),
    ("paris", "paris", DAY, [
        ("paris_1", ["l11a_1"], M(C((1.60, 2.40, 4.80), (0.0, 1.60, -1.0), 24), C((1.20, 2.10, 4.00), (0.0, 1.40, -0.6), 26)), {"dissolve_in": 0.35}),
        ("paris_2", ["l11a_2"], M(C((-0.48, 1.28, 1.88), (-0.17, 1.05, 0.01), 36), C((-0.40, 1.25, 1.70), (-0.17, 1.05, 0.01), 38)), {}),
        ("paris_3", ["l11b"], C((0.57, 1.40, 2.00), "paris_lead.head", 38), {"whip_in": "right"}),
    ]),
    ("bombay_flip", "bombay", BOMBAY, [
        ("bombay_1", ["l12a", "l12b_1"], M(C((O + 0.15, 0.70, 1.63), (O + 0.0, 0.63, -0.05), 34), C((O + 0.09, 0.70, 1.42), (O - 0.04, 0.66, -0.14), 38)), {"look": HEAT}),
        ("bombay_3", ["l12b_2"], M(C((2.40, 3.52, 6.40), (0.09, 1.18, -1.54), 26), C((2.10, 3.10, 5.80), (0.09, 1.10, -1.20), 26)), {"flash_in": 0.3}),
        ("bombay_4", ["l13a"], M(C((-0.45, 0.80, 2.83), (0.02, 0.93, -0.04), 28), C((0.60, 1.00, 3.15), (0.03, 0.99, -0.08), 28)), {}),
        ("bombay_5", ["l13b_1"], M(C((1.03, 2.08, 3.80), (0.02, 0.88, -0.31), 26), C((2.80, 4.20, 7.20), (0.09, 1.00, -1.54), 26)), {}),
        ("bombay_6", ["l13b_2"], C((0.05, 0.70, 1.70), (0.0, 0.80, 0.0), 40), {"whip_out": "in"}),
    ]),
    ("heat", "crate_in", HEAT, [
        ("heat_1", ["l14_1"], M(C((0.28, 0.78, 1.76), (-0.09, 0.64, -0.14), 34), C((0.34, 0.91, 1.57), (0.11, 0.67, -0.07), 36)), {"whip_in": "in", "roll": 6.0}),
        ("heat_2", ["l14_2"], C((0.31, 0.42, 1.67), (0.14, 0.48, 0.10), 36), {"roll": 6.0}),
        ("heat_3", ["l15a"], C((-0.14, 0.60, 0.95), (-0.09, 0.50, -0.10), 34), {}),
        ("heat_4", ["l15b"], M(C((-0.25, 0.69, 1.55), (-0.13, 0.54, 0.02), 40), C((-0.22, 0.82, 1.58), (-0.10, 0.54, 0.06), 40)), {}),
    ]),
    ("bond_shed", "perth", PERTH, [
        ("perth_1", ["l16_1"], M(C((-1.40, 2.10, -1.20), (-1.90, 2.20, -3.55), 40), C((-1.50, 2.15, -1.70), (-1.90, 2.20, -3.55), 42)), {"dissolve_in": 0.4}),
        ("perth_2", ["l16_2"], M(C((0.94, 0.64, 3.24), (0.08, 0.86, -0.23), 28), C((0.68, 0.62, 2.40), (0.06, 0.77, 0.07), 30)), {}),
        ("perth_3", ["l17a"], C((0.50, 1.45, 2.59), (0.14, 0.88, -0.34), 32), {}),
        ("perth_4", ["l17b"], M(C((0.41, 1.18, 1.86), (0.09, 0.86, 0.19), 38), C((0.51, 1.47, 1.90), (0.09, 0.95, 0.04), 38)), {}),
    ]),
    ("home", "road", DAY, [
        ("home_1", ["l17c"], M(C((0.85, 1.29, 2.32), (0.16, 0.89, -0.27), 32), C((0.94, 1.31, 2.36), (-0.19, 0.84, -0.21), 32)), {"whip_in": "right"}),
        ("home_2", ["l18a_1"], C((O + 0.92, 1.40, 3.40), (O + 0.05, 0.95, -0.05), 28), {"whip_in": "left"}),
        ("home_3", ["l18a_2"], M(C((O + 0.68, 1.18, 2.15), (O - 0.09, 0.92, 0.03), 40), C((O + 0.44, 1.12, 1.90), (O - 0.12, 0.92, 0.03), 42)), {}),
    ]),
    ("unpaid", "insert", WORKSHOP, [
        ("unpaid_1", ["l18b_1"], C((0.40, 1.05, 1.20), (0.12, 0.82, 0.30), 45), {}),
        ("unpaid_2", ["l18b_2"], C((0.60, 1.35, 1.80), "unpaid_clerk.head", 40), {}),
    ]),
    ("calling", "workshop", WORKSHOP, [
        ("calling_1", ["l19_1"], M(C((1.30, 1.90, 3.20), (0.11, 0.99, -0.03), 28), C((1.00, 1.70, 2.70), (0.11, 0.99, -0.03), 30)), {"dissolve_in": 0.4}),
        ("calling_2", ["l19_2"], C((0.46, 1.38, 1.80), "calling_john.head", 40), {}),
        ("calling_3", ["l20a"], M(C((0.15, 1.30, 1.45), "calling_john.head", 50), C((0.12, 1.28, 1.25), "calling_john.head", 52)), {"dof": 0.4}),
        ("calling_4", ["l20b"], C((0.48, 1.37, 1.94), (0.10, 1.10, -0.09), 36), {"whip_in": "up"}),
    ]),
    ("press", "adelaide", DAY, [
        ("press_1", ["l21_1"], M(C((0.64, 1.54, -2.75), (-0.08, 1.05, -0.63), 32), C((0.53, 1.46, -2.33), (-0.02, 1.09, -0.42), 32)), {}),
        ("press_2", ["l21_2"], M(C((0.25, 2.05, 3.00), (-0.10, 1.15, -0.60), 30), C((0.20, 2.00, 2.60), (-0.10, 1.15, -0.60), 32)), {"flash_in": 0.15}),
        ("press_3", ["l22a"], M(C((0.38, 1.41, 2.24), (0.15, 1.10, -0.58), 36), C((0.50, 1.39, 1.97), (0.20, 1.10, -0.54), 38)), {"whip_in": "left"}),
        ("press_4", ["l22b"], M(C((O + 0.55, 1.45, 1.97), (O + 0.12, 1.09, -0.02), 34), C((O + 0.08, 1.84, 1.35), (O - 0.16, 0.83, 0.35), 40)), {"dissolve_in": 0.3, "hold": 0.6}),
    ]),
]

# The setups re-staged from the user's notes run on gags/redo.gd, with their own cast, events and sounds.
SCRIPTS = {"birthday": "gags/redo.gd", "freight": "gags/redo.gd", "build_box": "gags/redo.gd"}
EVENTS = {**EVENTS,
          "birthday": {"stop": W("l2a", "stuck"), "ask": W("l2a", "stuck", 0.1), "wallet": W("l2a", "London,"),
                       "fly": W("l2a", "broke,"), "photo": W("l2b", "daughter's"), "birthday": W("l2b", "birthday")},
          "build_box": {"hammer": W("l4", "builds"), "tall": W("l5a"), "measure": W("l5a", "one."),
                        "tape": W("l5b"), "fold": W("l5b", "five")}}
_JOBS = [("load0", (3.6, 0, -12.6), "shove_load"), ("load1", (4.9, 0, -13.4), "pick_up"), ("marshal", (-1.5, 0, -20.5), "call_out"),
         ("cart0", (-6.8, 0, -4.6), "pick_up"), ("cart1", (-4.0, 0, -9.0), "shove_load"), ("fixer", (8.5, 0, -13.0), "fix"),
         ("mech", (1.0, 0, -16.0), "push"), ("stack", (-8.6, 0, -11.5), "pick_up")]
ACTORS = {**ACTORS,
          "birthday": [("reg", "toon_reg_spiers", (4.10, 0, -3.9), "walk", "sad",
                        {"stop": "action:idle", "fly": "nervous", "photo": "happy", "birthday": "love"}),
                       ("beggar", "toon_reg_beggar", (5.10, 0, -1.45), "sit", "sad", {"ask": "happy", "fly": "sad"}),
                       ("walker0", "toon_reg_mum", (-4.1, 0, -9.0), "walk", "neutral", {}),
                       ("walker1", "toon_agent", (-3.7, 0, -15.0), "walk", "neutral", {})],
          "freight": [("reg", "toon_reg_spiers_cargo", (0, 0, -4.0), "walk", "happy", {"fly": "surprised", "stamp": "scheming"}),
                      *[(f"crew{i}", "toon_reg_loader", (0, 0, -6.0 - i), "walk_carry" if i % 2 else "walk", "neutral", {})
                        for i in range(6)],
                      *[(job, "toon_agent" if job == "marshal" else "toon_reg_loader", pos, act, "neutral", {})
                        for job, pos, act in _JOBS]],
          "build_box": [("john", "toon_reg_john", (-0.44, 0, -0.41), "idle", "determined",
                         {"hammer": "grin", "tape": "thinking", "fold": "smug"}),
                        ("reg", "toon_reg_spiers", (0.32, 0, -0.43), "idle", "thinking", {"measure": "smug"})]}
EFFECTS = {**EFFECTS,
           "birthday": [("cloth", "wallet", -12), ("fly", "fly", -15), ("paper", "photo", -13)],
           "build_box": [("wood_hit", "hammer", -7), ("ding", "measure", -12), ("click", "tape", -12), ("ding", "fold", -12)]}
SYNTHS = set(SYNTHS) | {"ding", "pop", "whoosh", "tick"}

# Emotes: (setup, role, kind, from, until, side)
EMOTES = [
    ("birthday", "reg", "sweat", ws("l2a", "broke,"), ws("l2b", "daughter's"), 1),
    ("freight", "reg", "exclaim", ws("l3b", "fly", -0.05), ws("l3b", "paid"), 0),
    ("freight", "reg", "sparkle", ws("l3b", "paid", 0.1), ws("l3b", edge="end", offset=0.2), 1),
    ("build_box", "reg", "sparkle", ws("l5a", "one."), ws("l5a", edge="end", offset=0.2), 1),
    ("packing", "reg", "sweat", ws("l6c", "afterwards.", -0.1), ws("l6c", edge="end", offset=0.3), 1),
    ("waybill", "john", "sparkle", ws("l7b", "doesn't"), ws("l7b", edge="end", offset=0.2), 1),
    ("cargo_hold", "reg", "notes", ws("l9b", "pees", -0.1), ws("l9c", "crate."), -1),
    ("cargo_hold", "reg", "exclaim", ws("l10a", "land.", -0.1), ws("l10b", "in."), 0),
    ("paris", "lead", "exclaim", ws("l11a", "find"), ws("l11b", "blame"), 0),
    ("paris", "lead", "anger", ws("l11b", "English.", -0.1), ws("l11b", edge="end", offset=0.3), 1),
    ("bombay_flip", "reg", "exclaim", ws("l12b", "Bombay.", -0.15), ws("l12b", "Bombay.", 0.4), 0),
    ("heat", "reg", "sweat", ws("l14", "Ever"), ws("l15a", "can't"), 1),
    ("heat", "reg", "shake", ws("l15a", "shout.", -0.1), ws("l15b", "strip"), 0),
    ("heat", "reg", "sweat", ws("l15b", "strip"), ws("l15b", edge="end", offset=0.3), 1),
    ("home", "thumb", "sparkle", ws("l17c", "ride.", -0.1), ws("l17c", edge="end", offset=0.3), 1),
    ("unpaid", "clerk", "question", ws("l18b", "shipping.", -0.15), ws("l18b", edge="end", offset=0.3), 1),
    ("calling", "john", "question", ws("l19", "nothing.", -0.2), ws("l20a", "killed"), 1),
    ("calling", "john", "shake", ws("l20a", "killed"), ws("l20b", "calls"), 0),
    ("press", "mum", "exclaim", ws("l21", "reporters.", -0.1), ws("l22a", "son"), 0),
    ("press", "reg", "sweat", ws("l22a", "mailed"), ws("l22b", "and"), 1),
]


# --- assembly --------------------------------------------------------------------------------------------------

def _point(loc, p):
    return p if isinstance(p, str) else loc(*p)


def _camera(loc, c, extras):
    def one(x):
        out = {"at": _point(loc, x["at"]), "look_at": _point(loc, x["look"]), "lens_mm": x["mm"]}
        dof = extras.get("dof", 0.3)
        out["dof"] = {"strength": dof}
        if extras.get("roll"):
            out["roll"] = extras["roll"]
        return out
    if "move" in c:
        a, b = c["move"]
        return {"from": one(a), "to": one(b), "ease": c.get("ease", "in_out")}
    return one(c)


def _cam_pos(loc, c):
    x = c["move"][1] if "move" in c else c
    return _point(loc, x["at"])


def hook(lines):
    """The approved opening (fare board → postcard, v2/v3), brightened, plus a sweat drop on the fare."""
    P = frame("terminal")
    react, fall, mailed, there = ws("l1a", "flight"), ws("l1b", "so"), ws("l1b", "mailed"), ws("l1b", "there.")
    actors = [
        {"id": "reg_reaction", "character": "toon_reg_spiers", "at": P(0.82, 0, 0.08),
         "facing": P(-0.85, 0, -0.92), "keep_y": True, "action": "idle",
         "cues": [{"t": 0, "expression": "thinking"}, {"t": ws("l1a", "flight", 0.17), "expression": "panic"}]},
        {"id": "reg_postcard", "character": "toon_reg_spiers", "at": P(0, 0, 0), "facing": P(0, 0, 2),
         "keep_y": True, "action": "idle",
         "cues": [{"t": fall, "expression": "shocked"}, {"t": ws("l1b", "mailed", 0.22), "expression": "deadpan"}]},
        {"id": "sender", "character": "toon_reg_john", "at": P(0, 0, 0), "facing": P(0, 0, 2), "keep_y": True,
         "action": "idle", "cues": [{"t": 0, "expression": "neutral"}, {"t": there, "expression": "smug"}]},
        *[{"id": f"traveller_{i}", "character": ch, "at": P(x, 0, z),
           "facing": P(x + (1 if i % 2 == 0 else -1), 0, z), "keep_y": True, "action": "walk"}
          for i, (ch, x, z) in enumerate([
              ("toon_reg_mum", -2.5, -1.91), ("toon_agent", 2.45, -2.87), ("toon_reg_loader", -2.1, -4.5),
              ("toon_reg_mum", 2.2, -4.3), ("toon_agent", -0.55, -4.7), ("toon_reg_loader", 3.8, -3.1)])],
    ]
    span = [[{"shot": "postcard_hook"}, {"shot": "birthday_1"}]]
    for a in actors:
        a["shown"] = span
    gags = [{"id": "fare_to_post", "script": "gags/postcard_hook.gd", "t": 0, "at": P(0, 0, 0), "shown": span,
             "params": {"react": react, "fall": fall, "mailed": mailed, "there": there}},
            {"id": "hook_sweat", "script": "library:emote", "t": ws("l1a", "flight", 0.2), "until": fall,
             "at": "reg_reaction.head", "face": "fare_to_post.lens", "params": {"kind": "sweat", "side": 1}}]
    shot = {"name": "postcard_hook", "duration": "fit", "hold": 0.3, "look": HOOK_LOOK, "flash_in": 0.18,
            "camera": {"at": "fare_to_post.lens", "look_at": "fare_to_post.aim", "lens_mm": 32}}
    sfx = [{"sound": "whoosh", "at": ws("l1a", "flight", -0.10), "gain": -18},
           {"sound": "whoosh", "at": fall, "gain": -13},
           {"sound": "pop", "at": ws("l1b", "mailed", 0.20), "gain": -10},
           {"sound": "rip", "at": ws("l1b", "mailed", 0.41), "gain": -20},
           {"sound": "click", "at": ws("l1b", "there.", 0.57), "gain": -9}]
    return actors, gags, shot, sfx


def build():
    v1 = json.loads((ORIGINAL / "episode.json").read_text(encoding="utf-8"))
    lines = make_lines(v1["lines"])
    by_id = {ln["id"]: ln for ln in lines}
    narration = {**v1["narration"], "script": [ln["text"] for ln in lines],
                 "script_styles": [ln["style"] for ln in lines]}
    actors, gags, hook_shot, sfx = hook(lines)
    out_lines = [{**by_id["l1a"], "shot": "postcard_hook"}, {**by_id["l1b"], "shot": "postcard_hook"}]
    shots = [hook_shot]
    emote_gags = []
    firsts = [s[3][0][0] for s in SETUPS]
    for si, (setup, place, look, cover) in enumerate(SETUPS):
        loc = frame(place)
        first = cover[0][0]
        nxt = {"shot": firsts[si + 1]} if si + 1 < len(SETUPS) else None
        last_piece = cover[-1][1][-1]
        end_ref = {"line": last_piece, "edge": "end"}
        span = [[{"shot": first}, nxt if nxt else {"line": last_piece, "edge": "end", "offset": 5}]]
        tones = remap(EVENTS[setup])
        impacts = [{"t": tones[e], "amount": a} for e, a in IMPACTS.get(setup, ())]
        cam_of = {}
        for name, pieces, camera, extras in cover:
            for p in pieces:
                out_lines.append({**by_id[p], "shot": name})
            shot = {"name": name, "duration": "fit", "look": extras.get("look", look),
                    "camera": _camera(loc, camera, extras)}
            for k in ("whip_in", "whip_out", "dissolve_in", "flash_in", "hold"):
                if k in extras:
                    shot[k] = extras[k]
            if impacts:
                shot["shake"] = impacts
            shots.append(shot)
            cam_of[name] = _cam_pos(loc, camera)
        gags.append({"id": f"{setup}_scene", "script": SCRIPTS.get(setup, "gags/sequences.gd"), "t": 0, "at": loc(0, 0, 0),
                     "shown": span, "params": {"sequence": setup, "place": place, "start": {"shot": first},
                                               "end": end_ref, **tones}})
        for role, character, position, action, face, changes in ACTORS.get(setup, []):
            x, y, z = position
            actors.append({"id": f"{setup}_{role}", "character": character, "at": loc(*position),
                           "facing": loc(x, y, z + 2.4), "keep_y": True, "action": action, "shown": span,
                           "cues": [{"t": {"shot": first}, "expression": face},
                                    *({"t": tones[ev], "action": ex[7:]} if ex.startswith("action:")
                                      else {"t": tones[ev], "expression": ex} for ev, ex in changes.items())]})
        for effect, ev, gain in EFFECTS.get(setup, []):
            src = {"sound": effect} if effect in SYNTHS else {"file": f"audio/lib/sfx/{effect}.wav"}
            sfx.append({**src, "at": tones[ev], "gain": gain})
        # Emotes face the camera of the setup's middle shot.
        face = cam_of[cover[len(cover) // 2][0]]
        for j, (s2, role, kind, t0, t1, side) in enumerate(e for e in EMOTES if e[0] == setup):
            emote_gags.append({"id": f"{setup}_emote{j}", "script": "library:emote", "t": t0, "until": t1,
                               "at": f"{setup}_{role}.head", "face": face, "params": {"kind": kind, "side": side}})
    for ev, effect, gain in zip(remap(EVENTS["packing"]["items"]), ("thud", "latch", "cloth", "drop"), (-15, -15, -11, -21)):
        sfx.append({"file": f"audio/lib/sfx/{effect}.wav", "at": ev, "gain": gain})
    gags.extend(_displays())
    gags.extend(emote_gags)
    sfx.extend([
        {"sound": "ding", "at": ws("l8", "day."), "gain": -12},
        {"sound": "tick", "at": ws("l16", "Almost"), "repeat": 8, "every": 0.13, "gain": -16},
        {"sound": "ding", "at": ws("l16", "later,"), "gain": -12},
        {"file": "audio/lib/sfx/whistle.wav", "at": ws("l9b", "pees", -0.1), "gain": -20},
        {"file": "audio/lib/sfx/whistle.wav", "at": {"shot": "freight_1", "at": 0.17}, "gain": -22},
    ])
    music = [
        {"file": "audio/lib/music/unraveling.wav", "at": {"shot": "birthday_1"}, "offset": 30.0,
         "gain": -19, "fade_in": 0.8, "fade_out": 0.65, "duck": 0.70},
        {"file": "audio/lib/sfx/plane_cabin.wav", "at": {"shot": "hold_1"}, "until": {"shot": "paris_1"},
         "gain": -18, "fade_in": 0.32, "fade_out": 0.30, "duck": 0.58},
        {"file": "audio/lib/sfx/wind_heat.wav", "at": {"shot": "bombay_3"}, "until": {"shot": "perth_1"},
         "gain": -26, "fade_in": 0.35, "fade_out": 0.39, "duck": 0.65},
    ]
    return {
        "schema_version": "0.1", "id": "reg_spiers_v4",
        "title": "Reg Spiers · The man who mailed himself · v4 (bright, afterhour coverage)",
        "set": v1["set"], "look": HOOK_LOOK, "format": v1["format"],
        "narration": narration, "lines": out_lines,
        "captions": {"style": "toon", "max_words": 2, "position": 0.78},
        "ambience": [{"sound": "room_tone", "gain": -27, "duck": 0.55}],
        "sfx": sfx, "music": music, "actors": actors, "gags": gags, "shots": shots,
    }


def _displays():
    """Numbers on real objects: the departures board in the London shed, the Perth shed clock."""
    shed, perth = frame("shed"), frame("perth")
    return [
        {"id": "departures", "script": "library:display", "t": {"shot": "delay_1"}, "until": {"shot": "hold_1"},
         "at": shed(0, 2.55, -4.80), "face": shed(0.2, 2.3, 0.4),
         "params": {"kind": "led_board", "size": 1.3, "title": "DEPARTURES",
                    "then": [[{"shot": "delay_1"}, "PERTH"], [ws("l8", "delayed"), "DELAYED"],
                             [ws("l8", "day."), "+24 HRS"]]}},
        {"id": "shed_clock", "script": "library:display", "t": {"shot": "perth_1"}, "until": {"shot": "home_1"},
         "at": perth(-1.90, 1.95, -3.55), "face": perth(-1.0, 2.1, 0.2),
         "params": {"kind": "stopwatch", "size": 1.3, "count": {"from": 0, "to": 63, "land": ws("l16", "later,")},
                    "full": 12, "suffix": " HRS"}},
    ]


if __name__ == "__main__":
    make_whistle(HERE / "audio/lib/sfx/whistle.wav")
    make_buzz(HERE / "audio/lib/sfx/fly.wav")
    (HERE / "episode.json").write_text(json.dumps(build(), indent=2) + "\n", encoding="utf-8")
    print("wrote", HERE / "episode.json")
