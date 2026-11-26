## Inside the plane: the ribbed cargo hold (rifle boxes, rocket launchers, grenades, folded chutes, the ramp open to
## the night), the arms dealer's briefcase, the pallet shoved out, and the cockpit.
##
## Local frame: the hold floor at y 0, front bulkhead z -6, ramp hinge z 4 (open, toward +z). COCKPIT at x +30: the
## panel at z -0.9, the crew face -z (toward the windscreen camera).
##
## params (times): torch [from, to] (sweeping), lids (the grenade box opens), case (briefcase lifted), push (pallet
## starts to slide); actors: bleach
## anchors: rifles, launchers, grenades, case, pallet, cockpit
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const COCKPIT := Vector3(30.0, 0.0, 0.0)

var C
var _p := {}
var _torch: SpotLight3D
var _glid: Node3D
var _case: Node3D
var _pallet: Node3D
var _chute: Node3D
var _blink: Array = []
var _stars: Node3D


func _t(key: String, fallback: float = 1e9) -> float:
	return float(_p.get(key, fallback))


func _grenade(parent: Node3D, pos: Vector3) -> void:
	var olive := Kit.mat("#4c5a2c", 0.45, 0.4)
	Kit.ball(parent, 0.055, pos, olive, 14, Vector3(1.0, 1.25, 1.0))
	for k in 3:
		var tm := TorusMesh.new()
		tm.inner_radius = 0.052
		tm.outer_radius = 0.058
		C.mesh(parent, tm, Kit.mat("#2c361a", 0.5, 0.4), pos + Vector3(0, -0.035 + k * 0.035, 0))
	Kit.cyl(parent, 0.018, 0.022, 0.035, pos + Vector3(0, 0.08, 0), Kit.mat("#8a8d90", 0.3, 0.9), 10)
	Kit.box(parent, Vector3(0.014, 0.09, 0.016), pos + Vector3(0.036, 0.055, 0), Kit.mat("#8a8d90", 0.3, 0.9), Vector3(0, 0, 0.5))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.016
	ring.outer_radius = 0.022
	C.mesh(parent, ring, Kit.mat("#d8b860", 0.25, 0.9), pos + Vector3(-0.032, 0.1, 0)).rotation.x = PI * 0.5


func _launcher(parent: Node3D, pos: Vector3, rot: Vector3) -> void:
	var n = C.node(parent, pos)
	n.rotation = rot
	var tube := Kit.mat("#55603a", 0.5, 0.35)
	var wood := Kit.mat("#8a4a22", 0.5)
	var dark := Kit.mat("#23251f", 0.35, 0.7)
	Kit.rod(n, Vector3(-0.48, 0, 0), Vector3(0.47, 0, 0), 0.042, tube, 14)
	Kit.rod(n, Vector3(-0.16, 0, 0), Vector3(0.14, 0, 0), 0.056, wood, 14)
	Kit.rod(n, Vector3(-0.68, 0, 0), Vector3(-0.48, 0, 0), 0.085, dark, 16, 0.045)
	Kit.rod(n, Vector3(0.47, 0, 0), Vector3(0.6, 0, 0), 0.045, tube, 12, 0.075)
	Kit.rod(n, Vector3(0.6, 0, 0), Vector3(0.78, 0, 0), 0.075, tube, 12, 0.01)
	Kit.box(n, Vector3(0.045, 0.13, 0.03), Vector3(0.12, -0.09, 0), dark, Vector3(0, 0, -0.2))
	Kit.box(n, Vector3(0.045, 0.12, 0.03), Vector3(-0.08, -0.085, 0), wood, Vector3(0, 0, -0.2))
	Kit.box(n, Vector3(0.1, 0.09, 0.02), Vector3(0.02, 0.085, 0), dark)


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "hold"))
	var floor_m = C.tex("incoming/polyhaven_doom/", "metal_plate_02", 0.8, Color(0.55, 0.57, 0.55))
	var skin = Kit.mat("#59665a", 0.65, 0.35)
	var rib = Kit.mat("#76847a", 0.45, 0.55)
	Kit.box(root, Vector3(3.3, 0.1, 10.2), Vector3(0, -0.05, -1.0), floor_m)
	for sx: float in [-0.62, 0.62]:
		Kit.box(root, Vector3(0.14, 0.03, 10.0), Vector3(sx, 0.015, -1.0), Kit.mat("#8a8e92", 0.3, 0.85))
		for k in 22:
			Kit.cyl(root, 0.045, 0.045, 0.14, Vector3(sx, 0.035, -5.8 + k * 0.45), Kit.mat("#c0c4c8", 0.25, 0.9), 10, Vector3(0, 0, PI * 0.5))
	# The curved fuselage: flat panels round the section, ribs every 0.85 m.
	var sec := [Vector2(1.6, 0.0), Vector2(1.72, 0.7), Vector2(1.68, 1.45), Vector2(1.38, 2.1), Vector2(0.8, 2.48),
		Vector2(0.0, 2.62), Vector2(-0.8, 2.48), Vector2(-1.38, 2.1), Vector2(-1.68, 1.45), Vector2(-1.72, 0.7), Vector2(-1.6, 0.0)]
	for i in sec.size() - 1:
		var a: Vector2 = sec[i]
		var b: Vector2 = sec[i + 1]
		var mid := (a + b) * 0.5
		var d := b - a
		var ang := atan2(d.y, d.x)
		var out := Vector2(d.y, -d.x).normalized()
		if out.dot(mid - Vector2(0, 1.2)) < 0:
			out = -out
		Kit.box(root, Vector3(d.length() + 0.03, 0.06, 10.0), Vector3(mid.x + out.x * 0.05, mid.y + out.y * 0.05, -1.0), skin, Vector3(0, 0, ang))
		for k in 12:
			Kit.box(root, Vector3(d.length() + 0.02, 0.09, 0.09), Vector3(mid.x - out.x * 0.02, mid.y - out.y * 0.02, -5.8 + k * 0.85), rib, Vector3(0, 0, ang))
	for sx: float in [-1.0, 1.0]:
		for k in 5:
			Kit.cyl(root, 0.2, 0.2, 0.06, Vector3(sx * 1.66, 1.45, -4.4 + k * 1.7), Kit.lit("#1c2c52", 1.0), 20, Vector3(0, 0, PI * 0.5))
			Kit.rod(root, Vector3(sx * 1.55, 2.0, -5.0 + k * 1.7), Vector3(sx * 1.55, 0.7, -4.2 + k * 1.7), 0.012, Kit.mat("#b0382a", 0.7), 5)
	Kit.box(root, Vector3(3.6, 2.8, 0.1), Vector3(0, 1.35, -6.05), skin)
	Kit.box(root, Vector3(0.85, 1.75, 0.06), Vector3(0, 0.9, -5.97), Kit.mat("#2c332e", 0.7, 0.4))
	for k in 3:
		var z := -4.0 + k * 3.2
		Kit.box(root, Vector3(0.34, 0.05, 0.16), Vector3(0, 2.55, z), Kit.lit("#ffd8a0", 3.0))
		Kit.omni(root, Vector3(0, 2.25, z), "#ffc890", 0.85, 3.6, k == 1, 0.7)
	Kit.omni(root, Vector3(-1.2, 2.0, 2.9), "#ff3820", 0.9, 3.0, false, 0.8)
	# Outside the ramp: moonlit night, a frame of fuselage, stars.
	var ramp = C.node(root, Vector3(0, 0.0, 4.0))
	Kit.box(ramp, Vector3(2.5, 0.09, 2.7), Vector3(0, -0.04, 1.33), floor_m)
	for sx: float in [-0.62, 0.62]:
		Kit.box(ramp, Vector3(0.14, 0.03, 2.7), Vector3(sx, 0.02, 1.33), Kit.mat("#8a8e92", 0.3, 0.85))
	ramp.rotation.x = 0.17
	var sky := Kit.shader("""
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
//NOISE
void fragment() {
	vec2 p = UV * vec2(40.0, 24.0);
	float cloud = smoothstep(0.45, 0.75, fbm(vec3(p * vec2(0.35, 0.9) + vec2(TIME * 0.0, 0.0), 2.0)));
	vec3 col = mix(vec3(0.012, 0.025, 0.07), vec3(0.07, 0.12, 0.27), smoothstep(0.1, 0.9, UV.y));
	col += cloud * vec3(0.06, 0.09, 0.18) * smoothstep(0.35, 0.8, UV.y);
	float star = step(0.992, h3(floor(vec3(p * 5.0, 1.0)))) * (1.0 - cloud) * step(UV.y, 0.55);
	ALBEDO = col + star * vec3(0.7);
}
""")
	Kit.quad(root, Vector2(40, 24), Vector3(0, 2.0, 16.0), sky, Vector3(0, PI, 0))
	Kit.omni(root, Vector3(1.0, 2.2, 6.2), "#7a98ff", 3.0, 6.0, true, 1.0)
	# Rifle boxes stacked on both sides; the open one on the left in front.
	for k in 9:
		var left := k % 2 == 0
		var pos := Vector3(-1.12 if left else 1.12, (k / 6) * 0.42, -4.8 + (k % 6) * 0.78)
		C.ammo_crate(root, pos, PI * 0.5 + C.h(k, 2) * 0.12 - 0.06, false)
		if k < 6:
			C.ammo_crate(root, pos + Vector3(0, 0.41, 0.03), PI * 0.5 + C.h(k, 4) * 0.14 - 0.07, false)
	var open = C.ammo_crate(root, Vector3(-0.78, 0.42, -0.55), PI * 0.5, true)
	C.ammo_crate(root, Vector3(-0.78, 0.0, -0.55), PI * 0.5, false)
	open["lid"].rotation.x = -1.95
	# Rocket launchers racked on the right.
	for k in 4:
		_launcher(root, Vector3(1.08, 0.98 + k * 0.2, -1.15 + k * 0.04), Vector3(0, PI * 0.5 + 0.03, 0.02))
	for sz: float in [-1.55, -0.65]:
		Kit.rod(root, Vector3(1.18, 0.0, sz), Vector3(1.18, 1.75, sz), 0.025, rib, 8)
	C.ammo_crate(root, Vector3(1.02, 0.0, -1.1), PI * 0.5, false)
	C.ammo_crate(root, Vector3(1.04, 0.42, -1.12), PI * 0.5 + 0.05, false)
	# Grenades in their box.
	var gbox = C.ammo_crate(root, Vector3(0.55, 0.0, 0.35), -0.35, false)
	gbox["root"].scale = Vector3(0.8, 0.9, 0.9)
	Kit.box(gbox["root"], Vector3(1.04, 0.1, 0.44), Vector3(0, 0.2, 0), Kit.mat("#c8a868", 1.0))
	for ix in 7:
		for iz in 3:
			_grenade(gbox["root"], Vector3(-0.42 + ix * 0.14, 0.31, -0.14 + iz * 0.14))
	_glid = gbox["lid"]
	# Folded parachutes by the ramp.
	for k in 5:
		Kit.slab(root, Vector3(0.62, 0.22, 0.5), 0.1, Vector3(-1.1, 0.11 + (k % 3) * 0.23, 2.2 + (k / 3) * 0.6), Kit.mat("#7d8350" if k % 2 else "#9a9468", 0.95))
		Kit.box(root, Vector3(0.64, 0.03, 0.06), Vector3(-1.1, 0.11 + (k % 3) * 0.23, 2.2 + (k / 3) * 0.6), Kit.mat("#3c2c1c", 0.8))
	# The pallet that goes out.
	_pallet = C.node(root, Vector3(0.0, 0.07, 2.35))
	Kit.box(_pallet, Vector3(1.3, 0.09, 1.15), Vector3(0, 0.05, 0), C.tex(C.BG, "weathered_brown_planks", 1.2, Color(0.8, 0.62, 0.42)))
	for k in 3:
		C.ammo_crate(_pallet, Vector3(0.0, 0.1 + k * 0.31, -0.02), PI * 0.02 * (k - 1), false)["root"].scale = Vector3(1.0, 0.8, 1.5)
	for sx: float in [-0.35, 0.35]:
		Kit.box(_pallet, Vector3(0.05, 0.99, 1.2), Vector3(sx, 0.52, 0), Kit.mat("#2e2a20", 0.9))
	_chute = C.parachute(root, 1.5, "#8a8c52", 4)
	_torch = Kit.spot(root, Vector3(0.1, 1.9, 1.9), Vector3(-0.8, 0.6, -0.6), "#fff0d0", 11.0, 8.0, 20.0, true, 2.2)
	Kit.omni(root, Vector3(-0.2, 1.35, 0.7), "#ffd8a8", 1.3, 2.4, false, 0.1)
	Kit.omni(root, Vector3(-0.1, 2.0, -1.0), "#ffd0a0", 0.7, 2.6, false, 0.2)
	# Bleach's briefcase.
	_case = C.node(root)
	var leather := Kit.mat("#3a1e12", 0.4, 0.2)
	Kit.slab(_case, Vector3(0.5, 0.34, 0.12), 0.04, Vector3.ZERO, leather)
	for sx: float in [-0.14, 0.14]:
		Kit.box(_case, Vector3(0.05, 0.04, 0.02), Vector3(sx, 0.09, 0.065), Kit.mat("#d8b860", 0.25, 0.9))
	var handle := TorusMesh.new()
	handle.inner_radius = 0.055
	handle.outer_radius = 0.075
	C.mesh(_case, handle, leather, Vector3(0, 0.2, 0)).rotation.x = PI * 0.5
	_cockpit(root)
	return root


func _cockpit(root: Node3D) -> void:
	var o := COCKPIT
	var panel = Kit.mat("#2c3c3a", 0.6, 0.4)
	var dark = Kit.mat("#121618", 0.5, 0.3)
	Kit.box(root, Vector3(4.0, 0.1, 4.4), o + Vector3(0, -0.05, 0.4), dark)
	Kit.box(root, Vector3(4.0, 3.2, 0.12), o + Vector3(0, 1.5, 2.0), Kit.mat("#4a5a54", 0.7, 0.3))
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.12, 3.2, 4.4), o + Vector3(sx * 1.55, 1.5, 0.4), Kit.mat("#3c4a46", 0.7, 0.3))
		for k in 3:
			Kit.box(root, Vector3(0.05, 0.6, 0.7), o + Vector3(sx * 1.47, 1.75, -0.7 + k * 0.85), Kit.lit("#182848", 1.0))
	Kit.box(root, Vector3(4.0, 0.12, 4.4), o + Vector3(0, 2.55, 0.4), dark)
	for ix in 14:
		for iz in 3:
			var c: String = ["#ffb040", "#40ff80", "#ff4030", "#80c8ff"][(ix * 3 + iz) % 4]
			var lamp := Kit.ball(root, 0.014, o + Vector3(-0.85 + ix * 0.13, 2.46, -0.35 + iz * 0.22), Kit.lit(c, 3.0), 8)
			if (ix + iz * 5) % 7 == 0:
				_blink.append(lamp)
	for ix in 10:
		Kit.box(root, Vector3(0.05, 0.06, 0.05), o + Vector3(-0.7 + ix * 0.155, 2.44, 0.4), Kit.mat("#8a8e90", 0.3, 0.8))
	# The front panel, low, with round dials; throttles between the seats.
	Kit.box(root, Vector3(2.9, 0.42, 0.3), o + Vector3(0, 0.55, -1.05), panel, Vector3(-0.35, 0, 0))
	for k in 12:
		var x := -1.25 + k * 0.227
		Kit.cyl(root, 0.075, 0.075, 0.02, o + Vector3(x, 0.79, -1.03), dark, 18, Vector3(PI * 0.5 - 0.7, 0, 0))
		Kit.rod(root, o + Vector3(x, 0.805, -1.015), o + Vector3(x + 0.045 * cos(k * 1.9), 0.805 + 0.03 * sin(k * 1.9), -1.015), 0.004, Kit.lit("#ffe0a0", 2.0), 4)
	for sx: float in [-0.62, 0.62]:
		Kit.slab(root, Vector3(0.55, 0.1, 0.5), 0.08, o + Vector3(sx, 0.4, -0.05), Kit.mat("#4a2a1a", 0.7))
		Kit.slab(root, Vector3(0.55, 0.65, 0.12), 0.05, o + Vector3(sx, 0.75, 0.28), Kit.mat("#4a2a1a", 0.7))
		var tm := TorusMesh.new()
		tm.inner_radius = 0.12
		tm.outer_radius = 0.15
		C.mesh(root, tm, dark, o + Vector3(sx, 0.74, -0.62)).rotation.x = PI * 0.5 - 0.3
	for k in 2:
		Kit.rod(root, o + Vector3(-0.06 + k * 0.12, 0.3, -0.35), o + Vector3(-0.06 + k * 0.12, 0.68, -0.55), 0.016, Kit.mat("#b0b4b8", 0.3, 0.9), 6)
		Kit.ball(root, 0.04, o + Vector3(-0.06 + k * 0.12, 0.69, -0.55), Kit.mat("#a02018", 0.4), 10)
	Kit.omni(root, o + Vector3(0, 1.9, -1.3), "#ffd0a0", 1.3, 4.0, true, 0.4)
	Kit.omni(root, o + Vector3(-1.2, 1.4, 1.0), "#4a78ff", 1.2, 3.5, false, 0.4)
	Kit.omni(root, o + Vector3(0.0, 0.95, -0.85), "#50ff90", 0.5, 1.8, false, 0.2)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	var torch: Array = _p.get("torch", [1e9, 1e9])
	var sweeping := t >= float(torch[0]) and t < float(torch[1])
	_torch.visible = sweeping
	if sweeping:
		var k := Motion.smooth(clampf((t - float(torch[0]) - 0.35) / 1.4, 0.0, 1.0))
		var aim := Vector3(-0.8, 0.75, -0.55).lerp(Vector3(1.08, 1.25, -1.1), k)
		var from := Vector3(0.1, 1.9, 1.7)
		_torch.look_at_from_position(gt * from, gt * aim, Vector3.UP)
	var lt := _t("lids")
	_glid.rotation.x = -2.0 * (Motion.out_back(clampf((t - lt) / 0.4, 0.0, 1.0)) if t > lt else 0.0)
	var i := 0
	for l: MeshInstance3D in _blink:
		l.visible = fmod(t * 1.3 + i * 0.37, 1.0) < 0.6
		i += 1
	var bleach = ctx["actor"].call(String(_p.get("bleach", ""))) if ctx.has("actor") else null
	_case.visible = false
	var case_at := Vector3(0, 0, 0)
	if bleach != null and bleach.visible:
		var ct := _t("case")
		var k := Motion.out_back(clampf((t - ct) / 0.45, 0.0, 1.0), 1.3) if t > ct else 0.0
		var fwd := Vector3(sin(bleach.rotation.y), 0, cos(bleach.rotation.y))
		var right := Vector3(cos(bleach.rotation.y), 0, -sin(bleach.rotation.y))
		var chest: Vector3 = bleach.bone_world("spine_03")
		var hp: Vector3 = chest + fwd * 0.34 + Vector3(0, lerpf(-0.34, -0.03, k), 0)
		bleach.aim_hand("r", hp + right * 0.27, 1.0)
		bleach.aim_hand("l", hp - right * 0.27, 1.0)
		case_at = inv * hp
		_case.position = case_at
		_case.rotation = Vector3(-0.1, bleach.rotation.y - gt.basis.get_euler().y, 0)
		_case.visible = true
	# The pallet: pushed along the rollers, tips over the ramp's end, snatched away by its chute.
	var pt := _t("push")
	var u := maxf(t - pt, 0.0)
	var z := 2.35 + 1.1 * u * u * 1.8 + 0.5 * u
	var y := 0.07
	var pitch := 0.0
	if z > 4.0:
		y = 0.07 - (minf(z, 6.7) - 4.0) * 0.17
		pitch = 0.17
	if z > 6.5:
		var over := z - 6.5
		y -= over * over * 0.22
		pitch = 0.17 + minf(over * 0.35, 1.1)
	_pallet.position = Vector3(0, y, z)
	_pallet.rotation = Vector3(pitch, 0, 0.03 * sin(u * 9.0) * minf(u, 1.0))
	_pallet.visible = z < 16.0
	var open := clampf((z - 6.6) / 2.5, 0.0, 1.0)
	_chute.visible = open > 0.0 and z < 16.0
	_chute.position = Vector3(0, y + 0.8, z + 0.1)
	_chute.rotation = Vector3(0.8 - 0.45 * open, 0, 0)
	_chute.scale = Vector3.ONE * (0.2 + 0.8 * Motion.out_back(open, 2.0))
	return {"rifles": gt * Vector3(-0.78, 0.75, -0.55), "launchers": gt * Vector3(1.08, 1.25, -1.1),
		"grenades": gt * Vector3(0.55, 0.35, 0.35), "case": gt * case_at, "pallet": gt * (_pallet.position + Vector3(0, 0.6, 0)),
		"cockpit": gt * (COCKPIT + Vector3(0, 1.2, 0.3))}
