## The Amritsar launch and gun from different cameras in the same staged field.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
var _panel: CanvasLayer
var _capture: SubViewport
var _view: Camera3D
var _flash: OmniLight3D
var _motor: Node3D
var _plumes: Array[MeshInstance3D] = []
var _streaks: Array[MeshInstance3D] = []
var _plume_mats: Array[ShaderMaterial] = []
const VAPOUR := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float life;
uniform float seed;
//NOISE
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float n = fbm(vec3(p * (2.8 + life), seed + life * 0.3));
	float keep = 1.0 - smoothstep(0.2, 1.0, length(p) + (0.51 - n) * 0.62);
	ALBEDO = mix(vec3(0.23, 0.21, 0.23) * (0.62 + n), vec3(1.28, 0.39, 0.095), exp(-life * 9.8) * n);
	ALPHA = keep * (1.0 - smoothstep(0.0, 1.0, life)) * 0.82;
}
"""


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	_capture = SubViewport.new()
	_capture.size = Vector2i(810, 720)
	_capture.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(_capture)
	_view = Camera3D.new()
	_view.fov = 46.0
	_capture.add_child(_view)
	_view.current = true
	_panel = CanvasLayer.new()
	_panel.layer = 6
	_panel.visible = false
	root.add_child(_panel)
	var half := TextureRect.new()
	half.mouse_filter = Control.MOUSE_FILTER_IGNORE
	half.texture = _capture.get_texture()
	half.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	half.stretch_mode = TextureRect.STRETCH_SCALE
	_panel.add_child(half)
	half.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	half.anchor_top = 0.5
	half.offset_top = 0.0
	half.offset_bottom = 0.0
	var divider := ColorRect.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.color = Color("#121722")
	half.add_child(divider)
	divider.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	divider.offset_bottom = 5.0
	root.visibility_changed.connect(_on_visibility.bind(root))
	_flash = Kit.omni(root, Vector3.ZERO, "#ffb363", 0.0, 24.0, false, 0.45)
	_motor = Node3D.new()
	# Glowing fictional prop, filmed from behind and below.
	Kit.cyl(_motor, 0.16, 0.18, 2.85, Vector3.ZERO, Kit.mat("#e0e6e7", 0.3, 0.35), 18)
	Kit.ball(_motor, 0.16, Vector3(0, 1.4, 0), Kit.mat("#b6c3cd", 0.28, 0.52), 14, Vector3(1, 3.7, 1))
	Kit.ball(_motor, 0.25, Vector3(0, -1.5, 0), Kit.lit("#ffe7aa", 11.0), 14, Vector3(0.8, 3.8, 0.82))
	Kit.ball(_motor, 0.22, Vector3(0, -2.5, 0), Kit.flat(Color(1, 0.39, 0.10, 0.68), true), 14, Vector3(1.0, 6.5, 1.0))
	root.add_child(_motor)
	for i in 28:
		var mat := Kit.shader(VAPOUR)
		mat.set_shader_parameter("seed", i * 2.13 + 0.15)
		_plume_mats.append(mat)
		_plumes.append(Kit.quad(root, Vector2.ONE, Vector3.ZERO, mat))
	for i in 13:
		_streaks.append(Kit.ball(root, 0.09, Vector3.ZERO, Kit.lit("#ffbb79", 7.0), 8, Vector3(1, 1, 10)))
	return root


func _on_visibility(root: Node3D) -> void:
	if not root.is_visible_in_tree():
		_panel.hide()
		_capture.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _path(dt: float) -> Vector3:
	return Vector3(-3.4 - dt * 5.75, 3.0 + 8.4 * dt + 30.0 * dt * dt, -4.6 - dt * 11.7)


func pose(root: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var launch := float(p["launch"])
	var split := float(p["split"])
	var payoff := float(p["payoff"])
	var age := t - launch
	var launch_pos := _path(maxf(age, 0.0))
	_motor.visible = age >= 0.0 and age < 1.25
	_motor.position = launch_pos
	var pointing := (_path(maxf(age, 0.0) + 0.015) - launch_pos).normalized()
	var across := pointing.cross(Vector3.BACK).normalized()
	_motor.basis = Basis(across, pointing, across.cross(pointing))
	var motor_light := 14.0 * exp(-age * 6.0) if age >= 0.0 else 0.0
	var muzzle: Dictionary = ctx["point"].call("set_amritsar_fire.flash")
	var ray: Dictionary = ctx["point"].call("set_amritsar_fire.flight")
	var flash_pos := root.to_local(muzzle["pos"]) if not muzzle.has("error") else Vector3(4.22, 2.14, -5.78)
	var outward := (root.to_local(ray["pos"]) - flash_pos).normalized() if not ray.has("error") else Vector3(0.83, 0.4, -0.35)
	_flash.position = launch_pos if t < split else flash_pos
	var show_panel := t >= split and t < payoff - 0.41
	_panel.visible = show_panel
	_capture.render_target_update_mode = SubViewport.UPDATE_ALWAYS if show_panel else SubViewport.UPDATE_DISABLED
	if show_panel:
		var step := Motion.seg(t, split, payoff)
		var r := Vector3(7.45 - step * 0.84, 1.99, -0.12 - step * 1.52)
		var nudge := Vector3(0.01 * sin(t * 53.0), 0.012 * cos(t * 62.0), 0)
		_view.look_at_from_position(root.to_global(r + nudge), root.to_global(Vector3(3.4, 1.58, -5.8)), Vector3.UP)
	var since := t - split
	var flicker := 0.0
	for i in _streaks.size():
		var dt := since - i * 0.128
		var trail := _streaks[i]
		trail.visible = show_panel and dt >= 0.0 and dt < 0.27
		if trail.visible:
			var travel := outward * 37.0 + Vector3(0, sin(i) * 0.35, cos(i) * 0.48)
			trail.transform = Transform3D(Basis.looking_at(travel.normalized()).scaled_local(Vector3(0.42, 0.42, 2.2)),
				flash_pos + travel * dt)
			flicker = maxf(flicker, exp(-dt * 37.0) * 11.7)
	_flash.light_energy = motor_light + flicker
	for i in _plumes.size():
		var emit := i * 0.041
		var dt := age - emit
		var cloud := _plumes[i]
		cloud.visible = dt >= 0.0 and dt < 2.4
		if cloud.visible:
			var anchor := _path(emit)
			cloud.position = anchor + Vector3(sin(i * 2.1) * 0.42, -1.0 + dt * 0.64, cos(i * 1.3) * 0.37)
			var s := 0.65 + Motion.out_quint(Motion.seg(dt, 0.0, 1.6)) * (2.65 - emit)
			cloud.scale = Vector3(s, s, 1)
			_plume_mats[i].set_shader_parameter("life", dt / 2.4)
	var eye := Vector3(-6.1, 1.49, 4.6)
	var aim := Vector3(-3.2, 2.65, -4.4)
	if age >= 0.0 and age < 0.73:
		var drift := Motion.out_cubic(Motion.seg(age, 0.0, 0.73))
		aim = aim.lerp(_path(minf(age, 0.42)), drift * 0.76)
	elif age >= 0.73:
		eye = Vector3(-1.82, 2.64, 10.6)
		aim = Vector3(-0.98, 7.3, -13.2)
	if show_panel:
		aim = Vector3(-3.5, 2.2, -6.1)
		eye = Vector3(-6.3, 0.92, 9.1)
		# The upper view is composed high to leave the lower half to the gun.
		aim.y -= 2.2
	return {"camera": root.to_global(eye), "focus": root.to_global(aim)}
