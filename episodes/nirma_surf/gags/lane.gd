## The Ahmedabad lane and the doorstep (lines 5-6). Old "pol" houses along the far side, balconies, shutters, doors,
## a cow-yellow sunlit lane. Patel loads packets onto his bicycle's carrier, wheels the bicycle along the lane to a door,
## knocks, and the door opens (shot "lane"); then the doorstep: the woman of the house takes a packet, sniffs it, and
## Patel holds out coins (shot "guarantee"). One gag stands under both shots; the camera cuts at `cut`.
##
## params (scene seconds): load, packets, push (the start of the walk), knock, doors, cut (start of the guarantee shot),
##   money (the coins appear), end; patel (actor id), woman (actor id)
## anchors: camera, focus, bike
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const DOOR_X := 1.55
const FAR_Z := -1.6
const R_WHEEL := 0.355

var Common
var _bike: Node3D
var _wheel_r: Node3D
var _wheel_f: Node3D
var _crank: Node3D
var _door: Node3D
var _stack: Array[Node3D] = []
var _held: Node3D
var _coins: Node3D
var _motes := []


func _house(root: Node3D, x: float, w: float, wall: String, trim: String, seed: int) -> void:
	var r := Kit.rng("lane_house", seed)
	if x == DOOR_X:    # a doorway: two wall piers and a lintel, a lit room behind
		var side := (w - 1.0) * 0.5
		for s in [-1.0, 1.0]:
			Kit.box(root, Vector3(side, 5.4, 0.4), Vector3(x + s * (0.5 + side * 0.5), 2.7, FAR_Z - 0.2), Kit.mat(wall, 0.9))
		Kit.box(root, Vector3(1.0, 3.4, 0.4), Vector3(x, 3.7, FAR_Z - 0.2), Kit.mat(wall, 0.9))
		Kit.box(root, Vector3(1.0, 0.04, 1.2), Vector3(x, 0.02, FAR_Z - 1.0), Kit.mat("#4a2e1c", 0.9))
		Kit.box(root, Vector3(1.0, 2.0, 0.06), Vector3(x, 1.0, FAR_Z - 1.6), Kit.mat("#3a2014", 0.9))
		for s in [-1.0, 1.0]:
			Kit.box(root, Vector3(0.06, 2.0, 1.2), Vector3(x + s * 0.5, 1.0, FAR_Z - 1.0), Kit.mat("#6a4026", 0.9))
		Kit.box(root, Vector3(1.0, 0.06, 1.2), Vector3(x, 2.0, FAR_Z - 1.0), Kit.mat("#4a2e1c", 0.9))
		Kit.box(root, Vector3(0.1, 2.12, 0.12), Vector3(x - 0.55, 1.06, FAR_Z + 0.02), Kit.mat("#7a4a22", 0.7))   # the door frame
		Kit.box(root, Vector3(0.1, 2.12, 0.12), Vector3(x + 0.55, 1.06, FAR_Z + 0.02), Kit.mat("#7a4a22", 0.7))
		Kit.box(root, Vector3(1.2, 0.1, 0.12), Vector3(x, 2.11, FAR_Z + 0.02), Kit.mat("#7a4a22", 0.7))
		Kit.omni(root, Vector3(x, 1.3, FAR_Z - 0.9), "#ff9a3c", 2.2, 2.4, false, 0.2)
		Kit.box(root, Vector3(0.08, 0.5, 0.08), Vector3(x + 0.3, 1.9, FAR_Z - 0.3), Kit.lit("#ffd27a", 2.0))   # a hanging brass lamp
	else:
		Kit.box(root, Vector3(w, 5.4, 0.4), Vector3(x, 2.7, FAR_Z - 0.2), Kit.mat(wall, 0.9))
	Kit.box(root, Vector3(w + 0.05, 0.16, 0.5), Vector3(x, 2.1, FAR_Z + 0.02), Kit.mat(trim, 0.8))           # plinth of the balcony
	Kit.box(root, Vector3(w - 0.1, 0.07, 0.62), Vector3(x, 2.2, FAR_Z + 0.1), Kit.mat("#7a4a2a", 0.7))       # carved balcony floor
	for k in 6:
		Kit.rod(root, Vector3(x - w * 0.4 + k * w * 0.16, 2.24, FAR_Z + 0.38), Vector3(x - w * 0.4 + k * w * 0.16, 2.78, FAR_Z + 0.38), 0.018, Kit.mat("#5a3520", 0.8), 6)
	Kit.box(root, Vector3(w - 0.1, 0.05, 0.05), Vector3(x, 2.78, FAR_Z + 0.38), Kit.mat("#5a3520", 0.8))
	Kit.box(root, Vector3(w * 0.5, 1.15, 0.1), Vector3(x, 3.3, FAR_Z + 0.02), Kit.mat("#3a2a20", 0.7))        # the upper window
	for s in [-1.0, 1.0]:
		Kit.box(root, Vector3(w * 0.22, 1.15, 0.05), Vector3(x + s * w * 0.3, 3.3, FAR_Z + 0.07), Kit.mat(trim, 0.7))   # shutters
	Kit.box(root, Vector3(w + 0.1, 0.18, 0.7), Vector3(x, 4.3, FAR_Z + 0.15), Kit.mat("#a84a2a", 0.8))        # tiled overhang
	Kit.box(root, Vector3(w, 0.1, 0.3), Vector3(x, 0.05, FAR_Z + 0.2), Kit.mat("#a89878", 0.9))               # the step
	if x != DOOR_X:
		Kit.box(root, Vector3(0.9, 1.9, 0.1), Vector3(x, 1.0, FAR_Z + 0.03), Kit.mat("#4a2f1d", 0.75))
		Kit.ball(root, 0.035, Vector3(x + 0.3, 1.0, FAR_Z + 0.1), Common.brass(), 10)
	if r.randf() > 0.4:
		var pot := Kit.cyl(root, 0.1, 0.07, 0.16, Vector3(x - w * 0.3, 2.35, FAR_Z + 0.4), Kit.mat("#b0593a", 0.8), 12)
		Kit.ball(root, 0.14, Vector3(x - w * 0.3, 2.55, FAR_Z + 0.4), Kit.mat("#3f8a3a", 0.9), 10)


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "lane"))
	# --- the lane: stone, a gutter, the far facade of five houses (the fourth has the open doorway)
	Kit.box(root, Vector3(16, 0.2, 7), Vector3(0, -0.1, 0.8), Kit.mat("#a8957a", 0.95))
	Kit.box(root, Vector3(16, 0.04, 0.2), Vector3(0, 0.0, -1.7), Kit.mat("#6a5a48", 0.95))
	var colors := ["#e8b86a", "#8fc4b0", "#e9a4a0", "#f1dfae", "#b9d0a2", "#e8b86a"]
	var trims := ["#a8452a", "#2f6e63", "#8a3a4a", "#7a4a2a", "#4a6a3a", "#a8452a"]
	for i in 6:
		var x := -4.4 + i * 1.75
		_house(root, x, 1.75, colors[i], trims[i], i)
	# the doorway of house 4 (the library door gag stands in it), the dim room behind
	Kit.omni(root, Vector3(DOOR_X, 1.5, FAR_Z - 0.8), "#ffcf8a", 1.6, 3.2, false, 0.2)
	# laundry strung across the lane, wires, a tiffin hawker's cart
	for k in 7:
		Kit.box(root, Vector3(0.4, 0.55, 0.02), Vector3(-4.0 + k * 1.25, 3.7 - 0.05 * (k % 2), FAR_Z + 0.55), Kit.mat(["#f2efe4", "#e8845a", "#6a9ad0", "#f2c84a"][k % 4], 0.95))
	Kit.rod(root, Vector3(-5.2, 4.0, FAR_Z + 0.55), Vector3(5.4, 3.95, FAR_Z + 0.55), 0.01, Kit.mat("#d8d0c0", 0.9), 6)
	var cart := Node3D.new()
	cart.position = Vector3(-2.6, 0.0, -1.3)
	root.add_child(cart)
	Kit.box(cart, Vector3(1.0, 0.1, 0.6), Vector3(0, 0.75, 0), Kit.mat("#8a5a3a", 0.8))
	for s in [-0.45, 0.45]:
		Kit.cyl(cart, 0.3, 0.3, 0.05, Vector3(s, 0.3, 0.33), Kit.mat("#3a2a1c", 0.8), 18, Vector3(PI * 0.5, 0, 0))
	for k in 5:
		Kit.ball(cart, 0.1, Vector3(-0.35 + k * 0.17, 0.92, 0.0), Kit.mat(["#d9482a", "#e8a82a", "#7aa83a", "#d9482a", "#e8a82a"][k], 0.8), 12)
	# --- the bicycle with its stack of packets on the carrier
	_bike = Kit.model("incoming/nirma_surf/blender/bicycle.glb")
	root.add_child(_bike)
	_wheel_r = _bike.find_child("wheel_r", true, false) as Node3D
	_wheel_f = _bike.find_child("wheel_f", true, false) as Node3D
	_crank = _bike.find_child("crank", true, false) as Node3D
	var carrier := Node3D.new()
	carrier.position = Vector3(0.08, 0.815, 0.0)
	_bike.add_child(carrier)
	for k in 6:
		var pk = Common.packet("nirma")
		pk.scale = Vector3.ONE * 0.62
		var row := k % 3
		var tier := k / 3
		pk.position = Vector3(-0.17 + row * 0.17, 0.045 + tier * 0.034, 0.0)
		pk.rotation = Vector3(-PI * 0.5, 0.0, PI * 0.5)
		carrier.add_child(pk)
		_stack.append(pk)
	# --- the door (open on "doors"), the woman's packet and the coins
	_door = Node3D.new()
	root.add_child(_door)
	Kit.box(_door, Vector3(0.92, 1.95, 0.07), Vector3(0.46, 0.975, 0), Kit.mat("#5a331c", 0.7))
	Kit.ball(_door, 0.035, Vector3(0.82, 0.95, 0.06), Common.brass(), 10)
	_door.position = Vector3(DOOR_X - 0.46, 0.0, FAR_Z + 0.03)
	_held = Common.packet("nirma")
	_held.scale = Vector3.ONE * 0.75
	root.add_child(_held)
	_coins = Node3D.new()
	root.add_child(_coins)
	for k in 5:
		Kit.cyl(_coins, 0.045, 0.045, 0.011, Vector3(0, k * 0.0145, 0), Kit.mat("#e6e6de" if k % 2 == 0 else "#b9b9b0", 0.28, 0.9), 18)
	_motes = Common.motes(root, 110, Vector3(-3.0, 0.5, -1.5), Vector3(3.0, 3.0, 1.5), 0.012, Color(1.0, 0.9, 0.7), 0.3, "lane_motes")
	Kit.omni(root, Vector3(0.0, 3.4, 1.6), "#ffe7c2", 1.2, 9.0, false, 0.3)
	return root


func _grip(side: String) -> Vector3:
	var n := _bike.find_child("grip_" + side, true, false) as Node3D
	return n.global_position


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var patel = ctx["actor"].call(String(p["patel"]))
	var woman = ctx["actor"].call(String(p["woman"]))
	var push := float(p["push"])
	var knock := float(p["knock"])
	var doors := float(p["doors"])
	var cut := float(p["cut"])
	var pk_t := [float(p["load"]), float(p["packets"]), float(p["load"]) + 0.55, float(p["packets"]) + 0.4, float(p["push"]) - 0.35, float(p["push"]) - 0.2]
	# --- the bicycle goes where Patel goes: a metre ahead and on the camera side, its wheels turning with the distance
	var px: float = 0.0
	if patel != null:
		px = patel.global_position.x - origin.x
	var bx := minf(px, 1.0)
	_bike.position = Vector3(bx - 0.45, 0.0, 0.3)
	_bike.rotation = Vector3(0, 0, 0)
	var rolled := bx + 0.4
	if _wheel_r != null:
		_wheel_r.rotation.z = -rolled / R_WHEEL
	if _wheel_f != null:
		_wheel_f.rotation.z = -rolled / R_WHEEL
	if _crank != null:
		_crank.rotation.z = -rolled / 0.2
	for i in _stack.size():
		var tt: float = pk_t[i]
		var k := Motion.seg(t, tt, tt + 0.18)
		_stack[i].visible = t >= tt and t < cut
		_stack[i].scale = Motion.squash(Motion.impact(t - tt, 0.18, 6.0, 11.0)) * 0.62 * maxf(Motion.out_back(k, 2.0), 0.001)
	if patel != null and t < cut:
		var reach := Motion.smooth(Motion.seg(t, float(p["load"]) - 0.2, float(p["load"]) + 0.2)) * (1.0 - Motion.smooth(Motion.seg(t, float(p["packets"]) + 0.5, push - 0.1)))
		var carrier: Vector3 = _bike.global_position + Vector3(0.08, 0.95, 0.0)
		var grip: Vector3 = _grip("r")
		patel.aim_hand("r", grip.lerp(carrier, reach), 1.0)
	# --- the door opens on "doors" (a swing about its hinge)
	var swing := Motion.out_back(Motion.seg(t, doors - 0.05, doors + 0.4), 1.4)
	_door.rotation.y = swing * 1.35
	# --- the doorstep: the packet travels from Patel's hand to hers, then to her nose; the coins sit in his other palm
	_held.visible = t >= cut
	_bike.visible = t < cut
	_coins.visible = t >= float(p["money"])
	if patel != null and woman != null and t >= cut:
		var give := Motion.smooth(Motion.seg(t, cut + 0.1, cut + 0.5))
		var sniff := Motion.smooth(Motion.seg(t, cut + 0.65, cut + 1.0))
		var offer: Vector3 = patel.global_position + Vector3(0.3, 0.9, -0.3)
		var take: Vector3 = woman.global_position + Vector3(-0.26, 0.9, 0.3)
		var nose: Vector3 = woman.global_position + Vector3(-0.06, 1.14, 0.32)
		patel.aim_hand("r", offer, 1.0)
		woman.aim_hand("r", take.lerp(nose, sniff), give)
		patel.aim_hand("l", patel.global_position + Vector3(-0.3, 0.85, -0.15), 1.0)
		var hand: Vector3 = patel.bone_world("hand_r").lerp(woman.bone_world("hand_r"), give)
		_held.position = hand - origin + Vector3(0.0, 0.07, 0.02)
		_held.rotation = Vector3(0.0, 0.0, 0.0)
		_coins.position = patel.bone_world("hand_l") - origin + Vector3(0.0, 0.03, 0.0)
		_coins.scale = Vector3.ONE * maxf(Motion.out_back(Motion.seg(t, float(p["money"]), float(p["money"]) + 0.2), 2.0), 0.001)
	Common.drift(_motes, node, t, 0.01)
	# --- the camera: tracks Patel along the lane, then sits behind his shoulder at the doorstep
	var cam: Vector3
	var focus: Vector3
	if t < cut:
		cam = Vector3(3.3, 1.2, 1.7).lerp(Vector3(3.0, 1.15, 1.45), Motion.smooth(Motion.seg(t, float(p["load"]), doors)))
		focus = Vector3(clampf(px * 0.5 + 0.6, 0.7, 1.4), 1.0, -0.45)
	else:
		var k1 := Motion.smooth(Motion.seg(t, cut, float(p["end"])))
		cam = Vector3(1.5, 1.25, 1.7).lerp(Vector3(1.42, 1.22, 1.3), k1)
		focus = Vector3(1.3, 1.15, -1.0)
	return {"camera": origin + cam, "focus": origin + focus, "bike": origin + _bike.position}
