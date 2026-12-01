## A dramatized crossing on Leonardo's journey to France. The horse uses the imported walk cycle.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const HORSE := "incoming/quaternius_horse/horse.glb"
const SPEED := 1.36
const ROCK := """
shader_type spatial;
render_mode cull_disabled;
varying vec3 local_point;
varying vec3 terrain_normal;
void vertex() { local_point = VERTEX; terrain_normal = NORMAL; }
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}
void fragment() {
	vec3 p = local_point;
	float fleck = (noise(p.xz * 0.47) * 0.68 + noise(p.xz * 2.1) * 0.32) * 2.0 - 1.0;
	vec3 grass = vec3(0.19, 0.23, 0.135) * (1.0 + 0.15 * fleck);
	vec3 rock = vec3(0.34, 0.35, 0.33) * (1.0 + 0.22 * fleck);
	float slope = 1.0 - abs(normalize(terrain_normal).y);
	float snow = smoothstep(17.0, 30.0, p.y + fleck * 3.0 - slope * 5.0);
	float road = 1.0 - smoothstep(1.25, 2.35, abs(p.z));
	vec3 mountain = mix(mix(grass, rock, max(slope, smoothstep(1.0, 17.0, p.y))), vec3(0.89, 0.92, 0.91), snow);
	ALBEDO = mix(mountain, vec3(0.43, 0.34, 0.22) * (1.0 + fleck * 0.15), road);
	ROUGHNESS = 1.0;
}
"""

var _rig: Node3D
var _walk: AnimationPlayer
var _clip := ""
var _wheels: Array[Node3D] = []


func _height(x: float, z: float) -> float:
	var p := absf(z)
	if p < 2.5:
		return 0.0
	var swell := sin(x * 0.112 + z * 0.085) * 0.46 + cos(x * 0.199 - z * 0.097) * 0.24
	if z > 0.0:
		return minf(p - 2.5, 8.0) * (0.08 + swell * 0.12)
	var ridge := exp(-pow((z + 53.0) / 36.0, 2.0))
	var high := exp(-pow((z + 129.0) / 52.0, 2.0))
	var teeth := 0.56 + absf(sin(x * 0.062 + z * 0.021)) * 0.39 + 0.13 * sin(x * 0.127 - z * 0.095)
	return smoothstep(2.5, 12.0, p) * (swell * 2.2 + ridge * teeth * 40.0 + high * (0.7 + swell) * 46.0 - 3.6)


func _ground(root: Node3D) -> void:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 128
	for j in n:
		for i in n:
			var x := -160.0 + 2.5 * i
			var z := -200.0 + 1.72 * j
			var a := Vector3(x, _height(x, z), z)
			var b := Vector3(x + 2.5, _height(x + 2.5, z), z)
			var c := Vector3(x + 2.5, _height(x + 2.5, z + 1.72), z + 1.72)
			var d := Vector3(x, _height(x, z + 1.72), z + 1.72)
			for v in [a, b, c, a, c, d]:
				mesh.add_vertex(v)
	mesh.index()
	mesh.generate_normals()
	var surface := MeshInstance3D.new()
	surface.mesh = mesh.commit()
	surface.material_override = Kit.shader(ROCK)
	root.add_child(surface)
	var rng := Kit.rng("alpine timberline")
	for i in 39:
		var x := rng.randf_range(-33, 35)
		var z := rng.randf_range(-24, -4.5)
		var pine := KitDB.static_node("quaternius_nature/PineTree_1" if i % 2 == 0 else "quaternius_nature/PineTree_3",
			rng.randf_range(0.85, 2.0))
		if pine != null:
			root.add_child(pine)
			pine.position = Vector3(x, _height(x, z) - 0.08, z)
			pine.rotation.y = rng.randf_range(0, TAU)


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	_ground(root)
	_rig = Node3D.new()
	root.add_child(_rig)
	var horse := Kit.model(HORSE)
	var bounds := Kit.bounds(horse)
	var scale := 1.65 / maxf(bounds.size.y, 0.01)
	var saddle := Node3D.new()
	_rig.add_child(saddle)
	saddle.position.x = 1.42
	saddle.rotation.y = PI / 2.0
	saddle.add_child(horse)
	horse.scale = Vector3.ONE * scale
	horse.position = -Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * scale
	for player in horse.find_children("*", "AnimationPlayer", true, false):
		_walk = player as AnimationPlayer
		for anim in _walk.get_animation_list():
			if String(anim).ends_with("Walk"):
				_clip = anim
	var wood := Kit.textured("incoming/polyhaven_monalisa/textures/old_wood_floor_diff_2k.jpg")
	var edge := Kit.mat("#504132", 0.83)
	Kit.slab(_rig, Vector3(1.75, 0.12, 1.03), 0.026, Vector3(-0.93, 0.67, 0), wood)
	for side in [-1.0, 1.0]:
		Kit.box(_rig, Vector3(1.74, 0.25, 0.058), Vector3(-0.93, 0.81, side * 0.50), wood)
		Kit.rod(_rig, Vector3(-0.13, 0.74, side * 0.44), Vector3(1.73, 0.97, side * 0.34), 0.026, edge)
		var wheel := Node3D.new()
		_rig.add_child(wheel)
		wheel.position = Vector3(-1.00, 0.47, side * 0.57)
		Kit.cyl(wheel, 0.46, 0.46, 0.10, Vector3.ZERO, wood, 22, Vector3(PI / 2.0, 0, 0))
		for i in 7:
			var angle := float(i) * TAU / 7.0
			for z in [-0.055, 0.055]:
				Kit.rod(wheel, Vector3(0, 0, z), Vector3(cos(angle) * 0.43, sin(angle) * 0.43, z), 0.021, edge)
		_wheels.append(wheel)
	var bundle := Kit.mat("#c1a57c", 0.93)
	Kit.slab(_rig, Vector3(0.67, 0.08, 0.96), 0.032, Vector3(-0.91, 1.07, 0), bundle, Vector3(0, 0, 0.49))
	for z in [-0.22, 0.22]:
		Kit.rod(_rig, Vector3(-1.37, 0.78, z), Vector3(-0.58, 1.28, z), 0.017, edge)
	return root


func pose(_node: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var age := t - float(g["t"])
	_rig.position = Vector3(-1.6 + SPEED * age, 0, 0.20)
	for wheel in _wheels:
		wheel.rotation.z = -SPEED * age / 0.46
	if _walk != null and not _clip.is_empty():
		var animation := _walk.get_animation(_clip)
		_walk.play(_clip)
		_walk.seek(fposmod(age * 0.81, animation.length), true)
	return {}
