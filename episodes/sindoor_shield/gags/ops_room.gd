## Dramatized operations room. The wall display summarizes the narration.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Reveals = preload("res://scripts/timeline/reveals.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const SCREEN := """
shader_type spatial;
render_mode unshaded;
uniform vec3 tint : source_color = vec3(0.12, 0.88, 0.88);
uniform float time;
uniform float variant;
void fragment() {
	vec2 p = UV - 0.5;
	float grid = max(1.0 - smoothstep(0.013, 0.036, abs(fract(UV.x * 14.0) - 0.5)),
		1.0 - smoothstep(0.013, 0.036, abs(fract(UV.y * 9.0) - 0.5)));
	float yy = 0.54 + sin(UV.x * 9.0 + variant) * 0.129 + sin(UV.x * 27.0 + time * 0.8) * 0.024;
	float signal = 1.0 - smoothstep(0.009, 0.017, abs(yy - UV.y));
	float sweep = max(0.0, 1.0 - abs(UV.x - fract(time * 0.23 + variant)) * 5.0);
	float edge = smoothstep(0.34, 0.71, length(p));
	ALBEDO = vec3(0.034, 0.073, 0.115) + tint * (grid * 0.14 + signal * (0.49 + 0.38 * sweep) + 0.08 * (1.0 - edge));
}
"""

var _screens: Array[ShaderMaterial] = []
var _blip: Node3D
var _ring: Node3D
var _date: Label3D
var _tally: Label3D
var _units: Label3D


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var metal := Kit.mat("#536473", 0.52, 0.36)
	var panels := Kit.mat("#284658", 0.79)
	var charcoal := Kit.mat("#222e39", 0.62)
	Kit.box(root, Vector3(13.1, 0.24, 13), Vector3(0, -0.12, 0.4), Kit.mat("#52626e", 0.39))
	Kit.box(root, Vector3(13.2, 0.2, 13), Vector3(0, 4.9, 0.4), charcoal)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.22, 4.8, 13), Vector3(side * 6.5, 2.4, 0.4), panels)
		for i in 6:
			Kit.box(root, Vector3(0.13, 4.72, 0.04), Vector3(side * 6.33, 2.38, i * 2.1 - 5.48), metal)
		for z in [-3.6, -0.5, 2.6, 5.7]:
			Kit.box(root, Vector3(0.12, 0.045, 1.52), Vector3(side * 3.7, 4.72, z), Kit.lit("#a8ecff", 3.2))
			Kit.spot(root, Vector3(side * 3.7, 4.68, z), Vector3(side * 1.7, 0.8, z + 0.2), "#a9e4ff", 3.8, 9.5, 46, false, 0.34)
	Kit.box(root, Vector3(13, 4.8, 0.22), Vector3(0, 2.4, -5.9), panels)
	for i in 9:
		Kit.box(root, Vector3(12.5, 0.042, 0.042), Vector3(0, 0.39 + i * 0.48, -5.76), metal)
	Kit.slab(root, Vector3(5.31, 3.57, 0.19), 0.085, Vector3(0, 2.68, -5.61), charcoal)
	Kit.quad(root, Vector2(5.11, 3.34), Vector3(0, 2.67, -5.50), Kit.flat("#133546"))
	var grid := Kit.flat("#2b5464")
	for i in 15:
		Kit.box(root, Vector3(0.008, 3.29, 0.009), Vector3(-2.425 + i * 0.345, 2.67, -5.484), grid)
	for i in 9:
		Kit.box(root, Vector3(5.08, 0.009, 0.009), Vector3(0, 1.15 + i * 0.38, -5.484), grid)
	var map := Reveals.shape_node("india", 2.55, Color("#359f9f"))
	map.rotation.x = PI * 0.5
	map.position = Vector3(-0.4, 2.63, -5.47)
	root.add_child(map)
	Kit.text(root, "AIR DEFENCE", 0.28, "#dbfffc", Vector3(-1.45, 4.05, -5.35), Vector3.ZERO, true, 1.1)
	_date = Kit.text(root, "07 MAY", 0.32, "#ffca80", Vector3(1.66, 4.04, -5.35), Vector3.ZERO, true, 1.1)
	_tally = Kit.text(root, "", 0.43, "#d6fffc", Vector3(1.62, 2.08, -5.35), Vector3.ZERO, true, 1.1)
	_units = Kit.text(root, "TRACKS", 0.18, "#78d6e0", Vector3(1.63, 2.44, -5.35), Vector3.ZERO, false, 1.1)
	_blip = Kit.ball(root, 0.072, Vector3(-0.52, 3.38, -5.28), Kit.lit("#ff855d", 3.3))
	_ring = Node3D.new()
	_ring.position = _blip.position
	root.add_child(_ring)
	for i in 32:
		var a := TAU * i / 32.0
		var b := TAU * (i + 1) / 32.0
		Kit.rod(_ring, Vector3(cos(a), sin(a), 0) * 0.17, Vector3(cos(b), sin(b), 0) * 0.17,
			0.013, Kit.lit("#9effb9", 3.2), 6)
	for side in [-1.0, 1.0]:
		_monitor(root, Vector3(side * 4.19, 3.01, -5.51), Vector2(2.45, 1.44), side, charcoal)
		for row in 3:
			var z := -0.95 + row * 2.2
			var x: float = side * (2.6 + row * 0.25)
			Kit.slab(root, Vector3(2.18, 0.12, 0.99), 0.05, Vector3(x, 0.83, z), metal)
			Kit.box(root, Vector3(1.85, 0.77, 0.12), Vector3(x, 0.39, z - 0.38), charcoal)
			for offset in [-0.51, 0.51]:
				_monitor(root, Vector3(x + offset, 1.32, z - 0.28), Vector2(0.91, 0.52), offset + row, charcoal)
				Kit.slab(root, Vector3(0.39, 0.025, 0.15), 0.01, Vector3(x + offset, 0.91, z + 0.15), charcoal)
				for key_row in 4:
					Kit.box(root, Vector3(0.34, 0.008, 0.004), Vector3(x + offset, 0.926, z + 0.10 + key_row * 0.028), metal)
			Kit.omni(root, Vector3(x, 1.37, z + 0.03), "#6ad4fa", 0.54, 3.5, false, 0.0)
	return root


func _monitor(root: Node3D, position: Vector3, size: Vector2, index: float, shell: Material) -> void:
	Kit.slab(root, Vector3(size.x + 0.06, size.y + 0.066, 0.11), 0.035, position, shell)
	var screen := Kit.shader(SCREEN)
	screen.set_shader_parameter("variant", index)
	Kit.quad(root, size, position + Vector3.BACK * 0.061, screen)
	_screens.append(screen)


func pose(_node: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	for screen in _screens:
		screen.set_shader_parameter("time", t)
	var incoming := float(p["incoming"])
	var catch_time := float(p["catch"])
	_blip.visible = t >= incoming
	_blip.scale = Vector3.ONE * (0.92 + 0.14 * sin((t - incoming) * 15.0))
	_ring.visible = t >= catch_time
	_ring.scale = Vector3.ONE * lerpf(2.65, 1.0, Motion.out_quint(Motion.seg(t, catch_time, catch_time + 0.23)))
	var date := "07 MAY"
	var tally := "01" if t >= catch_time else "—"
	var units := "TRACKS"
	if t >= float(p["night_two"]):
		date = "08–09 MAY"
		if t >= float(p["regions"]):
			tally = "36"
			units = "SITES"
		elif t >= float(p["drones"]):
			tally = "300–400"
			units = "DRONES"
		else:
			tally = "—"
	elif t >= float(p["stations"]):
		tally = "15"
		units = "BASES"
	_date.text = date
	_tally.text = tally
	_tally.pixel_size = (0.30 if tally.length() > 3 else 0.43) / _tally.font_size
	_units.text = units
	return {}
