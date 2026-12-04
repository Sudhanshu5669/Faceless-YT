## The count (line 21; research F21-F22): a Bhopal government office the week after. A clerk's register: the total row
## rolls to the official figure (3,787, Madhya Pradesh government). Beside it, the other counts: loose hand-written
## lists (relief groups, hospitals, the lanes) pile up on the table and the floor, and the tally on the top sheet runs
## on past 16,000.
##
## Local frame: the desk at the origin, its front toward +z (the camera side); the clerk sits behind it at -z.
## params:
##   official: {from, to, value}     the register's total rolls 0 -> value (eased out: lands on the word)
##   others:   {from, to, value}     the hand tally runs 0 -> value, then keeps creeping ("past")
##   piles:    {from, to}            the stacks of lists grow over this span
##   writer:   actor id              his right hand follows the pen
## Anchors: register, total, tally, piles
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const TOP := 0.76
const REG := Vector3(-0.18, TOP + 0.012, 0.05)      # the open register's centre
const SHEET := Vector3(0.42, TOP + 0.03, 0.02)      # the top hand-written sheet
const NPILES := 22

var total: Label3D
var tally: Label3D
var pen: Node3D
var piles: Array = []


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "records"
	_room(root)
	_register(root)
	_lists(root)
	return root


func _room(root: Node3D) -> void:
	var wall := Kit.mat(Color("#b9d3c0"), 0.95)
	var r := Kit.rng("records_room")
	Kit.box(root, Vector3(9, 0.1, 9), Vector3(0, -0.04, 0), Kit.mat(Color("#8c8478"), 0.9))            # cement floor
	Kit.box(root, Vector3(9, 3.4, 0.2), Vector3(0, 1.7, -2.2), wall)                                     # back wall
	Kit.box(root, Vector3(9, 1.1, 0.21), Vector3(0, 0.55, -2.19), Kit.mat(Color("#6f8f7c"), 0.9))        # dado
	Kit.box(root, Vector3(0.2, 3.4, 9), Vector3(-2.6, 1.7, 0), wall)
	Kit.box(root, Vector3(0.2, 3.4, 9), Vector3(2.8, 1.7, 0), wall)
	# a barred window on the left wall, morning light through it
	Kit.box(root, Vector3(0.05, 1.3, 1.2), Vector3(-2.48, 1.9, -0.8), Kit.lit(Color("#f6e2c4"), 1.4))
	for j in 5:
		Kit.box(root, Vector3(0.04, 1.3, 0.025), Vector3(-2.45, 1.9, -1.3 + j * 0.25), Kit.mat(Color("#3a3a38"), 0.6))
	Kit.spot(root, Vector3(-2.3, 2.5, -0.8), Vector3(0.2, TOP, 0.0), Color("#ffe3bd"), 4.0, 6.0, 30.0)
	# a tube light on the back wall and a ceiling fan
	Kit.box(root, Vector3(1.2, 0.05, 0.05), Vector3(0, 2.75, -2.06), Kit.lit(Color("#eef6ff"), 3.0))
	Kit.omni(root, Vector3(0, 2.6, -1.6), Color("#e9f2ff"), 1.0, 6.0, false)
	Kit.cyl(root, 0.15, 0.15, 0.1, Vector3(0, 3.1, 0), Kit.mat(Color("#7a7d80"), 0.5, 0.3), 12)
	for b in 3:
		Kit.box(root, Vector3(0.75, 0.01, 0.1), Vector3(0.4 * cos(b * TAU / 3), 3.06, 0.4 * sin(b * TAU / 3)),
			Kit.mat(Color("#8a8d90"), 0.5, 0.3), Vector3(0, -b * TAU / 3, 0))
	# steel almirahs and shelves of files tied in red tape behind him
	var steel := Kit.mat(Color("#6d7b84"), 0.5, 0.4)
	for ax in [-1.7, 1.7]:
		Kit.box(root, Vector3(0.95, 1.95, 0.5), Vector3(ax, 0.98, -1.85), steel)
		Kit.box(root, Vector3(0.01, 1.8, 0.02), Vector3(ax, 1.0, -1.59), Kit.mat(Color("#40484e"), 0.5))
	for sh in 3:
		Kit.box(root, Vector3(1.6, 0.04, 0.35), Vector3(0, 1.3 + sh * 0.45, -2.0), Kit.mat(Color("#5a3d28"), 0.8))
		var x := -0.75
		while x < 0.7:
			var w := r.randf_range(0.06, 0.12)
			var fc := Color(["#c9b48a", "#b8a070", "#d6c49c", "#a98f62"][r.randi() % 4])
			Kit.box(root, Vector3(w, 0.32, 0.3), Vector3(x + w / 2, 1.3 + sh * 0.45 + 0.18, -2.0), Kit.mat(fc, 0.9))
			Kit.box(root, Vector3(w + 0.005, 0.02, 0.31), Vector3(x + w / 2, 1.3 + sh * 0.45 + 0.2, -2.0), Kit.mat(Color("#b8312f"), 0.7))
			x += w + 0.004
	# the desk: wood, a green baize top, a brass bell, an inkpot, a rubber stamp
	var wood := Kit.mat(Color("#5b3a24"), 0.7)
	Kit.box(root, Vector3(1.7, 0.04, 0.85), Vector3(0, TOP - 0.02, 0), wood)
	Kit.box(root, Vector3(1.5, 0.01, 0.7), Vector3(0, TOP + 0.001, 0), Kit.mat(Color("#2f5d3e"), 0.95))
	for lx in [-0.8, 0.8]:
		Kit.box(root, Vector3(0.4, TOP - 0.04, 0.8), Vector3(lx * 0.85, (TOP - 0.04) / 2, 0), wood)
	Kit.cyl(root, 0.035, 0.05, 0.07, Vector3(-0.68, TOP + 0.035, 0.22), Kit.mat(Color("#b08a3a"), 0.3, 0.8), 14)
	Kit.cyl(root, 0.03, 0.03, 0.05, Vector3(0.12, TOP + 0.025, -0.25), Kit.mat(Color("#1b2a4a"), 0.3), 10)
	Kit.box(root, Vector3(0.05, 0.06, 0.04), Vector3(-0.55, TOP + 0.03, -0.2), wood)
	# his chair
	Kit.box(root, Vector3(0.5, 0.05, 0.5), Vector3(0, 0.46, -0.75), wood)
	Kit.box(root, Vector3(0.5, 0.5, 0.05), Vector3(0, 0.75, -1.0), wood)


func _register(root: Node3D) -> void:
	var n := Node3D.new()
	n.name = "register"
	n.position = REG
	root.add_child(n)
	var paper := Kit.mat(Color("#efe8d6"), 0.95)
	Kit.box(n, Vector3(0.66, 0.02, 0.44), Vector3(0, -0.006, 0), Kit.mat(Color("#7a2a25"), 0.8))      # red cloth binding
	Kit.box(n, Vector3(0.31, 0.012, 0.42), Vector3(-0.162, 0.006, 0), paper)
	Kit.box(n, Vector3(0.31, 0.012, 0.42), Vector3(0.162, 0.006, 0), paper)
	var ink := Kit.mat(Color("#2a3a6a"), 0.6)
	var rule := Kit.mat(Color("#9fb3c8"), 0.9)
	var r := Kit.rng("register_rows")
	for side in [-1.0, 1.0]:
		for j in 16:
			var z := -0.18 + j * 0.022
			Kit.box(n, Vector3(0.28, 0.0005, 0.001), Vector3(side * 0.162, 0.0125, z + 0.011), rule)
			if j < 15:   # a hand-written entry: name, age, lane (bars of ink)
				Kit.box(n, Vector3(r.randf_range(0.09, 0.13), 0.0006, 0.004), Vector3(side * 0.162 - 0.07, 0.0128, z), ink)
				Kit.box(n, Vector3(0.02, 0.0006, 0.004), Vector3(side * 0.162 + 0.03, 0.0128, z), ink)
				Kit.box(n, Vector3(r.randf_range(0.03, 0.06), 0.0006, 0.004), Vector3(side * 0.162 + 0.09, 0.0128, z), ink)
	# the total row on the right page
	Kit.box(n, Vector3(0.28, 0.0006, 0.0015), Vector3(0.162, 0.0129, 0.162), ink)
	Kit.text(n, "योग", 0.026, Color("#2a3a6a"), Vector3(0.07, 0.0132, 0.188), Vector3(-PI / 2, 0, 0), false, 0.0, Color(0, 0, 0, 0), "body")
	total = Kit.text(n, "", 0.04, Color("#1d2c5e"), Vector3(0.22, 0.0132, 0.19), Vector3(-PI / 2, 0, 0), true)
	# the pen
	pen = Node3D.new()
	pen.name = "pen"
	n.add_child(pen)
	Kit.cyl(pen, 0.006, 0.006, 0.13, Vector3(0, 0.065, 0), Kit.mat(Color("#1a1a1a"), 0.3), 10)
	Kit.cyl(pen, 0.0065, 0.0065, 0.012, Vector3(0, 0.1, 0), Kit.mat(Color("#c9a24a"), 0.3, 0.8), 10)


func _lists(root: Node3D) -> void:
	# the top sheet: lined paper in another hand (blue ballpoint), the running tally at its foot
	var s := Node3D.new()
	s.name = "sheet"
	s.position = SHEET
	s.rotation.y = -0.12
	root.add_child(s)
	Kit.box(s, Vector3(0.21, 0.002, 0.3), Vector3.ZERO, Kit.mat(Color("#f4f1e6"), 0.95))
	var blue := Kit.mat(Color("#2546a8"), 0.6)
	var r := Kit.rng("lists")
	for j in 14:
		Kit.box(s, Vector3(r.randf_range(0.1, 0.16), 0.0006, 0.004), Vector3(-0.02, 0.0012, -0.13 + j * 0.017), blue)
	tally = Kit.text(s, "", 0.036, Color("#1f3c9c"), Vector3(0.0, 0.0016, 0.122), Vector3(-PI / 2, 0, 0), true)
	# stacks of loose lists: on the desk's right half, on a bench, on the floor
	var spots := []
	for j in NPILES:
		if j < 6:
			spots.append(Vector3(r.randf_range(0.6, 0.8), TOP, r.randf_range(-0.32, -0.08)))
		else:
			spots.append(Vector3(r.randf_range(0.9, 2.4), 0.0, r.randf_range(-1.4, 1.6)))
	for j in NPILES:
		var pile := Node3D.new()
		pile.position = spots[j]
		pile.rotation.y = r.randf_range(-0.5, 0.5)
		root.add_child(pile)
		var h := r.randf_range(0.12, 0.45) if j >= 6 else r.randf_range(0.04, 0.1)
		# bundles of loose sheets, each a little askew, some yellower, tied with string
		var nb := 6
		for b in nb:
			var tint := Color(["#f1ecdc", "#e9e1c8", "#f4f1e8", "#e2d6b4"][r.randi() % 4])
			Kit.box(pile, Vector3(0.21 + r.randf_range(-0.01, 0.01), 1.0 / nb - 0.004, 0.3), Vector3(r.randf_range(-0.012, 0.012), (b + 0.5) / nb, r.randf_range(-0.012, 0.012)),
				Kit.mat(tint, 0.95), Vector3(0, r.randf_range(-0.12, 0.12), 0))
			Kit.box(pile, Vector3(0.2, 0.002, 0.29), Vector3(0, (b + 1.0) / nb - 0.002, 0), Kit.mat(Color("#b8ae98"), 0.95))   # the seam
		Kit.box(pile, Vector3(0.012, 1.01, 0.305), Vector3(0, 0.5, 0.0), Kit.mat(Color("#a8875a"), 0.9))   # a string tie
		pile.set_meta("h", h)
		pile.set_meta("t", float(j) / NPILES)
		pile.scale = Vector3(1, 0.001, 1)
		piles.append(pile)


static func _fmt(v: int) -> String:
	var s := str(v)
	if v >= 1000:
		s = s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)
	return s


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	if p.has("official"):
		var o: Dictionary = p["official"]
		var k := clampf((t - float(o["from"])) / maxf(0.01, float(o["to"]) - float(o["from"])), 0.0, 1.0)
		var v := int(round(float(o["value"]) * (1.0 - pow(1.0 - k, 3.0))))
		total.text = _fmt(v) if k > 0.0 else ""
		# the pen writes the digits along the total row, then lifts
		var w := clampf(k * 1.15, 0.0, 1.0)
		pen.position = Vector3(0.17 + 0.1 * w + 0.004 * sin(t * 40.0) * (1.0 - w), 0.0 + (0.025 if k >= 1.0 else 0.0), 0.19)
		pen.rotation = Vector3(0.5, 0, -0.45)
		if p.has("writer") and k > 0.0 and k < 1.0:
			var a = ctx["actor"].call(String(p["writer"]))
			if a != null:
				a.aim_hand("r", pen.global_transform * Vector3(0, 0.04, 0), 0.9)
	if p.has("others"):
		var o2: Dictionary = p["others"]
		var k2 := clampf((t - float(o2["from"])) / maxf(0.01, float(o2["to"]) - float(o2["from"])), 0.0, 1.0)
		var v2 := float(o2["value"]) * Motion.smooth(k2)
		if t > float(o2["to"]):
			v2 += (t - float(o2["to"])) * 180.0         # past it, still counting
		tally.text = _fmt(int(v2)) if k2 > 0.0 else ""
	if p.has("piles"):
		var pp: Dictionary = p["piles"]
		var k3 := clampf((t - float(pp["from"])) / maxf(0.01, float(pp["to"]) - float(pp["from"])), 0.0, 1.0)
		for pile in piles:
			var start: float = pile.get_meta("t") * 0.7
			var e := clampf((k3 - start) / 0.3, 0.0, 1.0)
			pile.scale = Vector3(1, maxf(0.001, float(pile.get_meta("h")) * Motion.smooth(e)), 1)
	return {"register": node.to_global(REG), "total": node.to_global(REG + Vector3(0.2, 0, 0.19)),
		"tally": node.to_global(SHEET + Vector3(0, 0, 0.12)), "piles": node.to_global(Vector3(1.4, 0.3, 0.0))}
