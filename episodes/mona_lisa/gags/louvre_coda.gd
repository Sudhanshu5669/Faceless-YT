## A dramatized visitor tally in 1914 and the present-day Salle des États.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const TEX := "incoming/polyhaven_monalisa/textures/"
const PAINT := "incoming/paintings_monalisa/tex/"
const CASE := Vector3(0, 1.75, -10.2)
const PANE := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
uniform float streak = -1.0;
uniform float reflection = 0.0;
uniform float wink = 0.0;
float oval(vec2 p, vec2 at, vec2 radii) {
	return 1.0 - smoothstep(0.95, 1.02, length((p - at) / radii));
}
void fragment() {
	vec2 p = UV;
	float gleam = 1.0 - smoothstep(0.016, 0.115, abs(p.x - 0.23 * p.y - streak));
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 3.0);
	vec2 h = (p - vec2(0.30, 0.53)) * vec2(3.8, 4.2);
	float head = oval(h, vec2(0.0), vec2(0.48, 0.515));
	float hair = head * (1.0 - smoothstep(-0.19, -0.11, h.y - 0.23 * h.x * h.x));
	float lines = 0.76 + 0.17 * cos(h.x * 56.0 + h.y * 12.0);
	vec3 tone = mix(vec3(0.72, 0.79, 0.83), vec3(0.28, 0.30, 0.35) * lines, hair);
	float eye1 = oval(h, vec2(-0.14, 0.025), vec2(0.042, 0.057));
	float eye2 = oval(h, vec2(0.145, 0.025), vec2(mix(0.042, 0.090, wink), mix(0.057, 0.016, wink)));
	float mo = oval(h, vec2(-0.061, 0.176), vec2(0.08, 0.029)) +
		oval(h, vec2(0.068, 0.175), vec2(0.082, 0.029));
	tone = mix(tone, vec3(0.21, 0.24, 0.28), clamp(eye1 + eye2 + mo, 0.0, 1.0));
	float reflected = head * reflection;
	ALBEDO = mix(vec3(0.74, 0.89, 0.96), tone, reflected);
	ALPHA = clamp(0.054 + gleam * 0.37 + edge * 0.39 + reflected * 0.52, 0.0, 0.82);
}
"""

var _digits: Label3D
var _pane: ShaderMaterial
var _phones: Array[Node3D] = []


func validate(g: Dictionary) -> Array:
	var p: Dictionary = g.get("params", {})
	if p.get("mode") == "tally" and p.has("count") and p.size() == 2:
		return []
	if p.get("mode") == "modern" and p.has("glass") and p.has("wink") and p.size() == 3:
		return []
	return ["louvre_coda: expected 'tally' with count, or 'modern' with glass and wink"]


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	if g["params"]["mode"] == "tally":
		_tally(root)
	else:
		_modern(root)
	return root


func _tally(root: Node3D) -> void:
	var wood := Kit.textured(TEX + "old_wood_floor_diff_2k.jpg", "", "", Vector3.ONE, Color("#876344"))
	var brass := Kit.mat("#b38b48", 0.43, 0.42)
	var black := Kit.mat("#35413b", 0.74)
	Kit.slab(root, Vector3(0.56, 0.10, 0.41), 0.032, Vector3(0, 0.052, 0), wood)
	Kit.cyl(root, 0.052, 0.091, 1.05, Vector3(0, 0.57, 0), brass, 16)
	Kit.slab(root, Vector3(0.80, 0.42, 0.17), 0.034, Vector3(0, 1.28, 0), wood)
	Kit.slab(root, Vector3(0.70, 0.19, 0.047), 0.016, Vector3(0, 1.27, 0.100), black)
	Kit.text(root, "ENTRÉES", 0.077, "#e8d4a8", Vector3(0, 1.428, 0.100), Vector3.ZERO, false)
	_digits = Kit.text(root, "120 000", 0.145, "#f1dec0", Vector3(0, 1.289, 0.148))
	_digits.shaded = false
	Kit.rod(root, Vector3(-0.07, 1.04, 0.03), Vector3(-0.93, 1.04, 0.11), 0.026, brass, 10)


func _modern(root: Node3D) -> void:
	var parquet := Kit.textured(TEX + "herringbone_parquet_diff_2k.jpg", TEX + "herringbone_parquet_nor_gl_2k.jpg",
		TEX + "herringbone_parquet_rough_2k.jpg", Vector3.ONE * 0.45, Color("#d8bea4"), true)
	var blue := Kit.mat("#374f70", 0.87)
	var pale := Kit.mat("#e6dfcd", 0.82)
	var bronze := Kit.mat("#b18a4d", 0.42, 0.36)
	Kit.box(root, Vector3(24, 0.20, 28), Vector3(0, -0.10, 0), parquet)
	Kit.box(root, Vector3(24, 7.1, 0.19), Vector3(0, 3.55, -13.88), blue)
	Kit.box(root, Vector3(24, 7.1, 0.19), Vector3(0, 3.55, 13.88), blue)
	Kit.box(root, Vector3(24, 0.25, 28), Vector3(0, 7.1, 0), pale)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.21, 7.1, 28), Vector3(side * 11.9, 3.55, 0), blue)
		Kit.box(root, Vector3(0.31, 0.24, 27.8), Vector3(side * 11.78, 0.12, 0), pale)
	for z in [-9.1, -4.55, 0, 4.55, 9.1]:
		Kit.box(root, Vector3(13.1, 0.10, 3.7), Vector3(0, 6.92, z), Kit.lit("#fff1e3", 1.0))
		for x in [-6.6, -3.3, 0, 3.3, 6.6]:
			Kit.box(root, Vector3(0.065, 0.119, 3.75), Vector3(x, 6.86, z), pale)
		Kit.spot(root, Vector3(0, 6.72, z), Vector3(0, 0.0, z - 1.26), "#fff3e6", 3.4, 13.0, 50, z == -9.1, 0.26)
	_art(root, "wedding_at_cana", Vector3(0, 3.55, 13.70), Vector2(8.7, 5.9), PI, bronze)
	for side in [-1.0, 1.0]:
		_art(root, "titian_avalos_louvre", Vector3(side * 7.1, 2.40, -13.63), Vector2(1.28, 1.65), 0, bronze)
		_art(root, "concert_champetre", Vector3(side * 11.65, 2.50, -1.9), Vector2(2.1, 1.63), -side * PI / 2, bronze)
	Kit.box(root, Vector3(9.30, 4.89, 0.87), Vector3(0, 2.445, -10.86), blue)
	Kit.slab(root, Vector3(3.0, 2.66, 0.17), 0.033, CASE + Vector3(0, 0.18, -0.14), Kit.mat("#303746", 0.71))
	Kit.slab(root, Vector3(2.89, 2.45, 0.089), 0.028, CASE + Vector3(0, 0.19, -0.034), Kit.mat("#6e6e67", 0.76))
	_art(root, "mona_lisa", CASE + Vector3(0.08, 0.31, 0.064), Vector2(0.66, 0.96), 0.0, bronze)
	_pane = Kit.shader(PANE)
	Kit.quad(root, Vector2(2.82, 2.37), CASE + Vector3(0, 0.18, 0.143), _pane)
	Kit.text(root, "LA JOCONDE", 0.086, "#eee7d9", CASE + Vector3(0.08, -0.438, 0.103), Vector3.ZERO, false)
	for x in [-4.3, -2.16, 0.0, 2.16, 4.3]:
		Kit.cyl(root, 0.019, 0.026, 0.94, Vector3(x, 0.47, -7.95), Kit.mat("#6d7371", 0.44, 0.33), 13)
	Kit.rod(root, Vector3(-4.31, 0.89, -7.95), Vector3(4.31, 0.89, -7.95), 0.023, Kit.mat("#595a55"), 8)
	Kit.spot(root, Vector3(-0.43, 5.5, -7.05), CASE + Vector3(0, 0.20, 0), "#fff1df", 8.45, 12, 31.0, false, 0.3)
	Kit.spot(root, Vector3(2.7, 4.96, -9.12), Vector3(-0.25, 1.5, -7.1), "#e1edf1", 4.0, 10, 37, false, 0.2)
	for i in 6:
		var phone := Node3D.new()
		root.add_child(phone)
		Kit.slab(phone, Vector3(0.103, 0.18, 0.016), 0.008, Vector3.ZERO, Kit.mat("#252d32", 0.42))
		Kit.quad(phone, Vector2(0.084, 0.147), Vector3(0, 0, 0.010), Kit.lit("#bbddf0", 0.68))
		_phones.append(phone)


func _art(root: Node3D, file: String, at: Vector3, size: Vector2, yaw: float, border: Material) -> void:
	var node := Node3D.new()
	root.add_child(node)
	node.position = at
	node.rotation.y = yaw
	Kit.box(node, Vector3(size.x + 0.13, size.y + 0.13, 0.058), Vector3.ZERO, border)
	Kit.quad(node, size, Vector3(0, 0, 0.041), Kit.textured(PAINT + file + ".jpg"))


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	if p["mode"] == "tally":
		var count := float(p["count"])
		var k := Motion.out_cubic(Motion.seg(t, count - 0.86, count))
		var n := roundi(lerpf(103000.0, 120000.0, k))
		_digits.text = "%d %03d" % [int(n / 1000.0), n % 1000]
		return {}
	var glass := float(p["glass"])
	var wink := float(p["wink"])
	var flare := Motion.in_out(Motion.seg(t, glass - 0.24, glass + 0.34))
	_pane.set_shader_parameter("streak", lerpf(-0.35, 0.98, flare))
	_pane.set_shader_parameter("reflection", 0.73 * Motion.in_out(Motion.seg(t, wink - 0.74, wink - 0.14)))
	_pane.set_shader_parameter("wink", Motion.out_cubic(Motion.seg(t, wink - 0.07, wink + 0.09)))
	for i in _phones.size():
		var visitor = ctx["actor"].call("modern_phone_%d" % i)
		if visitor == null:
			continue
		var pulse := 0.035 * sin(t * 3.25 + i * 2.7)
		var hand: Vector3 = visitor.global_position + Vector3(0.115, 1.30 + pulse, -0.27)
		visitor.aim_hand("r", hand, 1.0, 0.16)
		_phones[i].position = node.to_local(visitor.bone_world("hand_r")) + Vector3(0.0, 0.074, -0.018)
		_phones[i].rotation.x = -0.11 + pulse
	return {"glass": node.to_global(CASE + Vector3(0, 0.18, 0.143))}
