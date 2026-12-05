## A 1980s living room (line 9): a wooden-cased TV with a diorama screen, the family watching with their backs to us. On
## "girl" the set lights up and a little girl in a white frock twirls on its little stage (the real advert is not used: this
## is an original girl and an original whistled tune). The camera starts behind the family and swings round to their faces.
##
## params: on ("girl": the set lights), twirl (the word "twirls"), family (actor ids), girl (actor id)
## anchors: camera, focus, screen
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const TV_Z := -1.75
const TV_Y := 1.12            # the cavity floor (the set stands on a tall cabinet)
var Common
var _glow: OmniLight3D
var _screen_back: MeshInstance3D
var _motes := []


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "tv_ad"))
	var wall := Kit.mat("#bfe0c8", 0.9)
	Kit.box(root, Vector3(7, 0.12, 6), Vector3(0, -0.06, 0.4), Kit.mat("#a8764a", 0.7))
	Kit.box(root, Vector3(7, 3.2, 0.14), Vector3(0, 1.6, -2.1), wall)
	Kit.box(root, Vector3(0.14, 3.2, 6), Vector3(-3.5, 1.6, 0.4), wall)
	Kit.box(root, Vector3(0.14, 3.2, 6), Vector3(3.5, 1.6, 0.4), wall)
	Kit.box(root, Vector3(7, 0.14, 6), Vector3(0, 3.2, 0.4), Kit.mat("#e8e0cc", 0.9))
	Kit.box(root, Vector3(7, 0.9, 0.16), Vector3(0, 0.45, -2.08), Kit.mat("#7a5238", 0.8))
	# a woven rug, a framed picture, a wall clock, the calendar
	Kit.cyl(root, 1.7, 1.7, 0.02, Vector3(0, 0.012, 0.5), Kit.mat("#c4432a", 0.95), 36)
	Kit.cyl(root, 1.25, 1.25, 0.024, Vector3(0, 0.014, 0.5), Kit.mat("#f2d36a", 0.95), 36)
	Kit.cyl(root, 0.8, 0.8, 0.028, Vector3(0, 0.016, 0.5), Kit.mat("#2f6e63", 0.95), 36)
	Kit.box(root, Vector3(0.9, 0.7, 0.05), Vector3(-2.3, 1.9, -2.0), Kit.mat("#5a3a22", 0.8))
	Kit.box(root, Vector3(0.78, 0.58, 0.03), Vector3(-2.3, 1.9, -1.98), Kit.mat("#e9c46a", 0.8))
	Kit.ball(root, 0.2, Vector3(-2.3, 1.9, -1.95), Kit.mat("#d9482a", 0.7), 14, Vector3(1, 1, 0.3))
	Kit.cyl(root, 0.24, 0.24, 0.05, Vector3(2.4, 2.1, -2.0), Kit.mat("#f4f0e0", 0.7), 24, Vector3(PI * 0.5, 0, 0))
	Kit.box(root, Vector3(0.02, 0.18, 0.02), Vector3(2.4, 2.17, -1.96), Kit.mat("#2a2a2a", 0.6))
	Kit.box(root, Vector3(0.14, 0.02, 0.02), Vector3(2.45, 2.1, -1.96), Kit.mat("#2a2a2a", 0.6))
	Kit.box(root, Vector3(0.42, 0.5, 0.02), Vector3(2.4, 1.2, -2.0), Kit.mat("#f2ead2", 0.9))
	Kit.box(root, Vector3(0.42, 0.14, 0.022), Vector3(2.4, 1.38, -1.99), Kit.mat("#b02a22", 0.8))
	Kit.text(root, "1982", 0.07, "#ffffff", Vector3(2.4, 1.385, -1.975))
	# the TV: a wooden cabinet, the set with its bezel, a recessed stage, knobs, rabbit ears
	Kit.box(root, Vector3(1.9, 1.0, 0.7), Vector3(0, 0.5, TV_Z), Kit.mat("#8a5a38", 0.7))
	for i in 3:
		Kit.box(root, Vector3(0.5, 0.7, 0.02), Vector3(-0.62 + i * 0.62, 0.5, TV_Z + 0.36), Kit.mat("#74492a", 0.75))
	var wood := Kit.mat("#6a4529", 0.6)
	Kit.box(root, Vector3(1.6, 0.14, 0.7), Vector3(0, TV_Y + 0.64 + 0.07, TV_Z), wood)       # top
	Kit.box(root, Vector3(1.6, 0.14, 0.7), Vector3(0, TV_Y - 0.07, TV_Z), wood)              # bottom
	Kit.box(root, Vector3(0.18, 0.72, 0.7), Vector3(-0.71, TV_Y + 0.32, TV_Z), wood)         # left bezel
	Kit.box(root, Vector3(0.5, 0.72, 0.7), Vector3(0.55, TV_Y + 0.32, TV_Z), wood)           # right: the controls
	Kit.box(root, Vector3(1.06, 0.72, 0.04), Vector3(-0.17, TV_Y + 0.32, TV_Z - 0.3), Kit.mat("#cfe3f6", 0.9))   # stage back
	_screen_back = Kit.box(root, Vector3(1.06, 0.72, 0.01), Vector3(-0.17, TV_Y + 0.32, TV_Z - 0.275), Kit.lit("#cfe8ff", 0.0))
	for i in 12:
		Kit.box(root, Vector3(0.09, 0.005, 0.5), Vector3(-0.62 + i * 0.09, TV_Y + 0.003, TV_Z + 0.0), Kit.mat("#e6d8b0" if i % 2 == 0 else "#d6a85a", 0.8))
	for k in 2:
		Kit.cyl(root, 0.045, 0.045, 0.04, Vector3(0.55, TV_Y + 0.5 - k * 0.2, TV_Z + 0.36), Kit.mat("#d8d0c0", 0.4, 0.7), 14, Vector3(PI * 0.5, 0, 0))
	for i in 7:
		Kit.box(root, Vector3(0.3, 0.01, 0.01), Vector3(0.55, TV_Y + 0.12 + i * 0.02, TV_Z + 0.36), Kit.mat("#2a2a2a", 0.6))
	Kit.rod(root, Vector3(-0.1, TV_Y + 0.8, TV_Z), Vector3(-0.5, TV_Y + 1.25, TV_Z - 0.1), 0.01, Kit.mat("#cfcfc8", 0.3, 0.8), 6)
	Kit.rod(root, Vector3(0.1, TV_Y + 0.8, TV_Z), Vector3(0.5, TV_Y + 1.25, TV_Z - 0.1), 0.01, Kit.mat("#cfcfc8", 0.3, 0.8), 6)
	_glow = Kit.omni(root, Vector3(-0.17, TV_Y + 0.4, TV_Z + 0.5), "#bfe0ff", 0.0, 3.5, false, 0.4)
	# the light of the room: a warm bulb, a window
	Kit.omni(root, Vector3(0.3, 2.7, 0.6), "#ffd9a0", 1.5, 6.0, false, 0.3)
	Kit.omni(root, Vector3(-1.5, 1.6, 2.4), "#ffe9c8", 0.8, 6.0, false, 0.2)
	_motes = Common.motes(root, 70, Vector3(-2, 0.6, -1), Vector3(2, 2.6, 2.4), 0.015, Color(1, 0.92, 0.78), 0.25, "tv_motes")
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var on := float(p["on"])
	var twirl := float(p["twirl"])
	# the set switches on with a flick and a flare
	var lit := Motion.out_cubic(Motion.seg(t, on - 0.05, on + 0.2))
	var flick := 0.88 + 0.12 * sin(t * 31.0) * sin(t * 7.3)
	_glow.light_energy = 2.4 * lit * flick
	(_screen_back.material_override as StandardMaterial3D).emission_energy_multiplier = 0.9 * lit * flick
	# the girl twirls inside the set; her feet stay on the little stage
	var girl = ctx["actor"].call(String(p["girl"]))
	if girl != null:
		girl.position.y = TV_Y + 0.02
		var spin := Motion.seg(t, twirl - 0.1, twirl + 3.0)
		girl.rotation.y += spin * 6.0 * (t - twirl + 0.1) * 1.4
	# the family sways with the tune
	var kin: Array = p["family"]
	for i in kin.size():
		var a = ctx["actor"].call(String(kin[i]))
		if a != null:
			a.rotation.z = lit * 0.05 * sin(t * 3.2 + i * 1.3)
	Common.drift(_motes, node, t, 0.01)
	# the camera: behind the family looking at the screen, then round to the side to catch their faces
	var k := Motion.smooth(Motion.seg(t, start + 0.4, twirl + 1.6))
	var cam := Vector3(0.1, 1.75, 5.0).lerp(Vector3(2.3, 1.55, 2.0), k)
	var focus := Vector3(-0.15, 1.45, -1.8).lerp(Vector3(-0.2, 1.3, -0.6), k)
	return {"camera": origin + cam, "focus": origin + focus, "screen": origin + Vector3(-0.17, TV_Y + 0.35, TV_Z)}
