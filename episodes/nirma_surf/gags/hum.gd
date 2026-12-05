## The whole country hums the jingle (line 10): a quick pan across a street, a tea stall, a taxi, three people humming in
## turn, each with music notes by the head (the library:emote gags are listed separately). The street is Ahmedabad on a
## bright afternoon: a tea stall with kettles at left, schoolkids with satchels in the middle, a taxi and its driver at right.
##
## params: start, end (the pan's seconds)
## anchors: camera, focus
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var Common
var _steam := []


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "hum"))
	Kit.box(root, Vector3(18, 0.2, 10), Vector3(0, -0.1, 0.5), Kit.mat("#a39580", 0.95))
	Kit.box(root, Vector3(18, 0.14, 1.6), Vector3(0, 0.0, -1.3), Kit.mat("#b8ab90", 0.9))
	var facade := ["#e8b86a", "#8fc4b0", "#e9a4a0", "#f1dfae"]
	for i in 6:
		var x := -5.6 + i * 2.2
		Kit.box(root, Vector3(2.2, 4.6, 0.4), Vector3(x, 2.3, -2.4), Kit.mat(facade[i % 4], 0.9))
		Kit.box(root, Vector3(2.0, 0.9, 0.5), Vector3(x, 1.5, -2.1), Kit.mat(["#3a6a7a", "#7a3a3a", "#6a7a3a"][i % 3], 0.8))      # a shopfront
		Kit.box(root, Vector3(2.3, 0.12, 0.9), Vector3(x, 2.35, -1.95), Kit.mat(["#d9482a", "#e8a82a", "#2f6e63"][i % 3], 0.8))     # an awning
	# the tea stall at left: a counter, kettles, glasses, a banner, a stool
	Kit.box(root, Vector3(1.6, 0.9, 0.7), Vector3(-2.7, 0.45, -0.7), Kit.mat("#8a5a38", 0.75))
	Kit.box(root, Vector3(1.7, 0.06, 0.8), Vector3(-2.7, 0.93, -0.7), Kit.mat("#c9a070", 0.6))
	Kit.cyl(root, 0.16, 0.2, 0.3, Vector3(-3.0, 1.1, -0.7), Common.brass(), 20)
	Kit.cyl(root, 0.1, 0.16, 0.22, Vector3(-2.55, 1.06, -0.7), Kit.mat("#b8b8b0", 0.3, 0.9), 20)
	for k in 6:
		Kit.cyl(root, 0.03, 0.025, 0.08, Vector3(-2.25 + k * 0.09, 1.0, -0.55), Common.glass(), 10)
	Kit.box(root, Vector3(1.9, 0.5, 0.04), Vector3(-2.7, 2.15, -0.45), Kit.mat("#e8c24a", 0.7))
	Kit.text(root, "CHAI", 0.34, "#7a1f1a", Vector3(-2.7, 2.15, -0.42))
	for x in [-3.45, -1.95]:
		Kit.rod(root, Vector3(x, 0.9, -0.45), Vector3(x, 2.4, -0.45), 0.03, Kit.mat("#5a3a22", 0.8), 8)
	# a taxi at right, its door side to us, and a lamp
	var taxi := KitDB.static_node("kenney_cars/taxi", 1.7)
	taxi.position = Vector3(4.6, 0.0, -1.6)
	taxi.rotation.y = PI * 0.5 + 0.1
	root.add_child(taxi)
	Kit.rod(root, Vector3(0.3, 0.0, -1.2), Vector3(0.3, 2.6, -1.2), 0.04, Kit.mat("#4a4a48", 0.5, 0.6), 8)
	Kit.ball(root, 0.14, Vector3(0.3, 2.65, -1.2), Kit.lit("#fff0c8", 1.8), 12)
	Kit.omni(root, Vector3(0.0, 3.6, 3.0), "#fff0d8", 1.4, 12.0, false, 0.2)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var a := float(p["start"])
	var b := float(p["end"])
	var k := Motion.smooth(Motion.seg(t, a, b))
	var cam := Vector3(-2.5, 1.25, 3.4).lerp(Vector3(1.7, 1.25, 3.4), k)
	var focus := Vector3(-2.4, 1.2, -0.3).lerp(Vector3(1.8, 1.2, -0.3), k)
	return {"camera": origin + cam, "focus": origin + focus}
