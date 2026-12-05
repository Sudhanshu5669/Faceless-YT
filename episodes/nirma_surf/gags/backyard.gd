## Patel's backyard in Ahmedabad at dusk (line 4): after office he mixes a yellow powder in a tub, the low sun behind
## him lighting the dust. A brick compound wall, a clothesline with white shirts moving in the breeze, a neem-green tree,
## jute sacks, a bucket. A scoop lifts powder and pours it back in a stream of yellow grains; a glowing cloud rises off the
## tub. The camera pushes in from the side, low.
##
## params: word (the time of "yellow"), patel (actor id)
## anchors: camera, focus, tub
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var Common

const TUB := Vector3(0.0, 0.0, 0.0)
const GRAINS := 70

var _grains: MultiMesh
var _scoop: Node3D
var _shirts: Array[Node3D] = []
var _glow: MultiMesh
var _glow_seed := []
var _dust := []
var _rim_light: OmniLight3D


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "backyard"))
	var brick := Kit.mat("#b0553a", 0.9)
	var plaster := Kit.mat("#e6c79a", 0.9)
	# --- the yard: packed earth, a compound wall behind, the house wall to the right
	Kit.box(root, Vector3(14, 0.2, 12), Vector3(0, -0.1, 0), Kit.mat("#a98a62", 0.95))
	Kit.box(root, Vector3(14, 2.1, 0.3), Vector3(0, 1.05, -3.2), brick)
	for row in 14:
		Kit.box(root, Vector3(14, 0.012, 0.31), Vector3(0, 0.1 + row * 0.15, -3.2), Kit.mat("#7c3a28", 0.9))
	Kit.box(root, Vector3(0.3, 2.1, 7.0), Vector3(-5.0, 1.05, 0.2), brick)
	Kit.box(root, Vector3(0.3, 4.3, 8.0), Vector3(3.6, 2.15, -0.4), plaster)
	Kit.box(root, Vector3(0.1, 1.9, 1.0), Vector3(3.43, 1.0, -1.6), Kit.mat("#4a2f1d", 0.8))
	Kit.box(root, Vector3(0.1, 1.0, 0.9), Vector3(3.43, 2.4, 0.9), Kit.mat("#3a6a7a", 0.5))
	Kit.box(root, Vector3(0.2, 0.2, 8.4), Vector3(3.5, 4.35, -0.4), Kit.mat("#8a4a2c", 0.8))
	# --- a tree over the wall, sacks, bucket, a charpai
	var tree := KitDB.static_node("quaternius_nature/PalmTree_2", 1.5)
	tree.position = Vector3(-2.8, 0.0, -3.0)
	root.add_child(tree)
	var tree2 := KitDB.static_node("quaternius_nature/PalmTree_3", 1.4)
	tree2.position = Vector3(1.9, 0.0, -3.4)
	root.add_child(tree2)
	for s in [[-1.55, -0.25, 0.3], [-1.9, 0.35, -0.2], [1.5, -0.55, 0.1]]:
		var sack := Node3D.new()
		sack.position = Vector3(s[0], 0.0, s[1])
		sack.rotation.y = s[2]
		root.add_child(sack)
		Kit.slab(sack, Vector3(0.42, 0.55, 0.28), 0.1, Vector3(0, 0.275, 0), Kit.mat("#b99b63", 0.95))
		Kit.slab(sack, Vector3(0.44, 0.09, 0.3), 0.12, Vector3(0, 0.57, 0), Kit.mat("#a98a54", 0.95))
	var bucket := KitDB.static_node("quaternius_fantasy_props/Bucket_Metal", 0.9)
	bucket.position = Vector3(1.0, 0.0, 0.55)
	root.add_child(bucket)
	# --- the clothesline with shirts
	Kit.rod(root, Vector3(-4.6, 0.0, -2.4), Vector3(-4.6, 2.2, -2.4), 0.04, Kit.mat("#6a4a2c", 0.9), 8)
	Kit.rod(root, Vector3(3.0, 0.0, -2.4), Vector3(3.0, 2.2, -2.4), 0.04, Kit.mat("#6a4a2c", 0.9), 8)
	Kit.rod(root, Vector3(-4.6, 2.15, -2.4), Vector3(3.0, 2.0, -2.4), 0.008, Kit.mat("#d8d0c0", 0.9), 6)
	for i in 6:
		var x := -3.9 + i * 1.1
		var shirt := Node3D.new()
		shirt.position = Vector3(x, 2.0 - (x + 4.6) * 0.02, -2.4)
		root.add_child(shirt)
		Kit.box(shirt, Vector3(0.5, 0.62, 0.02), Vector3(0, -0.31, 0), Kit.mat(["#f6f3ea", "#e9e4d6", "#fbfaf4"][i % 3], 0.95))
		Kit.box(shirt, Vector3(0.18, 0.28, 0.02), Vector3(-0.3, -0.16, 0), Kit.mat("#f6f3ea", 0.95), Vector3(0, 0, 0.5))
		Kit.box(shirt, Vector3(0.18, 0.28, 0.02), Vector3(0.3, -0.16, 0), Kit.mat("#f6f3ea", 0.95), Vector3(0, 0, -0.5))
		_shirts.append(shirt)
	# --- the tub, the yellow powder heaped in it, the scoop
	Kit.cyl(root, 0.62, 0.52, 0.34, Vector3(0, 0.17, 0), Kit.mat("#8c8f93", 0.4, 0.8), 32)
	Kit.cyl(root, 0.56, 0.56, 0.02, Vector3(0, 0.34, 0), Kit.mat("#6e7176", 0.5, 0.8), 32)
	var heap := Kit.ball(root, 0.48, Vector3(0, 0.33, 0), Kit.mat("#f4cf16", 0.95), 24, Vector3(1.0, 0.36, 1.0))
	heap.name = "heap"
	_scoop = Node3D.new()
	root.add_child(_scoop)
	Kit.box(_scoop, Vector3(0.18, 0.1, 0.2), Vector3(0, 0, 0), Kit.mat("#8c8f93", 0.4, 0.8))
	Kit.rod(_scoop, Vector3(0, 0.04, 0.0), Vector3(0.0, 0.42, 0.06), 0.014, Kit.mat("#6a4a2c", 0.9), 8)
	# --- grains falling off the scoop, and a glow of dust lifting off the tub in the sun
	var mesh := SphereMesh.new()
	mesh.radius = 0.014
	mesh.height = 0.028
	mesh.radial_segments = 6
	mesh.rings = 3
	_grains = MultiMesh.new()
	_grains.transform_format = MultiMesh.TRANSFORM_3D
	_grains.mesh = mesh
	_grains.instance_count = GRAINS
	var gi := MultiMeshInstance3D.new()
	gi.multimesh = _grains
	gi.material_override = Kit.mat("#f6d21c", 0.9)
	root.add_child(gi)
	_dust = Common.motes(root, 140, Vector3(-1.2, 0.3, -0.9), Vector3(1.4, 1.4, 0.9), 0.022, Color(1.0, 0.82, 0.3), 0.4, "backyard_dust")
	_rim_light = Kit.omni(root, Vector3(0.0, 0.9, -0.2), "#ffcf5a", 1.1, 2.4, false, 0.3)
	Kit.omni(root, Vector3(-1.5, 1.6, 2.2), "#ffd9a8", 0.9, 6.0, false, 0.2)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var patel = ctx["actor"].call(String(p["patel"]))
	# --- the scoop works in a slow loop: dip, lift, tip, pour; his right hand follows it, the left rests on the rim
	var cycle := 1.05
	var ph := fposmod(t - start, cycle) / cycle
	var dip := Motion.smooth(Motion.seg(ph, 0.0, 0.25))
	var lift := Motion.smooth(Motion.seg(ph, 0.25, 0.55))
	var tip := Motion.smooth(Motion.seg(ph, 0.55, 0.72))
	var back := Motion.smooth(Motion.seg(ph, 0.8, 1.0))
	var pos := Vector3(0.05, 0.37, 0.3).lerp(Vector3(0.0, 0.42, 0.18), dip)
	pos = pos.lerp(Vector3(-0.08, 0.86, 0.42), lift)
	pos = pos.lerp(Vector3(-0.1, 0.78, 0.3), tip)
	pos = pos.lerp(Vector3(0.05, 0.37, 0.3), back)
	_scoop.position = pos
	_scoop.rotation = Vector3(0.0, 0.0, -1.1 * tip + 0.9 * back)
	if patel != null:
		patel.aim_hand("r", origin + pos + Vector3(0.0, 0.34, 0.06), 1.0)
		patel.aim_hand("l", origin + Vector3(0.35, 0.5, 0.5), 0.7)
	# --- the grains: a pour of particles from the scoop's lip into the heap, in the lift-tip window
	for i in GRAINS:
		var k := float(i) / GRAINS
		var tau := fposmod((t - start) * 1.0 - k * cycle, cycle)
		var window := Motion.seg(tau, 0.58 * cycle, 0.9 * cycle)
		var from := Vector3(-0.17, 0.74, 0.3) + Vector3(sin(i * 12.9) * 0.03, 0.0, cos(i * 7.7) * 0.03)
		var to := Vector3(sin(i * 5.1) * 0.12, 0.38, 0.16 + cos(i * 3.3) * 0.1)
		var at := from.lerp(to, window * window)
		at.x += 0.0
		var s := 1.0 if (window > 0.0 and window < 1.0) else 0.0
		_grains.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), at))
	Common.drift(_dust, node, t, 0.06)
	# --- the shirts sway
	for i in _shirts.size():
		_shirts[i].rotation.z = sin(t * 1.6 + i * 0.9) * 0.07
		_shirts[i].rotation.y = sin(t * 1.1 + i) * 0.1
	_rim_light.light_energy = 1.0 + 0.2 * sin(t * 2.3)
	# --- the camera: a slow low push in from the side, the sun behind the tub
	var k := Motion.smooth(Motion.seg(t, start, start + 2.7))
	var cam := Vector3(1.9, 0.85, 2.7).lerp(Vector3(1.05, 0.95, 1.85), k)
	var focus := Vector3(-0.3, 0.9, 0.2).lerp(Vector3(-0.25, 0.98, 0.2), k)
	return {"camera": origin + cam, "focus": origin + focus, "tub": origin + Vector3(0, 0.4, 0)}
