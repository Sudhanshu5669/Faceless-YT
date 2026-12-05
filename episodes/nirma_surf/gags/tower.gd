## The man who sold detergent from a bicycle is now a billionaire (line 16): a glass tower plaza, the old black roadster
## parked at the foot of a flagpole with the tricolour, Patel (old, in a white kurta jacket) strolling past it with his
## hands behind his back; a sparkle bursts by his head on "billionaire" (library:emote, separate). The camera starts low
## beside the bicycle and rises with the tower.
##
## params: word ("billionaire"), end
## anchors: camera, focus
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var Common
var _flag: MeshInstance3D
var _motes := []


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "tower"))
	Kit.box(root, Vector3(40, 0.2, 30), Vector3(0, -0.1, -2), Kit.mat("#8f8a7c", 0.9))
	for i in 12:
		Kit.box(root, Vector3(0.03, 0.01, 30), Vector3(-9 + i * 1.6, 0.01, -2), Kit.mat("#a39c8a", 0.9))
	# the glass towers (Kenney City Kit Commercial), scaled up to loom
	for k in 4:
		var tw := KitDB.static_node("kenney_commercial/building-skyscraper-%s" % ["a", "c", "d", "e"][k], 4.2)
		tw.position = Vector3(-6.0 + k * 4.4, 0.0, -9.0 - (k % 2) * 1.5)
		root.add_child(tw)
	Kit.box(root, Vector3(18, 0.8, 5), Vector3(0, 0.4, -6.4), Kit.mat("#d9d3c2", 0.8))
	Kit.box(root, Vector3(6, 2.8, 0.2), Vector3(0, 1.6, -3.8), Kit.mat(Color(0.55, 0.75, 0.9, 0.55), 0.1, 0.0, 0.9))
	# planters, a bench, a flagpole with the tricolour
	for x in [-3.4, 3.2]:
		Kit.box(root, Vector3(0.9, 0.5, 0.9), Vector3(x, 0.25, -2.6), Kit.mat("#c4a878", 0.85))
		Kit.ball(root, 0.5, Vector3(x, 0.85, -2.6), Kit.mat("#3f8a3a", 0.9), 12)
	Kit.rod(root, Vector3(-1.5, 0.0, 0.4), Vector3(-1.5, 4.6, 0.4), 0.05, Kit.mat("#d8d8d4", 0.35, 0.6), 10)
	_flag = Kit.quad(root, Vector2(1.2, 0.8), Vector3(-0.88, 4.15, 0.4), _flag_material())
	_flag.name = "flag"
	# the bicycle, parked
	var bike := Kit.model("incoming/nirma_surf/blender/bicycle.glb")
	bike.position = Vector3(-0.1, 0.0, 1.1)
	bike.rotation = Vector3(0, 0.5, 0)
	root.add_child(bike)
	# a few passers-by's worth of life: lamp posts
	for x in [-5.0, 5.0]:
		Kit.rod(root, Vector3(x, 0.0, -1.2), Vector3(x, 3.2, -1.2), 0.04, Kit.mat("#4a4a48", 0.5, 0.6), 8)
		Kit.ball(root, 0.15, Vector3(x, 3.25, -1.2), Kit.lit("#fff0c8", 1.8), 12)
	Kit.omni(root, Vector3(0, 4.0, 5.0), "#fff3dc", 0.5, 16.0, false, 0.2)
	_motes = Common.motes(root, 60, Vector3(-3, 0.6, -2), Vector3(3, 3.0, 3), 0.016, Color(1, 0.95, 0.85), 0.2, "tower_motes")
	return root


func _flag_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Kit.texture("incoming/sindoor_shield/tex/flag_india.png")
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.9
	return m


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	_flag.rotation.y = sin(t * 3.0) * 0.12
	_flag.rotation.z = sin(t * 2.2 + 1.0) * 0.05
	Common.drift(_motes, node, t, 0.01)
	var k := Motion.smooth(Motion.seg(t, start, float(p["end"])))
	var cam := Vector3(0.8, 0.8, 4.6).lerp(Vector3(0.8, 1.45, 4.2), k)
	var focus := Vector3(-0.2, 1.1, 0.8).lerp(Vector3(0.3, 2.3, -3.0), k)
	return {"camera": origin + cam, "focus": origin + focus}
