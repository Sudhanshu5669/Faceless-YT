## Patel moves on (line 15): the map room, then the cement plant.
## Part A (x near 0): a wall map of the world (Solar System Scope's Earth map, CC BY 4.0, flattened on the wall); a pin
## drops on California on "America" and one on Gujarat on "India" (the second pin arrives with part B's first word).
## A calendar (library:display, separate) flips 2007 -> 2016.
## Part B (x = +60): a cement plant gate; the sign LAFARGE swaps to NIRMA on "Lafarge's", silos and a kiln behind, a
## lorry rolling in, a cash trolley rolling to the gate on "dollars"; the led board (separate) counts $1.4 BILLION.
## The camera cuts from the map room to the gate on `cut`.
##
## params: america, india, swap, trolley, cut (times), patel_map, patel_gate (actor ids)
## anchors: camera, focus
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const PLANT_X := 60.0
const MAP_W := 3.2
const MAP_H := 1.6
const MAP_C := Vector3(0.0, 1.95, -1.72)

var Common
var _pins: Array[Node3D] = []
var _sign_a: Node3D
var _sign_b: Node3D
var _sign_pivot: Node3D
var _lorry: Node3D
var _trolley: Node3D
var _smoke: Array[Node3D] = []
var _motes := []


func _uv(lat: float, lon: float) -> Vector3:
	return MAP_C + Vector3((lon + 180.0) / 360.0 * MAP_W - MAP_W * 0.5, (0.5 - (90.0 - lat) / 180.0 + 0.0) * MAP_H, 0.04)


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "empire"))
	# --- part A: the map room
	Kit.box(root, Vector3(7, 0.12, 6), Vector3(0, -0.06, 0.4), Kit.mat("#8a6a48", 0.6))
	Kit.box(root, Vector3(7, 3.4, 0.14), Vector3(0, 1.7, -1.9), Kit.mat("#c4b088", 0.85))
	Kit.box(root, Vector3(0.14, 3.4, 6), Vector3(-3.5, 1.7, 0.4), Kit.mat("#c4b088", 0.85))
	Kit.box(root, Vector3(0.14, 3.4, 6), Vector3(3.5, 1.7, 0.4), Kit.mat("#c4b088", 0.85))
	Kit.box(root, Vector3(7, 0.14, 6), Vector3(0, 3.4, 0.4), Kit.mat("#ece8dc", 0.9))
	Kit.box(root, Vector3(MAP_W + 0.16, MAP_H + 0.16, 0.06), MAP_C + Vector3(0, 0, -0.02), Kit.mat("#5a3a22", 0.7))
	var map := Kit.quad(root, Vector2(MAP_W, MAP_H), MAP_C + Vector3(0, 0, 0.02), _map_material())
	map.name = "map"
	for k in 2:
		var pin := Node3D.new()
		root.add_child(pin)
		Kit.rod(pin, Vector3.ZERO, Vector3(0, 0.14, 0.0), 0.006, Kit.mat("#dcdcd4", 0.3, 0.9), 6)
		Kit.ball(pin, 0.04, Vector3(0, 0.16, 0.0), Kit.mat("#d11f2e", 0.35), 14)
		pin.visible = false
		_pins.append(pin)
	Kit.box(root, Vector3(1.4, 0.06, 0.7), Vector3(-1.9, 0.78, -0.9), Kit.mat("#7a4a2a", 0.6))
	Kit.omni(root, Vector3(0, 3.0, 0.5), "#fff0d8", 0.9, 7.0, false, 0.3)
	Kit.omni(root, Vector3(0, 1.8, 2.8), "#ffe9c8", 0.6, 7.0, false, 0.2)
	# --- part B: the cement plant, 60 m along
	var px := PLANT_X
	Kit.box(root, Vector3(40, 0.2, 40), Vector3(px, -0.1, -4), Kit.mat("#9a9684", 0.95))
	Kit.box(root, Vector3(10, 0.05, 6), Vector3(px, 0.03, 5.0), Kit.mat("#6c6a64", 0.95))
	for k in 5:
		Kit.cyl(root, 1.25, 1.25, 8.0 + (k % 2) * 1.5, Vector3(px - 6 + k * 2.9, 4.0 + (k % 2) * 0.75, -9.0), Kit.mat("#ecebe4", 0.8), 24)
		Kit.cyl(root, 1.25, 0.0, 0.8, Vector3(px - 6 + k * 2.9, 8.4 + (k % 2) * 1.5, -9.0), Kit.mat("#c8c6bc", 0.8), 24)
	Kit.cyl(root, 0.9, 0.9, 11.0, Vector3(px + 1.0, 2.2, -4.5), Kit.mat("#b8584a", 0.7), 20, Vector3(0, 0, 1.55))
	Kit.box(root, Vector3(0.8, 7, 0.8), Vector3(px + 9.0, 3.5, -7.0), Kit.mat("#a89878", 0.9))
	for k in 6:
		var smoke := Kit.ball(root, 0.5, Vector3(px + 9.0, 7.5, -7.0), Kit.mat(Color(0.92, 0.92, 0.9, 0.7), 0.95), 12)
		_smoke.append(smoke)
	# the gate: two pillars and a signboard that swaps its face
	for s in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.6, 3.6, 0.6), Vector3(px + s * 3.4, 1.8, 2.0), Kit.mat("#c9c3b0", 0.85))
	Kit.box(root, Vector3(7.4, 0.5, 0.7), Vector3(px, 3.7, 2.0), Kit.mat("#c9c3b0", 0.85))
	_sign_pivot = Node3D.new()
	_sign_pivot.position = Vector3(px, 3.0, 2.0)
	root.add_child(_sign_pivot)
	_sign_a = Node3D.new()
	_sign_a.position.z = 0.07
	_sign_pivot.add_child(_sign_a)
	Kit.box(_sign_a, Vector3(4.6, 0.9, 0.12), Vector3.ZERO, Kit.mat("#1f4a7a", 0.6))
	Kit.text(_sign_a, "LAFARGE", 0.62, "#f4f4f0", Vector3(0, 0, 0.07), Vector3.ZERO, true, 0.4)
	_sign_b = Node3D.new()
	_sign_b.rotation.y = PI
	_sign_b.position.z = -0.07
	_sign_pivot.add_child(_sign_b)
	Kit.box(_sign_b, Vector3(4.6, 0.9, 0.12), Vector3.ZERO, Kit.mat("#f2c30f", 0.6))
	Kit.text(_sign_b, "NIRMA", 0.66, "#c8201e", Vector3(0, 0, 0.07), Vector3.ZERO, true, 0.4)
	Kit.box(root, Vector3(0.3, 3.0, 0.3), Vector3(px, 1.5, 2.0), Kit.mat("#8a8a84", 0.6))
	# a lorry rolling in, a cash trolley, a hard-hat's worth of life
	_lorry = KitDB.static_node("kenney_cars/truck", 1.8)
	_lorry.position = Vector3(px - 12.0, 0.0, -0.5)
	_lorry.rotation.y = PI * 0.5
	root.add_child(_lorry)
	_trolley = Node3D.new()
	root.add_child(_trolley)
	Kit.box(_trolley, Vector3(1.3, 0.1, 0.8), Vector3(0, 0.45, 0), Kit.mat("#6a4529", 0.7))
	for s in [-0.5, 0.5]:
		Kit.cyl(_trolley, 0.2, 0.2, 0.06, Vector3(s, 0.2, 0.42), Kit.mat("#2a2a2a", 0.8), 14, Vector3(PI * 0.5, 0, 0))
		Kit.cyl(_trolley, 0.2, 0.2, 0.06, Vector3(s, 0.2, -0.42), Kit.mat("#2a2a2a", 0.8), 14, Vector3(PI * 0.5, 0, 0))
	for r in 3:
		for c in 4:
			Kit.box(_trolley, Vector3(0.27, 0.16, 0.34), Vector3(-0.42 + c * 0.28, 0.58 + r * 0.17, 0.0), Kit.mat("#5f9a58" if (r + c) % 2 == 0 else "#7ab36a", 0.8))
	Kit.omni(root, Vector3(px, 6.0, 8.0), "#fff3dc", 0.7, 22.0, false, 0.2)
	_motes = Common.motes(root, 60, Vector3(-2, 0.6, -1), Vector3(2, 2.8, 2), 0.014, Color(1, 0.95, 0.85), 0.22, "empire_motes")
	return root


func _map_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Kit.texture("incoming/sss_textures/8k_earth_daymap.jpg")
	m.roughness = 0.9
	return m


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var cut := float(p["cut"])
	# the pins drop with a bounce: California (Searles Valley) on "America", Gujarat on "India"
	var spots := [_uv(35.7, -117.4), _uv(23.0, 72.6)]
	var times := [float(p["america"]), float(p["india"])]
	for i in 2:
		var k := Motion.seg(t, times[i], times[i] + 0.35)
		_pins[i].visible = t >= times[i]
		_pins[i].position = spots[i] + Vector3(0, 0.8 * (1.0 - Motion.out_bounce(k)), 0)
	# the signboard swings round on "Lafarge's": a half-turn about its post
	var swap := float(p["swap"])
	_sign_pivot.rotation.y = PI * Motion.out_back(Motion.seg(t, swap, swap + 0.5), 1.4)
	# the lorry and the cash trolley come in; smoke curls up the chimney
	_lorry.position.x = PLANT_X - 10.0 + Motion.smooth(Motion.seg(t, cut, cut + 3.6)) * 12.0
	var tro := float(p["trolley"])
	_trolley.position = Vector3(PLANT_X - 4.0 + Motion.out_cubic(Motion.seg(t, tro - 0.2, tro + 0.9)) * 3.0, 0.0, 4.2)
	for i in _smoke.size():
		var ph := fposmod(t * 0.45 + i / 6.0, 1.0)
		_smoke[i].position = Vector3(PLANT_X + 9.0 + ph * 1.5, 7.5 + ph * 4.0, -7.0)
		_smoke[i].scale = Vector3.ONE * (0.6 + ph * 1.4)
	Common.drift(_motes, node, t, 0.01)
	# the camera: part A pushes along the map; part B cuts to the plant gate and cranes up as the sign swaps
	var cam: Vector3
	var focus: Vector3
	if t < cut:
		var k0 := Motion.smooth(Motion.seg(t, start, cut))
		cam = Vector3(-0.9, 1.6, 3.4).lerp(Vector3(0.5, 1.75, 2.6), k0)
		focus = Vector3(-0.3, 1.9, -1.7).lerp(Vector3(0.4, 1.9, -1.7), k0)
	else:
		var k1 := Motion.smooth(Motion.seg(t, cut, float(p["end"])))
		cam = Vector3(PLANT_X - 1.6, 1.3, 10.5).lerp(Vector3(PLANT_X + 0.5, 3.0, 10.0), k1)
		focus = Vector3(PLANT_X, 2.6, 2.0).lerp(Vector3(PLANT_X, 4.0, 0.0), k1)
	return {"camera": origin + cam, "focus": origin + focus}
