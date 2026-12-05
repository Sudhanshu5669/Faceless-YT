"""Blender asset script: the Indian black roadster bicycle with its rear carrier (run headless).

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/nirma_surf/blender/bicycle.py -- [OUT_DIR] [--preview]

Writes OUT_DIR/bicycle.glb (default incoming/nirma_surf/blender/), plus bicycle_preview_*.png with --preview.

The classic gents' roadster ("Hero", "Atlas", "Avon" and the rest): a black steel diamond frame, 28-inch wheels with 36
spokes and a thin chrome rim, rod brakes, a swept-back "north road" handlebar with a brass bell and a small headlamp, a
sprung leather saddle, full mudguards, a chain guard, a rear carrier with its spring clip, a folded kickstand.
Length ~1.78 m, wheel diameter 0.71 m. Forward is Blender +X (glTF +X), up is Blender +Z (glTF +Y), the rider's left is
Blender -Y.

Hierarchy (for Godot): bicycle (root, origin on the ground under the bottom bracket's rear) > body (frame, rear
mudguard, carrier, saddle, chain guard, kickstand) > wheel_r (spins about local Y; origin on the rear axle) >
steer (fork, handlebar, front mudguard, lamp, bell; rotate about the head-tube axis: Z of the empty, which is tilted)
> wheel_f (spins about local Y) > crank (chainring, arms, pedals; spins about local Y; origin on the bottom bracket).
Anchors (empties): carrier_top (the centre of the rack platform, to stack packets on), saddle_top, grip_l, grip_r
(hand targets), pedal_l, pedal_r (foot targets), bell_lever, ground.
Materials (override by name in Godot): paint, chrome, steel_dark, rubber, leather, brass, glass, red.
Deterministic (no randomness).
"""
import math
import sys
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PREVIEW = "--preview" in ARGS
ARGS = [a for a in ARGS if a != "--preview"]
REPO = Path(__file__).resolve().parents[3]
OUT = Path(ARGS[0]) if ARGS else REPO / "incoming" / "nirma_surf" / "blender"
OUT.mkdir(parents=True, exist_ok=True)

MATS = {}


def clear():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for coll in (bpy.data.meshes, bpy.data.materials, bpy.data.curves):
        for d in list(coll):
            coll.remove(d)
    MATS.clear()


def mat(name, rgb, rough=0.5, metal=0.0):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get("Principled BSDF")
    b.inputs["Base Color"].default_value = (*rgb, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    MATS[name] = m
    return m


def materials():
    mat("paint", (0.012, 0.012, 0.014), 0.28, 0.0)        # black enamel
    mat("chrome", (0.40, 0.41, 0.43), 0.3, 0.85)
    mat("steel_dark", (0.09, 0.09, 0.095), 0.42, 0.9)
    mat("rubber", (0.018, 0.017, 0.016), 0.85, 0.0)
    mat("leather", (0.20, 0.085, 0.032), 0.55, 0.0)
    mat("brass", (0.70, 0.50, 0.17), 0.3, 1.0)
    mat("glass", (0.85, 0.88, 0.90), 0.05, 0.0)
    mat("red", (0.55, 0.02, 0.02), 0.35, 0.0)


class Parts:
    """Collects mesh objects per material, then joins each material's objects into one mesh."""

    def __init__(self, name):
        self.name = name
        self.by_mat = {}

    def add(self, ob, material):
        ob.data.materials.clear()
        ob.data.materials.append(MATS[material])
        for p in ob.data.polygons:
            p.use_smooth = True
        self.by_mat.setdefault(material, []).append(ob)
        return ob

    def build(self, parent):
        out = []
        for material, obs in self.by_mat.items():
            bpy.ops.object.select_all(action="DESELECT")
            for o in obs:
                o.select_set(True)
            bpy.context.view_layer.objects.active = obs[0]
            if len(obs) > 1:
                bpy.ops.object.join()
            joined = bpy.context.view_layer.objects.active
            joined.name = f"{self.name}_{material}"
            joined.data.name = joined.name
            set_parent(joined, parent)
            out.append(joined)
        return out


def set_parent(ob, parent):
    ob.parent = parent
    ob.matrix_parent_inverse = parent.matrix_world.inverted()


def empty(name, at, parent=None, rot=(0, 0, 0), kind="PLAIN_AXES", size=0.04):
    e = bpy.data.objects.new(name, None)
    e.empty_display_type = kind
    e.empty_display_size = size
    e.location = at
    e.rotation_euler = rot
    bpy.context.scene.collection.objects.link(e)
    bpy.context.view_layer.update()
    if parent is not None:
        set_parent(e, parent)
    return e


def V(x, y, z):
    return Vector((x, y, z))


def tube(a, b, r, segs=12):
    a, b = Vector(a), Vector(b)
    d = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=r, depth=d.length, location=(a + b) / 2)
    ob = bpy.context.active_object
    ob.rotation_mode = "QUATERNION"
    ob.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    ob.rotation_mode = "XYZ"
    return ob


def ball(at, r, scale=(1, 1, 1), segs=16):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=max(6, segs // 2), radius=r, location=at)
    ob = bpy.context.active_object
    ob.scale = scale
    return ob


def box(at, size, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=at, rotation=rot)
    ob = bpy.context.active_object
    ob.scale = size
    return ob


def disc(at, r, depth, axis="Y", segs=32):
    rot = {"X": (0, math.pi / 2, 0), "Y": (math.pi / 2, 0, 0), "Z": (0, 0, 0)}[axis]
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=r, depth=depth, location=at, rotation=rot)
    return bpy.context.active_object


def torus(at, major, minor, axis="Y", maj_seg=48, min_seg=10):
    rot = {"X": (0, math.pi / 2, 0), "Y": (math.pi / 2, 0, 0), "Z": (0, 0, 0)}[axis]
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=maj_seg,
                                     minor_segments=min_seg, location=at, rotation=rot)
    return bpy.context.active_object


def strip(name, centre, radius, width, a0, a1, thick=0.003, n=28):
    """A curved mudguard: an arc about the Y axis from angle a0 to a1 (radians from +X, counter-clockwise looking along -Y)."""
    bm = bmesh.new()
    rows = []
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        x, z = math.cos(a) * radius, math.sin(a) * radius
        rows.append((bm.verts.new((x, -width / 2, z)), bm.verts.new((x, width / 2, z))))
    for i in range(n):
        bm.faces.new((rows[i][0], rows[i][1], rows[i + 1][1], rows[i + 1][0]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    md = ob.modifiers.new("solid", "SOLIDIFY")
    md.thickness = thick
    md.offset = 0
    # a rolled lip along both edges
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.modifier_apply(modifier="solid")
    ob.location = centre
    return ob


R_WHEEL = 0.355          # 28-inch roadster wheel with a 40 mm tyre
AXLE_Z = R_WHEEL
RA = V(0.0, 0.0, AXLE_Z)             # rear axle
FA = V(1.12, 0.0, AXLE_Z)            # front axle
BB = V(0.52, 0.0, 0.285)             # bottom bracket
HT_TOP = V(0.945, 0.0, 0.80)         # head tube top
HT_BOT = V(0.985, 0.0, 0.625)        # head tube bottom (the fork crown sits just below)
ST_TOP = V(0.395, 0.0, 0.80)         # seat tube top (the lug)


def wheel(name, centre, paint_parts):
    p = Parts(name)
    # tyre and rim
    p.add(torus(centre, R_WHEEL - 0.021, 0.021, "Y", 64, 12), "rubber")
    p.add(torus(centre, R_WHEEL - 0.046, 0.0085, "Y", 64, 8), "chrome")
    # hub: barrel, two flanges and the axle nuts
    p.add(disc(centre, 0.017, 0.105, "Y", 20), "chrome")
    for s in (-1, 1):
        p.add(disc(centre + V(0, s * 0.036, 0), 0.034, 0.006, "Y", 24), "chrome")
        p.add(disc(centre + V(0, s * 0.062, 0), 0.011, 0.016, "Y", 8), "chrome")
    # 36 spokes: 18 each side, alternating crossing so the wheel reads as laced
    rim_r = R_WHEEL - 0.0535
    for i in range(36):
        side = -1 if i % 2 else 1
        a = (i // 2) * (2 * math.pi / 18) + (0.07 if side > 0 else -0.07) + (math.pi / 18 if side < 0 else 0)
        hub = centre + V(math.cos(a + (0.45 if i % 4 < 2 else -0.45)) * 0.034, side * 0.036,
                         math.sin(a + (0.45 if i % 4 < 2 else -0.45)) * 0.034)
        rim = centre + V(math.cos(a) * rim_r, side * 0.003, math.sin(a) * rim_r)
        p.add(tube(hub, rim, 0.0013, 4), "chrome")
    return p


def build():
    clear()
    materials()
    root = empty("bicycle", (0, 0, 0), kind="ARROWS", size=0.2)
    body_p = Parts("body")

    # ---------------------------------------------------------------- frame (a gents' diamond)
    rt = 0.0125
    body_p.add(tube(BB, ST_TOP + V(-0.015, 0, 0.0), rt + 0.001), "paint")                 # seat tube
    body_p.add(tube(ST_TOP + V(0.0, 0, -0.025), HT_TOP + V(-0.01, 0, -0.025), rt), "paint")  # top tube
    body_p.add(tube(BB, HT_BOT + V(0.0, 0, 0.03), rt + 0.002), "paint")                    # down tube
    body_p.add(tube(HT_BOT, HT_TOP + V(0.012, 0, 0.012), 0.0185), "paint")                 # head tube
    for s in (-1, 1):
        body_p.add(tube(BB, V(0, s * 0.058, AXLE_Z), 0.0095), "paint")                      # chain stays
        body_p.add(tube(ST_TOP + V(-0.0, 0, -0.04), V(0, s * 0.052, AXLE_Z + 0.005), 0.008), "paint")  # seat stays
        body_p.add(ball(V(0, s * 0.056, AXLE_Z), 0.016, (1.0, 0.7, 1.4)), "paint")           # rear drop-outs
    body_p.add(disc(BB, 0.027, 0.115, "Y", 20), "paint")                                       # bottom bracket shell
    body_p.add(ball(ST_TOP + V(0, 0, -0.025), 0.02, (1, 1, 1.1)), "paint")                    # seat lug
    body_p.add(tube(ST_TOP, ST_TOP + V(-0.025, 0, 0.17), 0.0105), "chrome")                  # seat post
    # the saddle: a sprung leather Brooks-style saddle
    sx, sz = ST_TOP.x - 0.025, ST_TOP.z + 0.215
    body_p.add(ball(V(sx - 0.015, 0, sz + 0.012), 0.075, (1.25, 0.95, 0.38)), "leather")
    body_p.add(ball(V(sx + 0.095, 0, sz + 0.006), 0.028, (1.8, 0.55, 0.34)), "leather")      # the nose
    body_p.add(ball(V(sx - 0.09, 0, sz + 0.012), 0.062, (0.85, 1.35, 0.36)), "leather")      # the wide rear
    for s in (-1, 1):
        body_p.add(tube(V(sx - 0.08, s * 0.045, sz - 0.01), V(sx + 0.09, s * 0.012, sz - 0.008), 0.0035), "steel_dark")
    for k in range(7):                                                                          # the springs
        body_p.add(torus(V(sx - 0.075, 0, sz - 0.0 - k * 0.0048 - 0.01), 0.014, 0.0026, "Z", 14, 6), "steel_dark")
    body_p.add(tube(V(sx - 0.075, 0, sz - 0.04), V(sx - 0.025, 0, ST_TOP.z + 0.17), 0.007), "steel_dark")

    # chain ring, chain and guard (on the rider's right, +Y)
    # (the ring itself is on the crank; the chain runs between the ring and the rear cog)
    cog = RA + V(0, 0.046, 0)
    ring = BB + V(0, 0.052, 0)
    body_p.add(disc(cog, 0.032, 0.006, "Y", 20), "steel_dark")
    top_a, top_b = V(ring.x - 0.0, 0.052, ring.z + 0.085), V(cog.x, 0.052, cog.z + 0.032)
    bot_a, bot_b = V(ring.x, 0.052, ring.z - 0.085), V(cog.x, 0.052, cog.z - 0.032)
    body_p.add(tube(top_a, top_b, 0.0045, 6), "steel_dark")
    body_p.add(tube(bot_a, bot_b, 0.0045, 6), "steel_dark")
    # the black enamelled chain guard, a long closed shell over the chain (its long axis runs ring -> cog)
    guard_len = math.hypot(ring.x - cog.x, ring.z - cog.z) + 0.16
    body_p.add(box(((ring.x + cog.x) / 2, 0.071, (ring.z + cog.z) / 2 + 0.01),
                   (guard_len, 0.006, 0.105), rot=(0, math.atan2(cog.z - ring.z, ring.x - cog.x), 0)), "paint")
    body_p.add(ball(V(ring.x, 0.071, ring.z), 0.105, (1.0, 0.05, 1.0)), "paint")
    body_p.add(ball(V(cog.x, 0.071, cog.z), 0.05, (1.0, 0.07, 1.0)), "paint")

    # rear mudguard and carrier
    arc = strip("rear_guard", RA + V(0, 0, 0), R_WHEEL + 0.014, 0.068, math.radians(-10), math.radians(150))
    body_p.add(arc, "paint")
    body_p.add(box(RA + V(-0.33, 0, 0.085), (0.04, 0.034, 0.006), rot=(0, 0.45, 0)), "red")                # rear reflector
    # the carrier: a flat rack of bars above the wheel with two stays and a spring-steel clip
    cz = 0.79
    cx0, cx1 = -0.215, 0.375
    for s in (-1, 1):
        body_p.add(tube(V(cx0, s * 0.072, cz), V(cx1, s * 0.072, cz), 0.0055, 8), "paint")
        body_p.add(tube(V(cx0 + 0.012, s * 0.072, cz), V(-0.012, s * 0.05, AXLE_Z + 0.01), 0.005, 8), "paint")    # stays down to the axle
        body_p.add(tube(V(cx1 - 0.075, s * 0.072, cz), V(0.38, s * 0.052, 0.725), 0.005, 8), "paint")
    for k in range(8):
        x = cx0 + k * (cx1 - cx0) / 7
        body_p.add(tube(V(x, -0.072, cz), V(x, 0.072, cz), 0.004, 6), "paint")
    body_p.add(box(V(0.10, 0, cz + 0.013), (0.20, 0.116, 0.004)), "steel_dark")                              # the spring clip's strap
    body_p.add(tube(V(0.20, -0.07, cz + 0.014), V(0.20, 0.07, cz + 0.014), 0.0035, 6), "steel_dark")

    # kickstand, folded up along the chainstay
    body_p.add(tube(V(0.24, 0.032, 0.17), V(0.05, 0.036, 0.20), 0.0065, 8), "steel_dark")

    body = empty("body", (0, 0, 0), root, kind="PLAIN_AXES")
    body_p.build(body)

    # ---------------------------------------------------------------- wheels, steering, crank
    wr = wheel("wheel_r", RA, None)
    wr_pivot = empty("wheel_r", RA, body, kind="CIRCLE", size=0.05)
    wr.build(wr_pivot)

    steer_axis = (HT_TOP - HT_BOT).normalized()
    tilt = math.atan2(HT_BOT.x - HT_TOP.x, HT_TOP.z - HT_BOT.z)             # the head tube leans back from vertical
    steer = empty("steer", HT_BOT, body, rot=(0, -tilt, 0), kind="ARROWS", size=0.1)
    st = Parts("steer")
    fork_top = HT_BOT + V(0.0, 0, -0.005)
    for s in (-1, 1):
        st.add(tube(fork_top + V(0.0, s * 0.052, 0), FA + V(0, s * 0.048, 0), 0.0095, 10), "paint")   # fork legs (raked)
    st.add(tube(fork_top + V(-0.005, -0.052, 0.005), fork_top + V(-0.005, 0.052, 0.005), 0.0105, 10), "paint")  # crown
    st.add(tube(HT_BOT, HT_TOP + V(0.012, 0, 0.012), 0.0085), "chrome")                         # steering column
    stem_top = HT_TOP + V(0.012, 0, 0.115)
    st.add(tube(HT_TOP + V(0.012, 0, 0.012), stem_top, 0.011), "chrome")                          # stem
    st.add(tube(stem_top + V(0.0, -0.035, 0.0), stem_top + V(0.0, 0.035, 0.0), 0.012), "chrome")  # stem clamp
    # north-road handlebar, swept back: the left and right halves mirror each other
    sweep = [(0.0, 0.0, 0.0), (0.012, 0.06, 0.004), (-0.012, 0.13, 0.015), (-0.075, 0.215, 0.03), (-0.165, 0.265, 0.03),
             (-0.245, 0.275, 0.02)]
    for s in (-1, 1):
        pts = [stem_top + V(x, s * y, z) for x, y, z in sweep]
        for a, b in zip(pts, pts[1:]):
            st.add(tube(a, b, 0.0098, 10), "chrome")
        for a in pts[1:-1]:
            st.add(ball(a, 0.0098, (1, 1, 1), 10), "chrome")
        g0 = pts[-1] + V(0.0, 0, 0)
        g1 = pts[-1] + V(-0.015, s * 0.0, 0)
        st.add(tube(pts[-2] + (pts[-1] - pts[-2]) * 0.45, pts[-1] + (pts[-1] - pts[-2]) * 0.12, 0.0145, 12), "rubber")   # grips
        # brake lever and the rod that runs down the fork (rod brakes): rider's right = front brake
        lever_at = pts[-2] + (pts[-1] - pts[-2]) * 0.1
        st.add(tube(lever_at + V(0.005, 0, -0.008), lever_at + V(0.06, s * -0.012, -0.035), 0.0045, 6), "steel_dark")
    # the front brake rod down the right side of the fork to the stirrup on the rim
    st.add(tube(stem_top + V(0.0, 0.06, -0.015), HT_BOT + V(0.04, 0.08, 0.0), 0.0025, 6), "steel_dark")
    st.add(tube(HT_BOT + V(0.04, 0.08, 0.0), FA + V(0.012, 0.075, 0.30), 0.003, 6), "steel_dark")
    for s in (-1, 1):
        st.add(tube(FA + V(0.012, s * 0.058, 0.295), FA + V(0.012, s * 0.058, 0.352), 0.0035, 6), "steel_dark")   # stirrup arms
        st.add(box(FA + V(0.012, s * 0.043, 0.325), (0.016, 0.004, 0.03)), "rubber")                                  # brake blocks
    # headlamp on the crown, with a glass lens
    lamp = FA + V(0.0, 0, 0.36) + V(-0.13, 0, 0.14)
    st.add(ball(lamp, 0.044, (0.7, 1.0, 1.0)), "chrome")
    st.add(ball(lamp + V(0.027, 0, 0), 0.03, (0.45, 1.0, 1.0)), "glass")
    st.add(tube(lamp + V(-0.01, 0, -0.04), HT_BOT + V(0.02, 0, 0.02), 0.004, 8), "steel_dark")
    # the front mudguard (it turns with the fork) and its stays
    st.add(strip("front_guard", FA, R_WHEEL + 0.014, 0.066, math.radians(8), math.radians(142)), "paint")
    for s in (-1, 1):
        st.add(tube(FA + V(0, s * 0.036, 0.0), FA + V(-0.095, s * 0.036, 0.362), 0.0028, 6), "chrome")
    # the bell: a brass dome on the left of the stem with its thumb lever
    bell_at = stem_top + V(0.02, -0.075, 0.032)
    st.add(ball(bell_at, 0.032, (1.0, 1.0, 0.75), 20), "brass")
    st.add(disc(bell_at + V(0, 0, -0.012), 0.033, 0.004, "Z", 20), "chrome")
    st.add(tube(bell_at + V(0, 0, -0.02), stem_top + V(0.0, -0.02, 0.0), 0.0045, 6), "chrome")
    st.add(tube(bell_at + V(0.0, 0.0, -0.02), bell_at + V(0.03, -0.03, -0.01), 0.0035, 6), "steel_dark")
    st.build(steer)

    wf = wheel("wheel_f", FA, None)
    wf_pivot = empty("wheel_f", FA, steer, kind="CIRCLE", size=0.05)
    wf.build(wf_pivot)

    crank = empty("crank", BB, body, kind="CIRCLE", size=0.05)
    cp = Parts("crank")
    cp.add(disc(BB + V(0, 0.052, 0), 0.095, 0.004, "Y", 40), "steel_dark")          # chain ring
    cp.add(torus(BB + V(0, 0.052, 0), 0.07, 0.004, "Y", 36, 6), "steel_dark")
    cp.add(tube(BB + V(0, 0.07, 0), BB + V(0, -0.07, 0), 0.0075, 10), "chrome")      # spindle
    for s, ang in ((1, 0.0), (-1, math.pi)):
        far = BB + V(math.cos(ang - math.radians(48)) * 0.17, s * 0.075, math.sin(ang - math.radians(48)) * 0.17)
        cp.add(tube(BB + V(0, s * 0.075, 0), far, 0.011, 8), "chrome")
        cp.add(box(far + V(0, s * 0.04, 0), (0.095, 0.078, 0.018)), "rubber")
        cp.add(box(far + V(0, s * 0.04, 0.0), (0.1, 0.08, 0.012)), "steel_dark")
    cp.build(crank)

    # ---------------------------------------------------------------- anchors for the engine
    empty("carrier_top", V(0.08, 0, 0.815), body)
    empty("saddle_top", V(sx - 0.015, 0, sz + 0.05), body)
    empty("grip_l", stem_top + V(-0.205, -0.272, 0.025), steer)
    empty("grip_r", stem_top + V(-0.205, 0.272, 0.025), steer)
    empty("bell_lever", bell_at + V(0.03, 0, 0.0), steer)
    empty("pedal_r", BB + V(math.cos(-math.radians(48)) * 0.17, 0.115, math.sin(-math.radians(48)) * 0.17), crank)
    empty("pedal_l", BB + V(math.cos(math.pi - math.radians(48)) * 0.17, -0.115, math.sin(math.pi - math.radians(48)) * 0.17), crank)
    empty("ground", V(0.56, 0, 0.0), root)
    # rolling: the rider-less bike sits upright on the ground (the lowest tyre point is z = 0)
    return root


def export(name):
    path = str(OUT / f"{name}.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True, use_selection=False)
    print("wrote", path)


def preview(suffix, eye, target, lens=50):
    sc = bpy.context.scene
    engines = {e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items}
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in engines else "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = 1400, 900
    if sc.world is None or sc.world.name != "preview_w":
        w = bpy.data.worlds.new("preview_w")
        w.use_nodes = True
        w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.68, 0.76, 1)
        w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
        sc.world = w
        me = bpy.data.meshes.new("ground")
        bm = bmesh.new()
        bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=6)
        bm.to_mesh(me)
        bm.free()
        g = bpy.data.objects.new("ground_plane", me)
        sc.collection.objects.link(g)
        gm = bpy.data.materials.new("ground")
        gm.use_nodes = True
        gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.4, 0.38, 0.34, 1)
        g.data.materials.append(gm)
        sun = bpy.data.lights.new("sun", "SUN")
        sun.energy = 3.0
        so = bpy.data.objects.new("sun", sun)
        so.rotation_euler = (math.radians(50), math.radians(10), math.radians(-35))
        sc.collection.objects.link(so)
    cam = bpy.data.objects.get("cam") or bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    if cam.name not in sc.collection.objects:
        sc.collection.objects.link(cam)
    cam.data.lens = lens
    cam.location = eye
    cam.rotation_euler = (Vector(target) - Vector(eye)).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.filepath = str(OUT / f"bicycle_preview_{suffix}.png")
    bpy.ops.render.render(write_still=True)
    print("preview", sc.render.filepath)


if __name__ == "__main__":
    build()
    export("bicycle")
    if PREVIEW:
        preview("side", (0.56, -3.4, 0.55), (0.56, 0, 0.5), 50)
        preview("front34", (3.1, -2.2, 1.4), (0.5, 0, 0.55), 50)
        preview("rear34", (-2.4, 2.1, 1.5), (0.4, 0, 0.6), 50)
        preview("bars", (1.55, -0.9, 1.25), (0.9, 0, 0.9), 70)
