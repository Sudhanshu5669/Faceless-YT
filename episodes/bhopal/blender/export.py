"""Export the Blender-built Bhopal plant (and the MIC control room) as glTF for Godot, which films the episode.

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/bhopal/blender/export.py

Writes (git-ignored, rebuilt by this script) to incoming/bhopal/models/:
  plant.glb              geometry, and materials reduced to name + base colour (the glTF exporter cannot carry
                         lib.mat's procedural node setups; Godot rebuilds each material)
  plant_materials.json   lib.mat's settings per material name (colour, roughness, metal, Poly Haven texture files,
                         texture scale, emission): episodes/bhopal/gags/plant.gd turns them into triplanar materials
  plant_anchors.json     named places in Godot coordinates (x, y, z) = Blender (x, z, -y)

Static pieces are merged per collection (thousands of boxes -> a few meshes). Pieces a shot animates or hides keep their
own node, by name prefix (KEEP). Lights, cameras and the grass scatter stay in Godot.
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy  # noqa: E402

import lib  # noqa: E402
import plant  # noqa: E402
import control_room  # noqa: E402

OUT = lib.ROOT / "incoming" / "bhopal" / "models"
KEEP = ("E610_", "cr_tile", "cr_tube", "cr_fan", "cr_g", "lamp_", "gate_sign", "mic_store", "store_shade")


def g(p) -> list:
    """Blender (x, y, z) -> Godot (x, y, z)."""
    return [round(p[0], 3), round(p[2], 3), round(-p[1], 3)]


def main() -> None:
    lib.reset()
    A = plant.build(night=False, grass=False)
    room = control_room.build(A["cr"], lib.collection("control_room"))
    # the liquid MIC inside E610 (shown when the cutaway opens the mound), 72 % of the diameter full
    import shot_tank
    x610, cy, zc = A["store"]["E610"]
    R = A["store"]["R"]
    shot_tank.liquid("E610_liquid", x610, cy + 0.004, zc, R - 0.03, 4.95, zc - R + 0.72 * 2 * R,
                     lib.mat("mic_liquid", (0.74, 0.7, 0.42), 0.05, alpha=0.8, emission=(0.5, 0.46, 0.2), emit=0.5),
                     lib.collection("plant"))
    sc = bpy.context.scene
    # apply modifiers first (the E610 bore is a boolean whose cutter is hidden and removed below)
    for o in [o for o in sc.objects if o.type == "MESH" and o.modifiers and o.visible_get()]:
        with bpy.context.temp_override(active_object=o, selected_objects=[o], selected_editable_objects=[o]):
            bpy.ops.object.convert(target="MESH")
    for o in list(bpy.data.objects):
        if o.type in ("LIGHT", "CAMERA") or o.hide_render or o.hide_viewport:
            if o.users_collection and all(c.name != "_library" for c in o.users_collection):
                bpy.data.objects.remove(o, do_unlink=True)
    vl = bpy.context.view_layer
    # text -> mesh, then apply modifiers (booleans, solidify), then merge the static pieces per collection
    for o in [o for o in sc.objects if o.type == "FONT" and o.visible_get()]:
        with bpy.context.temp_override(active_object=o, selected_objects=[o], selected_editable_objects=[o]):
            bpy.ops.object.convert(target="MESH")
    for col in [c for c in bpy.data.collections if c.name != "_library"]:
        objs = [o for o in col.objects if o.type == "MESH" and o.visible_get() and not o.name.startswith(KEEP)
                and o.parent is None and not o.children]
        if len(objs) < 2:
            continue
        for o in objs:
            if o.data.users > 1:
                o.data = o.data.copy()
        with bpy.context.temp_override(active_object=objs[0], selected_objects=objs, selected_editable_objects=objs):
            bpy.ops.object.join()
        objs[0].name = f"{col.name}_static"
    # materials: plain Principled with the base colour, so the glTF carries each material's name (Godot rebuilds it)
    for m in bpy.data.materials:
        if not m.use_nodes:
            continue
        nt = m.node_tree
        nt.nodes.clear()
        out = nt.nodes.new("ShaderNodeOutputMaterial")
        b = nt.nodes.new("ShaderNodeBsdfPrincipled")
        c = lib.MAT_PARAMS.get(m.name, {}).get("color", [0.6, 0.6, 0.6])
        b.inputs["Base Color"].default_value = (*c, 1)
        nt.links.new(b.outputs["BSDF"], out.inputs["Surface"])
    OUT.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / "plant.glb"), export_format="GLB", use_visible=True,
                              export_apply=True, export_materials="EXPORT", export_image_format="NONE", export_lights=False,
                              export_cameras=False, export_extras=False)
    (OUT / "plant_materials.json").write_text(json.dumps(lib.MAT_PARAMS, indent=1), encoding="utf-8")
    anchors = {}
    for k, v in A.items():
        if isinstance(v, dict):
            for kk, vv in v.items():
                if isinstance(vv, (tuple, list)) and len(vv) == 3 and all(isinstance(c, (int, float)) for c in vv):
                    anchors[f"{k}.{kk}"] = g(vv)
                elif isinstance(vv, (int, float)):
                    anchors[f"{k}.{kk}"] = vv
        elif isinstance(v, (tuple, list)) and len(v) == 3:
            anchors[k] = g(v)
    anchors["lamps"] = [g(p) for p in A.get("lamps", [])]
    anchors["room.face_x"] = room["face_x"]
    anchors["room.safety_y_godot_z"] = -room["safety_y"]
    anchors["room.tiles"] = [t["z"] for t in room["tiles"]]
    (OUT / "plant_anchors.json").write_text(json.dumps(anchors, indent=1), encoding="utf-8")
    print("EXPORTED", OUT / "plant.glb", round((OUT / "plant.glb").stat().st_size / 1e6, 1), "MB,",
          len([o for o in sc.objects if o.type == "MESH" and o.visible_get()]), "meshes,", len(lib.MAT_PARAMS), "materials")


if __name__ == "__main__":
    main()
