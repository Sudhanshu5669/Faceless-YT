## The godown (lines 11a-b): shops start paying late; Patel pulls ninety percent of his stock, while the TV in the corner
## keeps running the advert. Sixty cartons stack against the back wall (each with the Nirma wordmark on its face); on "pull"
## fifty-four of them hop off in order, arc across the shed and out of the shutter into a lorry. The STOCK board
## (library:display, listed separately) counts 100 -> 10. Two shopkeepers hold out empty palms on "paying".
##
## params: late ("paying"), pull, percent (times), patel, keepers (actor ids)
## anchors: camera, focus
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const COLS := 6
const ROWS := 5
const DEPTH := 2

var Common
var _cartons: Array[Node3D] = []
var _homes: Array[Vector3] = []
var _ranks: Array[int] = []
var _tv_glow: OmniLight3D
var _tv_screen: MeshInstance3D
var _lorry: Node3D


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "stock"))
	# --- the shed: concrete floor, tin walls, rafters, the big shutter on the right
	Kit.box(root, Vector3(9, 0.12, 8), Vector3(0, -0.06, 0.4), Kit.mat("#8c8a84", 0.95))
	Kit.box(root, Vector3(9, 4.0, 0.14), Vector3(0, 2.0, -2.4), Kit.mat("#9aa6a8", 0.7, 0.4))
	for i in 18:
		Kit.box(root, Vector3(0.04, 4.0, 0.16), Vector3(-4.3 + i * 0.5, 2.0, -2.38), Kit.mat("#7e8a8c", 0.7, 0.4))
	Kit.box(root, Vector3(0.14, 4.0, 8), Vector3(-4.5, 2.0, 0.4), Kit.mat("#a4b0b2", 0.7, 0.4))
	Kit.box(root, Vector3(0.14, 1.2, 8), Vector3(4.5, 3.4, 0.4), Kit.mat("#a4b0b2", 0.7, 0.4))
	Kit.box(root, Vector3(0.14, 2.8, 2.6), Vector3(4.5, 1.4, -1.1), Kit.mat("#a4b0b2", 0.7, 0.4))
	Kit.box(root, Vector3(0.14, 2.8, 2.8), Vector3(4.5, 1.4, 2.5), Kit.mat("#a4b0b2", 0.7, 0.4))
	Kit.box(root, Vector3(9, 0.12, 8), Vector3(0, 4.0, 0.4), Kit.mat("#7a8486", 0.8))
	for x in [-3.0, -1.0, 1.0, 3.0]:
		Kit.box(root, Vector3(0.14, 0.3, 8), Vector3(x, 3.85, 0.4), Kit.mat("#5a4a3a", 0.8))
	Kit.omni(root, Vector3(0.0, 3.4, 0.6), "#fff1d4", 1.6, 8.0, false, 0.3)
	Kit.omni(root, Vector3(3.4, 1.8, 0.6), "#fff7e8", 1.6, 5.0, false, 0.3)         # daylight from the shutter
	# the lorry outside, backed up to the shutter
	_lorry = KitDB.static_node("kenney_cars/truck", 1.6)
	_lorry.position = Vector3(6.0, 0.0, 0.6)
	_lorry.rotation.y = -PI * 0.5
	root.add_child(_lorry)
	Kit.box(root, Vector3(6, 0.14, 8), Vector3(7.5, -0.07, 0.4), Kit.mat("#a89878", 0.95))
	# --- the cartons: rows against the back wall, the Nirma wordmark on every face
	var tape := Kit.mat("#d9b36a", 0.7)
	var cardboard := Kit.mat("#c79a5e", 0.85)
	var logo = Common.logo_material()
	for d in DEPTH:
		for r in ROWS:
			for c in COLS:
				var n := Node3D.new()
				var home := Vector3(-3.6 + c * 0.58, 0.18 + r * 0.37, -2.0 + d * 0.42)
				n.position = home
				root.add_child(n)
				Kit.box(n, Vector3(0.54, 0.35, 0.4), Vector3.ZERO, cardboard)
				Kit.box(n, Vector3(0.06, 0.352, 0.402), Vector3(0, 0, 0), tape)
				var q := Kit.quad(n, Vector2(0.32, 0.145), Vector3(0, 0.02, 0.202), logo)
				q.name = "logo"
				_cartons.append(n)
				_homes.append(home)
				_ranks.append((ROWS - 1 - r) * COLS * DEPTH + c * DEPTH + d)      # the top rows go first
	# the TV in the corner running the advert (an emissive screen that flickers)
	Kit.box(root, Vector3(0.8, 0.6, 0.55), Vector3(-3.8, 1.1, 0.4), Kit.mat("#6a4529", 0.7))
	_tv_screen = Kit.box(root, Vector3(0.58, 0.44, 0.02), Vector3(-3.78, 1.12, 0.69), Kit.lit("#cfe8ff", 1.0))
	Kit.box(root, Vector3(0.9, 0.8, 0.6), Vector3(-3.8, 0.4, 0.4), Kit.mat("#7a5238", 0.8))
	_tv_glow = Kit.omni(root, Vector3(-3.6, 1.2, 1.2), "#bfe0ff", 0.9, 2.8, false, 0.3)
	# a weighing platform and a trolley for atmosphere
	Kit.box(root, Vector3(1.0, 0.1, 0.8), Vector3(2.2, 0.05, -0.6), Kit.mat("#4a4a48", 0.5, 0.7))
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var late := float(p["late"])
	var pull := float(p["pull"])
	var out_x := 4.4
	# --- cartons leave in order on "pull": fifty-four of sixty hop, arc through the shutter and land in the lorry
	var leaving := 54
	for i in _cartons.size():
		var home := _homes[i]
		var rank := _ranks[i]
		var node_i := _cartons[i]
		if rank >= leaving:
			node_i.position = home
			continue
		var tl := pull + 0.04 * rank
		var k := Motion.seg(t, tl, tl + 0.75)
		if k <= 0.0:
			node_i.position = home
			node_i.rotation = Vector3.ZERO
			node_i.visible = true
		elif k >= 1.0:
			node_i.visible = false
		else:
			var dest := Vector3(out_x + 1.2, 0.9, 0.5 + 0.1 * sin(i * 3.1))
			node_i.position = Motion.arc(home, dest, 1.1, Motion.smooth(k))
			node_i.rotation = Vector3(k * 2.2, k * 3.0, k * 1.2)
			node_i.visible = true
	# --- the TV flickers
	var fl := 0.8 + 0.2 * sin(t * 27.0) * sin(t * 5.1)
	_tv_glow.light_energy = 0.9 * fl
	(_tv_screen.material_override as StandardMaterial3D).emission_energy_multiplier = 1.2 * fl
	# --- Patel hauls: his hands swing to the stack and back as the cartons go; the shopkeepers show empty palms
	var patel = ctx["actor"].call(String(p["patel"]))
	if patel != null:
		var haul := Motion.seg(t, pull - 0.1, float(p["percent"]) + 0.2)
		var swing := sin((t - pull) * 11.0) * 0.5 + 0.5
		var hand_l := Vector3(-0.35, 0.8 + 0.4 * swing, -0.3) + Vector3(0.4, 0, 0)
		var hand_r := Vector3(0.35, 0.8 + 0.4 * (1.0 - swing), -0.3) + Vector3(0.4, 0, 0)
		patel.aim_hand("l", patel.global_position + hand_l, haul)
		patel.aim_hand("r", patel.global_position + hand_r, haul)
	var keepers: Array = p["keepers"]
	for i in keepers.size():
		var a = ctx["actor"].call(String(keepers[i]))
		if a != null:
			var open := Motion.smooth(Motion.seg(t, late - 0.1, late + 0.3))
			var base: Vector3 = a.global_position
			a.aim_hand("l", base + Vector3(-0.28, 0.82, 0.38), open)
			a.aim_hand("r", base + Vector3(0.28, 0.82, 0.38), open)
	# --- the camera: a high wide of the stacked shed, then down and in on Patel as he hauls
	var k0 := Motion.smooth(Motion.seg(t, start, late + 0.8))
	var cam := Vector3(1.4, 2.7, 6.0).lerp(Vector3(0.7, 1.45, 3.7), k0)
	var focus := Vector3(-0.3, 1.1, -1.4).lerp(Vector3(0.1, 1.15, -0.4), k0)
	var k1 := Motion.smooth(Motion.seg(t, pull, pull + 1.4))
	cam = cam.lerp(Vector3(1.8, 1.5, 3.4), k1)
	focus = focus.lerp(Vector3(1.4, 1.1, -0.2), k1)
	return {"camera": origin + cam, "focus": origin + focus}
