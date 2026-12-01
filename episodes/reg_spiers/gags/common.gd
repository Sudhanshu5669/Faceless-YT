## Shared builders for Reg Spiers gags: weathered shipping crate (with hinged lid and stencils),
## 1960s twin-prop cargo airliner, date palms, lamp halos, rubber stamp, and lofted geometry.
## Load at runtime:
##   var C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const BG := "incoming/bombay_gold/polyhaven/"
const DM := "incoming/polyhaven_doom/"


static func h(i: int, salt: int) -> float:
	var x := sin(float(i) * 12.9898 + float(salt) * 78.233) * 43758.5453
	return x - floor(x)


static func tex(dir: String, name: String, scale: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var b := dir + "textures/" + name
	return Kit.textured(b + "_diff_2k.jpg", b + "_nor_gl_2k.jpg", b + "_rough_2k.jpg", Vector3.ONE * scale, tint, true)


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


## A 1960s high-wing twin turboprop cargo airliner, nose to -z, belly at y 0 when parked.
static func cargo_plane(parent: Node3D, opts: Dictionary = {}) -> Dictionary:
	var root := node(parent)
	var skin := Kit.mat(opts.get("skin", "#c2c5c0"), 0.36, 0.55)
	var belly := Kit.mat(opts.get("belly", "#737b80"), 0.48, 0.45)
	var dark := Kit.mat("#14171a", 0.2, 0.7)
	var cy := 3.1
	var body := [[-11.9, 0.05, 0.05, cy - 0.45], [-11.7, 0.45, 0.45, cy - 0.45], [-11.0, 0.9, 0.9, cy - 0.3],
		[-10.0, 1.22, 1.25, cy - 0.12], [-8.5, 1.42, 1.45, cy], [2.5, 1.42, 1.45, cy], [5.0, 1.25, 1.2, cy + 0.28],
		[8.0, 0.78, 0.75, cy + 0.82], [11.2, 0.24, 0.3, cy + 1.2], [11.6, 0.05, 0.08, cy + 1.22]]
	loft(root, body, skin, 28)
	var under := []
	for s: Array in body:
		under.append([s[0], float(s[1]) * 1.006, float(s[2]) * 1.006, s[3]])
	loft(root, under, belly, 16, PI * 1.15, PI * 1.85)
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.03, 0.18, 11.5), Vector3(sx * 1.425, cy + 0.12, -3.0), Kit.mat(opts.get("stripe", "#8e1c1c"), 0.4, 0.4))
		for k in 8:
			Kit.ball(root, 0.14, Vector3(sx * 1.39, cy + 0.48, -7.2 + k * 1.2), dark, 10, Vector3(0.35, 1.0, 1.0))
	loft(root, [[-10.9, 0.86, 0.9, cy - 0.24], [-10.35, 1.1, 1.16, cy - 0.14], [-9.7, 1.27, 1.31, cy - 0.07]], dark, 12, PI * 0.16, PI * 0.84)
	for k in 5:
		var a := PI * (0.2 + 0.15 * k)
		Kit.rod(root, Vector3(cos(a) * 0.9, cy - 0.24 + sin(a) * 0.94, -10.9), Vector3(cos(a) * 1.3, cy - 0.07 + sin(a) * 1.34, -9.7), 0.035, skin, 6)
	loft(root, [[-4.6, 0.1, 0.05, cy + 1.45], [-3.2, 0.9, 0.38, cy + 1.45], [0.4, 0.9, 0.38, cy + 1.45], [2.4, 0.1, 0.05, cy + 1.45]], skin, 12)
	for sx: float in [-1.0, 1.0]:
		var wing := plate(root, poly([[0.0, -3.2], [sx * 5.2, -3.0], [sx * 14.6, -1.9], [sx * 14.6, -0.7], [sx * 5.2, 0.35], [0.0, 0.5]]), 0.24, skin, "xz", Vector3(0, cy + 1.62, 0))
		wing.rotation.z = -sx * 0.028
		var nac := node(root, Vector3(sx * 4.6, cy + 1.15, -2.2))
		loft(nac, [[-3.3, 0.3, 0.32, 0.0], [-2.9, 0.55, 0.62, -0.05], [-0.8, 0.6, 0.72, -0.1], [1.6, 0.46, 0.5, 0.02], [3.6, 0.1, 0.14, 0.22]], skin, 18)
		Kit.cyl(nac, 0.24, 0.3, 0.18, Vector3(0, -0.05, -3.3), dark, 18, Vector3(PI * 0.5, 0, 0))
		loft(nac, [[-3.85, 0.02, 0.02, 0.0], [-3.65, 0.18, 0.18, 0.0], [-3.35, 0.26, 0.26, 0.0]], Kit.mat("#c9ccc8", 0.25, 0.8), 14)
	plate(root, poly([[4.6, 0.55], [8.4, 1.75], [10.2, 5.9], [11.8, 5.9], [11.5, 0.9]]), 0.22, skin, "zy", Vector3(0, cy, 0))
	for sx: float in [-1.0, 1.0]:
		var hs := plate(root, poly([[0.0, 8.2], [sx * 4.9, 10.0], [sx * 4.9, 11.2], [0.0, 11.1]]), 0.14, skin, "xz", Vector3(0, cy + 1.18, 0))
		hs.rotation.z = sx * 0.1
	var props: Array = []
	var blade := Kit.mat("#1b1d20", 0.35, 0.5)
	for sx: float in [-1.0, 1.0]:
		var p := node(root, Vector3(sx * 4.6, cy + 1.15, -5.82))
		var spin := node(p)
		for k in 4:
			var arm := node(spin)
			arm.rotation.z = k * PI * 0.5
			Kit.box(arm, Vector3(0.24, 1.85, 0.05), Vector3(0, 0.98, 0), blade, Vector3(0, 0.3, 0))
			Kit.box(arm, Vector3(0.25, 0.16, 0.06), Vector3(0, 1.84, 0), Kit.mat("#d8b230", 0.5), Vector3(0, 0.3, 0))
		props.append(spin)
	var gear := node(root)
	var rubber := Kit.mat("#0e0e0f", 0.85)
	var strut := Kit.mat("#8d9296", 0.35, 0.8)
	for g: Vector3 in [Vector3(-4.6, 0, -1.0), Vector3(4.6, 0, -1.0), Vector3(0, 0, -8.6)]:
		var top := Vector3(g.x, cy + 0.6 if g.x != 0.0 else cy - 1.2, g.z)
		Kit.rod(gear, Vector3(g.x, 0.55, g.z), top, 0.11, strut, 10)
		for wx: float in [-0.28, 0.28]:
			Kit.cyl(gear, 0.55, 0.55, 0.3, Vector3(g.x + wx, 0.55, g.z), rubber, 24, Vector3(0, 0, PI * 0.5))
			Kit.cyl(gear, 0.22, 0.22, 0.32, Vector3(g.x + wx, 0.55, g.z), strut, 16, Vector3(0, 0, PI * 0.5))
	var lights: Array = []
	lights.append(Kit.ball(root, 0.14, Vector3(-14.6, cy + 1.22, -1.3), Kit.lit("#ff2010", 5.0), 8))
	lights.append(Kit.ball(root, 0.14, Vector3(14.6, cy + 1.22, -1.3), Kit.lit("#18ff50", 5.0), 8))
	lights.append(Kit.ball(root, 0.15, Vector3(0, cy + 6.0, 11.0), Kit.lit("#ff3018", 6.0), 8))
	return {"root": root, "props": props, "gear": gear, "lights": lights}


static func fly(plane: Dictionary, t: float, rpm: float = 17.0) -> void:
	var k := 0
	for p: Node3D in plane["props"]:
		p.rotation.z = t * rpm + k * 0.7
		k += 1
	var beacon: MeshInstance3D = plane["lights"][2]
	beacon.visible = fmod(t, 1.1) < 0.16


## Reg Spiers's 5-ft shipping crate (1.5 x 0.78 x 0.90 m along x, y, z; bottom at y 0).
## Returns {"root", "lid" (hinged at z -0.45, rotate x negative to open), "stamp" (red ink imprint on lid)}.
static func spiers_crate(parent: Node3D, opts: Dictionary = {}) -> Dictionary:
	var root := node(parent)
	var L := float(opts.get("length", 1.50))
	var H := float(opts.get("height", 0.78))
	var W := float(opts.get("width", 0.90))
	var wood := tex(BG, "weathered_brown_planks", 1.2, Color(0.92, 0.76, 0.56))
	var batten := tex(BG, "weathered_brown_planks", 1.5, Color(0.76, 0.60, 0.42))
	var iron := Kit.mat("#282c30", 0.45, 0.75)
	var t := 0.035

	# Floor planks + bottom skids
	Kit.box(root, Vector3(L, t, W), Vector3(0, t * 0.5 + 0.04, 0), batten)
	for sx: float in [-L * 0.36, 0.0, L * 0.36]:
		Kit.box(root, Vector3(0.08, 0.04, W + 0.02), Vector3(sx, 0.02, 0), batten)

	# Side slats with small ventilation gaps (0.015 m) so sunlight/lanterns leak through.
	var rows := 5
	var usable_h := H - 0.08
	var slat_h := usable_h / float(rows) - 0.014
	for r in rows:
		var y := 0.06 + (float(r) + 0.5) * (usable_h / float(rows))
		for sz: float in [-W * 0.5 + t * 0.5, W * 0.5 - t * 0.5]:
			Kit.box(root, Vector3(L - 0.04, slat_h, t), Vector3(0, y, sz), wood)
		for sx: float in [-L * 0.5 + t * 0.5, L * 0.5 - t * 0.5]:
			Kit.box(root, Vector3(t, slat_h, W - 0.04), Vector3(sx, y, 0), wood)

	# Corner vertical battens + diagonal braces on long sides
	for sx: float in [-L * 0.5 + 0.03, L * 0.5 - 0.03]:
		for sz: float in [-W * 0.5 + 0.03, W * 0.5 - 0.03]:
			Kit.box(root, Vector3(0.075, H - 0.04, 0.075), Vector3(sx, H * 0.5 + 0.02, sz), batten)
	for sz: float in [-W * 0.5 - 0.008, W * 0.5 + 0.008]:
		Kit.box(root, Vector3(0.055, H - 0.06, 0.025), Vector3(0, H * 0.5 + 0.02, sz), batten)
		Kit.box(root, Vector3(L * 0.52, 0.05, 0.022), Vector3(-L * 0.24, H * 0.5, sz), batten, Vector3(0, 0, 0.62))
		Kit.box(root, Vector3(L * 0.52, 0.05, 0.022), Vector3(L * 0.24, H * 0.5, sz), batten, Vector3(0, 0, -0.62))
		# Iron corner brackets
		for sx: float in [-L * 0.5 + 0.05, L * 0.5 - 0.05]:
			Kit.box(root, Vector3(0.11, 0.032, 0.028), Vector3(sx, 0.14, sz), iron)
			Kit.box(root, Vector3(0.11, 0.032, 0.028), Vector3(sx, H - 0.08, sz), iron)

	# Stencil label on front (+z) and back (-z) walls (keep 0.038 m proud of slats to clear battens)
	var tag_roll := 0.0
	for side: float in [1.0, -1.0]:
		var yaw := 0.0 if side > 0 else PI
		var z_lbl := side * (W * 0.5 + 0.038)
		var lbl := node(root, Vector3(0, H * 0.52, z_lbl))
		lbl.rotation = Vector3(0, yaw, tag_roll)
		lbl.visible = bool(opts.get("label", true))
		Kit.box(lbl, Vector3(0.56, 0.24, 0.006), Vector3.ZERO, Kit.mat("#e6dcc2", 0.9))
		Kit.text(lbl, "PLASTIC PAINT", 0.055, "#1a1814", Vector3(0, 0.05, 0.006), Vector3.ZERO)
		Kit.text(lbl, "PERTH W.A. - C.O.D.", 0.036, "#9e1c18", Vector3(0, -0.04, 0.006), Vector3.ZERO)
		if bool(opts.get("arrows", true)):
			var arr := node(lbl, Vector3(0.42, 0.0, 0.0))
			Kit.text(arr, "THIS SIDE UP", 0.028, "#181612", Vector3(0, -0.07, 0.004), Vector3.ZERO)
			Kit.box(arr, Vector3(0.022, 0.09, 0.004), Vector3(0, 0.02, 0.004), Kit.mat("#181612", 0.9))
			Kit.box(arr, Vector3(0.05, 0.05, 0.004), Vector3(0, 0.065, 0.004), Kit.mat("#181612", 0.9), Vector3(0, 0, PI * 0.25))

	# Hinged lid (pivot at back edge z = -W*0.5, y = H)
	var lid := node(root, Vector3(0, H, -W * 0.5))
	for k in 4:
		var pz := (float(k) + 0.5) * (W / 4.0)
		Kit.box(lid, Vector3(L + 0.02, 0.036, W / 4.0 - 0.012), Vector3(0, 0.018, pz), wood)
	for sx: float in [-L * 0.36, L * 0.36]:
		Kit.box(lid, Vector3(0.08, 0.024, W + 0.02), Vector3(sx, 0.044, W * 0.5), batten)
		Kit.box(lid, Vector3(0.05, 0.016, 0.16), Vector3(sx, 0.045, 0.07), iron)

	# Red ink stamp mark on top of lid
	var stamp := node(lid, Vector3(0.0, 0.048, W * 0.52))
	var red := Kit.mat("#b81814", 0.6)
	var sw := 0.54
	var sh := 0.22
	for sz: float in [-sh * 0.5, sh * 0.5]:
		Kit.box(stamp, Vector3(sw, 0.003, 0.016), Vector3(0, 0, sz), red)
	for sx: float in [-sw * 0.5, sw * 0.5]:
		Kit.box(stamp, Vector3(0.016, 0.003, sh + 0.016), Vector3(sx, 0, 0), red)
	Kit.text(stamp, "AIR FREIGHT", 0.064, "#b81814", Vector3(0, 0.004, -0.042), Vector3(-PI * 0.5, 0, 0))
	Kit.text(stamp, "AUSTRALIA", 0.068, "#b81814", Vector3(0, 0.004, 0.042), Vector3(-PI * 0.5, 0, 0))
	stamp.visible = bool(opts.get("stamped", false))

	return {"root": root, "lid": lid, "stamp": stamp}


## Wooden-handled large red-rubber freight stamp (origin at bottom face of rubber).
static func rubber_stamp(parent: Node3D) -> Node3D:
	var n := node(parent)
	Kit.box(n, Vector3(0.46, 0.022, 0.20), Vector3(0, 0.011, 0), Kit.mat("#8e1c1c", 0.7))
	Kit.box(n, Vector3(0.48, 0.045, 0.22), Vector3(0, 0.044, 0), Kit.mat("#5a361a", 0.55))
	Kit.cyl(n, 0.038, 0.048, 0.14, Vector3(0, 0.135, 0), Kit.mat("#7a4a24", 0.45), 14)
	Kit.ball(n, 0.062, Vector3(0, 0.225, 0), Kit.mat("#7a4a24", 0.4), 16)
	return n


## A date palm: ringed trunk and drooping fronds.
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


## An additive glow halo card.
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
