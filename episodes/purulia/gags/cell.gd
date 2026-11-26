## A stone prison cell: a shaft of light from a high barred window, a bench, a chalked question on the wall, and a
## sliding door of iron bars at the front that slams shut and later opens onto daylight.
##
## Local frame: back wall z -2.2, the bars at z +1.0, floor y 0. Cameras at +z looking -z.
##
## params (times): slam (the bars close), open (they slide open, daylight), question [from, to]
## anchors: bars, window, wall
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var C
var _p := {}
var _door: Node3D
var _day: Array = []
var _chalk: Label3D


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "cell"))
	var stone = C.tex(C.BG, "seaworn_sandstone_brick", 0.55, Color(0.55, 0.52, 0.5))
	var floor_m = C.tex(C.BG, "stone_pavers", 0.7, Color(0.45, 0.43, 0.4))
	Kit.box(root, Vector3(9.0, 0.1, 9.0), Vector3(0, -0.05, 0), floor_m)
	Kit.box(root, Vector3(9.0, 5.0, 0.3), Vector3(0, 2.5, -2.35), stone)
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.3, 5.0, 4.0), Vector3(sx * 2.35, 2.5, -0.5), stone)
		Kit.box(root, Vector3(2.6, 5.0, 0.35), Vector3(sx * 3.35, 2.5, 1.0), stone)
	Kit.box(root, Vector3(4.4, 1.6, 0.35), Vector3(0, 3.9, 1.0), stone)
	# The window: a bright slot with bars, high on the back wall.
	Kit.box(root, Vector3(0.9, 0.62, 0.06), Vector3(0.75, 2.75, -2.18), Kit.lit("#9ab8ff", 2.2))
	for k in 5:
		Kit.rod(root, Vector3(0.38 + k * 0.185, 2.42, -2.12), Vector3(0.38 + k * 0.185, 3.08, -2.12), 0.016, Kit.mat("#14141a", 0.4, 0.8), 6)
	Kit.box(root, Vector3(1.7, 0.1, 0.55), Vector3(-0.8, 0.45, -1.85), C.tex(C.BG, "weathered_brown_planks", 1.0, Color(0.5, 0.34, 0.22)))
	for sx: float in [-1.55, -0.05]:
		Kit.box(root, Vector3(0.1, 0.45, 0.5), Vector3(sx, 0.22, -1.85), Kit.mat("#241a14", 0.9))
	for k in 23:
		var x := -1.9 + (k % 12) * 0.075 + (k / 12) * 0.3
		Kit.box(root, Vector3(0.012, 0.22, 0.004), Vector3(x, 1.2 + (k / 12) * -0.3, -2.19), Kit.mat("#c8c4b8", 0.9), Vector3(0, 0, 0.1 if k % 5 else 0.9))
	_chalk = Kit.text(root, "WHO KNEW?", 0.27, "#e8e4d8", Vector3(-0.5, 2.15, -2.18), Vector3(0, 0, 0.03))
	Kit.spot(root, Vector3(1.0, 3.2, -1.95), Vector3(-0.4, 0.5, -0.4), "#a8c4ff", 9.0, 7.0, 24.0, true, 3.5)
	Kit.omni(root, Vector3(-1.6, 2.2, 0.3), "#ff9a50", 0.7, 3.6, false, 0.3)
	# The sliding front: iron bars on two rails.
	var iron = Kit.mat("#2a2c30", 0.35, 0.85)
	_door = C.node(root, Vector3(0, 0, 1.0))
	for k in 12:
		var x := -1.65 + k * 0.3
		Kit.rod(_door, Vector3(x, 0.02, 0), Vector3(x, 3.1, 0), 0.026, iron, 10)
	for y: float in [0.28, 2.2, 3.05]:
		Kit.box(_door, Vector3(3.5, 0.08, 0.07), Vector3(0, y, 0), iron)
	Kit.box(_door, Vector3(0.22, 0.34, 0.1), Vector3(-1.45, 1.15, 0.02), Kit.mat("#4a4238", 0.4, 0.8))
	_day.append(Kit.spot(root, Vector3(2.6, 3.0, 3.4), Vector3(-0.3, 0.4, -1.2), "#ffd8a0", 0.0, 9.0, 40.0, true, 2.5))
	_day.append(Kit.omni(root, Vector3(0.6, 2.2, 1.9), "#ffe4c0", 0.0, 5.0, false, 1.0))
	Kit.omni(root, Vector3(0.0, 2.6, 2.4), "#6a7aa8", 0.8, 4.5, false, 0.2)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var slam := float(_p.get("slam", 1e9))
	var open := float(_p.get("open", 1e9))
	var q: Array = _p.get("question", [1e9, 1e9])
	_chalk.visible = t >= float(q[0]) and t < float(q[1])
	var x := 0.0
	if t < slam - 3.0:
		x = 0.0
	elif t < slam:
		x = 3.4 * (1.0 - Motion.in_cubic(clampf((t - (slam - 0.45)) / 0.45, 0.0, 1.0)))
	else:
		x = 0.09 * Motion.wobble(t - slam, 7.0, 11.0)
	var daylight := 0.0
	if t >= open - 0.05:
		var k := Motion.out_cubic(clampf((t - open) / 0.6, 0.0, 1.0))
		x = 3.4 * k
		daylight = k
	_door.position.x = x
	(_day[0] as SpotLight3D).light_energy = 8.0 * daylight
	(_day[1] as OmniLight3D).light_energy = 1.6 * daylight
	return {"bars": gt * Vector3(x, 1.4, 1.0), "window": gt * Vector3(0.75, 2.75, -2.15), "wall": gt * Vector3(-0.5, 2.15, -2.15)}
