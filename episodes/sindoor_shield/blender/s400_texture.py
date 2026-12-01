"""Texture the untextured S-400 launcher (sami1230, CC BY) and export it for Godot.

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/sindoor_shield/blender/s400_texture.py -- [--preview] [--res 4096]

In:  incoming/sindoor_shield/sketchfab/s400/scene.gltf (150 meshes, one blank material, ~970k faces, 0.27 scale)
Out: incoming/sindoor_shield/blender/s400.glb (+ s400_preview_*.png with --preview)

What it does:
- scales to real size (4.0x: 14.6 m tractor + trailer, 2.96 m wide) and turns it so the cab faces +X;
- splits the canister erector (the four canisters and their frame) from the vehicle and gives it its own hinge
  node `erector` at the trailer's rear, so Godot can raise the canisters to the vertical launch position;
- sorts faces into materials: `paint` (baked atlas), `rubber` (tyres: faces far from each axle), `glass` (forward and
  side facing faces of the cab's window band), `metal` (small round fittings);
- decimates to a hero budget, unwraps, and bakes the paint in Cycles: Russian/Indian army olive with a slight tone
  per part, grime in the crevices (AO), dust and mud on the lower body and wheel arches, worn paint on sharp edges
  (pointiness), streaks down the canisters; roughness baked alongside.
Deterministic (fixed noise seeds, no randomness).
"""
import math
import sys
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector, Matrix

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PREVIEW = "--preview" in ARGS
RES = int(ARGS[ARGS.index("--res") + 1]) if "--res" in ARGS else 4096
REPO = Path(__file__).resolve().parents[3]
SRC = REPO / "incoming" / "sindoor_shield" / "sketchfab" / "s400" / "scene.gltf"
OUT = REPO / "incoming" / "sindoor_shield" / "blender"
OUT.mkdir(parents=True, exist_ok=True)
SCALE = 4.0
DECIMATE = 0.4

# Source-space landmarks (metres in the source file, before scaling): the long axis is Y, the cab is at -Y.
AXLES_Y = (-3.79, -2.76, -2.41, -1.30, -0.97)
WHEEL_Z = 0.16
TYRE_R = 0.10


def clear():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)


def gpu_cycles():
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    prefs = bpy.context.preferences.addons["cycles"].preferences
    for kind in ("OPTIX", "CUDA"):
        try:
            prefs.compute_device_type = kind
            prefs.get_devices()
            if any(d.type == kind for d in prefs.devices):
                for d in prefs.devices:
                    d.use = d.type == kind
                sc.cycles.device = "GPU"
                print("S400 bake device", kind)
                return
        except TypeError:
            continue
    sc.cycles.device = "CPU"
    print("S400 bake device CPU")


def world_bbox(o):
    return [o.matrix_world @ Vector(c) for c in o.bound_box]


def centre(o):
    bb = world_bbox(o)
    return sum(bb, Vector()) / 8


def is_erector(o):
    """The canisters and their frame: the long, high parts over the trailer (behind the tractor)."""
    bb = world_bbox(o)
    c = sum(bb, Vector()) / 8
    zmin = min(p.z for p in bb)
    length = max(p.y for p in bb) - min(p.y for p in bb)
    return c.z > 0.5 and zmin > 0.38 and c.y > -3.45 and (length > 0.35 or c.z > 0.58)


def make_mats():
    def principled(name, rgb, rough, metal=0.0):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*rgb, 1)
        b.inputs["Roughness"].default_value = rough
        b.inputs["Metallic"].default_value = metal
        return m
    return {
        "paint": principled("paint", (0.2, 0.23, 0.12), 0.6),
        "rubber": principled("rubber", (0.028, 0.027, 0.025), 0.93),
        "glass": principled("glass", (0.02, 0.03, 0.035), 0.06, 0.2),
        "metal": principled("metal", (0.25, 0.25, 0.24), 0.4, 0.85),
    }


def classify(ob, mats, T, cab_front_x=None):
    """Assign each face of the joined mesh a material by where it is and which way it faces."""
    order = ["paint", "rubber", "glass", "metal"]
    ob.data.materials.clear()
    for k in order:
        ob.data.materials.append(mats[k])
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    mw = ob.matrix_world
    # Landmarks in world space after the transform (the source wheel centres through T).
    axles = [T @ Vector((0, y, WHEEL_Z)) for y in AXLES_Y]
    # The tyre's radius per axle = the axle's height above the ground plane (z = 0 in the source).
    radii = [a.z for a in axles]
    print("S400 tyre radii", [round(x, 2) for x in radii], "axle z", round(axles[0].z, 2))
    counts = dict.fromkeys(order, 0)
    for f in bm.faces:
        p = mw @ f.calc_center_median()
        n = (mw.to_3x3() @ f.normal).normalized()
        mi = 0
        for a, R in zip(axles, radii):
            dx, dz = p.x - a.x, p.z - a.z
            r = math.hypot(dx, dz)
            if R > 0 and R * 0.66 < r < R * 1.02 and abs(p.y) > 0.18 * SCALE:
                mi = 1
                break
        if mi == 0 and cab_front_x is not None:
            # Cab windows: the band at windscreen height in the front 1.6 m, facing forward or sideways.
            if p.x > cab_front_x - 1.7 and 1.75 < p.z < 2.6 and (n.x > 0.55 or abs(n.y) > 0.8) and n.z < 0.5:
                mi = 2
        f.material_index = mi
        counts[order[mi]] += 1
    bm.to_mesh(ob.data)
    bm.free()
    print("S400 faces by material", counts)


def paint_nodes(m, lo=(0.085, 0.1, 0.045), hi=(0.12, 0.135, 0.065), wear_on=True):
    """The procedural finish that gets baked: base tone, AO grime, dust low, edge wear, streaks."""
    nt = m.node_tree
    nodes, links = nt.nodes, nt.links
    for n in list(nodes):
        if n.type != "OUTPUT_MATERIAL":
            nodes.remove(n)
    out = next(n for n in nodes if n.type == "OUTPUT_MATERIAL")
    geo = nodes.new("ShaderNodeNewGeometry")
    tex = nodes.new("ShaderNodeTexCoord")
    sep = nodes.new("ShaderNodeSeparateXYZ")
    links.new(geo.outputs["Position"], sep.inputs[0])

    def noise(scale, detail=6.0, rough=0.6, w=0.0):
        n = nodes.new("ShaderNodeTexNoise")
        n.noise_dimensions = "4D"
        n.inputs["W"].default_value = w
        n.inputs["Scale"].default_value = scale
        n.inputs["Detail"].default_value = detail
        n.inputs["Roughness"].default_value = rough
        links.new(tex.outputs["Object"], n.inputs["Vector"])
        return n

    def ramp(src, stops):
        r = nodes.new("ShaderNodeValToRGB")
        links.new(src, r.inputs[0])
        el = r.color_ramp.elements
        el[0].position, el[0].color = stops[0][0], (*stops[0][1], 1)
        el[1].position, el[1].color = stops[-1][0], (*stops[-1][1], 1)
        for pos, col in stops[1:-1]:
            e = el.new(pos)
            e.color = (*col, 1)
        return r

    def mix(a, b, fac, blend="MIX"):
        mx = nodes.new("ShaderNodeMix")
        mx.data_type = "RGBA"
        mx.blend_type = blend
        links.new(fac, mx.inputs["Factor"])
        links.new(a, mx.inputs[6])
        links.new(b, mx.inputs[7])
        return mx.outputs[2]

    # Base olive with a large mottling and a fine speckle.
    big = noise(0.35, 4, 0.5, 1.0)
    base = ramp(big.outputs["Fac"], [(0.3, lo), (0.7, hi)])
    fine = noise(5.0, 3, 0.5, 2.0)
    fine_r = ramp(fine.outputs["Fac"], [(0.35, (0.0, 0.0, 0.0)), (0.65, (1.0, 1.0, 1.0))])
    col = mix(base.outputs[0], fine_r.outputs[0], _val(nodes, 0.06), "OVERLAY")
    # Grime in crevices (ambient occlusion).
    # Grime in crevices: the AO baked beforehand into the "ao" colour attribute (bake_vertex), smoothed.
    ao = nodes.new("ShaderNodeVertexColor")
    ao.layer_name = "ao"
    ao_bw = nodes.new("ShaderNodeRGBToBW")
    links.new(ao.outputs["Color"], ao_bw.inputs[0])
    grime_f = ramp(ao_bw.outputs[0], [(0.35, (1, 1, 1)), (0.95, (0, 0, 0))])
    col = mix(col, _rgb(nodes, (0.025, 0.025, 0.018)).outputs[0], _bw(nodes, links, grime_f.outputs[0], 0.9))
    # Dust and dried mud: strongest low on the body, broken up by noise.
    height = nodes.new("ShaderNodeMapRange")
    links.new(sep.outputs["Z"], height.inputs["Value"])
    height.inputs["From Min"].default_value = 0.0
    height.inputs["From Max"].default_value = 1.6
    height.inputs["To Min"].default_value = 1.0
    height.inputs["To Max"].default_value = 0.0
    dn = noise(2.2, 6, 0.65, 3.0)
    dust_mask = nodes.new("ShaderNodeMath")
    dust_mask.operation = "MULTIPLY"
    links.new(height.outputs[0], dust_mask.inputs[0])
    dnr = ramp(dn.outputs["Fac"], [(0.38, (0, 0, 0)), (0.62, (1, 1, 1))])
    links.new(_bw(nodes, links, dnr.outputs[0], 1.0), dust_mask.inputs[1])
    dust_amt = nodes.new("ShaderNodeMath")
    dust_amt.operation = "MULTIPLY"
    dust_amt.inputs[1].default_value = 0.7
    links.new(dust_mask.outputs[0], dust_amt.inputs[0])
    col = mix(col, _rgb(nodes, (0.3, 0.26, 0.18)).outputs[0], dust_amt.outputs[0])
    # Light dust settled on upward faces everywhere.
    up = nodes.new("ShaderNodeSeparateXYZ")
    links.new(geo.outputs["Normal"], up.inputs[0])
    upr = ramp(up.outputs["Z"], [(0.75, (0, 0, 0)), (1.0, (0.18, 0.18, 0.18))])
    col = mix(col, _rgb(nodes, (0.4, 0.36, 0.27)).outputs[0], _bw(nodes, links, upr.outputs[0], 1.0))
    # Worn paint on sharp convex edges (pointiness), showing a lighter primer and a little steel.
    pt = ramp(geo.outputs["Pointiness"], [(0.56, (0, 0, 0)), (0.64, (1, 1, 1))])
    wn = noise(4.0, 3, 0.5, 4.0)
    wear = nodes.new("ShaderNodeMath")
    wear.operation = "MULTIPLY"
    links.new(_bw(nodes, links, pt.outputs[0], 1.0), wear.inputs[0])
    links.new(wn.outputs["Fac"], wear.inputs[1])
    wear_r = ramp(wear.outputs[0], [(0.28, (0, 0, 0)), (0.4, (1, 1, 1))])
    col = mix(col, _rgb(nodes, (0.2, 0.2, 0.15)).outputs[0], _bw(nodes, links, wear_r.outputs[0], 0.45 if wear_on else 0.0))
    # Rain streaks running down the canisters and the cab sides.
    sn = nodes.new("ShaderNodeTexNoise")
    sn.noise_dimensions = "4D"
    sn.inputs["W"].default_value = 5.0
    sn.inputs["Scale"].default_value = 6.0
    sn.inputs["Detail"].default_value = 3.0
    mp = nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (4.0, 4.0, 0.45)
    links.new(tex.outputs["Object"], mp.inputs["Vector"])
    links.new(mp.outputs[0], sn.inputs["Vector"])
    snr = ramp(sn.outputs["Fac"], [(0.55, (0, 0, 0)), (0.75, (1, 1, 1))])
    col = mix(col, _rgb(nodes, (0.11, 0.12, 0.07)).outputs[0], _bw(nodes, links, snr.outputs[0], 0.25))
    # Roughness: paint 0.62, dust rougher, worn edges smoother.
    rough = nodes.new("ShaderNodeMath")
    rough.operation = "ADD"
    rough.inputs[0].default_value = 0.6
    links.new(dust_mask.outputs[0], rough.inputs[1])
    emit = nodes.new("ShaderNodeEmission")
    links.new(col, emit.inputs["Color"])
    links.new(emit.outputs[0], out.inputs["Surface"])
    return col, rough.outputs[0], emit, out


def _val(nodes, v):
    n = nodes.new("ShaderNodeValue")
    n.outputs[0].default_value = v
    return n.outputs[0]


def _rgb(nodes, c):
    n = nodes.new("ShaderNodeRGB")
    n.outputs[0].default_value = (*c, 1)
    return n


def _bw(nodes, links, color_out, scale):
    """Colour ramp output -> a 0..1 factor scaled by `scale`."""
    bw = nodes.new("ShaderNodeRGBToBW")
    links.new(color_out, bw.inputs[0])
    m = nodes.new("ShaderNodeMath")
    m.operation = "MULTIPLY"
    m.inputs[1].default_value = scale
    links.new(bw.outputs[0], m.inputs[0])
    return m.outputs[0]


def densify(ob, max_len=0.2, passes=6):
    """Split long edges so a vertex-colour bake has enough vertices to hold grime and dust on big flat panels."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    for _ in range(passes):
        edges = [e for e in bm.edges if e.calc_length() > max_len]
        if not edges:
            break
        bmesh.ops.subdivide_edges(bm, edges=edges, cuts=1, use_grid_fill=True)
    # Subdividing can flip triangles; flipped ones bake dark (AO looks inward). Make every shell face outward.
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.to_mesh(ob.data)
    bm.free()
    ob.data.update()


def _blur_points(me, name, passes):
    """Average a point-domain colour attribute with its edge neighbours (removes single-vertex specks)."""
    import numpy as np
    attr = me.color_attributes[name]
    n = len(me.vertices)
    col = np.empty(n * 4, dtype=np.float32)
    attr.data.foreach_get("color", col)
    col = col.reshape(n, 4)
    ev = np.empty(len(me.edges) * 2, dtype=np.int32)
    me.edges.foreach_get("vertices", ev)
    ev = ev.reshape(-1, 2)
    deg = np.bincount(ev.ravel(), minlength=n).astype(np.float32)[:, None] + 1.0
    for _ in range(passes):
        acc = col.copy()
        np.add.at(acc, ev[:, 0], col[ev[:, 1]])
        np.add.at(acc, ev[:, 1], col[ev[:, 0]])
        col = acc / deg
    attr.data.foreach_set("color", col.ravel())


def bake_vertex(obs, mats):
    """Bake each material's procedural finish into a colour attribute (no UVs needed), then rewire every material
    as Principled with Base Color = that attribute (glTF COLOR_0; Godot multiplies it into the albedo)."""
    finishes = {
        "paint": dict(),
        "rubber": dict(lo=(0.026, 0.025, 0.023), hi=(0.04, 0.038, 0.034), wear_on=False),
        "glass": dict(lo=(0.02, 0.028, 0.034), hi=(0.03, 0.038, 0.045), wear_on=False),
        "metal": dict(lo=(0.22, 0.22, 0.21), hi=(0.3, 0.3, 0.28)),
    }
    for k, kw in finishes.items():
        if k in mats:
            paint_nodes(mats[k], **kw)
    sc = bpy.context.scene
    # 1) Ambient occlusion into a per-vertex "ao" layer (Cycles' AO bake offsets its rays properly), then blurred over
    #    the mesh so no single vertex reads as a dark speck.
    if sc.world is None:
        sc.world = bpy.data.worlds.new("bake_world")
    sc.world.light_settings.distance = 0.35
    for o in obs:
        ca = o.data.color_attributes.new("ao", "FLOAT_COLOR", "POINT")
        o.data.color_attributes.active_color = ca
    sc.cycles.samples = 128
    sc.render.bake.target = "VERTEX_COLORS"
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.bake(type="AO")
    for o in obs:
        _blur_points(o.data, "ao", 3)
    # 2) The finish (EMIT of the procedural material, which reads "ao") into "finish".
    for o in obs:
        ca = o.data.color_attributes.new("finish", "BYTE_COLOR", "CORNER")
        o.data.color_attributes.active_color = ca
    sc.cycles.samples = 128
    sc.render.bake.target = "VERTEX_COLORS"
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.bake(type="EMIT")
    rough = {"paint": 0.62, "rubber": 0.93, "glass": 0.06, "metal": 0.4}
    metal = {"paint": 0.0, "rubber": 0.0, "glass": 0.2, "metal": 0.85}
    for k, m in mats.items():
        nt = m.node_tree
        for n in list(nt.nodes):
            if n.type != "OUTPUT_MATERIAL":
                nt.nodes.remove(n)
        bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
        attr = nt.nodes.new("ShaderNodeVertexColor")
        attr.layer_name = "finish"
        nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
        bsdf.inputs["Roughness"].default_value = rough.get(k, 0.5)
        bsdf.inputs["Metallic"].default_value = metal.get(k, 0.0)
        nt.links.new(bsdf.outputs[0], next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL").inputs["Surface"])


def main():
    clear()
    bpy.ops.import_scene.gltf(filepath=str(SRC))
    bpy.context.view_layer.update()
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    erector = [o for o in meshes if is_erector(o)]
    body = [o for o in meshes if o not in erector]
    print(f"S400 erector parts {len(erector)}, body parts {len(body)}")
    # Hinge: the rear end of the erector, at the bottom of the canisters.
    ebb = [p for o in erector for p in world_bbox(o)]
    hinge_src = Vector((0.0, max(p.y for p in ebb), min(p.z for p in ebb)))
    mats = make_mats()
    # The world transform for everything: scale to metres, cab toward +X (source -Y -> +X).
    T = Matrix.Rotation(math.pi / 2, 4, "Z") @ Matrix.Scale(SCALE, 4)
    joined = []
    for name, group in (("body", body), ("erector_mesh", erector)):
        for o in group:
            o.data.materials.clear()
        bpy.ops.object.select_all(action="DESELECT")
        for o in group:
            o.select_set(True)
        bpy.context.view_layer.objects.active = group[0]
        bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
        bpy.ops.object.join()
        ob = bpy.context.view_layer.objects.active
        ob.name = name
        ob.matrix_world = T @ ob.matrix_world
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        dec = ob.modifiers.new("dec", "DECIMATE")
        dec.ratio = DECIMATE
        bpy.ops.object.modifier_apply(modifier="dec")
        cab = max(v.co.x for v in ob.data.vertices) if name == "body" else None
        classify(ob, mats, T, cab)
        joined.append(ob)
    for o in list(bpy.data.objects):
        if o.type != "MESH":
            bpy.data.objects.remove(o, do_unlink=True)
    # Ground the wheels at z = 0.
    lowest = min((o.matrix_world @ v.co).z for o in joined for v in o.data.vertices)
    for o in joined:
        o.location.z -= lowest
    bpy.context.view_layer.update()
    gpu_cycles()
    bake_vertex(joined, mats)
    # The hierarchy: s400 (root) > body, erector (hinge empty) > erector_mesh.
    root = bpy.data.objects.new("s400", None)
    bpy.context.scene.collection.objects.link(root)
    hinge = T @ hinge_src
    hinge.z -= lowest
    he = bpy.data.objects.new("erector", None)
    bpy.context.scene.collection.objects.link(he)
    he.location = hinge
    bpy.context.view_layer.update()
    body_ob, er_ob = joined
    body_ob.parent = root
    he.parent = root
    er_ob.parent = he
    er_ob.matrix_parent_inverse = he.matrix_world.inverted()
    print(f"S400 hinge at {tuple(round(v, 2) for v in hinge)}; length "
          f"{max(v.co.x for v in body_ob.data.vertices) - min(v.co.x for v in body_ob.data.vertices):.2f} m")
    path = str(OUT / "s400.glb")
    try:
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True, export_vertex_color="ACTIVE")
    except TypeError:
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=True, export_colors=True)
    print("wrote", path)
    if PREVIEW:
        preview(he)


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
    g = bpy.data.objects.new("ground", me)
    sc.collection.objects.link(g)
    gm = bpy.data.materials.new("ground")
    gm.use_nodes = True
    gm.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.4, 0.37, 0.3, 1)
    g.data.materials.append(gm)
    sun = bpy.data.lights.new("sun", "SUN")
    sun.energy = 4.0
    so = bpy.data.objects.new("sun", sun)
    sc.collection.objects.link(so)
    so.rotation_euler = (math.radians(48), 0, math.radians(-35))
    cam = bpy.data.cameras.new("cam")
    cam.lens = 32
    co = bpy.data.objects.new("cam", cam)
    sc.collection.objects.link(co)
    sc.camera = co
    for i, (pos, look, ang) in enumerate((((15, -14, 6), (0, 0, 2), 0), ((-12, -12, 4), (0, 0, 2.5), 80),
                                          ((9, -5, 2.2), (4.5, 0, 2.0), 0))):
        hinge.rotation_euler = (0, -math.radians(ang), 0)
        co.location = pos
        co.rotation_euler = (Vector(look) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = str(OUT / f"s400_preview_{i}.png")
        bpy.ops.render.render(write_still=True)
        print("wrote", sc.render.filepath)


if __name__ == "__main__":
    main()
