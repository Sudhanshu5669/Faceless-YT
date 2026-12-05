## A chai stall in Jayaprakash Nagar, 1982 (lines 6-7), across the road from the Union Carbide wall: the plant's
## structure and stacks stand over it. Friends on the bench read Keswani's Rapat; one tosses it aside.
##
## Local frame: the stall faces -z (the plant). Counter at z 0.5 (the chaiwala behind it at z 1.05); a tin awning on
## bamboo poles with "चाय" painted on its edge; a kerosene stove with an aluminium kettle (steam), a tray of glasses,
## glass jars of rusks, a transistor radio. The bench runs along x from 1.0 to 2.8 at z 0.62 (seat 0.42 high), facing -z.
##
## params:
##   reader  actor id: holds the paper up in both hands (front page toward him) until the toss
##   toss    {"from", "to"}: he lowers it and tosses it onto the bench beside him (the paper lands flat)
## Anchors: paper, headline, bench, counter, kettle, plant_view (a point on the wall top beyond)
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const HOLD := Vector3(1.18, 0.86, 0.36)      # the paper's centre while held (on his lap, toward his left, tipped up to him)
const SEAT := Vector3(1.9, 0.32, 0.82)
const REST := SEAT + Vector3(0.09, 0.032, 0.0)    # empty seat between the readers
const HEADLINE := "ज्वालामुखी के मुहाने बैठा भोपाल"

var steam: Array = []


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "chai"
	_stall(root)
	_bench(root)
	_paper(root)
	return root


func _stall(root: Node3D) -> void:
	var wood := Kit.mat(Color("#7a5230"), 0.7)
	var blue := Kit.mat(Color("#2f7fb3"), 0.6)
	var bamboo := Kit.mat(Color("#b08a4a"), 0.7)
	var tin := Kit.mat(Color("#9aa3a6"), 0.45, 0.6)
	var alu := Kit.mat(Color("#c9cdd0"), 0.3, 0.8)
	# counter: a blue-painted wooden box with a plank top
	Kit.box(root, Vector3(1.5, 0.85, 0.55), Vector3(0, 0.425, 0.5), blue)
	Kit.box(root, Vector3(1.6, 0.04, 0.62), Vector3(0, 0.87, 0.5), wood)
	# awning: tin sheet sloping back, bamboo poles, the painted edge board
	for x in [-0.95, 0.95]:
		Kit.cyl(root, 0.03, 0.035, 2.35, Vector3(x, 1.175, -0.25), bamboo, 8)
		Kit.cyl(root, 0.03, 0.035, 2.55, Vector3(x, 1.275, 1.3), bamboo, 8)
	var aw := Kit.box(root, Vector3(2.3, 0.02, 1.75), Vector3(0, 2.45, 0.52), tin)
	aw.rotation.x = -0.12
	Kit.box(root, Vector3(2.3, 0.26, 0.02), Vector3(0, 2.25, -0.33), Kit.mat(Color("#f2d24b"), 0.7))
	Kit.text(root, "चाय", 0.2, Color("#c0261a"), Vector3(-0.55, 2.25, -0.345), Vector3(0, PI, 0), true, 0.0,
		Color(0, 0, 0, 0), "body")
	Kit.text(root, "चाय", 0.2, Color("#c0261a"), Vector3(0.55, 2.25, -0.345), Vector3(0, PI, 0), true, 0.0,
		Color(0, 0, 0, 0), "body")
	# stove, kettle, steam
	var st := Vector3(-0.45, 0.89, 0.6)
	Kit.cyl(root, 0.12, 0.13, 0.14, st + Vector3(0, 0.07, 0), Kit.mat(Color("#3d5f8a"), 0.5, 0.5), 18)
	Kit.cyl(root, 0.08, 0.08, 0.012, st + Vector3(0, 0.15, 0), Kit.lit(Color("#4fa8ff"), 2.5), 18)
	Kit.cyl(root, 0.11, 0.13, 0.17, st + Vector3(0, 0.245, 0), alu, 20)
	Kit.cyl(root, 0.05, 0.09, 0.05, st + Vector3(0, 0.355, 0), alu, 20)
	Kit.rod(root, st + Vector3(-0.1, 0.27, 0), st + Vector3(-0.22, 0.36, 0), 0.015, alu)
	Kit.rod(root, st + Vector3(0.09, 0.33, 0), st + Vector3(0.0, 0.42, 0), 0.008, Kit.mat(Color("#222"), 0.5))
	Kit.omni(root, st + Vector3(0, 0.25, -0.1), Color("#5aa0ff"), 0.25, 0.8)
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 10
	sm.rings = 5
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(1, 1, 1, 0.16)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.material = smat
	for i in 12:
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		steam.append(mi)
	# glasses on a steel tray, rusk jars, the radio
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.85, 0.9, 0.9, 0.35)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.05
	var tea := Kit.mat(Color("#a2622a"), 0.25)
	Kit.cyl(root, 0.2, 0.2, 0.01, Vector3(0.2, 0.895, 0.4), alu, 24)
	for i in 7:
		var a := i * TAU / 7.0
		var p := Vector3(0.2, 0.9, 0.4) + Vector3(cos(a), 0, sin(a)) * 0.12
		Kit.cyl(root, 0.026, 0.021, 0.085, p + Vector3(0, 0.043, 0), glass, 12)
		Kit.cyl(root, 0.024, 0.02, 0.055, p + Vector3(0, 0.03, 0), tea, 12)
	for i in 3:
		var p := Vector3(0.58 - 0.0, 0.89, 0.72 - i * 0.18)
		Kit.cyl(root, 0.07, 0.07, 0.2, p + Vector3(0, 0.1, 0), glass, 16)
		Kit.cyl(root, 0.06, 0.06, 0.13, p + Vector3(0, 0.07, 0), Kit.mat(Color("#c98a3c"), 0.8), 16)
		Kit.cyl(root, 0.072, 0.072, 0.03, p + Vector3(0, 0.215, 0), Kit.mat(Color("#c0261a"), 0.5), 16)
	Kit.box(root, Vector3(0.26, 0.15, 0.08), Vector3(-0.1, 0.965, 0.75), Kit.mat(Color("#4b3426"), 0.5))
	Kit.box(root, Vector3(0.12, 0.1, 0.005), Vector3(-0.14, 0.965, 0.708), Kit.mat(Color("#c8b88a"), 0.6, 0.3))
	# a crate of empty glass bottles and a bucket of water beside the stall
	Kit.box(root, Vector3(0.45, 0.3, 0.35), Vector3(-1.25, 0.15, 0.7), wood)
	Kit.cyl(root, 0.16, 0.13, 0.3, Vector3(-1.2, 0.15, 0.15), Kit.mat(Color("#3f8f5a"), 0.5), 18)


func _bench(root: Node3D) -> void:
	var wood := Kit.mat(Color("#8a6038"), 0.75)
	Kit.box(root, Vector3(1.8, 0.05, 0.42), SEAT, wood)
	for x in [1.1, 2.7]:
		Kit.box(root, Vector3(0.05, 0.305, 0.32), Vector3(x, 0.1525, SEAT.z), wood)


func _paper(root: Node3D) -> void:
	var n := Node3D.new()
	n.name = "paper"
	root.add_child(n)
	# a Rapat front page held upright: local +z faces the reader (the front page), +y up the page
	var news := Kit.mat(Color("#ece3cc"), 0.95)
	var inkc := Color("#16161a")
	Kit.box(n, Vector3(0.29, 0.41, 0.002), Vector3.ZERO, news)
	Kit.text(n, "रपट", 0.085, Color("#a3150f"), Vector3(0, 0.165, 0.0015), Vector3.ZERO, true, 0.0, Color(0, 0, 0, 0), "body")
	Kit.box(n, Vector3(0.27, 0.004, 0.0006), Vector3(0, 0.125, 0.0014), Kit.mat(inkc, 0.6))
	Kit.text(n, "साप्ताहिक  ·  भोपाल  ·  1982", 0.012, inkc, Vector3(0, 0.115, 0.0015), Vector3.ZERO, false, 0.0,
		Color(0, 0, 0, 0), "body")
	var hl := Kit.text(n, HEADLINE, 0.023, inkc, Vector3(0, 0.083, 0.0015), Vector3.ZERO, true, 0.0, Color(0, 0, 0, 0), "body")
	hl.name = "headline"
	Kit.box(n, Vector3(0.12, 0.09, 0.0006), Vector3(-0.065, 0.015, 0.0013), Kit.mat(Color("#55534c"), 0.8))
	var grey := Kit.mat(Color("#8b867a"), 0.9)
	var r := Kit.rng("chai_paper")
	for col in 4:
		var x := -0.1 + col * 0.068
		var y := -0.04 if col < 2 else 0.06
		while y > -0.19:
			Kit.box(n, Vector3(0.058 * r.randf_range(0.7, 1.0), 0.0035, 0.0005), Vector3(x, y, 0.0013), grey)
			y -= 0.009
	# the back page: columns too
	Kit.box(n, Vector3(0.27, 0.39, 0.0005), Vector3(0, 0, -0.0013), Kit.mat(Color("#cfc6ae"), 0.95))


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var out := _pose(node, g, t, ctx)
	if node.is_inside_tree():          # anchors are world positions
		for k in out:
			out[k] = node.to_global(out[k])
	return out


func _pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	# steam curls up off the kettle
	for i in steam.size():
		var mi := steam[i] as MeshInstance3D
		var age := fmod(t * 0.6 + float(i) / steam.size(), 1.0)
		mi.position = Vector3(-0.45 + 0.05 * sin(t * 2.0 + i), 1.33 + age * 0.55, 0.6 + 0.04 * cos(t * 1.7 + i))
		mi.scale = Vector3.ONE * (0.03 + age * 0.09)
	# the paper: held up, then tossed onto the bench
	var paper := node.get_node("paper") as Node3D
	var k := 0.0
	if p.has("toss"):
		var ts: Dictionary = p["toss"]
		k = clampf((t - float(ts["from"])) / maxf(0.05, float(ts["to"]) - float(ts["from"])), 0.0, 1.0)
	var sway := Vector3(0.004 * sin(t * 1.3), 0.003 * sin(t * 0.9), 0)
	if k <= 0.0:
		paper.position = HOLD + sway
		paper.rotation = Vector3(-0.75, -0.35, 0)                 # front page toward the reader (+z), tipped up, turned out
	else:
		var e := Motion.smooth(k)
		# The page sweeps forward, clear of the reader's lap, before settling on the seat.
		var lift := sin(PI * k)
		var arc := Vector3(0, 0.03 * lift, -0.46 * lift)
		paper.position = HOLD.lerp(REST, e) + arc
		paper.rotation = Vector3(lerpf(-0.75, -PI / 2, e), -0.35 + 0.7 * e, 0.4 * sin(PI * k))
	# his hands on the paper's lower corners until he lets go (40 % into the toss)
	if p.has("reader") and ctx.has("actor"):
		var a = ctx["actor"].call(String(p["reader"]))
		if a != null and a.visible:
			var w := 1.0 - Motion.smooth(clampf((k - 0.3) / 0.25, 0.0, 1.0))
			if w > 0.0:
				var b := paper.global_transform.basis if paper.is_inside_tree() else paper.basis
				var o := paper.global_position if paper.is_inside_tree() else paper.position
				a.aim_hand("l", o + b * Vector3(-0.13, -0.12, 0.0), w)
				a.aim_hand("r", o + b * Vector3(0.13, -0.12, 0.0), w)
	var hl := paper.get_node("headline") as Node3D
	return {"paper": paper.position, "headline": paper.position + paper.basis * hl.position, "bench": SEAT + Vector3(0, 0.025, 0),
			"counter": Vector3(0, 0.9, 0.5), "kettle": Vector3(-0.45, 1.15, 0.6)}
