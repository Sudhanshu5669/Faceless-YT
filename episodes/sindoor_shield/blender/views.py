"""Orthographic side / top / front views of a glTF (workbench, flat grey) to read its parts.

    blender -b --factory-startup --python episodes/sindoor_shield/blender/views.py -- IN.gltf OUT_PREFIX
"""
import sys

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
src, prefix = args[0], args[1]
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=src)
bpy.context.view_layer.update()
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
c = (lo + hi) / 2
size = hi - lo
print(f"VIEWS bounds lo={tuple(round(v, 2) for v in lo)} hi={tuple(round(v, 2) for v in hi)}")
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "SINGLE"
sc.display.shading.show_cavity = True
sc.render.resolution_x, sc.render.resolution_y = 1400, 700
cam = bpy.data.cameras.new("cam")
cam.type = "ORTHO"
co = bpy.data.objects.new("cam", cam)
sc.collection.objects.link(co)
sc.camera = co
d = size.length * 2
cam.clip_end = d * 4
for name, offset, up in (("side", Vector((d, 0, 0)), "Y"), ("top", Vector((0, 0, d)), "Y"),
                         ("front", Vector((0, -d, 0)), "Y"), ("persp", Vector((d, -d, d * 0.6)), "Y")):
    co.location = c + offset
    co.rotation_euler = (c - co.location).to_track_quat("-Z", "Z" if name != "top" else "Y").to_euler()
    cam.ortho_scale = max(size) * 1.1
    sc.render.filepath = f"{prefix}_{name}.png"
    bpy.ops.render.render(write_still=True)
