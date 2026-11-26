## The interview: one chair under one lamp, a film camera and microphone, and behind the speaker the things being
## claimed, each lit on its word: a rack of rifles, the red-brick secretariat with red flags (one tipping), a village
## street where a shutter closes, and tall faceless shadows. A card marks it as his account.
##
## Local frame: the chair at (0, 0, 0) facing +z; STREET at x +20.
##
## params (times): militia, topple, shutter, shadows, hold_card [from, to]
## anchors: chair, secretariat, shutter, shadows
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const STREET := Vector3(20.0, 0.0, 0.0)
const SEAT := 0.43       # the top of the chair seat

var C
var _p := {}
var _rack: Node3D
var _rack_light: SpotLight3D
var _sec: Node3D
var _sec_light: Array = []
var _flagpole: Node3D
var _flags: Array = []
var _shutters: Array = []
var _shadows: Array = []
var _shadow_light: OmniLight3D


func _flag(parent: Node3D, pos: Vector3, h: float, w: float) -> Node3D:
	var n = C.node(parent, pos)
	Kit.rod(n, Vector3.ZERO, Vector3(0, h, 0), 0.025, Kit.mat("#3a2a1c", 0.8), 6)
	var cloth = C.node(n, Vector3(0, h - w * 0.35, 0))
	var red = Kit.mat("#c4101a", 0.7)
	for k in 6:
		Kit.box(cloth, Vector3(w / 6.0 + 0.005, w * 0.65, 0.012), Vector3((k + 0.5) * w / 6.0, 0, 0), red)
	_flags.append(cloth)
	return n


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "studio"))
	var floor_m = C.tex("incoming/polyhaven_doom/", "concrete_floor_worn_001", 0.5, Color(0.35, 0.33, 0.32))
	Kit.box(root, Vector3(16.0, 0.1, 16.0), Vector3(0, -0.05, -3.0), floor_m)
	Kit.box(root, Vector3(14.0, 8.0, 0.3), Vector3(0, 4.0, -6.2), C.tex(C.BG, "peeling_painted_wall", 0.35, Color(0.3, 0.32, 0.34)))
	# The chair, the lamp, the camera on its tripod, the microphone.
	var wood = C.tex(C.BG, "weathered_brown_planks", 1.4, Color(0.55, 0.36, 0.22))
	Kit.box(root, Vector3(0.62, 0.07, 0.39), Vector3(0, SEAT - 0.035, -0.135), wood)
	Kit.box(root, Vector3(0.62, 0.7, 0.07), Vector3(0, 0.84, -0.33), wood)
	for sx: float in [-0.27, 0.27]:
		for sz: float in [-0.3, 0.02]:
			Kit.rod(root, Vector3(sx, 0, sz), Vector3(sx, SEAT - 0.035, sz), 0.03, wood, 8)
	Kit.cyl(root, 0.1, 0.32, 0.25, Vector3(0.05, 3.15, 0.25), Kit.mat("#22302c", 0.4, 0.5), 24)
	Kit.rod(root, Vector3(0.05, 3.28, 0.25), Vector3(0.05, 6.0, 0.25), 0.012, Kit.mat("#0c0c0c", 0.5), 5)
	Kit.ball(root, 0.09, Vector3(0.05, 3.03, 0.25), Kit.lit("#ffe4b8", 8.0), 12)
	Kit.spot(root, Vector3(0.05, 3.0, 0.45), Vector3(0, 0.8, -0.1), "#ffe2b4", 7.0, 6.0, 27.0, true, 2.6)
	Kit.omni(root, Vector3(-1.5, 1.6, 1.4), "#6a86d0", 0.9, 3.6, false, 0.2)
	Kit.spot(root, Vector3(1.6, 2.4, -1.4), Vector3(0, 1.1, 0), "#7aa0ff", 5.0, 5.0, 24.0, false, 1.2)
	var tri := Vector3(1.0, 0, 1.15)
	var black = Kit.mat("#101214", 0.4, 0.6)
	for k in 3:
		var a := k * TAU / 3.0
		Kit.rod(root, tri + Vector3(cos(a) * 0.35, 0, sin(a) * 0.35), tri + Vector3(0, 0.95, 0), 0.016, black, 6)
	Kit.slab(root, Vector3(0.26, 0.24, 0.42), 0.04, tri + Vector3(0, 1.08, 0), black, Vector3(0, 0.75, 0))
	Kit.cyl(root, 0.08, 0.1, 0.16, tri + Vector3(-0.19, 1.08, -0.2), black, 18, Vector3(PI * 0.5, 0.75, 0))
	Kit.ball(root, 0.022, tri + Vector3(0.02, 1.25, 0.0), Kit.lit("#ff2010", 7.0), 8)
	Kit.rod(root, Vector3(-0.62, 0, 0.62), Vector3(-0.62, 0.8, 0.62), 0.012, black, 6)
	Kit.rod(root, Vector3(-0.62, 0.8, 0.62), Vector3(-0.28, 1.06, 0.36), 0.01, black, 6)
	Kit.ball(root, 0.055, Vector3(-0.26, 1.07, 0.34), Kit.mat("#26282c", 0.95), 14, Vector3(1, 1.3, 1))
	# His account.
	var card := Vector3(0.0, 0.2, 0.95)
	Kit.box(root, Vector3(0.92, 0.19, 0.02), card, Kit.mat("#ece6d6", 0.9), Vector3(-0.4, 0, 0))
	Kit.text(root, "DAVY'S ACCOUNT", 0.085, "#8a140e", card + Vector3(0, 0.004, 0.013), Vector3(-0.4, 0, 0))
	# The rifle rack, to his left and right.
	_rack = C.node(root, Vector3(0, 0, -2.3))
	var steel = Kit.mat("#2a2e32", 0.4, 0.8)
	for sx: float in [-1.25, 1.25]:
		for y: float in [0.55, 1.75]:
			Kit.box(_rack, Vector3(1.1, 0.06, 0.1), Vector3(sx, y, 0), steel)
		for k in 5:
			C.rifle(_rack, Vector3(sx - 0.42 + k * 0.21, 1.15, 0.07 + 0.07 * (k % 2)), Vector3(0, 0, PI * 0.5), 1.3, false)
	_rack_light = Kit.spot(root, Vector3(0.0, 3.6, -0.9), Vector3(0, 1.1, -2.3), "#ffd098", 0.0, 6.0, 34.0, false, 2.0)
	# The secretariat: a long red facade with white columns, set far back, red flags in front.
	_sec = C.node(root, Vector3(0, 0, -5.55))
	var brick = Kit.mat("#8a2a1c", 0.85)
	var white = Kit.mat("#e4dccc", 0.8)
	Kit.box(_sec, Vector3(6.4, 2.7, 0.5), Vector3(0, 2.15, 0), brick)
	Kit.box(_sec, Vector3(6.6, 0.18, 0.62), Vector3(0, 3.55, 0.02), white)
	Kit.box(_sec, Vector3(6.6, 0.16, 0.62), Vector3(0, 0.82, 0.02), white)
	for k in 13:
		var x := -3.0 + k * 0.5
		Kit.box(_sec, Vector3(0.2, 0.62, 0.05), Vector3(x + 0.25, 1.35, 0.27), Kit.lit("#c89858", 0.5))
		Kit.box(_sec, Vector3(0.2, 0.62, 0.05), Vector3(x + 0.25, 2.55, 0.27), Kit.lit("#c89858", 0.5))
		if k > 2 and k < 10:
			Kit.cyl(_sec, 0.07, 0.08, 2.6, Vector3(x, 2.15, 0.42), white, 14)
	C.plate(_sec, C.poly([[-2.0, 3.62], [2.0, 3.62], [0.0, 4.3]]), 0.5, white, "xy")
	for sx: float in [-2.3, 2.3]:
		_flag(_sec, Vector3(sx, 3.6, 0.2), 1.0, 0.6)
	_flagpole = _flag(_sec, Vector3(0.0, 4.25, 0.2), 1.35, 0.85)
	_sec_light.append(Kit.omni(root, Vector3(-2.2, 1.4, -3.6), "#ff9a60", 0.0, 6.0, false, 0.8))
	_sec_light.append(Kit.omni(root, Vector3(2.2, 3.6, -3.6), "#ffc890", 0.0, 6.0, false, 0.8))
	# The shadows: tall faceless men in coats, cut out against the wall.
	var dark = Kit.flat("#020204")
	for k in 3:
		var s = C.node(root, Vector3(-1.5 + k * 1.5, 0, -2.9 - 0.2 * (k % 2)))
		C.plate(s, C.poly([[-0.52, 0.0], [0.52, 0.0], [0.62, 2.35], [0.2, 2.62], [-0.2, 2.62], [-0.62, 2.35]]), 0.04, dark, "xy")
		Kit.ball(s, 0.36, Vector3(0, 2.98, 0), dark, 24, Vector3(1, 1.08, 0.12))
		_shadows.append(s)
	_shadow_light = Kit.omni(root, Vector3(0.0, 2.8, -5.1), "#ff4020", 0.0, 8.0, false, 2.5)
	_street(root)
	return root


func _street(root: Node3D) -> void:
	var o := STREET
	Kit.box(root, Vector3(10.0, 0.1, 9.0), o + Vector3(0, -0.05, 0), C.tex(C.BG, "brown_mud_02", 0.5, Color(0.7, 0.55, 0.45)))
	var wall = C.tex(C.BG, "worn_mossy_plasterwall", 0.45, Color(0.82, 0.68, 0.5))
	Kit.box(root, Vector3(3.3, 4.2, 0.3), o + Vector3(-2.35, 2.1, -1.4), wall)
	Kit.box(root, Vector3(3.3, 4.2, 0.3), o + Vector3(2.35, 2.1, -1.4), wall)
	Kit.box(root, Vector3(1.4, 0.95, 0.3), o + Vector3(0, 0.47, -1.4), wall)
	Kit.box(root, Vector3(1.4, 1.95, 0.3), o + Vector3(0, 3.22, -1.4), wall)
	Kit.box(root, Vector3(1.9, 1.6, 0.06), o + Vector3(0, 1.6, -2.3), Kit.mat("#2a160a", 1.0))
	Kit.omni(root, o + Vector3(0.1, 1.7, -1.75), "#ffa850", 1.2, 1.8, false, 0.3)
	var wood = C.tex(C.BG, "weathered_brown_planks", 1.5, Color(0.28, 0.42, 0.34))
	for sx: float in [-1.0, 1.0]:
		var hinge = C.node(root, o + Vector3(sx * 0.72, 1.62, -1.2))
		Kit.box(hinge, Vector3(0.72, 1.36, 0.06), Vector3(-sx * 0.36, 0, 0), wood)
		for y: float in [-0.45, 0.0, 0.45]:
			Kit.box(hinge, Vector3(0.68, 0.05, 0.025), Vector3(-sx * 0.36, y, 0.04), Kit.mat("#16201a", 0.5, 0.5))
		_shutters.append([hinge, sx])
	for sx: float in [-1.5, 1.65]:
		_flag(root, o + Vector3(sx, 0.0, -0.7), 3.0 + sx * 0.12, 0.75)
	Kit.omni(root, o + Vector3(-1.8, 3.2, 1.2), "#7088d0", 2.2, 6.0, true, 0.6)
	Kit.omni(root, o + Vector3(1.9, 0.7, 0.9), "#ff8040", 1.0, 4.0, true, 0.5)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	for id: String in ["ps_davy", "ps_davy2"]:
		var man = ctx["actor"].call(id) if ctx.has("actor") else null
		if man != null and man.visible:
			man.perch(gt * Vector3(0, SEAT + 0.004, -0.04))
			man.place_hips(gt * Vector3(0, SEAT + 0.03, -0.06), 0.2)
			for sx: float in [-1.0, 1.0]:
				man.aim_foot("l" if sx > 0 else "r", gt * Vector3(sx * 0.13, 0.19, 0.17), gt.basis * Vector3(sx * 0.2, 0.5, 1.0))
	var mil: Array = _p.get("militia", [1e9, 1e9])
	var top: Array = _p.get("topple", [1e9, 1e9, 1e9])
	var racked := t >= float(mil[0]) - 1.0 and t < float(mil[1])
	_rack.visible = racked
	_rack_light.light_energy = 14.0 * Motion.out_cubic(clampf((t - float(mil[0])) / 0.3, 0.0, 1.0)) if racked else 0.0
	var sec := t >= float(top[0]) and t < float(top[1])
	_sec.visible = sec
	for l: OmniLight3D in _sec_light:
		l.light_energy = 2.0 if sec else 0.0
	var tt := float(top[2])
	var fall := Motion.in_cubic(clampf((t - tt) / 0.7, 0.0, 1.0))
	_flagpole.rotation.z = -1.35 * fall + (0.08 * Motion.wobble(t - tt - 0.7, 3.0, 5.0) if t > tt + 0.7 else 0.0)
	var i := 0
	for cloth: Node3D in _flags:
		var k := 0
		for seg: Node3D in cloth.get_children():
			seg.position.z = 0.05 * sin(t * 5.0 - k * 0.9 + i) * (k + 1) / 6.0
			k += 1
		i += 1
	var sh := float(_p.get("shutter", 1e9))
	for s: Array in _shutters:
		var hinge: Node3D = s[0]
		var sx: float = s[1]
		var u := clampf((t - (sh - 0.35 - (0.1 if sx < 0 else 0.0))) / 0.4, 0.0, 1.0)
		var open := 1.0 - Motion.in_cubic(u)
		hinge.rotation.y = sx * 2.2 * open
	var shd: Array = _p.get("shadows", [1e9, 1e9])
	var up := t - float(shd[0])
	var shown := t >= float(shd[0]) - 0.05 and t < float(shd[1])
	for k in _shadows.size():
		var s: Node3D = _shadows[k]
		s.visible = shown
		var grow := Motion.out_cubic(clampf((up - 0.18 * k) / 1.1, 0.0, 1.0))
		s.scale = Vector3(0.8 + 0.25 * grow, 0.12 + 0.98 * grow, 1.0)
	_shadow_light.light_energy = 14.0 * Motion.smooth(clampf(up / 0.8, 0.0, 1.0)) if shown else 0.0
	return {"chair": gt * Vector3(0, 1.0, 0), "secretariat": gt * Vector3(0, 3.0, -5.3),
		"shutter": gt * (STREET + Vector3(0, 1.6, -1.2)), "shadows": gt * Vector3(0, 2.4, -2.9)}
