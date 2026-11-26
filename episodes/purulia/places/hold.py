"""Inside the plane (gags/hold.gd): the cargo hold and the cockpit."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("hold", 0.0)
CX = 30.0
LOOK = indoor(ambient="#3a4440", energy=0.3, haze=0.03, haze_col="#a8b4c0")


def actor(i, character, pos, face, first, after, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": first}, {"shot": after}]], "cues": cues or []}
    a.update(kw)
    return a


ACTORS = [
    # The cockpit: two seated, three standing behind; they look round on "Latvian".
    *[actor(f"ph_crew{k}", ch, pos, (CX + (pos[0] - CX) * 0.4, 0.0, -3.0),
            "cockpit", "hold_bleach", action=act,
            cues=[{"t": 0.0, "expression": "deadpan", "head": [0, hy, 0]},
                  {"t": W("l6a", "Latvian", -0.15 + 0.07 * k), "expression": ["neutral", "side_eye", "smug", "neutral", "grin"][k],
                   "head": [0, 0, 0], "head_turn": 0.3}])
      for k, (ch, pos, act, hy) in enumerate([
          ("toon_pur_crew_a", (CX - 0.62, 0.02, 0.0), "sit", 55), ("toon_pur_crew_b", (CX + 0.62, 0.02, 0.0), "sit", -55),
          ("toon_pur_crew_c", (CX + 0.02, 0.0, 0.75), "idle", 35), ("toon_pur_crew_a", (CX - 0.92, 0.0, 1.15), "fold_arms", -30),
          ("toon_pur_crew_b", (CX + 0.92, 0.0, 1.15), "idle", 30)])],
    actor("ph_bleach", "toon_pur_bleach", (-0.2, 0.0, -1.9), (0.25, 0.0, 3.0), "hold_bleach", "hold_davy",
          cues=[{"t": 0.0, "expression": "side_eye"}, {"t": W("l6b", "arms", 0.05), "expression": "smug"}]),
    actor("ph_davy", "toon_pur_davy", (0.12, 0.0, 1.1), (-0.35, 0.0, -3.0), "hold_davy", "flyover",
          cues=[{"t": 0.0, "expression": "neutral", "head": [14, 0, 0]},
                {"t": W("l6c", "Dane", 0.1), "expression": "smug", "head": [0, 0, 0], "head_turn": 0.7},
                {"t": W("l6c", "Davy.", 0.0), "expression": "wink"}]),
    actor("ph_davy_push", "toon_pur_davy", (0.0, 0.0, 0.75), (0.0, 0.0, 6.0), "ramp_push", "drift_top", action="shove_load",
          cues=[{"t": 0.0, "expression": "effort"}, {"t": W("l7b", "shoves", -1.25), "action": "shove_load"},
                {"t": W("l7b", "out.", 0.15), "expression": "grin"}]),
]

GAGS = [{"id": "hold_set", "script": "gags/hold.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "torch": [W("l5b", offset=-0.05), W("l5c", offset=0.0)],
    "lids": W("l5c", "grenades.", -0.2),
    "bleach": "ph_bleach", "case": W("l6b", "arms", -0.15),
    "push": W("l7b", "shoves", -0.15),
}}]

SHOTS = {
    # The torch finds the open box of rifles, then slides up to the rack of rocket launchers.
    "hold_boxes": {"look": indoor(ambient="#28302e", energy=0.2, haze=0.05, haze_col="#b0bcc0"), "camera": move(
        cam(P(0.05, 1.75, 1.3), P(-0.6, 0.65, -0.7), 30),
        cam(P(-0.2, 1.65, 1.05), P(0.75, 1.1, -1.15), 28), "in_out")},
    # Close: the lid flips back on rows of grenades.
    "hold_grenades": {"look": LOOK, "camera": move(
        cam(P(0.15, 1.3, 1.45), P(0.55, 0.28, 0.35), 40, dof={"strength": 0.4}),
        cam(P(0.28, 1.0, 1.18), P(0.55, 0.3, 0.35), 42, dof={"strength": 0.45}), "out")},
    # The windscreen's view: five faces look round.
    "cockpit": {"look": LOOK, "camera": move(
        cam(P(CX, 1.75, -2.75), P(CX, 0.95, 0.4), 25),
        cam(P(CX, 1.65, -2.35), P(CX, 1.0, 0.4), 26), "out")},
    # The arms dealer lifts his briefcase into the lamp light.
    "hold_bleach": {"look": LOOK, "camera": move(
        cam(P(0.35, 1.35, 0.55), P(-0.2, 0.95, -1.9), 36),
        cam(P(0.22, 1.25, 0.05), P(-0.2, 0.98, -1.9), 38), "out")},
    # Davy, rim-lit by the red lamp and the open ramp, raises his face.
    "hold_davy": {"look": LOOK, "camera": move(
        cam(P(-0.5, 1.1, -1.45), P(0.1, 0.98, 1.1), 36),
        cam(P(-0.28, 1.08, -0.75), P(0.12, 1.05, 1.1), 42), "out")},
    # He shoves the pallet down the ramp; it tips into the night and the chute snaps it away.
    "ramp_push": {"look": LOOK, "camera": move(
        cam(P(-1.35, 1.75, -0.45), P(0.05, 0.75, 2.2), 22),
        cam(P(-1.35, 1.7, -0.1), P(0.1, 0.65, 3.7), 22), "in_out"),
        "shake": [{"t": W("l7b", "out.", 0.1), "amount": 0.35}]},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS}
