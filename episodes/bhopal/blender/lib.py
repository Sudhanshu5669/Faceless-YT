"""Shared helpers for the bhopal Blender shots (runs inside Blender 5.1).

Everything is built from code, deterministically (named random.Random streams, never the global RNG), in metres,
Blender Z up. Timing comes from build/timing.json (blender/timing.py): W("l1", "four") is the spoken time of a word
on the edit timeline, in seconds; F(t) turns seconds into a frame of the shot being rendered.

Materials use box-projected textures on object coordinates, so every mesh is built with its size baked into the
vertices (object scale stays 1) and a texture keeps its real size in metres.
"""
import json
import math
import os
import random
import re
from pathlib import Path

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

ROOT = Path(__file__).resolve().parents[3]
EP = ROOT / "episodes" / "bhopal"
INC = ROOT / "incoming"
PH_TEX = {  # Poly Haven texture sets already on disk (CC0)
    "concrete": INC / "polyhaven_textures",
    "concrete_floor_worn_001": INC / "polyhaven_doom" / "textures",
    "rusty_metal_02": INC / "polyhaven_doom" / "textures",
    "metal_plate_02": INC / "polyhaven_doom" / "textures",
    "painted_plaster_wall": INC / "polyhaven_doom" / "textures",
    "dry_ground_01": INC / "polyhaven_pokhran" / "textures",
    "sandy_gravel_02": INC / "polyhaven_pokhran" / "textures",
}
PH_MODELS = [INC / "polyhaven_pokhran" / "models", INC / "polyhaven_doom" / "models", INC / "polyhaven_monalisa" / "models"]
OGA = ROOT / "godot" / "assets" / "oga_industrial"

_T = None
MAT_PARAMS: dict = {}   # every mat() call's settings, by name (export.py writes them for Godot)


def timing() -> dict:
    global _T
    if _T is None:
        _T = json.loads((EP / "build" / "timing.json").read_text(encoding="utf-8"))
    return _T


def _norm(w: str) -> str:
    return re.sub(r"[^a-z0-9]", "", w.lower())


def W(line: str, word=None, occurrence: int = 1, offset: float = 0.0, edge: str = "s") -> float:
    """Seconds (edit timeline) of a line's start, or of a word in it ("s" start / "e" end)."""
    ln = timing()["lines"][line]
    if word is None:
        return ln["start"] + offset
    want, seen = _norm(str(word)), 0
    for w in ln["words"]:
        if _norm(w["w"]) == want:
            seen += 1
            if seen == occurrence:
                return w[edge] + offset
    raise KeyError(f"word {word!r} (#{occurrence}) not in line {line}: {ln['text']}")


def shot(name: str) -> dict:
    for s in timing()["shots"]:
        if s["name"] == name:
            return s
    raise KeyError(f"no shot {name}")


SHOT = {"start": 0.0, "fps": 30}


def F(t: float) -> float:
    """Frame (1-based) of edit time t within the shot being rendered."""
    return 1 + (t - SHOT["start"]) * SHOT["fps"]


# --- scene ----------------------------------------------------------------------------------------------------------

def reset() -> bpy.types.Scene:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.unit_settings.system = "METRIC"
    return sc


def collection(name: str, parent=None) -> bpy.types.Collection:
    c = bpy.data.collections.get(name) or bpy.data.collections.new(name)
    if c.name not in (parent or bpy.context.scene.collection).children:
        (parent or bpy.context.scene.collection).children.link(c)
    return c


def render_setup(sc, fps: int, res=(1080, 1920), samples: int = 64, blur: bool = True, pct: int = 100) -> None:
    r = sc.render
    r.engine = "BLENDER_EEVEE"
    r.resolution_x, r.resolution_y, r.resolution_percentage = res[0], res[1], pct
    r.fps = fps
    r.use_motion_blur = blur
    r.motion_blur_shutter = 0.5
    r.film_transparent = False
    r.image_settings.file_format = "PNG"
    r.image_settings.color_mode = "RGB"
    e = sc.eevee
    e.taa_render_samples = samples
    e.use_raytracing = True
    e.ray_tracing_method = "SCREEN"
    e.use_shadows = True
    e.shadow_ray_count = 2
    e.shadow_step_count = 8
    e.use_volumetric_shadows = True
    e.clamp_volume_indirect = 0.0     # the factory value (1e-8) clamps all indirect light: volumes render black
    e.volumetric_tile_size = "4"
    e.volumetric_samples = 96
    e.volumetric_end = 600.0
    e.use_fast_gi = True
    e.fast_gi_method = "GLOBAL_ILLUMINATION"
    e.gi_diffuse_bounces = 3
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.exposure = 0.0
    sc.view_settings.gamma = 1.0


# --- materials ------------------------------------------------------------------------------------------------------

_MATS: dict = {}


def _img(path: Path, non_color: bool = False):
    im = bpy.data.images.load(str(path), check_existing=True)
    if non_color:
        im.colorspace_settings.name = "Non-Color"
    return im


def mat(name: str, color=(0.6, 0.6, 0.6), rough: float = 0.6, metal: float = 0.0, tex: str | None = None,
        scale: float = 1.0, tint_mix: float = 1.0, grime: float = 0.0, bump: float = 0.0, emission=None,
        emit: float = 0.0, alpha: float = 1.0, corrugate: float = 0.0, grating: float = 0.0, wave_axis: str = "X"):
    """A Principled material. tex: a Poly Haven set (diff/rough/nor, box-projected on object coords, `scale` metres per
    tile); color multiplies it (tint_mix 0..1). grime darkens by a world-scale noise. corrugate: period in metres of
    corrugated sheet bumps; grating: cell size of a floor grating (bump + dark gaps)."""
    if name in _MATS:
        return _MATS[name]
    rec = {"color": list(color), "rough": rough, "metal": metal, "scale": scale, "tint_mix": tint_mix, "grime": grime,
           "emission": list(emission) if emission else None, "emit": emit, "alpha": alpha, "corrugate": corrugate,
           "grating": grating, "wave_axis": wave_axis}
    if tex:
        for suffix, key_ in (("diff", "albedo"), ("rough", "roughness"), ("nor_gl", "normal")):
            f = next(iter(sorted(PH_TEX[tex].glob(f"{tex}_{suffix}_*k.*"))), None)
            if f:
                rec[key_] = f.relative_to(ROOT).as_posix()
    MAT_PARAMS[name] = rec
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    N, L = nt.nodes, nt.links
    b = N["Principled BSDF"]
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    base = (*color, 1.0)
    tc = N.new("ShaderNodeTexCoord")
    col_socket = None
    normal_socket = None
    if tex:
        folder = PH_TEX[tex]
        mp = N.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = (1 / scale,) * 3
        L.new(tc.outputs["Object"], mp.inputs["Vector"])

        def img(suffix, nc):
            p = next(iter(sorted(folder.glob(f"{tex}_{suffix}_*k.*"))), None)
            if p is None:
                return None
            n = N.new("ShaderNodeTexImage")
            n.image = _img(p, nc)
            n.projection = "BOX"
            n.projection_blend = 0.25
            L.new(mp.outputs["Vector"], n.inputs["Vector"])
            return n
        d = img("diff", False)
        r = img("rough", True)
        nm = img("nor_gl", True)
        if d:
            mix = N.new("ShaderNodeMix")
            mix.data_type = "RGBA"
            mix.blend_type = "MULTIPLY"
            mix.inputs["Factor"].default_value = tint_mix
            L.new(d.outputs["Color"], mix.inputs["A"])
            mix.inputs["B"].default_value = base
            col_socket = mix.outputs["Result"]
        if r:
            mr = N.new("ShaderNodeMath")
            mr.operation = "MULTIPLY"
            mr.inputs[1].default_value = rough / 0.6
            L.new(r.outputs["Color"], mr.inputs[0])
            L.new(mr.outputs["Value"], b.inputs["Roughness"])
        if nm:
            nmap = N.new("ShaderNodeNormalMap")
            nmap.inputs["Strength"].default_value = 0.8
            L.new(nm.outputs["Color"], nmap.inputs["Color"])
            normal_socket = nmap.outputs["Normal"]
    if col_socket is None:
        b.inputs["Base Color"].default_value = base
    if grime > 0:
        nz = N.new("ShaderNodeTexNoise")
        nz.inputs["Scale"].default_value = 0.35
        nz.inputs["Detail"].default_value = 8
        L.new(tc.outputs["Object"], nz.inputs["Vector"])
        ramp = N.new("ShaderNodeMapRange")
        ramp.inputs["From Min"].default_value = 0.35
        ramp.inputs["From Max"].default_value = 0.75
        ramp.inputs["To Min"].default_value = 1.0 - grime
        ramp.inputs["To Max"].default_value = 1.0
        L.new(nz.outputs["Fac"], ramp.inputs["Value"])
        gm = N.new("ShaderNodeMix")
        gm.data_type = "RGBA"
        gm.blend_type = "MULTIPLY"
        gm.inputs["Factor"].default_value = 1.0
        if col_socket is not None:
            L.new(col_socket, gm.inputs["A"])
        else:
            gm.inputs["A"].default_value = base
        cv = N.new("ShaderNodeCombineColor")
        for k in ("Red", "Green", "Blue"):
            L.new(ramp.outputs["Result"], cv.inputs[k])
        L.new(cv.outputs["Color"], gm.inputs["B"])
        col_socket = gm.outputs["Result"]
    if col_socket is not None:
        L.new(col_socket, b.inputs["Base Color"])
    height = None
    if corrugate > 0:
        wv = N.new("ShaderNodeTexWave")
        wv.wave_type = "BANDS"
        wv.bands_direction = wave_axis
        wv.wave_profile = "SIN"
        wv.inputs["Scale"].default_value = 0.6283 / corrugate  # Blender bands: period = 2*pi / (10 * scale)
        L.new(tc.outputs["Object"], wv.inputs["Vector"])
        height = wv.outputs["Fac"]
    if grating > 0:
        br = N.new("ShaderNodeTexBrick")
        br.inputs["Scale"].default_value = 1.0 / grating
        br.inputs["Mortar Size"].default_value = 0.08
        br.inputs["Color1"].default_value = (1, 1, 1, 1)
        br.inputs["Color2"].default_value = (1, 1, 1, 1)
        br.inputs["Mortar"].default_value = (0, 0, 0, 1)
        L.new(tc.outputs["Object"], br.inputs["Vector"])
        height = br.outputs["Fac"]
    if bump > 0 and height is not None:
        bp = N.new("ShaderNodeBump")
        bp.inputs["Strength"].default_value = bump
        bp.inputs["Distance"].default_value = 0.05
        L.new(height, bp.inputs["Height"])
        if normal_socket is not None:
            L.new(normal_socket, bp.inputs["Normal"])
        normal_socket = bp.outputs["Normal"]
    if normal_socket is not None:
        L.new(normal_socket, b.inputs["Normal"])
    if emission is not None:
        b.inputs["Emission Color"].default_value = (*emission, 1.0)
        b.inputs["Emission Strength"].default_value = emit
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
        m.surface_render_method = "DITHERED"
    _MATS[name] = m
    return m


def key_emission(m, keys) -> None:
    """keys: [(t, strength)] on the shot's frames, constant interpolation (a lamp snaps on/off)."""
    s = m.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"]
    for t, v in keys:
        s.default_value = v
        s.keyframe_insert("default_value", frame=F(t))
    fc = m.node_tree.animation_data.action
    _constant(fc)


def _constant(action) -> None:
    for fc in _fcurves(action):
        for k in fc.keyframe_points:
            k.interpolation = "CONSTANT"


def _fcurves(action):
    if action is None:
        return []
    if hasattr(action, "fcurves"):
        return list(action.fcurves)
    out = []
    for layer in action.layers:  # Blender 4.4+ layered actions
        for strip in layer.strips:
            for bag in strip.channelbags:
                out.extend(bag.fcurves)
    return out


# --- geometry -------------------------------------------------------------------------------------------------------

def _obj(name: str, bm, col, m, loc=(0, 0, 0), rot=(0, 0, 0), smooth=False):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    if m is not None:
        me.materials.append(m)
    o = bpy.data.objects.new(name, me)
    o.location = loc
    o.rotation_euler = rot
    (col or bpy.context.scene.collection).objects.link(o)
    return o


def box(name, size, loc, m, col=None, rot=(0, 0, 0)):
    """An axis-aligned box of `size` (x, y, z) whose base centre sits at loc (z = bottom)."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    for v in bm.verts:
        v.co = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz + sz / 2))
    return _obj(name, bm, col, m, loc, rot)


def cyl(name, r, h, loc, m, col=None, seg=24, r2=None, rot=(0, 0, 0), cap=True):
    """A cylinder (or cone with r2) standing on loc (z = bottom), axis +Z before rot."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=cap, segments=seg, radius1=r, radius2=r if r2 is None else r2, depth=h)
    for v in bm.verts:
        v.co.z += h / 2
    return _obj(name, bm, col, m, loc, rot, smooth=True)


def sphere(name, r, loc, m, col=None, seg=24):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=seg // 2, radius=r)
    return _obj(name, bm, col, m, loc, smooth=True)


def beam(name, p0, p1, w, m, col=None, h=None, seg=0):
    """A square (or round when seg>0) member from p0 to p1."""
    p0, p1 = Vector(p0), Vector(p1)
    d = p1 - p0
    ln = d.length
    bm = bmesh.new()
    if seg:
        bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=w / 2, radius2=w / 2, depth=ln)
    else:
        bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co = Vector((v.co.x * w, v.co.y * (h or w), v.co.z * ln))
    q = d.to_track_quat("Z", "Y")
    o = _obj(name, bm, col, m, (p0 + p1) / 2, q.to_euler(), smooth=bool(seg))
    return o


def pipe(name, pts, r, m, col=None, seg=12):
    """A pipe run through points (straight segments with ball joints)."""
    objs = []
    for i in range(len(pts) - 1):
        objs.append(beam(f"{name}_{i}", pts[i], pts[i + 1], 2 * r, m, col, seg=seg))
    for i in range(1, len(pts) - 1):
        objs.append(sphere(f"{name}_j{i}", r * 1.02, pts[i], m, col, seg=12))
    return objs


def text(name, body, loc, size, m, col=None, rot=(math.pi / 2, 0, 0), align="CENTER", extrude=0.0, font=None):
    cu = bpy.data.curves.new(name, "FONT")
    cu.body = body
    cu.size = size
    cu.align_x = align
    cu.align_y = "CENTER"
    cu.extrude = extrude
    if font:
        cu.font = bpy.data.fonts.load(str(font), check_existing=True)
    o = bpy.data.objects.new(name, cu)
    o.location = loc
    o.rotation_euler = rot
    o.data.materials.append(m)
    (col or bpy.context.scene.collection).objects.link(o)
    return o


def instance(src, name, loc, rot=(0, 0, 0), scale=1.0, col=None):
    """A linked duplicate of an object tree (shares mesh data)."""
    def dup(o, parent):
        n = o.copy()
        n.name = name if parent is None else f"{name}_{o.name}"
        (col or bpy.context.scene.collection).objects.link(n)
        n.parent = parent
        for c in o.children:
            dup(c, n)
        return n
    root = dup(src, None)
    root.location = loc
    root.rotation_euler = rot
    root.scale = (scale,) * 3
    return root


_GLTF: dict = {}


def gltf(path: Path, name: str, col=None):
    """Import a glTF once into a hidden library collection; returns its root (an empty) for instance()."""
    key = str(path)
    if key in _GLTF:
        return _GLTF[key]
    lib = collection("_library")
    lib.hide_render = True
    lib.hide_viewport = True
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=key)
    new = [o for o in bpy.data.objects if o not in before]
    root = bpy.data.objects.new(name, None)
    lib.objects.link(root)
    for o in new:
        for c in list(o.users_collection):
            c.objects.unlink(o)
        lib.objects.link(o)
        if o.parent is None:
            o.parent = root
    _GLTF[key] = root
    return root


def ph_model(name: str):
    for base in PH_MODELS:
        d = base / name
        if d.exists():
            return gltf(next(d.glob("*.gltf")), name)
    raise FileNotFoundError(name)


def oga(name: str):
    return gltf(OGA / f"{name}.gltf", "oga_" + name)


# --- camera ---------------------------------------------------------------------------------------------------------

def look_rot(at, target, roll: float = 0.0):
    d = Vector(target) - Vector(at)
    e = d.to_track_quat("-Z", "Y").to_euler()
    if roll:
        e.rotate(Euler((0, 0, 0)))
        e = (e.to_matrix() @ Matrix.Rotation(roll, 3, "Z")).to_euler()
    return e


def camera(name: str, keys, sensor: float = 36.0, dof=None, col=None):
    """keys: [(t, at, look_at, lens_mm)] with eased (Bezier) interpolation between them."""
    cd = bpy.data.cameras.new(name)
    cd.sensor_fit = "VERTICAL"
    cd.sensor_height = sensor  # vertical film for 9:16: lens mm reads like a full-frame horizontal lens
    cd.clip_start, cd.clip_end = 0.05, 3000
    o = bpy.data.objects.new(name, cd)
    (col or bpy.context.scene.collection).objects.link(o)
    prev = None
    for t, at, target, lens in keys:
        o.location = at
        e = look_rot(at, target)
        if prev is not None:
            e.make_compatible(prev)
        prev = e
        o.rotation_euler = e
        cd.lens = lens
        o.keyframe_insert("location", frame=F(t))
        o.keyframe_insert("rotation_euler", frame=F(t))
        cd.keyframe_insert("lens", frame=F(t))
    if dof:
        cd.dof.use_dof = True
        cd.dof.focus_distance = dof[0]
        cd.dof.aperture_fstop = dof[1]
    for fc in _fcurves(o.animation_data.action) + _fcurves(cd.animation_data.action):
        for k in fc.keyframe_points:
            k.interpolation = "BEZIER"
            k.handle_left_type = k.handle_right_type = "AUTO_CLAMPED"
    return o


def cut(cam, t: float) -> None:
    sc = bpy.context.scene
    mk = sc.timeline_markers.new(cam.name, frame=int(round(F(t))))
    mk.camera = cam
    if sc.camera is None or F(t) <= 1:
        sc.camera = cam


# --- world and light ------------------------------------------------------------------------------------------------

def sky_world(sun_elev_deg: float, sun_az_deg: float, haze: float = 0.0, strength: float = 0.25,
              aerosol: float = 1.4, haze_color=(1.0, 0.93, 0.82), anisotropy: float = 0.55):
    w = bpy.data.worlds.new("sky")
    bpy.context.scene.world = w
    w.use_nodes = True
    N, L = w.node_tree.nodes, w.node_tree.links
    for n in list(N):
        N.remove(n)
    out = N.new("ShaderNodeOutputWorld")
    bg = N.new("ShaderNodeBackground")
    sky = N.new("ShaderNodeTexSky")
    sky.sky_type = "MULTIPLE_SCATTERING"
    sky.sun_disc = False
    sky.sun_elevation = math.radians(sun_elev_deg)
    sky.sun_rotation = math.radians(sun_az_deg)
    sky.altitude = 500
    sky.aerosol_density = aerosol
    bg.inputs["Strength"].default_value = strength
    L.new(sky.outputs["Color"], bg.inputs["Color"])
    L.new(bg.outputs["Background"], out.inputs["Surface"])
    if haze > 0:
        vol = N.new("ShaderNodeVolumePrincipled")
        vol.inputs["Density"].default_value = haze
        vol.inputs["Anisotropy"].default_value = anisotropy
        vol.inputs["Color"].default_value = (*haze_color, 1)
        L.new(vol.outputs["Volume"], out.inputs["Volume"])
    return w


def color_world(top=(0.01, 0.015, 0.035), strength: float = 1.0, haze: float = 0.0, haze_color=(0.6, 0.65, 0.8),
                anisotropy: float = 0.3):
    w = bpy.data.worlds.new("night")
    bpy.context.scene.world = w
    w.use_nodes = True
    N, L = w.node_tree.nodes, w.node_tree.links
    bg = N["Background"]
    bg.inputs["Color"].default_value = (*top, 1)
    bg.inputs["Strength"].default_value = strength
    if haze > 0:
        out = N["World Output"]
        vol = N.new("ShaderNodeVolumePrincipled")
        vol.inputs["Density"].default_value = haze
        vol.inputs["Anisotropy"].default_value = anisotropy
        vol.inputs["Color"].default_value = (*haze_color, 1)
        L.new(vol.outputs["Volume"], out.inputs["Volume"])
    return w


def sun(name, elev_deg, az_deg, strength, color=(1, 0.95, 0.88), angle_deg=0.6, col=None):
    ld = bpy.data.lights.new(name, "SUN")
    ld.energy = strength
    ld.color = color
    ld.angle = math.radians(angle_deg)
    o = bpy.data.objects.new(name, ld)
    # Blender sun shines along its local -Z. Elevation above the horizon, azimuth clockwise from +Y (north).
    el, az = math.radians(elev_deg), math.radians(az_deg)
    d = Vector((math.sin(az) * math.cos(el), math.cos(az) * math.cos(el), math.sin(el)))  # toward the sun
    o.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    (col or bpy.context.scene.collection).objects.link(o)
    return o


def light(name, kind, loc, energy, color=(1, 1, 1), size=0.2, col=None, target=None, spot_deg=60, blend=0.3,
          shadow=True, volume: float = 1.0):
    ld = bpy.data.lights.new(name, kind)
    ld.energy = energy
    ld.color = color
    if kind in ("POINT", "SPOT"):
        ld.shadow_soft_size = size
    if kind == "AREA":
        ld.shape = "RECTANGLE"
        ld.size, ld.size_y = (size, size) if not isinstance(size, tuple) else size
    if kind == "SPOT":
        ld.spot_size = math.radians(spot_deg)
        ld.spot_blend = blend
    ld.use_shadow = shadow
    ld.volume_factor = volume
    o = bpy.data.objects.new(name, ld)
    o.location = loc
    if target is not None:
        o.rotation_euler = look_rot(loc, target)
    (col or bpy.context.scene.collection).objects.link(o)
    return o


def haze_box(density: float, color=(1.0, 0.93, 0.82), anisotropy: float = 0.55, size=(1500, 1500, 160), name="haze"):
    """Atmosphere as a volume box (EEVEE renders a world volume black here, 5.1): aerial perspective and shafts.
    Do not use it in a shot with object volumes (smoke, gas): inside the box they turn to speckle (5.1).
    Returns the Principled Volume node so a shot can key its density/colour."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2] + size[2] / 2 - 1))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    N = m.node_tree.nodes
    N.remove(N["Principled BSDF"])
    pv = N.new("ShaderNodeVolumePrincipled")
    pv.inputs["Density"].default_value = density
    pv.inputs["Anisotropy"].default_value = anisotropy
    pv.inputs["Color"].default_value = (*color, 1)
    m.node_tree.links.new(pv.outputs["Volume"], N["Material Output"].inputs["Volume"])
    me.materials.append(m)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return pv


def rng(seed: int, stream: str) -> random.Random:
    return random.Random(f"{seed}:{stream}")
