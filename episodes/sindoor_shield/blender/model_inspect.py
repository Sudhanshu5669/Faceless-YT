"""Inspect a downloaded glTF: print size, mesh/material names, then render a lit preview still.

    "E:/Program Files/Blender/blender.exe" -b --factory-startup --python episodes/sindoor_shield/blender/model_inspect.py -- IN.gltf OUT.png [--names]
"""
import math
import sys

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
src, out = args[0], args[1]
names = "--names" in args
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=src)
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
bpy.context.view_layer.update()
lo = Vector((1e9, 1e9, 1e9))
hi = -lo
faces = 0
for o in meshes:
    faces += len(o.data.polygons)
    for c in o.bound_box:
        w = o.matrix_world @ Vector(c)
        lo = Vector(map(min, lo, w))
        hi = Vector(map(max, hi, w))
size = hi - lo
print(f"INSPECT meshes={len(meshes)} faces={faces} size=({size.x:.2f}, {size.y:.2f}, {size.z:.2f})")
mats = sorted({s.material.name for o in meshes for s in o.material_slots if s.material})
print("INSPECT materials:", mats[:60])
if names:
    for o in sorted(meshes, key=lambda o: -len(o.data.polygons))[:80]:
        bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
        c = sum(bb, Vector()) / 8
        print(f"INSPECT mesh {o.name[:40]:40} faces={len(o.data.polygons):7} centre=({c.x:.2f},{c.y:.2f},{c.z:.2f})"
              f" mats={[s.material.name for s in o.material_slots if s.material][:3]}")
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE_NEXT" if "BLENDER_EEVEE_NEXT" in {e.identifier for e in
    bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items} else "BLENDER_EEVEE"
sc.render.resolution_x, sc.render.resolution_y = 960, 640
w = bpy.data.worlds.new("w")
w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.66, 0.75, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.8
sc.world = w
sun = bpy.data.lights.new("sun", "SUN")
sun.energy = 3.5
so = bpy.data.objects.new("sun", sun)
sc.collection.objects.link(so)
so.rotation_euler = (math.radians(50), 0, math.radians(-40))
cam = bpy.data.cameras.new("cam")
cam.lens = 35
co = bpy.data.objects.new("cam", cam)
sc.collection.objects.link(co)
centre = (lo + hi) / 2
r = size.length * 0.85
co.location = centre + Vector((0.75, -0.6, 0.45)).normalized() * r
co.rotation_euler = (centre - co.location).to_track_quat("-Z", "Y").to_euler()
cam.clip_end = r * 10
sc.camera = co
sc.render.filepath = out
bpy.ops.render.render(write_still=True)
