"""The offices (gags/office.gd): the red telephone in August 1995, three desks, the RECEIVED stamp."""
from .common import W, frame, cam, move
from .looks import indoor

P = frame("office", 0.0)
RX, SX = 20.0, 40.0
LOOK = indoor(ambient="#3a3448", energy=0.28, haze=0.022, haze_col="#c0b0a0", sat=1.04)


def actor(i, character, pos, face, first, after, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": first}, {"shot": after}]], "cues": cues or []}
    a.update(kw)
    return a


ROWS = [(-0.35, 0.0), (0.55, -2.4), (-0.5, -4.8)]

ACTORS = [
    actor("po_off", "toon_pur_official", (0.0, 0.0, -0.78), (0.2, 0.0, 3.0), "phone", "desks",
          cues=[{"t": 0.0, "expression": "deadpan"}, {"t": W("l15b", "told", 0.0), "expression": "side_eye"},
                {"t": W("l15b", "months", 0.05), "expression": "surprised"}]),
    *[actor(f"po_row{k}", ch, (RX + x, 0.0, z - 0.75), (RX + x * 0.4, 0.0, 4.0), "desks", "teacup",
            cues=[{"t": 0.0, "expression": "sleepy", "head": [14, 0, 0]},
                  {"t": W("l16a", word, 0.12), "expression": face, "head": [4, 0, 0], "head_turn": 0.2}])
      for k, ((x, z), ch, word, face) in enumerate(zip(ROWS, ["toon_pur_official", "toon_pur_manager", "toon_pur_operator"],
                                                       ["agencies", "countries", "tipped"],
                                                       ["surprised", "shocked", "side_eye"]))],
]

GAGS = [{"id": "office_set", "script": "gags/office.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "ring": [W("l15b", offset=-0.1), W("l15b", offset=3.0)], "answer": W("l15b", "told", -0.05),
    "file": W("l15b", "earlier.", -0.1), "official": "po_off",
    "mail": [W("l16a", "agencies", 0.0), W("l16a", "countries", 0.05), W("l16a", "tipped", 0.05)],
    "stamp": W("l16b", "disputed.", -0.05),
}}]

SHOTS = {
    "phone": {"look": LOOK, "camera": move(
        cam(P(0.55, 1.75, 2.25), P(-0.1, 1.28, -0.6), 30),
        cam(P(0.4, 1.55, 1.75), P(-0.05, 1.25, -0.6), 31), "in_out")},
    "desks": {"look": LOOK, "camera": move(
        cam(P(RX + 0.2, 2.15, 2.3), P(RX, 0.95, -1.8), 29),
        cam(P(RX + 0.1, 2.9, 3.4), P(RX, 0.8, -2.4), 29), "in_out")},
    "teacup": {"look": LOOK, "camera": move(
        cam(P(SX + 0.15, 1.85, 1.1), P(SX + 0.08, 0.86, 0.02), 40, dof={"strength": 0.3}),
        cam(P(SX + 0.1, 1.65, 0.9), P(SX + 0.06, 0.86, 0.06), 42, dof={"strength": 0.35}), "out"),
        "shake": [{"t": W("l16b", "disputed.", -0.03), "amount": 0.4}]},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS}
