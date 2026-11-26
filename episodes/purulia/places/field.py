"""The Purulia village (dawn and night), the white building, the postman's road and the night train (gags/field.gd).

Frame: village at the origin, cameras look toward -z. See the gag's header for the spots.
"""
from .common import W, frame, cam, move
from .looks import DAWN, NIGHT

P = frame("field", 0.0)
ROAD_X, TRAIN_X = -90.0, -180.0


def actor(i, character, pos, face, shown, action="idle", cues=None, **kw):
    a = {"id": i, "character": character, "at": P(*pos), "keep_y": True, "facing": P(*face), "action": action,
         "shown": [[{"shot": s}, {"shot": e}] for s, e in shown], "cues": cues or []}
    a.update(kw)
    return a


def only(first, after):
    return [(first, after)]


ACTORS = [
    actor("pv_door", "toon_market_woman", (-2.9, 0.35, -2.32), (0.2, 0.0, 1.4), [("h_door", "h_crane")],
          cues=[{"t": 0.0, "expression": "sleepy"},
                {"t": W("l1a", "Bengal", 0.15), "expression": "shocked", "head": [-26, 18, 0], "head_turn": 0.25},
                {"t": W("l1b", "AK-47s.", 0.0), "expression": "panic", "head": [16, 24, 0], "head_turn": 0.2}]),
    # The loop: the same doorway, before it happens.
    actor("pv_door2", "toon_market_woman", (-2.9, 0.35, -2.5), (0.2, 0.0, 1.4), [("loop_door", "loop_door")],
          cues=[{"t": 0.0, "expression": "sleepy"}]),
    # The crowd round the box.
    *[actor(f"pv_c{k}", ch, pos, (4.6, 0.0, -6.9), [("crowd_box", "bury")],
            cues=[{"t": 0.0, "expression": "surprised"},
                  {"t": W("l9a", "get", 0.05 + 0.05 * k), "expression": ["star_eyes", "shocked", "grin", "surprised", "star_eyes", "cheer"][k]}])
      for k, (ch, pos) in enumerate([("toon_market_man", (3.1, 0.0, -6.7)), ("toon_market_woman_b", (6.15, 0.0, -6.9)),
                                     ("toon_farmer", (3.4, 0.0, -8.2)), ("toon_market_elder", (5.8, 0.0, -8.35)),
                                     ("toon_market_woman", (4.55, 0.0, -8.6)), ("toon_market_kid", (3.55, 0.0, -5.75))])],
    actor("pv_digger", "toon_farmer", (-7.75, 0.0, 1.05), (-6.6, 0.0, 2.2), [("bury", "well")], action="chop",
          cues=[{"t": 0.0, "expression": "nervous"}, {"t": W("l9b", "bury", 0.25), "expression": "scheming", "head": [0, 45, 0]}]),
    actor("pv_wellman", "toon_market_man", (8.0, 0.0, 3.35), (8.0, 0.0, 0.0), [("well", "sell")],
          cues=[{"t": 0.0, "expression": "nervous", "head": [18, 0, 0]},
                {"t": W("l9c", "wells.", 0.1), "expression": "happy", "head": [0, -55, 0], "head_turn": 0.25}]),
    actor("pv_seller", "toon_market_vendor", (-12.92, 0.0, 7.05), (-11.0, 0.0, 7.25), [("sell", "q2_card")],
          cues=[{"t": 0.0, "expression": "scheming"}, {"t": W("l9d", "sell", 0.2), "expression": "grin"}]),
    actor("pv_buyer", "toon_market_vendor_b", (-11.08, 0.0, 7.05), (-13.0, 0.0, 7.25), [("sell", "q2_card")],
          cues=[{"t": 0.0, "expression": "side_eye"}, {"t": W("l9d", "sell", 0.35), "expression": "smug"}]),
    # The postman: pedalling through the night, then at the shut door.
    actor("pv_post", "toon_pur_postman", (ROAD_X + 0.16, 0.24, 0.0), (ROAD_X - 20.0, 0.0, 0.0), [("postman_ride", "postman_door")],
          action="drive", cues=[{"t": 0.0, "expression": "effort"}, {"t": W("l17a", "Bengal", 0.0), "expression": "panic"}]),
    actor("pv_knock", "toon_pur_postman", (-124.55, 0.0, 0.42), (-125.35, 0.0, -0.5), [("postman_door", "switch")],
          cues=[{"t": 0.0, "expression": "nervous"},
                {"t": W("l17b", "late.", 0.0), "expression": "sad", "head": [0, -60, 0], "head_turn": 0.3}]),
    # On the train out.
    actor("pv_rider", "toon_pur_davy", (TRAIN_X, 0.78, -0.62), (TRAIN_X, 0.0, 6.0), [("train", "mountain")], action="sit",
          cues=[{"t": 0.0, "expression": "neutral"}, {"t": W("l14b", "slips", 0.2), "expression": "smug"},
                {"t": W("l14b", "Pune,", 0.1), "expression": "wink"}]),
    # Night: someone in the lane as the plane comes over.
    actor("pv_night", "toon_farmer", (-1.2, 0.0, 2.6), (0.3, 0.0, -20.0), [("flyover", "ramp_push")],
          cues=[{"t": 0.0, "expression": "sleepy"},
                {"t": W("l7a", "comes", -0.2), "expression": "shocked", "action": "look_up_shock"}]),
]

GAGS = [{"id": "field_set", "script": "gags/field.gd", "t": 0, "at": P(0, 0, 0), "params": {
    "door": W("l1a", offset=0.25), "lid": W("l1b", "AK-47s.", -0.02),
    "loop": W("l26c", offset=-0.05), "door2": W("l26c", offset=30.0),
    "rain": [W("l2a", offset=-0.2), W("l2b", "sky.", 3.0)],
    "miss": [W("l8b", offset=-0.5), W("l8b", offset=5.0)],
    "flight": W("l7a", offset=0.55),
    "crowd_lid": W("l9a", offset=0.1),
    "digger": "pv_digger", "wellman": "pv_wellman", "seller": "pv_seller", "buyer": "pv_buyer",
    "drop": W("l9c", "wells.", -0.3), "swap": W("l9d", "sell", 0.05),
    "ride": [W("l17a", offset=-0.3), W("l17b", offset=-0.05)], "postman": "pv_post",
    "knocker": "pv_knock", "knock": W("l17b", "arrived", 0.0),
    "lower": W("l14b", "slips", 0.0), "rider": "pv_rider",
}}]

_door_from = cam(P(0.35, 1.5, 4.9), P(-0.65, 1.75, -2.0), 25)
_door_to = cam(P(-0.2, 1.5, 3.4), P(-1.05, 1.75, -2.0), 27)

SHOTS = {
    "h_door": {"look": DAWN, "camera": move(_door_from, _door_to, "out")},
    "h_rifles": {"look": DAWN, "camera": move(
        cam(P(2.05, 2.05, 2.0), P(0.55, 0.3, -0.05), 36, dof={"strength": 0.35}),
        cam(P(1.5, 1.55, 1.45), P(0.55, 0.3, -0.1), 38, dof={"strength": 0.4}), "out"),
        "shake": [{"t": W("l1b", "AK-47s.", -0.28), "amount": 0.25}]},
    "h_crane": {"look": DAWN, "camera": move(
        cam(P(0.5, 3.0, 7.0), P(0.0, 5.0, -26.0), 24),
        cam(P(0.0, 15.0, 15.0), P(0.0, 3.0, -30.0), 24), "in_out")},
    "flyover": {"look": NIGHT, "camera": move(
        cam(P(0.6, 0.9, 10.0), P(0.5, 8.0, -14.0), 20),
        cam(P(0.5, 0.9, 9.0), P(0.5, 10.5, -9.0), 20), "in_out"),
        "shake": [{"t": W("l7a", "low,", 0.0), "amount": 0.55}]},
    "white_house": {"look": DAWN, "camera": move(
        cam(P(45.0, 32.0, 24.0), P(45.0, 2.0, -18.0), 30),
        cam(P(45.0, 25.0, 19.0), P(45.0, 1.5, -16.0), 30), "in_out")},
    "crowd_box": {"look": DAWN, "camera": move(
        cam(P(6.7, 2.9, -2.6), P(4.55, 0.8, -7.4), 34),
        cam(P(5.35, 3.05, -3.8), P(4.6, 0.8, -7.25), 35), "out")},
    "bury": {"look": DAWN, "camera": move(
        cam(P(-5.5, 1.7, 4.9), P(-7.35, 0.75, 1.55), 32),
        cam(P(-5.9, 1.5, 4.25), P(-7.4, 0.75, 1.5), 33), "in_out")},
    "well": {"look": DAWN, "camera": move(
        cam(P(11.4, 3.1, 4.7), P(8.0, 0.85, 2.65), 32),
        cam(P(10.9, 3.3, 4.1), P(8.0, 0.7, 2.5), 33), "in_out"),
        "shake": [{"t": W("l9c", "wells.", 0.15), "amount": 0.2}]},
    "sell": {"look": DAWN, "camera": move(
        cam(P(-11.4, 2.1, 11.7), P(-12.0, 0.95, 7.1), 29),
        cam(P(-12.1, 1.95, 11.0), P(-12.0, 1.0, 7.1), 30), "in_out")},
    "postman_ride": {"look": NIGHT, "camera": move(
        cam(P(ROAD_X - 2.6, 1.15, 4.2), P(ROAD_X - 0.15, 1.15, 0.0), 32),
        cam(P(ROAD_X - 1.2, 1.35, 4.0), P(ROAD_X, 1.15, 0.0), 32), "linear")},
    "postman_door": {"look": NIGHT, "camera": move(
        cam(P(-126.2, 1.75, 4.8), P(-124.1, 1.7, -1.5), 29),
        cam(P(-125.9, 1.65, 4.0), P(-124.35, 1.65, -1.5), 30), "in_out")},
    "train": {"look": NIGHT, "camera": move(
        cam(P(TRAIN_X + 0.9, 2.15, 4.4), P(TRAIN_X, 1.9, -0.2), 48),
        cam(P(TRAIN_X + 0.15, 2.0, 3.4), P(TRAIN_X, 1.88, -0.2), 52), "out")},
    "marga_house": {"look": NIGHT, "camera": move(
        cam(P(45.0, 2.4, -5.0), P(45.0, 6.6, -34.0), 32),
        cam(P(45.0, 3.2, -12.0), P(45.0, 6.4, -34.0), 34), "in_out")},
    "loop_door": {"look": DAWN, "camera": move(
        cam(P(0.75, 1.5, 5.8), P(-0.5, 1.8, -2.0), 25), _door_from, "in_out")},
}

PLACE = {"gags": GAGS, "actors": ACTORS, "shots": SHOTS}
