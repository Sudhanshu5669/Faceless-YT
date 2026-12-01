## Camera-blocked aerial inserts. Paths, flashing trails and markers are illustration.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Gags = preload("res://scripts/timeline/gags.gd")
const Paths = preload("res://scripts/core/paths.gd")
const UAV := "incoming/sindoor_shield/blender/ram_uav_clean/scene.gltf"
const FPV := "incoming/sindoor_shield/sketchfab/fpv_drone/scene.gltf"
const HAZE := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float seed;
uniform float opacity = 1.0;
//NOISE
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float cloud = fbm(vec3(p * vec2(2.2, 2.8), seed));
	float density = smoothstep(0.13, 0.5, cloud) * (1.0 - smoothstep(0.27, 1.0, length(p)));
	ALBEDO = mix(vec3(0.05, 0.087, 0.14), vec3(0.32, 0.41, 0.54), cloud);
	ALPHA = density * 0.49 * opacity;
}
"""
const RETICLE := """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = abs(UV - 0.5);
	float a = (1.0 - smoothstep(0.009, 0.019, abs(max(p.x,p.y) - 0.443))) * smoothstep(0.277, 0.322, min(p.x,p.y));
	ALBEDO = vec3(0.29, 1.0, 0.68);
	ALPHA = a * 0.93;
}
"""
const SCREEN := """
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform sampler2D plate : source_color, filter_linear;
void fragment() {
	vec3 rgb = texture(plate, UV).rgb;
	float scan = 0.94 + 0.06 * sin(UV.y * 1110.0);
	ALBEDO = rgb * vec3(0.93, 1.0, 0.99) * scan;
}
"""

var _craft: Array[Node3D] = []
var _clouds: Array[Node3D] = []
var _lines: MultiMesh
var _line_offsets: Array[Vector3] = []
var _markers: Array[Node3D] = []
var _returns: Array[Node3D] = []
var _bursts: Array[Dictionary] = []
var _capture: SubViewport
var _view: Camera3D
var _monitor: Node3D
var _chase_light: OmniLight3D


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var p: Dictionary = g["params"]
	var mode := String(p["mode"])
	var count := int(p.get("count", 5))
	var rng := Kit.rng(String(g["id"]))
	for i in count:
		var vehicle := Node3D.new()
		root.add_child(vehicle)
		if mode in ["missile", "sirsa"] or (mode in ["rush", "screen"] and i == count - 1):
			_build_streak(vehicle, "#ffb678", true)
		else:
			var model := Kit.model(UAV if i % 3 != 2 else FPV)
			var box := Kit.bounds(model)
			var width := 3.6 if i % 3 != 2 else 1.65
			var scale := width / maxf(maxf(box.size.x, box.size.z), 0.001)
			model.scale = Vector3.ONE * scale
			model.position = -box.get_center() * scale
			model.rotation.y = PI
			vehicle.add_child(model)
			for x in [-0.39, 0.39]:
				Kit.ball(vehicle, 0.047, Vector3(x * width, -0.02, 0.2),
					Kit.lit("#ff6a51" if x < 0.0 else "#b4e2ef", 3.6), 8)
		_craft.append(vehicle)
		if mode == "screen":
			_markers.append(Kit.quad(root, Vector2.ONE * (3.4 if i % 3 != 2 else 2.1), Vector3.ZERO, Kit.shader(RETICLE)))
	for j in 33:
		var mat := Kit.shader(HAZE)
		mat.set_shader_parameter("seed", rng.randf_range(1.0, 55.0))
		var cloud := Kit.quad(root, Vector2(rng.randf_range(13.0, 47.0), rng.randf_range(5.0, 20.0)), Vector3.ZERO, mat)
		_clouds.append(cloud)
		var height := rng.randf_range(-10.0, -3.9) if j % 4 != 0 else rng.randf_range(6.3, 12.0)
		cloud.set_meta("origin", Vector3(rng.randf_range(-45, 45), height, rng.randf_range(-140, 95)))
	_build_lines(root, rng)
	for i in p.get("hits", []).size():
		var effect = Gags._load(Paths.repo_path("library/gags/impact_burst.gd")).new()
		var event := {"id": "%s_burst_%d" % [g["id"], i], "t": 0.0,
			"params": {"size": float(p.get("blast_scale", 2.2)) * (0.78 + i * 0.13), "light": 9.5, "cinematic": true}}
		var node: Node3D = effect.build(event)
		root.add_child(node)
		_bursts.append({"instance": effect, "node": node, "event": event})
		var trail := Node3D.new()
		if mode == "jam":
			Kit.rod(trail, Vector3(0, 0, -1.7), Vector3.ZERO, 0.038, Kit.lit("#ffd2a4", 7.5), 8, 0.068)
		else:
			_build_streak(trail, "#b9dbff", false)
		root.add_child(trail)
		_returns.append(trail)
	Kit.omni(root, Vector3(5, 5, 3), "#a9d3ff", 16.0, 45.0, false, 0.0)
	Kit.omni(root, Vector3(-8, 3, -10), "#ff9772", 12.0, 43.0, false, 0.0)
	if mode in ["rush", "screen"]:
		_chase_light = Kit.omni(root, Vector3.ZERO, "#a9d3ff", 17.0, 27.0, false, 0.0)
	if mode == "screen":
		_build_monitor(root)
	return root


func _build_streak(node: Node3D, tint: String, solid: bool) -> void:
	# A stylized silhouette with a luminous painted trail behind it.
	if solid:
		var panel := Kit.mat("#9aa1a6", 0.43, 0.36)
		var dark := Kit.mat("#53575b", 0.42, 0.51)
		Kit.cyl(node, 0.18, 0.19, 2.12, Vector3(0, 0, 0.27), panel, 18, Vector3(PI * 0.5, 0, 0))
		Kit.cyl(node, 0.021, 0.18, 0.63, Vector3(0, 0, 1.62), Kit.mat("#c3bbb6", 0.38, 0.43), 18, Vector3(PI * 0.5, 0, 0))
		for z in [-0.78, -0.16, 1.09]:
			Kit.cyl(node, 0.193, 0.193, 0.032, Vector3(0, 0, z), dark, 16, Vector3(PI * 0.5, 0, 0))
		for i in 4:
			var vane := Node3D.new()
			vane.rotation.z = PI * 0.5 * i
			node.add_child(vane)
			Kit.box(vane, Vector3(0.035, 0.37, 0.49), Vector3(0, 0.28, -0.6), dark, Vector3(0.23, 0, 0))
	Kit.ball(node, 0.19, Vector3(0, 0, -0.7 if solid else 0.0), Kit.lit(tint, 10.0), 14, Vector3(1, 1, 2.3))
	for i in 22:
		var u := float(i) / 22.0
		var c := Color(Color(tint), 0.48 * pow(1.0 - u, 2.3))
		var r := 0.12 + 0.14 * u
		Kit.ball(node, r, Vector3(sin(u * 14) * u * 0.33, -0.12 * u, -0.92 - i * 0.61),
			Kit.flat(c, true), 8, Vector3(1.0, 1.0, 3.7))


func _build_lines(root: Node3D, rng: RandomNumberGenerator) -> void:
	var dots := MultiMeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.016, 0.016, 1.0)
	_lines = MultiMesh.new()
	_lines.transform_format = MultiMesh.TRANSFORM_3D
	_lines.mesh = mesh
	_lines.instance_count = 84
	dots.multimesh = _lines
	dots.material_override = Kit.flat(Color(0.63, 0.78, 0.91, 0.28), true)
	dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dots.custom_aabb = AABB(Vector3(-60, -25, -180), Vector3(120, 90, 380))
	root.add_child(dots)
	for j in _lines.instance_count:
		var x := rng.randf_range(3.3, 19.0) * (-1.0 if j % 2 == 0 else 1.0)
		_line_offsets.append(Vector3(x, rng.randf_range(-6.0, 16.0), rng.randf_range(0, 90)))


func _build_monitor(root: Node3D) -> void:
	_capture = SubViewport.new()
	_capture.size = Vector2i(405, 720)
	_capture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(_capture)
	_view = Camera3D.new()
	_view.fov = 53.13
	_view.cull_mask = 1
	_capture.add_child(_view)
	_view.current = true
	_monitor = Node3D.new()
	_monitor.position = Vector3(0, 2.16, 340.0)
	root.add_child(_monitor)
	var shell := Kit.mat("#273544", 0.37, 0.52)
	var teal := Kit.lit("#4be2df", 1.5)
	for v in [
		Kit.slab(_monitor, Vector3(2.42, 3.86, 0.19), 0.068, Vector3.ZERO, shell),
		Kit.box(_monitor, Vector3(6.0, 0.13, 1.6), Vector3(0, -1.92, 0.32), shell),
		Kit.box(_monitor, Vector3(9.5, 5.5, 0.24), Vector3(0, 0.25, -0.7), Kit.mat("#173543")),
		Kit.box(_monitor, Vector3(3.1, 0.028, 0.028), Vector3(0, 2.07, 0.03), teal),
	]:
		v.layers = 2
	var mat := Kit.shader(SCREEN)
	mat.set_shader_parameter("plate", _capture.get_texture())
	var display := Kit.quad(_monitor, Vector2(1.98, 3.52), Vector3(0, 0, 0.111), mat)
	display.layers = 2
	var header := Kit.text(_monitor, "AKASHTEER", 0.145, "#a9fff1", Vector3(0, 1.85, 0.12), Vector3.ZERO, true, 1.1)
	header.layers = 2
	for x in [-2.9, 2.9]:
		var side := Kit.slab(_monitor, Vector3(1.65, 1.25, 0.12), 0.044, Vector3(x, -0.67, 0.12), shell)
		side.layers = 2
		for i in 5:
			var measure := Kit.box(_monitor, Vector3(0.74 + 0.13 * (i % 4), 0.02, 0.024),
				Vector3(x, -0.31 - i * 0.16, 0.19), teal)
			measure.layers = 2
	for row in 4:
		for col in 19:
			var key := Kit.box(_monitor, Vector3(0.079, 0.024, 0.076),
				Vector3(-0.76 + col * 0.085, -1.84, 0.48 + row * 0.086), Kit.mat("#8a9ba5", 0.58))
			key.layers = 2
	Kit.omni(_monitor, Vector3(0, 0.5, 3), "#63c7ff", 4.4, 8.0, false, 0.0)
	root.visibility_changed.connect(_sync_monitor.bind(root))


func _sync_monitor(root: Node3D) -> void:
	_capture.render_target_update_mode = SubViewport.UPDATE_ALWAYS if root.is_visible_in_tree() else SubViewport.UPDATE_DISABLED


func _formation(index: int, count: int, z: float, t: float) -> Vector3:
	var x := 0.0 if index == 0 else (-1.0 if index % 2 == 0 else 1.0) * (1.65 + 0.41 * index)
	return Vector3(x + sin(t * 3.2 + index) * 0.18, 0.04 + index * 0.65 + cos(t * 2.1 + index) * 0.23,
		z - index * 2.7 - 0.4 * count)


func pose(root: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var mode := String(p["mode"])
	var age := float(ctx["age"])
	var duration := maxf(float(g.get("until", t + 4.0)) - float(g["t"]), 0.01)
	var z := age * float(p.get("pace", 23.0))
	var hits: Array = p.get("hits", [])
	var cut := float(p.get("wide", INF))
	var wide := Motion.smooth(Motion.seg(t, cut - 0.16, cut + 0.28)) if cut < INF else 0.0
	var visual_t := t
	if mode == "lpu" and t >= cut:
		visual_t = float(hits[0]) - 0.14 + (t - cut) * 1.42
	var centre := Vector3(0, 1.4, z)
	if mode == "lpu":
		centre = Vector3(0, 2.2, 0)
		z = 0.0
	for i in _craft.size():
		var vehicle := _craft[i]
		var pos := _formation(i, _craft.size(), z, age)
		if mode == "lpu":
			var landmark := Vector3((i - 1.0) * 2.95, 1.25 + i * 1.14, -4.5 - i * 2.0)
			var k := Motion.seg(visual_t, float(g["t"]) - 0.74, float(hits[i]))
			pos = landmark + Vector3(-5.3, 2.2, -18.0) * (1.0 - k)
		elif mode in ["missile", "sirsa"]:
			pos = Vector3(sin(age * 0.75) * 1.8, 1.2 + age * 0.36, z)
			centre = pos
		vehicle.position = pos
		vehicle.rotation = Vector3(-0.055, 0.0, sin(age * 2.8 + i) * 0.13)
		var falling := mode == "jam" and i >= hits.size() and t > float(p.get("drop", INF))
		if falling:
			var fall := t - float(p["drop"]) - (i - hits.size()) * 0.095
			if fall >= 0.0:
				vehicle.position.y -= 8.0 * fall * fall
				vehicle.rotation = Vector3(fall * 2.3, fall * 1.35, fall * 3.2)
		vehicle.visible = i >= hits.size() or visual_t < float(hits[i])
		if i < _markers.size():
			_markers[i].visible = t >= float(p["mark"]) + 0.085 * i
			_markers[i].position = pos + Vector3(0, 0, 0.65)
	for i in _bursts.size():
		var hit := float(hits[i])
		var dt := visual_t - hit
		var pos := _craft[i].position
		if mode != "lpu":
			pos.z -= maxf(dt, 0.0) * float(p.get("pace", 23.0))
		var b := _bursts[i]
		b["node"].position = pos
		b["instance"].pose(b["node"], b["event"], dt, {})
		var trail := _returns[i]
		var start := pos + Vector3(6.2 + i * 0.8, -6.5, 6.0)
		var progress := Motion.seg(visual_t, hit - (0.12 if mode == "jam" else 0.38), hit)
		trail.visible = progress > 0.0 and progress < 1.0 and mode in ["lpu", "sirsa", "jam"]
		if trail.visible:
			var direction := (pos - start).normalized()
			trail.transform = Transform3D(Basis.looking_at(-direction), start.lerp(pos, progress))
	for cloud in _clouds:
		var origin: Vector3 = cloud.get_meta("origin")
		cloud.position = Vector3(origin.x - age * 1.6, origin.y, z + fposmod(origin.z - age * 25.0, 225.0) - 143.0)
		if mode == "jam":
			var drop := float(p["drop"])
			var haze := (cloud as MeshInstance3D).material_override as ShaderMaterial
			haze.set_shader_parameter("opacity", 1.0 - 0.72 * Motion.smooth(Motion.seg(t, drop - 0.17, drop + 0.37)))
	for j in _line_offsets.size():
		var o := _line_offsets[j]
		var lane := Vector3(o.x, o.y, z + fposmod(o.z - age * 63.0, 90.0) - 62.0)
		var length := 1.6 + float(j % 7) * 0.54
		_lines.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3(1.0, 1.0, length)), lane))
	var eye := centre + Vector3(3.9 - 3.6 * clampf(age / duration, 0, 1), 2.15, 13.5)
	var aim := centre + Vector3(0.05, 0.1, -5.0)
	if mode in ["rush", "screen"]:
		# Start alongside the lead craft and reveal the formation on the pull-back.
		var sweep := Motion.in_out(Motion.seg(age, 0.0, 1.42))
		var coast := Motion.smooth(Motion.seg(age, 1.44, 4.15))
		eye = centre + Vector3(5.4, 0.9, 7.7).lerp(Vector3(2.3, 2.8, 13.4), sweep)
		eye.x -= coast * 3.6
		aim = centre + Vector3(0.0, -0.44, -2.9).lerp(Vector3(0.04, 0.36, -5.0), sweep)
		_chase_light.position = centre + Vector3(-3.6, 6.8, 7.1)
	if mode in ["missile", "sirsa"]:
		var chase := Motion.smooth(Motion.seg(age, 0.0, 1.25))
		eye = centre + Vector3(1.87, 2.1, 5.5).lerp(Vector3(3.15, 1.22, 6.67), chase)
		aim = centre - Vector3(0.33, 0.0, 0.8)
		if mode == "sirsa" and not hits.is_empty():
			var after := maxf(0.0, t - float(hits[0]))
			eye.z -= after * float(p.get("pace", 23.0))
			aim.z -= after * float(p.get("pace", 23.0))
			eye += Vector3(3.0, 2.75, 9.8) * Motion.out_cubic(Motion.seg(after, 0.0, 0.61))
	elif mode == "jam":
		eye = eye.lerp(centre + Vector3(6.5, 4.9, 24), wide)
		if t > float(p.get("drop", INF)):
			aim.y -= Motion.smooth(Motion.seg(t, float(p["drop"]), float(p["drop"]) + 1.17)) * 6.2
	elif mode == "lpu":
		eye = Vector3(1.1, -0.28, 17.8).lerp(Vector3(-0.8, 4.5, 29.2), wide)
		aim = Vector3(0, 2.35, -6.5)
	if mode == "screen":
		_view.look_at_from_position(root.to_global(eye), root.to_global(aim), Vector3.UP)
		# First frame fills the same 9:16 view. The operator's monitor is then revealed.
		var pull := Motion.out_cubic(Motion.seg(age, 0.13, 1.12))
		var screen := _monitor.position
		eye = screen + Vector3(0.0, 0.0, 4.32).lerp(Vector3(0.4, 0.15, 8.7), pull)
		aim = screen + Vector3(0, -0.11 * pull, 0.111)
	return {"camera": root.to_global(eye), "focus": root.to_global(aim)}
