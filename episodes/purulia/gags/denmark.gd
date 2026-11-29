## Away: a misty mountain road in Nepal (snow peaks, prayer flags), a Copenhagen-style canal street of tall coloured
## gabled houses, and the steps of the High Court in November (columns, bare trees, camera flashes).
##
## Local frame: MOUNTAIN at the origin (the road runs toward -z), STREET at x +60 (facades at z -7, the canal behind
## the camera side), COURT at x +120 (facade at z -6, steps up from z -1).
##
## params (times): lower (newspaper down), flash [t, ...]; actors: reader
## anchors: peaks, paper, steps, sign
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const STREET := Vector3(60.0, 0.0, 0.0)
const COURT := Vector3(120.0, 0.0, 0.0)

var C
var FX
var _p := {}
var _flags: Array = []
var _mist
var _paper: Node3D
var _flashes: Array = []


func _peak(root: Node3D, at: Vector3, r: float, h: float, seed: int) -> void:
	var m := Kit.shader("""
shader_type spatial;
render_mode diffuse_burley, cull_disabled;
varying vec3 lp;
//NOISE
void vertex() {
	float n = fbm(VERTEX * 0.17 + 1.0);
	float n2 = fbm(VERTEX * 0.45 + 5.0);
	VERTEX.xz *= 0.25 + 1.3 * n + 0.5 * n2;
	lp = VERTEX;
}
void fragment() {
	float n = fbm(lp * 0.22);
	float snow = smoothstep(-0.05, 0.2, UV.y * -1.0 + 0.42 + (n - 0.5) * 0.55);
	snow = smoothstep(0.35, 0.65, (lp.y / 60.0 + 0.5) + (n - 0.5) * 0.7);
	ALBEDO = mix(vec3(0.09, 0.1, 0.13) * (0.7 + 0.6 * n), vec3(0.86, 0.9, 0.98), snow);
	ROUGHNESS = 0.95;
}
""")
	var cm := CylinderMesh.new()
	cm.top_radius = 0.4
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 40
	cm.rings = 24
	var mi = C.mesh(root, cm, m, at + Vector3(0, h * 0.5, 0))
	mi.rotation.y = seed * 1.7


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	FX = load(Paths.repo_path("episodes/bombay_gold/gags/fx.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "denmark"))
	# --- the mountain road
	var earth = C.tex(C.BG, "brown_mud_02", 0.25, Color(0.55, 0.5, 0.45))
	Kit.box(root, Vector3(60, 0.2, 90), Vector3(0, -0.1, -30), Kit.mat("#2a3428", 1.0))
	Kit.box(root, Vector3(3.2, 0.06, 90), Vector3(0, 0.02, -30), earth)
	for k in 7:
		_peak(root, Vector3(-80.0 + k * 27.0 + C.h(k, 1) * 8.0, -8.0, -120.0 - C.h(k, 2) * 40.0), 30.0 + C.h(k, 3) * 14.0, 52.0 + C.h(k, 4) * 34.0, k)
	for k in 70:
		var sx := -1.0 if k % 2 else 1.0
		var at: Vector3 = Vector3(sx * (3.0 + C.h(k, 5) * 12.0), 0, -2.0 - C.h(k, 6) * 60.0)
		var hh: float = 2.0 + C.h(k, 7) * 3.5
		Kit.cyl(root, 0.0, hh * 0.28, hh, at + Vector3(0, hh * 0.55, 0), Kit.mat("#122016", 1.0), 9)
		Kit.cyl(root, 0.06, 0.1, hh * 0.2, at + Vector3(0, hh * 0.1, 0), Kit.mat("#2a1a10", 1.0), 6)
	var cols := ["#2858b8", "#e8e4dc", "#c42818", "#288a3a", "#e8b820"]
	for row in 3:
		var z := -4.0 - row * 5.0
		var a := Vector3(-4.2, 3.6 + row * 0.5, z)
		var b := Vector3(4.2, 3.0 + row * 0.9, z - 1.5)
		for sx: Vector3 in [a, b]:
			Kit.rod(root, Vector3(sx.x, 0, sx.z), sx, 0.07, Kit.mat("#3a2a1c", 0.9), 6)
		var prev := a
		for k in 18:
			var u := (k + 1) / 18.0
			var p := a.lerp(b, u) + Vector3(0, -sin(u * PI) * 0.7, 0)
			Kit.rod(root, prev, p, 0.006, Kit.mat("#d8d0b8", 0.9), 3)
			if k < 17:
				var f = C.node(root, p)
				Kit.box(f, Vector3(0.3, 0.34, 0.008), Vector3(0, -0.19, 0), Kit.mat(cols[(k + row) % 5], 0.85))
				_flags.append(f)
			prev = p
	_mist = FX.layer(root, 120, "smoke")
	# --- the canal street
	var o := STREET
	var cobble = C.tex(C.BG, "cobblestone_floor_04", 0.55, Color(0.72, 0.7, 0.7))
	Kit.box(root, Vector3(44, 0.2, 24), o + Vector3(0, -0.1, 3), cobble)
	var fronts := ["#c84a28", "#e8b838", "#2c6a8a", "#d8d0b8", "#9a2a30", "#5a8a5a", "#d87848"]
	var dark = Kit.mat("#1c242c", 0.2, 0.5)
	var trim = Kit.mat("#e8e4da", 0.8)
	for k in 11:
		var x := -17.5 + k * 3.45
		var w := 3.4
		var hh: float = 7.0 + C.h(k, 11) * 2.6
		var m = C.tex(C.BG, "white_plaster_rough_02", 0.35, Color(fronts[(k + 2) % 7]))
		Kit.box(root, Vector3(w, hh, 4.0), o + Vector3(x, hh * 0.5, -9.0), m)
		C.plate(root, C.poly([[-w * 0.5, 0.0], [w * 0.5, 0.0], [0.0, 1.9]]), 4.0, m, "xy", o + Vector3(x, hh, -9.0))
		for sx: float in [-1.0, 1.0]:
			var len := Vector2(w * 0.5, 1.9).length() + 0.1
			Kit.box(root, Vector3(len, 0.16, 4.2), o + Vector3(x + sx * w * 0.25, hh + 0.98, -9.0), Kit.mat("#5a2a1e", 0.8), Vector3(0, 0, -sx * atan2(1.9, w * 0.5)))
		for f in 3:
			for c in 3:
				var wp := o + Vector3(x - 0.95 + c * 0.95, 1.7 + f * 2.0, -6.96)
				Kit.box(root, Vector3(0.62, 1.15, 0.08), wp, trim)
				Kit.box(root, Vector3(0.5, 1.02, 0.1), wp, Kit.lit("#ffcf80", 0.9) if (k * 7 + f * 3 + c) % 5 == 0 else dark)
				Kit.box(root, Vector3(0.04, 1.02, 0.12), wp, trim)
	for k in 7:
		var at := o + Vector3(-12.0 + k * 4.0, 0, -4.6)
		Kit.rod(root, at, at + Vector3(0, 0.75, 0), 0.09, Kit.mat("#14181a", 0.5, 0.6), 10)
		Kit.ball(root, 0.12, at + Vector3(0, 0.8, 0), Kit.mat("#14181a", 0.5, 0.6), 10)
	var lampm = Kit.mat("#101412", 0.4, 0.7)
	for sx: float in [-3.2, 3.6]:
		var at := o + Vector3(sx, 0, -3.4)
		Kit.rod(root, at, at + Vector3(0, 3.4, 0), 0.06, lampm, 8)
		Kit.box(root, Vector3(0.34, 0.42, 0.34), at + Vector3(0, 3.6, 0), Kit.lit("#ffd490", 2.5))
		Kit.cyl(root, 0.02, 0.3, 0.2, at + Vector3(0, 3.92, 0), lampm, 4, Vector3(0, PI * 0.25, 0))
		Kit.omni(root, at + Vector3(0, 3.4, 0.4), "#ffc878", 1.6, 7.0, false, 0.6)
	# A flag on a pole.
	var fp := o + Vector3(1.9, 0, -5.6)
	Kit.rod(root, fp, fp + Vector3(0, 5.0, 0), 0.045, trim, 8)
	var flag := fp + Vector3(0.62, 4.5, 0)
	Kit.box(root, Vector3(1.2, 0.86, 0.02), flag, Kit.mat("#c8102e", 0.8))
	Kit.box(root, Vector3(1.2, 0.12, 0.025), flag, Kit.mat("#f4f4f4", 0.8))
	Kit.box(root, Vector3(0.12, 0.86, 0.026), flag + Vector3(-0.18, 0, 0), Kit.mat("#f4f4f4", 0.8))
	# A cafe table and chair for the reader.
	Kit.cyl(root, 0.42, 0.42, 0.04, o + Vector3(0.85, 0.74, 0.1), Kit.mat("#2a2c2e", 0.35, 0.7), 24)
	Kit.rod(root, o + Vector3(0.85, 0, 0.1), o + Vector3(0.85, 0.74, 0.1), 0.035, lampm, 8)
	Kit.cyl(root, 0.06, 0.045, 0.1, o + Vector3(0.72, 0.81, 0.16), trim, 16)
	_paper = C.node(root)
	Kit.box(_paper, Vector3(0.72, 0.52, 0.008), Vector3.ZERO, Kit.mat("#d8d4c4", 0.95))
	Kit.text(_paper, "AVISEN", 0.085, "#14120e", Vector3(0, 0.18, 0.006), Vector3.ZERO)
	for k in 7:
		for sx: float in [-0.17, 0.17]:
			Kit.box(_paper, Vector3(0.29, 0.014, 0.002), Vector3(sx, 0.09 - k * 0.05, 0.006), Kit.mat("#55504a", 0.9))
	# --- the court steps
	var c := COURT
	var stone = C.tex(C.BG, "white_plaster_rough_02", 0.3, Color(0.82, 0.78, 0.7))
	var brickm = C.tex(C.BG, "red_plaster_weathered", 0.3, Color(0.8, 0.5, 0.4))
	Kit.box(root, Vector3(40, 0.2, 24), c + Vector3(0, -0.1, 3), cobble)
	for k in 5:
		Kit.box(root, Vector3(9.0, 0.22, 4.8 - k * 0.55), c + Vector3(0, 0.11 + k * 0.22, -4.6 + (4.8 - k * 0.55) * 0.5), stone)
	Kit.box(root, Vector3(22, 11, 1.0), c + Vector3(0, 5.5, -6.5), brickm)
	for k in 4:
		var x := -3.3 + k * 2.2
		Kit.cyl(root, 0.3, 0.36, 4.6, c + Vector3(x, 3.4, -4.7), stone, 20)
		Kit.box(root, Vector3(0.85, 0.2, 0.85), c + Vector3(x, 5.8, -4.7), stone)
		Kit.box(root, Vector3(0.85, 0.2, 0.85), c + Vector3(x, 1.18, -4.7), stone)
	Kit.box(root, Vector3(8.4, 0.8, 1.2), c + Vector3(0, 6.3, -4.7), stone)
	C.plate(root, C.poly([[-4.4, 0.0], [4.4, 0.0], [0.0, 1.9]]), 1.1, stone, "xy", c + Vector3(0, 6.7, -4.7))
	Kit.text(root, "ØSTRE LANDSRET", 0.42, "#2a241c", c + Vector3(0, 6.12, -4.08), Vector3.ZERO)
	Kit.box(root, Vector3(2.0, 3.3, 0.1), c + Vector3(0, 2.75, -5.96), Kit.mat("#2c1a10", 0.5))
	Kit.box(root, Vector3(0.05, 3.3, 0.12), c + Vector3(0, 2.75, -5.95), Kit.mat("#b8892e", 0.3, 0.9))
	for sx: float in [-3.0, 3.0]:
		for f in 3:
			Kit.box(root, Vector3(1.1, 1.7, 0.08), c + Vector3(sx * 1.9, 2.4 + f * 2.7, -5.96), Kit.lit("#ffc878", 0.6) if f == 1 else dark)
	for sx: float in [-6.4, 6.8]:
		var n = C.node(root, c + Vector3(sx, 0, -2.4))
		Kit.rod(n, Vector3.ZERO, Vector3(0, 2.4, 0), 0.1, Kit.mat("#1c1410", 1.0), 8, 0.2)
		for k in 14:
			var a := k * 1.9
			var tip: Vector3 = Vector3(cos(a) * (0.6 + C.h(k, 31) * 1.5), 2.6 + C.h(k, 32) * 2.4, sin(a) * 1.0)
			Kit.rod(n, Vector3(0, 1.7 + C.h(k, 33), 0), tip, 0.012, Kit.mat("#1c1410", 1.0), 5, 0.05)
	Kit.omni(root, c + Vector3(-2.6, 4.2, 1.6), "#c8d8ff", 3.0, 12.0, false, 0.2)
	Kit.omni(root, c + Vector3(2.2, 2.4, -3.6), "#ffc080", 2.2, 6.0, false, 0.6)
	Kit.spot(root, c + Vector3(2.5, 6.0, 4.0), c + Vector3(0, 1.4, -2.4), "#f4f0e8", 5.0, 12.0, 26.0, true, 0.4)
	# Press cameras at the foot of the steps, their flashes.
	for k in 4:
		var at: Vector3 = c + Vector3([-2.0, -1.45, 1.5, 2.1][k], 1.05 + 0.12 * (k % 2), 0.9 + 0.2 * (k % 2))
		Kit.slab(root, Vector3(0.24, 0.17, 0.14), 0.03, at, lampm)
		Kit.cyl(root, 0.05, 0.06, 0.1, at + Vector3(0, 0, -0.11), lampm, 14, Vector3(PI * 0.5, 0, 0))
		Kit.rod(root, at + Vector3(0, -0.08, 0), Vector3(at.x, 0, at.z), 0.014, lampm, 5)
		var halo = C.halo(root, at + Vector3(0, 0.15, -0.05), 2.2, Color(1.0, 0.98, 0.95))
		var light := Kit.omni(root, at + Vector3(0, 0.25, -0.3), "#f4f8ff", 0.0, 6.0, false, 0.5)
		_flashes.append([halo, light])
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	for i in _flags.size():
		var f: Node3D = _flags[i]
		f.rotation = Vector3(0.35 * sin(t * 4.0 + i * 0.7) + 0.15, 0.2 * sin(t * 2.3 + i), 0)
	FX.begin(_mist)
	for i in 110:
		var p: Vector3 = Vector3(-30.0 + C.h(i, 41) * 60.0 + fposmod(t * 0.7 + C.h(i, 42) * 20.0, 20.0) - 10.0, 0.4 + C.h(i, 43) * 2.4, -16.0 - C.h(i, 44) * 70.0)
		FX.add(_mist, p, 5.0 + C.h(i, 45) * 8.0, Color(C.h(i, 46), 0.0, 0.0, 0.28))
	var m: ShaderMaterial = _mist.mat
	m.set_shader_parameter("lit_col", Color(0.75, 0.8, 0.9))
	m.set_shader_parameter("shade_col", Color(0.4, 0.46, 0.6))
	m.set_shader_parameter("fog_col", Color(0.6, 0.66, 0.8))
	var view := node.get_viewport().get_camera_3d()
	FX.finish(_mist, (inv * view.global_position) if view else Vector3(0, 2, 8), t)
	var reader = ctx["actor"].call(String(_p.get("reader", ""))) if ctx.has("actor") else null
	_paper.visible = false
	if reader != null and reader.visible:
		var lt := float(_p.get("lower", 1e9))
		var k := Motion.smooth(clampf((t - lt) / 0.45, 0.0, 1.0))
		var fwd := Vector3(sin(reader.rotation.y), 0, cos(reader.rotation.y))
		var right := Vector3(cos(reader.rotation.y), 0, -sin(reader.rotation.y))
		var head: Vector3 = reader.bone_world("neck_01")
		var hp: Vector3 = head + fwd * 0.52 + Vector3(0, lerpf(0.14, -0.42, k), 0)
		reader.aim_hand("r", hp + right * 0.34 + Vector3(0, -0.12, 0), 1.0)
		reader.aim_hand("l", hp - right * 0.34 + Vector3(0, -0.12, 0), 1.0)
		_paper.position = inv * hp
		_paper.rotation = Vector3(-0.35 * k, reader.rotation.y - gt.basis.get_euler().y, 0)
		_paper.visible = true
	var flashes: Array = _p.get("flash", [])
	for i in _flashes.size():
		var e := 0.0
		for j in flashes.size():
			var age := t - float(flashes[j]) - i * 0.07 - (j % 2) * 0.03
			if age >= 0.0 and age < 0.25:
				e = maxf(e, exp(-age * 18.0))
		(_flashes[i][0] as Node3D).visible = e > 0.04
		(_flashes[i][0] as Node3D).scale = Vector3.ONE * (0.3 + e)
		(_flashes[i][1] as OmniLight3D).light_energy = 5.0 * e
	return {"peaks": gt * Vector3(0, 20.0, -100.0), "paper": gt * _paper.position, "steps": gt * (COURT + Vector3(0, 1.5, -2.0)),
		"sign": gt * (COURT + Vector3(0, 6.3, -4.1))}
