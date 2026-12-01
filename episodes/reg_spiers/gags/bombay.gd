## Bombay (Santacruz) 1964 Airport Tarmac — scorching midday sun, heat shimmer, and one tiny upside-down crate.
## Local frame: upside-down crate at (0, 0, 0); huge concrete apron z -120..+60; palm line & terminal at z -48.
## params (times): rattle (crate shakes on "Upside down.")
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var C
var _p := {}
var _crate: Dictionary = {}
var _crate_holder: Node3D
var _plane: Dictionary = {}
var _shimmer: Array = []
var _dust: Array = []


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "bombay"))

	# Vast sun-bleached concrete apron
	var apron = C.tex(C.DM, "concrete_floor_worn_001", 0.08, Color(0.95, 0.88, 0.74))
	apron.roughness = 0.85
	Kit.box(root, Vector3(380.0, 0.2, 380.0), Vector3(0, -0.1, -60.0), apron)
	var red_earth := Kit.mat("#9c623c", 0.95)
	Kit.box(root, Vector3(380.0, 0.16, 160.0), Vector3(0, -0.11, -180.0), red_earth)

	# Yellow tarmac stand stripes & painted bay marker
	var yel := Kit.mat("#d8a620", 0.75)
	for sx: float in [-8.0, 8.0]:
		Kit.box(root, Vector3(0.28, 0.01, 46.0), Vector3(sx, 0.008, -16.0), yel)
	Kit.box(root, Vector3(16.28, 0.01, 0.28), Vector3(0, 0.008, 7.0), yel)

	# Distant 1960s Bombay terminal + control tower + palms along perimeter
	var plaster = C.tex(C.BG, "plastered_wall_04", 0.22, Color(0.94, 0.86, 0.72))
	var trim := Kit.mat("#7a4a30", 0.8)
	var term := Vector3(10.0, 0.0, -56.0)
	Kit.box(root, Vector3(44.0, 7.5, 12.0), term + Vector3(0, 3.75, 0), plaster)
	Kit.box(root, Vector3(46.0, 0.5, 14.0), term + Vector3(0, 7.75, 0.6), trim)
	for k in 9:
		Kit.box(root, Vector3(3.2, 3.4, 0.2), term + Vector3(-16.0 + k * 4.0, 3.2, 6.05), Kit.mat("#243440", 0.25, 0.7))
	Kit.box(root, Vector3(13.0, 1.3, 0.25), term + Vector3(0, 8.8, 6.1), Kit.mat("#1a3852", 0.6))
	Kit.text(root, "BOMBAY AIRPORT", 0.82, "#f6eed8", term + Vector3(0, 8.8, 6.26), Vector3.ZERO)

	# Control tower
	var tower := Vector3(-24.0, 0.0, -52.0)
	Kit.cyl(root, 1.6, 2.3, 18.0, tower + Vector3(0, 9.0, 0), plaster, 16)
	Kit.cyl(root, 3.3, 2.2, 2.8, tower + Vector3(0, 19.2, 0), Kit.mat("#30525a", 0.2, 0.8), 16)
	Kit.cyl(root, 3.9, 3.9, 0.4, tower + Vector3(0, 20.8, 0), trim, 16)

	# Coconut palms along tarmac edge
	for k in 10:
		C.palm(root, Vector3(-34.0 + k * 7.8, 0.0, -44.0 - C.h(k, 9) * 3.0), 7.5 + C.h(k, 10) * 3.0, k + 21)

	# Distant parked airliner on apron
	_plane = C.cargo_plane(root, {"skin": "#d6dad8", "stripe": "#b4281e"})
	_plane["root"].position = Vector3(-16.0, 0.0, -34.0)
	_plane["root"].rotation.y = 0.85

	# Hero upside-down crate right in the centre of the blazing apron
	_crate_holder = C.node(root, Vector3(0.0, 0.0, 0.0))
	_crate = C.spiers_crate(_crate_holder, {"arrows": true})
	_crate["root"].rotation.z = PI
	_crate["root"].position.y = 0.82

	# Rising heat-shimmer ribbons above asphalt
	var shim_shader := Kit.shader("""
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float phase = 0.0;
void fragment() {
	float wave = sin(UV.y * 28.0 - phase * 6.0 + UV.x * 10.0) * 0.5 + 0.5;
	float edge = sin(UV.x * PI) * smoothstep(0.0, 0.2, UV.y) * (1.0 - smoothstep(0.2, 1.0, UV.y));
	ALBEDO = vec3(1.0, 0.82, 0.45) * wave * edge * 0.18;
}
""")
	for k in 5:
		var sm := shim_shader.duplicate() as ShaderMaterial
		var q := QuadMesh.new()
		q.size = Vector2(3.2 + k * 0.9, 1.4)
		var mi: MeshInstance3D = C.mesh(root, q, sm, Vector3((k - 2) * 1.4, 0.72, -1.2 - k * 1.6))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_shimmer.append(sm)

	# Sun-baked dust puffs around crate base when it rattles
	for k in 6:
		var dm := Kit.mat("#d8c29a", 1.0)
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.albedo_color = Color(0.85, 0.76, 0.60, 0.55)
		var puff := Kit.ball(root, 0.07, Vector3.ZERO, dm, 8)
		puff.visible = false
		_dust.append(puff)

	# Subtle warm bounce light onto the underside/front stencil so "THIS SIDE UP" reads sharply
	Kit.omni(root, Vector3(0.6, 0.6, 1.4), "#ffe8b4", 1.1, 4.5, false, 0.4)
	return root


func pose(node: Node3D, _g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var gt := node.global_transform
	for k in _shimmer.size():
		(_shimmer[k] as ShaderMaterial).set_shader_parameter("phase", t + float(k) * 0.4)

	var tr := float(_p.get("rattle", 1e9))
	var dt := t - tr
	if dt >= 0.0 and dt < 0.75:
		var w := Motion.wobble(dt, 14.0, 5.5)
		_crate_holder.position.y = absf(sin(dt * 12.0)) * 0.045 * exp(-dt * 4.0)
		_crate_holder.rotation.z = w * 0.06
		_crate_holder.rotation.x = w * 0.03
	else:
		_crate_holder.position.y = 0.0
		_crate_holder.rotation = Vector3.ZERO

	var flip := float(_p["flip"])
	var turn := Motion.in_out(Motion.seg(t, flip - 0.71, flip)) * PI
	_crate["root"].rotation.z = turn
	_crate["root"].position.y = 0.75 * absf(sin(turn)) + 0.836 * maxf(0.0, -cos(turn))
	for i in 2:
		var worker = ctx["actor"].call(["bombay_a", "bombay_b"][i])
		if worker != null and worker.visible:
			var hand: Vector3 = _crate["root"].to_global(Vector3(-0.53 if i == 0 else 0.48, 0.75, -0.27))
			worker.aim_hand("l" if i == 0 else "r", hand, 1.0 - Motion.out_cubic(Motion.seg(t, flip, flip + 0.3)))
			worker.tilt_head(0.12 + 0.30 * sin(turn), -0.13)

	for i in _dust.size():
		var puff: MeshInstance3D = _dust[i]
		if dt >= 0.0 and dt < 0.45:
			puff.visible = true
			var u := dt / 0.45
			var ang := float(i) * TAU / float(_dust.size())
			var rad := 0.55 + 0.4 * Motion.out_cubic(u)
			puff.position = Vector3(cos(ang) * rad, 0.06 + 0.12 * u, sin(ang) * rad * 0.7)
			puff.scale = Vector3.ONE * (0.6 + 1.3 * u) * (1.0 - 0.5 * u)
			(puff.material_override as StandardMaterial3D).albedo_color.a = 0.55 * (1.0 - u)
		else:
			puff.visible = false

	return {"crate": gt * Vector3(0, 0.42, 0)}
