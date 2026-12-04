## Rajkumar Keswani's desk in old Bhopal, 1982 (lines 4-5): the pen sketch of the cloud rolling down a lane, and the
## three issues of his Hindi weekly Rapat landing on the desk.
##
## Local frame: the room is 4.2 x 3.8 m, 3.1 m high, floor at y 0. Keswani sits behind the desk (z -1.2) facing +z;
## the window with its iron grille is behind him in the -z wall (the lane outside, in sun: backlight); the calendar hangs
## beside it (x +1.25). Limewashed walls in pale green with a darker dado, red-oxide floor, a ceiling fan, shelves of
## files tied with red tape, a desk lamp.
##
## The sketch: paper on the desk in front of him (it reads upright from behind his shoulder). Strokes, drawn by the pen
## in order, each over its own time window:
##   params.draw = {"lane": [t0, t1], "plant": [t0, t1], "plume": [t0, t1], "cloud": [t0, t1]}
##   lane: two kerbs converging on the plant, houses on both sides; plant: tank, structure and stack at the end of the
##   lane; plume: from the stack, a short rise that hooks down ("it won't rise"); cloud: loops rolling down the lane
##   toward the viewer ("roll through the streets").
## The issues: params.issues = [t, t, t]: each Rapat issue drops onto the desk (land time), slaps, slides and settles.
## params.writer = actor id: his right hand holds the pen while drawing (IK), head bowed to the page.
## Anchors: paper, pen, desk, window, issues, calendar
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const W := 4.2
const D := 3.8
const H := 3.1
const DESK := Vector3(0.0, 0.0, -0.72)      # desk centre on the floor
const TOP := 0.76
const PAPER := Vector3(-0.12, TOP + 0.002, -0.86)
const PW := 0.30                             # paper: 30 x 21 cm, landscape, long side along x
const PD := 0.21
const HEADLINES := ["बचाइए हुज़ूर, इस शहर को बचाइए", "ज्वालामुखी के मुहाने बैठा भोपाल", "न समझोगे तो आख़िर मिट ही जाओगे"]

var strokes := {}       # name -> {"pts": PackedVector3Array (world-local), "segs": [MeshInstance3D], "len": [cum]}
var ink: StandardMaterial3D


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "desk_room"
	_room(root)
	_furniture(root)
	_outside(root)
	_sketch(root)
	_issues(root)
	return root


# --- the room ------------------------------------------------------------------------------------------------------

func _room(root: Node3D) -> void:
	var wall := Kit.mat(Color("#bcd6c6"), 0.92)
	var dado := Kit.mat(Color("#6e9a86"), 0.85)
	var floor_m := Kit.mat(Color("#8c3b2b"), 0.55, 0.0, 0.6)
	var ceil := Kit.mat(Color("#eef0ea"), 0.95)
	Kit.box(root, Vector3(W, 0.05, D), Vector3(0, -0.025, 0), floor_m)
	Kit.box(root, Vector3(W, 0.05, D), Vector3(0, H + 0.025, 0), ceil)
	# walls: -z wall has the window (x -0.55..0.55, y 1.0..2.2)
	var wx0 := -0.62
	var wx1 := 0.62
	var wy0 := 0.95
	var wy1 := 2.25
	var z := -D / 2
	Kit.box(root, Vector3(wx0 + W / 2, H, 0.12), Vector3((-W / 2 + wx0) / 2, H / 2, z), wall)
	Kit.box(root, Vector3(W / 2 - wx1, H, 0.12), Vector3((W / 2 + wx1) / 2, H / 2, z), wall)
	Kit.box(root, Vector3(wx1 - wx0, wy0, 0.12), Vector3(0, wy0 / 2, z), wall)
	Kit.box(root, Vector3(wx1 - wx0, H - wy1, 0.12), Vector3(0, (H + wy1) / 2, z), wall)
	Kit.box(root, Vector3(W, H, 0.12), Vector3(0, H / 2, D / 2), wall)
	Kit.box(root, Vector3(0.12, H, D), Vector3(-W / 2, H / 2, 0), wall)
	Kit.box(root, Vector3(0.12, H, D), Vector3(W / 2, H / 2, 0), wall)
	for side in [[Vector3(W, 0.9, 0.01), Vector3(0, 0.45, -D / 2 + 0.065)], [Vector3(W, 0.9, 0.01), Vector3(0, 0.45, D / 2 - 0.065)],
			[Vector3(0.01, 0.9, D), Vector3(-W / 2 + 0.065, 0.45, 0)], [Vector3(0.01, 0.9, D), Vector3(W / 2 - 0.065, 0.45, 0)]]:
		Kit.box(root, side[0], side[1], dado)
	# window: teak frame, open shutters, an iron grille of vertical bars
	var teak := Kit.mat(Color("#5a3820"), 0.6)
	var iron := Kit.mat(Color("#2a2d2c"), 0.5, 0.6)
	for x in [wx0, wx1]:
		Kit.box(root, Vector3(0.07, wy1 - wy0, 0.16), Vector3(x, (wy0 + wy1) / 2, z), teak)
	for y in [wy0, wy1]:
		Kit.box(root, Vector3(wx1 - wx0 + 0.07, 0.07, 0.16), Vector3(0, y, z), teak)
	for k in 7:
		var x := lerpf(wx0 + 0.13, wx1 - 0.13, k / 6.0)
		Kit.cyl(root, 0.009, 0.009, wy1 - wy0, Vector3(x, (wy0 + wy1) / 2, z), iron, 8)
	for sgn in [-1.0, 1.0]:
		var sh := Kit.box(root, Vector3(0.6, wy1 - wy0 - 0.06, 0.03), Vector3(sgn * (wx1 + 0.33), (wy0 + wy1) / 2, z + 0.1),
			Kit.mat(Color("#2f6f8f"), 0.7))
		sh.rotation.y = sgn * 0.35
	# ceiling fan
	var fan := Node3D.new()
	fan.name = "fan"
	fan.position = Vector3(0.2, H - 0.45, 0.4)
	root.add_child(fan)
	var fm := Kit.mat(Color("#7d6a4e"), 0.5, 0.4)
	Kit.cyl(root, 0.015, 0.015, 0.4, Vector3(0.2, H - 0.22, 0.4), fm, 8)
	Kit.cyl(fan, 0.09, 0.11, 0.12, Vector3.ZERO, fm, 20)
	for a in 3:
		var b := Kit.box(fan, Vector3(0.55, 0.008, 0.11), Vector3(0.36, -0.02, 0).rotated(Vector3.UP, a * TAU / 3), fm)
		b.rotation.y = a * TAU / 3
	# tube light on the side wall, off by day
	Kit.box(root, Vector3(0.04, 0.04, 1.2), Vector3(-W / 2 + 0.1, 2.5, 0.3), Kit.mat(Color("#f0f0ea"), 0.4))


func _furniture(root: Node3D) -> void:
	var wood := Kit.mat(Color("#6b4426"), 0.55)
	var dark := Kit.mat(Color("#3e2716"), 0.6)
	# desk: top, two pedestals with drawers, a green baize-ish writing pad
	Kit.box(root, Vector3(1.4, 0.04, 0.75), DESK + Vector3(0, TOP - 0.02, 0), wood)
	for sx in [-0.5, 0.5]:
		Kit.box(root, Vector3(0.38, TOP - 0.04, 0.7), DESK + Vector3(sx, (TOP - 0.04) / 2, 0), dark)
		for k in 3:
			Kit.box(root, Vector3(0.3, 0.005, 0.02), DESK + Vector3(sx, 0.18 + k * 0.2, 0.36), Kit.mat(Color("#b08a3c"), 0.4, 0.7))
	Kit.box(root, Vector3(0.62, 0.004, 0.42), PAPER + Vector3(0.02, -0.003, 0.02), Kit.mat(Color("#2e5a3e"), 0.85))
	# chair behind it
	var ch := DESK + Vector3(-0.05, 0, -0.55)
	Kit.box(root, Vector3(0.46, 0.05, 0.44), ch + Vector3(0, 0.45, 0), wood)
	for lx in [-0.2, 0.2]:
		for lz in [-0.19, 0.19]:
			Kit.box(root, Vector3(0.04, 0.45, 0.04), ch + Vector3(lx, 0.225, lz), dark)
	Kit.box(root, Vector3(0.46, 0.5, 0.04), ch + Vector3(0, 0.75, -0.2), wood)
	# desk lamp (left of the page, warm), files, an inkpot, a glass of tea, a stack of manuals
	var lamp := Node3D.new()
	lamp.position = DESK + Vector3(0.48, TOP, -0.05)
	root.add_child(lamp)
	var green := Kit.mat(Color("#2f5d46"), 0.4, 0.5)
	Kit.cyl(lamp, 0.08, 0.09, 0.03, Vector3(0, 0.015, 0), green, 20)
	Kit.rod(lamp, Vector3(0, 0.03, 0), Vector3(-0.04, 0.36, 0.0), 0.01, Kit.mat(Color("#b8a46a"), 0.3, 0.8))
	var shade := Kit.cyl(lamp, 0.035, 0.11, 0.12, Vector3(-0.12, 0.38, 0.0), green, 20)
	shade.rotation.z = 0.6
	Kit.omni(lamp, Vector3(-0.2, 0.3, 0.0), Color("#ffcf8a"), 0.8, 2.2, true)
	var ppr := Kit.mat(Color("#e9e1cb"), 0.9)
	var r := Kit.rng("desk")
	for k in 4:          # the fired workers' manuals and reports, a pile at his right
		var bk := Kit.box(root, Vector3(0.24, 0.03, 0.31), DESK + Vector3(-0.52, TOP + 0.015 + k * 0.032, -0.05),
			Kit.mat(Color.from_hsv(r.randf_range(0.0, 0.12), 0.45, r.randf_range(0.35, 0.6)), 0.8))
		bk.rotation.y = r.randf_range(-0.15, 0.15)
	Kit.cyl(root, 0.025, 0.028, 0.05, DESK + Vector3(0.22, TOP + 0.025, -0.2), Kit.mat(Color("#1d2433"), 0.2, 0.1), 16)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.85, 0.9, 0.9, 0.35)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.05
	Kit.cyl(root, 0.03, 0.025, 0.09, DESK + Vector3(0.3, TOP + 0.045, 0.12), glass, 16)
	Kit.cyl(root, 0.027, 0.023, 0.06, DESK + Vector3(0.3, TOP + 0.03, 0.12), Kit.mat(Color("#9a5a22"), 0.2), 16)
	# shelves of files tied with red tape on the right wall
	for sy in [0.9, 1.45, 2.0]:
		Kit.box(root, Vector3(0.32, 0.03, 1.4), Vector3(W / 2 - 0.2, sy, -0.4), wood)
		var zf := -1.05
		while zf < 0.25:
			var th := r.randf_range(0.05, 0.12)
			var fh := r.randf_range(0.3, 0.42)
			Kit.box(root, Vector3(0.26, fh, th), Vector3(W / 2 - 0.2, sy + 0.015 + fh / 2, zf + th / 2),
				Kit.mat(Color.from_hsv(r.randf_range(0.05, 0.13), r.randf_range(0.2, 0.5), r.randf_range(0.55, 0.85)), 0.9))
			Kit.box(root, Vector3(0.265, 0.012, th + 0.004), Vector3(W / 2 - 0.2, sy + 0.015 + fh * 0.55, zf + th / 2),
				Kit.mat(Color("#b3201a"), 0.7))
			zf += th + 0.01
	# a pile of newspapers on the floor by the shelf, a steel trunk
	for k in 6:
		var np := Kit.box(root, Vector3(0.42, 0.012, 0.3), Vector3(W / 2 - 0.45, 0.006 + k * 0.013, 0.75), ppr)
		np.rotation.y = r.randf_range(-0.25, 0.25)
	Kit.box(root, Vector3(0.8, 0.4, 0.45), Vector3(-W / 2 + 0.5, 0.2, -1.4), Kit.mat(Color("#3b4f6b"), 0.5, 0.5))


func _outside(root: Node3D) -> void:
	## The lane outside the window, in full sun: house fronts across the lane, a balcony, a neem.
	var o := Node3D.new()
	o.name = "outside"
	o.position = Vector3(0, 0, -D / 2)
	root.add_child(o)
	Kit.box(o, Vector3(30, 0.1, 12), Vector3(0, -1.0, -6), Kit.mat(Color("#b8a58a"), 0.95))
	var cols := ["#e7c46a", "#e58f7a", "#9fc6d9", "#f1e6c8", "#c9a3d6", "#a9d39a"]
	var r := Kit.rng("lane82")
	var x := -12.0
	var k := 0
	while x < 12.0:
		var w := r.randf_range(3.0, 4.6)
		var h := r.randf_range(5.0, 9.0)
		var m := Kit.mat(Color(cols[k % cols.size()]), 0.9)
		Kit.box(o, Vector3(w, h, 3), Vector3(x + w / 2, -1.0 + h / 2, -6.5), m)
		for wy in [1.6, 4.4]:
			if wy + 1.0 < h:
				Kit.box(o, Vector3(0.8, 1.1, 0.05), Vector3(x + w * 0.35, -1.0 + wy + 0.55, -4.98), Kit.mat(Color("#3b2a1c"), 0.6))
				Kit.box(o, Vector3(1.2, 0.08, 0.5), Vector3(x + w * 0.35, -1.0 + wy + 1.2, -4.8), Kit.mat(Color("#d8d2c4"), 0.8))
		if r.randf() < 0.5:
			Kit.box(o, Vector3(w * 0.7, 0.1, 0.9), Vector3(x + w / 2, -1.0 + 3.2, -4.6), Kit.mat(Color("#6b4426"), 0.7))
		x += w
		k += 1
	# wires across the lane, a neem crown in the corner
	for j in 3:
		Kit.rod(o, Vector3(-10, 3.6 + j * 0.3, -4.0 - j), Vector3(10, 3.3 + j * 0.35, -3.5 - j), 0.012, Kit.mat(Color("#1b1b1b"), 0.6))
	var leaf := Kit.mat(Color("#4f7d36"), 0.85)
	for j in 9:
		Kit.ball(o, r.randf_range(0.8, 1.3), Vector3(2.8 + r.randf_range(-1.2, 1.2), 2.6 + r.randf_range(-0.6, 0.8), -2.6 + r.randf_range(-0.8, 0.5)), leaf, 12)


# --- the sketch ------------------------------------------------------------------------------------------------------

func _p(u: float, v: float) -> Vector3:
	## paper coordinates (u right, v up the page, both -1..1 across the sheet) -> room position; the page faces the
	## writer, so "up the page" is +z... away from him is -z? He sits at -z facing +z: the top of the page is toward +z.
	return PAPER + Vector3(u * PW * 0.46, 0.0015, -v * PD * 0.46)   # drawn to read from the front (camera at +z)


func _sketch(root: Node3D) -> void:
	var paper := Kit.box(root, Vector3(PW, 0.0015, PD), PAPER, Kit.mat(Color("#f3eee0"), 0.95))
	paper.name = "paper"
	ink = Kit.mat(Color("#0f1430"), 0.5)
	# the lane: kerbs converging toward the vanishing point near the top, house outlines on both sides
	var vp := Vector2(0.05, 0.55)
	var lane: Array = []
	lane.append([Vector2(-0.95, -0.95), vp])
	lane.append([Vector2(0.95, -0.95), vp])
	for sgn in [-1.0, 1.0]:
		var k := 0.0
		for j in 4:
			var a := 0.12 + j * 0.2
			var b := a + 0.16
			var p0 := Vector2(lerpf(sgn * 0.95, vp.x, a), lerpf(-0.95, vp.y, a))
			var p1 := Vector2(lerpf(sgn * 0.95, vp.x, b), lerpf(-0.95, vp.y, b))
			var hh := 0.55 * (1.0 - a)
			lane.append([p0, p0 + Vector2(0, hh), p1 + Vector2(0, hh * 0.85), p1])
			k += 1
	strokes["lane"] = _strokes(root, lane)
	# the plant at the end of the lane: a long tank, a structure, the stack
	var plant: Array = []
	plant.append([Vector2(-0.2, 0.55), Vector2(-0.2, 0.68), Vector2(0.18, 0.68), Vector2(0.18, 0.55)])
	plant.append([Vector2(0.22, 0.55), Vector2(0.22, 0.75), Vector2(0.34, 0.75), Vector2(0.34, 0.55)])
	plant.append([Vector2(-0.33, 0.55), Vector2(-0.33, 0.95)])
	plant.append([Vector2(-0.3, 0.55), Vector2(-0.3, 0.95)])
	strokes["plant"] = _strokes(root, plant)
	# the plume: up from the stack, hooking over and down
	var plume: Array = [[]]
	for i in 15:
		var a := float(i) / 14.0 * PI * 1.25
		plume[0].append(Vector2(-0.315 + 0.12 * (1.0 - cos(a)), 0.95 + 0.07 * sin(a) - 0.12 * pow(float(i) / 14.0, 2.0)))
	strokes["plume"] = _strokes(root, plume)
	# the cloud: loops (a trochoid) rolling from the plant down the lane toward the bottom, widening as it comes
	var cloud: Array = [[]]
	var n := 120
	for i in n:
		var k := float(i) / (n - 1)
		var c := Vector2(lerpf(-0.1, 0.0, k), lerpf(0.5, -0.8, k))
		var rr := lerpf(0.04, 0.2, k)
		var a := k * TAU * 7.0
		cloud[0].append(c + Vector2(cos(a) * rr * 1.6, sin(a) * rr * 0.7))
	strokes["cloud"] = _strokes(root, cloud)
	# the pen
	var pen := Node3D.new()
	pen.name = "pen"
	root.add_child(pen)
	var body := Kit.mat(Color("#121418"), 0.25, 0.3)
	var gold := Kit.mat(Color("#c9a24a"), 0.3, 0.9)
	# the pen's local +y runs from the nib up to the cap end
	Kit.cyl(pen, 0.0015, 0.004, 0.018, Vector3(0, 0.009, 0), gold, 10)
	Kit.cyl(pen, 0.0055, 0.0055, 0.12, Vector3(0, 0.078, 0), body, 14)
	Kit.cyl(pen, 0.006, 0.006, 0.006, Vector3(0, 0.04, 0), gold, 14)
	Kit.box(pen, Vector3(0.002, 0.045, 0.003), Vector3(0, 0.115, 0.006), gold)


func _strokes(root: Node3D, lines: Array) -> Dictionary:
	var pts: Array = []
	var segs: Array = []
	var cum: Array = [0.0]
	for line in lines:
		for i in range(1, line.size()):
			var a: Vector3 = _p(line[i - 1].x, line[i - 1].y)
			var b: Vector3 = _p(line[i].x, line[i].y)
			var mi := Kit.box(root, Vector3(0.0017, 0.0004, 1.0), Vector3.ZERO, ink)
			mi.visible = false
			segs.append(mi)
			pts.append([a, b])
			cum.append(float(cum[-1]) + a.distance_to(b))
	return {"pts": pts, "segs": segs, "cum": cum}


func _draw(s: Dictionary, k: float) -> Vector3:
	## shows the stroke up to fraction k of its length; returns the pen point
	var total := float(s["cum"][-1])
	var at := k * total
	var tip: Vector3 = (s["pts"][0][0] as Vector3) if s["pts"].size() > 0 else PAPER
	for i in s["segs"].size():
		var mi := s["segs"][i] as MeshInstance3D
		var c0 := float(s["cum"][i])
		var c1 := float(s["cum"][i + 1])
		var a: Vector3 = s["pts"][i][0]
		var b: Vector3 = s["pts"][i][1]
		if at <= c0:
			mi.visible = false
			continue
		var f := clampf((at - c0) / maxf(c1 - c0, 1e-6), 0.0, 1.0)
		var e := a.lerp(b, f)
		var d := e - a
		mi.visible = d.length() > 1e-5
		if mi.visible:
			var bl := Basis.looking_at(d.normalized(), Vector3.UP)
			mi.basis = Basis(bl.x, bl.y, bl.z * d.length())      # stretch along the stroke itself (not world z)
			mi.position = (a + e) * 0.5
		tip = e
	return tip


# --- the issues ---------------------------------------------------------------------------------------------------

func _issues(root: Node3D) -> void:
	for i in 3:
		var n := Node3D.new()
		n.name = "issue_%d" % i
		n.visible = false
		root.add_child(n)
		_issue(n, HEADLINES[i], i)


static func _issue(n: Node3D, headline: String, seed: int) -> void:
	## A Rapat front page, 29 x 41 cm, lying flat (local +z = the top of the page)
	var news := Kit.mat(Color("#ece3cc"), 0.95)
	var inkc := Color("#16161a")
	Kit.box(n, Vector3(0.29, 0.002, 0.41), Vector3.ZERO, news)
	var up := Vector3(-PI / 2, 0, 0)
	Kit.box(n, Vector3(0.27, 0.0006, 0.004), Vector3(0, 0.0014, 0.125), Kit.mat(inkc, 0.6))
	Kit.text(n, "रपट", 0.085, Color("#a3150f"), Vector3(0, 0.0015, 0.165), up, true, 0.0, Color(0, 0, 0, 0), "body")
	Kit.text(n, "साप्ताहिक  ·  भोपाल  ·  1982", 0.012, inkc, Vector3(0, 0.0015, 0.115), up, false, 0.0, Color(0, 0, 0, 0), "body")
	Kit.text(n, headline, 0.026, inkc, Vector3(0, 0.0015, 0.085), up, true, 0.0, Color(0, 0, 0, 0), "body")
	# a photo box and body columns (grey bars)
	Kit.box(n, Vector3(0.12, 0.0006, 0.09), Vector3(-0.065, 0.0013, 0.015), Kit.mat(Color("#55534c"), 0.8))
	var grey := Kit.mat(Color("#8b867a"), 0.9)
	var r := Kit.rng("issue", seed)
	for col in 4:
		var x := -0.1 + col * 0.068
		var z0 := 0.06 if col < 2 else 0.065
		var zz := z0
		if col < 2:
			zz = -0.04
		while zz > -0.19:
			Kit.box(n, Vector3(0.058 * r.randf_range(0.7, 1.0), 0.0005, 0.0035), Vector3(x, 0.0013, zz), grey)
			zz -= 0.009


# --- pose ------------------------------------------------------------------------------------------------------------

func _span(p: Dictionary, k: String, t: float) -> float:
	var s = p.get("draw", {}).get(k, null)
	if s == null:
		return 1.0
	return clampf((t - float(s[0])) / maxf(0.01, float(s[1]) - float(s[0])), 0.0, 1.0)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var out := _pose(node, g, t, ctx)
	if node.is_inside_tree():          # anchors are world positions
		for k in out:
			out[k] = node.to_global(out[k])
	return out


func _pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	(node.get_node("fan") as Node3D).rotation.y = t * 9.0
	# draw: strokes in order; the pen follows the active one, lifts between them
	var tip := _p(0.6, -0.6) + Vector3(0, 0.03, 0)
	var drawing := false
	for k in ["lane", "plant", "plume", "cloud"]:
		var f := _span(p, k, t)
		var e := _draw(strokes[k], f)
		var s = p.get("draw", {}).get(k, null)
		if s != null and t >= float(s[0]) - 0.12:
			tip = e
			drawing = t < float(s[1])
	var pen := node.get_node("pen") as Node3D
	var lift := 0.0 if drawing else 0.012
	var lean := Vector3(-0.35, 0.82, -0.45).normalized()     # leans back toward the writer's right hand
	pen.position = tip + Vector3(0, lift, 0)
	pen.basis = Basis(Quaternion(Vector3.UP, lean))
	# the writer's hand on the pen, head bowed to the page
	var hold := Vector3.ZERO
	if p.has("writer") and ctx.has("actor"):
		var a = ctx["actor"].call(String(p["writer"]))
		if a != null and a.visible:
			var w := 1.0
			if p.has("write_until"):
				w = 1.0 - Motion.smooth(clampf((t - float(p["write_until"])) / 0.35, 0.0, 1.0))
			if w > 0.0:
				a.aim_hand("r", pen.position + lean * 0.05, w)
	# issues: each falls from 0.35 m with a tumble, slaps, slides a little and settles; stacked fanned
	var lands: Array = p.get("issues", [])
	for i in 3:
		var n := node.get_node("issue_%d" % i) as Node3D
		if i >= lands.size():
			n.visible = false
			continue
		var tl := float(lands[i])
		var rest := DESK + Vector3(0.06 + i * 0.05, TOP + 0.003 + i * 0.0025, 0.05 - i * 0.03)
		var yaw := 0.12 - i * 0.16
		var a2 := t - tl
		n.visible = a2 > -0.32
		if not n.visible:
			continue
		if a2 < 0.0:
			var k := 1.0 + a2 / 0.32                       # 0 at the top of the fall, 1 at contact
			n.position = rest + Vector3(0.05 * (1.0 - k), 0.35 * (1.0 - k * k), -0.08 * (1.0 - k))
			n.rotation = Vector3(0.35 * (1.0 - k), yaw + 0.5 * (1.0 - k), -0.25 * (1.0 - k))
		else:
			var sl := Motion.smooth(clampf(a2 / 0.25, 0.0, 1.0))
			n.position = rest + Vector3(-0.015 * (1.0 - sl), 0, 0.02 * (1.0 - sl))
			n.rotation = Vector3(0, yaw, 0)
	return {"paper": PAPER, "pen": pen.position, "desk": DESK + Vector3(0, TOP, 0), "window": Vector3(0, 1.6, -D / 2),
			"issues": DESK + Vector3(0.1, TOP, 0.0), "calendar": Vector3(1.25, 1.7, -D / 2 + 0.07)}
