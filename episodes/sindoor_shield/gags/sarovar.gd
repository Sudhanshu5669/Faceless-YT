## Harmandir Sahib viewed across the sarovar, with a walkable marble parikrama.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const WATER := """
shader_type spatial;
render_mode blend_mix, cull_disabled;
uniform float time;
varying vec3 world;
//NOISE
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = world.xz;
	float ripple = sin(p.y * 12.0 + sin(p.x * 2.0) * 2.0 - time * 2.8);
	float flecks = n3(vec3(p.x * 1.0, p.y * 3.3, time * 0.28));
	float warm = pow(max(0.0, ripple * 0.42 + flecks * 0.72 - 0.2), 3.0);
	float streak = exp(-pow((UV.x - 0.5 + 0.017 * ripple) * 7.0, 2.0));
	float reflection = warm * streak * smoothstep(0.22, 0.55, UV.y);
	ALBEDO = vec3(0.033, 0.076, 0.112) + reflection * vec3(0.64, 0.31, 0.08);
	EMISSION = reflection * vec3(0.75, 0.32, 0.06);
	NORMAL_MAP = vec3(0.5 + ripple * 0.12, 0.5 + (flecks - 0.5) * 0.13, 1.0);
	ROUGHNESS = 0.34;
	ALPHA = 0.56 + (1.0 - streak) * 0.28;
}
"""

var _water: ShaderMaterial


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var marble := Kit.mat("#d5ceba", 0.31)
	var seam := Kit.mat("#978f7b", 0.72)
	var brass := Kit.mat("#b78745", 0.45, 0.52)
	var arch := Kit.mat("#f0deba", 0.65)
	var lamp := Kit.lit("#ffdb92", 3.5)
	_water = Kit.shader(WATER)
	Kit.quad(root, Vector2(128, 117), Vector3(0, -0.04, 0), _water, Vector3(-PI * 0.5, 0, 0))
	var temple_path := "incoming/sindoor_shield/blender/golden_temple.glb"
	var temple := Kit.model(temple_path)
	var bounds := Kit.bounds(temple)
	temple.position = Vector3(-bounds.get_center().x, 0.56 - bounds.position.y, -bounds.get_center().z)
	root.add_child(temple)
	Kit.box(root, Vector3(21.4, 0.64, 21.4), Vector3(0, 0.21, 0), marble)
	Kit.box(root, Vector3(20.9, 0.13, 20.9), Vector3(0, 0.59, 0), seam)
	var reflection := Kit.model(temple_path)
	reflection.scale.y = -1.0
	reflection.position = Vector3(temple.position.x, -temple.position.y - 0.17, temple.position.z)
	root.add_child(reflection)
	Kit.box(root, Vector3(5, 0.31, 47.8), Vector3(0, 0.33, 34.0), marble)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.13, 0.09, 46.0), Vector3(side * 2.43, 1.39, 34.0), brass)
		for i in 23:
			var z := 12.0 + i * 2.0
			Kit.rod(root, Vector3(side * 2.43, 0.45, z), Vector3(side * 2.43, 1.39, z), 0.04, brass)
			if i % 4 == 0:
				Kit.ball(root, 0.105, Vector3(side * 2.43, 1.55, z), lamp, 12)
		for z in [-61.8, 61.8]:
			Kit.box(root, Vector3(141, 0.4, 10.0), Vector3(0, 0.01, z), marble)
		Kit.box(root, Vector3(10, 0.4, 119), Vector3(side * 68.4, 0.01, 0), marble)
		for i in 21:
			var x := -63.0 + 6.3 * i
			var p := Vector3(x, 0, -63.1)
			Kit.box(root, Vector3(0.44, 4.76, 0.52), p + Vector3.UP * 2.38, arch)
			Kit.box(root, Vector3(0.88, 0.25, 0.82), p + Vector3.UP * 4.22, marble)
			Kit.ball(root, 0.13, p + Vector3(0, 3.68, 0.38), lamp, 12)
		for i in 13:
			var z := -56.0 + i * 9.33
			Kit.rod(root, Vector3(side * 65.2, 0.16, z), Vector3(side * 65.2, 3.4, z), 0.051, brass)
			Kit.ball(root, 0.18, Vector3(side * 65.2, 3.48, z), lamp, 12)
	Kit.box(root, Vector3(138, 0.36, 4.0), Vector3(0, 4.74, -63.0), arch)
	Kit.box(root, Vector3(138, 3.2, 0.3), Vector3(0, 1.61, -65.1), Kit.mat("#a69c90"))
	for x in [-65.0, 0.0, 65.0]:
		Kit.cyl(root, 2.0, 2.32, 1.82, Vector3(x, 5.39, -63.0), marble)
		Kit.ball(root, 2.04, Vector3(x, 6.44, -63.0), arch, 20, Vector3(1.0, 0.69, 1.0))
		Kit.rod(root, Vector3(x, 7.54, -63.0), Vector3(x, 8.1, -63.0), 0.043, brass, 8, 0.014)
	for pos in [Vector3(-19, 4.2, 15), Vector3(18, 4.6, 12), Vector3(10, 4.9, -16), Vector3(-13, 4.2, -16)]:
		Kit.spot(root, pos, Vector3(0, 5.2, 0), "#ffbd70", 9.4, 34, 37, false, 0.26)
		Kit.spot(root, pos * Vector3(1, -1, 1), Vector3(0, -6.0, 0), "#e19b5a", 3.5, 32, 37, false, 0.0)
	return root


func pose(_node: Node3D, _g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	_water.set_shader_parameter("time", t)
	return {}
