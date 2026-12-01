"""Decimate a heavy downloaded glTF to a render budget and export it as one GLB (textures embedded).

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/sindoor_shield/blender/decimate.py -- IN.gltf OUT.glb RATIO [SCALE]

Collapse decimation per mesh (UVs and materials kept); optional uniform SCALE (to metres); grounded at z = 0.
"""
import sys

import bpy
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
src, dst, ratio = args[0], args[1], float(args[2])
scale = float(args[3]) if len(args) > 3 else 1.0
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=src)
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
before = sum(len(o.data.polygons) for o in meshes)
for o in meshes:
    if len(o.data.polygons) > 2000:
        md = o.modifiers.new("dec", "DECIMATE")
        md.ratio = ratio
        md.use_collapse_triangulate = True
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="dec")
roots = [o for o in bpy.data.objects if o.parent is None]
for r in roots:
    r.matrix_world = Matrix.Scale(scale, 4) @ r.matrix_world
bpy.context.view_layer.update()
low = min((o.matrix_world @ Vector(c)).z for o in meshes for c in o.bound_box)
for r in roots:
    r.location.z -= low
after = sum(len(o.data.polygons) for o in meshes)
print(f"DECIMATE {before} -> {after} faces")
bpy.ops.export_scene.gltf(filepath=dst, export_format="GLB", export_apply=True)
print("wrote", dst)
