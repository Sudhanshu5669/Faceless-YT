## Shared builders for the Purulia gags: lofted aircraft (an An-26 stand-in and a MiG-21 stand-in), rifles, crates,
## parachutes, village huts, trees, grass, and a few materials. Load at runtime (episode scripts live outside res://):
##   var C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
## Everything is built facing -z (an aircraft's nose points to -z), y up, metres.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const BG := "incoming/bombay_gold/polyhaven/"
const PK := "incoming/polyhaven_pokhran/"


static func h(i: int, salt: int) -> float:
	var x := sin(float(i) * 12.9898 + float(salt) * 78.233) * 43758.5453
	return x - floor(x)


static func tex(dir: String, name: String, scale: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var b := dir + "textures/" + name
	return Kit.textured(b + "_diff_2k.jpg", b + "_nor_gl_2k.jpg", b + "_rough_2k.jpg", Vector3.ONE * scale, tint, true)


static func model(root: Node3D, rel: String, pos: Vector3, yaw: float = 0.0, s: float = 1.0) -> Node3D:
	var n := Kit.model(rel)
	n.position = pos
	n.rotation.y = yaw
	n.scale = Vector3.ONE * s
	root.add_child(n)
	return n


static func node(parent: Node3D, pos: Vector3 = Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	parent.add_child(n)
	return n


static func mesh(parent: Node3D, m: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


# --- surfaces ---------------------------------------------------------------------

## A smooth body of revolution-like shape along z. stations: [[z, rx, ry, cy], ...] from nose (-z) to tail (+z).
static func loft(parent: Node3D, stations: Array, mat: Material, sides: int = 24, arc0: float = 0.0, arc1: float = TAU) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := stations.size()
	for i in n:
		var s: Array = stations[i]
		for k in sides + 1:
			var a := lerpf(arc0, arc1, float(k) / sides)
			st.set_smooth_group(0)
			st.set_uv(Vector2(float(k) / sides, float(i) / (n - 1)))
			st.add_vertex(Vector3(cos(a) * float(s[1]), float(s[3]) + sin(a) * float(s[2]), float(s[0])))
	var w := sides + 1
	for i in n - 1:
		for k in sides:
			var a := i * w + k
			var b := a + 1
			var c := a + w
			var d := c + 1
			for v in [a, b, c, b, d, c]:
				st.add_index(v)
	st.generate_normals()
	return mesh(parent, st.commit(), mat)


## A flat plate from an outline in the (u, v) plane, `thick` metres thick. plane "xz" = horizontal (wings),
## "zy" = vertical (fins: u = z, v = y).
static func plate(parent: Node3D, outline: PackedVector2Array, thick: float, mat: Material, plane: String = "xz",
		pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var map := func(p: Vector2, t: float) -> Vector3:
		if plane == "xz":
			return Vector3(p.x, t, p.y)
		if plane == "zy":
			return Vector3(t, p.y, p.x)
		return Vector3(p.x, p.y, t)
	var tris := Geometry2D.triangulate_polygon(outline)
	for side: float in [-0.5, 0.5]:
		for i in range(0, tris.size(), 3):
			var order := [0, 1, 2] if side > 0 else [0, 2, 1]
			for o: int in order:
				st.add_vertex(map.call(outline[tris[i + o]], side * thick))
	for i in outline.size():
		var p0 := outline[i]
		var p1 := outline[(i + 1) % outline.size()]
		var a: Vector3 = map.call(p0, -thick * 0.5)
		var b: Vector3 = map.call(p1, -thick * 0.5)
		var c: Vector3 = map.call(p0, thick * 0.5)
		var d: Vector3 = map.call(p1, thick * 0.5)
		for v in [a, b, c, b, d, c]:
			st.add_vertex(v)
	st.generate_normals()
	var mi := mesh(parent, st.commit(), mat, pos)
	var dm := mat.duplicate() if mat is StandardMaterial3D else mat
	if dm is StandardMaterial3D:
		(dm as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.material_override = dm
	return mi


static func poly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Array in pts:
		out.append(Vector2(p[0], p[1]))
	return out


# --- aircraft ----------------------------------------------------------------------

## The An-26 stand-in: a high-wing twin turboprop transport, 24 m long, 29 m span, nose to -z, belly at y 0 when
## parked (wheels down). Returns {"root", "props": [Node3D], "ramp": Node3D (rotate x to open), "gear": Node3D,
## "lights": [MeshInstance3D]}.
static func cargo_plane(parent: Node3D, opts: Dictionary = {}) -> Dictionary:
	var root := node(parent)
	var skin := Kit.mat(opts.get("skin", "#a9aca8"), 0.42, 0.55)
	var belly := Kit.mat(opts.get("belly", "#6d7478"), 0.5, 0.45)
	var dark := Kit.mat("#14171a", 0.2, 0.7)
	var cy := 3.1
	var body := [[-11.9, 0.05, 0.05, cy - 0.45], [-11.7, 0.45, 0.45, cy - 0.45], [-11.0, 0.9, 0.9, cy - 0.3],
		[-10.0, 1.22, 1.25, cy - 0.12], [-8.5, 1.42, 1.45, cy], [2.5, 1.42, 1.45, cy], [5.0, 1.25, 1.2, cy + 0.28],
		[8.0, 0.78, 0.75, cy + 0.82], [11.2, 0.24, 0.3, cy + 1.2], [11.6, 0.05, 0.08, cy + 1.22]]
	loft(root, body, skin, 28)
	# Darker belly panel and a thin dark cheatline.
	var under := []
	for s: Array in body:
		under.append([s[0], float(s[1]) * 1.006, float(s[2]) * 1.006, s[3]])
	loft(root, under, belly, 16, PI * 1.15, PI * 1.85)
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.03, 0.16, 11.0), Vector3(sx * 1.425, cy + 0.12, -3.0), Kit.mat("#2b4660", 0.4, 0.4))
		for k in 8:
			Kit.ball(root, 0.14, Vector3(sx * 1.39, cy + 0.48, -7.2 + k * 1.2), dark, 10, Vector3(0.35, 1.0, 1.0))
	# Cockpit glazing and the glass nose.
	loft(root, [[-10.9, 0.86, 0.9, cy - 0.24], [-10.35, 1.1, 1.16, cy - 0.14], [-9.7, 1.27, 1.31, cy - 0.07]], dark, 12, PI * 0.16, PI * 0.84)
	for k in 5:
		var a := PI * (0.2 + 0.15 * k)
		Kit.rod(root, Vector3(cos(a) * 0.9, cy - 0.24 + sin(a) * 0.94, -10.9), Vector3(cos(a) * 1.3, cy - 0.07 + sin(a) * 1.34, -9.7), 0.035, skin, 6)
	loft(root, [[-11.72, 0.43, 0.43, cy - 0.46], [-11.2, 0.8, 0.8, cy - 0.38]], dark, 14, PI * 1.1, PI * 1.9)
	# High wing, slight anhedral outboard, mounted on a spine fairing.
	loft(root, [[-4.6, 0.1, 0.05, cy + 1.45], [-3.2, 0.9, 0.38, cy + 1.45], [0.4, 0.9, 0.38, cy + 1.45], [2.4, 0.1, 0.05, cy + 1.45]], skin, 12)
	for sx: float in [-1.0, 1.0]:
		var wing := plate(root, poly([[0.0, -3.2], [sx * 5.2, -3.0], [sx * 14.6, -1.9], [sx * 14.6, -0.7], [sx * 5.2, 0.35], [0.0, 0.5]]), 0.24, skin, "xz", Vector3(0, cy + 1.62, 0))
		wing.rotation.z = -sx * 0.028
		# Engine nacelle, exhaust, spinner.
		var nac := node(root, Vector3(sx * 4.6, cy + 1.15, -2.2))
		loft(nac, [[-3.3, 0.3, 0.32, 0.0], [-2.9, 0.55, 0.62, -0.05], [-0.8, 0.6, 0.72, -0.1], [1.6, 0.46, 0.5, 0.02], [3.6, 0.1, 0.14, 0.22]], skin, 18)
		Kit.cyl(nac, 0.24, 0.3, 0.18, Vector3(0, -0.05, -3.3), dark, 18, Vector3(PI * 0.5, 0, 0))
		loft(nac, [[-3.85, 0.02, 0.02, 0.0], [-3.65, 0.18, 0.18, 0.0], [-3.35, 0.26, 0.26, 0.0]], Kit.mat("#c9ccc8", 0.25, 0.8), 14)
	# Tail: fin with dorsal strake, horizontal stabilisers, a small ventral fin each side of the ramp.
	plate(root, poly([[4.6, 0.55], [8.4, 1.75], [10.2, 5.9], [11.8, 5.9], [11.5, 0.9]]), 0.22, skin, "zy", Vector3(0, cy, 0))
	for sx: float in [-1.0, 1.0]:
		var hs := plate(root, poly([[0.0, 8.2], [sx * 4.9, 10.0], [sx * 4.9, 11.2], [0.0, 11.1]]), 0.14, skin, "xz", Vector3(0, cy + 1.18, 0))
		hs.rotation.z = sx * 0.1
		plate(root, poly([[7.2, 0.55], [10.2, 0.0], [10.7, 0.05], [10.0, 0.9]]), 0.08, belly, "zy", Vector3(sx * 0.62, cy - 0.6, 0))
	# Rear ramp: hinged at its front edge under the upswept tail.
	var ramp := node(root, Vector3(0, cy - 1.36, 2.7))
	plate(ramp, poly([[-0.95, 0.0], [0.95, 0.0], [0.7, 4.3], [-0.7, 4.3]]), 0.12, belly, "xz")
	ramp.rotation.x = -0.28
	var door := Kit.box(root, Vector3(1.6, 0.04, 3.6), Vector3(0, cy - 0.74, 5.0), dark, Vector3(-0.27, 0, 0))
	door.visible = bool(opts.get("hole", false))
	# Props: four blades plus a faint disc.
	var props: Array = []
	var blade := Kit.mat("#1b1d20", 0.35, 0.5)
	var disc := Kit.flat(Color(0.35, 0.37, 0.4, 0.05))
	for sx: float in [-1.0, 1.0]:
		var p := node(root, Vector3(sx * 4.6, cy + 1.15, -5.82))
		var spin := node(p)
		for k in 4:
			var arm := node(spin)
			arm.rotation.z = k * PI * 0.5
			Kit.box(arm, Vector3(0.24, 1.85, 0.05), Vector3(0, 0.98, 0), blade, Vector3(0, 0.3, 0))
			Kit.box(arm, Vector3(0.25, 0.16, 0.06), Vector3(0, 1.84, 0), Kit.mat("#d8b230", 0.5), Vector3(0, 0.3, 0))
		var d := Kit.cyl(p, 1.95, 1.95, 0.01, Vector3.ZERO, disc, 40, Vector3(PI * 0.5, 0, 0))
		d.name = "disc"
		props.append(spin)
	# Landing gear.
	var gear := node(root)
	var rubber := Kit.mat("#0e0e0f", 0.85)
	var strut := Kit.mat("#8d9296", 0.35, 0.8)
	for g: Vector3 in [Vector3(-4.6, 0, -1.0), Vector3(4.6, 0, -1.0), Vector3(0, 0, -8.6)]:
		var top := Vector3(g.x, cy + 0.6 if g.x != 0.0 else cy - 1.2, g.z)
		Kit.rod(gear, Vector3(g.x, 0.55, g.z), top, 0.11, strut, 10)
		for wx: float in [-0.28, 0.28]:
			Kit.cyl(gear, 0.55, 0.55, 0.3, Vector3(g.x + wx, 0.55, g.z), rubber, 24, Vector3(0, 0, PI * 0.5))
			Kit.cyl(gear, 0.22, 0.22, 0.32, Vector3(g.x + wx, 0.55, g.z), strut, 16, Vector3(0, 0, PI * 0.5))
	# Navigation lights (red left = -x as seen from the pilot facing -z, green right) and a beacon.
	var lights: Array = []
	lights.append(Kit.ball(root, 0.14, Vector3(-14.6, cy + 1.22, -1.3), Kit.lit("#ff2010", 5.0), 8))
	lights.append(Kit.ball(root, 0.14, Vector3(14.6, cy + 1.22, -1.3), Kit.lit("#18ff50", 5.0), 8))
	lights.append(Kit.ball(root, 0.15, Vector3(0, cy + 6.0, 11.0), Kit.lit("#ff3018", 6.0), 8))
	return {"root": root, "props": props, "ramp": ramp, "gear": gear, "lights": lights}


## Spins the props and blinks the beacon.
static func fly(plane: Dictionary, t: float, rpm: float = 17.0) -> void:
	var k := 0
	for p: Node3D in plane["props"]:
		p.rotation.z = t * rpm + k * 0.7
		k += 1
	var beacon: MeshInstance3D = plane["lights"][2]
	beacon.visible = fmod(t, 1.1) < 0.16


## The MiG-21 stand-in, 14.5 m long, nose to -z, centre at the origin: nose intake with shock cone, mid delta wing,
## swept fin, tailplanes, nozzle glow, IAF roundels.
static func fighter(parent: Node3D) -> Dictionary:
	var root := node(parent)
	var skin := Kit.mat("#8f969a", 0.38, 0.65)
	var dark := Kit.mat("#202428", 0.25, 0.7)
	loft(root, [[-6.6, 0.46, 0.46, 0.0], [-5.6, 0.6, 0.62, 0.0], [-2.0, 0.72, 0.76, 0.0], [3.0, 0.7, 0.72, 0.0],
		[6.0, 0.56, 0.56, 0.0], [6.9, 0.5, 0.5, 0.0]], skin, 24)
	Kit.cyl(root, 0.4, 0.4, 0.06, Vector3(0, 0, -6.55), dark, 24, Vector3(PI * 0.5, 0, 0))
	loft(root, [[-7.9, 0.01, 0.01, 0.0], [-7.2, 0.2, 0.2, 0.0], [-6.5, 0.3, 0.3, 0.0]], Kit.mat("#3d4a46", 0.4, 0.4), 18)
	Kit.rod(root, Vector3(0, -0.52, -5.8), Vector3(0, -0.62, -8.6), 0.03, dark, 6)
	# Canopy and spine.
	loft(root, [[-4.4, 0.05, 0.05, 0.62], [-3.5, 0.36, 0.4, 0.66], [-2.2, 0.42, 0.46, 0.68], [-1.2, 0.3, 0.3, 0.7]], Kit.mat("#2c4250", 0.06, 0.85), 16)
	loft(root, [[-1.5, 0.3, 0.34, 0.66], [1.5, 0.22, 0.28, 0.68], [4.5, 0.1, 0.16, 0.66]], skin, 12)
	for sx: float in [-1.0, 1.0]:
		plate(root, poly([[sx * 0.6, -2.4], [sx * 3.75, 2.5], [sx * 3.75, 3.0], [sx * 0.6, 3.0]]), 0.1, skin, "xz", Vector3(0, -0.1, 0))
		plate(root, poly([[sx * 0.5, 4.4], [sx * 2.1, 6.1], [sx * 2.1, 6.6], [sx * 0.5, 6.2]]), 0.07, skin, "xz", Vector3(0, -0.05, 0))
		# Drop tank / missile.
		loft(root, [[-0.2, 0.01, 0.01, -0.45], [0.4, 0.11, 0.11, -0.45], [2.9, 0.11, 0.11, -0.45], [3.2, 0.02, 0.02, -0.45]], Kit.mat("#d8d8d2", 0.4, 0.3), 10).position.x = sx * 1.9
		for k in 3:
			var rc: String = ["#ff9933", "#f4f4f4", "#138808"][k]
			Kit.cyl(root, 0.55 - k * 0.18, 0.55 - k * 0.18, 0.012, Vector3(sx * 2.15, -0.03 + k * 0.004, 2.0), Kit.mat(rc, 0.5), 28)
	plate(root, poly([[1.8, 0.6], [5.3, 3.5], [6.4, 3.5], [6.5, 0.5]]), 0.12, skin, "zy")
	for k in 3:
		var fc: String = ["#ff9933", "#f4f4f4", "#138808"][k]
		for sx: float in [-1.0, 1.0]:
			Kit.box(root, Vector3(0.012, 0.52, 0.2), Vector3(sx * 0.068, 2.5, 5.35 + k * 0.2), Kit.mat(fc, 0.5))
	var glow := Kit.cyl(root, 0.4, 0.4, 0.05, Vector3(0, 0, 6.93), Kit.lit("#ff9440", 4.0), 24, Vector3(PI * 0.5, 0, 0))
	var burn := Kit.omni(root, Vector3(0, 0, 7.8), "#ff8030", 2.0, 6.0, false, 0.4)
	return {"root": root, "glow": glow, "burn": burn}


# --- cargo -------------------------------------------------------------------------

## "AK47 - Low Poly" by DavidFalke (Sketchfab, CC BY 4.0; see ASSETS.md). It has one grey material, so the wooden
## furniture is painted by region in the mesh's own coordinates (barrel toward -z, stock toward +z).
const AK := "incoming/purulia/ak47/scene.gltf"
const AK_PAINT := """
shader_type spatial;
varying vec3 lp;
//NOISE
void vertex() { lp = VERTEX; }
void fragment() {
	float stock = step(7.6, lp.z);
	float guard = step(-9.0, lp.z) * step(lp.z, -3.6) * step(0.4, lp.y);
	float grip = step(3.2, lp.z) * step(lp.z, 7.6) * step(lp.y, -1.4);
	float wood = clamp(stock + guard + grip, 0.0, 1.0);
	float grain = fbm(lp * vec3(1.5, 1.5, 0.22));
	vec3 brown = mix(vec3(0.17, 0.055, 0.018), vec3(0.42, 0.17, 0.055), grain);
	vec3 steel = vec3(0.075, 0.082, 0.092) * (0.85 + 0.3 * n3(lp * 1.3));
	ALBEDO = mix(steel, brown, wood);
	METALLIC = mix(0.45, 0.0, wood);
	ROUGHNESS = mix(0.52, 0.42, wood);
}
"""

static var _no_sling := {}


## The model's mesh without its hanging sling and buckles.
static func _strip_sling(mesh: Mesh) -> Mesh:
	if _no_sling.has(mesh):
		return _no_sling[mesh]
	var arr := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	# union-find over welded positions
	var weld := {}
	var id := PackedInt32Array()
	for v in verts:
		var key := Vector3i((v * 1000.0).round())
		if not weld.has(key):
			weld[key] = weld.size()
		id.append(weld[key])
	var up := PackedInt32Array(range(weld.size()))
	var top := func(x: int) -> int:
		while up[x] != x:
			x = up[x]
		return x
	for t in range(0, idx.size(), 3):
		var a: int = top.call(id[idx[t]])
		for j in [1, 2]:
			var b: int = top.call(id[idx[t + j]])
			if b != a:
				up[b] = a
	# the strap reaches y -8.65; its buckles sit wholly below the gun (grip and magazine reach up into it)
	var low := {}
	var high := {}
	for i in verts.size():
		var r: int = top.call(id[i])
		low[r] = minf(low.get(r, INF), verts[i].y)
		high[r] = maxf(high.get(r, -INF), verts[i].y)
	var hanging := {}
	for r in low:
		if low[r] < -8.0 or high[r] < -1.5:
			hanging[r] = true
	var out := mesh
	if not hanging.is_empty():
		var keep := PackedInt32Array()
		for t in range(0, idx.size(), 3):
			if not hanging.has(top.call(id[idx[t]])):
				keep.append_array(idx.slice(t, t + 3))
		arr[Mesh.ARRAY_INDEX] = keep
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		out = am
	_no_sling[mesh] = out
	return out


## An AK-pattern rifle, 0.89 m, lying along x (muzzle +x), grip down; origin at the receiver. The downloaded model
## when it is on disk, else our own build. `sling` false for packed or racked rifles, where the strap would clip.
static func rifle(parent: Node3D, pos: Vector3, rot: Vector3 = Vector3.ZERO, s: float = 1.0,
		sling: bool = true) -> Node3D:
	var n := node(parent, pos)
	n.rotation = rot
	n.scale = Vector3.ONE * s
	if FileAccess.file_exists(Paths.repo_path(AK)):
		var k := 0.0262
		var gun := Kit.model(AK)
		gun.scale = Vector3.ONE * k
		gun.rotation.y = -PI * 0.5
		# barrel along +x, receiver on the origin
		gun.position = Vector3(0.012, -2.3 * k, 0.0)
		var paint := Kit.shader(AK_PAINT)
		for mi in gun.find_children("*", "MeshInstance3D", true, false):
			var part := mi as MeshInstance3D
			if not sling:
				part.mesh = _strip_sling(part.mesh)
			part.material_override = paint
		n.add_child(gun)
		return n
	var steel := Kit.mat("#3b3f44", 0.3, 0.85)
	var wood := Kit.mat("#8a4a22", 0.45)
	Kit.box(n, Vector3(0.25, 0.062, 0.036), Vector3(0.0, 0.0, 0), steel)
	Kit.box(n, Vector3(0.2, 0.022, 0.032), Vector3(0.0, 0.04, 0), steel)
	Kit.box(n, Vector3(0.17, 0.05, 0.046), Vector3(0.21, -0.004, 0), wood)
	Kit.box(n, Vector3(0.14, 0.022, 0.036), Vector3(0.2, 0.036, 0), wood)
	Kit.rod(n, Vector3(0.12, 0.02, 0), Vector3(0.48, 0.02, 0), 0.011, steel, 8)
	Kit.rod(n, Vector3(0.28, 0.052, 0), Vector3(0.38, 0.03, 0), 0.007, steel, 6)
	Kit.box(n, Vector3(0.018, 0.07, 0.012), Vector3(0.43, 0.045, 0), steel)
	# Curved magazine.
	var p := Vector3(0.055, -0.045, 0)
	var ang := 0.12
	for k in 4:
		Kit.box(n, Vector3(0.065 - k * 0.002, 0.058, 0.026), p, steel, Vector3(0, 0, ang))
		ang += 0.17
		p += Vector3(sin(ang), -cos(ang), 0) * 0.05
	Kit.box(n, Vector3(0.038, 0.1, 0.028), Vector3(-0.085, -0.07, 0), wood, Vector3(0, 0, -0.32))
	plate(n, poly([[-0.12, 0.028], [-0.39, -0.012], [-0.39, -0.115], [-0.34, -0.12], [-0.12, -0.03]]), 0.034, wood, "xy")
	return n


## An olive transport box (1.1 x 0.36 x 0.5): returns {"root", "lid" (rotate x negative to open; hinge at back)}.
static func ammo_crate(parent: Node3D, pos: Vector3, yaw: float = 0.0, filled: bool = false) -> Dictionary:
	var n := node(parent, pos)
	n.rotation.y = yaw
	var olive := Kit.mat("#56603a", 0.75)
	var edge := Kit.mat("#3c442a", 0.7)
	var iron := Kit.mat("#23251f", 0.4, 0.6)
	Kit.box(n, Vector3(1.1, 0.04, 0.5), Vector3(0, 0.02, 0), olive)
	for sz: float in [-0.235, 0.235]:
		Kit.box(n, Vector3(1.1, 0.34, 0.03), Vector3(0, 0.19, sz), olive)
		for k in 3:
			Kit.box(n, Vector3(0.06, 0.34, 0.02), Vector3(-0.42 + k * 0.42, 0.19, sz * 1.08), edge)
	for sx: float in [-0.535, 0.535]:
		Kit.box(n, Vector3(0.03, 0.34, 0.5), Vector3(sx, 0.19, 0), edge)
		Kit.rod(n, Vector3(sx * 1.04, 0.24, -0.1), Vector3(sx * 1.04, 0.24, 0.1), 0.012, iron, 6)
	var lid := node(n, Vector3(0, 0.37, -0.25))
	Kit.box(lid, Vector3(1.12, 0.04, 0.52), Vector3(0, 0.0, 0.26), olive)
	for k in 3:
		Kit.box(lid, Vector3(0.06, 0.02, 0.52), Vector3(-0.42 + k * 0.42, 0.028, 0.26), edge)
	if filled:
		Kit.box(n, Vector3(1.04, 0.18, 0.44), Vector3(0, 0.13, 0), Kit.mat("#b89a5a", 0.95))
		for k in 4:
			# magazines point to the front wall (+z), 0.2 m past the receiver: keep them inside it
			rifle(n, Vector3(-0.02 + 0.03 * (k % 2), 0.24 + 0.016 * k, -0.135 + k * 0.047), Vector3(-PI * 0.5, 0, 0.04 * (h(k, 3) - 0.5)), 1.05, false)
	return {"root": n, "lid": lid}


## A cargo parachute: an olive gored canopy (radius r), rigging lines to a confluence point at the origin.
static func parachute(parent: Node3D, r: float = 2.2, col: String = "#7d8350", seed: int = 0) -> Node3D:
	var n := node(parent)
	var canopy := node(n, Vector3(0, r * 1.7, 0))
	var a := Kit.mat(col, 0.9)
	var b := Kit.mat(Color(col).darkened(0.18), 0.9)
	var gores := 12
	for g in gores:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rows := 7
		var pts := []
		for i in rows + 1:
			var v := float(i) / rows
			var el := v * PI * 0.5
			var row := []
			for k in 5:
				var u := float(k) / 4.0
				var az := (g + u) * TAU / gores
				var bulge := 1.0 + 0.07 * sin(u * PI) * cos(el)
				row.append(Vector3(cos(az) * cos(el) * r * bulge, sin(el) * r * 0.62 - 0.14 * sin(u * PI) * (1.0 - v), sin(az) * cos(el) * r * bulge))
			pts.append(row)
		for i in rows:
			for k in 4:
				for v: Vector3 in [pts[i][k], pts[i + 1][k], pts[i][k + 1], pts[i][k + 1], pts[i + 1][k], pts[i + 1][k + 1]]:
					st.add_vertex(v)
		st.generate_normals()
		var m: StandardMaterial3D = (a if (g + seed) % 2 == 0 else b).duplicate()
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.backlight_enabled = true
		m.backlight = Color(col) * 0.45
		mesh(canopy, st.commit(), m)
	var line := Kit.mat("#cfc9b0", 0.9)
	for g in gores:
		var az := g * TAU / gores
		Kit.rod(n, Vector3.ZERO, canopy.position + Vector3(cos(az) * r, 0, sin(az) * r), 0.008, line, 3)
	return n


# --- the village -------------------------------------------------------------------

## A mud-walled Bengal village house with a tiled or thatched hip roof; the door faces +z.
static func hut(parent: Node3D, pos: Vector3, yaw: float, w: float = 5.0, d: float = 3.8, thatch: bool = false, seed: int = 0,
		open_door: bool = false) -> Node3D:
	var n := node(parent, pos)
	n.rotation.y = yaw
	var tints := [Color(0.86, 0.55, 0.38), Color(0.93, 0.78, 0.56), Color(0.8, 0.5, 0.36), Color(0.9, 0.86, 0.76)]
	var wall := tex(BG, "worn_mossy_plasterwall", 0.45, tints[seed % 4])
	var wood := tex(BG, "weathered_brown_planks", 1.0, Color(0.45, 0.3, 0.2))
	var roof: Material = Kit.mat("#9a7c44", 1.0) if thatch else tex(BG, "clay_roof_tiles_02", 0.7, Color(0.9, 0.7, 0.6))
	Kit.box(n, Vector3(w + 0.5, 0.35, d + 1.4), Vector3(0, 0.17, 0.35), Kit.mat("#8a4e34", 1.0))
	var band := Kit.mat("#7a3c28", 1.0)
	if open_door:
		# A real doorway into a dark room: the front wall in pieces.
		var dx := -w * 0.18
		var left := dx - 0.52 + w * 0.5
		var right := w * 0.5 - dx - 0.52
		var fz := d * 0.5 - 0.1
		Kit.box(n, Vector3(left, 2.4, 0.2), Vector3(-w * 0.5 + left * 0.5, 1.55, fz), wall)
		Kit.box(n, Vector3(right, 2.4, 0.2), Vector3(w * 0.5 - right * 0.5, 1.55, fz), wall)
		Kit.box(n, Vector3(1.04, 0.55, 0.2), Vector3(dx, 2.475, fz), wall)
		Kit.box(n, Vector3(left, 0.45, 0.22), Vector3(-w * 0.5 + left * 0.5, 0.58, fz + 0.02), band)
		Kit.box(n, Vector3(right, 0.45, 0.22), Vector3(w * 0.5 - right * 0.5, 0.58, fz + 0.02), band)
		for sx: float in [-w * 0.5 + 0.1, w * 0.5 - 0.1]:
			Kit.box(n, Vector3(0.2, 2.4, d - 0.2), Vector3(sx, 1.55, -0.1), wall)
		Kit.box(n, Vector3(w, 2.4, 0.2), Vector3(0, 1.55, -d * 0.5 + 0.1), wall)
		Kit.box(n, Vector3(w - 0.4, 2.2, 0.05), Vector3(0, 1.45, d * 0.5 - 1.2), Kit.mat("#241408", 1.0))
		Kit.box(n, Vector3(w, 0.1, d), Vector3(0, 2.75, 0), Kit.mat("#2a1a10", 1.0))
	else:
		Kit.box(n, Vector3(w, 2.4, d), Vector3(0, 1.55, 0), wall)
		Kit.box(n, Vector3(w + 0.04, 0.45, d + 0.04), Vector3(0, 0.58, 0), band)
		Kit.box(n, Vector3(1.05, 1.85, 0.1), Vector3(-w * 0.18, 1.27, d * 0.5), Kit.mat("#120c08", 1.0))
		Kit.box(n, Vector3(0.52, 1.85, 0.07), Vector3(-w * 0.18 - 0.74, 1.27, d * 0.5 + 0.05), wood, Vector3(0, -0.35, 0))
	for sx: float in [-0.6, 0.6]:
		Kit.box(n, Vector3(0.1, 1.95, 0.12), Vector3(-w * 0.18 + sx, 1.3, d * 0.5 + 0.02), wood)
	Kit.box(n, Vector3(1.32, 0.12, 0.14), Vector3(-w * 0.18, 2.26, d * 0.5 + 0.02), wood)
	Kit.box(n, Vector3(0.8, 0.7, 0.08), Vector3(w * 0.26, 1.7, d * 0.5), Kit.mat("#120c08", 1.0))
	for k in 4:
		Kit.rod(n, Vector3(w * 0.26 - 0.3 + k * 0.2, 1.35, d * 0.5 + 0.06), Vector3(w * 0.26 - 0.3 + k * 0.2, 2.05, d * 0.5 + 0.06), 0.018, wood, 5)
	# Roof: two long slopes over a veranda, gable fill.
	var rise := 1.25
	var half := d * 0.5 + 0.35
	var slope := Vector2(half, rise).length() + 0.3
	var tilt := atan2(rise, half)
	Kit.box(n, Vector3(w + 0.9, 0.16 if thatch else 0.09, slope), Vector3(0, 2.75 + rise * 0.5, half * 0.5 + 0.05), roof, Vector3(tilt, 0, 0))
	Kit.box(n, Vector3(w + 0.9, 0.16 if thatch else 0.09, slope), Vector3(0, 2.75 + rise * 0.5, -half * 0.5 - 0.05), roof, Vector3(-tilt, 0, 0))
	for sx: float in [-w * 0.5, w * 0.5]:
		plate(n, poly([[-d * 0.5, 2.75], [d * 0.5, 2.75], [0.0, 2.75 + rise]]), 0.08, wall, "zy", Vector3(sx, 0, 0))
	for sx: float in [-w * 0.5, w * 0.12, w * 0.5]:
		Kit.rod(n, Vector3(sx, 0.35, d * 0.5 + 0.8), Vector3(sx, 2.68, d * 0.5 + 0.8), 0.06, wood, 8)
	return n


## Foliage clumps in one MultiMesh: `centres` [Vector3, radius]; leaves are small tilted quads.
static func foliage(parent: Node3D, centres: Array, per: int, leaf: float, col: Color, seed: int) -> MultiMeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(leaf, leaf * 0.55)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = q
	mm.instance_count = centres.size() * per
	var i := 0
	for c: Array in centres:
		for k in per:
			var u := h(i, seed) * 2.0 - 1.0
			var a := h(i, seed + 1) * TAU
			var rr := pow(h(i, seed + 2), 0.4) * float(c[1])
			var dir := Vector3(cos(a) * sqrt(1.0 - u * u), u * 0.7, sin(a) * sqrt(1.0 - u * u))
			var b := Basis.from_euler(Vector3(h(i, seed + 3) * PI - PI * 0.5, h(i, seed + 4) * TAU, h(i, seed + 5) * 1.2 - 0.6))
			mm.set_instance_transform(i, Transform3D(b, (c[0] as Vector3) + dir * rr))
			mm.set_instance_color(i, col.lerp(col.lightened(0.28), h(i, seed + 6)) * (0.8 + 0.35 * (u * 0.5 + 0.5)))
			i += 1
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.WHITE
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.85
	m.metallic_specular = 0.15
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	parent.add_child(mi)
	return mi


## A broad tree (sal / mango): trunk, a few limbs, leaf clumps.
static func tree(parent: Node3D, pos: Vector3, height: float, seed: int, col: Color = Color("#33521f"), leaves: int = 420) -> Node3D:
	var n := node(parent, pos)
	var bark := Kit.mat("#4a3424", 1.0)
	var fork := height * 0.42
	Kit.rod(n, Vector3.ZERO, Vector3(0.1, fork, 0), height * 0.035, bark, 10, height * 0.06)
	var centres := []
	for k in 6:
		var a := k * TAU / 6.0 + h(k, seed) * 0.8
		var tip := Vector3(cos(a) * height * 0.28 * (0.5 + h(k, seed + 1)), height * (0.62 + 0.28 * h(k, seed + 2)), sin(a) * height * 0.28 * (0.5 + h(k, seed + 3)))
		Kit.rod(n, Vector3(0.1, fork, 0), tip, height * 0.009, bark, 6, height * 0.026)
		centres.append([tip, height * 0.19])
	centres.append([Vector3(0, height * 0.86, 0), height * 0.22])
	foliage(n, centres, leaves / 7, height * 0.055, col, seed)
	return n


## A date palm: a ringed trunk and drooping fronds.
static func palm(parent: Node3D, pos: Vector3, height: float, seed: int) -> Node3D:
	var n := node(parent, pos)
	var bark := Kit.mat("#54422e", 1.0)
	var lean := Vector3((h(seed, 1) - 0.5) * 0.9, 0, (h(seed, 2) - 0.5) * 0.9)
	var top := Vector3(0, height, 0) + lean
	Kit.rod(n, Vector3.ZERO, top, height * 0.018, bark, 8, height * 0.032)
	for k in int(height * 2.2):
		var y := float(k) / (height * 2.2)
		Kit.cyl(n, height * 0.034 - y * height * 0.012, height * 0.03 - y * height * 0.012, 0.09, top * y, bark, 8)
	var leaf := Kit.mat("#3d5a22", 0.9)
	for k in 13:
		var a := k * TAU / 13.0 + h(k, seed) * 0.3
		var out := Vector3(cos(a), 0, sin(a))
		var prev := top
		var lift := 0.55 + 0.6 * h(k, seed + 4)
		for s in 5:
			var u := (s + 1) / 5.0
			var p := top + out * (u * height * 0.34) + Vector3(0, height * 0.16 * (lift * u - 1.25 * u * u), 0)
			var mid := (prev + p) * 0.5
			var d := p - prev
			var q := Kit.box(n, Vector3(d.length() * 1.05, 0.015, height * 0.075 * (1.0 - u * 0.75)), mid, leaf)
			q.basis = Basis.looking_at(d.normalized(), Vector3.UP) * Basis(Vector3.UP, PI * 0.5)
			prev = p
	return n


## Grass tufts scattered over a rectangle, in one MultiMesh.
static func grass(parent: Node3D, rect: Rect2, count: int, height: float, col: Color, seed: int, y: float = 0.0) -> MultiMeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in 6:
		var a := b * TAU / 6.0
		var base := Vector3(cos(a), 0, sin(a)) * 0.06
		var tip := Vector3(cos(a) * 0.16, 0.7 + 0.3 * h(b, seed), sin(a) * 0.16)
		var side := Vector3(-sin(a), 0, cos(a)) * 0.022
		for v: Vector3 in [base - side, tip, base + side]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = st.commit()
	mm.instance_count = count
	for i in count:
		var p := Vector3(rect.position.x + h(i, seed + 1) * rect.size.x, y, rect.position.y + h(i, seed + 2) * rect.size.y)
		var s := height * (0.6 + 0.8 * h(i, seed + 3))
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, h(i, seed + 4) * TAU).scaled(Vector3(s, s, s)), p))
		mm.set_instance_color(i, col.lerp(col.lightened(0.25), h(i, seed + 5)))
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## An additive glow card (a lamp halo, a window of dawn light).
static func halo(parent: Node3D, pos: Vector3, size: float, col: Color) -> MeshInstance3D:
	var m := Kit.shader("""
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 col : source_color;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	ALBEDO = col * pow(max(1.0 - r, 0.0), 2.4);
}
""").duplicate() as ShaderMaterial
	m.set_shader_parameter("col", col)
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var mi := mesh(parent, q, m, pos)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
