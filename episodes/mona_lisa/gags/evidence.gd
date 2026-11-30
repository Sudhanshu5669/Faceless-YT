## Dramatized Paris police evidence room. The mark is a fictional ridge pattern on the recovered pane.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const ASSETS := "incoming/polyhaven_monalisa/"
const FLAT := Vector3(-PI / 2.0, 0, 0)
const PRINT_AT := Vector3(0.005, 0.782, 0.108)

const RIDGES := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
uniform float clarity = 0.45;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float outline = length(p * vec2(1.12, 0.99));
	vec2 whorl = vec2(p.x + 0.17 * p.y * p.y, (p.y - 0.18) * 0.71);
	float phase = 11.2 * length(whorl) + 0.31 * sin(10.0 * p.y) + 0.12 * sin(47.0 * p.x + p.y * 8.0);
	float ridge = smoothstep(0.03, 0.67, cos(phase * 6.28318));
	float broken = 0.72 + 0.28 * sin(p.x * 123.0 + p.y * 76.0) * sin(p.y * 94.0);
	ALBEDO = vec3(0.13, 0.09, 0.068);
	ALPHA = clarity * ridge * broken * (1.0 - smoothstep(0.62, 1.0, outline));
}
"""

var _ridges: ShaderMaterial
var _left_card: Node3D
var _right_card: Node3D
var _lamp: SpotLight3D


func validate(g: Dictionary) -> Array:
	var params: Dictionary = g.get("params", {})
	var keys := ["print", "left", "file"]
	var errors := []
	for key in params:
		if key not in keys:
			errors.append("evidence: unknown param '%s'" % key)
	for key in keys:
		if not params.has(key):
			errors.append("evidence: missing time '%s'" % key)
	return errors


func _surface(name: String, scale: float, tint: String) -> StandardMaterial3D:
	var prefix := ASSETS + "textures/" + name
	return Kit.textured(prefix + "_diff_2k.jpg", prefix + "_nor_gl_2k.jpg", prefix + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func _model(root: Node3D, name: String, position: Vector3, yaw: float, size: Vector3) -> Node3D:
	var item := Kit.model(ASSETS + "models/" + name + "/" + name + "_2k.gltf")
	root.add_child(item)
	item.position = position
	item.rotation.y = yaw
	item.scale = size
	return item


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var plaster := _surface("painted_plaster_wall", 0.65, "#d8d3b9")
	var dado := _surface("old_wood_floor", 0.60, "#55503d")
	var tile := _surface("granite_tile", 0.42, "#b7c1b5")
	Kit.box(root, Vector3(8.4, 0.20, 9.4), Vector3(0, -0.10, 0), tile)
	Kit.box(root, Vector3(8.4, 0.21, 9.4), Vector3(0, 4.75, 0), plaster)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.23, 4.70, 9.4), Vector3(side * 4.12, 2.35, 0), plaster)
		Kit.box(root, Vector3(0.10, 1.35, 9.4), Vector3(side * 3.98, 0.68, 0), dado)
	Kit.box(root, Vector3(8.4, 4.70, 0.25), Vector3(0, 2.35, -4.62), plaster)
	Kit.box(root, Vector3(8.22, 1.36, 0.13), Vector3(0, 0.68, -4.43), dado)
	for x in [-1.28, 0.62]:
		_window(root, Vector3(x, 3.08, -4.42), dado)
	_model(root, "vintage_cabinet_01", Vector3(-2.88, 0, -3.92), 0.0, Vector3(0.87, 1.16, 1))
	_model(root, "GothicCabinet_01", Vector3(2.69, 0, -3.85), 0.0, Vector3.ONE)
	_model(root, "painted_wooden_cabinet", Vector3(3.59, 0, -1.74), -PI / 2.0, Vector3.ONE)
	var table := _model(root, "dining_table", Vector3.ZERO, 0.0, Vector3(1.05, 0.95, 1.34))
	var cloth := table.find_child("*cloth*", true, false) as Node3D
	if cloth != null:
		cloth.hide()
	var felt := Kit.mat("#6d8983", 0.93)
	Kit.box(root, Vector3(1.26, 0.016, 1.40), Vector3(-0.07, 0.754, -0.015), felt)
	var glass := Kit.mat(Color(0.73, 0.87, 0.84, 0.19), 0.29, 0.0, 0.48)
	Kit.box(root, Vector3(0.98, 0.014, 1.32), Vector3(-0.07, 0.773, -0.012), glass)
	var edge := Kit.mat(Color(0.66, 0.90, 0.92, 0.57), 0.32)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.012, 0.013, 1.32), Vector3(-0.07 + side * 0.49, 0.774, -0.012), edge)
		Kit.box(root, Vector3(0.98, 0.013, 0.012), Vector3(-0.07, 0.774, -0.012 + side * 0.66), edge)
	_ridges = Kit.shader(RIDGES)
	Kit.quad(root, Vector2(0.121, 0.155), PRINT_AT, _ridges, FLAT)
	_left_card = _card(root, "POUCE GAUCHE", true)
	_right_card = _card(root, "POUCE DROIT", false)
	var stack := Kit.mat("#aa8d68", 0.86)
	for i in 6:
		Kit.box(root, Vector3(0.27, 0.009, 0.19), Vector3(0.71 + 0.006 * i, 0.75 + 0.009 * i, -0.26), stack,
			Vector3(0, 0.10 + 0.027 * i, 0))
	_model(root, "vintage_oil_lamp", Vector3(-0.82, 0.747, -0.31), 0.0, Vector3.ONE * 0.77)
	Kit.spot(root, Vector3(-0.92, 3.77, -3.97), Vector3(0.12, 0.80, 0.09), "#ffe5b0", 6.8, 8.2, 31.0, true, 1.55)
	Kit.spot(root, Vector3(2.1, 2.80, 0.26), Vector3(-0.26, 1.14, -0.67), "#f6e7cc", 2.7, 5.8, 40.0, false, 0.22)
	_lamp = Kit.spot(root, Vector3(-0.73, 1.29, -0.34), PRINT_AT, "#ffda9e", 1.9, 2.4, 29.0, false, 0.02)
	return root


func _window(root: Node3D, position: Vector3, trim: Material) -> void:
	Kit.box(root, Vector3(1.50, 2.40, 0.065), position, Kit.lit("#ffffe9", 1.7))
	for x in [-0.75, 0.00, 0.75]:
		Kit.box(root, Vector3(0.065, 2.52, 0.11), position + Vector3(x, 0, 0.06), trim)
	for y in [-1.22, -0.44, 0.39, 1.22]:
		Kit.box(root, Vector3(1.59, 0.08, 0.13), position + Vector3(0, y, 0.07), trim)


func _card(root: Node3D, title: String, small: bool) -> Node3D:
	var card := Node3D.new()
	root.add_child(card)
	var size := Vector3(0.22, 0.004, 0.075 if small else 0.15)
	Kit.slab(card, size, 0.0018, Vector3.ZERO, Kit.mat("#e7d8ad", 0.86))
	Kit.text(card, title, 0.025, "#362b22", Vector3(0, 0.003, 0.0 if small else -0.037), FLAT)
	if not small:
		var ink := Kit.shader(RIDGES)
		ink.set_shader_parameter("clarity", 0.95)
		Kit.quad(card, Vector2(0.049, 0.060), Vector3(0, 0.004, 0.028), ink, FLAT)
	return card


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var touch := float(g["params"]["print"])
	var left := float(g["params"]["left"])
	var filing := float(g["params"]["file"])
	var light := Motion.in_out(Motion.seg(t, touch - 0.32, touch + 0.14))
	_ridges.set_shader_parameter("clarity", lerpf(0.22, 0.96, light))
	_lamp.light_energy = lerpf(0.8, 2.7, light)
	var label_slide := Motion.in_out(Motion.seg(t, left - 0.32, left + 0.07))
	var record_slide := Motion.in_out(Motion.seg(t, filing - 0.23, filing + 0.30))
	_left_card.position = Vector3(-0.055, 0.786, lerpf(-0.51, 0.233, label_slide))
	_right_card.position = Vector3(lerpf(0.55, 0.06, record_slide), 0.789, -0.17)
	var examiner = ctx["actor"].call("evidence_examiner")
	if examiner != null:
		examiner.aim_hand("l", _left_card.to_global(Vector3(0.10, 0.021, -0.028)), 1.0 - label_slide)
		examiner.tilt_head(0.18 + 0.25 * light, -0.18)
	var clerk = ctx["actor"].call("evidence_clerk")
	if clerk != null:
		var hand := Motion.in_out(Motion.seg(t, filing - 0.44, filing - 0.23))
		hand *= 1.0 - Motion.in_out(Motion.seg(t, filing + 0.23, filing + 0.49))
		clerk.aim_hand("r", _right_card.to_global(Vector3(0.08, 0.016, -0.063)), hand)
	return {"print": node.to_global(PRINT_AT), "right_card": _right_card.global_position}
