## LPU hostel courtyard. Brick towers and curved balcony bays from the campus brochure.
## The distant lights are staged for the eyewitness viewpoint.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const BRICK := """
shader_type spatial;
varying vec3 world;
//NOISE
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = vec2(world.x + world.z, world.y) * vec2(4.7, 12.8);
	uv.x += mod(floor(uv.y), 2.0) * 0.5;
	vec2 cell = fract(uv);
	vec2 width = fwidth(uv);
	vec2 gap = smoothstep(vec2(0.028), vec2(0.028) + width, min(cell, 1.0 - cell));
	float shade = h3(vec3(floor(uv), 0.0)) * 0.36 + n3(world * 11.0) * 0.12 + 0.68;
	ALBEDO = mix(vec3(0.32, 0.205, 0.178), vec3(0.31, 0.083, 0.055) * shade, gap.x * gap.y);
	ROUGHNESS = 0.94;
}
"""

var _streaks: Array[Node3D] = []
var _return_streaks: Array[Node3D] = []
var _balcony_light: OmniLight3D


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var brick := Kit.shader(BRICK)
	var stone := Kit.mat("#848b95", 0.83)
	var rail := Kit.mat("#35434f", 0.48, 0.43)
	var asphalt := Kit.mat("#414550")
	var lawn := Kit.mat("#526548")
	Kit.box(root, Vector3(105, 0.3, 90), Vector3(0, -0.22, -3), asphalt)
	Kit.box(root, Vector3(42, 0.12, 3), Vector3(0, -0.02, 4.9), stone)
	Kit.box(root, Vector3(20, 0.12, 4), Vector3(-15, 0, 8.7), lawn)
	for i in 3:
		var x := -24.0 + i * 23.5
		var z := -8.3 + (1.8 if i == 1 else -1.0)
		_block(root, x, z, i, brick, stone, rail, g["id"])
	for i in 7:
		var x := (i - 3) * 7.0
		Kit.box(root, Vector3(3.1, 0.23, 2.1), Vector3(x, 0.12, 5.0), stone)
		for j in 5:
			Kit.ball(root, 0.46, Vector3(x - 1.2 + j * 0.6, 0.48, 5.0), lawn, 10, Vector3(1.2, 0.8, 1.1))
		if i % 2 == 0:
			Kit.rod(root, Vector3(x + 1.8, 0, 7.3), Vector3(x + 1.8, 4.1, 7.3), 0.055, rail)
			Kit.rod(root, Vector3(x + 1.8, 4.1, 7.3), Vector3(x + 1.8, 4.1, 6.6), 0.04, rail)
			Kit.box(root, Vector3(0.22, 0.07, 0.4), Vector3(x + 1.8, 4.06, 6.6), Kit.lit("#ffcea1", 1.7))
			Kit.spot(root, Vector3(x + 1.8, 3.98, 6.6), Vector3(x + 1.8, 0, 5.7), "#ffd1a8", 3.3, 9, 45, false)
	_balcony_light = Kit.omni(root, Vector3(0.1, 7.7, 0.2), "#ffb07e", 0.0, 13.0)
	for i in 3:
		_streaks.append(_streak(root, Color("#ff822e")))
		_return_streaks.append(_streak(root, Color("#b8d9ff")))
	return root


func _streak(root: Node3D, tint: Color) -> Node3D:
	var streak := Node3D.new()
	root.add_child(streak)
	Kit.ball(streak, 0.13, Vector3.ZERO, Kit.lit(tint.lightened(0.72), 9.0), 12)
	for j in 7:
		var k := float(j + 1) / 7.0
		Kit.ball(streak, 0.1, Vector3(0, 0, j * 0.47 + 0.2),
			Kit.flat(Color(tint, 0.56 * (1.0 - k) + 0.025), true),
			12, Vector3(1.0 - 0.65 * k, 1.0 - 0.65 * k, 4.4))
	return streak


func _block(root: Node3D, x: float, z: float, index: int, brick: Material, stone: Material, rail: Material, seed: String) -> void:
	var rng := Kit.rng(seed, index)
	var levels := 4 if index == 1 else 5
	var width := 20.0
	var back := z - 2.0
	var wall_front := z + 2.0
	var balcony_front := wall_front + 2.05
	Kit.box(root, Vector3(width, levels * 3.1, 4.0), Vector3(x, levels * 1.55, z), brick)
	Kit.box(root, Vector3(width + 0.35, 0.28, 4.35), Vector3(x, levels * 3.1, z), stone)
	Kit.box(root, Vector3(width, 0.18, 0.15), Vector3(x, 0.2, wall_front + 0.05), stone)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.28, levels * 3.1, 2.05), Vector3(x + side * 3.3, levels * 1.55, wall_front + 1.05), stone)
	for floor_id in levels:
		var floor_y := floor_id * 3.1
		for col in [-5, -4, -3, 3, 4, 5]:
			var window := Vector3(x + col * 1.72, floor_y + 1.65, wall_front + 0.055)
			Kit.box(root, Vector3(1.12, 1.55, 0.12), window, stone)
			var lit := rng.randf() > 0.34
			var pane := Kit.lit("#d7aa78", rng.randf_range(0.38, 1.5)) if lit else Kit.mat("#182d45", 0.32)
			Kit.box(root, Vector3(0.94, 1.33, 0.05), window + Vector3.BACK * 0.078, pane)
			Kit.box(root, Vector3(0.05, 1.39, 0.05), window + Vector3.BACK * 0.11, rail)
			Kit.box(root, Vector3(1.03, 0.05, 0.06), window + Vector3(0, -0.22, 0.11), rail)
			Kit.box(root, Vector3(1.25, 0.085, 0.25), window + Vector3(0, -0.79, 0.11), stone)
		Kit.slab(root, Vector3(6.9, 0.24, 2.35), 0.11, Vector3(x, floor_y - 0.12, balcony_front - 1.08), stone)
		Kit.box(root, Vector3(6.5, 0.06, 0.07), Vector3(x, floor_y + 0.99, balcony_front), rail)
		Kit.box(root, Vector3(6.5, 0.075, 0.075), Vector3(x, floor_y + 0.11, balcony_front), rail)
		for bar in 29:
			Kit.box(root, Vector3(0.028, 0.9, 0.028), Vector3(x - 3.15 + bar * 0.225, floor_y + 0.54, balcony_front), rail)
		for door in [-1.9, 0.0, 1.9]:
			var entry := Vector3(x + door, floor_y + 1.03, wall_front + 0.07)
			Kit.box(root, Vector3(1.15, 2.06, 0.13), entry, Kit.mat("#554540"))
			Kit.box(root, Vector3(0.27, 1.13, 0.014), entry + Vector3(0.2, 0.31, 0.08), Kit.lit("#ffd9aa", 0.72))
		Kit.omni(root, Vector3(x, floor_y + 2.65, wall_front + 0.34), "#ffc385", 0.93, 5.6, false, 0.0)
	var label: String = ["B", "A", "C"][index]
	Kit.box(root, Vector3(0.64, 0.69, 0.05), Vector3(x + 3.6, levels * 3.1 - 0.72, balcony_front - 1.5), Kit.mat("#d44332"))
	Kit.text(root, label, 0.36, "#fff2d0", Vector3(x + 3.6, levels * 3.1 - 0.73, balcony_front - 1.47), Vector3.ZERO, true, 0.9)
	Kit.box(root, Vector3(width - 1.6, 0.95, 0.21), Vector3(x, levels * 3.1 + 0.48, back), stone)


func pose(_node: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var params: Dictionary = g["params"]
	var arrival := float(params["arrival"])
	var hits: Array = params["hits"]
	var light := 0.0
	for i in _streaks.size():
		var hit := float(hits[i])
		var tail := Vector3(-12.0 + i * 9.0, 18.0 + i * 4.3, -34.0)
		var end := Vector3(-3.2 + i * 2.6, 15.2 + (i % 2) * 0.65, -11.0)
		_pose_streak(_streaks[i], tail, end, Motion.seg(t, arrival + i * 0.38, hit))
		var near := Vector3(16.4 + i * 1.1, 8.5, -3.3)
		_pose_streak(_return_streaks[i], near, end, Motion.seg(t, hit - 0.38 - i * 0.06, hit))
		var age := t - hit
		if age >= 0.0:
			light += 11.0 * exp(-age * 8.0)
	_balcony_light.light_energy = light
	return {}


func _pose_streak(streak: Node3D, start: Vector3, end: Vector3, progress: float) -> void:
	streak.visible = progress > 0.0 and progress < 1.0
	if streak.visible:
		streak.transform = Transform3D(Basis.looking_at((end - start).normalized()),
			start.lerp(end, progress * progress))
