## A period reconstruction of room 20 at the Tripoli-Italia. Timings are scene seconds.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const ASSETS := "incoming/polyhaven_monalisa/"
const CHEST := Vector3(0.07, 0.49, 0.18)
const PANEL_HOME := CHEST + Vector3(0, 0.255, 0.008)
const TRAY_HOME := CHEST + Vector3(0, 0.326, 0)
const FLAT := Vector3(-PI / 2.0, PI / 2.0, 0)
const HINGE := Vector3(1.28, 0.0, -2.58)
const KNOB := Vector3(-0.89, 1.01, 0.096)
const TIMES := ["bottom", "silk", "take", "arrest", "knock", "police"]
const SILK := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D weave : source_color, filter_linear_mipmap;
uniform bool left_flap = false;
uniform float unfolded = 0.0;
uniform float elapsed = 0.0;
void vertex() {
	float free_edge = left_flap ? UV.x : 1.0 - UV.x;
	float crest = sin(UV.y * 13.3 + free_edge * 5.4 + elapsed * 4.0);
	VERTEX.z += (0.003 + 0.021 * unfolded) * crest * free_edge;
	VERTEX.z += 0.092 * unfolded * free_edge * free_edge;
	VERTEX.y += 0.013 * sin(free_edge * 6.1 + elapsed * 3.1) * unfolded * free_edge;
}
void fragment() {
	float fold = 0.84 + 0.16 * sin(UV.y * 14.2 + UV.x * 6.3);
	float fibre = mix(0.76, 1.0, texture(weave, UV * 3.0).r);
	ALBEDO = vec3(0.56, 0.026, 0.049) * fold * fibre;
	ROUGHNESS = 0.51;
}
"""

var _tray: Node3D
var _panel: Node3D
var _lid: Node3D
var _door: Node3D
var _cloth: Array[Node3D] = []
var _silk_materials: Array[ShaderMaterial] = []


func validate(g: Dictionary) -> Array:
	var params: Dictionary = g.get("params", {})
	var errors: Array = []
	for key in params:
		if key not in TIMES:
			errors.append("room_twenty: unknown param '%s'" % key)
	for key in TIMES:
		if not params.has(key):
			errors.append("room_twenty: missing time '%s'" % key)
	return errors


func _surface(name: String, tint: String, scale: float) -> StandardMaterial3D:
	var path := ASSETS + "textures/" + name
	return Kit.textured(path + "_diff_2k.jpg", path + "_nor_gl_2k.jpg", path + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func _prop(root: Node3D, name: String, at: Vector3, size: Vector3 = Vector3.ONE, yaw: float = 0.0) -> Node3D:
	var prop := Kit.model(ASSETS + "models/" + name + "/" + name + "_2k.gltf")
	root.add_child(prop)
	prop.position = at
	prop.scale = size
	prop.rotation.y = yaw
	return prop


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var plaster := _surface("painted_plaster_wall", "#e3c4a1", 0.58)
	var boards := _surface("old_wood_floor", "#ae825e", 0.64)
	var trim := _surface("old_wood_floor", "#536c5a", 0.71)
	var hall := _surface("granite_tile", "#b2a493", 0.38)
	Kit.box(root, Vector3(4.58, 0.22, 5.66), Vector3(0, -0.11, 0), boards)
	Kit.box(root, Vector3(4.58, 0.18, 5.66), Vector3(0, 3.50, 0), plaster)
	Kit.box(root, Vector3(0.18, 3.45, 5.58), Vector3(2.20, 1.72, 0), plaster)
	Kit.box(root, Vector3(0.10, 0.88, 5.52), Vector3(2.09, 0.44, 0), trim)
	Kit.box(root, Vector3(4.50, 3.45, 0.14), Vector3(0, 1.72, 2.78), plaster)
	Kit.box(root, Vector3(2.53, 3.44, 0.22), Vector3(-1.02, 1.72, -2.67), plaster)
	Kit.box(root, Vector3(0.92, 3.44, 0.22), Vector3(1.82, 1.72, -2.67), plaster)
	Kit.box(root, Vector3(1.15, 1.23, 0.22), Vector3(0.80, 2.82, -2.67), plaster)
	Kit.box(root, Vector3(2.48, 0.89, 0.08), Vector3(-1.04, 0.445, -2.53), trim)
	Kit.box(root, Vector3(0.92, 0.89, 0.08), Vector3(1.81, 0.445, -2.53), trim)
	Kit.box(root, Vector3(4.61, 0.21, 1.72), Vector3(0, -0.105, -3.67), hall)
	Kit.box(root, Vector3(4.62, 3.1, 0.18), Vector3(0, 1.55, -4.55), plaster)
	Kit.box(root, Vector3(4.61, 0.84, 0.12), Vector3(0, 0.42, -4.42), trim)
	Kit.slab(root, Vector3(2.83, 0.011, 0.76), 0.004, Vector3(0.31, 0.014, -3.65), Kit.mat("#773c37", 0.88))
	_window(root, plaster, trim)
	_build_door(root, boards, trim)
	_furnish(root, boards)
	Kit.spot(root, Vector3(-1.99, 2.87, -0.77), Vector3(0.25, 1.02, 0.05),
		"#ffe4b8", 6.0, 7.48, 43.0, true, 1.08)
	Kit.spot(root, Vector3(1.46, 2.86, 1.36), Vector3(0.32, 0.95, -0.76),
		"#fcebd7", 3.05, 6.5, 43.0, false, 0.25)
	Kit.spot(root, Vector3(-1.02, 2.64, -3.43), Vector3(0.81, 1.22, -2.93),
		"#f7d6a5", 2.98, 5.0, 49.0, false, 0.47)
	Kit.spot(root, Vector3(0.79, 2.74, -2.34), Vector3(0.78, 1.26, -3.02),
		"#e6eef0", 1.37, 4.1, 40.0, false, 0.22)
	return root


func _window(root: Node3D, plaster: Material, trim: Material) -> void:
	for piece in [
		[Vector3(0.18, 3.45, 1.51), Vector3(-2.20, 1.72, -2.03)],
		[Vector3(0.18, 3.45, 2.52), Vector3(-2.20, 1.72, 1.55)],
		[Vector3(0.18, 0.86, 1.58), Vector3(-2.20, 0.43, -0.49)],
		[Vector3(0.18, 0.44, 1.58), Vector3(-2.20, 3.23, -0.49)],
	]:
		Kit.box(root, piece[0], piece[1], plaster)
	Kit.box(root, Vector3(0.032, 2.15, 1.61), Vector3(-2.25, 1.93, -0.49), Kit.lit("#f2deb3", 1.58))
	for z in [-1.28, -0.49, 0.30]:
		Kit.box(root, Vector3(0.16, 2.16, 0.072), Vector3(-2.14, 1.93, z), trim)
	for y in [0.85, 1.90, 2.99]:
		Kit.box(root, Vector3(0.22, 0.073, 1.64), Vector3(-2.10, y, -0.49), trim)
	var linen := Kit.mat("#c6b394", 0.94)
	for side in [-1.0, 1.0]:
		for fold in 5:
			var z := -0.49 + float(side) * (0.63 + fold * 0.048)
			Kit.cyl(root, 0.043, 0.026, 1.82, Vector3(-2.04 + 0.025 * sin(fold * 2.6), 2.04, z), linen, 9)
	Kit.rod(root, Vector3(-1.99, 3.00, -1.44), Vector3(-1.99, 3.00, 0.46), 0.021, trim)


func _build_door(root: Node3D, wood: Material, trim: Material) -> void:
	for x in [0.23, 1.37]:
		Kit.box(root, Vector3(0.11, 2.27, 0.33), Vector3(x, 1.135, -2.63), trim)
	Kit.box(root, Vector3(1.25, 0.12, 0.34), Vector3(0.80, 2.24, -2.63), trim)
	var brass := Kit.mat("#a7824b", 0.35, 0.45)
	_door = Node3D.new()
	root.add_child(_door)
	_door.position = HINGE
	Kit.slab(_door, Vector3(0.98, 2.16, 0.066), 0.018, Vector3(-0.49, 1.082, 0), wood)
	for y in [0.52, 1.56]:
		for z in [-0.050, 0.050]:
			Kit.slab(_door, Vector3(0.76, 0.73, 0.042), 0.023, Vector3(-0.498, y, z), trim)
	Kit.ball(_door, 0.033, KNOB, brass, 16)
	Kit.ball(_door, 0.033, Vector3(KNOB.x, KNOB.y, -KNOB.z), brass, 16)
	Kit.slab(_door, Vector3(0.19, 0.111, 0.014), 0.007, Vector3(-0.49, 1.83, -0.042), brass)
	Kit.text(_door, "20", 0.061, "#292720", Vector3(-0.49, 1.83, -0.053), Vector3(0, PI, 0), true)


func _furnish(root: Node3D, wood: Material) -> void:
	_prop(root, "old_bed_frame", Vector3(-1.50, 0, 1.07), Vector3(0.94, 0.73, 0.89))
	Kit.slab(root, Vector3(0.80, 0.15, 1.68), 0.055, Vector3(-1.50, 0.42, 1.07), Kit.mat("#dbc6a7", 0.94))
	Kit.slab(root, Vector3(0.82, 0.043, 1.24), 0.019, Vector3(-1.50, 0.52, 0.91),
		_surface("quatrefoil_jacquard_fabric", "#8d8b74", 1.7))
	Kit.slab(root, Vector3(0.63, 0.105, 0.37), 0.046, Vector3(-1.50, 0.537, 1.60), Kit.mat("#dfcfb5"))
	_prop(root, "painted_wooden_bench", Vector3(CHEST.x, 0, CHEST.z), Vector3(1.01, 1.0, 1.05))
	_prop(root, "vintage_wooden_drawer_01", Vector3(1.55, 0, 1.55), Vector3(0.87, 0.90, 0.90), -0.13)
	_prop(root, "jug_01", Vector3(1.64, 0.716, 1.51), Vector3.ONE * 0.68)
	_prop(root, "vintage_oil_lamp", Vector3(1.55, 0.72, 1.82), Vector3.ONE * 0.69)
	_prop(root, "wooden_stool_01", Vector3(-1.27, 0, -1.78))
	var crate := _prop(root, "wooden_crate_01", CHEST, Vector3(1.44, 1.39, 1.91))
	_lid = Node3D.new()
	crate.add_child(_lid)
	_lid.position = Vector3(0, 0.32, -0.192)
	var lid_mesh := crate.find_child("*lid*", true, false) as Node3D
	if lid_mesh != null:
		lid_mesh.owner = null
		lid_mesh.reparent(_lid, false)
		lid_mesh.position -= _lid.position
	_tray = Node3D.new()
	root.add_child(_tray)
	Kit.slab(_tray, Vector3(0.995, 0.033, 0.585), 0.009, Vector3.ZERO, wood)
	for x in [-0.32, 0.32]:
		Kit.box(_tray, Vector3(0.059, 0.044, 0.50), Vector3(x, 0.025, 0), wood)
	_build_picture(root, wood)


func _build_picture(root: Node3D, wood: Material) -> void:
	_panel = Node3D.new()
	root.add_child(_panel)
	Kit.box(_panel, Vector3(0.536, 0.777, 0.026), Vector3.ZERO, wood)
	Kit.quad(_panel, Vector2(0.53, 0.77), Vector3(0, 0, 0.017),
		Kit.textured("incoming/paintings_monalisa/tex/mona_lisa.jpg"))
	for side in [-1.0, 1.0]:
		var flap := Node3D.new()
		_panel.add_child(flap)
		flap.position = Vector3(float(side) * 0.275, 0, 0.027)
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.289, 0.825)
		mesh.subdivide_width = 12
		mesh.subdivide_depth = 20
		var silk := Kit.shader(SILK)
		silk.set_shader_parameter("weave", Kit.texture(ASSETS + "textures/velour_velvet_diff_2k.jpg"))
		silk.set_shader_parameter("left_flap", side < 0.0)
		var sheet := MeshInstance3D.new()
		sheet.mesh = mesh
		sheet.material_override = silk
		sheet.position.x = float(side) * -0.135
		flap.add_child(sheet)
		_cloth.append(flap)
		_silk_materials.append(silk)


func _pose_picture(node: Node3D, p: Dictionary, t: float, inspect, poggi) -> void:
	var silk := float(p["silk"])
	var take := float(p["take"])
	var opened := Motion.in_out(Motion.seg(t, silk - 0.42, silk + 0.16))
	var wrap := Motion.in_out(Motion.seg(t, take - 0.43, take + 0.06))
	var lift := Motion.in_out(Motion.seg(t, take - 0.20, take + 0.27))
	_panel.position = PANEL_HOME
	_panel.rotation = FLAT
	if poggi != null:
		var yaw: float = poggi.rotation.y
		var forward := Vector3(sin(yaw), 0, cos(yaw))
		var right := Vector3(-cos(yaw), 0, sin(yaw))
		var grip: Vector3 = poggi.global_position + Vector3.UP * 0.76 + right * 0.30 + forward * 0.13
		poggi.aim_hand("r", grip, lift, 0.05)
		var hold_at: Vector3 = node.to_local(poggi.bone_world("hand_r"))
		var carry := hold_at + Vector3.UP * 0.26 + right * 0.095 + forward * 0.14
		_panel.position = Motion.arc(PANEL_HOME, carry, 0.15, lift)
		var tucked := Quaternion.from_euler(Vector3(0.04, yaw - PI / 2 - 0.48, -0.10))
		_panel.quaternion = Quaternion.from_euler(FLAT).slerp(tucked, lift)
	for i in _cloth.size():
		var side := -1.0 if i == 0 else 1.0
		var spread := opened * (1.0 - wrap)
		var settle := sin((t - silk) * 12.0) * 0.068 * (1.0 - spread) * spread
		_cloth[i].rotation = Vector3(settle, -side * 2.36 * spread, 0)
		_silk_materials[i].set_shader_parameter("unfolded", spread)
		_silk_materials[i].set_shader_parameter("elapsed", t - silk)
	if inspect != null:
		var grip := Motion.in_out(Motion.seg(t, silk - 0.61, silk - 0.40))
		grip *= 1.0 - Motion.in_out(Motion.seg(t, silk + 0.11, silk + 0.37))
		inspect.aim_hand("l", _cloth[0].to_global(Vector3(0.19, 0.24, 0.014)), grip, 0.08)
		inspect.tilt_head(0.24 * opened * (1.0 - lift), 0.09)
	_panel.visible = t < float(p["arrest"])


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var bottom := float(p["bottom"])
	var knock := float(p["knock"])
	var police := float(p["police"])
	var lift := Motion.out_cubic(Motion.seg(t, bottom - 0.66, bottom + 0.06))
	var aside := Motion.in_out(Motion.seg(t, bottom + 0.02, bottom + 0.58))
	_tray.position = TRAY_HOME + Vector3(-0.78 * aside, 0.44 * lift - 0.50 * aside, -0.11 * aside)
	_tray.rotation = Vector3(-0.19 * lift, 0.13 * aside, -0.44 * aside)
	var inspector = ctx["actor"].call("hotel_peruggia")
	var poggi = ctx["actor"].call("hotel_poggi")
	_pose_picture(node, p, t, inspector, poggi if t >= float(p["take"]) - 0.20 else null)
	var geri = ctx["actor"].call("hotel_geri")
	var study := 1.0 - Motion.in_out(Motion.seg(t, float(p["take"]) - 0.35, float(p["take"]) + 0.12))
	if geri != null:
		geri.tilt_head(0.27 * study)
	if poggi != null:
		poggi.tilt_head(0.35 * study, 0.09 * study)
	if inspector != null:
		var grip := Motion.in_out(Motion.seg(t, bottom - 0.88, bottom - 0.65))
		grip *= 1.0 - Motion.in_out(Motion.seg(t, bottom + 0.36, bottom + 0.60))
		if grip > 0.0:
			inspector.aim_hand("l", _tray.to_global(Vector3(-0.43, 0.032, -0.08)), grip, 0.09)
	var open := Motion.out_cubic(Motion.seg(t, police - 0.37, police + 0.08))
	var tremor := 0.018 * Motion.impact(t - knock, 0.8) if t >= knock else 0.0
	_door.rotation.y = 1.34 if t < float(p["arrest"]) else 1.44 * open + tremor
	var arrested = ctx["actor"].call("hotel_arrested")
	if arrested != null:
		var reach := Motion.in_out(Motion.seg(t, police - 0.56, police - 0.33))
		reach *= 1.0 - Motion.in_out(Motion.seg(t, police - 0.21, police + 0.06))
		arrested.aim_hand("r", _door.to_global(KNOB), reach, 0.11)
		arrested.tilt_head(-0.17 * open, -0.25 * open)
	_lid.rotation.x = -1.84
	return {"picture": _panel.global_position, "knob": _door.to_global(KNOB)}
