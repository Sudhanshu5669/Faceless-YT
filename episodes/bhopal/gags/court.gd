## 7 June 2010, the Chief Judicial Magistrate's court, Bhopal (lines 24-25; research A4): seven former officials of
## Union Carbide India convicted of death by negligence, two years each, out on bail the same day.
## Two places in one frame of reference:
##   the courtroom at the origin: the bench (judge's dais) at -z, the accused stand in a row in front of it (ACCUSED),
##     high ceiling, long-rod fans, tube lights, files in red cloth, lawyers' tables, benches packed behind;
##   the court steps at STEPS (+60 x): an old stone building with arches, steps down to the road, press and cameras
##     (flashes), police, people of Bhopal behind a rope with placards (no words: we do not invent slogans).
## params:
##   order: {from, to}       the judge's pen signs the order sheet (seven rows, "2 years" each)
##   flashes: [from, to]     press camera flashes pop on the steps
##   writer: actor id        his right hand holds the pen
## Anchors: bench, accused, order, steps, door
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const DAIS_Y := 0.6
const BENCH := Vector3(0, DAIS_Y, -4.2)       # the judge's table on the dais
const ORDER := Vector3(0.12, DAIS_Y + 0.812, -4.5)
const STEPS := Vector3(60, 0, 0)
const NSTEP := 6
const STEP_H := 0.17
const STEP_D := 0.42

var fans: Array = []
var pen: Node3D
var flashes: Array = []
var signed: Array = []


static func accused(i: int) -> Vector3:
	return Vector3(-2.1 + i * 0.7, 0, -2.0)


static func top_of_steps() -> float:
	return NSTEP * STEP_H


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "court"
	_room(root)
	_steps(root)
	return root


func _room(root: Node3D) -> void:
	var r := Kit.rng("court_room")
	var wall := Kit.mat(Color("#e6dcc6"), 0.95)
	Kit.box(root, Vector3(14, 0.1, 16), Vector3(0, -0.04, 1.0), Kit.mat(Color("#8a7f70"), 0.85))          # stone floor
	Kit.box(root, Vector3(14, 6.5, 0.3), Vector3(0, 3.25, -6.0), wall)
	Kit.box(root, Vector3(14, 1.3, 0.32), Vector3(0, 0.65, -5.98), Kit.mat(Color("#5b3a26"), 0.7))
	for sx in [-7.0, 7.0]:
		Kit.box(root, Vector3(0.3, 6.5, 16), Vector3(sx, 3.25, 1.0), wall)
		Kit.box(root, Vector3(0.32, 1.3, 16), Vector3(sx, 0.65, 1.0), Kit.mat(Color("#5b3a26"), 0.7))
		for wz in [-3.0, 1.0, 5.0]:     # tall arched windows with green shutters, summer light through them
			Kit.box(root, Vector3(0.34, 2.6, 1.2), Vector3(sx, 3.2, wz), Kit.lit(Color("#fff1d6"), 1.3))
			Kit.box(root, Vector3(0.36, 2.6, 0.35), Vector3(sx, 3.2, wz - 0.78), Kit.mat(Color("#3f6b4a"), 0.8))
			Kit.box(root, Vector3(0.36, 2.6, 0.35), Vector3(sx, 3.2, wz + 0.78), Kit.mat(Color("#3f6b4a"), 0.8))
	Kit.spot(root, Vector3(-6.5, 4.3, 1.0), Vector3(-1.0, 0.0, -1.5), Color("#fff0d0"), 5.0, 14.0, 22.0)
	Kit.box(root, Vector3(14, 0.3, 16), Vector3(0, 6.5, 1.0), Kit.mat(Color("#ece6d8"), 0.95))
	# long-rod ceiling fans and tube lights
	var grey := Kit.mat(Color("#7d8084"), 0.5, 0.3)
	for fp in [Vector3(-3, 0, -2), Vector3(3, 0, -2), Vector3(-3, 0, 3), Vector3(3, 0, 3)]:
		Kit.cyl(root, 0.015, 0.015, 2.0, fp + Vector3(0, 5.4, 0), grey, 6)
		var f := Node3D.new()
		f.position = fp + Vector3(0, 4.35, 0)
		root.add_child(f)
		Kit.cyl(f, 0.14, 0.14, 0.1, Vector3.ZERO, grey, 12)
		for b in 3:
			Kit.box(f, Vector3(0.6, 0.01, 0.1), Vector3(0.38 * cos(b * TAU / 3), 0, 0.38 * sin(b * TAU / 3)), grey, Vector3(0, -b * TAU / 3, 0))
		fans.append(f)
	for tz in [-4.0, 0.0, 4.0]:
		for tx in [-4.5, 4.5]:
			Kit.box(root, Vector3(1.2, 0.05, 0.06), Vector3(tx, 4.8, tz), Kit.lit(Color("#eef6ff"), 3.0))
	Kit.omni(root, Vector3(0, 4.5, -1.0), Color("#eef4ff"), 1.4, 12.0, false)
	Kit.omni(root, Vector3(0, 4.5, 4.0), Color("#eef4ff"), 1.0, 12.0, false)
	# the dais and the bench: dark wood, a high-backed chair, a clock and a calendar on the wall above
	var wood := Kit.mat(Color("#4a2c1a"), 0.6)
	Kit.box(root, Vector3(6, DAIS_Y, 2.6), Vector3(0, DAIS_Y / 2, -4.6), Kit.mat(Color("#5b3a26"), 0.7))
	Kit.box(root, Vector3(3.4, 0.78, 0.9), Vector3(0, DAIS_Y + 0.39, -4.2), wood)
	Kit.box(root, Vector3(3.5, 0.04, 1.0), Vector3(0, DAIS_Y + 0.78, -4.2), Kit.mat(Color("#2e5a3c"), 0.9))
	Kit.box(root, Vector3(0.7, 1.6, 0.12), Vector3(0, DAIS_Y + 0.8, -5.35), Kit.mat(Color("#7a1a24"), 0.9))     # chair back
	Kit.box(root, Vector3(0.6, 0.06, 0.55), Vector3(0, DAIS_Y + 0.48, -5.0), wood)
	var clk := Node3D.new()
	clk.position = Vector3(-2.2, 3.8, -5.83)
	root.add_child(clk)
	Kit.cyl(clk, 0.32, 0.32, 0.06, Vector3.ZERO, Kit.mat(Color("#f4f0e6"), 0.6), 24, Vector3(PI / 2, 0, 0))
	Kit.box(clk, Vector3(0.025, 0.2, 0.01), Vector3(0.05, 0.06, 0.04), Kit.mat(Color("#111111"), 0.5), Vector3(0, 0, -0.9))
	Kit.box(clk, Vector3(0.02, 0.26, 0.01), Vector3(0, 0.1, 0.05), Kit.mat(Color("#111111"), 0.5), Vector3(0, 0, 0.1))
	# files tied in red cloth on the bench and the clerks' table; a steel almirah, benches for the public
	for j in 7:
		Kit.box(root, Vector3(0.36, 0.06 + 0.02 * (j % 3), 0.26), Vector3(-1.5 + j * 0.12, DAIS_Y + 0.83 + j * 0.0, -4.35 - 0.05 * (j % 2)),
			Kit.mat(Color("#b8312f") if j % 2 else Color("#d6c49c"), 0.9), Vector3(0, r.randf_range(-0.2, 0.2), 0))
	Kit.box(root, Vector3(2.6, 0.76, 0.8), Vector3(-2.4, 0.38, -0.2), wood)        # the lawyers' tables
	Kit.box(root, Vector3(2.6, 0.76, 0.8), Vector3(2.4, 0.38, -0.2), wood)
	for j in 10:
		Kit.box(root, Vector3(0.3, 0.12, 0.24), Vector3(-3.4 + j * 0.25 + (1.4 if j >= 5 else 0.0), 0.82, -0.2), Kit.mat(Color("#d6c49c"), 0.9))
	for row in 4:
		for sx in [-2.8, 2.8]:
			Kit.box(root, Vector3(4.0, 0.08, 0.4), Vector3(sx, 0.45, 1.6 + row * 1.0), wood)
			Kit.box(root, Vector3(4.0, 0.5, 0.06), Vector3(sx, 0.75, 1.82 + row * 1.0), wood)
	Kit.box(root, Vector3(1.0, 2.0, 0.5), Vector3(5.6, 1.0, -5.5), Kit.mat(Color("#6d7b84"), 0.5, 0.4))
	# the order sheet the judge signs: seven rows, one per accused, each ending "2 years"
	var o := Node3D.new()
	o.name = "order"
	o.position = ORDER
	root.add_child(o)
	Kit.box(o, Vector3(0.21, 0.002, 0.3), Vector3.ZERO, Kit.mat(Color("#f6f3ea"), 0.95))
	Kit.text(o, "ORDER", 0.022, Color("#1a1a1a"), Vector3(0, 0.0015, -0.125), Vector3(-PI / 2, 0, 0), true)
	var ink := Kit.mat(Color("#222222"), 0.6)
	for j in 7:
		var z := -0.09 + j * 0.03
		Kit.box(o, Vector3(0.1, 0.0006, 0.004), Vector3(-0.045, 0.0012, z), ink)
		var tl := Kit.text(o, "2 years", 0.016, Color("#1a1a1a"), Vector3(0.06, 0.0015, z), Vector3(-PI / 2, 0, 0), false)
		tl.visible = false
		signed.append(tl)
	pen = Node3D.new()
	o.add_child(pen)
	Kit.cyl(pen, 0.006, 0.006, 0.13, Vector3(0, 0.065, 0), Kit.mat(Color("#1a1a1a"), 0.3), 10)


func _steps(root: Node3D) -> void:
	var s := Node3D.new()
	s.name = "steps"
	s.position = STEPS
	root.add_child(s)
	var stone := Kit.mat(Color("#c9b9a1"), 0.9)
	var red := Kit.mat(Color("#a2533a"), 0.85)
	Kit.box(s, Vector3(60, 0.1, 50), Vector3(0, -0.04, 10), Kit.mat(Color("#6f6a62"), 0.9))       # the forecourt
	# the building: red sandstone and cream plaster, a row of arches over a verandah, the main door at the top
	var top := top_of_steps()
	Kit.box(s, Vector3(26, 9, 6), Vector3(0, 4.5, -7.0), Kit.mat(Color("#e9dcc0"), 0.9))
	Kit.box(s, Vector3(26, top, 3.0), Vector3(0, top / 2, -2.6), stone)
	for k in 9:
		var ax := -10.0 + k * 2.5
		Kit.box(s, Vector3(0.6, 3.4, 0.6), Vector3(ax, top + 1.7, -1.4), red)            # pillars
		Kit.cyl(s, 0.95, 0.95, 0.5, Vector3(ax + 1.25, top + 3.4, -1.4), red, 16, Vector3(PI / 2, 0, 0))   # arch heads
	Kit.box(s, Vector3(26, 0.7, 0.7), Vector3(0, top + 3.75, -1.4), red)
	Kit.box(s, Vector3(26, 0.4, 4.0), Vector3(0, top + 4.3, -3.0), Kit.mat(Color("#d9cbb0"), 0.9))
	Kit.box(s, Vector3(2.2, 2.9, 0.1), Vector3(0, top + 1.45, -4.05), Kit.mat(Color("#2c1c12"), 0.7))      # the door, dark inside
	for k in NSTEP:
		Kit.box(s, Vector3(9, STEP_H * (k + 1), STEP_D), Vector3(0, STEP_H * (k + 1) / 2.0, -1.1 + (NSTEP - 1 - k) * STEP_D + 0.0), stone)
	# a rope barrier with the press in front and the people behind
	var steel := Kit.mat(Color("#8a8d90"), 0.4, 0.6)
	for k in 7:
		Kit.cyl(s, 0.04, 0.05, 1.0, Vector3(-6.0 + k * 2.0, 0.5, 6.4), steel, 8)
		if k < 6:
			Kit.rod(s, Vector3(-6.0 + k * 2.0, 0.92, 6.4), Vector3(-4.0 + k * 2.0, 0.92, 6.4), 0.015, Kit.mat(Color("#b8312f"), 0.8))
	# TV cameras on tripods and their lights
	for k in 3:
		var cx := -3.6 + k * 3.4
		var tp := Vector3(cx, 0, 4.6)
		for a in 3:
			var ang := a * TAU / 3
			Kit.rod(s, tp + Vector3(0, 1.3, 0), tp + Vector3(0.45 * cos(ang), 0, 0.45 * sin(ang)), 0.015, steel)
		Kit.box(s, Vector3(0.22, 0.26, 0.5), tp + Vector3(0, 1.45, 0), Kit.mat(Color("#1d1f22"), 0.4), Vector3(0, PI + 0.2 * (k - 1), 0))
	# placards held up behind the rope: plain boards and photos of the dead (no slogans)
	var r := Kit.rng("placards")
	for k in 9:
		var px := -6.0 + k * 1.5 + r.randf_range(-0.3, 0.3)
		Kit.cyl(s, 0.015, 0.015, 1.0, Vector3(px, 2.0, 7.4), Kit.mat(Color("#6e4a2a"), 0.8), 6)
		var pc := Color(["#f4f1e6", "#f2d24a", "#f4f1e6", "#e8e0c8"][k % 4])
		Kit.box(s, Vector3(0.6, 0.45, 0.02), Vector3(px, 2.6, 7.39), Kit.mat(pc, 0.9))
		Kit.box(s, Vector3(0.22, 0.28, 0.005), Vector3(px, 2.6, 7.375), Kit.mat(Color("#5a5650"), 0.8))     # a photo
	# camera flashes
	for k in 8:
		var fl := Kit.omni(s, Vector3(-5.0 + k * 1.4, 1.7, 5.6), Color("#f4f8ff"), 0.0, 6.0, false)
		var bulb := Kit.ball(s, 0.05, Vector3(-5.0 + k * 1.4, 1.7, 5.6), Kit.lit(Color("#ffffff"), 0.0).duplicate(), 8)
		flashes.append([fl, bulb, r.randf_range(0.0, 1.0)])


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	for i in fans.size():
		(fans[i] as Node3D).rotation.y = t * 7.0 + i
	if p.has("order"):
		var o: Dictionary = p["order"]
		var k := clampf((t - float(o["from"])) / maxf(0.01, float(o["to"]) - float(o["from"])), 0.0, 1.0)
		var n := int(floor(k * 7.0 + 0.001))
		for j in 7:
			(signed[j] as Label3D).visible = j < n
		var row := mini(n, 6)
		pen.position = Vector3(0.03 + 0.06 * fmod(k * 7.0, 1.0), 0.004 + (0.03 if k >= 1.0 else 0.0), -0.09 + row * 0.03)
		pen.rotation = Vector3(0.5, 0, -0.4)
		if p.has("writer"):
			var a = ctx["actor"].call(String(p["writer"]))
			if a != null:
				a.aim_hand("r", pen.global_transform * Vector3(0, 0.05, 0), 0.95)
	var fl: Array = p.get("flashes", [INF, INF])
	for f in flashes:
		var on := false
		if t >= float(fl[0]) and t <= float(fl[1]):
			var ph := fmod(t * 2.3 + float(f[2]) * 7.0, 1.0)
			on = ph < 0.06
		(f[0] as OmniLight3D).light_energy = 4.0 if on else 0.0
		((f[1] as MeshInstance3D).material_override as StandardMaterial3D).emission_energy_multiplier = 8.0 if on else 0.0
	return {"bench": node.to_global(BENCH + Vector3(0, 1.0, 0)), "accused": node.to_global(Vector3(0, 1.2, -2.0)),
		"order": node.to_global(ORDER), "steps": node.to_global(STEPS + Vector3(0, 1.0, 0)),
		"door": node.to_global(STEPS + Vector3(0, top_of_steps() + 1.2, -4.0))}
