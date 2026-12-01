## A brief warm light, outward sparks and drifting smoke at a staged impact.
## Params: hit (scene time), size (visual radius in metres), light (optional energy).
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const CLOUD_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float age;
uniform float seed;
uniform float cinematic;
//NOISE
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz),
		INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz),
		INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float detail = fbm(vec3(p * 3.4 + vec2(seed, age * 0.4), seed + age * 0.3));
	detail += cinematic * (n3(vec3(p * 12.0, seed + age * 4.2)) - 0.47) * 0.29;
	float density = smoothstep(0.02, 0.32, 1.0 - length(p) + 0.65 * (detail - 0.7));
	float heat = exp(-age * mix(8.0, 5.3, cinematic));
	ALBEDO = mix(vec3(0.15, 0.115, 0.11) * (0.66 + detail), mix(vec3(1.0, 0.14, 0.018),
		vec3(3.2, 2.2, 0.82), smoothstep(0.35, 0.69, detail)), heat);
	ALPHA = density * (0.35 + 0.65 * heat) * (1.0 - smoothstep(0.55, mix(1.55, 2.33, cinematic), age));
}
"""

var _light: OmniLight3D
var _clouds: Array[MeshInstance3D] = []
var _drift: Array[Vector3] = []
var _sparks: Array[MeshInstance3D] = []
var _velocities: Array[Vector3] = []
var _radius := 1.0


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var p: Dictionary = g.get("params", {})
	_radius = float(p.get("size", 1.0))
	_light = Kit.omni(root, Vector3.ZERO, "#ffac58", 0.0, _radius * 10.0)
	var rng := Kit.rng(String(g["id"]))
	var cinematic := bool(p.get("cinematic", false))
	for i in (18 if cinematic else 8):
		var mat := Kit.shader(CLOUD_SHADER)
		mat.set_shader_parameter("seed", rng.randf_range(3.0, 50.0))
		mat.set_shader_parameter("cinematic", 1.0 if cinematic else 0.0)
		_clouds.append(Kit.quad(root, Vector2.ONE, Vector3.ZERO, mat))
		var direction := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.55, 1), rng.randf_range(-0.55, 0.55))
		_drift.append(direction if i > 0 else Vector3.ZERO)
	for i in (46 if cinematic else 20):
		var vi := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.7, 1), rng.randf_range(-0.65, 0.65)).normalized()
		_velocities.append(vi * rng.randf_range(2.7, 6.5))
		var color := "#ffb353" if i % 3 else "#fff5cd"
		_sparks.append(Kit.box(root, Vector3.ONE, Vector3.ZERO, Kit.lit(color, 4.5)))
	root.hide()
	return root


func pose(node: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var age := t - float(p.get("hit", g["t"]))
	var cinematic := bool(p.get("cinematic", false))
	node.visible = age >= 0.0 and age < (2.33 if cinematic else 1.55)
	if not node.visible:
		return {}
	_light.light_energy = float(p.get("light", 4.5)) * exp(-age * 13.0)
	var expansion := Motion.out_quint(Motion.seg(age, 0.0, 0.65))
	for i in _clouds.size():
		var cloud := _clouds[i]
		cloud.position = (_drift[i] * expansion * (1.38 if cinematic else 1.0) + Vector3.UP * 0.48 * age) * _radius
		var diameter := (0.32 + expansion * (1.8 if i == 0 else 0.92) + age * 0.32) * _radius
		if cinematic:
			diameter *= 0.85 + 0.29 * sin(i * 2.39 + 1.3)
		cloud.scale = Vector3(diameter, diameter, 1.0)
		(cloud.material_override as ShaderMaterial).set_shader_parameter("age", age)
	for i in _sparks.size():
		var spark := _sparks[i]
		var life := 0.32 + 0.031 * (i % 20)
		spark.visible = age < life
		if spark.visible:
			var direction := _velocities[i]
			var drag := exp(-age * 3.8)
			var span := (1.0 - drag) / 3.8
			var velocity := direction * drag + Vector3.DOWN * (0.4 + age) * age
			var width := 0.024 * (1.0 - age / life) * _radius
			spark.transform = Transform3D(Basis.looking_at(velocity.normalized()).scaled_local(
				Vector3(width, width, velocity.length() * width * 3.5)),
				(direction * span + Vector3.DOWN * 0.55 * age * age) * _radius)
	return {}
