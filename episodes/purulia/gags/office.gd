## Government offices at night: the London desk with its red telephone and file (August 1995), three desks in a long
## dim room that each receive an envelope, and a close desk where a RECEIVED stamp lands on one.
##
## Local frame: DESK at the origin (the official behind it at z -0.75 facing +z; top y 0.82). ROW at x +20: three
## desks at z 0, -2.6, -5.2, offset left/right. STAMP at x +40.
##
## params (times): ring [from, to], answer (handset lifted), file (lands), mail [t, t, t], stamp
## actors: official
## anchors: phone, desk, row, stamp_spot
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const ROW := Vector3(20.0, 0.0, 0.0)
const STAMP := Vector3(40.0, 0.0, 0.0)
const ROWS := [Vector3(-0.35, 0, 0.0), Vector3(0.55, 0, -2.4), Vector3(-0.5, 0, -4.8)]

var C
var _p := {}
var _handset: Node3D
var _file: Node3D
var _envs: Array = []
var _stamp: Node3D
var _mark: Node3D
var _cord: Array = []


func _desk(root: Node3D, at: Vector3, lamp_energy: float = 1.8) -> void:
	var wood = C.tex("incoming/polyhaven_doom/", "dark_wood", 0.8, Color(0.75, 0.55, 0.4))
	Kit.box(root, Vector3(1.9, 0.07, 0.95), at + Vector3(0, 0.785, 0), wood)
	for sx: float in [-0.82, 0.82]:
		Kit.box(root, Vector3(0.18, 0.75, 0.85), at + Vector3(sx, 0.375, 0), wood)
	Kit.box(root, Vector3(1.55, 0.5, 0.05), at + Vector3(0, 0.5, -0.4), wood)
	Kit.box(root, Vector3(0.9, 0.008, 0.55), at + Vector3(0.05, 0.825, 0.08), Kit.mat("#1c3a2a", 0.85))
	var base := at + Vector3(-0.72, 0.82, -0.18)
	var brass = Kit.mat("#b8892e", 0.3, 0.9)
	Kit.cyl(root, 0.09, 0.11, 0.03, base + Vector3(0, 0.015, 0), brass, 18)
	Kit.rod(root, base, base + Vector3(0.05, 0.36, 0), 0.014, brass, 8)
	Kit.cyl(root, 0.07, 0.17, 0.11, base + Vector3(0.12, 0.38, 0), Kit.mat("#1e6a44", 0.35, 0.2), 20)
	Kit.omni(root, base + Vector3(0.16, 0.28, 0.06), "#ffd490", lamp_energy, 2.6, true, 0.6)


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "office"))
	var panel = C.tex("incoming/polyhaven_doom/", "dark_wood", 0.45, Color(0.55, 0.4, 0.3))
	var carpet = C.tex("incoming/polyhaven_doom/", "dirty_carpet", 0.8, Color(0.5, 0.2, 0.18))
	var paper = Kit.mat("#d8c49a", 0.9)
	var red = Kit.mat("#b0140e", 0.25, 0.2)
	for o: Vector3 in [Vector3.ZERO, ROW, STAMP]:
		Kit.box(root, Vector3(12.0, 0.1, 18.0), o + Vector3(0, -0.05, -4.0), carpet)
		var wz := -8.4 if o == ROW else -2.4
		Kit.box(root, Vector3(8.0, 5.0, 0.2), o + Vector3(0, 2.5, wz), panel)
		for k in 7:
			Kit.box(root, Vector3(0.1, 5.0, 0.08), o + Vector3(-3.3 + k * 1.1, 2.5, wz + 0.13), panel)
		# A tall night window.
		Kit.box(root, Vector3(1.3, 2.3, 0.06), o + Vector3(1.35, 2.35, wz + 0.15), Kit.lit("#1a2c58", 1.2))
		for k in 3:
			Kit.box(root, Vector3(1.36, 0.05, 0.04), o + Vector3(1.35, 1.6 + k * 0.75, wz + 0.2), Kit.mat("#2a1a10", 0.8))
		Kit.box(root, Vector3(0.05, 2.36, 0.04), o + Vector3(1.35, 2.35, wz + 0.2), Kit.mat("#2a1a10", 0.8))
	_desk(root, Vector3.ZERO, 2.0)
	# The calendar on the wall: when he says he spoke up.
	Kit.box(root, Vector3(0.74, 0.86, 0.04), Vector3(-0.85, 2.05, -2.24), Kit.mat("#ece6d6", 0.9))
	Kit.box(root, Vector3(0.74, 0.2, 0.045), Vector3(-0.85, 2.38, -2.235), red)
	Kit.text(root, "1995", 0.13, "#f4eee0", Vector3(-0.85, 2.38, -2.2), Vector3.ZERO)
	Kit.text(root, "AUG", 0.34, "#1a1612", Vector3(-0.85, 1.92, -2.21), Vector3.ZERO)
	# The red telephone.
	var ph := Vector3(0.52, 0.82, -0.08)
	Kit.slab(root, Vector3(0.3, 0.11, 0.24), 0.07, ph + Vector3(0, 0.055, 0), red)
	Kit.cyl(root, 0.075, 0.085, 0.04, ph + Vector3(0, 0.12, 0.04), Kit.mat("#e8e0d0", 0.5), 20, Vector3(0.45, 0, 0))
	for k in 10:
		var a := k * TAU / 11.0
		Kit.cyl(root, 0.011, 0.011, 0.012, ph + Vector3(cos(a) * 0.052, 0.14 + sin(a) * 0.012, 0.045 - sin(a) * 0.045), Kit.mat("#14100e", 0.4), 8, Vector3(0.45, 0, 0))
	_handset = C.node(root)
	Kit.rod(_handset, Vector3(-0.1, 0, 0), Vector3(0.1, 0, 0), 0.026, red, 10)
	for sx: float in [-0.115, 0.115]:
		Kit.cyl(_handset, 0.042, 0.05, 0.055, Vector3(sx, -0.018, 0), red, 16)
	for k in 14:
		var m := Kit.ball(root, 0.008, Vector3.ZERO, Kit.mat("#14100e", 0.6), 6)
		_cord.append(m)
	_file = C.node(root)
	Kit.box(_file, Vector3(0.42, 0.05, 0.32), Vector3.ZERO, Kit.mat("#c8a868", 0.9))
	Kit.box(_file, Vector3(0.4, 0.012, 0.3), Vector3(0.015, 0.03, 0.005), Kit.mat("#ece6d6", 0.9))
	Kit.box(_file, Vector3(0.12, 0.008, 0.06), Vector3(-0.1, 0.04, -0.08), red)
	# Three desks, three officials, three envelopes.
	for k in 3:
		_desk(root, ROW + ROWS[k], 1.5)
		var e = C.node(root)
		Kit.box(e, Vector3(0.46, 0.025, 0.3), Vector3.ZERO, paper)
		for sx: float in [-1.0, 1.0]:
			Kit.box(e, Vector3(0.27, 0.004, 0.008), Vector3(sx * 0.105, 0.015, -0.062), Kit.mat("#a88c5a", 0.9), Vector3(0, -sx * 0.5, 0))
		Kit.cyl(e, 0.045, 0.045, 0.014, Vector3(0, 0.016, 0.0), red, 16)
		_envs.append(e)
	# The close desk: the envelope, a teacup, the stamp.
	_desk(root, STAMP, 2.2)
	var e2 := STAMP + Vector3(0.0, 0.84, 0.1)
	Kit.box(root, Vector3(0.62, 0.02, 0.42), e2, paper, Vector3(0, -0.12, 0))
	var cup := STAMP + Vector3(0.55, 0.83, -0.08)
	var china = Kit.mat("#ece8e0", 0.2)
	Kit.cyl(root, 0.1, 0.07, 0.012, cup, china, 24)
	Kit.cyl(root, 0.065, 0.045, 0.1, cup + Vector3(0, 0.06, 0), china, 24)
	Kit.cyl(root, 0.058, 0.058, 0.005, cup + Vector3(0, 0.108, 0), Kit.mat("#7a4a22", 0.15), 24)
	_mark = C.node(root, e2 + Vector3(0, 0.014, 0))
	_mark.rotation.y = -0.3
	for z: float in [-0.065, 0.065]:
		Kit.box(_mark, Vector3(0.44, 0.002, 0.014), Vector3(0, 0, z), red)
	for x: float in [-0.213, 0.213]:
		Kit.box(_mark, Vector3(0.014, 0.002, 0.144), Vector3(x, 0, 0), red)
	Kit.text(_mark, "RECEIVED", 0.1, "#b0140e", Vector3(0, 0.003, 0), Vector3(-PI * 0.5, 0, 0))
	_stamp = C.node(root)
	Kit.box(_stamp, Vector3(0.48, 0.07, 0.17), Vector3(0, 0.035, 0), Kit.mat("#1a1410", 0.4))
	Kit.cyl(_stamp, 0.04, 0.05, 0.14, Vector3(0, 0.14, 0), C.tex(C.BG, "weathered_brown_planks", 2.0, Color(0.7, 0.45, 0.25)), 14)
	Kit.ball(_stamp, 0.065, Vector3(0, 0.23, 0), Kit.mat("#8a5a30", 0.4), 16)
	Kit.omni(root, STAMP + Vector3(-0.4, 1.7, 0.7), "#ffe0b8", 0.9, 2.6, false, 0.2)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	var ph := Vector3(0.52, 0.82, -0.08)
	var cradle := ph + Vector3(0, 0.165, -0.03)
	var ring: Array = _p.get("ring", [1e9, 1e9])
	var answer := float(_p.get("answer", 1e9))
	var hs := cradle
	var tilt := 0.0
	if t >= float(ring[0]) and t < answer:
		hs += Vector3(0, 0.012 * absf(sin(t * 55.0)) * (1.0 if fmod(t, 0.7) < 0.42 else 0.0), 0)
	var off = ctx["actor"].call(String(_p.get("official", ""))) if ctx.has("actor") else null
	if off != null and off.visible and t >= answer - 0.3:
		var k := Motion.smooth(clampf((t - (answer - 0.1)) / 0.4, 0.0, 1.0))
		var fwd := Vector3(sin(off.rotation.y), 0, cos(off.rotation.y))
		var right := Vector3(cos(off.rotation.y), 0, -sin(off.rotation.y))
		var chest: Vector3 = inv * off.bone_world("spine_03")
		var ear := chest + fwd * 0.2 + right * 0.3 + Vector3(0, 0.22, 0)
		hs = cradle.lerp(ear, k) + Vector3(0, 0.15 * sin(k * PI), 0)
		tilt = 1.25 * k
		off.aim_hand("l" if (right.x > 0) else "r", gt * hs, clampf((t - (answer - 0.3)) / 0.2, 0.0, 1.0))
	_handset.position = hs
	_handset.rotation = Vector3(0, 0, tilt)
	for i in _cord.size():
		var u := float(i + 1) / (_cord.size() + 1)
		var p := (ph + Vector3(-0.14, 0.04, 0.02)).lerp(hs + Vector3(-0.1, -0.02, 0), u)
		p.y = maxf(p.y - 0.12 * sin(u * PI), 0.83)
		(_cord[i] as Node3D).position = p + Vector3(0.012 * sin(i * 2.4), 0, 0.012 * cos(i * 2.4))
	var ft := float(_p.get("file", 1e9))
	var age := t - ft
	_file.visible = age > -0.3
	var fall := clampf((age + 0.3) / 0.3, 0.0, 1.0)
	_file.position = Vector3(-0.1, 0.85 + 0.9 * (1.0 - Motion.in_cubic(fall)), 0.16)
	_file.rotation = Vector3(0, 0.18 + 0.4 * (1.0 - fall), 0)
	_file.scale = Vector3.ONE * 1.0
	var mail: Array = _p.get("mail", [1e9, 1e9, 1e9])
	for k in _envs.size():
		var e: Node3D = _envs[k]
		var mt := float(mail[k])
		var u := clampf((t - (mt - 0.35)) / 0.35, 0.0, 1.0)
		e.visible = u > 0.0
		var land: Vector3 = ROW + ROWS[k] + Vector3(0.12, 0.84, 0.12)
		e.position = land + Vector3((1.0 - u) * (2.2 if k % 2 == 0 else -2.2), (1.0 - u) * (1.0 - u) * 1.1 + 0.12 * sin(u * PI), (1.0 - u) * 0.5)
		e.rotation = Vector3(0, 0.15 + (1.0 - u) * 5.0, (1.0 - u) * 0.5)
	var st := float(_p.get("stamp", 1e9))
	var down := 0.0
	if t > st - 0.22:
		down = Motion.in_cubic(clampf((t - (st - 0.22)) / 0.22, 0.0, 1.0))
	if t > st + 0.1:
		down = 1.0 - Motion.out_cubic(clampf((t - st - 0.1) / 0.35, 0.0, 1.0))
	var lift := clampf((t - st - 0.1) / 0.35, 0.0, 1.0)
	_stamp.position = STAMP + Vector3(lift * 0.42, 0.86 + 0.55 * (1.0 - down), 0.1 + lift * 0.1)
	_stamp.rotation = Vector3(0, -0.3, -0.35 * lift)
	_mark.visible = t >= st
	return {"phone": gt * hs, "desk": gt * Vector3(0, 0.9, 0), "row": gt * (ROW + Vector3(0, 1.0, -2.4)),
		"stamp_spot": gt * (STAMP + Vector3(0, 0.85, 0.1))}
