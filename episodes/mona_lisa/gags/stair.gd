## A dramatized Visconti service stair: the top flight, working landing, and lower door share one stairwell.
## The frame, pane and wrapped panel are separate props. Timing parameters are scene seconds.
## A `carrier`-only instance reuses the wrapped panel outdoors without rebuilding the stairwell.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const TEX := "incoming/polyhaven_monalisa/textures/"
const PAINT := "incoming/paintings_monalisa/tex/"
const GILT_FRAME := "incoming/polyhaven_monalisa/models/fancy_picture_frame_02/fancy_picture_frame_02_2k.gltf"
const LANDING := 2.32
const UPPER := 4.55
const BENCH_Y := LANDING + 0.67
const PANEL := Vector3(0.15, BENCH_Y + 0.68, 2.96)
const FRAME_ON := Vector3(0.15, BENCH_Y + 0.68, 3.12)
const FRAME_REST := Vector3(0.65, BENCH_Y + 0.68, 3.66)
const PANE_ON := Vector3(0.15, BENCH_Y + 0.68, 2.79)
const PANE_REST := Vector3(-0.77, BENCH_Y + 0.62, 3.16)
const FRONT := Vector3(0, PI, 0)
const HINGE := Vector3(0.545, 0.0, -4.88)
const KNOB := Vector3(1.535, 1.11, 0.18)
const TOOLBOX := "incoming/polyhaven_monalisa/models/metal_toolbox/metal_toolbox_2k.gltf"

const PANE_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled;
uniform float streak = -1.0;
void fragment() {
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.6);
	float sheen = 1.0 - smoothstep(0.025, 0.19, abs(UV.x + UV.y * 0.28 - streak));
	ALBEDO = vec3(0.77, 0.91, 0.97);
	ROUGHNESS = 0.14;
	ALPHA = 0.06 + edge * 0.44 + sheen * 0.38;
	EMISSION = vec3(1.0, 0.89, 0.62) * sheen * 0.8;
}
"""

const LINEN_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform float fold = 0.0;
uniform float side = 1.0;
void vertex() {
	float free_edge = UV.x;
	float lag = sin(fold * 3.14159) * free_edge * UV.y * 0.15;
	float bend = clamp(fold - lag, 0.0, 1.0);
	float angle = mix(-1.57, 3.10, bend);
	float curl = free_edge * sin(free_edge * 3.14159) * sin(bend * 3.14159);
	VERTEX.x = side * free_edge * 0.40 * cos(angle);
	float ripple = sin(UV.y * 13.0 + free_edge * 4.0) * 0.021 + sin(UV.y * 24.0 + free_edge * 5.0) * 0.009;
	VERTEX.z = free_edge * 0.40 * sin(angle) + curl * 0.17 + ripple * free_edge;
	VERTEX.y -= free_edge * (0.14 * (1.0 - fold) + curl * 0.10 + ripple * 0.64);
}
void fragment() {
	float weave = sin(UV.x * 480.0) * sin(UV.y * 490.0) * 0.035;
	float edge = min(UV.x, min(UV.y, 1.0 - UV.y));
	float wrinkle = 0.055 * sin(UV.y * 13.0 + UV.x * 4.0) * UV.x;
	ALBEDO = vec3(0.86, 0.82, 0.73) * (0.93 + weave + wrinkle + 0.07 * smoothstep(0.0, 0.02, edge));
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = dot(n, VIEW) < 0.0 ? -n : n;
	ROUGHNESS = 0.92;
}
"""

const SHAFT_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;
uniform float strength = 0.15;
void fragment() {
	float across = 1.0 - abs(UV.x * 2.0 - 1.0);
	float soft = smoothstep(0.0, 0.67, across) * smoothstep(0.0, 0.18, UV.y) * smoothstep(0.0, 0.35, 1.0 - UV.y);
	vec4 p = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(scene_depth, SCREEN_UV).r, 1.0);
	float clear = smoothstep(0.0, 0.95, -p.z / p.w + VERTEX.z) * smoothstep(0.45, 2.4, -VERTEX.z);
	float view = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = vec3(1.0, 0.89, 0.67) * soft * clear * strength * view;
}
"""

var _frame: Node3D
var _glass: MeshInstance3D
var _panel: Node3D
var _smock_back: MeshInstance3D
var _door: Node3D
var _knob: Node3D
var _key: Node3D
var _toolbox: Node3D
var _pane_material: ShaderMaterial
var _linen: Array[ShaderMaterial] = []
var _shaft: SpotLight3D
var _beam: ShaderMaterial
var _motes: MultiMesh
var _mote_origins: Array[Vector3] = []


func validate(g: Dictionary) -> Array:
	var errors := []
	for key in g.get("params", {}):
		if key not in ["start", "frame", "glass", "smock", "lower", "locked", "knob", "approach", "open", "nod", "carrier"]:
			errors.append("stair: unknown param '%s'" % key)
	return errors


func _stone(name: String, scale: float, tint: String) -> StandardMaterial3D:
	return Kit.textured(TEX + name + "_diff_2k.jpg", TEX + name + "_nor_gl_2k.jpg",
		TEX + name + "_rough_2k.jpg", Vector3.ONE * scale, Color(tint), true)


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	if g.get("params", {}).has("carrier"):
		_build_panel(root)
		for cloth in _linen:
			cloth.set_shader_parameter("fold", 1.0)
		return root
	var floor := _stone("granite_tile", 0.44, "cbbfa9")
	var plaster := _stone("painted_plaster_wall", 0.45, "e6cfab")
	var ashlar := Kit.textured(TEX + "painted_plaster_wall_diff_2k.jpg", TEX + "large_sandstone_blocks_nor_gl_2k.jpg",
		TEX + "painted_plaster_wall_rough_2k.jpg", Vector3.ONE * 0.42, Color("dfceae"), true)
	var iron := Kit.mat("#2c3336", 0.49, 0.38)
	var oak := Kit.mat("#613f30", 0.71)
	_room(root, floor, plaster, ashlar, iron, oak)
	_workbench(root, oak)
	_lighting(root)
	return root


func _room(root: Node3D, floor: Material, plaster: Material, ashlar: Material, iron: Material, oak: Material) -> void:
	Kit.box(root, Vector3(7.4, 0.36, 10.2), Vector3(0, -0.18, 0.3), floor)
	Kit.box(root, Vector3(7.4, 0.24, 3.82), Vector3(0, LANDING - 0.12, 3.28), floor)
	Kit.box(root, Vector3(7.4, 0.28, 2.25), Vector3(0, UPPER - 0.14, -4.0), floor)
	Kit.box(root, Vector3(2.83, 0.22, 1.02), Vector3(-2.24, 4.89, 4.68), floor)
	for side in [-1.0, 1.0]:
		var x: float = side * 3.63
		if side > 0.0:
			Kit.box(root, Vector3(0.32, 7.85, 10.2), Vector3(x, 3.925, 0.28), plaster)
		else:
			Kit.box(root, Vector3(0.32, 7.85, 8.97), Vector3(x, 3.925, -0.335), plaster)
			Kit.box(root, Vector3(0.32, 5.0, 1.23), Vector3(x, 2.50, 4.765), plaster)
			Kit.box(root, Vector3(0.32, 0.75, 1.23), Vector3(x, 7.475, 4.765), ashlar)
		Kit.box(root, Vector3(0.13, 0.82, 10.0), Vector3(x - side * 0.19, 0.41, 0.29), ashlar)
		Kit.box(root, Vector3(0.11, 0.14, 10.0), Vector3(x - side * 0.19, 6.62, 0.29), ashlar)
	Kit.box(root, Vector3(7.4, 0.3, 10.3), Vector3(0, 7.87, 0.28), plaster)
	Kit.box(root, Vector3(7.4, 2.77, 0.34), Vector3(0, 6.42, -4.91), ashlar)
	Kit.box(root, Vector3(4.25, 4.95, 0.34), Vector3(-1.58, 2.475, -4.91), plaster)
	Kit.box(root, Vector3(1.4, 4.95, 0.34), Vector3(2.98, 2.475, -4.91), plaster)
	_lower_door(root, floor, plaster, ashlar, iron, oak)
	_top_wall(root, ashlar, plaster, iron)
	_flight(root, -2.14, -2.87, UPPER, 1.37, LANDING, 14, floor, iron)
	_flight(root, 2.12, 1.4, LANDING, -3.72, 0.0, 15, floor, iron)
	_rail(root, Vector3(-1.15, LANDING, 1.49), Vector3(1.13, LANDING, 1.49), 6, iron)
	_rail(root, Vector3(-3.45, 5.0, 4.17), Vector3(-0.84, 5.0, 4.17), 8, iron)
	Kit.box(root, Vector3(1.14, 0.20, 1.10), Vector3(-4.19, 4.90, 4.74), floor)
	Kit.box(root, Vector3(1.14, 2.26, 0.17), Vector3(-4.19, 6.11, 5.32), plaster)
	Kit.box(root, Vector3(0.16, 2.26, 1.10), Vector3(-4.76, 6.11, 4.74), ashlar)
	Kit.box(root, Vector3(0.45, 0.16, 1.24), Vector3(-3.62, 7.12, 4.76), ashlar)
	# A deep stone pier anchors the edge of the upper gallery and breaks the line of sight from its walkway.
	Kit.box(root, Vector3(0.30, 7.7, 0.46), Vector3(-0.81, 3.85, 4.90), ashlar)


func _lower_door(root: Node3D, floor: Material, plaster: Material, ashlar: Material, iron: Material, oak: Material) -> void:
	var brass := Kit.mat("#b58b4b", 0.34, 0.56)
	Kit.box(root, Vector3(2.02, 2.45, 0.39), Vector3(1.42, 3.68, -4.9), ashlar)
	for x in [0.58, 2.26]:
		Kit.box(root, Vector3(0.10, 2.53, 0.29), Vector3(x, 1.25, -4.90), oak)
	_door = Node3D.new()
	_door.position = HINGE
	root.add_child(_door)
	var panel_wood := Kit.mat("#785545", 0.60)
	Kit.box(_door, Vector3(1.64, 1.17, 0.16), Vector3(0.88, 0.61, 0), oak)
	Kit.slab(_door, Vector3(1.36, 0.72, 0.055), 0.012, Vector3(0.88, 0.54, 0.093), panel_wood)
	var glaze := Kit.mat(Color(0.66, 0.78, 0.73, 0.21), 0.31)
	Kit.box(_door, Vector3(1.48, 1.17, 0.019), Vector3(0.88, 1.75, -0.01), glaze)
	for x in [0.11, 0.88, 1.65]:
		Kit.box(_door, Vector3(0.09, 1.32, 0.16), Vector3(x, 1.78, 0), oak)
	for y in [1.15, 1.73, 2.43]:
		Kit.box(_door, Vector3(1.64, 0.076, 0.16), Vector3(0.88, y, 0), oak)
	for side in [-1.0, 1.0]:
		Kit.slab(_door, Vector3(0.13, 0.25, 0.018), 0.013, Vector3(KNOB.x, KNOB.y - 0.04, side * 0.093), brass)
		Kit.ball(_door, 0.018, Vector3(KNOB.x, KNOB.y - 0.095, side * 0.106), iron, 10, Vector3(0.56, 1.3, 0.4))
	Kit.ball(_door, 0.055, Vector3(KNOB.x, KNOB.y, -KNOB.z), brass, 16)
	_knob = Node3D.new()
	root.add_child(_knob)
	Kit.rod(_knob, Vector3(0, 0, -0.09), Vector3(0, 0, 0.005), 0.019, brass, 12)
	Kit.ball(_knob, 0.055, Vector3.ZERO, brass, 16, Vector3(1.0, 1.0, 0.74))
	_key = Node3D.new()
	root.add_child(_key)
	Kit.rod(_key, Vector3(0, 0, -0.055), Vector3(0, 0, 0.045), 0.010, brass, 10)
	Kit.box(_key, Vector3(0.02, 0.022, 0.018), Vector3(0, -0.01, -0.04), brass)
	Kit.ball(_key, 0.028, Vector3(0, 0, 0.046), brass, 12, Vector3(1, 0.75, 0.22))
	Kit.box(root, Vector3(5.25, 0.26, 4.8), Vector3(1.28, -0.13, -7.17), floor)
	Kit.box(root, Vector3(0.30, 3.3, 4.8), Vector3(-0.35, 1.65, -7.17), plaster)
	Kit.box(root, Vector3(0.30, 1.9, 4.8), Vector3(3.84, 0.95, -7.17), plaster)
	Kit.box(root, Vector3(0.12, 1.4, 4.8), Vector3(3.95, 2.58, -7.17), Kit.lit("#efdbba", 0.8))
	Kit.box(root, Vector3(5.25, 3.31, 0.28), Vector3(1.28, 1.655, -9.55), ashlar)
	Kit.box(root, Vector3(5.25, 0.20, 4.8), Vector3(1.28, 3.31, -7.17), plaster)
	Kit.spot(root, Vector3(3.68, 2.91, -7.02), Vector3(1.45, 0.54, -4.47), "#ffdfa9", 5.2, 8.0, 39.0, false, 0.52)
	Kit.spot(root, Vector3(0.64, 2.31, -2.80), Vector3(2.21, 1.05, -4.45), "#f0dfca", 2.4, 5.0, 42.0, false, 0.30)
	Kit.omni(root, Vector3(2.81, 1.9, -5.09), "#ffcf99", 0.9, 4.8, false, 0.20)
	_toolbox = Kit.model(TOOLBOX)
	root.add_child(_toolbox)
	_toolbox.scale = Vector3.ONE * 0.86
	var lid := _toolbox.find_child("metal_toolbox_lid", true, false) as Node3D
	if lid != null:
		lid.rotation.x = 0.0


func _top_wall(root: Node3D, ashlar: Material, plaster: Material, iron: Material) -> void:
	var z := 5.24
	Kit.box(root, Vector3(7.4, 3.72, 0.40), Vector3(0, 1.86, z), plaster)
	Kit.box(root, Vector3(4.07, 3.25, 0.40), Vector3(-1.66, 5.345, z), ashlar)
	Kit.box(root, Vector3(1.30, 3.25, 0.40), Vector3(3.05, 5.345, z), ashlar)
	Kit.box(root, Vector3(7.4, 0.85, 0.40), Vector3(0, 7.375, z), plaster)
	Kit.box(root, Vector3(2.42, 0.16, 0.69), Vector3(1.39, 3.73, z - 0.12), ashlar)
	Kit.box(root, Vector3(2.01, 3.18, 0.03), Vector3(1.39, 5.37, z + 0.12), Kit.lit("#f2dfb9", 1.85))
	for x in [0.39, 1.05, 1.72, 2.39]:
		Kit.box(root, Vector3(0.056, 3.26, 0.12), Vector3(x, 5.36, z + 0.02), iron)
	for y in [4.46, 5.25, 6.04]:
		Kit.box(root, Vector3(2.04, 0.06, 0.12), Vector3(1.39, y, z + 0.02), iron)


func _flight(root: Node3D, x: float, z0: float, y0: float, z1: float, y1: float, steps: int, floor: Material, iron: Material) -> void:
	var depth := absf(z1 - z0) / float(steps)
	var drop := (y0 - y1) / float(steps)
	for i in steps:
		var z := lerpf(z0, z1, (float(i) + 0.5) / float(steps))
		var y := y0 - float(i + 1) * drop
		Kit.slab(root, Vector3(1.94, drop + 0.14, depth + 0.025), 0.023, Vector3(x, y - (drop + 0.14) * 0.5, z), floor)
	var inner := x - signf(x) * 0.99
	_rail(root, Vector3(inner, y0, z0), Vector3(inner, y1, z1), steps + 1, iron)
	Kit.rod(root, Vector3(x, y0 - 0.2, z0), Vector3(x, y1 - 0.2, z1), 0.12, floor, 4)


func _rail(root: Node3D, from: Vector3, to: Vector3, posts: int, iron: Material) -> void:
	Kit.rod(root, from + Vector3.UP * 0.98, to + Vector3.UP * 0.98, 0.027, iron, 10)
	Kit.rod(root, from + Vector3.UP * 0.32, to + Vector3.UP * 0.32, 0.013, iron, 8)
	for i in posts:
		var p := from.lerp(to, float(i) / float(posts - 1))
		var thick := i == 0 or i == posts - 1
		Kit.rod(root, p, p + Vector3.UP * 0.98, 0.032 if thick else 0.013, iron, 8)
		if thick:
			Kit.ball(root, 0.046, p + Vector3.UP * 1.02, iron, 12)
		else:
			Kit.ball(root, 0.026, p + Vector3.UP * 0.56, iron, 8, Vector3(0.7, 1.55, 0.7))


func _workbench(root: Node3D, oak: Material) -> void:
	Kit.slab(root, Vector3(2.22, 0.14, 0.91), 0.035, Vector3(0.34, BENCH_Y - 0.07, 3.30), oak)
	for x in [-0.54, 1.22]:
		for z in [2.95, 3.64]:
			Kit.box(root, Vector3(0.12, 0.60, 0.12), Vector3(x, LANDING + 0.30, z), oak)
		Kit.rod(root, Vector3(x, LANDING + 0.26, 2.95), Vector3(x, LANDING + 0.34, 3.64), 0.04, oak, 4)
	var pad := Kit.mat("#746257", 0.92)
	Kit.slab(root, Vector3(1.43, 0.035, 0.56), 0.02, Vector3(0.22, BENCH_Y + 0.012, 3.38), pad)
	Kit.slab(root, Vector3(0.83, 0.11, 0.29), 0.019, Vector3(0.15, BENCH_Y + 0.055, 3.01), pad)
	for i in 3:
		var rack := Node3D.new()
		rack.rotation = Vector3(-0.17, -0.26 + float(i) * 0.11, 0.05 * float(i))
		rack.position = Vector3(-2.31 + float(i) * 0.36, LANDING + 0.67, 4.57 - float(i) * 0.14)
		root.add_child(rack)
		Kit.box(rack, Vector3(0.88, 1.24, 0.045), Vector3.ZERO, oak)
		Kit.quad(rack, Vector2(0.80, 1.16), Vector3(0, 0, -0.028), Kit.mat("#cac0a8", 0.94), FRONT)
	_build_panel(root)
	_frame = Node3D.new()
	root.add_child(_frame)
	var inset := Kit.model(GILT_FRAME)
	inset.scale = Vector3(0.74 / 0.392, 1.08 / 0.50, 1.5)
	_frame.add_child(inset)
	for part in inset.find_children("*canvas", "MeshInstance3D", true, false):
		(part as MeshInstance3D).hide()
	var walnut := Kit.mat("#493020", 0.52, 0.0, 0.59)
	for side in [-1.0, 1.0]:
		Kit.slab(_frame, Vector3(1.16, 0.10, 0.16), 0.012, Vector3(0, side * 0.71, 0.065), walnut, Vector3(PI / 2, 0, 0))
		Kit.slab(_frame, Vector3(0.10, 0.10, 1.41), 0.012, Vector3(side * 0.53, 0, 0.065), walnut, Vector3(PI / 2, 0, 0))
	_pane_material = Kit.shader(PANE_SHADER)
	_glass = Kit.quad(root, Vector2(0.98, 1.32), PANE_ON, _pane_material, FRONT)
	_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side in [-1.0, 1.0]:
		var glass_edge := Kit.mat(Color(0.63, 0.83, 0.86, 0.52), 0.19)
		Kit.box(_glass, Vector3(0.98, 0.008, 0.009), Vector3(0, side * 0.66, 0), glass_edge)
		Kit.box(_glass, Vector3(0.008, 1.32, 0.009), Vector3(side * 0.49, 0, 0), glass_edge)


func _build_panel(root: Node3D) -> void:
	_panel = Node3D.new()
	_panel.position = PANEL
	_panel.rotation = FRONT
	root.add_child(_panel)
	Kit.box(_panel, Vector3(0.75, 1.10, 0.035), Vector3.ZERO, Kit.mat("#634737", 0.72))
	Kit.quad(_panel, Vector2(0.74, 1.08), Vector3(0, 0, 0.020), Kit.textured(PAINT + "mona_lisa.jpg"))
	_smock_back = Kit.slab(_panel, Vector3(0.77, 1.13, 0.052), 0.025, Vector3(0, 0, -0.009), Kit.mat("#dcd1ba", 0.92))
	_smock_back.hide()
	for side in [-1.0, 1.0]:
		var m := Kit.shader(LINEN_SHADER)
		m.set_shader_parameter("side", side)
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.40, 1.19)
		mesh.subdivide_width = 12
		mesh.subdivide_depth = 12
		var flap := MeshInstance3D.new()
		flap.mesh = mesh
		flap.material_override = m
		flap.position = Vector3(side * 0.378, 0, 0.045 + (0.017 if side > 0.0 else 0.0))
		flap.custom_aabb = AABB(Vector3(-0.46, -0.74, -0.42), Vector3(0.92, 1.47, 0.92))
		_panel.add_child(flap)
		_linen.append(m)


func _lighting(root: Node3D) -> void:
	_shaft = Kit.spot(root, Vector3(1.50, 5.58, 4.98), Vector3(-0.78, 2.65, 2.38), "#ffe1a7", 7.3, 10.0, 20.0, true, 1.7)
	_shaft.spot_attenuation = 0.86
	Kit.spot(root, Vector3(-1.8, 4.65, 0.65), Vector3(0, 3.3, 3.1), "#fff0da", 2.55, 8.5, 38.0, false, 0.22)
	Kit.omni(root, Vector3(2.2, 4.42, 2.02), "#b9cee0", 0.86, 6.0, false, 0.18)
	Kit.omni(root, Vector3(-2.87, 5.97, 4.52), "#dfac76", 0.79, 3.1, false, 0.12)
	_beam = Kit.shader(SHAFT_SHADER)
	for i in 3:
		var top := Vector3(0.68 + 0.66 * i, 5.41, 4.96)
		var end := top + Vector3(-2.65, -3.22, -3.05)
		var dir := (top - end).normalized()
		for angle in [-0.35, 0.91]:
			var shaft := Kit.quad(root, Vector2(0.87, top.distance_to(end)), (top + end) * 0.5, _beam)
			shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shaft.look_at_from_position(shaft.position, shaft.position + Vector3.FORWARD.slide(dir), dir)
			shaft.rotate_object_local(Vector3.UP, angle)
	_motes = MultiMesh.new()
	_motes.transform_format = MultiMesh.TRANSFORM_3D
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.011
	mote_mesh.height = 0.022
	mote_mesh.radial_segments = 5
	mote_mesh.rings = 3
	_motes.mesh = mote_mesh
	_motes.instance_count = 52
	var rng := Kit.rng("visconti_stair_dust")
	for i in _motes.instance_count:
		var along := rng.randf_range(0.12, 0.85)
		_mote_origins.append(Vector3(1.4 - 2.30 * along + rng.randf_range(-0.84, 0.84),
			5.55 - 3.1 * along + rng.randf_range(-0.55, 0.55), 4.91 - 2.8 * along + rng.randf_range(-0.44, 0.44)))
	var dust := MultiMeshInstance3D.new()
	dust.multimesh = _motes
	dust.material_override = Kit.flat(Color(1.0, 0.91, 0.72, 0.19), true)
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(dust)


func _fold(t: float, hit: float, side: int) -> float:
	var delay := 0.15 if side == 0 else 0.0
	return Motion.in_out(Motion.seg(t, hit - 0.82 - delay, hit - delay))


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	if p.has("carrier"):
		var carrier = ctx["actor"].call(String(p["carrier"]))
		if carrier != null:
			_hold_panel(carrier)
		return {"panel": _panel.global_position}
	var start := float(p["start"])
	var frame_t := float(p["frame"])
	var glass_t := float(p["glass"])
	var smock_t := float(p["smock"])
	var frame_move := Motion.in_out(Motion.seg(t, frame_t - 0.67, frame_t))
	var pane_move := Motion.in_out(Motion.seg(t, glass_t - 0.69, glass_t))
	_frame.position = Motion.arc(FRAME_ON, FRAME_REST, 0.15, frame_move)
	_frame.rotation = FRONT + Vector3(-0.07 - 0.13 * frame_move, -0.11 * frame_move, -0.10 * frame_move)
	# Clear the panel sideways while the pane stays in front, then lean it back against the bench.
	var aside := Motion.out_cubic(Motion.seg(pane_move, 0.0, 0.72))
	var lean := Motion.in_out(Motion.seg(pane_move, 0.48, 1.0))
	_glass.position = Vector3(lerpf(PANE_ON.x, PANE_REST.x, aside),
		lerpf(PANE_ON.y, PANE_REST.y, pane_move) + 0.095 * sin(PI * pane_move),
		lerpf(PANE_ON.z, PANE_REST.z, lean) - 0.08 * sin(PI * aside))
	_glass.rotation = FRONT + Vector3(-0.04 - pane_move * 0.12, -pane_move * 0.36, pane_move * 0.14)
	_pane_material.set_shader_parameter("streak", lerpf(-0.24, 1.48, Motion.seg(t, glass_t - 0.28, glass_t + 0.29)))
	_shaft.light_energy = 7.0 + 0.32 * sin((t - start) * 0.94)
	_beam.set_shader_parameter("strength", 0.15 + 0.02 * sin((t - start) * 0.86))
	for i in _mote_origins.size():
		var phase := float(i) * 2.31 + (t - start) * 0.71
		var p0 := _mote_origins[i]
		_motes.set_instance_transform(i, Transform3D(Basis.IDENTITY,
			p0 + Vector3(0.11 * sin(phase), 0.08 * cos(phase * 0.66), 0.13 * cos(phase))))
	for i in _linen.size():
		_linen[i].set_shader_parameter("fold", _fold(t, smock_t, i))
	_panel.position = PANEL
	_panel.rotation = FRONT
	_smock_back.hide()
	_knob.position = HINGE + KNOB
	_knob.rotation = Vector3.ZERO
	_door.rotation.y = 0.0
	_toolbox.hide()
	_key.hide()
	if t < float(p["lower"]):
		var actor = ctx["actor"].call("stair_peruggia")
		if actor != null:
			_pose_actor(actor, node, t, frame_t, glass_t, smock_t)
	else:
		_pose_door(p, t, ctx)
	return {"landing": node.to_global(Vector3(0, LANDING, 2.4)), "door": node.to_global(Vector3(1.42, 1.15, -4.70)),
		"panel": _panel.global_position, "pane": _glass.global_position}


func _pose_door(p: Dictionary, t: float, ctx: Dictionary) -> void:
	var locked := float(p["locked"])
	var loose := float(p["knob"])
	var approach := float(p["approach"])
	var opens := float(p["open"])
	var nod := float(p["nod"])
	var rattle := 0.012 * sin(TAU * 8.0 * (t - locked)) * Motion.seg(t, locked - 0.23, locked)
	rattle *= 1.0 - Motion.seg(t, locked, locked + 0.24)
	var swing := Motion.in_out(Motion.seg(t, opens - 0.13, opens + 0.64))
	_door.rotation.y = 1.13 * swing + rattle
	var actor = ctx["actor"].call("stair_carry")
	if actor != null:
		_pose_carrier(actor, t, locked, loose, approach, nod)
	var plumber = ctx["actor"].call("stair_plumber")
	if plumber != null:
		var unlock := Motion.in_out(Motion.seg(t, opens - 0.49, opens - 0.21))
		var release := 1.0 - Motion.in_out(Motion.seg(t, opens + 0.14, opens + 0.47))
		var keyhole := _door.to_global(Vector3(KNOB.x, KNOB.y - 0.09, -0.18))
		plumber.aim_hand("l", keyhole, unlock * release)
		_key.visible = unlock > 0.0 and release > 0.0
		_key.global_position = plumber.bone_world("hand_l") + Vector3(0, 0, 0.03)
		_key.rotation.z = -1.25 * Motion.in_out(Motion.seg(t, opens - 0.21, opens - 0.04))
		plumber.tilt_head(0.12 * unlock * release + 0.15 * sin(PI * Motion.seg(t, nod - 0.13, nod + 0.25)), -0.13 * swing)
		_toolbox.show()
		_toolbox.global_position = plumber.bone_world("hand_r") - Vector3.UP * 0.18
		_toolbox.global_rotation = Vector3(0.045 * sin(t * 8.0), plumber.rotation.y + PI * 0.5, 0)


func _hold_panel(actor) -> void:
	var forward := Vector3(sin(actor.rotation.y), 0, cos(actor.rotation.y))
	var left := Vector3(cos(actor.rotation.y), 0, -sin(actor.rotation.y))
	var chest: Vector3 = actor.bone_world("spine_03")
	var support := chest - left * 0.33 + forward * 0.15 - Vector3.UP * 0.20
	actor.aim_hand("r", support)
	_smock_back.show()
	_panel.global_position = actor.bone_world("hand_r") - left * 0.046 + Vector3.UP * 0.14
	_panel.global_rotation = Vector3(0.09, actor.rotation.y + PI * 0.5, -0.14)


func _pose_carrier(actor, t: float, locked: float, loose: float, approach: float, nod: float) -> void:
	_hold_panel(actor)
	var forward := Vector3(sin(actor.rotation.y), 0, cos(actor.rotation.y))
	var left := Vector3(cos(actor.rotation.y), 0, -sin(actor.rotation.y))
	var chest: Vector3 = actor.bone_world("spine_03")
	var reach := Motion.in_out(Motion.seg(t, locked - 0.22, locked - 0.045))
	var remove := Motion.in_out(Motion.seg(t, loose - 0.15, loose + 0.26))
	var twist := Motion.seg(t, locked + 0.31, loose)
	var knob_world := _door.to_global(KNOB)
	var pull := knob_world + Vector3(0.10, -0.08, 0.12) * remove
	var pocket := chest + left * 0.23 + forward * 0.11 - Vector3.UP * 0.32
	var withdraw := Motion.in_out(Motion.seg(t, loose + 0.22, loose + 0.69))
	actor.aim_hand("l", pull.lerp(pocket, withdraw), reach, 0.02 * (1.0 - withdraw))
	_knob.global_position = pull.lerp(actor.bone_world("hand_l"), remove)
	_knob.global_rotation = Vector3(-0.27 * remove, _door.rotation.y, -TAU * twist)
	var look_up := Motion.in_out(Motion.seg(t, approach - 0.22, approach + 0.14))
	var bow := sin(PI * Motion.seg(t, nod - 0.12, nod + 0.28))
	actor.tilt_head(0.26 * reach * (1.0 - look_up) - 0.13 * look_up + 0.17 * bow, 0.72 * look_up)


func _pose_actor(actor, node: Node3D, t: float, frame_t: float, glass_t: float, smock_t: float) -> void:
	var frame_grip := Motion.in_out(Motion.seg(t, frame_t - 1.0, frame_t - 0.67)) * (1.0 - Motion.in_out(Motion.seg(t, frame_t, frame_t + 0.22)))
	var glass_grip := Motion.in_out(Motion.seg(t, glass_t - 0.97, glass_t - 0.69)) * (1.0 - Motion.in_out(Motion.seg(t, glass_t, glass_t + 0.21)))
	if frame_grip > 0.0:
		actor.aim_hand("l", _frame.to_global(Vector3(0.53, -0.19, 0.14)), frame_grip)
		actor.aim_hand("r", _frame.to_global(Vector3(0.39, -0.47, 0.13)), frame_grip)
	if glass_grip > 0.0:
		actor.aim_hand("l", _glass.to_global(Vector3(0.48, -0.24, 0.02)), glass_grip)
		actor.aim_hand("r", _glass.to_global(Vector3(0.30, -0.42, 0.03)), glass_grip)
	for i in _linen.size():
		var side := -1.0 if i == 0 else 1.0
		var delay := 0.15 if i == 0 else 0.0
		var hold := Motion.in_out(Motion.seg(t, smock_t - 1.03 - delay, smock_t - 0.82 - delay))
		hold *= 1.0 - Motion.in_out(Motion.seg(t, smock_t + 0.12, smock_t + 0.44))
		var fold := _fold(t, smock_t, i)
		var angle := lerpf(-1.57, 3.10, fold - sin(PI * fold) * 0.097)
		var edge := PANEL + Vector3(-side * (0.378 + 0.40 * cos(angle)), -0.17, -0.06 - 0.40 * sin(angle))
		actor.aim_hand("r" if i == 0 else "l", node.to_global(edge), hold)
	actor.tilt_head(0.10 + 0.13 * sin(Motion.seg(t, frame_t - 1.4, smock_t) * PI),
		0.30 * maxf(frame_grip, glass_grip) - 0.12)
