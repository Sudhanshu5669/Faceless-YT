## The Union Carbide pesticide plant, Bhopal, 1984 (and its MIC control room), modelled in Blender
## (episodes/bhopal/blender/plant.py + control_room.py, exported by blender/export.py) and filmed here.
##
## The glTF carries geometry and material names only; every material is rebuilt from plant_materials.json with one
## world-triplanar shader (Poly Haven textures, tint, grime noise, corrugated sheet, emission), matching Blender.
## Coordinates: Godot (x, y, z) = Blender (x, z, -y). Place the gag at the world origin, unrotated.
##
## params (all times are word references, resolved to scene seconds):
##   night:      [[from, to], ...]   street lamps, floodlights, stack beacons on; room tube lights brighter
##   abandoned:  [[from, to], ...]   the plant today: tube lights dead, the safety tiles dusty grey
##   tiles_on:   [t1, t2, t3, t4]    each safety tile lights green (REFRIGERATION, SCRUBBER, FLARE, WATER CURTAIN)
##   tiles_off:  [t1, t2, t3, t4]    each tile goes dark again (or one time for all four)
##   tile_spans: [[[on, off], ...] x4] when given, each tile is lit exactly inside its spans (overrides the two above)
##   cutaway:    [[from, to], ...]   the concrete block over E610's south half is removed (tank in section)
##   open:       {"from", "to"}      instead of vanishing, the block (with its plate and sampling line) sinks into the
##                                   ground over this time, revealing the section (user, 2026-12-05)
##   fill:       {"from", "to"}      the liquid MIC rises in the section from empty to its level (else it is full)
##   counter:    {"from", "to", "value"}   the E610 level indicator rolls 00 -> value
##   gas:        {"from", "to"}      heavy vapour from E610's sampling valve: over the lip, down the face, pooling
## Anchors returned: room.panel (the safety tiles), e610.plate, e610.valve, e610.section, gate, mic.top, flare.tip,
## vgs.top, tower.top.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const DIR := "incoming/bhopal/models/"
const EMIT_SCALE := 0.45   # Blender emission strength -> Godot emission energy

const SHADER := """
shader_type spatial;
render_mode depth_draw_opaque;
uniform vec3 tint = vec3(0.6);
uniform float tint_mix = 1.0;
uniform float rough = 0.6;
uniform float metal = 0.0;
uniform bool has_tex = false;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grime_noise : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float scale = 1.0;
uniform float grime = 0.0;
uniform float corrugate = 0.0;
uniform vec3 corr_dir = vec3(1.0, 0.0, 0.0);
uniform vec3 emission = vec3(0.0);
uniform float emit = 0.0;
uniform float alpha = 1.0;
uniform float clip_y = 100000.0;
varying vec3 wpos;
varying vec3 wnrm;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
vec3 blendw(vec3 n) { vec3 b = pow(abs(n), vec3(4.0)); return b / (b.x + b.y + b.z); }
vec4 tri_a(vec3 p, vec3 b) { return texture(alb, p.zy) * b.x + texture(alb, p.xz) * b.y + texture(alb, p.xy) * b.z; }
vec4 tri_r(vec3 p, vec3 b) { return texture(rgh, p.zy) * b.x + texture(rgh, p.xz) * b.y + texture(rgh, p.xy) * b.z; }
vec4 tri_g(vec3 p, vec3 b) {
	return texture(grime_noise, p.zy) * b.x + texture(grime_noise, p.xz) * b.y + texture(grime_noise, p.xy) * b.z;
}
void fragment() {
	vec3 b = blendw(wnrm);
	vec3 p = wpos / scale;
	vec3 base = tint;
	float r = rough;
	vec3 n = wnrm;
	if (has_tex) {
		vec3 t = tri_a(p, b).rgb;
		base = mix(t, t * tint * 1.6, tint_mix);
		r = clamp(rough * (0.55 + 0.9 * tri_r(p, b).g), 0.03, 1.0);
		vec3 tx = texture(nor, p.zy).xyz * 2.0 - 1.0;
		vec3 ty = texture(nor, p.xz).xyz * 2.0 - 1.0;
		vec3 tz = texture(nor, p.xy).xyz * 2.0 - 1.0;
		vec3 nx = vec3(tx.xy + n.zy, abs(tx.z) * n.x);
		vec3 ny = vec3(ty.xy + n.xz, abs(ty.z) * n.y);
		vec3 nz = vec3(tz.xy + n.xy, abs(tz.z) * n.z);
		n = normalize(nx.zyx * b.x + ny.xzy * b.y + nz.xyz * b.z);
	}
	if (grime > 0.0) {
		float g = tri_g(wpos / 7.0, b).r;
		float g2 = tri_g(wpos / 1.3, b).r;
		base *= mix(1.0, 0.45 + 0.75 * g * (0.6 + 0.4 * g2), grime);
	}
	if (corrugate > 0.0) {
		float u = dot(wpos, corr_dir) * 6.2832 / corrugate;
		n = normalize(n + corr_dir * cos(u) * 0.55);
	}
	ALBEDO = base;
	ROUGHNESS = r;
	METALLIC = metal;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	EMISSION = emission * emit;
	ALPHA_PLACEHOLDER
}
"""

var _mats := {}
var _noise: Texture2D


const DOUBLE_SIDED := ["steel_tank"]   # seen from inside in the cutaway


func _shader(alpha: bool, double: bool = false) -> Shader:
	var code := SHADER.replace("ALPHA_PLACEHOLDER", "ALPHA = alpha; if (wpos.y > clip_y) { discard; }" if alpha else "")
	if alpha:
		code = code.replace("render_mode depth_draw_opaque;", "render_mode depth_draw_always, cull_disabled;")
	elif double:
		code = code.replace("render_mode depth_draw_opaque;", "render_mode depth_draw_opaque, cull_disabled;")
	var s := Shader.new()
	s.code = code
	return s


func _material(name: String, spec: Dictionary, shaders: Array) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	var a := float(spec.get("alpha", 1.0))
	m.shader = shaders[1] if a < 1.0 else (shaders[2] if name in DOUBLE_SIDED else shaders[0])
	var c: Array = spec.get("color", [0.6, 0.6, 0.6])
	m.set_shader_parameter("tint", Vector3(c[0], c[1], c[2]))
	m.set_shader_parameter("tint_mix", float(spec.get("tint_mix", 1.0)))
	m.set_shader_parameter("rough", float(spec.get("rough", 0.6)))
	m.set_shader_parameter("metal", float(spec.get("metal", 0.0)))
	m.set_shader_parameter("scale", float(spec.get("scale", 1.0)))
	m.set_shader_parameter("grime", float(spec.get("grime", 0.0)))
	m.set_shader_parameter("alpha", a)
	m.set_shader_parameter("grime_noise", _noise)
	var cor := float(spec.get("corrugate", 0.0))
	m.set_shader_parameter("corrugate", cor)
	m.set_shader_parameter("corr_dir", Vector3(0, 0, 1) if spec.get("wave_axis", "X") == "Y" else Vector3(1, 0, 0))
	if spec.get("albedo", "") != "":
		m.set_shader_parameter("has_tex", true)
		m.set_shader_parameter("alb", Kit.texture(spec["albedo"]))
		if spec.get("normal", "") != "":
			m.set_shader_parameter("nor", Kit.texture(spec["normal"], true))
		if spec.get("roughness", "") != "":
			m.set_shader_parameter("rgh", Kit.texture(spec["roughness"], true))
	var e = spec.get("emission")
	if e != null:
		m.set_shader_parameter("emission", Vector3(e[0], e[1], e[2]))
		m.set_shader_parameter("emit", float(spec.get("emit", 0.0)) * EMIT_SCALE)
	return m


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "plant"
	var n := FastNoiseLite.new()
	n.seed = 1984
	n.frequency = 0.012
	n.fractal_octaves = 4
	var nt := NoiseTexture2D.new()
	nt.noise = n
	nt.seamless = true
	nt.width = 512
	nt.height = 512
	nt.generate_mipmaps = true
	_noise = nt
	var specs: Dictionary = Paths.load_json(Paths.repo_path(DIR + "plant_materials.json"))["data"]
	var shaders := [_shader(false), _shader(true), _shader(false, true)]
	for k in specs:
		_mats[k] = _material(k, specs[k], shaders)
	var model := Kit.model(DIR + "plant.glb")
	model.name = "model"
	root.add_child(model)
	var missing := {}
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for s in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(s)
			var nm := src.resource_name if src else ""
			if _mats.has(nm):
				m.set_surface_override_material(s, _mats[nm])
			else:
				missing[nm] = true
	if not missing.is_empty():
		print("plant.gd: no material spec for ", missing.keys().slice(0, 12), " (", missing.size(), ")")
	var A: Dictionary = Paths.load_json(Paths.repo_path(DIR + "plant_anchors.json"))["data"]
	root.set_meta("anchors", A)
	_lights(root, A)
	_level_indicator(root, A)
	_gas(root, g)
	var surf := MeshInstance3D.new()
	surf.name = "e610_surface"
	var pm := PlaneMesh.new()
	pm.size = Vector2(1, 1)
	surf.mesh = pm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.72, 0.68, 0.42, 0.85)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.roughness = 0.04
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	surf.material_override = sm
	surf.visible = false
	root.add_child(surf)
	return root


# --- lights ----------------------------------------------------------------------------------------------------

func _lights(root: Node3D, A: Dictionary) -> void:
	var L := Node3D.new()
	L.name = "lights"
	root.add_child(L)
	# room: four tube lights (always on), a daylight fill from the windows, a glow in front of each safety tile
	var x0 := float(A["cr.x0"]) + 0.125
	var x1 := float(A["cr.x1"]) - 0.125
	var z0 := -float(A["cr.y1"]) + 0.125
	var z1 := -float(A["cr.y0"]) - 0.125
	var h := float(A["cr.h"])
	var k := 0
	for p in [Vector2(x0 + 3, z1 - 2.5), Vector2(x0 + 3, z0 + 2.5), Vector2(x0 + 8, z1 - 2.5), Vector2(x0 + 8, z0 + 2.5)]:
		var o := Kit.omni(L, Vector3(p.x, h - 0.35, p.y), Color("#e4f0ff"), 1.2, 7.5, k < 2)
		o.name = "tube_%d" % k
		k += 1
	var fill := Kit.omni(L, Vector3((x0 + x1) / 2, 2.0, z0 + 0.6), Color("#dfeaff"), 1.4, 9.0, false)
	fill.name = "window_fill"
	var fx := float(A["room.face_x"])
	var sz := float(A["room.safety_y_godot_z"])
	var tz: Array = A["room.tiles"]
	for i in 4:
		var o := Kit.omni(L, Vector3(fx + 0.25, float(tz[i]), sz), Color("#5cff7a"), 0.0, 1.4, false)
		o.name = "tile_glow_%d" % i
	# night: street lamps (sodium), floodlights on the MIC structure, red beacons on the stacks
	k = 0
	for p in A.get("lamps", []):
		var s := Kit.spot(L, Vector3(p[0], p[1] - 0.15, p[2]), Vector3(p[0], 0, p[2]), Color("#ffab55"), 0.0, 22.0, 60.0)
		s.name = "lamp_light_%d" % k
		k += 1
	k = 0
	for pr in [[Vector3(-9.5, 14, 6.5), Vector3(-3, 4, 2)], [Vector3(9.5, 14, 6.5), Vector3(3, 4, 0)],
			[Vector3(-17, 17, -6), Vector3(-17, 4, -9)]]:
		var s := Kit.spot(L, pr[0], pr[1], Color("#ffd29a"), 0.0, 40.0, 50.0)
		s.name = "flood_%d" % k
		k += 1
	k = 0
	for key in ["vgs.stack_top", "tower.top"]:      # none on the flare: a red light there reads as its flame
		var p: Array = A.get(key, [0, 0, 0])
		var b := Kit.omni(L, Vector3(p[0], p[1] + 0.6, p[2]), Color("#ff2a12"), 0.0, 12.0, false)
		b.name = "beacon_%d" % k
		Kit.ball(b, 0.2, Vector3(0, -0.3, 0), Kit.lit(Color("#ff2a12"), 6.0))
		k += 1


# --- the E610 cutaway: level indicator, liquid MIC ------------------------------------------------------------

func _level_indicator(root: Node3D, A: Dictionary) -> void:
	var e: Array = A["store.E610"]
	var H := float(A["store.H"])
	var x := float(e[0])
	var z := float(e[2]) - 0.9          # Blender cy + 0.9
	var li := Node3D.new()
	li.name = "level_indicator"
	li.position = Vector3(x, H, z)
	root.add_child(li)
	var body := Kit.mat(Color("#5c7066"), 0.5, 0.3)
	Kit.box(li, Vector3(0.08, 1.2, 0.08), Vector3(0, 0.6, -0.15), body)
	Kit.box(li, Vector3(0.72, 0.86, 0.3), Vector3(0, 1.43, 0), body)
	Kit.box(li, Vector3(0.6, 0.16, 0.01), Vector3(0, 1.72, 0.155), Kit.mat(Color("#e6e6dc"), 0.5))
	Kit.text(li, "E610  LEVEL", 0.085, Color("#111111"), Vector3(0, 1.72, 0.163), Vector3.ZERO, false)
	Kit.box(li, Vector3(0.52, 0.3, 0.01), Vector3(0, 1.37, 0.155), Kit.mat(Color("#0c0c0c"), 0.3))
	var c := Kit.text(li, "00", 0.26, Color("#fff2d6"), Vector3(0, 1.37, 0.165), Vector3.ZERO, true, 1.6)
	c.name = "counter"
	Kit.text(li, "TONNES", 0.08, Color("#e6e6dc"), Vector3(0, 1.13, 0.163), Vector3.ZERO, false)


# --- heavy gas from the sampling valve -----------------------------------------------------------------------

const GAS_N := 120
const GAS_LIFE := 1.9

func _gas(root: Node3D, g: Dictionary) -> void:
	var gas := Node3D.new()
	gas.name = "gas"
	root.add_child(gas)
	var m := ShaderMaterial.new()
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode depth_draw_never, cull_back, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D nz : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform float strength = 0.5;
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = texture(nz, wpos.xz * 0.35 + wpos.y * 0.21).r;
	ALBEDO = vec3(0.93, 0.94, 0.88);
	ALPHA = clamp(pow(facing, 2.4) * (0.3 + 0.9 * n) * strength, 0.0, 1.0);
	BACKLIGHT = vec3(0.5);
}
"""
	m.shader = s
	m.set_shader_parameter("nz", _noise)
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	mesh.material = m
	for i in GAS_N:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		gas.add_child(mi)


# --- pose ------------------------------------------------------------------------------------------------------

func _in(spans, t: float) -> bool:
	for s in spans:
		if t >= float(s[0]) and t < float(s[1]):
			return true
	return false


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var A: Dictionary = node.get_meta("anchors")
	var night := _in(p.get("night", []), t)
	var dead := _in(p.get("abandoned", []), t)      # today: power long gone, the tubes and the tiles dead
	var L := node.get_node("lights")
	for c in L.get_children():
		var nm := String(c.name)
		if nm.begins_with("lamp_light"):
			c.light_energy = 6.0 if night else 0.0
		elif nm.begins_with("flood"):
			c.light_energy = 9.0 if night else 0.0
		elif nm.begins_with("beacon"):
			c.light_energy = 0.8 if night else 0.0
			c.visible = night
		elif nm.begins_with("tube"):
			c.light_energy = 0.0 if dead else 0.9
		elif nm == "window_fill":
			c.light_energy = 0.0 if night else 1.4
	_mat_emit("lamp_glass", 40.0 if night else 0.0)
	# the four safety tiles
	var on: Array = p.get("tiles_on", [])
	var off = p.get("tiles_off", [])
	var spans: Array = p.get("tile_spans", [])
	for i in 4:
		var lit := i < on.size() and t >= float(on[i])
		if off is Array and i < off.size():
			lit = lit and t < float(off[i])
		elif not (off is Array):
			lit = lit and t < float(off)
		if i < spans.size():
			lit = _in(spans[i], t)
		_mat_emit("cr_tile%d" % i, (0.32 if night else 0.85) if lit else 0.0)
		if _mats.has("cr_tile%d" % i):   # a dead lamp is a dull grey window, so its going out reads at night too
			var tint := Vector3(0.78, 0.8, 0.76) if lit or not night else Vector3(0.1, 0.105, 0.1)
			if dead:
				tint = Vector3(0.1, 0.095, 0.085)
			(_mats["cr_tile%d" % i] as ShaderMaterial).set_shader_parameter("tint",
				tint)
		(L.get_node("tile_glow_%d" % i) as OmniLight3D).light_energy = (0.12 if night else 0.3) if lit else 0.0
	for i in 4:
		_mat_emit("cr_tube%d" % i, 0.0 if dead else 6.0)
	# cutaway: the block sinks (open) or vanishes; the liquid shows, rising (fill) or full
	var cut := _in(p.get("cutaway", []), t)
	var model := node.get_node("model")
	var sink := 0.0
	if cut and p.has("open"):
		var op: Dictionary = p["open"]
		sink = Motion.smooth(clampf((t - float(op["from"])) / maxf(0.01, float(op["to"]) - float(op["from"])), 0.0, 1.0))
	elif cut:
		sink = 1.0
	var block: Array = [model.find_child("E610_cut", true, false)]
	block.append_array(model.find_children("E610_sample*", "", true, false))
	block.append_array(model.find_children("E610_plate*", "", true, false))
	for c in block:
		if c == null:
			continue
		if not c.has_meta("y0"):
			c.set_meta("y0", c.position.y)
		c.position.y = float(c.get_meta("y0")) - 3.2 * sink
		c.visible = sink < 1.0
	var liq := model.find_child("E610_liquid", true, false)
	var e6: Array = A["store.E610"]
	var R := float(A["store.R"]) - 0.03
	var zc := float(e6[1])
	var full := zc - R + 0.72 * 2.0 * R
	var level := full
	if p.has("fill"):
		var fp: Dictionary = p["fill"]
		var k := Motion.smooth(clampf((t - float(fp["from"])) / maxf(0.01, float(fp["to"]) - float(fp["from"])), 0.0, 1.0))
		level = lerpf(zc - R - 0.01, full, k)
	if _mats.has("mic_liquid"):
		(_mats["mic_liquid"] as ShaderMaterial).set_shader_parameter("clip_y", level)
	if liq:
		liq.visible = cut
	var surf := node.get_node("e610_surface") as MeshInstance3D
	var dy := level - zc
	surf.visible = cut and level > zc - R + 0.02 and level < full - 0.001
	if surf.visible:
		var w := 2.0 * sqrt(maxf(0.0, R * R - dy * dy))
		surf.position = Vector3(float(e6[0]), level, float(e6[2]) - 2.48)
		surf.scale = Vector3(w, 1.0, 4.95)
	# hidden pieces: {"store_shade": [[from, to]], ...} (node name prefixes)
	var hide: Dictionary = p.get("hide", {})
	for prefix in hide:
		var h := _in(hide[prefix], t)
		for c in model.find_children(String(prefix) + "*", "", true, false):
			c.visible = not h
	# counter
	var ctr := node.get_node("level_indicator/counter") as Label3D
	if p.has("counter"):
		var cp: Dictionary = p["counter"]
		var k := Motion.smooth(clampf((t - float(cp["from"])) / maxf(0.01, float(cp["to"]) - float(cp["from"])), 0.0, 1.0))
		ctr.text = "%02d" % roundi(float(cp.get("value", 42)) * k)
	# gas
	_pose_gas(node, A, p, t)
	var e: Array = A["store.E610"]
	var v: Array = A["store.valve"]
	var fx := float(A["room.face_x"])
	return {"room.panel": Vector3(fx, 1.46, float(A["room.safety_y_godot_z"])),
			"e610.plate": Vector3(float(e[0]), 1.85, -float(A["store.y0"])),
			"e610.valve": Vector3(v[0], v[1], v[2]),
			"e610.section": Vector3(float(e[0]), float(e[1]), float(e[2])),
			"gate": _v(A, "gate.gate"), "mic.top": _v(A, "mic.top"), "flare.tip": _v(A, "flare.tip"),
			"vgs.top": _v(A, "vgs.stack_top"), "tower.top": _v(A, "tower.top")}


func _v(A: Dictionary, k: String) -> Vector3:
	var a: Array = A.get(k, [0, 0, 0])
	return Vector3(a[0], a[1], a[2])


func _mat_emit(name: String, v: float) -> void:
	if _mats.has(name):
		(_mats[name] as ShaderMaterial).set_shader_parameter("emit", v * EMIT_SCALE)


func _smooth(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func _pose_gas(node: Node3D, A: Dictionary, p: Dictionary, t: float) -> void:
	var gas := node.get_node("gas")
	if not p.has("gas"):
		for c in gas.get_children():
			c.visible = false
		return
	var gp: Dictionary = p["gas"]
	var t_from := float(gp["from"])
	var t_to := float(gp["to"])
	var v: Array = A["store.valve"]
	var vx := float(v[0])
	var vy := float(v[1])
	var vz := float(v[2])
	var lip := -float(A["store.y0"])     # the mound's south face (Godot +z side)
	var H := float(A["store.H"])
	var r := Kit.rng("e610_gas")
	for i in GAS_N:
		var dx := r.randf_range(-1.0, 1.0)
		var reach := r.randf_range(1.2, 3.4)
		var ts := t_from + (t_to - t_from) * float(i) / GAS_N
		var mi := gas.get_child(i) as MeshInstance3D
		var a := t - ts
		if a < 0.0:
			mi.visible = false
			continue
		mi.visible = true
		var pos: Vector3
		var rad: float
		if a < 0.35:
			var k := _smooth(a / 0.35)
			pos = Vector3(vx + dx * 0.15 * k, lerpf(vy - 0.05, H + 0.1, k), lerpf(vz, lip - 0.05, k))
			rad = 0.12 + 0.15 * k
		elif a < 0.85:
			var k := pow((a - 0.35) / 0.5, 1.8)
			pos = Vector3(vx + dx * (0.15 + 0.35 * k), H + 0.1 - (H - 0.05) * k, lip + 0.12 + 0.25 * k)
			rad = 0.27 + 0.25 * k
		else:
			var k := 1.0 - pow(1.0 - minf(1.0, (a - 0.85) / (GAS_LIFE - 0.85)), 2.5)
			pos = Vector3(vx + dx * (0.5 + 1.6 * k), 0.12, lip + 0.37 + reach * k)
			rad = 0.5 + 0.35 * k
		mi.position = pos
		mi.scale = Vector3(rad, rad * (0.55 if a >= 0.85 else 1.0), rad)
