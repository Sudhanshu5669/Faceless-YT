"""The Union Carbide India Ltd pesticide plant, Bhopal, 1984 (built in Blender from code, deterministic).

Modelled on the 1985 photograph (Wikimedia Commons, "Union Carbide pesticide factory, Bhopal, India, 1985"): open
steel-frame process structures on flat scrub, the MIC unit under a stepped corrugated canopy, a lattice process tower,
tall thin stacks (the vent gas scrubber's and the flare tower), corrugated sheds, pipe racks, curved street lamps,
a boundary wall with the Jayaprakash Nagar basti right outside it. In 1984 the steel was painted (grey, pale green),
not rusted: rust and weeds are for the "today" ending.

Layout (metres; +Y north, the basti and the gate to the south):
  MIC unit (structure)     centre (0, 0)          18 x 12, canopy to ~24 m
  process tower            (27, 6)                7 x 7 lattice, 32 m, column 35 m
  vent gas scrubber        (-17, 9)               packed tower r0.85 x 18 m, vent stack 33 m beside it
  flare tower              (-30, 22)              34 m
  MIC storage (E610/611/619) deck (14, -26)       tanks embedded under a raised concrete deck
  control room building    (-9, -22)              14 x 9 x 4.6, a window band facing north
  pipe rack                y = -11, x -48..52
  sheds                    (-34, -6), (38, -16)
  boundary wall + gate     y = -72, gate at x = 6; the basti beyond (y < -76)
Anchors returned by build() name the places the shots use.
"""
import math

from lib import (beam, box, collection, cyl, instance, light, mat, pipe, rng, sphere, text)
import bmesh
import bpy
from mathutils import Vector

SEED = 1984


def materials():
    M = {}
    M["ground"] = mat("ground", (0.78, 0.66, 0.5), 0.95, tex="dry_ground_01", scale=4.0, tint_mix=1.0, grime=0.25)
    M["pave"] = mat("pave", (0.82, 0.8, 0.76), 0.85, tex="concrete_floor_worn_001", scale=3.0, grime=0.35)
    M["road"] = mat("road", (0.28, 0.27, 0.26), 0.9, tex="concrete_floor_worn_001", scale=3.0, grime=0.3)
    M["concrete"] = mat("concrete", (0.8, 0.78, 0.74), 0.85, tex="concrete_floor_worn_001", scale=2.0, grime=0.45)
    M["plaster"] = mat("plaster", (0.95, 0.88, 0.72), 0.85, tex="painted_plaster_wall", scale=2.5, grime=0.5)
    M["steel"] = mat("steel", (0.55, 0.6, 0.6), 0.5, metal=0.6, tex="metal_plate_02", scale=1.5, tint_mix=0.6, grime=0.45)
    M["steel_green"] = mat("steel_green", (0.36, 0.5, 0.44), 0.5, metal=0.4, tex="metal_plate_02", scale=1.5,
                           tint_mix=0.8, grime=0.45)
    M["steel_dark"] = mat("steel_dark", (0.16, 0.17, 0.18), 0.55, metal=0.6, grime=0.4)
    M["grating"] = mat("grating", (0.2, 0.21, 0.21), 0.6, metal=0.6, grating=0.06, bump=0.6, grime=0.3)
    M["clad"] = mat("clad", (0.58, 0.58, 0.55), 0.85, metal=0.0, corrugate=0.146, bump=0.45, grime=0.6)
    M["vessel"] = mat("vessel", (0.78, 0.8, 0.8), 0.45, metal=0.5, tex="metal_plate_02", scale=2.0, tint_mix=0.5, grime=0.5)
    M["vessel_white"] = mat("vessel_white", (0.92, 0.92, 0.88), 0.5, tex="painted_plaster_wall", scale=3.0, grime=0.45)
    M["roof"] = mat("roof", (0.6, 0.6, 0.56), 0.88, metal=0.0, corrugate=0.146, bump=0.5, grime=0.65)  # asbestos-cement sheet
    M["roof_rust"] = mat("roof_rust", (0.72, 0.55, 0.42), 0.6, metal=0.5, corrugate=0.076, bump=0.35, grime=0.6)
    M["pipe"] = mat("pipe", (0.6, 0.62, 0.6), 0.45, metal=0.7, grime=0.35)
    M["pipe_yellow"] = mat("pipe_yellow", (0.85, 0.62, 0.12), 0.5, metal=0.3, grime=0.35)
    M["pipe_red"] = mat("pipe_red", (0.62, 0.14, 0.1), 0.5, metal=0.3, grime=0.35)
    M["water_tank"] = mat("water_tank", (0.3, 0.44, 0.38), 0.55, metal=0.4, tex="metal_plate_02", scale=2.0,
                          tint_mix=0.85, grime=0.5)
    M["brick"] = mat("brick", (0.9, 0.84, 0.74), 0.9, tex="painted_plaster_wall", scale=2.0, grime=0.6)
    M["window"] = mat("window", (0.05, 0.07, 0.08), 0.08, metal=0.0, alpha=0.35)
    M["frame_green"] = mat("frame_green", (0.15, 0.32, 0.26), 0.5, metal=0.3, grime=0.3)
    M["lamp_head"] = mat("lamp_head", (0.25, 0.26, 0.27), 0.5, metal=0.6)
    M["lamp_glass"] = mat("lamp_glass", (1.0, 0.7, 0.35), 0.3, emission=(1.0, 0.55, 0.2), emit=0.0)
    M["leaf"] = mat("leaf", (0.16, 0.3, 0.07), 0.75, grime=0.85)
    M["dark"] = mat("dark", (0.04, 0.04, 0.045), 0.7)
    M["door_wood"] = mat("door_wood", (0.32, 0.2, 0.12), 0.7, grime=0.4)
    M["bark"] = mat("bark", (0.25, 0.2, 0.16), 0.9, grime=0.4)
    M["hill"] = mat("hill", (0.42, 0.45, 0.3), 0.95, grime=0.4)
    M["sign_blue"] = mat("sign_blue", (0.13, 0.36, 0.55), 0.5)
    M["white"] = mat("white", (0.92, 0.92, 0.9), 0.6)
    M["steel_tank"] = mat("steel_tank", (0.78, 0.78, 0.76), 0.3, metal=1.0, grime=0.25)
    M["black"] = mat("black", (0.02, 0.02, 0.02), 0.6)
    for i, c in enumerate([(0.2, 0.62, 0.66), (0.92, 0.55, 0.62), (0.95, 0.78, 0.3), (0.42, 0.62, 0.86),
                           (0.98, 0.93, 0.82), (0.55, 0.78, 0.45), (0.9, 0.48, 0.26), (0.85, 0.85, 0.85)]):
        M[f"house{i}"] = mat(f"house{i}", c, 0.9, tex="painted_plaster_wall", scale=2.0, tint_mix=1.0, grime=0.55)
    return M


# --- generic structures ---------------------------------------------------------------------------------------------

def frame_structure(name, x0, y0, nx, ny, bay, levels, M, col, brace=True, mstr="steel"):
    """An open steel frame: columns on a nx x ny grid of `bay` m, beams at each level, X bracing on the outer bays."""
    xs = [x0 + i * bay for i in range(nx + 1)]
    ys = [y0 + j * bay for j in range(ny + 1)]
    top = levels[-1]
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            box(f"{name}_col_{i}_{j}", (0.32, 0.32, top), (x, y, 0), M[mstr], col)
    for li, z in enumerate(levels[1:], 1):
        for j, y in enumerate(ys):
            beam(f"{name}_bx_{li}_{j}", (xs[0], y, z), (xs[-1], y, z), 0.28, M[mstr], col, h=0.42)
        for i, x in enumerate(xs):
            beam(f"{name}_by_{li}_{i}", (x, ys[0], z), (x, ys[-1], z), 0.28, M[mstr], col, h=0.42)
    if brace:
        for li in range(len(levels) - 1):
            za, zb = levels[li] + 0.3, levels[li + 1] - 0.2
            for (xa, ya, xb, yb) in [(xs[0], ys[0], xs[1], ys[0]), (xs[-1], ys[-1], xs[-2], ys[-1]),
                                     (xs[0], ys[-1], xs[0], ys[-2]), (xs[-1], ys[0], xs[-1], ys[1])]:
                beam(f"{name}_br_{li}_{xa:.0f}{ya:.0f}a", (xa, ya, za), (xb, yb, zb), 0.12, M[mstr], col)
                beam(f"{name}_br_{li}_{xa:.0f}{ya:.0f}b", (xb, yb, za), (xa, ya, zb), 0.12, M[mstr], col)
    return xs, ys


def deck(name, x0, y0, x1, y1, z, M, col, rail=True):
    box(name, (x1 - x0, y1 - y0, 0.06), ((x0 + x1) / 2, (y0 + y1) / 2, z), M["grating"], col)
    if rail:
        for (ax, ay, bx, by) in [(x0, y0, x1, y0), (x1, y0, x1, y1), (x1, y1, x0, y1), (x0, y1, x0, y0)]:
            ln = math.hypot(bx - ax, by - ay)
            n = max(1, int(ln / 1.6))
            for k in range(n + 1):
                px, py = ax + (bx - ax) * k / n, ay + (by - ay) * k / n
                box(f"{name}_post_{ax:.0f}{ay:.0f}_{k}", (0.05, 0.05, 1.05), (px, py, z), M["pipe_yellow"], col)
            beam(f"{name}_rail_{ax:.0f}{ay:.0f}", (ax, ay, z + 1.05), (bx, by, z + 1.05), 0.05, M["pipe_yellow"], col, seg=6)
            beam(f"{name}_mid_{ax:.0f}{ay:.0f}", (ax, ay, z + 0.55), (bx, by, z + 0.55), 0.04, M["pipe_yellow"], col, seg=6)


def stair(name, x, y, z0, z1, M, col, run_dir=(1, 0), width=1.0):
    """A straight flight of steps from (x, y, z0) rising to z1, running along run_dir."""
    rise = z1 - z0
    n = max(3, int(rise / 0.2))
    run = rise * 1.25
    dx, dy = run_dir
    for k in range(n):
        f = k / n
        cx, cy = x + dx * run * f, y + dy * run * f
        sz = (abs(dx) * 0.28 + abs(dy) * width, abs(dy) * 0.28 + abs(dx) * width, 0.04)
        box(f"{name}_s{k}", sz, (cx, cy, z0 + rise * f), M["grating"], col)
    off = (-dy * width / 2, dx * width / 2)
    for side in (-1, 1):
        a = (x + off[0] * side, y + off[1] * side, z0)
        b = (x + dx * run + off[0] * side, y + dy * run + off[1] * side, z1)
        beam(f"{name}_str{side}", a, b, 0.06, M["steel"], col, h=0.25)
        beam(f"{name}_hr{side}", (a[0], a[1], a[2] + 1.0), (b[0], b[1], b[2] + 1.0), 0.05, M["pipe_yellow"], col, seg=6)


def vessel(name, x, y, z, r, h, M, col, m="vessel", legs=True, heads=True):
    cyl(name, r, h, (x, y, z + (0.9 if legs else 0)), M[m], col, seg=32)
    base = z + (0.9 if legs else 0)
    if heads:
        o = sphere(f"{name}_top", r, (x, y, base + h), M[m], col)
        o.scale.z = 0.35
    if legs:
        for k in range(4):
            a = k * math.pi / 2 + math.pi / 4
            box(f"{name}_leg{k}", (0.15, 0.15, 1.0), (x + math.cos(a) * r * 0.8, y + math.sin(a) * r * 0.8, z), M["steel"], col)
    # stiffening rings / insulation bands
    for k in range(1, int(h / 1.5)):
        cyl(f"{name}_ring{k}", r * 1.015, 0.06, (x, y, base + k * 1.5), M["steel_dark"], col, seg=32, cap=False)


def corrugated_band(name, cx, cy, w, d, z, drop, out, M, col, m="roof"):
    """A sloped corrugated skirt around a rectangle: inner edge at height z, falling `drop` over `out` metres."""
    hw, hd = w / 2, d / 2
    sides = [((cx - hw, cy - hd), (cx + hw, cy - hd), (0, -1)), ((cx + hw, cy - hd), (cx + hw, cy + hd), (1, 0)),
             ((cx + hw, cy + hd), (cx - hw, cy + hd), (0, 1)), ((cx - hw, cy + hd), (cx - hw, cy - hd), (-1, 0))]
    for k, (a, b, n) in enumerate(sides):
        bm = bmesh.new()
        v = [bm.verts.new((a[0], a[1], z)), bm.verts.new((b[0], b[1], z)),
             bm.verts.new((b[0] + n[0] * out + (b[0] - a[0]) / max(1e-6, math.hypot(b[0] - a[0], b[1] - a[1])) * out,
                           b[1] + n[1] * out + (b[1] - a[1]) / max(1e-6, math.hypot(b[0] - a[0], b[1] - a[1])) * out,
                           z - drop)),
             bm.verts.new((a[0] + n[0] * out - (b[0] - a[0]) / max(1e-6, math.hypot(b[0] - a[0], b[1] - a[1])) * out,
                           a[1] + n[1] * out - (b[1] - a[1]) / max(1e-6, math.hypot(b[0] - a[0], b[1] - a[1])) * out,
                           z - drop))]
        bm.faces.new(v)
        bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.04)
        me = bpy.data.meshes.new(f"{name}_{k}")
        bm.to_mesh(me)
        bm.free()
        me.materials.append(M[m])
        o = bpy.data.objects.new(f"{name}_{k}", me)
        col.objects.link(o)
        # corrugations run down the slope: along the edge's perpendicular
        o["corr_axis"] = "X" if n[0] == 0 else "Y"


def gable_roof(name, cx, cy, w, d, z, rise, M, col, m="roof", over=0.6, axis="X"):
    """A gable roof over a w x d rectangle; ridge along `axis`."""
    hw, hd = w / 2 + over, d / 2 + over
    bm = bmesh.new()
    if axis == "X":
        e = [(cx - hw, cy - hd, z), (cx + hw, cy - hd, z), (cx + hw, cy, z + rise), (cx - hw, cy, z + rise),
             (cx - hw, cy + hd, z), (cx + hw, cy + hd, z)]
        V = [bm.verts.new(p) for p in e]
        bm.faces.new([V[0], V[1], V[2], V[3]])
        bm.faces.new([V[3], V[2], V[5], V[4]])
    else:
        e = [(cx - hw, cy - hd, z), (cx, cy - hd, z + rise), (cx, cy + hd, z + rise), (cx - hw, cy + hd, z),
             (cx + hw, cy - hd, z), (cx + hw, cy + hd, z)]
        V = [bm.verts.new(p) for p in e]
        bm.faces.new([V[0], V[1], V[2], V[3]])
        bm.faces.new([V[1], V[4], V[5], V[2]])
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=0.05)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(M[m])
    o = bpy.data.objects.new(name, me)
    col.objects.link(o)
    return o


def shed(name, cx, cy, w, d, h, M, col, roof="roof", open_side=None):
    """A corrugated shed: plastered base wall 2 m, corrugated cladding above, gable roof (ridge along X)."""
    for k, (sx, sy, lx, ly) in enumerate([(w, 0.25, cx, cy - d / 2), (w, 0.25, cx, cy + d / 2),
                                         (0.25, d, cx - w / 2, cy), (0.25, d, cx + w / 2, cy)]):
        if open_side == k:
            continue
        box(f"{name}_base{k}", (sx, sy, 2.0), (lx, ly, 0), M["brick"], col)
        box(f"{name}_clad{k}", (sx * 0.999, sy * 0.6, h - 2.0), (lx, ly, 2.0), M["clad"], col)
    gable_roof(f"{name}_roof", cx, cy, w, d, h, d * 0.22, M, col, m=roof)


def street_lamp(name, x, y, M, col, face=(0, 1), night=False):
    """The tall curved-arm street lamp of the 1985 photograph."""
    cyl(f"{name}_pole", 0.11, 8.6, (x, y, 0), M["lamp_head"], col, seg=10, r2=0.07)
    fx, fy = face
    pts = [(x, y, 8.6), (x + fx * 0.6, y + fy * 0.6, 9.15), (x + fx * 1.6, y + fy * 1.6, 9.2)]
    pipe(f"{name}_arm", pts, 0.05, M["lamp_head"], col, seg=8)
    hx, hy = x + fx * 1.75, y + fy * 1.75
    hd = box(f"{name}_head", (0.55, 0.25, 0.14), (hx, hy, 9.05), M["lamp_head"], col)
    hd.rotation_euler.z = math.atan2(fy, fx)
    box(f"{name}_glass", (0.45, 0.18, 0.02), (hx, hy, 9.03), M["lamp_glass"], col)
    if night:
        light(f"{name}_light", "SPOT", (hx, hy, 8.95), 2600, (1.0, 0.6, 0.28), size=0.15, col=col,
              target=(hx, hy, 0), spot_deg=120, blend=0.6, volume=1.5)
    return (hx, hy, 9.0)


def tree(name, x, y, h, M, col, r):
    """A neem/peepal-like tree: a trunk and limbs, a canopy of many small leaf clumps (jittered icospheres) so the
    crown reads as foliage, not a blob."""
    cyl(f"{name}_trunk", 0.22 * h / 9, h * 0.5, (x, y, 0), M["bark"], col, seg=10, r2=0.12 * h / 9)
    bm = bmesh.new()
    cr = h * 0.42                      # crown radius
    cz = h * 0.68
    for k in range(int(26 + h * 2)):
        a = r.uniform(0, 2 * math.pi)
        e = r.uniform(-0.35, 1.0)
        d = cr * r.uniform(0.35, 1.0)
        cx, cy = math.cos(a) * d * math.cos(e * 0.6), math.sin(a) * d * math.cos(e * 0.6)
        czk = cz + e * cr * 0.55
        rad = h * r.uniform(0.07, 0.12)
        g = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=rad)
        for v in g["verts"]:
            v.co.x += cx + r.uniform(-0.15, 0.15) * rad
            v.co.y += cy + r.uniform(-0.15, 0.15) * rad
            v.co.z = v.co.z * 0.8 + czk + r.uniform(-0.15, 0.15) * rad
    for k in range(5):                 # limbs
        a = r.uniform(0, 2 * math.pi)
        beam(f"{name}_limb{k}", (x, y, h * 0.42), (x + math.cos(a) * cr * 0.6, y + math.sin(a) * cr * 0.6, cz),
             0.1 * h / 9, M["bark"], col, seg=6)
    me = bpy.data.meshes.new(f"{name}_crown")
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = False
    me.materials.append(M["leaf"])
    o = bpy.data.objects.new(f"{name}_crown", me)
    o.location = (x, y, 0)
    col.objects.link(o)


def grass_field(name, x0, y0, x1, y1, density, col, seed=1):
    """Dry December grass: a clump mesh instanced over a rectangle with geometry nodes (deterministic seed)."""
    gm = mat("grass", (0.62, 0.58, 0.3), 0.8)
    nt = gm.node_tree
    info = nt.nodes.new("ShaderNodeObjectInfo")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0.2, 0.26, 0.06, 1)
    ramp.color_ramp.elements[1].color = (0.55, 0.45, 0.18, 1)
    nt.links.new(info.outputs["Random"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], nt.nodes["Principled BSDF"].inputs["Base Color"])
    gm.node_tree.nodes["Principled BSDF"].inputs["Subsurface Weight"].default_value = 0.0
    if "grass_clump" not in bpy.data.objects:
        bm = bmesh.new()
        r = rng(SEED, "grass_blades")
        for k in range(22):
            a = r.uniform(0, 2 * math.pi)
            rr = r.uniform(0, 0.12)
            bx, by = math.cos(a) * rr, math.sin(a) * rr
            hgt = r.uniform(0.25, 0.6)
            lean = r.uniform(0.05, 0.25)
            la = r.uniform(0, 2 * math.pi)
            w = 0.012
            p = [bm.verts.new((bx - w, by, 0)), bm.verts.new((bx + w, by, 0)),
                 bm.verts.new((bx + math.cos(la) * lean * 0.5 + w * 0.6, by + math.sin(la) * lean * 0.5, hgt * 0.55)),
                 bm.verts.new((bx + math.cos(la) * lean * 0.5 - w * 0.6, by + math.sin(la) * lean * 0.5, hgt * 0.55)),
                 bm.verts.new((bx + math.cos(la) * lean, by + math.sin(la) * lean, hgt))]
            bm.faces.new([p[0], p[1], p[2], p[3]])
            bm.faces.new([p[3], p[2], p[4]])
        me = bpy.data.meshes.new("grass_clump")
        bm.to_mesh(me)
        bm.free()
        me.materials.append(gm)
        clump = bpy.data.objects.new("grass_clump", me)
        lib = collection("_library")
        lib.objects.link(clump)
    clump = bpy.data.objects["grass_clump"]
    bm = bmesh.new()
    v = [bm.verts.new(p) for p in [(x0, y0, 0.01), (x1, y0, 0.01), (x1, y1, 0.01), (x0, y1, 0.01)]]
    bm.faces.new(v)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    field = bpy.data.objects.new(name, me)
    col.objects.link(field)
    ng = bpy.data.node_groups.get("scatter_grass")
    if ng is None:
        ng = bpy.data.node_groups.new("scatter_grass", "GeometryNodeTree")
        ng.interface.new_socket("Geometry", in_out="INPUT", socket_type="NodeSocketGeometry")
        ng.interface.new_socket("Density", in_out="INPUT", socket_type="NodeSocketFloat")
        ng.interface.new_socket("Seed", in_out="INPUT", socket_type="NodeSocketInt")
        ng.interface.new_socket("Geometry", in_out="OUTPUT", socket_type="NodeSocketGeometry")
        N, L = ng.nodes, ng.links
        gi, go = N.new("NodeGroupInput"), N.new("NodeGroupOutput")
        dist = N.new("GeometryNodeDistributePointsOnFaces")
        inst = N.new("GeometryNodeInstanceOnPoints")
        oi = N.new("GeometryNodeObjectInfo")
        oi.inputs["Object"].default_value = clump
        rot = N.new("FunctionNodeRandomValue")
        rot.data_type = "FLOAT_VECTOR"
        rot.inputs["Min"].default_value = (0, 0, 0)
        rot.inputs["Max"].default_value = (0.15, 0.15, 6.283)
        sc = N.new("FunctionNodeRandomValue")
        sc.data_type = "FLOAT"
        sc.inputs["Min"].default_value = 0.6
        sc.inputs["Max"].default_value = 1.6
        L.new(gi.outputs["Geometry"], dist.inputs["Mesh"])
        L.new(gi.outputs["Density"], dist.inputs["Density"])
        L.new(gi.outputs["Seed"], dist.inputs["Seed"])
        L.new(dist.outputs["Points"], inst.inputs["Points"])
        L.new(oi.outputs["Geometry"], inst.inputs["Instance"])
        L.new(rot.outputs["Value"], inst.inputs["Rotation"])
        L.new(sc.outputs["Value"], inst.inputs["Scale"])
        L.new(inst.outputs["Instances"], go.inputs["Geometry"])
    mod = field.modifiers.new("scatter", "NODES")
    mod.node_group = ng
    for item in ng.interface.items_tree:
        if item.name == "Density" and item.in_out == "INPUT":
            mod[item.identifier] = density
        if item.name == "Seed" and item.in_out == "INPUT":
            mod[item.identifier] = seed
    return field


# --- the plant ------------------------------------------------------------------------------------------------------

def mic_unit(M, col):
    """The MIC structure: a 3-bay x 2-bay frame, 6 m bays, decks at 5.5/11/16.5 m, the stepped corrugated canopy."""
    levels = [0, 5.5, 11.0, 16.5, 20.0]
    xs, ys = frame_structure("mic", -9, -6, 3, 2, 6, levels, M, col)
    for z in levels[1:4]:
        deck(f"mic_deck_{z:.0f}", -9, -6, 9, 6, z, M, col)
    deck("mic_deck_top", -9, -6, 9, 6, 20.0, M, col, rail=False)
    # stairs on the east face, switchbacks
    for k, (z0, z1) in enumerate([(0, 5.5), (5.5, 11), (11, 16.5)]):
        stair(f"mic_stair{k}", 9.6, -5.5 + (k % 2) * 7.0, z0, z1, M, col, run_dir=(0, 1 if k % 2 == 0 else -1))
    # cladding on the top storey, three corrugated skirts stepping down (the 1985 silhouette), a gable on top
    for k, (sx, sy, lx, ly) in enumerate([(18, 0.1, 0, -6), (18, 0.1, 0, 6), (0.1, 12, -9, 0), (0.1, 12, 9, 0)]):
        box(f"mic_clad{k}", (sx, sy, 2.8), (lx, ly, 20.4), M["clad"], col)
    corrugated_band("mic_skirt_a", 0, 0, 18, 12, 20.2, 1.3, 1.6, M, col)
    corrugated_band("mic_skirt_b", 0, 0, 18, 12, 18.3, 1.2, 2.6, M, col)
    corrugated_band("mic_skirt_c", 0, 0, 18, 12, 16.3, 1.1, 1.4, M, col)
    gable_roof("mic_roof", 0, 0, 18, 12, 23.2, 2.4, M, col)
    # vessels and pipework inside
    vessel("mic_v1", -6, -3, 0, 1.3, 7.0, M, col)
    vessel("mic_v2", -1.5, 2.5, 5.5, 1.0, 4.5, M, col, m="vessel_white")
    vessel("mic_v3", 4.5, -2.5, 11.0, 1.5, 4.2, M, col)
    vessel("mic_v4", 5.5, 3.2, 0, 0.9, 9.0, M, col, m="vessel_white")
    h = cyl("mic_hx", 0.7, 6.0, (-3, -4.5, 12.4), M["vessel"], col, rot=(0, math.pi / 2, 0))
    h.location = (-6, -4.5, 12.4)
    pipe("mic_p1", [(-6, -3, 8.8), (-6, -3, 13.5), (4.5, -3, 13.5), (4.5, -2.5, 16.0)], 0.14, M["pipe"], col)
    pipe("mic_p2", [(5.5, 3.2, 10.8), (5.5, 3.2, 14.0), (-1.5, 3.2, 14.0), (-1.5, 2.5, 11.4)], 0.11, M["pipe_yellow"], col)
    pipe("mic_p3", [(-8.8, -5.8, 5.2), (8.8, -5.8, 5.2)], 0.12, M["pipe"], col)
    pipe("mic_p4", [(-8.8, -5.4, 5.6), (8.8, -5.4, 5.6)], 0.09, M["pipe_red"], col)
    for k in range(6):
        x = -8 + k * 3.2
        pipe(f"mic_riser{k}", [(x, -6.2, 0.2), (x, -6.2, 5.2)], 0.07, M["pipe"], col)
    return {"centre": (0, 0, 0), "top": (0, 0, 25.6)}


def process_tower(M, col, cx=27, cy=6):
    levels = [0, 6, 12, 18, 24, 30, 32]
    frame_structure("ptw", cx - 3.5, cy - 3.5, 1, 1, 7, levels, M, col, mstr="steel_green")
    for z in levels[1:-1]:
        deck(f"ptw_deck_{z:.0f}", cx - 3.5, cy - 3.5, cx + 3.5, cy + 3.5, z, M, col)
    vessel("ptw_col", cx - 0.8, cy + 0.5, 0, 0.95, 33.0, M, col, m="vessel", legs=False)
    vessel("ptw_v", cx + 2.0, cy - 1.8, 12, 0.8, 5.0, M, col, m="vessel_white")
    h = cyl("ptw_cond", 0.6, 4.5, (cx - 2.2, cy - 2.4, 31.0), M["vessel"], col, rot=(0, math.pi / 2, 0))
    pipe("ptw_p1", [(cx - 0.8, cy + 0.5, 34.3), (cx - 0.8, cy + 0.5, 35.2), (cx + 2.4, cy - 2.4, 35.2),
                    (cx + 2.4, cy - 2.4, 31.6)], 0.16, M["pipe"], col)
    pipe("ptw_p2", [(cx + 3.6, cy + 3.6, 0.3), (cx + 3.6, cy + 3.6, 24.2), (cx - 0.3, cy + 3.6, 24.2)], 0.1, M["pipe_yellow"], col)
    for k, (z0, z1) in enumerate(zip(levels[:-2], levels[1:-1])):
        stair(f"ptw_st{k}", cx + 4.2, cy - 3.0 + (k % 2) * 5.5, z0, z1, M, col, run_dir=(0, 1 if k % 2 == 0 else -1),
              width=0.9)
    return {"top": (cx, cy, 35)}


def scrubber_and_stack(M, col, cx=-17, cy=9):
    vessel("vgs", cx, cy, 0, 0.85, 18.0, M, col, m="vessel_white", legs=False)
    cyl("vgs_stack", 0.42, 33.0, (cx + 2.2, cy + 0.6, 0), M["steel"], col, seg=20)
    for z in (6, 12, 18, 24, 30):
        cyl(f"vgs_stack_band{z}", 0.46, 0.12, (cx + 2.2, cy + 0.6, z), M["steel_dark"], col, seg=20, cap=False)
    pipe("vgs_link", [(cx, cy, 18.6), (cx, cy, 19.4), (cx + 2.2, cy + 0.6, 19.4)], 0.22, M["pipe"], col)
    pipe("vgs_in", [(cx + 8.5, cy - 10, 5.4), (cx + 0.9, cy - 10, 5.4), (cx + 0.9, cy - 0.6, 5.4), (cx + 0.9, cy - 0.6, 2.0)],
         0.18, M["pipe"], col)
    # caged ladder up the stack
    lx, ly = cx + 2.2, cy + 0.6 - 0.62
    beam("vgs_lad_a", (lx - 0.22, ly, 0), (lx - 0.22, ly, 32), 0.04, M["steel_dark"], col)
    beam("vgs_lad_b", (lx + 0.22, ly, 0), (lx + 0.22, ly, 32), 0.04, M["steel_dark"], col)
    for k in range(10, 32, 2):
        cyl(f"vgs_cage{k}", 0.38, 0.04, (lx, ly - 0.3, k), M["steel_dark"], col, seg=12, cap=False)
    deck("vgs_plat", cx - 1.2, cy - 1.2, cx + 3.2, cy + 1.6, 18.0, M, col)
    return {"stack_top": (cx + 2.2, cy + 0.6, 33.0), "scrubber": (cx, cy, 9)}


def flare_tower(M, col, cx=-30, cy=22):
    """A slim three-legged lattice carrying the flare pipe to 34 m."""
    R = 1.6
    legs = [(cx + R * math.cos(a), cy + R * math.sin(a)) for a in (0.3, 0.3 + 2.094, 0.3 + 4.189)]
    for k, (x, y) in enumerate(legs):
        beam(f"flare_leg{k}", (x, y, 0), (cx + (x - cx) * 0.35, cy + (y - cy) * 0.35, 33), 0.14, M["steel"], col, seg=8)
    for z in range(3, 33, 3):
        f = 1 - 0.65 * z / 33
        pts = [(cx + (x - cx) * f, cy + (y - cy) * f, z) for x, y in legs]
        for k in range(3):
            beam(f"flare_ring{z}_{k}", pts[k], pts[(k + 1) % 3], 0.06, M["steel"], col)
            nz = z + 3
            f2 = 1 - 0.65 * nz / 33
            nxt = [(cx + (x - cx) * f2, cy + (y - cy) * f2, nz) for x, y in legs]
            beam(f"flare_diag{z}_{k}", pts[k], nxt[(k + 1) % 3], 0.04, M["steel"], col)
    cyl("flare_pipe", 0.3, 34.5, (cx, cy, 0), M["steel_dark"], col, seg=16)
    cyl("flare_tip", 0.42, 1.1, (cx, cy, 34.5), M["steel_dark"], col, seg=16, r2=0.36)
    return {"tip": (cx, cy, 35.6)}


def storage_deck(M, col, cx=14, cy=-26):
    """MIC storage: tanks E610, E611, E619 (stainless, about 2.4 m across and 12 m long) lying north-south, embedded in
    a concrete mound 2.8 m high; manways, valves and the vent header on top, a light shade roof. (Sources: 'partially
    buried' / 'embedded in concrete'; the exact housing is unconfirmed.)

    For the cutaway in shot `tank`, the mound around E610 is split at y = cy: the south block `E610_cut` can be hidden
    to show the tank in section (the north block has a bored hole, the tank shell and the liquid MIC inside it)."""
    H, D, R, ZC = 2.8, 13.6, 1.2, 1.32
    y0, y1 = cy - D / 2, cy + D / 2
    x610 = cx - 9
    box("mic_store_deck_w", (x610 - 2.6 - (cx - 14), D, H), ((cx - 14 + x610 - 2.6) / 2, cy, 0), M["concrete"], col)
    box("mic_store_deck_e", (cx + 14 - (x610 + 2.6), D, H), ((x610 + 2.6 + cx + 14) / 2, cy, 0), M["concrete"], col)
    box("E610_cut", (5.2, D / 2, H), (x610, (y0 + cy) / 2, 0), M["concrete"], col)
    nb = box("E610_mound_n", (5.2, D / 2, H), (x610, (cy + y1) / 2, 0), M["concrete"], col)
    bore = cyl("E610_bore", R + 0.03, D, (x610, y0 - 0.5, ZC), M["concrete"], col, seg=64, rot=(-math.pi / 2, 0, 0))
    bore.hide_render = bore.hide_viewport = True
    mod = nb.modifiers.new("bore", "BOOLEAN")
    mod.operation, mod.object, mod.solver = "DIFFERENCE", bore, "EXACT"
    # E610's shell from the cut to its north head (the south half never shows: it is inside E610_cut)
    shell = cyl("E610_shell", R, 5.0, (x610, cy - 0.001, ZC), M["steel_tank"], col, seg=64, rot=(-math.pi / 2, 0, 0),
                cap=False)
    shell.modifiers.new("t", "SOLIDIFY").thickness = 0.02
    head = sphere("E610_head", R, (x610, cy + 5.0, ZC), M["steel_tank"], col, seg=48)
    head.scale = (1, 0.5, 1)
    names = ["E610", "E611", "E619"]
    for k, nm in enumerate(names):
        x = x610 + k * 9
        cyl(f"{nm}_manway", 0.45, 0.55, (x, cy + 2.0, H), M["steel"], col, seg=20)
        cyl(f"{nm}_manway_lid", 0.55, 0.08, (x, cy + 2.0, H + 0.55), M["steel_dark"], col, seg=20)
        for j in range(3):
            pipe(f"{nm}_nozzle{j}", [(x - 1.2 + j * 1.2, cy + 3.5, H), (x - 1.2 + j * 1.2, cy + 3.5, H + 1.0),
                                     (x - 1.2 + j * 1.2, cy + 5.0, H + 1.0)], 0.07, M["pipe"], col)
        box(f"{nm}_plate", (1.2, 0.04, 0.5), (x, y0 - 0.02, 1.6), M["white"], col)
        text(f"{nm}_plate_t", nm, (x, y0 - 0.05, 1.85), 0.32, M["black"], col)
    pipe("store_header", [(cx - 13, cy + 5.0, H + 1.0), (cx + 13, cy + 5.0, H + 1.0), (cx + 13, cy + 5.0, H + 3.0),
                          (cx + 13, cy + 15, H + 3.0)], 0.16, M["pipe"], col)
    # a sampling line and valve at the south lip above E610 (the wisp in shot `tank`)
    pipe("E610_sample", [(x610 + 0.9, cy - 2.0, H), (x610 + 0.9, cy - 2.0, H + 0.5), (x610 + 0.9, y0 + 0.35, H + 0.5)],
         0.03, M["pipe"], col)
    valve = cyl("E610_sample_valve", 0.07, 0.16, (x610 + 0.9, y0 + 0.45, H + 0.42), M["pipe_red"], col, seg=16)
    cyl("E610_sample_wheel", 0.09, 0.02, (x610 + 0.9, y0 + 0.45, H + 0.6), M["pipe_red"], col, seg=16)
    for k in range(5):
        x = cx - 12 + k * 6
        box(f"store_shade_col{k}", (0.2, 0.2, 4.4), (x, cy + 6.3, H), M["steel"], col)
        box(f"store_shade_col{k}b", (0.2, 0.2, 4.4), (x, cy - 6.3, H), M["steel"], col)
    gable_roof("store_shade", cx, cy, 25, 12.8, H + 4.4, 1.2, M, col, m="roof")
    return {"E610": (x610, cy, ZC), "y0": y0, "H": H, "R": R, "valve": (x610 + 0.9, y0 + 0.35, H + 0.5)}


def control_building(M, col, cx=-9, cy=-22, w=14, d=9, h=4.6):
    """The MIC control room: plastered walls, a band of steel windows facing north (toward the MIC structure),
    flat roof with a parapet. The interior is dressed by control_room.py."""
    t = 0.25
    x0, x1, y0, y1 = cx - w / 2, cx + w / 2, cy - d / 2, cy + d / 2
    # south, east, west walls (solid; a door on the east)
    box("cr_wall_s", (w, t, h), (cx, y0, 0), M["plaster"], col)
    for k in range(3):                 # south windows with grilles (the face camera A lands on)
        wx = x0 + 2.5 + k * 4.5
        box(f"cr_swin{k}", (1.6, 0.06, 1.3), (wx, y0 - 0.13, 1.1), M["window"], col)
        box(f"cr_swin{k}_sill", (1.8, 0.2, 0.08), (wx, y0 - 0.2, 1.05), M["concrete"], col)
        box(f"cr_swin{k}_chajja", (2.0, 0.6, 0.08), (wx, y0 - 0.35, 2.55), M["concrete"], col)
        for j in range(7):
            box(f"cr_swin{k}_bar{j}", (0.025, 0.03, 1.3), (wx - 0.75 + j * 0.25, y0 - 0.17, 1.1), M["frame_green"], col)
    box("cr_exhaust", (0.6, 0.15, 0.6), (x1 - 1.2, y0 - 0.16, 3.3), M["steel_dark"], col)
    # west wall: solid to 2.75 m, then a clerestory band of steel windows (over the panel board inside)
    box("cr_wall_w", (t, d, 2.75), (x0, cy, 0), M["plaster"], col)
    box("cr_wall_w_top", (t, d, h - 3.85), (x0, cy, 3.85), M["plaster"], col)
    nwin = 4
    for k in range(nwin + 1):
        box(f"cr_wpier{k}", (t, 0.35, 1.1), (x0, y0 + 0.175 + k * (d - 0.35) / nwin, 2.75), M["plaster"], col)
    for k in range(nwin):
        wy = y0 + 0.35 + (k + 0.5) * (d - 0.7) / nwin
        box(f"cr_wglass{k}", (0.02, (d - 0.7) / nwin - 0.35, 1.1), (x0, wy, 2.75), M["window"], col)
        for j in range(1, 3):
            box(f"cr_wmull{k}_{j}", (0.08, 0.05, 1.1), (x0, wy - 0.8 + j * 0.53, 2.75), M["frame_green"], col)
    box("cr_wall_e_a", (t, d - 2.2, h), (x1, cy - 1.1, 0), M["plaster"], col)
    box("cr_wall_e_b", (t, 1.2, h - 2.3), (x1, y1 - 0.6, 2.3), M["plaster"], col)
    # north wall: sill, lintel, piers between four window bays
    box("cr_wall_n_sill", (w, t, 1.1), (cx, y1, 0), M["plaster"], col)
    box("cr_wall_n_lint", (w, t, h - 2.6), (cx, y1, 2.6), M["plaster"], col)
    bays = 4
    pier = 0.6
    win = (w - pier * (bays + 1)) / bays
    for k in range(bays + 1):
        box(f"cr_pier{k}", (pier, t, 1.5), (x0 + pier / 2 + k * (win + pier), y1, 1.1), M["plaster"], col)
    for k in range(bays):
        wx = x0 + pier + win / 2 + k * (win + pier)
        box(f"cr_glass{k}", (win, 0.02, 1.5), (wx, y1, 1.1), M["window"], col)
        for j in range(1, 3):
            box(f"cr_mull{k}_{j}", (0.05, 0.08, 1.5), (wx - win / 2 + j * win / 3, y1, 1.1), M["frame_green"], col)
        box(f"cr_tran{k}", (win, 0.08, 0.05), (wx, y1, 1.85), M["frame_green"], col)
        box(f"cr_chajja{k}", (win + 0.6, 0.7, 0.1), (wx, y1 + 0.45, 2.75), M["concrete"], col)
    # roof slab and parapet
    box("cr_roof", (w + 0.3, d + 0.3, 0.2), (cx, cy, h), M["concrete"], col)
    for k, (sx, sy, lx, ly) in enumerate([(w + 0.3, 0.15, cx, y0 - 0.07), (w + 0.3, 0.15, cx, y1 + 0.07),
                                         (0.15, d + 0.3, x0 - 0.07, cy), (0.15, d + 0.3, x1 + 0.07, cy)]):
        box(f"cr_parapet{k}", (sx, sy, 0.7), (lx, ly, h + 0.2), M["plaster"], col)
    vessel("cr_roof_tank", cx + 4, cy - 2, h + 0.2, 0.9, 1.4, M, col, m="water_tank")
    # sign over the door
    box("cr_sign", (2.4, 0.05, 0.5), (x1 + 0.16, y1 - 1.1, 2.7), M["white"], col, rot=(0, 0, math.pi / 2))
    text("cr_sign_t", "MIC CONTROL ROOM", (x1 + 0.2, y1 - 1.1, 2.95), 0.18, M["black"], col, rot=(math.pi / 2, 0, math.pi / 2))
    return {"x0": x0, "x1": x1, "y0": y0, "y1": y1, "h": h, "window_z": (1.1, 2.6), "door": (x1, y1 - 1.1, 0)}


def pipe_rack(M, col, y=-11, xa=-48, xb=52):
    for k, x in enumerate(range(xa, xb + 1, 6)):
        box(f"rack_c{k}a", (0.25, 0.25, 6.6), (x, y - 1.2, 0), M["steel"], col)
        box(f"rack_c{k}b", (0.25, 0.25, 6.6), (x, y + 1.2, 0), M["steel"], col)
        beam(f"rack_t{k}a", (x, y - 1.3, 5.0), (x, y + 1.3, 5.0), 0.2, M["steel"], col, h=0.3)
        beam(f"rack_t{k}b", (x, y - 1.3, 6.5), (x, y + 1.3, 6.5), 0.2, M["steel"], col, h=0.3)
    specs = [(5.25, -0.9, 0.16, "pipe"), (5.25, -0.45, 0.12, "pipe_yellow"), (5.25, 0.0, 0.2, "pipe"),
             (5.25, 0.5, 0.1, "pipe_red"), (5.25, 0.9, 0.14, "pipe"), (6.75, -0.6, 0.18, "pipe"), (6.75, 0.3, 0.12, "pipe_yellow")]
    for k, (z, dy, r, m) in enumerate(specs):
        beam(f"rack_pipe{k}", (xa, y + dy, z + r), (xb, y + dy, z + r), 2 * r, M[m], col, seg=12)


def boundary(M, col, y=-72, gate_x=6, night=False):
    """The boundary wall (plastered brick, grime), the main gate with its sign, the gatehouse."""
    for k, (xa, xb) in enumerate([(-160, gate_x - 6), (gate_x + 6, 160)]):
        box(f"wall_{k}", (xb - xa, 0.35, 2.6), ((xa + xb) / 2, y, 0), M["brick"], col)
        for j in range(int((xb - xa) / 4)):
            box(f"wall_{k}_pier{j}", (0.5, 0.5, 2.85), (xa + 2 + j * 4, y, 0), M["brick"], col)
    for s in (-1, 1):
        box(f"gate_pillar{s}", (1.0, 1.0, 4.2), (gate_x + s * 6, y, 0), M["brick"], col)
    # gate leaves (steel bars), open inward
    for s in (-1, 1):
        for j in range(12):
            beam(f"gate_bar{s}_{j}", (gate_x + s * (5.5 - j * 0.45), y + 0.2, 0.1), (gate_x + s * (5.5 - j * 0.45), y + 0.2, 2.2),
                 0.04, M["steel_dark"], col, seg=6)
        beam(f"gate_rail{s}", (gate_x + s * 5.5, y + 0.2, 2.2), (gate_x + s * 0.4, y + 0.2, 2.2), 0.06, M["steel_dark"], col)
    # the sign board over the gate on two posts
    for s in (-1, 1):
        box(f"gate_sign_post{s}", (0.2, 0.2, 6.8), (gate_x + s * 5.4, y - 0.4, 0), M["steel_dark"], col)
    box("gate_sign", (11.0, 0.15, 1.4), (gate_x, y - 0.45, 5.4), M["white"], col)
    text("gate_sign_t", "UNION CARBIDE INDIA LIMITED", (gate_x, y - 0.55, 6.25), 0.6, M["sign_blue"], col)
    text("gate_sign_t2", "AGRICULTURAL PRODUCTS DIVISION  ·  BHOPAL", (gate_x, y - 0.55, 5.7), 0.32, M["black"], col)
    box("gatehouse", (4.0, 3.0, 3.0), (gate_x + 10, y + 3.0, 0), M["plaster"], col)
    box("gatehouse_roof", (4.6, 3.6, 0.15), (gate_x + 10, y + 3.0, 3.0), M["concrete"], col)
    return {"gate": (gate_x, y, 0), "sign": (gate_x, y - 0.55, 5.9)}


LANES = [(-108.0, -102.5), (-62.0, -56.5), (-18.5, -11.0), (24.0, 29.5), (68.0, 73.5), (112.0, 117.5)]   # x ranges


def basti(M, col, y0=-78, y1=-150, x0=-150, x1=160):
    """Jayaprakash Nagar outside the wall: small flat-roofed houses in bright limewash, water drums, tin sheds."""
    r = rng(SEED, "basti")
    y = y0
    row = 0
    while y > y1:
        x = x0 + r.uniform(0, 3)
        while x < x1:
            w, d = r.uniform(3.5, 6.0), r.uniform(4.0, 6.0)
            lane = next((b for a_, b in LANES if x < b and x + w > a_), None)
            if lane is not None:          # a north-south lane: no house here (the one at x -18.5..-11 looks up at the stack)
                x = lane + r.uniform(0.0, 0.4)
                continue
            h = r.choice([3.0, 3.2, 3.4, 6.2, 6.4])
            m = M[f"house{r.randrange(8)}"]
            nm = f"house_{row}_{x:.0f}"
            box(nm, (w, d, h), (x + w / 2, y - d / 2, 0), m, col)
            box(f"{nm}_par", (w + 0.1, d + 0.1, 0.35), (x + w / 2, y - d / 2, h), m, col)
            box(f"{nm}_door", (0.9, 0.06, 2.0), (x + w * r.uniform(0.25, 0.4), y + 0.01, 0), M["door_wood" if r.random() < 0.6 else "dark"], col)
            for wk in range(1 if h < 5 else 2):
                box(f"{nm}_win{wk}", (0.8, 0.06, 0.9), (x + w * 0.72, y + 0.01, 1.2 + wk * 3.1), M["dark"], col)
                box(f"{nm}_sun{wk}", (1.1, 0.4, 0.06), (x + w * 0.72, y + 0.2, 2.2 + wk * 3.1), M["concrete"], col)
            if r.random() < 0.35:
                o = box(f"tin_{row}_{x:.0f}", (w * 0.6, d * 0.5, 0.05), (x + w * 0.4, y - d * 0.3, h + 1.6),
                        M["roof_rust"], col)
                o.rotation_euler.x = 0.12
            if r.random() < 0.4:
                cyl(f"drum_{row}_{x:.0f}", 0.45, 0.9, (x + w * 0.7, y - d * 0.7, h), M["water_tank"], col, seg=12)
            x += w + r.uniform(0.0, 0.6)
        y -= 7.5 + r.uniform(0, 1.5) if row % 3 else 11.0
        row += 1


def hills(M, col):
    """Low hills on the horizon (Shyamla and Idgah hills lie south-west of the plant)."""
    r = rng(SEED, "hills")
    for k in range(9):
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)
        for v in bm.verts:
            v.co.z = max(v.co.z, -0.05)
        sx, sy, sz = r.uniform(140, 260), r.uniform(80, 120), r.uniform(18, 40)
        for v in bm.verts:
            v.co = (v.co.x * sx, v.co.y * sy, v.co.z * sz)
        o = bpy.data.objects.new(f"hill{k}", bpy.data.meshes.new(f"hill{k}"))
        bm.to_mesh(o.data)
        bm.free()
        for p in o.data.polygons:
            p.use_smooth = True
        o.data.materials.append(M["hill"])
        a = math.radians(r.uniform(150, 300))
        dist = r.uniform(650, 900)
        o.location = (math.sin(a) * dist, math.cos(a) * dist, -2)
        o.scale.z = 1.8
        col.objects.link(o)


def process_block(name, cx, cy, M, col, r, levels=(0, 5.0, 10.0, 14.0), nx=2, ny=1, bay=6, roof=True):
    """A generic open process structure with vessels and pipes (the Sevin and other units around the MIC unit)."""
    x0, y0 = cx - nx * bay / 2, cy - ny * bay / 2
    frame_structure(name, x0, y0, nx, ny, bay, list(levels), M, col, mstr=r.choice(["steel", "steel_green"]))
    for z in levels[1:]:
        deck(f"{name}_d{z:.0f}", x0, y0, x0 + nx * bay, y0 + ny * bay, z, M, col, rail=z != levels[-1])
    for k in range(nx * 2):
        vx, vy = x0 + 1.5 + k * (nx * bay - 3) / max(1, nx * 2 - 1), cy + r.uniform(-1.5, 1.5)
        lv = r.choice(levels[:-1])
        vessel(f"{name}_v{k}", vx, vy, lv, r.uniform(0.6, 1.3), r.uniform(2.5, 6.0), M, col,
               m=r.choice(["vessel", "vessel_white"]))
    pipe(f"{name}_p", [(x0, y0 - 0.4, levels[1] + 0.4), (x0 + nx * bay, y0 - 0.4, levels[1] + 0.4)], 0.12, M["pipe"], col)
    if roof:
        gable_roof(f"{name}_roof", cx, cy, nx * bay, ny * bay, levels[-1] + 0.2, 1.4, M, col,
                   m=r.choice(["roof", "roof_rust"]))


def build(night: bool = False, grass: bool = True) -> dict:
    col = collection("plant")
    M = materials()
    box("ground", (2400, 2400, 0.1), (0, 0, -0.1), M["ground"], col)
    box("pave_core", (110, 48, 0.04), (2, -6, 0), M["pave"], col)
    box("road_s", (300, 7, 0.05), (0, -36, 0), M["road"], col)
    box("road_gate", (8, 36, 0.05), (6, -54, 0), M["road"], col)
    A = {"mic": mic_unit(M, col), "tower": process_tower(M, col), "vgs": scrubber_and_stack(M, col),
         "flare": flare_tower(M, col), "store": storage_deck(M, col), "cr": control_building(M, col)}
    pipe_rack(M, col)
    rp = rng(SEED, "blocks")
    for k, (bx, by, nx, ny, lv) in enumerate([(-2, 30, 3, 2, (0, 6, 12, 18)), (24, 34, 2, 1, (0, 5, 10, 14)),
                                             (-24, 36, 2, 2, (0, 5, 10)), (46, 0, 2, 1, (0, 5, 10, 13)),
                                             (-40, 26, 1, 1, (0, 5, 9))]):
        process_block(f"blk{k}", bx, by, M, col, rp, levels=lv, nx=nx, ny=ny)
    for k, y in enumerate(range(-10, 31, 6)):
        box(f"rackns_c{k}a", (0.25, 0.25, 5.6), (13, y, 0), M["steel"], col)
        box(f"rackns_c{k}b", (0.25, 0.25, 5.6), (15, y, 0), M["steel"], col)
        beam(f"rackns_t{k}", (12.9, y, 4.6), (15.1, y, 4.6), 0.2, M["steel"], col, h=0.3)
    for k, (dx, rr, m) in enumerate([(-0.6, 0.15, "pipe"), (-0.1, 0.11, "pipe_yellow"), (0.4, 0.17, "pipe"), (0.8, 0.09, "pipe_red")]):
        beam(f"rackns_pipe{k}", (14 + dx, -11, 4.85 + rr), (14 + dx, 31, 4.85 + rr), 2 * rr, M[m], col, seg=12)
    for k, (bx, by, w, d, hh) in enumerate([(30, -30, 12, 8, 4.2), (-26, -24, 9, 7, 4.0), (52, -30, 10, 10, 5.0)]):
        box(f"bldg{k}", (w, d, hh), (bx, by, 0), M["plaster"], col)
        box(f"bldg{k}_roof", (w + 0.3, d + 0.3, 0.2), (bx, by, hh), M["concrete"], col)
        for j in range(int(w / 3)):
            box(f"bldg{k}_win{j}", (1.4, 0.06, 1.3), (bx - w / 2 + 1.5 + j * 3, by - d / 2 - 0.01, 1.2), M["dark"], col)
    shed("shed_w", -34, -6, 22, 12, 7.5, M, col)
    shed("shed_e", 38, -16, 26, 14, 8.5, M, col, roof="roof_rust")
    shed("shed_s", -40, -48, 30, 14, 7.0, M, col)
    vessel("water_tower", -46, 4, 0, 3.6, 10.5, M, col, m="water_tank", legs=False)
    vessel("tank_fuel_a", 48, 14, 0, 4.5, 7.5, M, col, m="vessel_white", legs=False)
    vessel("tank_fuel_b", 58, 14, 0, 4.5, 7.5, M, col, m="vessel_white", legs=False)
    lamps = []
    for k, x in enumerate(range(-40, 61, 16)):
        lamps.append(street_lamp(f"lamp_s{k}", x, -32.6, M, col, face=(0, 1), night=night))
    for k, y in enumerate(range(-60, -38, 12)):
        lamps.append(street_lamp(f"lamp_g{k}", 11, y, M, col, face=(-1, 0), night=night))
    A["lamps"] = lamps
    A["gate"] = boundary(M, col, night=night)
    basti(M, col)
    r = rng(SEED, "trees")
    for k in range(230):
        a = r.uniform(0, 2 * math.pi)
        d = r.uniform(70, 260) if k < 70 else r.uniform(260, 520)
        x, y = math.cos(a) * d, math.sin(a) * d
        if -76 < y < -66:
            continue
        tree(f"tree{k}", x, y, r.uniform(7, 13), M, col, r)
    for k, (x, y) in enumerate([(-34, -40), (30, -44), (40, -50), (-55, -20), (-60, 10), (66, -5), (24, -60), (-48, -62)]):
        tree(f"ptree{k}", x, y, r.uniform(8, 12), M, col, r)
    hills(M, col)
    if grass:
        grass_field("grass_sw", -120, -70, -14, -30, 2.0, col, seed=1)
        grass_field("grass_se", 20, -70, 120, -32, 2.0, col, seed=2)
        grass_field("grass_n", -120, 20, 120, 90, 1.0, col, seed=3)
        grass_field("grass_w", -120, -30, -52, 20, 1.5, col, seed=4)
    return A
