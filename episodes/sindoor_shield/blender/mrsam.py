"""Blender asset script: the Indian MRSAM (Barak-8 land) launcher on its 8x8 truck, weathered (run headless).

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/sindoor_shield/blender/mrsam.py -- [--preview]

Writes incoming/sindoor_shield/blender/mrsam.glb (+ mrsam_preview_*.png with --preview).

The launcher as India fields it: a forward-control 8x8 cross-country truck (the BEML-Tatra class: a wide flat-fronted
cab ahead of the first axle, two front axles and two rear axles, big single tyres), a box frame on the bed holding
eight square missile canisters in two rows of four, which an erector raises to vertical at the rear for launch
(vertical launch, then the missile turns toward its target); four stabiliser jacks lowered at the corners; the
canister ends closed by frangible covers. ~10.6 m long, 2.55 m wide. Forward (the cab) is +X.

Hierarchy: mrsam (root) > body, erector (hinge at the rear of the bed; rotate about Y, negative raises) >
erector_mesh. Materials paint / rubber / glass / metal / cover, weathering baked into vertex colours (COLOR_0), the
same finish as the S-400 (s400_texture.py).
"""
import importlib.util
import math
import sys
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector

HERE = Path(__file__).resolve().parent


def _load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / f"{name}.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


L70 = _load("l70")          # box, cyl, finish, new_obj
S4 = _load("s400_texture")  # make_mats, bake_vertex, gpu_cycles
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PREVIEW = "--preview" in ARGS
OUT = HERE.parents[2] / "incoming" / "sindoor_shield" / "blender"
OUT.mkdir(parents=True, exist_ok=True)
box, cyl, finish, new_obj = L70.box, L70.cyl, L70.finish, L70.new_obj


def clear():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for coll in (bpy.data.meshes, bpy.data.materials):
        for d in list(coll):
            coll.remove(d)


def tyre(name, at, M):
    """A big single cross-country tyre (axis Y) with chevron tread, a steel wheel and hub."""
    out = []
    R, w = 0.62, 0.42
    out.append(cyl(name + "_tyre", R, w, at, M["rubber"], "Y", 48, 0.06))
    for k in range(36):
        a = 2 * math.pi * k / 36
        for s in (-1, 1):
            out.append(box(f"{name}_lug{k}{s}", (0.11, w * 0.42, 0.035),
                           (at[0] + math.cos(a) * (R + 0.01), at[1] + s * w * 0.22, at[2] + math.sin(a) * (R + 0.01)),
                           M["rubber"], 0.008, (s * 0.3, -a + math.pi / 2, 0)))
    side = 1 if at[1] > 0 else -1
    out.append(cyl(name + "_wheel", 0.36, w + 0.02, at, M["paint"], "Y", 32, 0.02))
    out.append(cyl(name + "_hub", 0.16, w + 0.1, (at[0], at[1] + side * 0.03, at[2]), M["metal"], "Y", 20, 0.015))
    for k in range(10):
        a = 2 * math.pi * k / 10
        out.append(cyl(f"{name}_nut{k}", 0.022, w + 0.07,
                       (at[0] + math.cos(a) * 0.25, at[1], at[2] + math.sin(a) * 0.25), M["metal"], "Y", 6))
    return out


def cab(M):
    """The forward-control cab: flat face, two-piece windscreen raked back, a sloping roof, side doors with windows,
    a grille band and bumper below, mirrors, a roof hatch and beacon."""
    P, G, D = M["paint"], M["glass"], M["metal"]
    out = []
    x0, x1 = 3.35, 5.25          # cab rear, cab front (bumper line beyond)
    zb, zt = 1.15, 3.25          # cab floor, roof
    W = 1.27
    # The shell, a hull with a raked upper front.
    v = [(x0, -W, zb), (x1, -W, zb), (x1, W, zb), (x0, W, zb),
         (x0, -W, zt), (x1 - 0.45, -W * 0.97, zt), (x1 - 0.45, W * 0.97, zt), (x0, W, zt),
         (x1, -W, 2.15), (x1, W, 2.15)]
    f = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 8, 5, 4), (3, 7, 6, 9, 2), (0, 4, 7, 3), (1, 2, 9, 8), (8, 9, 6, 5)]
    out.append(L70.hull("cab_shell", v, f, P, 0.03))
    # Windscreen panes on the raked face (inset), with the centre pillar.
    rake = math.atan2(0.45, zt - 2.15)
    for s in (-1, 1):
        out.append(box(f"screen{s}", (0.04, 1.08, 0.86), (x1 - 0.22, s * 0.6, 2.7), G, 0.01, (0, -rake, 0)))
        out.append(box(f"wiper{s}", (0.02, 0.5, 0.02), (x1 - 0.06, s * 0.6, 2.22), D, 0.003, (0.3 * s, -rake, 0)))
    out.append(box("pillar", (0.06, 0.1, 0.95), (x1 - 0.2, 0, 2.7), P, 0.01, (0, -rake, 0)))
    # Doors and side windows.
    for s in (-1, 1):
        y = s * (W + 0.03)
        out.append(box(f"door{s}", (1.05, 0.03, 1.55), (4.45, y, 2.05), P, 0.01))
        out.append(box(f"sidewin{s}", (0.8, 0.035, 0.6), (4.5, y * 1.002, 2.6), G, 0.006))
        out.append(box(f"handle{s}", (0.16, 0.05, 0.04), (4.05, y * 1.01, 2.1), D, 0.005))
        out.append(box(f"step{s}", (0.6, 0.3, 0.05), (4.45, s * (W - 0.05), 0.85), D, 0.01))
        out.append(box(f"step2{s}", (0.6, 0.3, 0.05), (4.45, s * (W - 0.05), 0.5), D, 0.01))
        out.append(box(f"mirror_arm{s}", (0.05, 0.35, 0.04), (5.0, s * (W + 0.15), 2.7), D, 0.005))
        out.append(box(f"mirror{s}", (0.06, 0.2, 0.36), (5.0, s * (W + 0.32), 2.6), D, 0.01))
        # Headlamps and indicators in the bumper band.
        out.append(cyl(f"lamp{s}", 0.11, 0.06, (x1 + 0.02, s * 0.95, 1.55), M["cover"], "X", 24, 0.01))
        out.append(box(f"indicator{s}", (0.04, 0.16, 0.09), (x1 + 0.02, s * 1.12, 1.55), M["cover"], 0.005))
    # Grille band, bumper, tow hooks.
    out.append(box("grille", (0.05, 1.6, 0.5), (x1 + 0.01, 0, 1.75), D, 0.01))
    for k in range(9):
        out.append(box(f"slat{k}", (0.06, 1.6, 0.03), (x1 + 0.03, 0, 1.55 + k * 0.05), P, 0.003))
    out.append(box("bumper", (0.3, 2.5, 0.3), (x1 + 0.1, 0, 1.05), P, 0.03))
    for s in (-1, 1):
        out.append(box(f"hook{s}", (0.15, 0.08, 0.12), (x1 + 0.28, s * 0.6, 1.05), D, 0.02))
    # Roof: hatch, beacon, antenna, sun visor.
    out.append(box("hatch", (0.6, 0.6, 0.06), (3.9, -0.4, zt + 0.03), P, 0.02))
    out.append(cyl("beacon", 0.07, 0.12, (3.7, 0.7, zt + 0.06), M["cover"], "Z", 16))
    out.append(cyl("antenna", 0.01, 1.6, (3.5, -1.0, zt + 0.8), D, "Z", 6))
    out.append(box("visor", (0.35, 2.4, 0.04), (x1 - 0.35, 0, zt + 0.02), P, 0.01, (0, 0.18, 0)))
    return out


def body_parts(M):
    P, D, R = M["paint"], M["metal"], M["rubber"]
    out = cab(M)
    # Chassis rails, the bed, the engine bay behind the cab, fuel tanks, toolboxes, mudguards.
    for s in (-1, 1):
        out.append(box(f"rail{s}", (9.0, 0.18, 0.32), (0.4, s * 0.5, 1.0), D, 0.01))
    out.append(box("engine", (1.0, 2.3, 1.35), (2.75, 0, 1.75), P, 0.04))
    for k in range(6):
        out.append(box(f"louvre{k}", (0.6, 0.03, 0.04), (2.75, 1.16, 1.5 + k * 0.12), D, 0.005))
    out.append(box("bed", (6.8, 2.5, 0.22), (-0.95, 0, 1.33), P, 0.02))
    out.append(box("bed_side", (6.8, 2.55, 0.18), (-0.95, 0, 1.15), P, 0.015))
    for s in (-1, 1):
        out.append(cyl(f"tank{s}", 0.28, 1.1, (1.6, s * 1.05, 0.95), P, "X", 24, 0.02))
        out.append(box(f"toolbox{s}", (0.9, 0.35, 0.45), (-0.3, s * 1.07, 0.95), P, 0.02))
        out.append(box(f"exhaust{s}", (0.12, 0.12, 0.9), (3.2, s * 1.2, 2.1), D, 0.02))
    # Axles: two front (steered), two rear. Tyres and arches.
    for x in (4.35, 2.95, -1.45, -2.85):
        out.append(cyl(f"axle{x}", 0.09, 2.0, (x, 0, 0.62), D, "Y", 12))
        out.append(box(f"diff{x}", (0.45, 0.45, 0.38), (x, 0, 0.62), D, 0.05))
        for s in (-1, 1):
            out += tyre(f"t{x}{s}", (x, s * 1.0, 0.62), M)
            out.append(box(f"arch{x}{s}", (1.45, 0.48, 0.05), (x, s * 1.0, 1.36), P, 0.01))
            out.append(box(f"flap{x}{s}", (0.04, 0.45, 0.45), (x - 0.78, s * 1.0, 0.95), R, 0.005))
    # Four stabiliser jacks lowered to the ground at the bed's corners.
    for x in (-4.1, 1.95):
        for s in (-1, 1):
            out.append(box(f"jackarm{x}{s}", (0.2, 0.55, 0.2), (x, s * 1.35, 1.0), P, 0.02))
            out.append(cyl(f"jack{x}{s}", 0.08, 0.95, (x, s * 1.55, 0.55), D, "Z", 16))
            out.append(cyl(f"jackfoot{x}{s}", 0.3, 0.06, (x, s * 1.55, 0.04), P, "Z", 24, 0.01))
    # The erector's rear hinge brackets and the ram's lower mount.
    for s in (-1, 1):
        out.append(box(f"hingebr{s}", (0.4, 0.15, 0.55), (-4.15, s * 1.0, 1.65), P, 0.02))
    out.append(box("ram_mount", (0.4, 0.5, 0.3), (-2.4, 0, 1.6), D, 0.02))
    return out


def erector_parts(M, hx, hz):
    """The canister frame lying along the bed: eight square canisters, two rows of four, in a welded frame, hinged at
    the rear (hx, hz). Canister fronts (the launch ends) point forward (+X) when stowed, up when raised."""
    P, D, C = M["paint"], M["metal"], M["cover"]
    out = []
    L, S = 5.4, 0.54           # canister length, cross-section
    x0 = hx + 0.15             # canister rear end
    for row in range(2):
        for col in range(4):
            y = (col - 1.5) * (S + 0.04)
            z = hz + 0.45 + row * (S + 0.04)
            cx = x0 + L / 2
            out.append(box(f"can{row}{col}", (L, S, S), (cx, y, z), P, 0.025))
            # Stiffening bands along each canister.
            for k in range(5):
                out.append(box(f"band{row}{col}{k}", (0.07, S + 0.03, S + 0.03), (x0 + 0.5 + k * 1.1, y, z), P, 0.01))
            # The frangible front cover and the rear cap.
            out.append(box(f"cover{row}{col}", (0.03, S * 0.86, S * 0.86), (x0 + L + 0.005, y, z), C, 0.01))
            out.append(cyl(f"rearcap{row}{col}", S * 0.4, 0.06, (x0 - 0.02, y, z), D, "X", 24))
    # The frame: side beams, cross members, the base plate on the hinge.
    span = 4 * (S + 0.04)
    for s in (-1, 1):
        for zz in (hz + 0.12, hz + 0.45 + 2 * (S + 0.04) - 0.02):
            out.append(box(f"beam{s}{zz:.2f}", (L + 0.3, 0.1, 0.12), (x0 + L / 2, s * (span / 2 + 0.05), zz), P, 0.01))
        for k in range(4):
            out.append(box(f"post{s}{k}", (0.1, 0.1, 2 * (S + 0.04) + 0.35),
                           (x0 + 0.3 + k * 1.6, s * (span / 2 + 0.05), hz + 0.45 + 0.5 * (S + 0.04)), P, 0.01))
    out.append(box("baseplate", (L + 0.2, span + 0.2, 0.12), (x0 + L / 2, 0, hz + 0.1), P, 0.015))
    out.append(cyl("hinge_tube", 0.12, span + 0.4, (hx, 0, hz), D, "Y", 24))
    # The ram (hydraulic cylinder) under the frame.
    out.append(cyl("ram", 0.11, 2.4, (hx + 1.6, 0, hz - 0.05), D, "X", 20, rot=(0, math.radians(90 - 8), 0)))
    return out


def join(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    for o in objs:
        for md in list(o.modifiers):
            bpy.context.view_layer.objects.active = o
            bpy.ops.object.modifier_apply(modifier=md.name)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return ob


def main():
    clear()
    M = S4.make_mats()
    cover = bpy.data.materials.new("cover")
    cover.use_nodes = True
    M["cover"] = cover
    body = join(body_parts(M), "body")
    hx, hz = -4.3, 1.62
    er = join(erector_parts(M, hx, hz), "erector_mesh")
    for ob in (body, er):
        S4.densify(ob)
        print("MRSAM", ob.name, len(ob.data.polygons), "faces")
    S4.gpu_cycles()
    # The bake knows paint/rubber/glass/metal; the covers get a pale weathered finish.
    S4.paint_nodes(cover, lo=(0.55, 0.56, 0.5), hi=(0.62, 0.63, 0.57), wear_on=False)
    bake_mats = {k: M[k] for k in ("paint", "rubber", "glass", "metal")}
    S4.bake_vertex([body, er], dict(bake_mats, cover=cover))
    root = bpy.data.objects.new("mrsam", None)
    bpy.context.scene.collection.objects.link(root)
    hinge = bpy.data.objects.new("erector", None)
    bpy.context.scene.collection.objects.link(hinge)
    hinge.location = (hx, 0, hz)
    bpy.context.view_layer.update()
    body.parent = root
    hinge.parent = root
    er.parent = hinge
    er.matrix_parent_inverse = hinge.matrix_world.inverted()
    path = str(OUT / "mrsam.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True, export_vertex_color="ACTIVE")
    print("wrote", path)
    if PREVIEW:
        S4.OUT = OUT
        preview(hinge)


def preview(hinge):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in {e.identifier for e in
        bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items} else "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = 1400, 800
    w = bpy.data.worlds.new("w")
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.62, 0.68, 0.78, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
    sc.world = w
    me = bpy.data.meshes.new("ground")
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=30)
    bm.to_mesh(me)
    bm.free()
    g = new_obj("ground", me)
    gm = bpy.data.materials.new("ground")
    gm.use_nodes = True
    gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.4, 0.37, 0.3, 1)
    g.data.materials.append(gm)
    sun = bpy.data.lights.new("sun", "SUN")
    sun.energy = 4.0
    so = new_obj("sun", sun)
    so.rotation_euler = (math.radians(48), 0, math.radians(-35))
    cam = bpy.data.cameras.new("cam")
    cam.lens = 30
    co = new_obj("cam", cam)
    sc.camera = co
    for i, (pos, look, ang) in enumerate((((13, -10, 4.5), (0, 0, 1.8), 0), ((-11, -11, 4), (-2, 0, 3.5), 90),
                                          ((8.5, -4, 2.3), (4.6, 0, 2.2), 0))):
        hinge.rotation_euler = (0, -math.radians(ang), 0)
        co.location = pos
        co.rotation_euler = (Vector(look) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = str(OUT / f"mrsam_preview_{i}.png")
        bpy.ops.render.render(write_still=True)
        print("wrote", sc.render.filepath)


if __name__ == "__main__":
    main()
