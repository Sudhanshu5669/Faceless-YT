## Inside the wooden crate during the Bombay noon bake (shot: inside_upside).
## Built with slatted pine walls + 2.5 cm ventilation gaps where blinding sunbeams slice diagonally in,
## glowing dust motes, and rising sweat droplets (with camera rolled 180 deg, sweat visibly drips UPWARD).
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var C
var _p := {}
var _sweat: Array = []
var _motes: Array = []
var _beam_mats: Array = []
var _slit: StandardMaterial3D
var _sun_key: SpotLight3D
var _warm_fill: OmniLight3D


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "crate_in"))

	var wood = C.tex(C.BG, "weathered_brown_planks", 1.4, Color(0.76, 0.54, 0.34))
	var dark_wood = C.tex(C.BG, "weathered_brown_planks", 1.6, Color(0.54, 0.36, 0.22))
	var W := 1.48
	var H := 1.24
	var D := 1.80
	_slit = Kit.lit("#fff3d0", 4.6)

	# Floor (with +z end open behind the camera so nothing blocks the 38 mm lens)
	Kit.box(root, Vector3(W, 0.05, D), Vector3(0, -0.025, 0), dark_wood)
	# Back wall (-z) with horizontal slats + bright sunlit gaps
	for k in 5:
		var y := 0.12 + float(k) * 0.24
		Kit.box(root, Vector3(W, 0.19, 0.04), Vector3(0, y, -D * 0.5), wood)
		if k < 4:
			Kit.box(root, Vector3(W - 0.1, 0.032, 0.01), Vector3(0, y + 0.115, -D * 0.5 - 0.02), _slit)
	# Side walls (-x, +x) with sunlit slat gaps
	for sx: float in [-1.0, 1.0]:
		for k in 5:
			var y := 0.12 + float(k) * 0.24
			Kit.box(root, Vector3(0.04, 0.19, D), Vector3(sx * W * 0.5, y, 0), wood)
			if k < 4:
				Kit.box(root, Vector3(0.01, 0.032, D - 0.1), Vector3(sx * (W * 0.5 + 0.02), y + 0.115, 0), _slit)
	# Corner posts
	for sx: float in [-W * 0.48, W * 0.48]:
		Kit.box(root, Vector3(0.09, H, 0.09), Vector3(sx, H * 0.5, -D * 0.48), dark_wood)
	# Slatted lid (top at y = H) with bright sun gaps
	for k in 4:
		Kit.box(root, Vector3(W, 0.04, 0.38), Vector3(0, H, -0.68 + float(k) * 0.44), dark_wood)
		if k < 3:
			Kit.box(root, Vector3(W - 0.1, 0.01, 0.04), Vector3(0, H + 0.025, -0.46 + float(k) * 0.44), _slit)

	# Additive sunbeam shafts slicing diagonally across the interior
	var beam_sh := Kit.shader("""
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float alpha = 0.14;
void fragment() {
	float edge = smoothstep(0.0, 0.35, UV.x) * (1.0 - smoothstep(0.65, 1.0, UV.x));
	float fade = 1.0 - smoothstep(0.1, 1.0, UV.y);
	ALBEDO = vec3(1.0, 0.88, 0.62) * edge * fade * alpha;
}
""")
	for k in 4:
		var bm := beam_sh.duplicate() as ShaderMaterial
		var q := QuadMesh.new()
		q.size = Vector2(0.16, 1.35)
		var b: MeshInstance3D = C.mesh(root, q, bm, Vector3(-0.32 + float(k) * 0.22, 0.64, -0.25 - (k % 2) * 0.25))
		b.rotation = Vector3(0.18, 0.25, -0.35)
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_beam_mats.append(bm)

	# Glowing dust motes behind/around head (never directly in front of eyes/face)
	var mote_m := Kit.lit("#ffe6a8", 2.8)
	for k in 18:
		var sx := -1.0 if k % 2 == 0 else 1.0
		var mx: float = sx * (0.28 + float(C.h(k, 2)) * 0.34)
		var m := Kit.ball(root, 0.006 + 0.004 * float(C.h(k, 1)),
			Vector3(mx, 0.2 + float(C.h(k, 3)) * 0.9, -0.55 + float(C.h(k, 4)) * 0.35), mote_m, 5)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_motes.append(m)

	# Glossy sweat droplets that rise along +Y (so under camera roll 180 deg, they fall UPWARD!)
	var sw_m := Kit.mat("#a6ecff", 0.05, 0.2)
	sw_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sw_m.albedo_color = Color(0.75, 0.94, 1.0, 0.58)
	sw_m.emission_enabled = true
	sw_m.emission = Color("#7cd8ff")
	sw_m.emission_energy_multiplier = 0.55
	for k in 16:
		var drop := Kit.ball(root, 0.008 + 0.003 * C.h(k, 11), Vector3.ZERO, sw_m, 8, Vector3(0.7, 1.45, 0.7))
		_sweat.append(drop)

	# Warm raking sun key (kept soft near face so toon head keeps shading!) + deep amber rim
	_sun_key = Kit.spot(root, Vector3(-0.65, 1.15, 0.55), Vector3(0.0, 0.68, -0.15), "#ffba74", 1.1, 3.0, 42.0, true, 0.7)
	_warm_fill = Kit.omni(root, Vector3(0.45, 0.85, -0.65), "#ff7832", 1.6, 2.8, false, 0.4)
	return root


func pose(_node: Node3D, _g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var warm := Motion.out_cubic(Motion.seg(t, float(_p["flash"]), float(_p["flash"]) + 0.085))
	_slit.emission_energy_multiplier = 0.07 + warm * 4.45
	_slit.albedo_color = Color("#fff3d0") * (0.15 + warm * 0.85)
	_sun_key.light_energy = 0.36 + warm * 0.83
	_warm_fill.light_energy = 0.60 + warm * 0.85
	for m: ShaderMaterial in _beam_mats:
		m.set_shader_parameter("alpha", warm * 0.10)
	var reg = ctx["actor"].call(String(_p.get("reg", ""))) if ctx.has("actor") else null
	if reg != null and reg.visible:
		reg.sit_on_floor(0.28, 0.02)
		reg.tilt_head(0.12 + 0.05 * sin(t * 2.5), 0.06 * sin(t * 1.4))

	for k in _motes.size():
		var m: MeshInstance3D = _motes[k]
		var y: float = fmod(0.18 + float(C.h(k, 3)) * 0.9 + t * (0.06 + 0.04 * float(C.h(k, 5))), 1.05) + 0.12
		m.position.y = y
		var side := -1.0 if k % 2 == 0 else 1.0
		m.position.x = side * (0.28 + float(C.h(k, 2)) * 0.34) + sin(t * 1.5 + float(k)) * 0.014
		m.visible = warm > 0.1

	# Sweat droplets rise upward toward ceiling slats (which looks like falling UPWARD under roll 180!)
	for k in _sweat.size():
		var d: MeshInstance3D = _sweat[k]
		var cycle: float = fmod(t * (0.55 + 0.35 * float(C.h(k, 12))) + float(C.h(k, 13)), 1.0)
		var x: float = (float(C.h(k, 14)) - 0.5) * 0.62
		var z: float = -0.06 + float(C.h(k, 15)) * 0.20
		var y := lerpf(0.28, 1.15, cycle * cycle)
		d.position = Vector3(x, y, z)
		d.visible = reg != null and reg.visible and cycle > 0.05 and cycle < 0.95

	return {}
