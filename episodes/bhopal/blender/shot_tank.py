"""Shot `tank` (line l3), rendered in Blender. Same CLI as shot_hook.py.

    "Inside tank 610 sit forty-two tonnes of methyl isocyanate, a gas twice as heavy as air."

A  start -> "sit":   morning, low dolly along the concrete mound of the MIC storage; the plate E610 lands on "tank 610".
B1 "sit" -> "of":    cutaway begins: close on the level indicator over the opened mound, rolling 00 -> 42 on
                     "forty-two" "tonnes".
B2 "of" -> "a":      pull back: the mound cut open, tank E610 in section with the liquid MIC inside ("methyl isocyanate").
C  "a" -> end:       outside again, low at the foot of the mound: a wisp from the sampling valve does not rise, it pours
                     over the lip, slides down past the E610 plate and pools on the ground on "heavy as air".
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bmesh  # noqa: E402
import bpy  # noqa: E402

import lib  # noqa: E402
from lib import F, W, camera, cut, haze_box, mat, sky_world, sun, text, box  # noqa: E402
import plant  # noqa: E402
from shot_hook import args, key  # noqa: E402


def smooth(x: float) -> float:
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def liquid(name, x, y_cut, zc, r, length, level_z, m, col):
    """The liquid MIC inside the tank: a cylinder from the cut to the north end, cut flat at the liquid level."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=64, radius1=r, radius2=r, depth=length)
    for v in bm.verts:   # axis Z -> Y, from y_cut north
        v.co = (v.co.x + x, v.co.z + length / 2 + y_cut, v.co.y + zc)
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, level_z), plane_no=(0, 0, 1), clear_outer=True)
    edges = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
    bmesh.ops.edgeloop_fill(bm, edges=edges)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(m)
    o = bpy.data.objects.new(name, me)
    col.objects.link(o)
    return o


def wisp(col, valve, y0, t_from, t_to, fps, r):
    """Heavy vapour as metaballs: blobs leave the valve, creep to the lip, fall down the face and spread on the ground."""
    mb = bpy.data.metaballs.new("wisp")
    mb.resolution, mb.render_resolution, mb.threshold = 0.12, 0.05, 0.6
    o = bpy.data.objects.new("wisp", mb)
    col.objects.link(o)
    m = bpy.data.materials.new("wisp")
    m.use_nodes = True
    N = m.node_tree.nodes
    N.remove(N["Principled BSDF"])
    pv = N.new("ShaderNodeVolumePrincipled")
    pv.inputs["Density"].default_value = 2.2
    pv.inputs["Color"].default_value = (0.95, 0.96, 0.9, 1)
    pv.inputs["Anisotropy"].default_value = 0.25
    nz = N.new("ShaderNodeTexNoise")
    nz.inputs["Scale"].default_value = 3.0
    nz.inputs["Detail"].default_value = 4
    mr = N.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value, mr.inputs["From Max"].default_value = 0.35, 0.65
    mr.inputs["To Min"].default_value, mr.inputs["To Max"].default_value = 0.4, 3.0
    m.node_tree.links.new(nz.outputs["Fac"], mr.inputs["Value"])
    m.node_tree.links.new(mr.outputs["Result"], pv.inputs["Density"])
    m.node_tree.links.new(pv.outputs["Volume"], N["Material Output"].inputs["Volume"])
    mb.materials.append(m)
    vx, vy, vz = valve
    n = 95
    life = 1.9
    for i in range(n):
        el = mb.elements.new()
        ts = t_from + (t_to - t_from) * i / n
        dx = r.uniform(-1.0, 1.0)
        reach = r.uniform(1.2, 3.4)

        def pos(t):
            a = t - ts
            if a < 0:
                return (vx, vy + 0.05, vz - 0.05), 0.0
            if a < 0.35:                             # out of the valve, sagging to the deck, toward the lip
                k = smooth(a / 0.35)
                return (vx + dx * 0.15 * k, vy - (vy - (y0 + 0.05)) * k, vz - (vz - 2.9) * k), 0.1 + 0.12 * k
            if a < 0.85:                             # over the lip and down the face, accelerating
                k = ((a - 0.35) / 0.5) ** 1.8
                return (vx + dx * (0.15 + 0.35 * k), y0 - 0.12 - 0.25 * k, 2.9 - 2.75 * k), 0.3 + 0.22 * k
            k = 1 - (1 - min(1.0, (a - 0.85) / (life - 0.85))) ** 2.5   # spreading on the ground, slowing
            return (vx + dx * (0.5 + 1.6 * k), y0 - 0.37 - reach * k, 0.12), 0.4 + 0.3 * k
        t = ts - 0.1
        while t <= ts + life + 0.05:
            p, rad = pos(t)
            el.co = p
            el.radius = max(0.001, rad)
            mb.keyframe_insert(f'elements[{i}].co', frame=F(t))
            mb.keyframe_insert(f'elements[{i}].radius', frame=F(t))
            t += 2 / fps
    return o


def main():
    o = args()
    sc = lib.reset()
    sh = lib.shot("tank")
    lib.SHOT.update(start=sh["start"], fps=o.fps)
    t0, t1 = sh["start"], sh["start"] + sh["dur"]
    t_sit = W("l3", "sit") - 0.05
    t_42s, t_42e = W("l3", "forty-two"), W("l3", "forty-two", edge="e")
    t_gas = W("l3", "a") - 0.04
    t_of = W("l3", "of") - 0.04
    t_air = W("l3", "air.")

    A = plant.build(night=False)
    st = A["store"]
    x610, cy, zc = st["E610"]
    y0, H, R = st["y0"], st["H"], st["R"]
    col = lib.collection("tank")

    # --- daylight, as in the hook ---
    sky_world(17, 112, strength=0.16, aerosol=1.2)
    # no haze box: it would turn the gas volume to speckle (lib.haze_box)
    sun("sun", 24, 200, 6.5, (1.0, 0.82, 0.6))   # from the south-east here, so the mound's face is lit
    for ob in bpy.data.objects:                      # the shade roof crowds every low angle of this shot
        if ob.name.startswith("store_shade"):
            ob.hide_render = True

    # --- the cutaway: liquid, level indicator ---
    level = zc - R + 0.72 * 2 * R
    mic = mat("mic_liquid", (0.5, 0.46, 0.22), 0.04)
    bs = mic.node_tree.nodes["Principled BSDF"]
    bs.inputs["Transmission Weight"].default_value = 0.85
    bs.inputs["IOR"].default_value = 1.42
    liquid("E610_mic", x610, cy + 0.004, zc, R - 0.03, 4.95, level, mic, col)
    M = {"box": mat("li_box", (0.36, 0.44, 0.4), 0.5, metal=0.3, grime=0.3),
         "win": mat("li_win", (0.05, 0.05, 0.05), 0.3),
         "digit": mat("li_digit", (0.95, 0.92, 0.82), 0.4, emission=(1, 0.97, 0.85), emit=1.5),
         "ink": mat("li_ink", (0.02, 0.02, 0.02), 0.6),
         "plate": mat("li_plate", (0.9, 0.9, 0.86), 0.5)}
    lx, ly, lz = x610, cy + 0.9, H
    box("li_post", (0.08, 0.08, 1.2), (lx, ly + 0.15, lz), M["box"], col)
    box("li_box", (0.72, 0.3, 0.86), (lx, ly, lz + 1.0), M["box"], col)
    box("li_plate", (0.6, 0.01, 0.16), (lx, ly - 0.155, lz + 1.64), M["plate"], col)
    text("li_title", "E610  LEVEL", (lx, ly - 0.162, lz + 1.72), 0.075, M["ink"], col)
    box("li_window", (0.52, 0.01, 0.3), (lx, ly - 0.155, lz + 1.22), M["win"], col)
    ctr = text("li_counter", "00", (lx, ly - 0.165, lz + 1.37), 0.26, M["digit"], col)
    text("li_unit", "TONNES", (lx, ly - 0.162, lz + 1.1), 0.075, M["plate"], col)

    def counter(scene, *_):
        t = t0 + (scene.frame_current - 1) / o.fps
        k = smooth((t - (t_42s - 0.25)) / (t_42e - t_42s + 0.25))
        ctr.data.body = f"{round(42 * k):02d}"
    bpy.app.handlers.frame_change_pre.append(counter)

    # hide the south block (and what sits on it) during the cutaway
    for ob in [o_ for o_ in bpy.data.objects if o_.name == "E610_cut" or o_.name.startswith("E610_sample")]:
        key(ob, "hide_render", [(t0, False), (t_sit, True), (t_gas, False)])
    # a soft key into the cut so the section reads (the mound would shade it)
    k = lib.light("cut_key", "AREA", (x610 - 1.6, cy - 2.6, 3.6), 50.0, (1.0, 0.92, 0.8), size=2.0, col=col,
                  target=(x610, cy, 1.4))
    key(k.data, "energy", [(t0, 0.0), (t_sit, 50.0), (t_gas, 0.0)])

    # --- the wisp ---
    wisp(col, st["valve"], y0, t_gas - 0.45, t_air - 0.1, o.fps, lib.rng(610, "wisp"))

    # --- cameras ---
    camA = camera("camA", [(t0, (x610 + 6.5, y0 - 3.6, 0.9), (x610 + 3.0, y0, 2.2), 26),
                           (t_sit - 0.75, (x610 + 0.7, y0 - 3.0, 1.15), (x610, y0, 2.25), 30),
                           (t_sit, (x610 + 0.5, y0 - 2.85, 1.2), (x610, y0, 2.25), 31)])
    # B1: the level indicator rolling to 42 (the cut section glows below it); B2: pull back to the whole section
    camB1 = camera("camB1", [(t_sit, (lx + 0.45, ly - 1.75, lz + 1.05), (lx, ly, lz + 1.3), 34),
                             (t_of, (lx + 0.3, ly - 1.45, lz + 1.1), (lx, ly, lz + 1.3), 36)], dof=(1.6, 2.8))
    camB = camera("camB", [(t_of, (x610 + 0.1, cy - 4.0, 2.1), (x610, cy, 2.1), 29),
                           (t_gas, (x610 + 0.15, cy - 4.8, 2.05), (x610, cy, 2.05), 28)], dof=(4.2, 5.6))
    vx = st["valve"][0]
    camC = camera("camC", [(t_gas, (vx + 0.2, y0 - 4.2, 1.0), (vx, y0, 2.7), 32),
                           (t_air, (vx + 0.25, y0 - 4.0, 0.95), (vx, y0 - 0.8, 1.05), 30),
                           (t1, (vx + 0.25, y0 - 3.95, 0.95), (vx, y0 - 0.9, 0.95), 30)], dof=(4.0, 4.0))
    cut(camA, t0)
    cut(camB1, t_sit)
    cut(camB, t_of)
    cut(camC, t_gas)

    lib.render_setup(sc, o.fps, samples=o.samples, pct=o.pct)
    sc.frame_start = 1
    sc.frame_end = int(round((t1 - t0) * o.fps))
    out = Path(o.out)
    out.mkdir(parents=True, exist_ok=True)
    if o.blend:
        bpy.ops.wm.save_as_mainfile(filepath=o.blend)
    if o.times:
        for t in [float(x) for x in o.times.split(",")]:
            sc.frame_set(int(round(F(t0 + t))))
            sc.render.filepath = str(out / f"still_{t:05.2f}.png")
            bpy.ops.render.render(write_still=True)
            print("STILL", sc.render.filepath)
        return
    sc.render.filepath = str(out / "####")
    bpy.ops.render.render(animation=True)


if __name__ == "__main__":
    main()
