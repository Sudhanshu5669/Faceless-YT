## Two airfields in one: the floodlit apron at Karachi (the plane parked, then rolling and lifting off) and Mumbai
## (touchdown with tyre smoke; the argument by the nose; the terminal's glass door; the police jeep).
##
## Local frame: the parked plane at the origin, nose to -z; the runway runs along z. Argument spot (0, 0, -18);
## TERMINAL at x +60 (facade at z -6 facing +z, door at x 60); ARREST around (-9, 0, -17).
##
## params (times): takeoff, touch (touchdown), land [from, to], door (terminal door swings), spin (clock), jeep (arrives)
## actors: manager
## anchors: plane, wheels, door, clock, jeep
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const TERM := Vector3(60.0, 0.0, 0.0)

var C
var FX
var _p := {}
var _plane := {}
var _smoke
var _door: Node3D
var _hands: Array = []
var _jeep: Node3D
var _beacons: Array = []
var _paper: Node3D
var _floods: Node3D


func _t(key: String, fallback: float = 1e9) -> float:
	return float(_p.get(key, fallback))


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	FX = load(Paths.repo_path("episodes/bombay_gold/gags/fx.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "apron"))
	var tarmac = C.tex("incoming/polyhaven_doom/", "concrete_floor_worn_001", 0.12, Color(0.5, 0.5, 0.5))
	Kit.box(root, Vector3(700, 0.2, 900), Vector3(0, -0.1, -100), tarmac)
	var yellow := Kit.mat("#c89818", 0.7)
	var white := Kit.mat("#d8d8d0", 0.7)
	for sx: float in [-17.0, 17.0]:
		Kit.box(root, Vector3(0.35, 0.01, 500), Vector3(sx, 0.008, -120), yellow)
	for k in 46:
		Kit.box(root, Vector3(0.5, 0.01, 5.0), Vector3(0, 0.009, -300 + k * 11.0), white)
	# Hangars, a control tower, parked fuel bowser, runway edge lamps, floodlight masts.
	var tin = C.tex(C.BG, "corrugated_iron_02", 0.2, Color(0.62, 0.66, 0.68))
	for k in 3:
		var at := Vector3(-48.0 + k * 40.0, 0, 62.0)
		Kit.box(root, Vector3(30, 11, 12), at + Vector3(0, 5.5, 0), tin)
		Kit.cyl(root, 6.2, 6.2, 30.0, at + Vector3(0, 10.2, 0), tin, 32, Vector3(0, 0, PI * 0.5))
		Kit.box(root, Vector3(18, 8, 0.2), at + Vector3(0, 4.0, -6.05), Kit.mat("#1c2428", 0.8))
		Kit.box(root, Vector3(0.6, 0.3, 0.2), at + Vector3(0, 8.8, -6.2), Kit.lit("#ffe0a8", 6.0))
		C.halo(root, at + Vector3(0, 8.8, -6.6), 7.0, Color(0.4, 0.28, 0.12))
	var tower := Vector3(38.0, 0, 38.0)
	Kit.cyl(root, 1.6, 2.2, 18.0, tower + Vector3(0, 9, 0), Kit.mat("#b8b4a8", 0.85), 16)
	Kit.cyl(root, 3.4, 2.4, 3.0, tower + Vector3(0, 19.4, 0), Kit.lit("#5aa880", 1.1), 16)
	Kit.cyl(root, 3.8, 3.8, 0.4, tower + Vector3(0, 21.1, 0), Kit.mat("#4a4a44", 0.8), 16)
	for k in 60:
		for sx: float in [-20.0, 20.0]:
			Kit.ball(root, 0.14, Vector3(sx, 0.2, -420 + k * 9.0), Kit.lit("#60a8ff" if k % 2 else "#ffb040", 6.0), 6)
	_floods = C.node(root)
	for m: Array in [[-26.0, -14.0], [26.0, -14.0], [-8.0, 24.0], [17.0, 20.0], [4.0, 34.0]]:
		var base := Vector3(m[0], 0, m[1])
		Kit.rod(_floods, base, base + Vector3(0, 17, 0), 0.22, Kit.mat("#4a4e50", 0.5, 0.7), 10)
		Kit.box(_floods, Vector3(2.6, 0.9, 0.4), base + Vector3(0, 17.3, 0), Kit.mat("#20242a", 0.5, 0.5), Vector3(0, atan2(-m[0], -m[1]), 0))
		for k in 5:
			var lp := base + Vector3(-1.0 + k * 0.5, 17.3, 0) - Vector3(m[0], 0, m[1]).normalized() * 0.35
			Kit.ball(_floods, 0.17, lp, Kit.lit("#fff2d8", 14.0), 8)
		C.halo(_floods, base + Vector3(0, 17.3, 0) - base.normalized() * 0.8, 9.0, Color(0.42, 0.36, 0.26))
		Kit.spot(_floods, base + Vector3(0, 16.8, 0), Vector3(m[0] * 0.08, 0.0, m[1] * 0.2), "#ffe8c0", 9.0, 55.0, 34.0, m[1] < 0.0, 1.6)
	var truck := Vector3(13.0, 0, 6.0)
	Kit.slab(root, Vector3(2.6, 1.9, 2.4), 0.5, truck + Vector3(0, 1.7, -4.0), Kit.mat("#c8501e", 0.5, 0.3))
	Kit.cyl(root, 1.25, 1.25, 5.4, truck + Vector3(0, 2.0, 0.4), Kit.mat("#c8c8c0", 0.35, 0.6), 24, Vector3(PI * 0.5, 0, 0))
	for k in 6:
		for sx: float in [-1.2, 1.2]:
			if k % 2 == 0:
				Kit.cyl(root, 0.62, 0.62, 0.4, truck + Vector3(sx, 0.62, -4.4 + k * 1.2), Kit.mat("#0e0e0f", 0.85), 20, Vector3(0, 0, PI * 0.5))
	_plane = C.cargo_plane(root, {})
	_smoke = FX.layer(root, 220, "smoke")
	_terminal(root)
	# The landing-charges sheet.
	_paper = C.node(root)
	Kit.box(_paper, Vector3(0.36, 0.48, 0.008), Vector3.ZERO, Kit.mat("#e8e2d0", 0.95))
	for face: float in [1.0, -1.0]:
		var yaw := 0.0 if face > 0 else PI
		Kit.text(_paper, "LANDING\nCHARGES", 0.055, "#1a1814", Vector3(0, 0.14, face * 0.006), Vector3(0, yaw, 0))
		for k in 6:
			Kit.box(_paper, Vector3(0.27, 0.007, 0.001), Vector3(0, 0.03 - k * 0.04, face * 0.0055), Kit.mat("#6a6458", 0.9))
	# The police jeep.
	_jeep = C.node(root)
	C.model(_jeep, "incoming/pokhran_blender/jeep.glb", Vector3.ZERO, 0.0, 1.0)
	var bar := Kit.box(_jeep, Vector3(0.7, 0.1, 0.16), Vector3(0, 2.05, 0), Kit.mat("#101214", 0.4))
	bar.name = "bar"
	for sx: float in [-0.25, 0.25]:
		_beacons.append(Kit.ball(_jeep, 0.09, Vector3(sx, 2.16, 0), Kit.lit("#ff2818" if sx < 0 else "#2858ff", 8.0), 8))
	_beacons.append(Kit.omni(_jeep, Vector3(0, 2.4, 0), "#ff3018", 3.0, 9.0, false, 1.0))
	for sx: float in [-0.55, 0.55]:
		Kit.spot(_jeep, Vector3(sx, 0.9, -1.9), Vector3(sx, 0.2, -9.0), "#ffeab0", 4.0, 16.0, 24.0, false, 2.0)
	return root


func _terminal(root: Node3D) -> void:
	var o := TERM + Vector3(0, 0, -6.0)
	var stone = C.tex(C.BG, "white_plaster_rough_02", 0.3, Color(0.86, 0.8, 0.7))
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(8.0, 6.0, 0.4), o + Vector3(sx * 5.3, 3.0, 0), stone)
		for k in 3:
			Kit.box(root, Vector3(1.8, 2.2, 0.1), o + Vector3(sx * (2.9 + k * 2.4), 1.9, 0.22), Kit.lit("#c8a060", 0.7))
			Kit.box(root, Vector3(0.1, 2.2, 0.14), o + Vector3(sx * (2.9 + k * 2.4), 1.9, 0.26), Kit.mat("#30342c", 0.5, 0.5))
	Kit.box(root, Vector3(2.6, 2.9, 0.4), o + Vector3(0, 4.55, 0), stone)
	Kit.box(root, Vector3(19.0, 0.5, 1.8), o + Vector3(0, 6.1, 0.6), Kit.mat("#8a8478", 0.9))
	Kit.box(root, Vector3(3.4, 3.2, 0.1), o + Vector3(0, 1.6, -1.6), Kit.lit("#e8b878", 0.55))
	for sx: float in [-1.34, 1.34]:
		Kit.box(root, Vector3(0.14, 3.1, 0.5), o + Vector3(sx, 1.55, 0.05), Kit.mat("#3a3e36", 0.4, 0.6))
	Kit.box(root, Vector3(2.8, 0.62, 0.1), o + Vector3(0, 3.45, 0.25), Kit.mat("#103a5a", 0.5))
	Kit.text(root, "ARRIVALS", 0.34, "#f2f0e8", o + Vector3(0, 3.45, 0.32), Vector3.ZERO)
	_door = C.node(root, o + Vector3(-1.25, 0, 0.12))
	var glass := Kit.mat(Color(0.6, 0.8, 0.85, 0.22), 0.05, 0.4)
	Kit.box(_door, Vector3(1.22, 2.9, 0.03), Vector3(0.62, 1.47, 0), glass)
	for p: Array in [[0.03, 1.47, 0.07, 2.95], [1.21, 1.47, 0.07, 2.95], [0.62, 0.05, 1.24, 0.1], [0.62, 2.92, 1.24, 0.08], [0.62, 1.1, 1.24, 0.06]]:
		Kit.box(_door, Vector3(p[2], p[3], 0.07), Vector3(p[0], p[1], 0), Kit.mat("#b8bcb8", 0.25, 0.85))
	Kit.box(root, Vector3(1.2, 2.9, 0.03), o + Vector3(0.64, 1.47, 0.1), glass)
	Kit.box(root, Vector3(0.07, 2.95, 0.08), o + Vector3(0.06, 1.47, 0.1), Kit.mat("#b8bcb8", 0.25, 0.85))
	# A big wall clock beside the door.
	var c := o + Vector3(0, 4.7, 0.28)
	Kit.cyl(root, 0.78, 0.78, 0.1, c, Kit.mat("#20242a", 0.4, 0.5), 40, Vector3(PI * 0.5, 0, 0))
	Kit.cyl(root, 0.68, 0.68, 0.12, c, Kit.lit("#f4eeda", 0.7), 40, Vector3(PI * 0.5, 0, 0))
	for k in 12:
		var a := k * TAU / 12.0
		Kit.box(root, Vector3(0.04, 0.13, 0.02), c + Vector3(sin(a), cos(a), 0.0) * 0.55 + Vector3(0, 0, 0.07), Kit.mat("#1a1a18", 0.6), Vector3(0, 0, -a))
	for k in 2:
		var hand = C.node(root, c + Vector3(0, 0, 0.09 + k * 0.012))
		var length := 0.5 if k == 0 else 0.34
		Kit.box(hand, Vector3(0.05, length, 0.012), Vector3(0, length * 0.45, 0), Kit.mat("#0c0c0a", 0.5))
		_hands.append(hand)
	Kit.omni(root, o + Vector3(0, 2.6, 1.4), "#ffd098", 1.4, 6.0, true, 0.4)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	var land: Array = _p.get("land", [1e9, 1e9])
	var night: Array = _p.get("night", [-1e9, -1e9])
	_floods.visible = t >= float(night[0]) and t < float(night[1])
	var pos := Vector3.ZERO
	var pitch := 0.0
	var spinning := false
	var tk := _t("takeoff")
	if t > tk - 1.2 and t < tk + 5.0:
		var u := maxf(t - (tk - 1.2), 0.0)
		pos.z = 6.0 - 2.2 * u * u
		var lift := maxf(t - tk, 0.0)
		pos.y = 2.6 * lift * lift
		pitch = 0.2 * Motion.smooth(clampf((t - (tk - 0.25)) / 0.6, 0.0, 1.0))
		spinning = true
	var landing := t >= float(land[0]) and t < float(land[1])
	var td := _t("touch")
	if landing:
		var u := t - td
		pos.z = -18.0 * u
		pos.y = maxf(-u * 4.5, 0.0) + (0.35 * absf(sin(u * 14.0)) * exp(-u * 5.0) if u > 0.0 else 0.0)
		pitch = 0.1 * (1.0 - Motion.smooth(clampf((u - 0.15) / 0.7, 0.0, 1.0)))
		spinning = true
	if spinning:
		C.fly(_plane, t, 22.0)
	for k in 2:
		_plane["props"][k].get_parent().get_node("disc").visible = spinning
	var pn: Node3D = _plane["root"]
	pn.position = pos
	pn.rotation = Vector3(pitch, 0, 0)
	# Tyre smoke at touchdown.
	FX.begin(_smoke)
	if landing and t > td:
		for k in 150:
			var born: float = td + C.h(k, 1) * 0.5
			var age: float = t - born
			if age < 0.0 or age > 1.4:
				continue
			var sx := -4.6 if k % 2 else 4.6
			var from: Vector3 = Vector3(sx, 0.25, -1.0 - 18.0 * (born - td))
			var v: Vector3 = Vector3((C.h(k, 2) - 0.5) * 3.0, 0.5 + C.h(k, 3) * 1.6, 5.0 + C.h(k, 4) * 5.0)
			FX.add(_smoke, from + v * age * (1.0 - age * 0.25), 0.5 + age * 2.4, Color(C.h(k, 5), 0.0, 0.0, 0.6 * (1.0 - age / 1.4)))
	var m: ShaderMaterial = _smoke.mat
	m.set_shader_parameter("lit_col", Color(0.86, 0.82, 0.78))
	m.set_shader_parameter("shade_col", Color(0.45, 0.4, 0.38))
	var view := node.get_viewport().get_camera_3d()
	FX.finish(_smoke, (inv * view.global_position) if view else Vector3(0, 5, -30), t)
	# The terminal door swings open and bounces; the clock hands spin.
	var dt := _t("door")
	var swing := 0.0
	if t > dt:
		swing = -1.35 * absf(sin((t - dt) * 3.1)) * exp(-(t - dt) * 0.9)
	_door.rotation.y = swing
	var sp := _t("spin")
	var run := maxf(t - sp, 0.0)
	(_hands[0] as Node3D).rotation.z = -run * 11.0
	(_hands[1] as Node3D).rotation.z = -1.2 - run * 0.95
	# The jeep tears in and skids to a stop beside the crew.
	var jt := _t("jeep")
	_jeep.visible = t > jt - 1.3 and t < jt + 5.0
	var k := Motion.out_cubic(clampf((t - (jt - 0.9)) / 0.9, 0.0, 1.0))
	_jeep.position = Vector3(-3.4 - 4.0 * (1.0 - k), 0, -10.2 + (1.0 - k) * 6.0)
	_jeep.rotation = Vector3(0, 1.1 - 0.9 * k, 0)
	var on := fmod(t * 3.0, 1.0) < 0.5
	(_beacons[0] as Node3D).visible = on
	(_beacons[1] as Node3D).visible = not on
	(_beacons[2] as OmniLight3D).light_color = Color("#ff3018") if on else Color("#2858ff")
	var mgr = ctx["actor"].call(String(_p.get("manager", ""))) if ctx.has("actor") else null
	_paper.visible = false
	if mgr != null and mgr.visible:
		var fwd := Vector3(sin(mgr.rotation.y), 0, cos(mgr.rotation.y))
		var right := Vector3(cos(mgr.rotation.y), 0, -sin(mgr.rotation.y))
		var chest: Vector3 = mgr.bone_world("spine_03")
		var hp: Vector3 = chest + fwd * 0.34 - right * 0.22 + Vector3(0, -0.04, 0)
		mgr.aim_hand("l", hp + Vector3(0, -0.2, 0), 1.0)
		_paper.position = inv * hp
		_paper.rotation = Vector3(0, mgr.rotation.y - gt.basis.get_euler().y - 0.25, 0.06)
		_paper.visible = true
	return {"plane": gt * (pos + Vector3(0, 3.2, 0)), "wheels": gt * (pos + Vector3(-4.6, 0.5, -1.0)),
		"door": gt * (TERM + Vector3(0, 1.5, -6.0)), "clock": gt * (TERM + Vector3(0, 4.7, -5.7)), "jeep": gt * _jeep.position}
