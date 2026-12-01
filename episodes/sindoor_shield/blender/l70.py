"""Blender asset script: the Bofors 40 mm L/70 towed air-defence gun as the Indian Army fields it (run headless).

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/sindoor_shield/blender/l70.py -- [OUT_DIR] [--preview]

Writes OUT_DIR/l70.glb (default incoming/sindoor_shield/blender/), plus l70_preview.png with --preview.

The gun deployed for firing: a four-wheel, two-axle carriage lowered onto four outrigger jacks; a turntable; the
angular sheet-metal weather housing over the mount (sloped front with the barrel slot, side doors for the layers);
the 70-calibre barrel (2.8 m) with its recoil jacket and the conical flash suppressor; the 4-round clips standing in
the feed guide on top; the electro-optical sight box the Indian upgrade added on the left. Travel length ~7.3 m,
width ~2.25 m. Forward (the muzzle at zero elevation) is Blender +X.

Hierarchy (for Godot): l70 (carriage) > traverse (origin on the turntable axis; rotate about Y) > elevate (origin
at the trunnions; rotate about the local Z in Godot / Blender Y) > barrel, jacket, suppressor, feed, clips.
Materials (override by name in Godot): paint, paint_dark, metal, rubber, brass, glass, dark.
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
OUT = Path(ARGS[0]) if ARGS else REPO / "incoming" / "sindoor_shield" / "blender"
OUT.mkdir(parents=True, exist_ok=True)

MATS = {}


def clear():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for coll in (bpy.data.meshes, bpy.data.materials):
        for d in list(coll):
            coll.remove(d)
    MATS.clear()


def mat(name, rgb, rough=0.6, metal=0.0):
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


def finish(ob, material, bevel=0.0, segs=2, smooth=True):
    ob.data.materials.clear()
    ob.data.materials.append(material)
    if bevel > 0:
        md = ob.modifiers.new("bevel", "BEVEL")
        md.width = bevel
        md.segments = segs
        md.limit_method = "ANGLE"
    for p in ob.data.polygons:
        p.use_smooth = smooth
    return ob


def new_obj(name, me):
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def box(name, size, at, material, bevel=0.015, rot=(0, 0, 0)):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=Vector(size), verts=bm.verts)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    ob.location = at
    ob.rotation_euler = rot
    return finish(ob, material, bevel, smooth=False)


def cyl(name, r, depth, at, material, axis="Z", segs=32, bevel=0.0, r2=None, rot=None):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=segs, radius1=r, radius2=r if r2 is None else r2, depth=depth)
    bm.to_mesh(me)
    bm.free()
    ob = new_obj(name, me)
    ob.location = at
    ob.rotation_euler = rot or {"X": (0, math.pi / 2, 0), "Y": (math.pi / 2, 0, 0), "Z": (0, 0, 0)}[axis]
    return finish(ob, material, bevel)


def hull(name, verts, faces, material, bevel=0.012):
    """A closed solid from explicit vertices (the angular housing plates)."""
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    me.update()
    ob = new_obj(name, me)
    return finish(ob, material, bevel, smooth=False)


def empty(name, at, parent=None):
    e = bpy.data.objects.new(name, None)
    e.location = at
    bpy.context.scene.collection.objects.link(e)
    if parent:
        e.parent = parent
        e.location = Vector(at) - parent.matrix_world.translation
    bpy.context.view_layer.update()
    return e


def parent_all(objs, parent):
    bpy.context.view_layer.update()
    inv = parent.matrix_world.inverted()
    for ob in objs:
        mw = ob.matrix_world.copy()
        ob.parent = parent
        ob.matrix_world = mw
        ob.matrix_parent_inverse.identity()
        ob.matrix_basis = inv @ mw


def wheel(name, at, paint_m, rubber, metal):
    """A carriage wheel (axis Y): tyre with tread blocks, a steel disc, the hub."""
    out = []
    R, w = 0.45, 0.28
    out.append(cyl(name + "_tyre", R, w, at, rubber, "Y", 40, 0.04))
    for k in range(30):
        a = 2 * math.pi * k / 30
        out.append(box(f"{name}_tr{k}", (0.07, w * 0.9, 0.03),
                       (at[0] + math.cos(a) * (R + 0.008), at[1], at[2] + math.sin(a) * (R + 0.008)),
                       rubber, 0.006, (0, -a + math.pi / 2, 0)))
    s = 1 if at[1] > 0 else -1
    out.append(cyl(name + "_disc", 0.3, w + 0.02, at, paint_m, "Y", 32, 0.02))
    out.append(cyl(name + "_hub", 0.11, w + 0.1, (at[0], at[1] + s * 0.02, at[2]), metal, "Y", 16, 0.01))
    for k in range(6):
        a = 2 * math.pi * k / 6
        out.append(cyl(f"{name}_nut{k}", 0.02, w + 0.06,
                       (at[0] + math.cos(a) * 0.17, at[1], at[2] + math.sin(a) * 0.17), metal, "Y", 6))
    return out


def l70():
    clear()
    paint = mat("paint", (0.20, 0.23, 0.12), 0.6)
    paint_dark = mat("paint_dark", (0.13, 0.15, 0.08), 0.7)
    metal = mat("metal", (0.18, 0.18, 0.17), 0.35, 0.85)
    rubber = mat("rubber", (0.03, 0.03, 0.03), 0.92)
    brass = mat("brass", (0.78, 0.58, 0.24), 0.28, 1.0)
    glass = mat("glass", (0.02, 0.03, 0.04), 0.05, 0.3)
    dark = mat("dark", (0.04, 0.04, 0.04), 0.6)

    root = empty("l70", (0, 0, 0))
    carriage = []

    # Carriage: the long girder platform, lowered onto its jacks (wheels just clear of the ground).
    deck_z = 0.62
    carriage.append(box("deck", (4.6, 1.5, 0.3), (0, 0, deck_z), paint, 0.03))
    carriage.append(box("deck_skirt", (4.4, 1.56, 0.08), (0, 0, deck_z - 0.17), paint_dark, 0.01))
    for x in (-2.2, 2.2):
        carriage.append(box(f"towbar_mount{x}", (0.35, 0.6, 0.22), (x, 0, deck_z - 0.02), paint, 0.02))
    carriage.append(box("towbar", (0.9, 0.1, 0.1), (2.75, 0, deck_z - 0.05), paint, 0.01, (0, 0.12, 0)))
    carriage.append(cyl("towring", 0.07, 0.04, (3.2, 0, deck_z - 0.12), metal, "Z", 16))
    # Two axles, a wheel at each end, wheels raised 4 cm.
    for x in (-1.9, 1.9):
        carriage.append(cyl(f"axle{x}", 0.06, 1.9, (x, 0, 0.49), dark, "Y", 12))
        carriage.append(box(f"spring{x}", (0.7, 1.2, 0.08), (x, 0, 0.58), dark, 0.01))
        for s in (-1, 1):
            carriage += wheel(f"w{'f' if x > 0 else 'r'}{'l' if s > 0 else 'r'}", (x, s * 1.0, 0.49),
                              paint, rubber, metal)
            # Mudguard over each wheel.
            me = bpy.data.meshes.new(f"guard{x}{s}")
            bm = bmesh.new()
            prev = None
            for i in range(13):
                a = math.pi * (0.1 + 0.8 * i / 12)
                v0 = bm.verts.new((x + math.cos(a) * 0.56, s * 0.84, 0.49 + math.sin(a) * 0.56))
                v1 = bm.verts.new((x + math.cos(a) * 0.56, s * 1.18, 0.49 + math.sin(a) * 0.56))
                if prev:
                    bm.faces.new((prev[0], prev[1], v1, v0))
                prev = (v0, v1)
            bm.to_mesh(me)
            bm.free()
            g = new_obj(f"guard{x}{s}", me)
            g.modifiers.new("thick", "SOLIDIFY").thickness = 0.03
            carriage.append(finish(g, paint, 0.008))
    # Four outriggers swung out diagonally, each ending in a screw jack on a round foot plate.
    for sx in (-1, 1):
        for sy in (-1, 1):
            base = Vector((sx * 1.2, sy * 0.6, deck_z - 0.05))
            foot = Vector((sx * 1.95, sy * 1.85, 0.06))
            mid = (base + foot) / 2
            d = foot - base
            L = d.length
            yaw = math.atan2(d.y, d.x)
            pitch = -math.atan2(d.z, math.hypot(d.x, d.y))
            carriage.append(box(f"outrigger{sx}{sy}", (L, 0.16, 0.14), tuple(mid), paint, 0.015, (0, pitch, yaw)))
            carriage.append(cyl(f"jack{sx}{sy}", 0.05, 0.5, (foot.x, foot.y, 0.3), metal, "Z", 12))
            carriage.append(cyl(f"jackhead{sx}{sy}", 0.09, 0.12, (foot.x, foot.y, 0.52), paint, "Z", 16, 0.01))
            carriage.append(cyl(f"pad{sx}{sy}", 0.24, 0.05, (foot.x, foot.y, 0.03), paint_dark, "Z", 24, 0.01))
            carriage.append(cyl(f"crank{sx}{sy}", 0.012, 0.22, (foot.x, foot.y, 0.66), metal, "X", 8))
    # Ammunition lockers along the deck.
    for s in (-1, 1):
        carriage.append(box(f"locker{s}", (0.7, 0.25, 0.22), (-1.45, s * 0.45, deck_z + 0.26), paint_dark, 0.015))
    parent_all(carriage, root)

    # Traverse: the turntable and the housing over it.
    tz = deck_z + 0.15
    trav = empty("traverse", (0.15, 0, tz), root)
    tv = []
    tv.append(cyl("turntable", 0.95, 0.1, (0.15, 0, tz + 0.05), metal, "Z", 48, 0.01))
    tv.append(cyl("ring", 1.0, 0.05, (0.15, 0, tz + 0.02), paint_dark, "Z", 48, 0.01))
    # The housing: angular sheet-metal shell. Rear wall at x=-0.9, front plate sloping back from the nose.
    x0, x1, xn = -0.95, 0.55, 1.05      # rear, top-front edge, nose at the bottom
    z0, z1, zr = tz + 0.1, tz + 1.4, tz + 1.25
    w0, w1 = 0.95, 0.72                  # half-width at the base, at the roof
    v = [
        (x0, -w0, z0), (xn, -w0, z0), (xn, w0, z0), (x0, w0, z0),          # base
        (x0, -w1, zr), (x1, -w1, z1), (x1, w1, z1), (x0, w1, zr),           # roof
        (xn, -w0 * 0.98, z0 + 0.55), (xn, w0 * 0.98, z0 + 0.55),            # nose knee
    ]
    f = [
        (0, 3, 2, 1),            # floor
        (4, 5, 6, 7),            # roof
        (0, 1, 8, 5, 4),         # left side
        (3, 7, 6, 9, 2),         # right side
        (0, 4, 7, 3),            # rear
        (1, 2, 9, 8),            # nose (vertical lower front)
        (8, 9, 6, 5),            # sloped front plate
    ]
    tv.append(hull("housing", v, f, paint))
    # The barrel slot in the sloped front (a dark recess) with its rubber dust cover.
    tv.append(box("slot", (0.62, 0.32, 0.04), (0.82, 0, tz + 1.12), dark, 0.01, (0, -0.86, 0)))
    # Side doors for the two layers, with handles and a vision window each.
    for s in (-1, 1):
        y = s * (w0 + w1) / 2 * 1.02
        tilt = s * 0.17
        tv.append(box(f"door{s}", (0.7, 0.03, 0.85), (-0.15, y, tz + 0.65), paint_dark, 0.01, (tilt, 0, 0)))
        tv.append(box(f"window{s}", (0.32, 0.035, 0.2), (-0.15, y * 1.0, tz + 0.95), glass, 0.005, (tilt, 0, 0)))
        tv.append(box(f"handle{s}", (0.14, 0.04, 0.03), (0.1, y * 1.02, tz + 0.6), metal, 0.005))
        for zz in (0.35, 0.9):
            tv.append(box(f"hinge{s}{zz}", (0.05, 0.045, 0.08), (-0.5, y * 1.01, tz + zz), metal, 0.005))
    # Rivet lines and stiffeners on the housing.
    for i in range(7):
        x = x0 + 0.1 + i * 0.2
        for s in (-1, 1):
            tv.append(cyl(f"rivet{i}{s}", 0.012, 0.02, (x, s * (w0 - 0.01), z0 + 0.05), metal, "Y", 8))
    tv.append(box("roof_rib", (1.3, 0.05, 0.04), (-0.2, 0, zr + 0.03), paint, 0.01))
    # The electro-optical sight (the Indian upgrade): a box with a dark lens on the left of the roof.
    tv.append(box("eo_box", (0.45, 0.3, 0.3), (-0.25, 0.48, zr + 0.17), paint_dark, 0.02))
    tv.append(cyl("eo_lens", 0.08, 0.04, (-0.02, 0.48, zr + 0.19), glass, "X", 24))
    tv.append(cyl("eo_hood", 0.1, 0.08, (0.0, 0.48, zr + 0.19), paint_dark, "X", 24, r2=0.11))
    tv.append(cyl("antenna", 0.008, 0.9, (-0.8, -0.55, zr + 0.45), dark, "Z", 6))
    # Fume extractor / vent and a grab rail at the back.
    tv.append(cyl("vent", 0.09, 0.12, (-0.6, -0.3, zr + 0.06), paint_dark, "Z", 16, 0.01))
    tv.append(box("rail", (0.03, 1.1, 0.03), (x0 - 0.06, 0, z0 + 0.8), metal, 0.005))
    parent_all(tv, trav)

    # Elevation: the gun on its trunnions, pivot near the front of the housing.
    pivot = Vector((0.45, 0, tz + 1.0))
    elev = empty("elevate", tuple(pivot), trav)
    gun = []
    px, pz = pivot.x, pivot.z
    gun.append(cyl("cradle", 0.2, 0.9, (px - 0.15, 0, pz), paint_dark, "X", 24, 0.02))
    gun.append(cyl("jacket", 0.13, 1.1, (px + 0.75, 0, pz), paint, "X", 28, 0.015))
    gun.append(cyl("jacket_ring", 0.145, 0.06, (px + 0.3, 0, pz), metal, "X", 28))
    gun.append(cyl("jacket_ring2", 0.145, 0.06, (px + 1.27, 0, pz), metal, "X", 28))
    # The 70-calibre barrel: 2.8 m of 40 mm bore, tapering slightly.
    gun.append(cyl("barrel", 0.055, 2.2, (px + 2.4, 0, pz), paint, "X", 24, r2=0.048))
    # The flash suppressor: the L/70's tulip cone with slots.
    gun.append(cyl("suppressor", 0.06, 0.42, (px + 3.68, 0, pz), metal, "X", 24, r2=0.105))
    gun.append(cyl("suppressor_lip", 0.11, 0.03, (px + 3.9, 0, pz), metal, "X", 24))
    for k in range(6):
        a = 2 * math.pi * k / 6
        gun.append(box(f"slot{k}", (0.3, 0.012, 0.02),
                       (px + 3.68, math.cos(a) * 0.085, pz + math.sin(a) * 0.085), dark, 0.0, (a, 0, 0)))
    # The feed guide on top of the breech, with two 4-round clips standing in it (brass cases, dark tips).
    gun.append(box("feed_guide", (0.34, 0.24, 0.55), (px - 0.25, 0, pz + 0.42), paint_dark, 0.015))
    for c, dz in ((0, 0.75), (1, 1.02)):
        for k in range(4):
            x = px - 0.37 + k * 0.08
            gun.append(cyl(f"case{c}{k}", 0.028, 0.26, (x, 0, pz + dz), brass, "Z", 12))
            gun.append(cyl(f"tip{c}{k}", 0.028, 0.1, (x, 0, pz + dz + 0.18), dark, "Z", 12, r2=0.006))
        gun.append(box(f"clip{c}", (0.34, 0.02, 0.05), (px - 0.25, 0.04, pz + dz - 0.1), metal, 0.003))
    # Recoil buffers either side of the breech.
    for s in (-1, 1):
        gun.append(cyl(f"buffer{s}", 0.045, 0.7, (px - 0.1, s * 0.2, pz - 0.08), metal, "X", 16))
    parent_all(gun, elev)
    weather({"carriage": (root, carriage), "housing": (trav, tv), "gun": (elev, gun)})
    export("l70")


def weather(groups):
    """Join each node's parts into one mesh, then bake the S-400's weathering into vertex colours."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("s400_texture", Path(__file__).resolve().parent / "s400_texture.py")
    S4 = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(S4)
    joined = []
    for name, (node, parts) in groups.items():
        for o in parts:
            for md in list(o.modifiers):
                bpy.context.view_layer.objects.active = o
                bpy.ops.object.modifier_apply(modifier=md.name)
        bpy.ops.object.select_all(action="DESELECT")
        for o in parts:
            o.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active
        ob.name = name
        S4.densify(ob, 0.15)
        joined.append(ob)
    finishes = {
        "paint": dict(),
        "paint_dark": dict(lo=(0.06, 0.07, 0.035), hi=(0.085, 0.095, 0.045)),
        "metal": dict(lo=(0.12, 0.12, 0.115), hi=(0.17, 0.17, 0.16)),
        "rubber": dict(lo=(0.026, 0.025, 0.023), hi=(0.04, 0.038, 0.034), wear_on=False),
        "brass": dict(lo=(0.62, 0.45, 0.18), hi=(0.75, 0.56, 0.24), wear_on=False),
        "glass": dict(lo=(0.02, 0.028, 0.034), hi=(0.03, 0.038, 0.045), wear_on=False),
        "dark": dict(lo=(0.03, 0.03, 0.03), hi=(0.045, 0.045, 0.045), wear_on=False),
    }
    for k, kw in finishes.items():
        S4.paint_nodes(MATS[k], **kw)
    S4.gpu_cycles()
    S4.bake_vertex(joined, {k: MATS[k] for k in finishes})
    for k, (rough, metal) in {"brass": (0.3, 1.0), "metal": (0.38, 0.85), "dark": (0.6, 0.0),
                              "paint_dark": (0.7, 0.0)}.items():
        b = next(n for n in MATS[k].node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Roughness"].default_value = rough
        b.inputs["Metallic"].default_value = metal


def export(name):
    path = str(OUT / f"{name}.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True, export_vertex_color="ACTIVE")
    print("wrote", path)


def preview():
    """A quick lit still from the front three-quarter, gun elevated 35 degrees (for eyes only)."""
    bpy.data.objects["elevate"].rotation_euler = (0, -math.radians(35), 0)
    bpy.data.objects["traverse"].rotation_euler = (0, 0, math.radians(20))
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in {e.identifier for e in
        bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items} else "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = 1280, 900
    w = bpy.data.worlds.new("w")
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.62, 0.72, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    sc.world = w
    me = bpy.data.meshes.new("ground")
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=12)
    bm.to_mesh(me)
    bm.free()
    finish(new_obj("ground", me), mat("ground", (0.42, 0.36, 0.26), 0.95))
    sun = bpy.data.lights.new("sun", "SUN")
    sun.energy = 4.0
    so = new_obj("sun", sun)
    so.rotation_euler = (math.radians(50), 0, math.radians(-40))
    cam = bpy.data.cameras.new("cam")
    cam.lens = 40
    co = new_obj("cam", cam)
    co.location = (7.5, -6.0, 3.6)
    d = Vector((0.6, 0, 1.4)) - co.location
    co.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    sc.camera = co
    sc.render.filepath = str(OUT / "l70_preview.png")
    bpy.ops.render.render(write_still=True)
    print("wrote", sc.render.filepath)


if __name__ == "__main__":
    l70()
    if PREVIEW:
        preview()
