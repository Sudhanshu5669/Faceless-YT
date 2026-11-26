## The insert stage: a dark plastered wall and floor under one hard lamp, carrying the episode's cards and symbols:
## calendar pages flying from 1995 to 2026, a question mark built of rifle boxes, a chalkboard with a question
## (the clock running backwards, the calendar leaf turning), and a relief of India with the plane's route.
##
## Local frame: the stage at the origin facing +z (wall z -2.5). BOARD at x +20, MAP at x +40 (the map lies flat,
## north toward -z, 4.4 m north to south).
##
## params (times): years [from, to], qmark (boxes assemble), card1 [from, to], rewind, card2 [from, to], leaves [t...],
## route [from, to], endq (second assembly), gate
## anchors: calendar, qmark, board, map, plane
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const BOARD := Vector3(20.0, 0.0, 0.0)
const MAP := Vector3(40.0, 0.0, 0.0)
const SIZE := 4.4

var C
var _p := {}
var _cal: Node3D
var _year: Label3D
var _pages: Array = []
var _boxes: Array = []
var _qlight: OmniLight3D
var _cards: Array = []
var _hands: Array = []
var _leaf: Node3D
var _leaf_text: Label3D
var _leaf_fly: Node3D
var _dots: Array = []
var _marks: Array = []
var _plane: Node3D
var _path: Array = []
var _shade: Node3D


func _ll(lat: float, lon: float, y: float = 0.1) -> Vector3:
	return MAP + Vector3((lon - 82.5) * SIZE / 29.0, y, -(lat - 22.5) * SIZE / 29.0)


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "insert"))
	var wall = C.tex(C.BG, "red_plaster_weathered", 0.35, Color(0.34, 0.2, 0.18))
	var floor_m = C.tex("incoming/polyhaven_doom/", "dark_wood", 0.5, Color(0.5, 0.34, 0.24))
	for o: Vector3 in [Vector3.ZERO, BOARD]:
		Kit.box(root, Vector3(12, 9, 0.2), o + Vector3(0, 4.5, -2.6), wall)
		Kit.box(root, Vector3(12, 0.1, 9), o + Vector3(0, -0.05, 0.5), floor_m)
		Kit.spot(root, o + Vector3(-1.2, 5.2, 2.6), o + Vector3(0, 1.4, -0.6), "#ffe0b4", 6.0, 10.0, 30.0, true, 2.0)
		Kit.omni(root, o + Vector3(2.4, 2.0, 0.6), "#5a78d0", 1.2, 5.0, false, 0.4)
	# --- the calendar block and its flying pages
	_cal = C.node(root, Vector3(0, 1.75, 0))
	var paper = Kit.mat("#ece6d4", 0.92)
	var red = Kit.mat("#a81a12", 0.6)
	Kit.box(_cal, Vector3(1.3, 1.45, 0.16), Vector3(0, 0, -0.05), paper)
	Kit.box(_cal, Vector3(1.32, 0.34, 0.18), Vector3(0, 0.7, -0.05), red)
	for sx: float in [-0.35, 0.35]:
		var tm := TorusMesh.new()
		tm.inner_radius = 0.07
		tm.outer_radius = 0.1
		C.mesh(_cal, tm, Kit.mat("#c8ccd0", 0.25, 0.9), Vector3(sx, 0.9, 0.0)).rotation.z = PI * 0.5
	Kit.text(_cal, "17 DECEMBER", 0.15, "#f4eee0", Vector3(0, 0.7, 0.045), Vector3.ZERO)
	_year = Kit.text(_cal, "1995", 0.52, "#16120e", Vector3(0, -0.1, 0.04), Vector3.ZERO)
	for k in 26:
		var pg = C.node(root)
		Kit.box(pg, Vector3(1.1, 1.0, 0.008), Vector3.ZERO, paper)
		Kit.box(pg, Vector3(1.12, 0.2, 0.012), Vector3(0, 0.42, 0), red)
		Kit.text(pg, str(1996 + k), 0.36, "#16120e", Vector3(0, -0.08, 0.008), Vector3.ZERO)
		_pages.append(pg)
	# --- the question mark of rifle boxes
	var cells := [[-0.75, 2.75], [-0.4, 3.05], [0.05, 3.15], [0.5, 3.05], [0.82, 2.72], [0.85, 2.3], [0.6, 1.98],
		[0.28, 1.72], [0.05, 1.42], [0.05, 1.06], [0.05, 0.22]]
	for k in cells.size():
		var c = C.ammo_crate(root, Vector3.ZERO, 0.0, false)
		var n: Node3D = c["root"]
		n.scale = Vector3(0.42, 0.95, 0.8)
		_boxes.append({"n": n, "at": Vector3(cells[k][0], cells[k][1], -0.4), "k": k})
	for k in 7:
		C.rifle(root, Vector3(-1.5 + k * 0.5, 0.06, 0.35 + 0.2 * (k % 2)), Vector3(-PI * 0.5, C.h(k, 4) * 2.0 - 1.0, 0), 1.2)
	_shade = C.node(root)
	var big = C.cargo_plane(_shade, {"skin": "#3a4048", "belly": "#20252c"})
	big["gear"].visible = false
	(big["root"] as Node3D).scale = Vector3.ONE * 0.075
	(big["root"] as Node3D).position = Vector3(0, -0.24, 0)
	Kit.omni(_shade, Vector3(0, -0.3, 0.7), "#8ab0ff", 1.2, 2.2, false, 0.4)
	_qlight = Kit.omni(root, Vector3(0.0, 2.0, 0.7), "#ffc070", 0.0, 4.0, false, 1.0)
	# --- the chalkboard with a question, the clock, the calendar leaf
	var o := BOARD
	var slate = Kit.mat("#16261e", 0.9)
	var frame_m = C.tex(C.BG, "weathered_brown_planks", 1.2, Color(0.6, 0.4, 0.25))
	Kit.box(root, Vector3(2.5, 2.0, 0.1), o + Vector3(0, 2.4, -1.0), slate)
	for y: float in [1.37, 3.43]:
		Kit.box(root, Vector3(2.65, 0.1, 0.14), o + Vector3(0, y, -0.98), frame_m)
	for sx: float in [-1.3, 1.3]:
		Kit.box(root, Vector3(0.1, 2.15, 0.14), o + Vector3(sx, 2.4, -0.98), frame_m)
	for sx: float in [-1.0, 1.0]:
		Kit.rod(root, o + Vector3(sx, 0, -1.15), o + Vector3(sx * 0.8, 1.4, -1.05), 0.05, frame_m, 8)
	var words := [["QUESTION 1", "WHO DROPPED\nTHEM?"], ["QUESTION 2", "HOW DID HE\nESCAPE?"]]
	for k in 2:
		var card = C.node(root, o + Vector3(0, 2.4, -0.94))
		Kit.text(card, words[k][0], 0.17, "#ffd860", Vector3(0, 0.62, 0), Vector3.ZERO)
		Kit.box(card, Vector3(1.4, 0.02, 0.004), Vector3(0, 0.42, 0), Kit.mat("#d8d4c4", 0.9))
		Kit.text(card, words[k][1], 0.27, "#eeeade", Vector3(0, -0.06, 0), Vector3.ZERO)
		_cards.append(card)
	var clock := o + Vector3(0.0, 0.85, -0.55)
	Kit.cyl(root, 0.5, 0.5, 0.1, clock, Kit.mat("#b8892e", 0.3, 0.9), 40, Vector3(PI * 0.5, 0, 0))
	Kit.cyl(root, 0.43, 0.43, 0.12, clock, Kit.lit("#f2ead4", 0.45), 40, Vector3(PI * 0.5, 0, 0))
	for k in 12:
		var a := k * TAU / 12.0
		Kit.box(root, Vector3(0.025, 0.08, 0.01), clock + Vector3(sin(a) * 0.35, cos(a) * 0.35, 0.065), Kit.mat("#14120e", 0.6), Vector3(0, 0, -a))
	for k in 2:
		var hand = C.node(root, clock + Vector3(0, 0, 0.075 + k * 0.012))
		var length := 0.32 if k == 0 else 0.21
		Kit.box(hand, Vector3(0.035, length, 0.01), Vector3(0, length * 0.45, 0), Kit.mat("#14100c", 0.5))
		_hands.append(hand)
	_leaf = C.node(root, o + Vector3(0.0, 0.85, -0.5))
	Kit.box(_leaf, Vector3(0.8, 0.86, 0.1), Vector3(0, 0, 0), paper)
	Kit.box(_leaf, Vector3(0.82, 0.22, 0.11), Vector3(0, 0.38, 0), red)
	Kit.text(_leaf, "DEC 1995", 0.1, "#f4eee0", Vector3(0, 0.38, 0.065), Vector3.ZERO)
	_leaf_text = Kit.text(_leaf, "17", 0.44, "#16120e", Vector3(0, -0.1, 0.06), Vector3.ZERO)
	_leaf_fly = C.node(root)
	Kit.box(_leaf_fly, Vector3(0.78, 0.6, 0.008), Vector3.ZERO, paper)
	# --- the map: India (the reveal "india" lies at MAP), the sea under it, the route and the plane
	Kit.box(root, Vector3(22, 0.1, 18), MAP + Vector3(0, -0.09, 0), Kit.mat("#0c2034", 0.35, 0.4))
	for k in 17:
		Kit.box(root, Vector3(22, 0.004, 0.012), MAP + Vector3(0, -0.035, -8.0 + k), Kit.mat("#1c3c58", 0.5))
		Kit.box(root, Vector3(0.012, 0.004, 18), MAP + Vector3(-8.0 + k, -0.035, 0), Kit.mat("#1c3c58", 0.5))
	var way := [[24.9, 67.1], [25.4, 74.0], [25.4, 82.9], [23.35, 86.1], [22.6, 88.4], [16.0, 93.0], [8.2, 98.3], [11.5, 90.0],
		[13.0, 80.3], [16.0, 76.0], [19.1, 72.9]]
	for w: Array in way:
		_path.append(_ll(w[0], w[1], 0.2))
	var total := 0
	for i in _path.size() - 1:
		var a: Vector3 = _path[i]
		var b: Vector3 = _path[i + 1]
		var n := int(a.distance_to(b) / 0.085)
		for k in n:
			var u := float(k) / n
			var dot := Kit.ball(root, 0.024, a.lerp(b, u), Kit.lit("#ffd040", 3.0), 8, Vector3(1, 0.5, 1))
			_dots.append({"n": dot, "s": i + u})
			total += 1
	for m: Array in [[24.9, 67.1, "KARACHI", 0.0, -0.28], [23.35, 86.1, "PURULIA", 3.0, -0.3], [19.1, 72.9, "MUMBAI", 10.0, 0.32],
			[8.2, 98.3, "PHUKET", 6.0, 0.28]]:
		var at := _ll(m[0], m[1], 0.12)
		var mark = C.node(root, at)
		Kit.cyl(mark, 0.075, 0.0, 0.22, Vector3(0, 0.14, 0), Kit.lit("#ff3020", 2.0), 14)
		Kit.ball(mark, 0.08, Vector3(0, 0.27, 0), Kit.lit("#ff3020", 2.0), 12)
		Kit.text(mark, m[2], 0.28, "#ffffff", Vector3(0, 0.16, m[4]), Vector3(-PI * 0.5, 0, 0), true, 1.4, Color(0.02, 0.03, 0.05, 1.0))
		_marks.append({"n": mark, "s": m[3]})
	_plane = C.node(root)
	var tiny = C.cargo_plane(_plane, {})
	tiny["gear"].visible = false
	(tiny["root"] as Node3D).scale = Vector3.ONE * 0.048
	(tiny["root"] as Node3D).position = Vector3(0, -0.15, 0)
	Kit.spot(root, MAP + Vector3(-2.0, 5.5, 2.5), MAP, "#ffe8c4", 4.0, 10.0, 36.0, true, 0.5)
	Kit.omni(root, MAP + Vector3(2.5, 1.5, -1.0), "#4a70d0", 1.0, 5.0, false, 0.2)
	return root


func _along(s: float) -> Vector3:
	var i := clampi(int(floor(s)), 0, _path.size() - 2)
	return (_path[i] as Vector3).lerp(_path[i + 1], clampf(s - i, 0.0, 1.0))


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var years: Array = _p.get("years", [1e9, 1e9])
	var y0 := float(years[0])
	var y1 := float(years[1])
	var cal_on := t < float(_p.get("qmark", 1e9)) - 0.05
	_cal.visible = cal_on
	var k := clampf((t - y0) / maxf(y1 - y0, 0.01), 0.0, 1.0)
	var year := 1995 + int(round(31.0 * Motion.in_out(k)))
	_year.text = str(year)
	_cal.scale = Vector3.ONE * (1.0 + 0.12 * Motion.impact(t - y1, 1.0) if t > y1 else 1.0)
	for i in _pages.size():
		var pg: Node3D = _pages[i]
		var born := y0 + (y1 - y0) * float(i) / _pages.size()
		var age := t - born
		pg.visible = cal_on and i % 2 == 0 and age > 0.0 and age < 0.55
		if pg.visible:
			var side := 1.0 if i % 2 == 0 else -1.0
			pg.position = Vector3(side * (0.45 + age * (3.6 + C.h(i, 1))) * (1.0 if i % 4 == 0 else -1.0), 1.5 + age * (1.0 + C.h(i, 2)) - 3.4 * age * age, 0.1 + age * 0.3)
			pg.rotation = Vector3(age * 4.0, side * age * 2.5, side * age * 5.0)
	var q0 := float(_p.get("qmark", 1e9))
	var q1 := float(_p.get("endq", 1e9))
	var start := q1 if t >= q1 - 0.5 else q0
	var any := t >= start - 0.05
	for b: Dictionary in _boxes:
		var n: Node3D = b["n"]
		n.visible = any
		# a head start, so the boxes are already tumbling in on the first frame of the shot
		var u := clampf((t - start + 0.32 - 0.04 * b["k"]) / 0.45, 0.0, 1.0)
		var e := Motion.out_back(u, 1.4)
		var from: Vector3 = b["at"] + Vector3((C.h(b["k"], 5) - 0.5) * 5.0, 3.5 + C.h(b["k"], 6) * 2.0, 1.0)
		n.position = from.lerp(b["at"], e) + Vector3(0, 0.02 * sin(t * 2.0 + b["k"]), 0)
		n.rotation = Vector3((1.0 - u) * 3.0, 0, (1.0 - u) * 4.0 * (C.h(b["k"], 7) - 0.5))
	_qlight.light_energy = 1.6 * clampf((t - start - 0.4) / 0.4, 0.0, 1.0) if any else 0.0
	var gu := (t - (q1 + 0.15)) / 1.35
	_shade.visible = gu > 0.0 and gu < 1.0
	_shade.position = Vector3(lerpf(-2.6, 2.6, gu), 2.25 + 0.25 * sin(gu * PI), 0.55)
	_shade.rotation = Vector3(0.12, -PI * 0.5, 0.1 - 0.2 * gu)
	var c1: Array = _p.get("card1", [1e9, 1e9])
	var c2: Array = _p.get("card2", [1e9, 1e9])
	var spans := [c1, c2]
	for i in 2:
		var on := t >= float(spans[i][0]) and t < float(spans[i][1])
		(_cards[i] as Node3D).visible = on
		if on:
			(_cards[i] as Node3D).scale = Vector3.ONE * (0.7 + 0.3 * Motion.out_back(clampf((t - float(spans[i][0])) / 0.3, 0.0, 1.0), 2.0))
	var first := t >= float(c1[0]) and t < float(c1[1])
	var second := t >= float(c2[0]) and t < float(c2[1])
	var rw := float(_p.get("rewind", 1e9))
	var spun := Motion.in_out(clampf((t - rw) / 0.9, 0.0, 1.0))
	for i in 2:
		var hand: Node3D = _hands[i]
		hand.visible = first
		hand.rotation.z = -1.0 - i * 1.4 + spun * (TAU * (3.0 if i == 0 else 1.0))
	_leaf.visible = second
	var leaves: Array = _p.get("leaves", [])
	var day := 17
	var fly := -1.0
	for lt in leaves:
		if t >= float(lt):
			day += 1
			fly = t - float(lt)
	_leaf_text.text = str(day)
	_leaf_fly.visible = second and fly >= 0.0 and fly < 0.4
	if _leaf_fly.visible:
		_leaf_fly.position = BOARD + Vector3(fly * 2.4, 0.8 + fly * 1.0 - 5.0 * fly * fly, -0.4 + fly)
		_leaf_fly.rotation = Vector3(fly * 5.0, 0, -fly * 7.0)
	var route: Array = _p.get("route", [1e9, 1e9])
	var r := Motion.smooth(clampf((t - float(route[0])) / maxf(float(route[1]) - float(route[0]), 0.01), 0.0, 1.0))
	var s := r * (_path.size() - 1)
	for d: Dictionary in _dots:
		(d["n"] as Node3D).visible = d["s"] <= s
	for m: Dictionary in _marks:
		var mk: Node3D = m["n"]
		mk.visible = m["s"] <= s + 0.05
		mk.position.y = 0.12 + (0.5 * maxf(0.0, 1.0 - (s - m["s"]) * 2.5) if mk.visible else 0.0)
	var at := _along(s)
	var ahead := _along(minf(s + 0.06, _path.size() - 1.0))
	var dir := ahead - at
	_plane.position = at + Vector3(0, 0.22, 0)
	if dir.length() > 0.001:
		_plane.rotation = Vector3(0, atan2(-dir.x, -dir.z), 0)
	return {"calendar": gt * Vector3(0, 1.75, 0), "qmark": gt * Vector3(0.05, 1.9, -0.4), "board": gt * (BOARD + Vector3(0, 2.0, -0.9)),
		"map": gt * (MAP + Vector3(0, 0.1, 0)), "plane": gt * _plane.position}
