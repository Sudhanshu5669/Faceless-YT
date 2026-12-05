## Hindustan Lever's headquarters towering over Patel's parked bicycle (line 8). A hand-painted price board beside the
## bicycle: Surf's blue bar (₹13) already full height, Nirma's yellow bar (₹3) rising to a quarter of it on "quarter".
## On "giant" the camera cranes up the facade (period lettering "HINDUSTAN LEVER LIMITED") to a huge Surf packet on the
## roof, which pops and looms.
##
## params: quarter, giant (times); patel (actor id)
## anchors: camera, focus
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var Common
var _bar_n: Node3D
var _label_n: Label3D
var _big: Node3D
var _cars: Array[Node3D] = []
var _motes := []


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "giant"))
	# --- ground: road, kerb, pavement
	Kit.box(root, Vector3(40, 0.2, 30), Vector3(0, -0.1, -2), Kit.mat("#6c6a64", 0.95))
	Kit.box(root, Vector3(40, 0.12, 4.0), Vector3(0, 0.0, 3.5), Kit.mat("#b4a68a", 0.9))
	for i in 12:
		Kit.box(root, Vector3(1.2, 0.01, 0.12), Vector3(-9 + i * 1.7, 0.01, -3.2), Kit.mat("#f0e6c0", 0.9))
	# --- the building: a cream podium with columns, a maroon sign band, three glass towers, the huge Surf packet
	var cream := Kit.mat("#efe4c8", 0.85)
	Kit.box(root, Vector3(18, 5.0, 5.0), Vector3(0, 2.5, -9.5), cream)
	for x in range(-7, 8, 2):
		Kit.cyl(root, 0.28, 0.28, 4.4, Vector3(x, 2.4, -6.8), Kit.mat("#f6eed8", 0.8), 16)
	Kit.box(root, Vector3(17.5, 0.35, 5.6), Vector3(0, 4.9, -9.2), Kit.mat("#d8c9a4", 0.8))
	Kit.box(root, Vector3(9.4, 0.95, 0.12), Vector3(0, 3.7, -6.7), Kit.mat("#6d1f2a", 0.7))
	Kit.text(root, "HINDUSTAN LEVER LIMITED", 0.5, "#f1d27a", Vector3(0, 3.7, -6.62), Vector3.ZERO, true, 0.4)
	Kit.box(root, Vector3(2.6, 3.0, 0.1), Vector3(0, 1.5, -6.9), Kit.mat("#2a1d18", 0.6))
	for k in 3:
		var tw := KitDB.static_node("kenney_commercial/building-skyscraper-%s" % ["d", "b", "e"][k], 3.5)
		tw.position = Vector3(-4.6 + k * 4.6, 5.0, -10.0)
		root.add_child(tw)
	_big = Common.packet("surf")
	_big.scale = Vector3.ONE * 14.0
	_big.position = Vector3(0.0, 5.1 + 1.9, -7.6)
	root.add_child(_big)
	Kit.box(root, Vector3(2.8, 0.5, 1.4), Vector3(0, 5.25, -7.7), Kit.mat("#b8a984", 0.8))
	# --- life: taxis cruising the road, a lamp post, a neem-green tree
	for k in 2:
		var car := KitDB.static_node("kenney_cars/taxi" if k == 0 else "kenney_cars/van", 1.5)
		car.position = Vector3(-9.0, 0.0, -2.0 - k * 1.4)
		root.add_child(car)
		_cars.append(car)
	var tree := KitDB.static_node("quaternius_nature/PalmTree_2", 1.4)
	tree.position = Vector3(-5.5, 0.0, 2.0)
	root.add_child(tree)
	var bare: bool = bool(g.get("params", {}).get("bare", false))
	if bare:
		_motes = Common.motes(root, 40, Vector3(-3, 0.5, -1), Vector3(3, 4.0, 4), 0.02, Color(1, 0.95, 0.8), 0.2, "giant_motes")
		return root
	# --- the bicycle, parked, and the price board
	var bike := Kit.model("incoming/nirma_surf/blender/bicycle.glb")
	bike.position = Vector3(0.9, 0.0, 2.5)
	bike.rotation = Vector3(0, -0.45, 0)
	root.add_child(bike)
	var board := Node3D.new()
	board.position = Vector3(-1.1, 0.0, 2.8)
	board.rotation.y = 0.25
	root.add_child(board)
	Kit.box(board, Vector3(0.9, 0.7, 0.04), Vector3(0, 0.85, 0), Kit.mat("#2a4a3a", 0.9))
	Kit.box(board, Vector3(0.96, 0.76, 0.03), Vector3(0, 0.85, -0.02), Kit.mat("#6a4529", 0.8))
	Kit.rod(board, Vector3(-0.35, 0.0, 0.0), Vector3(-0.3, 0.55, -0.1), 0.02, Kit.mat("#5a3a22", 0.8), 8)
	Kit.rod(board, Vector3(0.35, 0.0, 0.0), Vector3(0.3, 0.55, -0.1), 0.02, Kit.mat("#5a3a22", 0.8), 8)
	Kit.box(board, Vector3(0.22, 0.5, 0.03), Vector3(-0.22, 0.75, 0.03), Kit.mat("#2f6ed6", 0.6))
	Kit.text(board, "SURF", 0.07, "#e9e6da", Vector3(-0.22, 1.12, 0.04))
	Kit.text(board, "₹13", 0.09, "#ff9d8a", Vector3(-0.22, 0.45, 0.04))
	_bar_n = Node3D.new()
	_bar_n.position = Vector3(0.22, 0.5, 0.03)
	board.add_child(_bar_n)
	Kit.box(_bar_n, Vector3(0.22, 0.5, 0.03), Vector3(0, 0.25, 0), Kit.mat("#f2c30f", 0.6))
	_label_n = Kit.text(board, "NIRMA ₹3", 0.075, "#f4d83c", Vector3(0.22, 0.45, 0.04))
	_motes = Common.motes(root, 90, Vector3(-3, 0.5, -1), Vector3(3, 4.0, 4), 0.02, Color(1, 0.95, 0.8), 0.25, "giant_motes")
	Kit.omni(root, Vector3(0, 3.0, 4.5), "#fff0d8", 1.2, 14.0, false, 0.2)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var quarter := float(p["quarter"])
	var giant := float(p["giant"])
	# the yellow bar rises to a quarter of the blue one
	var rise := Motion.out_back(Motion.seg(t, quarter - 0.1, quarter + 0.35), 1.6)
	if _bar_n != null:
		_bar_n.scale = Vector3(1.0, maxf(0.25 * rise, 0.001), 1.0)
	# the roof packet pops and sways on "giant"
	var pop := Motion.out_back(Motion.seg(t, giant, giant + 0.4), 2.0)
	var big := 14.0 * (1.0 + 0.08 * Motion.wobble(t - giant, 3.0, 5.0)) * lerpf(0.6, 1.0, pop)
	_big.scale = Vector3.ONE * big
	_big.position.y = 7.0 + 0.2 * Motion.impact(t - giant, 1.0, 4.0, 5.0)
	for i in _cars.size():
		_cars[i].position.x = -9.0 + fposmod((t - start) * (2.4 + i) + i * 6.0, 18.0)
		_cars[i].rotation.y = PI * 0.5
	Common.drift(_motes, node, t, 0.02)
	# the camera: low by the bicycle, then a crane up the facade to the roof packet on "giant"
	var k0 := Motion.smooth(Motion.seg(t, start, quarter + 0.2))
	var cam := Vector3(0.9, 0.6, 7.6).lerp(Vector3(0.5, 0.9, 6.4), k0)
	var focus := Vector3(-0.1, 1.0, 2.6).lerp(Vector3(-0.1, 1.3, 2.6), k0)
	var k1 := Motion.smooth(Motion.seg(t, giant - 0.5, giant + 1.9))
	cam = cam.lerp(Vector3(0.6, 2.8, 12.0), k1)
	focus = focus.lerp(Vector3(0.0, 6.2, -7.0), k1)
	return {"camera": origin + cam, "focus": origin + focus}
