## A staged metaphor, with blocked gloves meeting at the word "catching."
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
var _dust: Array[Node3D] = []
var _rim: OmniLight3D
var _ribbons: Array[ImmediateMesh] = []
var _speed_layer: CanvasLayer
var _speed_material: ShaderMaterial
const SPEED_LINES := """
shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float strength = 0.0;
uniform float phase = 0.0;

void fragment() {
	vec2 p = (UV - vec2(0.5, 0.46)) * vec2(0.76, 1.0);
	float angle = atan(p.y, p.x) / 6.2831853 + 0.5;
	float lane = angle * 82.0;
	float seed = fract(sin(mod(floor(lane), 82.0) * 7.373 + 2.31) * 42659.9);
	float dist = length(p);
	float edge = smoothstep(0.16 + seed * 0.21, 0.29 + seed * 0.23, dist);
	float width = 0.012 + seed * seed * 0.14;
	float line = 1.0 - smoothstep(width, width + 0.05, abs(fract(lane) - 0.5));
	float traveling = 0.42 + 0.58 * pow(max(0.0, cos(dist * 41.0 - phase * 20.0 + seed * 8.0)), 3.0);
	COLOR = vec4(mix(vec3(0.62, 0.79, 1.0), vec3(1.0, 0.86, 0.65), seed),
		strength * edge * line * traveling * 0.72);
}
"""
const TRAIL := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
void fragment() {
	float edge = 1.0 - smoothstep(0.12, 0.5, abs(UV.y - 0.5));
	ALBEDO = COLOR.rgb * 2.5;
	ALPHA = COLOR.a * edge;
}
"""


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var gravel := Kit.textured("incoming/polyhaven_pokhran/textures/dry_ground_01_diff_2k.jpg",
		"incoming/polyhaven_pokhran/textures/dry_ground_01_nor_gl_2k.jpg",
		"incoming/polyhaven_pokhran/textures/dry_ground_01_rough_2k.jpg", Vector3.ONE * 0.43, Color("#73635c"), true)
	Kit.box(root, Vector3(70, 0.28, 60), Vector3(0, -0.14, -6), gravel)
	var lighting := Kit.mat("#2a3850")
	for i in 7:
		var x := (i - 3) * 5.7
		var z := -11.5 - absf(x) * 0.5
		Kit.rod(root, Vector3(x, 0, z), Vector3(x, 3.2, z), 0.055, lighting, 8)
		Kit.box(root, Vector3(0.31, 0.18, 0.12), Vector3(x, 3.16, z + 0.08), Kit.lit("#ffc88b", 3.7))
	var rng := Kit.rng(String(g["id"]))
	for i in 12:
		var x := -22.0 + i * 4.15
		var z := rng.randf_range(-27.0, -19.0)
		var tree := KitDB.instance("quaternius_nature/CommonTree_%d" % (i % 3 + 1), rng.randf_range(1.7, 2.9))
		root.add_child(tree)
		tree.position = Vector3(x, 0, z)
		var barrier := Kit.slab(root, Vector3(3.98, 0.72, 0.68), 0.08, Vector3(x, 0.29, -9.1), Kit.mat("#53515a", 0.91))
		barrier.rotation.y = rng.randf_range(-0.08, 0.08)
		if i % 2 == 0:
			Kit.box(root, Vector3(0.28, 0.13, 0.015), Vector3(x, 0.49, -8.74), Kit.lit("#e69d70", 0.9))
	for i in 9:
		var z := -4.0 + i * 1.55
		Kit.box(root, Vector3(0.052, 0.012, 0.25), Vector3(-2.45, 0.01, z), Kit.mat("#afa896", 0.83))
		Kit.box(root, Vector3(0.052, 0.012, 0.25), Vector3(2.44, 0.01, z), Kit.mat("#afa896", 0.83))
	Kit.omni(root, Vector3(-4.4, 0.7, -4.2), "#f4916a", 4.9, 12, false, 0.51)
	Kit.omni(root, Vector3(4.2, 0.95, -7.0), "#7ea4ff", 8.3, 16, false, 0.62)
	Kit.spot(root, Vector3(-4.2, 3.4, -3.8), Vector3(-0.4, 0.72, 0.0), "#ffa37a", 11.0, 15.0, 39, false, 0.63)
	Kit.spot(root, Vector3(4.6, 3.8, -4.0), Vector3(0.55, 1.3, 0.12), "#80d8ff", 13.5, 17.0, 35, false, 0.78)
	Kit.omni(root, Vector3(0, 2.25, 3.0), "#dbdcf1", 3.4, 7.7, false, 0.0)
	_rim = Kit.omni(root, Vector3(0, 1.16, 0.7), "#fff1ce", 0, 5.0, false, 0.2)
	for j in 23:
		_dust.append(Kit.ball(root, 0.035, Vector3.ZERO, Kit.lit("#ffba8d", 1.8), 7))
	for i in 2:
		var ribbon := MeshInstance3D.new()
		var mesh := ImmediateMesh.new()
		ribbon.mesh = mesh
		ribbon.material_override = Kit.shader(TRAIL)
		ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(ribbon)
		_ribbons.append(mesh)
	_speed_layer = CanvasLayer.new()
	_speed_layer.layer = 6
	_speed_layer.hide()
	root.add_child(_speed_layer)
	var glaze := ColorRect.new()
	glaze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speed_material = Kit.shader(SPEED_LINES)
	glaze.material = _speed_material
	_speed_layer.add_child(glaze)
	glaze.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.visibility_changed.connect(func():
		if not root.is_visible_in_tree():
			_speed_layer.hide())
	return root


func _hands(index: int, elapsed: float) -> Array[Vector3]:
	var level := 0.97 + 0.12 * cos(index * 1.79)
	var lane := (0.10 if index % 2 == 0 else -0.10)
	var attack := Motion.in_cubic(Motion.seg(elapsed, -0.061, 0.0))
	var release := Motion.out_cubic(Motion.seg(elapsed, 0.007, 0.050))
	var reach := attack * (1.0 - release)
	var shove := Motion.out_cubic(Motion.seg(elapsed, -0.044, 0.014)) * (1.0 - Motion.smooth(Motion.seg(elapsed, 0.021, 0.061)))
	var lead := Vector3(-0.43, level - 0.15, lane + 0.26).lerp(Vector3(0.065, level, lane), reach)
	lead.z += sin(attack * PI) * (0.16 if index % 2 == 0 else -0.17)
	lead.y += 0.105 * sin(attack * PI)
	var catch_pos := Vector3(0.43, level - 0.06, lane - 0.15).lerp(Vector3(0.033, level + 0.02, lane), shove)
	catch_pos.z -= maxf(0.0, elapsed) * shove * 2.06
	return [lead, catch_pos]


func _trails(index: int, elapsed: float) -> void:
	for side in _ribbons.size():
		var mesh := _ribbons[side]
		mesh.clear_surfaces()
		if elapsed < -0.050 or elapsed > 0.065:
			continue
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for j in 9:
			var tail := float(j) / 8.0
			var pos := _hands(index, minf(elapsed, 0.009) - (1.0 - tail) * 0.073)[side] + Vector3.BACK * 0.06
			var fade := Motion.smooth(Motion.seg(elapsed, -0.050, -0.008)) * (1.0 - Motion.smooth(Motion.seg(elapsed, 0.016, 0.065)))
			var width := (0.014 + 0.088 * sin(tail * 2.41)) * fade
			var tint := Color("#ffe0b5") if side == 0 else Color("#b6e9ff")
			tint.a = fade * tail * 0.83
			for edge in 2:
				mesh.surface_set_color(tint)
				mesh.surface_set_uv(Vector2(tail, edge))
				mesh.surface_add_vertex(pos + Vector3.UP * width * (-1.0 if edge == 0 else 1.0))
		mesh.surface_end()


func pose(root: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var firing := float(p["firing"])
	var catching := float(p["catching"])
	var dt := t - catching
	var age := float(ctx["age"])
	var contacts: Array = p["contacts"]
	var strike := 0
	for i in contacts.size():
		if t >= float(contacts[i]) - 0.062:
			strike = i
	var elapsed := t - float(contacts[strike])
	var reach := Motion.in_cubic(Motion.seg(elapsed, -0.061, 0.0)) * (1.0 - Motion.out_cubic(Motion.seg(elapsed, 0.008, 0.063)))
	var lock := Motion.smooth(Motion.seg(dt, -0.045, 0.012))
	var ready := Motion.smooth(Motion.seg(t, firing - 0.95, firing - 0.20))
	var recoil := maxf(Motion.wobble(dt, 4.9, 7.5), 0.0) if dt >= 0.0 else 0.0
	var rush := Motion.out_cubic(Motion.seg(t, float(contacts[0]) - 0.15, float(contacts[0]))) * (1.0 - Motion.smooth(Motion.seg(dt, -0.023, 0.16)))
	_speed_layer.visible = rush > 0.001
	_speed_material.set_shader_parameter("strength", rush * (0.49 + reach * 0.29))
	_speed_material.set_shader_parameter("phase", age)
	_trails(strike, elapsed)
	if ctx.has("actor"):
		var left = ctx["actor"].call("duel_left")
		var right = ctx["actor"].call("duel_right")
		if left != null and right != null:
			var depth := (-0.08 if strike % 2 == 0 else 0.08)
			left.position += Vector3(0.23 * ready + 0.12 * reach, reach * 0.036, depth * reach)
			right.position += Vector3(-0.19 * ready - 0.11 * reach + 0.075 * recoil, -0.036 * recoil, -depth * reach)
			left.rotate_object_local(Vector3.FORWARD, reach * 0.17)
			right.rotate_object_local(Vector3.FORWARD, -recoil * 0.15 + depth * reach)
			var hands := _hands(strike, elapsed)
			var left_active := "r" if strike % 2 == 0 else "l"
			var right_active := "l" if strike % 2 == 0 else "r"
			left.aim_hand(left_active, root.to_global(hands[0].lerp(Vector3(-0.024, 1.09, 0.10), lock)), 1.0)
			right.aim_hand(right_active, root.to_global(hands[1].lerp(Vector3(0.034, 1.085, 0.088), lock)), 1.0)
			left.aim_hand("l" if left_active == "r" else "r", root.to_global(Vector3(-0.46, 0.94, -0.19).lerp(Vector3(-0.05, 0.91, -0.11), lock)), 0.9)
			right.aim_hand("r" if right_active == "l" else "l", root.to_global(Vector3(0.48, 0.94, 0.21).lerp(Vector3(0.059, 0.92, -0.10), lock)), 0.9)
			left.tilt_head(0.10 - reach * 0.11)
			right.tilt_head(0.08 + recoil * 0.21, -0.1 * recoil)
	_rim.light_energy = (4.8 * exp(-dt * 18.0) if dt >= 0.0 else 0.0) + 2.8 * reach * rush
	for i in _dust.size():
		var mote := _dust[i]
		mote.visible = dt >= 0.0 and dt < 0.42 + i * 0.01
		if mote.visible:
			var angle := i * 2.399
			mote.position = Vector3(0.022, 1.1, 0.045) + Vector3(cos(angle) * 1.8, sin(angle) * 1.6, sin(i * 1.3) * 2.4) * dt
			mote.scale = Vector3.ONE * (1.0 - Motion.seg(dt, 0.12, 0.55))
	var camera := Vector3(-0.50, 1.30, 3.45)
	var focus := Vector3(0.0, 1.08, 0.0)
	if age < 0.30:
		camera = Vector3(0.10, 1.68, 1.49 - age * 0.66)
		focus = Vector3(-0.61, 1.34, 0.02)
	elif age < 0.59:
		camera = Vector3(-0.11, 1.57, 1.56 - (age - 0.30) * 0.63)
		focus = Vector3(0.64, 1.33, 0.02)
	elif t < float(contacts[0]) - 0.062:
		camera = Vector3(-0.69, 1.35, 3.39).lerp(Vector3(0.36, 1.48, 2.91), ready)
	elif t >= catching - 0.075:
		camera = Vector3(0.19 + recoil * 0.13, 1.19 + recoil * 0.065, 2.02 + recoil * 0.34)
		focus = Vector3(0, 1.08, 0.04)
	else:
		var angle := 0 if strike < 4 else (1 if strike < 9 else 2)
		var cuts := [Vector3(-0.43, 1.51, 2.86), Vector3(0.54, 1.21, 2.78), Vector3(-0.36, 1.40, 2.60)]
		camera = cuts[angle] - Vector3(0, reach * 0.033, reach * 0.14)
	return {"camera": root.to_global(camera), "focus": root.to_global(focus)}
