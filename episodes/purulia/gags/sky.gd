## The plane in the air: parachutes streaming off the ramp at night, the drop seen from above drifting off target,
## the golden-hour flight home, and the MiG-21 coming alongside.
##
## Local frame: the cargo plane at (0, 120, 0) flying toward -z (it stays put; clouds, chutes and ground move). The
## drifting chutes are around (200, 60, 0) over a dark village.
##
## params (times): stream [from, to] (chutes leave the ramp), drift [from, to], cruise [from, to] (daylight clouds),
## intercept (the fighter is alongside)
## anchors: plane, ramp, jet, drift
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const AT := Vector3(0.0, 120.0, 0.0)
const DRIFT := Vector3(200.0, 60.0, 0.0)

var C
var FX
var _p := {}
var _plane := {}
var _jet := {}
var _stream: Array = []
var _drift: Array = []
var _clouds
var _night_lights: Array = []
var _ground: Node3D


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	FX = load(Paths.repo_path("episodes/bombay_gold/gags/fx.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "sky"))
	_plane = C.cargo_plane(root, {"hole": true})
	_plane["gear"].visible = false
	_plane["root"].position = AT + Vector3(0, -3.1, 0)
	_jet = C.fighter(root)
	_night_lights.append(Kit.omni(root, AT + Vector3(0, -1.6, 7.5), "#ffb060", 5.0, 12.0, false, 0.0))
	_night_lights.append(Kit.omni(root, AT + Vector3(12.0, -5.0, 10.0), "#6a8cff", 6.0, 32.0, false, 0.0))
	_night_lights.append(Kit.omni(root, AT + Vector3(-16.0, 4.0, -10.0), "#a8c0ff", 4.0, 32.0, false, 0.0))
	for k in 16:
		var n = C.parachute(root, 1.8, "#8a8c52" if k % 3 else "#b4ac84", k)
		var bx = C.ammo_crate(n, Vector3(0, -0.45, 0), C.h(k, 3) * 3.0, false)
		bx["root"].scale = Vector3.ONE * 1.5
		_stream.append(n)
	for k in 13:
		var n = C.parachute(root, 2.3, "#a8a878" if k % 2 else "#c8c098", k + 20)
		var bx = C.ammo_crate(n, Vector3(0, -0.5, 0), C.h(k, 5) * 3.0, false)
		bx["root"].scale = Vector3.ONE * 2.0
		_drift.append(n)
		n.add_child(Node3D.new())
		Kit.omni(n, Vector3(0, 3.0, 2.0), "#c8d8ff", 1.2, 8.0, false, 0.0)
	# The night ground far below the drop: dark fields, village lamps, the white building.
	var g0 := Vector3(200.0, 0.0, 0.0)
	_ground = C.node(root)
	Kit.box(_ground, Vector3(600, 0.4, 600), g0 + Vector3(0, -0.2, 0), Kit.mat("#24382a", 1.0))
	for k in 160:
		var p: Vector3 = g0 + Vector3(-110.0 + C.h(k, 11) * 220.0, 0.15, -120.0 + C.h(k, 12) * 200.0)
		Kit.box(_ground, Vector3(6.0 + C.h(k, 13) * 9.0, 0.1, 5.0 + C.h(k, 14) * 7.0), p, Kit.mat(["#35542a", "#4a5c26", "#28402e", "#58401f"][k % 4], 1.0), Vector3(0, C.h(k, 15) * 0.4, 0))
	for k in 90:
		var cl := Vector3(-38.0, 0, -8.0) if k % 2 else Vector3(-14.0, 0, 30.0)
		var p: Vector3 = g0 + cl + Vector3((C.h(k, 16) - 0.5) * 34.0, 1.0, (C.h(k, 17) - 0.5) * 26.0)
		Kit.box(_ground, Vector3(3.0, 1.6, 2.4), p, Kit.mat("#3a2418", 1.0), Vector3(0, C.h(k, 18) * 3.0, 0))
		Kit.box(_ground, Vector3(0.5, 0.5, 0.15), p + Vector3(0, 0.2, 1.35), Kit.lit("#ffb050", 4.0))
		if k % 6 == 0:
			C.halo(_ground, p + Vector3(0, 1.5, 0), 9.0, Color(0.5, 0.28, 0.08))
	var white := g0 + Vector3(-17.0, 0, -22.0)
	Kit.box(_ground, Vector3(15, 9, 9), white + Vector3(0, 4.5, 0), Kit.mat("#d8d4c8", 0.8))
	for f in 3:
		for k in 5:
			Kit.box(_ground, Vector3(1.4, 1.5, 0.1), white + Vector3(-5.6 + k * 2.8, 1.8 + f * 2.8, 4.55), Kit.lit("#ffca78", 3.0))
	C.halo(_ground, white + Vector3(0, 10.5, 2.0), 22.0, Color(0.35, 0.28, 0.18))
	Kit.box(_ground, Vector3(16.4, 0.6, 10.4), white + Vector3(0, 9.3, 0), Kit.mat("#a89c88", 0.9))
	Kit.box(_ground, Vector3(5.0, 1.6, 4.0), white + Vector3(-3.0, 10.3, -1.0), Kit.mat("#d8d4c8", 0.8))
	for k in 14:
		var a2 := k * TAU / 14.0
		C.foliage(_ground, [[white + Vector3(cos(a2) * 16.0, 2.5, sin(a2) * 13.0), 2.6]], 80, 1.3, Color("#2c4a24"), 300 + k)
	Kit.omni(_ground, white + Vector3(0, 17.0, 12.0), "#ffd8a0", 3.0, 30.0, false, 0.0)
	_clouds = FX.layer(root, 260, "smoke")
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	var stream: Array = _p.get("stream", [1e9, 1e9])
	var drift: Array = _p.get("drift", [1e9, 1e9])
	var cruise: Array = _p.get("cruise", [1e9, 1e9])
	var day := t >= float(cruise[0]) and t < float(cruise[1])
	C.fly(_plane, t)
	_ground.visible = t >= float(drift[0]) and t < float(drift[1])
	var bob := Vector3(0.12 * sin(t * 0.9), 0.25 * sin(t * 1.3), 0)
	_plane["root"].position = AT + Vector3(0, -3.1, 0) + bob
	_plane["root"].rotation = Vector3(0.012 * sin(t * 1.1), 0, 0.03 * sin(t * 0.8))
	for l: OmniLight3D in _night_lights:
		l.visible = not day
	# Chutes leaving the ramp: each drops back and down, its canopy snapping open.
	var s0 := float(stream[0])
	var streaming := t >= s0 and t < float(stream[1])
	for k in _stream.size():
		var n: Node3D = _stream[k]
		var age := t - (s0 - 2.4 + k * 0.24)
		n.visible = streaming and age > 0.0
		if n.visible:
			var open := Motion.out_back(clampf(age / 0.55, 0.0, 1.0), 2.2)
			n.position = AT + Vector3((float(k % 5) - 2.0) * 3.4 * minf(age * 0.7, 2.2), -2.5 - age * 4.6 - age * age * 0.5, 6.0 + age * 6.0)
			n.scale = Vector3(0.15 + 0.85 * open, 0.4 + 0.6 * minf(open, 1.0), 0.15 + 0.85 * open)
			n.rotation = Vector3(-0.25 * exp(-age), 0, 0.12 * sin(t * 2.0 + k))
	var d0 := float(drift[0])
	for k in _drift.size():
		var n: Node3D = _drift[k]
		n.visible = t >= d0 and t < float(drift[1])
		if n.visible:
			var u := t - d0
			var base: Vector3 = DRIFT + Vector3(-4.0 + (k % 4) * 6.5 + C.h(k, 31) * 3.0, -C.h(k, 32) * 18.0, -14.0 + (k / 4) * 8.0 + C.h(k, 33) * 3.0)
			n.position = base + Vector3(u * 3.0, -u * 1.6, u * 1.1) + Vector3(0.5 * sin(t * 1.5 + k), 0, 0)
			n.rotation = Vector3(0.05, 0, 0.14 + 0.08 * sin(t * 1.7 + k))
	# The fighter slides up alongside.
	var it := float(_p.get("intercept", 1e9))
	var jet_here := t > it - 1.25 and t < it + 4.0
	_jet["root"].visible = jet_here
	var jet_pos := AT + Vector3(-9.0, -6.5, 40.0)
	if jet_here:
		var k := Motion.out_cubic(clampf((t - (it - 1.1)) / 1.3, 0.0, 1.0))
		jet_pos = AT + Vector3(-7.5 - 5.0 * (1.0 - k), -6.2 - 1.5 * (1.0 - k) + 0.2 * sin(t * 2.1), lerpf(34.0, -2.5, k))
		_jet["root"].position = jet_pos
		_jet["root"].rotation = Vector3(0.02, 0.0, -0.5 * sin(k * PI) - 0.07 * sin(t * 1.5))
		_jet["burn"].light_energy = 2.0 + 0.6 * sin(t * 31.0)
	# Clouds rushing past under the plane.
	FX.begin(_clouds)
	var speed := 26.0 if day else 20.0
	var count := 240 if day else 90
	for i in count:
		var x: float = -90.0 + C.h(i, 41) * 180.0
		var y: float = 88.0 + C.h(i, 42) * 14.0 if i % 9 else 112.0 + C.h(i, 43) * 22.0
		if i % 9 == 0:
			x = (45.0 + C.h(i, 44) * 50.0) * (1.0 if C.h(i, 45) > 0.5 else -1.0)
		var z: float = fposmod(C.h(i, 46) * 260.0 + t * speed * (0.8 + 0.4 * C.h(i, 47)), 260.0) - 170.0
		if t >= d0 and t < float(drift[1]):
			continue
		FX.add(_clouds, Vector3(x, y, z), 9.0 + C.h(i, 48) * 13.0, Color(C.h(i, 49), 0.0, 0.0, 0.75 if day else 0.3))
	var m: ShaderMaterial = _clouds.mat
	m.set_shader_parameter("lit_col", Color(1.0, 0.76, 0.55) if day else Color(0.17, 0.22, 0.36))
	m.set_shader_parameter("shade_col", Color(0.52, 0.34, 0.42) if day else Color(0.05, 0.07, 0.14))
	m.set_shader_parameter("fog_col", Color(0.9, 0.6, 0.5) if day else Color(0.06, 0.09, 0.18))
	m.set_shader_parameter("fog_far", 420.0)
	var view := node.get_viewport().get_camera_3d()
	FX.finish(_clouds, (inv * view.global_position) if view else AT + Vector3(0, 0, 40), t)
	return {"plane": gt * (AT + bob), "ramp": gt * (AT + Vector3(0, -2.0, 6.0)), "jet": gt * jet_pos, "drift": gt * DRIFT}
