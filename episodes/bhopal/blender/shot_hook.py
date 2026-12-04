"""Shot `hook` (lines l1-l2), rendered in Blender.

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/bhopal/blender/shot_hook.py -- \
        --out DIR [--fps 30] [--pct 100] [--samples 64] [--times 0.5,3.0]

A  0 -> "had":          morning, the plant from above the basti and the gate; crane down toward the control room.
B  "had" -> "The night": the control room panel; the four safety tiles click on, one per word:
                        "four" / "safety" / "systems" / "to".
C  "The night" -> end:   match cut, same panel at night (tube lights, the window gone dark blue, sodium lamps and red
                        stack beacons outside); on "not" all four tiles die together.
"""
import argparse
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy  # noqa: E402

import lib  # noqa: E402
from lib import F, W, camera, cut, haze_box, key_emission, light, mat, sphere, sky_world, sun  # noqa: E402
import plant  # noqa: E402
import control_room  # noqa: E402


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--out", required=True)
    p.add_argument("--fps", type=int, default=30)
    p.add_argument("--pct", type=int, default=100)
    p.add_argument("--samples", type=int, default=64)
    p.add_argument("--times", default="")
    p.add_argument("--blend", default="")
    return p.parse_args(a)


def key(target, prop, keys, index=-1, interp="CONSTANT"):
    for t, v in keys:
        if index >= 0:
            getattr(target, prop)[index] = v
            target.keyframe_insert(prop, index=index, frame=F(t))
        else:
            setattr(target, prop, v)
            target.keyframe_insert(prop, frame=F(t))
    ad = target.animation_data if hasattr(target, "animation_data") else None
    for fc in lib._fcurves(ad.action if ad else None):
        for k in fc.keyframe_points:
            k.interpolation = interp


def main():
    o = args()
    sc = lib.reset()
    sh = lib.shot("hook")
    lib.SHOT.update(start=sh["start"], fps=o.fps)
    t0, t1 = sh["start"], sh["start"] + sh["dur"]
    t_had = W("l1", "had") - 0.04
    t_night = W("l2", "The") - 0.06
    t_dark = W("l2", "not")
    lit = [W("l1", "four"), W("l1", "safety"), W("l1", "systems"), W("l1", "to")]

    A = plant.build(night=True)
    cr = A["cr"]
    room = control_room.build(cr, lib.collection("control_room"))

    # --- light: morning (A, B), night (C) ---
    sky_world(17, 112, strength=0.16, aerosol=1.2)
    hz = haze_box(0.0016)
    bg = sc.world.node_tree.nodes["Background"].inputs["Strength"]
    for t, v in [(t0, 0.16), (t_night, 0.0012)]:
        bg.default_value = v
        bg.keyframe_insert("default_value", frame=F(t))
    lib._constant(sc.world.node_tree.animation_data.action)
    s = sun("sun", 17, 112, 6.5, (1.0, 0.8, 0.58))
    key(s.data, "energy", [(t0, 6.5), (t_night, 0.0)])
    moon = sun("moon", 38, 210, 0.0, (0.55, 0.65, 1.0), angle_deg=0.5)
    key(moon.data, "energy", [(t0, 0.0), (t_night, 0.12)])
    # street lamps, lamp glass and red aviation beacons on the stacks: off by day, on at night
    for ob in bpy.data.objects:
        if ob.type == "LIGHT" and ob.name.startswith("lamp_") and ob.name.endswith("_light"):
            e = ob.data.energy
            key(ob.data, "energy", [(t0, 0.0), (t_night, e)])
    key_emission(bpy.data.materials["lamp_glass"], [(t0, 0.0), (t_night, 35.0)])
    beacon = mat("beacon", (0.6, 0.05, 0.03), 0.3, emission=(1.0, 0.08, 0.04), emit=0.0)
    for nm, p in [("vgs", A["vgs"]["stack_top"]), ("flare", A["flare"]["tip"]), ("tower", A["tower"]["top"])]:
        sphere(f"beacon_{nm}", 0.18, (p[0], p[1], p[2] + 0.25), beacon, lib.collection("plant"))
        b = light(f"beacon_{nm}_light", "POINT", (p[0], p[1], p[2] + 0.6), 0.0, (1, 0.1, 0.05), size=0.2,
                  col=lib.collection("plant"))
        key(b.data, "energy", [(t0, 0.0), (t_night, 600.0)])
    key_emission(beacon, [(t0, 0.0), (t_night, 40.0)])
    # floodlights on the MIC structure (night)
    for k, (x, y, z, tx, ty) in enumerate([(-9.5, -6.5, 14, -3, -2), (9.5, -6.5, 14, 3, 0), (-17, 6, 17, -17, 9)]):
        fl = light(f"flood{k}", "SPOT", (x, y, z), 0.0, (1.0, 0.82, 0.55), size=0.3, col=lib.collection("plant"),
                   target=(tx, ty, 4), spot_deg=80, blend=0.5, volume=2.0)
        key(fl.data, "energy", [(t0, 0.0), (t_night, 9000.0)])
    # the control room: tube lights on all through (dimmer by day), the four safety tiles
    for tb in room["tubes"]:
        key(tb["light"].data, "energy", [(t0, 60.0), (t_night, 130.0)])
        key_emission(tb["mat"], [(t0, 6.0), (t_night, 12.0)])
    for k, tile in enumerate(room["tiles"]):
        key_emission(tile["mat"], [(t0, 0.0), (lit[k], 7.0), (t_dark, 0.0)])
        key(tile["glow"].data, "energy", [(t0, 0.0), (lit[k], 2.5), (t_dark, 0.0)])
    # a daylight fill through the north windows (sky light), off at night
    win = light("cr_window_fill", "AREA", ((cr["x0"] + cr["x1"]) / 2, cr["y1"] - 0.3, 1.9), 0.0, (0.85, 0.92, 1.0),
                size=(12.0, 1.4), col=lib.collection("control_room"), target=((cr["x0"] + cr["x1"]) / 2, cr["y0"], 1.2),
                shadow=False)
    key(win.data, "energy", [(t0, 900.0), (t_night, 25.0)])
    clr = light("cr_clerestory_fill", "AREA", (cr["x0"] + 0.4, (cr["y0"] + cr["y1"]) / 2, 3.3), 0.0, (0.9, 0.95, 1.0),
                size=(0.4, 8.0), col=lib.collection("control_room"), target=(cr["x0"] + 4.0, (cr["y0"] + cr["y1"]) / 2, 0.5),
                shadow=False)
    key(clr.data, "energy", [(t0, 700.0), (t_night, 0.0)])
    if room["fan"] is not None:
        fan = room["fan"]
        fan.keyframe_insert("rotation_euler", index=2, frame=F(t0))
        fan.rotation_euler.z = (t1 - t0) * 2 * math.pi * 3.2
        fan.keyframe_insert("rotation_euler", index=2, frame=F(t1))
        for fc in lib._fcurves(fan.animation_data.action):
            for kp in fc.keyframe_points:
                kp.interpolation = "LINEAR"

    # --- cameras ---
    fx, sy = room["face_x"], room["safety_y"]
    tz = 1.46
    camA = camera("camA", [(t0, (-6, -112, 30), (-2, -8, 13), 24),
                           (t_had + 0.1, (-15, -50, 7.0), (-8, -17, 6.5), 28)], dof=None)
    # B/C look along the panel toward the north window, so day and night read in the same frame
    # B/C: the tiles with the clerestory windows above them, so day and night read in the same frame
    camB = camera("camB", [(t_had, (fx + 2.5, sy - 0.9, 1.25), (fx, sy, 2.05), 27),
                           (t_night, (fx + 2.2, sy - 0.75, 1.28), (fx, sy, 2.0), 28)], dof=(2.5, 3.5))
    camC = camera("camC", [(t_night, (fx + 2.0, sy - 0.7, 1.3), (fx, sy, 1.95), 29),
                           (t1, (fx + 1.7, sy - 0.55, 1.33), (fx, sy, 1.9), 31)], dof=(1.9, 3.5))
    cut(camA, t0)
    cut(camB, t_had)
    cut(camC, t_night)

    lib.render_setup(sc, o.fps, samples=o.samples, pct=o.pct)
    sc.frame_start = 1
    sc.frame_end = int(round((t1 - t0) * o.fps))
    out = Path(o.out)
    out.mkdir(parents=True, exist_ok=True)
    if o.blend:
        bpy.ops.wm.save_as_mainfile(filepath=o.blend)
    if o.times:
        for t in [float(x) for x in o.times.split(",")]:
            f = int(round(F(t0 + t)))
            sc.frame_set(f)
            sc.render.filepath = str(out / f"still_{t:05.2f}.png")
            bpy.ops.render.render(write_still=True)
            print("STILL", sc.render.filepath)
        return
    sc.render.filepath = str(out / "####")
    bpy.ops.render.render(animation=True)


if __name__ == "__main__":
    main()
