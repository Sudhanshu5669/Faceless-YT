## Florence from a reconstructed Palazzo Vecchio parapet, with an archival skyline.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const PANORAMA := "incoming/florence_monalisa/duomo_1890s.jpg"
const TEX := "incoming/polyhaven_monalisa/textures/"

const SKYLINE := """
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D photo : source_color, filter_linear_mipmap, repeat_disable;
void fragment() {
	vec2 p = vec2(0.175 + UV.x * 0.62, UV.y * 1.50 - 0.31);
	vec3 archive = texture(photo, vec2(p.x, clamp(p.y, 0.0, 0.947))).rgb;
	vec3 sky = mix(vec3(0.61, 0.72, 0.80), vec3(0.80, 0.83, 0.83), smoothstep(0.0, 0.30, UV.y));
	vec3 warm = archive * vec3(1.075, 1.045, 0.993);
	ALBEDO = mix(sky, warm, smoothstep(-0.11, 0.075, p.y));
}
"""

const FLAG := """
shader_type spatial;
render_mode cull_disabled;
uniform float age = 0.0;
uniform float breeze = 0.65;
void vertex() {
	float u = UV.x;
	float flap = sin(u * 8.5 - age * 9.8) * 0.145 + sin(u * 15.0 - age * 14.0 + UV.y) * 0.044;
	VERTEX.z += flap * u * breeze;
	VERTEX.y -= u * u * (0.145 - 0.066 * breeze);
}
void fragment() {
	vec3 green = vec3(0.026, 0.31, 0.12);
	vec3 cream = vec3(0.91, 0.86, 0.74);
	vec3 vermilion = vec3(0.67, 0.046, 0.067);
	vec3 color = UV.x < 0.333 ? green : (UV.x < 0.667 ? cream : vermilion);
	vec2 s = UV - vec2(0.50, 0.53);
	float shield = max(abs(s.x) / (0.093 * (1.0 - 0.56 * smoothstep(0.02, 0.19, s.y))), abs(s.y) / 0.17);
	if (shield < 1.0) {
		color = shield > 0.85 ? vec3(0.08, 0.22, 0.45) : vermilion;
		if (shield < 0.85 && (abs(s.x) < 0.014 || abs(s.y + 0.025) < 0.023)) {
			color = cream;
		}
	}
	float crown_curve = sin((s.x + 0.04) * 68.0);
	float crown_height = 0.041 + 0.044 * crown_curve * crown_curve;
	if (abs(s.x) < 0.061 && s.y < -0.181 && s.y > -0.181 - crown_height) {
		color = vec3(0.78, 0.50, 0.15);
	}
	float folds = cos(UV.x * 8.5 - age * 9.8);
	ALBEDO = color * (0.93 + 0.22 * folds * UV.x * breeze);
	ROUGHNESS = 0.91;
}
"""

var _flag: ShaderMaterial
var _birds: Array[Node3D] = []


func validate(g: Dictionary) -> Array:
	var params: Dictionary = g.get("params", {})
	var errors: Array = []
	if params.keys() != ["italy"]:
		errors.append("florence: expected the 'italy' time")
	if not FileAccess.file_exists(Kit.Paths.resolve(PANORAMA)):
		errors.append("florence: add the approved Photochrom panorama at " + PANORAMA)
	return errors


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var skyline := Kit.shader(SKYLINE)
	skyline.set_shader_parameter("photo", Kit.texture(PANORAMA))
	Kit.quad(root, Vector2(37.0, 63.0), Vector3(0, 2.15, -34.0), skyline)
	var stone := Kit.textured(TEX + "plastered_stone_wall_diff_2k.jpg",
		TEX + "plastered_stone_wall_nor_gl_2k.jpg", TEX + "plastered_stone_wall_rough_2k.jpg",
		Vector3.ONE * 0.73, Color("#bda681"), true)
	Kit.box(root, Vector3(8.2, 0.24, 6.0), Vector3(0, -0.12, 3.8), stone)
	Kit.box(root, Vector3(8.2, 1.04, 0.48), Vector3(0, 0.51, 0.86), stone)
	Kit.slab(root, Vector3(8.2, 0.13, 0.62), 0.027, Vector3(0, 1.085, 0.86), stone)
	for x in [-3.30, -1.82, 1.83, 3.31]:
		Kit.box(root, Vector3(0.69, 0.61, 0.49), Vector3(x, 1.37, 0.86), stone)
		Kit.slab(root, Vector3(0.77, 0.09, 0.57), 0.016, Vector3(x, 1.71, 0.86), stone)
	_make_flag(root)
	var feathers := Kit.mat("#555866", 0.91)
	for i in 4:
		var bird := Node3D.new()
		root.add_child(bird)
		Kit.ball(bird, 0.094, Vector3.ZERO, feathers, 10, Vector3(0.65, 0.62, 1.48))
		for side in [-1.0, 1.0]:
			var wing := Node3D.new()
			bird.add_child(wing)
			Kit.ball(wing, 0.15, Vector3(side * 0.126, 0.02, -0.034), feathers, 9, Vector3(1.06, 0.17, 0.53))
		_birds.append(bird)
	return root


func _make_flag(root: Node3D) -> void:
	var pole := Vector3(-1.17, 0.98, -0.11)
	var iron := Kit.mat("#393d3a", 0.44, 0.29)
	Kit.cyl(root, 0.024, 0.028, 1.98, pole + Vector3.UP * 0.99, iron, 12)
	Kit.ball(root, 0.038, pole + Vector3.UP * 2.0, Kit.mat("#a77d39", 0.38, 0.23), 14)
	var mesh := QuadMesh.new()
	mesh.size = Vector2(1.06, 0.71)
	mesh.subdivide_width = 20
	mesh.subdivide_depth = 8
	_flag = Kit.shader(FLAG)
	var banner := MeshInstance3D.new()
	banner.mesh = mesh
	banner.material_override = _flag
	banner.position = pole + Vector3(0.548, 1.52, 0)
	root.add_child(banner)


func pose(_node: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var italy := float(g["params"]["italy"])
	var age := t - float(g["t"])
	_flag.set_shader_parameter("age", age)
	_flag.set_shader_parameter("breeze", 0.65 + 0.52 * Motion.in_out(Motion.seg(t, italy - 0.39, italy + 0.11)))
	for i in _birds.size():
		var bird := _birds[i]
		bird.position = Vector3(4.1 - age * (5.2 - 0.25 * i) + i * 0.81,
			3.8 + i * 0.32 + sin(age * 3.0 + i) * 0.20, -10.9 - i * 2.4 + age * 1.4)
		bird.rotation.y = -1.29
		for wing in 2:
			var side := -1.0 if wing == 0 else 1.0
			(bird.get_child(wing + 1) as Node3D).rotation.z = side * sin(age * 29.0 + i * 2.2) * 0.91
	return {}
