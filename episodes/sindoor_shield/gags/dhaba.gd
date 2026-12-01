## A highway dhaba in Punjab on the night of 10 May 2025: truckers watch the news on the wall TV, which carries
## Pakistan's claim that it destroyed India's S-400 (line 1; the TV picture is incoming/sindoor_shield/tex/tv_claim.png,
## built by make_textures.py: a paraphrased bulletin, no channel branding).
##
## An open shed under a corrugated tin roof on steel posts; the back wall painted bright turquoise with the dhaba's
## name; a string of coloured bulbs along the roof edge; a tube light; the clay tandoor with its glowing mouth; a gas
## stove with a big kettle steaming; steel tumblers on a table; two charpais (rope beds); the highway behind in the
## dark with headlights passing. Warm tungsten + tube-light green + the TV's cool glow.
##
## Local frame: the TV wall is the back wall (z = -2.6), the TV high on it facing +z; cameras stand at +z.
## params:
##   flicker  tube-light flicker strength (default 0.15)
## anchors: tv (screen centre), tandoor, kettle
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const PH := "incoming/polyhaven_doom/textures/"
const PP := "incoming/polyhaven_pokhran/textures/"
const TEXD := "incoming/sindoor_shield/tex/"
const TV_POS := Vector3(0.6, 2.55, -2.45)

const SCREEN_SHADER := """
shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2D tex : source_color, filter_linear_mipmap;
uniform float t = 0.0;
uniform float energy = 1.25;
void fragment() {
	vec3 c = texture(tex, UV).rgb;
	// Scanline shimmer and a soft roll, so the screen reads as live.
	float scan = 0.94 + 0.06 * sin(UV.y * 900.0 + t * 30.0);
	ALBEDO = c * energy * scan;
}
"""

const STEAM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
uniform float strength = 0.25;
void fragment() {
	float a = smoothstep(0.5, 0.0, length(UV - 0.5)) * strength * COLOR.a;
	ALBEDO = vec3(1.0, 0.95, 0.9) * a;
}
"""

var _screen: ShaderMaterial
var _tube: OmniLight3D
var _tandoor_light: OmniLight3D
var _steam: MultiMesh
var _cars: Array[Node3D] = []


func _surface(dir: String, name: String, scale: float, tint: String) -> StandardMaterial3D:
	return Kit.textured(dir + name + "_diff_2k.jpg", dir + name + "_nor_gl_2k.jpg", dir + name + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var ground := _surface(PP, "dry_ground_01", 0.35, "#9c8768")
	var wall := _surface(PH, "painted_plaster_wall", 0.45, "#2fb7b0")
	var tin := _surface(PH, "rusty_metal_02", 0.3, "#5e5953")
	var steel := Kit.mat("#8d939a", 0.35, 0.8)
	var wood := Kit.mat("#7a4f2c", 0.75)
	Kit.box(root, Vector3(80, 0.2, 60), Vector3(0, -0.1, 10), ground)
	# The shed: back wall, side wall, posts, the tin roof sloping toward the road.
	Kit.box(root, Vector3(9.0, 3.6, 0.3), Vector3(0, 1.8, -2.75), wall)
	Kit.box(root, Vector3(0.3, 3.4, 5.0), Vector3(-4.35, 1.7, -0.35), wall)
	Kit.box(root, Vector3(9.0, 0.5, 0.32), Vector3(0, 0.25, -2.58), Kit.mat("#c94f2a", 0.8))
	for x in [-4.2, -0.6, 3.0, 4.3]:
		Kit.rod(root, Vector3(x, 0, 2.3), Vector3(x, 3.1, 2.3), 0.05, steel, 8)
	Kit.box(root, Vector3(9.6, 0.05, 5.8), Vector3(0, 3.35, -0.2), tin, Vector3(deg_to_rad(-6), 0, 0))
	for i in 16:
		Kit.box(root, Vector3(0.04, 0.06, 5.8), Vector3(-4.6 + i * 0.6, 3.39, -0.2), tin, Vector3(deg_to_rad(-6), 0, 0))
	# The sign over the shed, the name on the wall.
	Kit.box(root, Vector3(5.2, 0.9, 0.08), Vector3(0, 4.05, 2.4), Kit.mat("#ffcf2e", 0.6))
	Kit.text(root, "PUNJABI DHABA", 0.48, "#b3121c", Vector3(0, 4.08, 2.46))
	Kit.text(root, "24 HRS  •  CHAI  •  PARANTHA", 0.2, "#fff4dc", Vector3(-1.6, 1.25, -2.58))
	# The TV on its wall bracket, tilted down toward the room.
	var tv := Node3D.new()
	tv.position = TV_POS
	tv.rotation = Vector3(deg_to_rad(-8), 0, 0)
	root.add_child(tv)
	Kit.slab(tv, Vector3(1.5, 0.88, 0.07), 0.02, Vector3.ZERO, Kit.mat("#121315", 0.35, 0.3))
	_screen = Kit.shader(SCREEN_SHADER)
	_screen.set_shader_parameter("tex", Kit.texture(TEXD + "tv_claim.png"))
	Kit.quad(tv, Vector2(1.42, 0.8), Vector3(0, 0, 0.04), _screen)
	Kit.box(root, Vector3(0.12, 0.12, 0.3), TV_POS + Vector3(0, 0, -0.18), Kit.mat("#2a2b2e", 0.5, 0.5))
	Kit.spot(root, TV_POS + Vector3(0, -0.2, 0.15), TV_POS + Vector3(0, -1.6, 3.0), "#9db8ff", 1.6, 6.0, 55.0, false, 0.3)
	# Coloured bulbs strung along the roof edge.
	var cols := ["#ffcf6b", "#ff5a4f", "#6bff8f", "#5fb0ff", "#ffcf6b", "#ff8ad0"]
	for i in 26:
		var x := -4.6 + i * 0.36
		var sag := 0.12 * sin(float(i % 7) / 6.0 * PI)
		Kit.ball(root, 0.045, Vector3(x, 3.02 - sag, 2.36), Kit.lit(cols[i % cols.size()], 3.0))
	for x in [-3.0, 0.0, 3.0]:
		Kit.omni(root, Vector3(x, 2.9, 2.2), "#ffb870", 0.55, 4.0, false, 0.4)
	# The tube light over the counter.
	Kit.box(root, Vector3(1.2, 0.05, 0.06), Vector3(-2.2, 3.05, -2.5), Kit.lit("#e9fff0", 2.5))
	_tube = Kit.omni(root, Vector3(-2.2, 2.9, -2.1), "#e2ffe6", 1.1, 6.0, true, 0.3)
	# The tandoor: a clay drum, its mouth glowing; its light flickers.
	var clay := Kit.mat("#a5653c", 0.9)
	Kit.cyl(root, 0.42, 0.5, 0.85, Vector3(-3.3, 0.425, 1.0), clay, 24)
	Kit.cyl(root, 0.3, 0.3, 0.02, Vector3(-3.3, 0.86, 1.0), Kit.lit("#ff6a1a", 4.0), 24)
	_tandoor_light = Kit.omni(root, Vector3(-3.3, 1.3, 1.0), "#ff7a2a", 1.6, 4.5, false, 0.6)
	# The counter, the stove and the steaming kettle, steel tumblers.
	Kit.box(root, Vector3(2.6, 0.95, 0.7), Vector3(-2.2, 0.475, -1.9), Kit.mat("#d9d3c6", 0.6))
	Kit.cyl(root, 0.25, 0.3, 0.35, Vector3(-2.6, 1.13, -1.9), steel, 20)
	Kit.cyl(root, 0.04, 0.04, 0.2, Vector3(-2.35, 1.22, -1.9), steel, 8, Vector3(0, 0, deg_to_rad(-50)))
	for i in 6:
		Kit.cyl(root, 0.04, 0.035, 0.11, Vector3(-1.9 + i * 0.12, 1.005, -1.75 + (i % 2) * 0.1), steel, 12)
	_steam = _steam_field(root, 40)
	# Two charpais: wooden frames with woven rope tops.
	for c in [[Vector3(1.6, 0, 0.9), 0.1], [Vector3(-0.8, 0, 1.4), -0.25]]:
		var n := Node3D.new()
		n.position = c[0]
		n.rotation = Vector3(0, c[1], 0)
		root.add_child(n)
		for sx in [-0.9, 0.9]:
			for sz in [-0.4, 0.4]:
				Kit.box(n, Vector3(0.07, 0.45, 0.07), Vector3(sx, 0.225, sz), wood)
		Kit.box(n, Vector3(1.95, 0.06, 0.9), Vector3(0, 0.45, 0), Kit.mat("#c9a978", 0.95))
	# The highway behind: dark tarmac, cat's eyes, headlights passing (pure in t).
	Kit.box(root, Vector3(120, 0.05, 9), Vector3(0, 0.03, 16), Kit.mat("#2a2a2c", 0.9))
	for i in 30:
		Kit.box(root, Vector3(1.2, 0.012, 0.12), Vector3(-60 + i * 4.2, 0.06, 16), Kit.mat("#d9d3b8", 0.8))
	for i in 4:
		var car := Node3D.new()
		root.add_child(car)
		Kit.ball(car, 0.12, Vector3(0, 0.8, 0.7), Kit.lit("#fff4d6", 6.0))
		Kit.ball(car, 0.12, Vector3(0, 0.8, -0.7), Kit.lit("#fff4d6", 6.0))
		Kit.box(car, Vector3(5.0, 2.2, 2.2), Vector3(-2.6, 1.6, 0), Kit.mat("#2b2620", 0.8))
		Kit.spot(car, Vector3(0.3, 0.8, 0), Vector3(12, 0.0, 0), "#fff1d0", 3.0, 26.0, 28.0, false, 0.6)
		_cars.append(car)
	return root


func _steam_field(root: Node3D, n: int) -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2(0.22, 0.22)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = q
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	var m := Kit.shader(STEAM_SHADER)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mm


func pose(node: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	if _screen != null:
		_screen.set_shader_parameter("t", t)
	var fl := float(p.get("flicker", 0.15))
	if _tube != null:
		_tube.light_energy = 1.1 * (1.0 - fl * (0.5 + 0.5 * sin(t * 47.0) * sin(t * 13.0)))
	if _tandoor_light != null:
		_tandoor_light.light_energy = 1.6 + 0.35 * sin(t * 9.0) + 0.2 * sin(t * 23.0 + 1.0)
	# Steam rises off the kettle spout in soft puffs.
	if _steam != null:
		var cam: Camera3D = node.get_viewport().get_camera_3d() if node.is_inside_tree() else null
		var basis := cam.global_transform.basis if cam != null else Basis()
		for i in _steam.instance_count:
			var life := fmod(t * 0.5 + float(i) / _steam.instance_count, 1.0)
			var pos := Vector3(-2.3 + sin(i * 2.3 + t) * 0.05 * life, 1.3 + life * 1.1, -1.9 + cos(i * 1.7) * 0.06 * life)
			_steam.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE * (0.5 + life * 1.6)), pos))
			_steam.set_instance_color(i, Color(1, 1, 1, (1.0 - life) * smoothstep(0.0, 0.15, life)))
	# Trucks pass on the highway, both ways, staggered.
	for i in _cars.size():
		var dir := 1.0 if i % 2 == 0 else -1.0
		var x := fmod(t * 14.0 * dir + i * 33.0 + 200.0, 120.0) - 60.0
		_cars[i].position = Vector3(x, 0, 14.5 if dir > 0 else 17.5)
		_cars[i].rotation = Vector3(0, 0.0 if dir > 0 else PI, 0)
	var o: Vector3 = (_ctx["holder"] as Node3D).position
	return {"tv": o + TV_POS + Vector3(0, 0, 0.05), "tandoor": o + Vector3(-3.3, 1.0, 1.0), "kettle": o + Vector3(-2.6, 1.3, -1.9)}
