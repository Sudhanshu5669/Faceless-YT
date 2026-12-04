## The night of 2-3 December 1984 at the MIC unit: the pieces the night's shots need, around gags/plant.gd (place this
## gag at the world origin too; positions are in the plant's Godot coordinates, see plant_anchors.json).
##
##   wall clock     Poly Haven wall_clock on the control room wall above the safety column; params.clock =
##                  [[time, "HH:MM"], ...] (the hands jump to each time; between keys they run at real speed)
##   pressure gauge big local dial on the panel left of the tiles: "E610 PRESSURE psig", needle keys params.pressure
##   temp gauge     on E610's top by the manway: "E610 TEMP °C", needle keys params.temperature
##   chiller        the MIC refrigeration unit beside the mound (compressor, chiller shell, pipes), dead: no frost
##   relief valve   on E610's vent nozzle; params.burst = time: it jolts and spits vapour
##   plume          from the vent stack top, params.plume = {"from"}: rises, bends downwind and sinks over the city
##   flushing       a hose on a bleeder of the filter line, params.flush = [from, to]: water spits at the joint
##   flare pipe     the cut-out corroded section lying at the flare tower's foot
##   sprays         hose crews at the stack, params.sprays = [from, to]: arcs that peak well below the stack top
##   siren          pole + horn by the gate; params.siren = [from, to]: the horn trembles while it wails
##   siren switch   power box with a lever on the control room wall; params.switch_off = time: the lever drops
## Anchors: clock, gauge, gauge.face, temp, chiller, valve, stack.top, flare.pipe, siren, switch, switch.lever, flush
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const PH := "incoming/polyhaven_pokhran/models/"
const PHD := "incoming/polyhaven_doom/models/"
const DIR := "incoming/bhopal/models/"

var A := {}
var gas_mat: ShaderMaterial
var water_mat: StandardMaterial3D


func build(g: Dictionary) -> Node3D:
	A = Paths.load_json(Paths.repo_path(DIR + "plant_anchors.json"))["data"]
	var root := Node3D.new()
	root.name = "night"
	_materials()
	_clock(root)
	_gauge(root, "gauge", Vector3(float(A["room.face_x"]) + 0.09, 1.92, float(A["room.safety_y_godot_z"]) - 0.68),
		Vector3(0, PI / 2, 0), 0.19, "E610 PRESSURE", "psig", 50.0)
	var e: Array = A["store.E610"]
	_gauge(root, "temp", Vector3(float(e[0]) - 0.9, float(A["store.H"]) + 0.75, float(e[2]) - 1.6), Vector3.ZERO, 0.13,
		"E610 TEMP", "°C", 50.0, true)
	_chiller(root)
	_caustic(root)
	_valve(root)
	_plume(root)
	_flush(root)
	_flare_pipe(root)
	_sprays(root)
	_siren(root)
	_switch(root)
	return root


func _materials() -> void:
	gas_mat = ShaderMaterial.new()
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode depth_draw_never, cull_back, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D nz : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform float strength = 0.55;
uniform vec3 tint = vec3(0.9, 0.92, 0.86);
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = texture(nz, wpos.xz * 0.08 + wpos.y * 0.05).r;
	ALBEDO = tint;
	ALPHA = clamp(pow(facing, 2.2) * (0.3 + 0.9 * n) * strength, 0.0, 1.0);
	BACKLIGHT = vec3(0.6);
}
"""
	gas_mat.shader = s
	var n := FastNoiseLite.new()
	n.seed = 1203
	n.frequency = 0.02
	var nt := NoiseTexture2D.new()
	nt.noise = n
	nt.seamless = true
	nt.generate_mipmaps = true
	gas_mat.set_shader_parameter("nz", nt)
	water_mat = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.85, 0.92, 1.0, 0.55)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.roughness = 0.05
	water_mat.emission_enabled = true
	water_mat.emission = Color(0.5, 0.55, 0.6)
	water_mat.emission_energy_multiplier = 0.4


# --- clock and gauges --------------------------------------------------------------------------------------------

func _clock(root: Node3D) -> void:
	var c := Kit.model(PH + "wall_clock/wall_clock_2k.gltf")
	c.name = "clock"
	# on the west wall above the board, over the safety column, facing into the room (+x)
	c.position = Vector3(float(A["cr.x0"]) + 0.15, 2.6, float(A["room.safety_y_godot_z"]))
	c.rotation = Vector3(0, PI / 2, 0)
	c.scale = Vector3.ONE * 0.85
	root.add_child(c)


func _gauge(root: Node3D, nm: String, pos: Vector3, rot: Vector3, r: float, title: String, unit: String, full: float,
		post: bool = false) -> void:
	var gnode := Node3D.new()
	gnode.name = nm
	gnode.position = pos
	gnode.rotation = rot
	root.add_child(gnode)
	if post:
		Kit.cyl(gnode, 0.025, 0.025, pos.y - float(A["store.H"]), Vector3(0, -(pos.y - float(A["store.H"])) * 0.5, -0.06),
			Kit.mat(Color("#55585c"), 0.5, 0.6))
	var bez := Kit.mat(Color("#1a1a1a"), 0.35, 0.6)
	Kit.cyl(gnode, r * 1.12, r * 1.12, 0.07, Vector3(0, 0, -0.035), bez, 40, Vector3(PI / 2, 0, 0))
	Kit.cyl(gnode, r, r, 0.01, Vector3(0, 0, 0.032), Kit.mat(Color("#f2efe4"), 0.4), 40, Vector3(PI / 2, 0, 0))
	var ink := Color("#151515")
	# ticks every 1/10 of the scale from -135° to +135°, numbers every 2 ticks
	for i in 11:
		var a := deg_to_rad(-135.0 + 27.0 * i)
		var p := Vector3(sin(a), cos(a), 0) * r * 0.82
		var tk := Kit.box(gnode, Vector3(0.006, r * 0.16, 0.004), p + Vector3(0, 0, 0.04), Kit.mat(ink, 0.6))
		tk.rotation = Vector3(0, 0, -a)
		if i % 2 == 0:
			Kit.text(gnode, "%d" % roundi(full * i / 10.0), r * 0.17, ink, Vector3(sin(a), cos(a), 0) * r * 0.6 + Vector3(0, 0, 0.041))
	Kit.text(gnode, unit, r * 0.13, ink, Vector3(0, -r * 0.3, 0.041))
	# the tag under the dial
	Kit.box(gnode, Vector3(r * 1.7, r * 0.34, 0.006), Vector3(0, -r * 1.38, 0.0), Kit.mat(Color("#e9e5d8"), 0.5, 0.2))
	Kit.text(gnode, title, r * 0.2, ink, Vector3(0, -r * 1.38, 0.005))
	var needle := Node3D.new()
	needle.name = "needle"
	needle.position = Vector3(0, 0, 0.046)
	gnode.add_child(needle)
	Kit.box(needle, Vector3(0.008, r * 0.86, 0.004), Vector3(0, r * 0.33, 0), Kit.mat(Color("#c0180c"), 0.4))
	Kit.cyl(needle, 0.016, 0.016, 0.01, Vector3(0, 0, 0.004), Kit.mat(Color("#222"), 0.3), 16, Vector3(PI / 2, 0, 0))
	# glass
	var gl := StandardMaterial3D.new()
	gl.albedo_color = Color(1, 1, 1, 0.08)
	gl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gl.roughness = 0.02
	gl.metallic_specular = 1.0
	Kit.cyl(gnode, r * 1.02, r * 1.02, 0.004, Vector3(0, 0, 0.06), gl, 40, Vector3(PI / 2, 0, 0))
	gnode.set_meta("full", full)


func _set_needle(node: Node3D, nm: String, v: float) -> void:
	var gn := node.get_node(nm)
	var full := float(gn.get_meta("full"))
	(gn.get_node("needle") as Node3D).rotation.z = -deg_to_rad(-135.0 + 270.0 * clampf(v / full, 0.0, 1.05))


# --- the refrigeration unit --------------------------------------------------------------------------------------

func _chiller(root: Node3D) -> void:
	var c := Node3D.new()
	c.name = "chiller"
	c.position = Vector3(-1.0, 0, 30.6)
	root.add_child(c)
	var skid := Kit.mat(Color("#3f4a44"), 0.7, 0.3)
	var paint := Kit.mat(Color("#6f8a7a"), 0.55, 0.2)
	var rust := Kit.mat(Color("#6b4a32"), 0.85, 0.2)
	Kit.box(c, Vector3(1.6, 0.2, 4.2), Vector3(0, 0.1, 0), skid)
	var comp := Kit.model(PHD + "old_military_compressor/old_military_compressor_2k.gltf")
	comp.position = Vector3(0, 0.2, 1.0)
	comp.rotation = Vector3(0, PI / 2, 0)
	comp.scale = Vector3.ONE * 1.25
	c.add_child(comp)
	# the chiller shell (shell-and-tube) on saddles, the motor, MIC lines to the mound
	Kit.cyl(c, 0.42, 0.42, 2.3, Vector3(0, 0.95, -1.0), paint, 32, Vector3(PI / 2, 0, 0))
	for z in [-1.8, -0.2]:
		Kit.box(c, Vector3(0.7, 0.55, 0.15), Vector3(0, 0.45, z), skid)
	Kit.cyl(c, 0.45, 0.45, 0.06, Vector3(0, 0.95, -2.18), rust, 32, Vector3(PI / 2, 0, 0))
	Kit.cyl(c, 0.45, 0.45, 0.06, Vector3(0, 0.95, 0.18), rust, 32, Vector3(PI / 2, 0, 0))
	Kit.rod(c, Vector3(0.25, 1.35, -1.6), Vector3(0.25, 2.2, -1.6), 0.06, paint)
	Kit.rod(c, Vector3(0.25, 2.2, -1.6), Vector3(1.6, 2.95, -1.6), 0.06, paint)
	Kit.rod(c, Vector3(-0.25, 1.35, -0.4), Vector3(-0.25, 2.4, -0.4), 0.06, paint)
	Kit.rod(c, Vector3(-0.25, 2.4, -0.4), Vector3(1.6, 3.05, -0.4), 0.06, paint)
	# nameplate (real equipment carries one)
	Kit.box(c, Vector3(0.36, 0.2, 0.01), Vector3(0.43, 0.95, -1.0), Kit.mat(Color("#c9c4b4"), 0.5, 0.4)).rotation = Vector3(0, PI / 2, 0)
	Kit.text(c, "REFRIGERATION", 0.035, Color("#1b1b1b"), Vector3(0.44, 0.99, -1.0), Vector3(0, PI / 2, 0), false)
	Kit.text(c, "30 TR", 0.03, Color("#1b1b1b"), Vector3(0.44, 0.93, -1.0), Vector3(0, PI / 2, 0), false)
	# cobwebs: thin pale sheets in two corners of the skid frame
	var web := StandardMaterial3D.new()
	web.albedo_color = Color(0.9, 0.9, 0.88, 0.22)
	web.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	web.cull_mode = BaseMaterial3D.CULL_DISABLED
	web.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	Kit.quad(c, Vector2(0.5, 0.4), Vector3(0.3, 0.55, -1.85), web, Vector3(0, 0.6, 0.4))
	Kit.quad(c, Vector2(0.4, 0.35), Vector3(-0.25, 1.5, -0.45), web, Vector3(0.3, -0.5, 0))


# --- the scrubber's caustic circulation pump, idle (the scrubber was on standby) -----------------------------------

func _caustic(root: Node3D) -> void:
	var c := Node3D.new()
	c.name = "caustic"
	c.position = Vector3(-15.6, 0, -6.6)
	c.rotation = Vector3(0, 0.5, 0)
	root.add_child(c)
	var skid := Kit.mat(Color("#3f4a44"), 0.7, 0.3)
	var blue := Kit.mat(Color("#2f5f8a"), 0.5, 0.3)
	var steel := Kit.mat(Color("#8b9096"), 0.45, 0.6)
	Kit.box(c, Vector3(0.9, 0.15, 1.7), Vector3(0, 0.075, 0), skid)
	Kit.cyl(c, 0.24, 0.24, 0.6, Vector3(0, 0.42, 0.35), blue, 24, Vector3(PI / 2, 0, 0))      # motor
	Kit.cyl(c, 0.27, 0.27, 0.05, Vector3(0, 0.42, 0.66), steel, 24, Vector3(PI / 2, 0, 0))
	Kit.cyl(c, 0.2, 0.2, 0.22, Vector3(0, 0.42, -0.25), blue, 24, Vector3(PI / 2, 0, 0))     # volute
	Kit.rod(c, Vector3(0, 0.42, -0.4), Vector3(0, 0.42, -1.4), 0.07, steel)
	Kit.rod(c, Vector3(0, 0.62, -0.25), Vector3(0, 1.6, -0.25), 0.06, steel)
	Kit.rod(c, Vector3(0, 1.6, -0.25), Vector3(-1.2, 1.6, -1.8), 0.06, steel)
	Kit.box(c, Vector3(0.5, 0.16, 0.01), Vector3(0, 0.2, 0.86), Kit.mat(Color("#e8e4d6"), 0.5))
	Kit.text(c, "CAUSTIC PUMP", 0.045, Color("#111"), Vector3(0, 0.2, 0.866))
	var gn := Node3D.new()
	c.add_child(gn)
	_gauge(gn, "flow", Vector3(0.35, 1.25, 0.1), Vector3.ZERO, 0.14, "CAUSTIC FLOW", "m3/h", 10.0, false)
	Kit.cyl(c, 0.02, 0.02, 1.15, Vector3(0.35, 0.575, 0.04), steel, 8)


# --- relief valve and the plume ------------------------------------------------------------------------------------

func _valve(root: Node3D) -> void:
	var e: Array = A["store.E610"]
	var v := Node3D.new()
	v.name = "valve"
	v.position = Vector3(float(e[0]) - 1.2, 3.83, float(e[2]) - 3.5)
	root.add_child(v)
	var red := Kit.mat(Color("#b3261a"), 0.45, 0.3)
	Kit.cyl(v, 0.11, 0.11, 0.08, Vector3(0, 0.0, 0), Kit.mat(Color("#444"), 0.4, 0.7), 20)
	Kit.cyl(v, 0.09, 0.12, 0.28, Vector3(0, 0.08, 0), red, 20)
	Kit.cyl(v, 0.05, 0.07, 0.3, Vector3(0, 0.36, 0), red, 16)
	Kit.cyl(v, 0.03, 0.03, 0.08, Vector3(0, 0.66, 0), Kit.mat(Color("#222"), 0.4, 0.6), 12)
	Kit.rod(v, Vector3(0.0, 0.18, 0), Vector3(0.0, 0.18, -1.2), 0.09, Kit.mat(Color("#8a8f94"), 0.4, 0.6))
	Kit.box(v, Vector3(0.18, 0.08, 0.005), Vector3(0, 0.22, 0.12), Kit.mat(Color("#e8e4d6"), 0.5))
	Kit.text(v, "PSV", 0.05, Color("#111"), Vector3(0, 0.22, 0.125))
	var puff := Node3D.new()
	puff.name = "puff"
	v.add_child(puff)
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.material = gas_mat
	for i in 48:
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		puff.add_child(mi)


const PLUME_N := 150
const PLUME_LIFE := 7.0

func _plume(root: Node3D) -> void:
	var p := Node3D.new()
	p.name = "plume"
	root.add_child(p)
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 20
	sm.rings = 10
	sm.material = gas_mat
	for i in PLUME_N:
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		p.add_child(mi)


# --- flushing, flare pipe, sprays, siren, switch ---------------------------------------------------------------

func _flush(root: Node3D) -> void:
	# a ground-level line along the pipe rack with a bleeder; a hose from a hydrant clamped to it
	var f := Node3D.new()
	f.name = "flush"
	f.position = Vector3(-1.5, 0, 9.4)
	root.add_child(f)
	var steel := Kit.mat(Color("#8b9096"), 0.45, 0.6)
	var red := Kit.mat(Color("#a52a1c"), 0.5, 0.2)
	Kit.rod(f, Vector3(-12, 0.9, 0), Vector3(10, 0.9, 0), 0.16, steel)
	for x in [-10.0, -5.0, 0.0, 5.0]:
		Kit.box(f, Vector3(0.12, 0.85, 0.3), Vector3(x, 0.42, 0), Kit.mat(Color("#555"), 0.6, 0.4))
	Kit.cyl(f, 0.13, 0.13, 0.06, Vector3(0.6, 0.9, 0), steel, 20, Vector3(0, 0, PI / 2))
	Kit.cyl(f, 0.035, 0.035, 0.3, Vector3(0.0, 0.9, 0.0), steel, 12)
	Kit.cyl(f, 0.06, 0.06, 0.05, Vector3(0.0, 1.22, 0.0), red, 12)
	# hose: a sagging curve from a hydrant 4 m away to the bleeder
	var hose := Kit.mat(Color("#2b2b2b"), 0.7)
	var pts: Array[Vector3] = []
	for i in 13:
		var k := float(i) / 12.0
		pts.append(Vector3(lerpf(4.0, 0.05, k), lerpf(0.9, 1.26, k) - sin(k * PI) * 0.75 + (0.1 if k < 0.08 else 0.0), lerpf(2.6, 0.08, k)))
	for i in pts.size() - 1:
		Kit.rod(f, pts[i], pts[i + 1], 0.045, hose)
	Kit.cyl(f, 0.12, 0.14, 0.9, Vector3(4.0, 0.45, 2.6), Kit.mat(Color("#b52b1d"), 0.5, 0.2), 16)
	Kit.omni(f, Vector3(1.2, 3.4, 1.4), Color("#ffc27a"), 2.2, 9.0, true)
	var spray := Node3D.new()
	spray.name = "spray"
	f.add_child(spray)
	var dm := SphereMesh.new()
	dm.radius = 0.018
	dm.height = 0.036
	dm.material = water_mat
	for i in 260:
		var mi := MeshInstance3D.new()
		mi.mesh = dm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spray.add_child(mi)


func _flare_pipe(root: Node3D) -> void:
	var rust := Kit.textured("incoming/polyhaven_doom/textures/rusty_metal_02_diff_2k.jpg",
		"incoming/polyhaven_doom/textures/rusty_metal_02_nor_gl_2k.jpg", "incoming/polyhaven_doom/textures/rusty_metal_02_rough_2k.jpg",
		Vector3(0.8, 0.8, 0.8), Color.WHITE, true)
	var p := Node3D.new()
	p.name = "flare_pipe"
	p.position = Vector3(-26.5, 0, -17.5)
	root.add_child(p)
	Kit.rod(p, Vector3(-2.2, 0.22, 0.3), Vector3(2.2, 0.22, -0.4), 0.42, rust)
	Kit.cyl(p, 0.32, 0.32, 0.05, Vector3(-2.2, 0.22, 0.3), rust, 20, Vector3(0, 0, PI / 2))
	Kit.cyl(p, 0.32, 0.32, 0.05, Vector3(2.2, 0.22, -0.4), rust, 20, Vector3(0, 0, PI / 2))
	for x in [-1.2, 1.2]:
		Kit.box(p, Vector3(0.15, 0.1, 0.7), Vector3(x, 0.05, 0), Kit.mat(Color("#5b4a3a"), 0.9))
	# a work lamp on the tower's foot lights the pipe and the lattice from below
	Kit.omni(p, Vector3(1.5, 3.0, 2.0), Color("#ffc890"), 3.0, 14.0, true)


const CREWS := [Vector3(-21.0, 0, -12.5), Vector3(-23.2, 0, -10.0), Vector3(-20.4, 0, -15.2)]
const DROPS := 240

func _sprays(root: Node3D) -> void:
	var s := Node3D.new()
	s.name = "sprays"
	root.add_child(s)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var dm := SphereMesh.new()
	dm.radius = 0.09
	dm.height = 0.18
	dm.radial_segments = 8
	dm.rings = 4
	dm.material = water_mat
	mm.mesh = dm
	mm.instance_count = CREWS.size() * DROPS
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "drops"
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.add_child(mmi)
	for c in CREWS:
		Kit.cyl(s, 0.12, 0.14, 0.9, c + Vector3(1.6, 0.45, 1.2), Kit.mat(Color("#b52b1d"), 0.5, 0.2), 16)


func _siren(root: Node3D) -> void:
	var s := Node3D.new()
	s.name = "siren"
	s.position = Vector3(-6.0, 0, 69.0)
	root.add_child(s)
	var steel := Kit.mat(Color("#9a9fa4"), 0.5, 0.5)
	Kit.cyl(s, 0.14, 0.2, 12.0, Vector3(0, 6.0, 0), steel, 12)
	Kit.box(s, Vector3(1.6, 0.12, 0.12), Vector3(0, 11.6, 0), steel)
	var horn := Node3D.new()
	horn.name = "horn"
	horn.position = Vector3(0, 12.4, 0)
	s.add_child(horn)
	var grey := Kit.mat(Color("#9aa0a4"), 0.45, 0.5)
	Kit.cyl(horn, 0.32, 0.32, 0.55, Vector3(0, -0.2, 0), grey, 24)
	Kit.cyl(horn, 0.36, 0.36, 0.08, Vector3(0, 0.35, 0), grey, 24)
	for a in 4:
		var d := Vector3(sin(a * PI / 2), 0, cos(a * PI / 2))
		Kit.cyl(horn, 0.1, 0.24, 0.42, d * 0.45 + Vector3(0, 0.07, 0), grey, 16, Vector3(PI / 2, a * PI / 2, 0))
	Kit.box(s, Vector3(0.4, 0.5, 0.25), Vector3(0, 2.0, 0.2), Kit.mat(Color("#4d5a52"), 0.6, 0.3))
	# the gate's sodium lamp on the same pole lights the horn from below
	var lamp := Kit.spot(s, Vector3(0.6, 9.5, 0.6), Vector3(0, 12.4, 0), Color("#ffb066"), 6.0, 8.0, 50.0)
	lamp.name = "horn_light"
	Kit.omni(s, Vector3(1.2, 4.0, 1.5), Color("#ffb066"), 1.6, 9.0)
	Kit.box(s, Vector3(0.9, 0.08, 0.08), Vector3(0.4, 9.45, 0.4), steel)


func _switch(root: Node3D) -> void:
	var w := Node3D.new()
	w.name = "switch"
	# on the east wall by the door, facing into the room (-x)
	w.position = Vector3(float(A["cr.x1"]) - 0.16, 0.78, -float(A["cr.y0"]) - 3.2)
	w.rotation = Vector3(0, -PI / 2, 0)
	root.add_child(w)
	var box := Kit.model(PHD + "power_box_01/power_box_01_2k.gltf")
	box.scale = Vector3.ONE * 1.3
	w.add_child(box)
	Kit.box(w, Vector3(0.36, 0.1, 0.005), Vector3(0, 0.42, 0.14), Kit.mat(Color("#e6e1d2"), 0.5))
	Kit.text(w, "SIREN", 0.06, Color("#a3120a"), Vector3(0, 0.42, 0.145))
	var lever := Node3D.new()
	lever.name = "lever"
	lever.position = Vector3(0.24, 0.05, 0.12)
	w.add_child(lever)
	Kit.box(lever, Vector3(0.03, 0.22, 0.03), Vector3(0, 0.11, 0), Kit.mat(Color("#222"), 0.4, 0.5))
	Kit.ball(lever, 0.035, Vector3(0, 0.23, 0), Kit.mat(Color("#b8180e"), 0.4))


# --- pose ------------------------------------------------------------------------------------------------------

func _hm(s: String) -> float:
	var p := s.split(":")
	return float(p[0]) * 60.0 + float(p[1])


func _keyed(keys: Array, t: float, default: float) -> float:
	## [[t, v], ...]: eased between keys (gauges)
	if keys.is_empty():
		return default
	if t <= float(keys[0][0]):
		return float(keys[0][1])
	for i in range(1, keys.size()):
		if t < float(keys[i][0]):
			var k := (t - float(keys[i - 1][0])) / maxf(0.01, float(keys[i][0]) - float(keys[i - 1][0]))
			return lerpf(float(keys[i - 1][1]), float(keys[i][1]), Motion.smooth(k))
	return float(keys[-1][1])


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	# clock: the last key at or before t, running at real speed from there
	var minutes := 22.0 * 60.0 + 40.0
	for k in p.get("clock", []):
		if t >= float(k[0]):
			minutes = _hm(String(k[1])) + (t - float(k[0])) / 60.0
	var clk := node.get_node("clock")
	var hh := clk.find_child("wall_clock_hours_hand", true, false) as Node3D
	var mh := clk.find_child("wall_clock_minute_hand", true, false) as Node3D
	var sh := clk.find_child("wall_clock_second_hand", true, false) as Node3D
	# the model's hands rest at these clockwise angles from 12 (from their mesh extents), not at 12
	if hh:
		hh.rotation.z = deg_to_rad(306.0) - TAU * fmod(minutes / 720.0, 1.0)
	if mh:
		mh.rotation.z = deg_to_rad(60.0) - TAU * fmod(minutes / 60.0, 1.0)
	if sh:
		sh.rotation.z = deg_to_rad(59.0) - TAU * fmod(t / 60.0, 1.0)
	_set_needle(node, "gauge", _keyed(p.get("pressure", []), t, 2.0))
	_set_needle(node, "temp", _keyed(p.get("temperature", []), t, 15.0))
	# relief valve jolt and spit
	var v := node.get_node("valve") as Node3D
	var e: Array = A["store.E610"]
	var base := Vector3(float(e[0]) - 1.2, 3.83, float(e[2]) - 3.5)
	v.position = base
	var puff := v.get_node("puff")
	if p.has("burst") and t >= float(p["burst"]):
		var a := t - float(p["burst"])
		v.position = base + Vector3(sin(a * 70.0), 0.4 * abs(sin(a * 55.0)), cos(a * 63.0)) * 0.03 * exp(-a * 2.5)
		var r := Kit.rng("psv")
		for i in puff.get_child_count():
			var mi := puff.get_child(i) as MeshInstance3D
			var age := fmod(a + float(i) / puff.get_child_count() * 1.6, 1.6)
			mi.visible = a > 0.02 and age <= a + 0.001
			var dir := Vector3(r.randf_range(-0.35, 0.35), 1.0, r.randf_range(-0.35, 0.35)).normalized()
			# a jet that slows (heavy gas): fast out of the valve, then it slumps and spreads
			var up := 3.2 * (1.0 - exp(-age * 3.0)) - 0.9 * age * age
			mi.position = Vector3(0, 0.66, 0) + dir * up + Vector3(dir.x, 0, dir.z) * age * 1.4
			var rad := 0.1 + age * 0.75
			mi.scale = Vector3.ONE * rad
	else:
		for c in puff.get_children():
			c.visible = false
	_pose_plume(node, p, t)
	_pose_flush(node, p, t)
	_pose_sprays(node, p, t)
	# siren horn trembles while it wails
	var horn := node.get_node("siren/horn") as Node3D
	var wail = p.get("siren", [])
	var on: bool = wail is Array and wail.size() == 2 and t >= float(wail[0]) and t < float(wail[1])
	horn.position = Vector3(0, 12.4, 0) + (Vector3(sin(t * 91.0), 0, cos(t * 77.0)) * 0.012 if on else Vector3.ZERO)
	# the switch lever: up (on), drops on switch_off
	var lever := node.get_node("switch/lever") as Node3D
	var off_k := 0.0
	if p.has("switch_off"):
		off_k = Motion.smooth(clampf((t - float(p["switch_off"])) / 0.18, 0.0, 1.0))
	lever.rotation.x = lerpf(0.0, PI * 0.8, off_k)
	var sw := node.get_node("switch") as Node3D
	var lever_tip := sw.position + sw.basis * (lever.position + Vector3(0, 0.23, 0).rotated(Vector3.RIGHT, lever.rotation.x))
	# hand contacts: {"actor", "from", "to", "target": "gauge" | "lever", "taps": n}
	for hc in p.get("hands", []):
		if t < float(hc["from"]) or t > float(hc["to"]):
			continue
		var a = ctx["actor"].call(String(hc["actor"]))
		if a == null:
			continue
		var w := Motion.smooth(clampf((t - float(hc["from"])) / 0.3, 0.0, 1.0)) * Motion.smooth(clampf((float(hc["to"]) - t) / 0.3, 0.0, 1.0))
		var target := lever_tip
		if hc.get("target", "") == "gauge":
			var gn := node.get_node("gauge") as Node3D
			var tap := 0.0
			if int(hc.get("taps", 0)) > 0:
				tap = maxf(0.0, sin((t - float(hc["from"])) * TAU * 2.2)) * 0.04
			target = gn.position + Vector3(0.12 + tap, -0.02, 0.0)
		a.aim_hand(String(hc.get("side", "r")), target, w)
	return {"clock": clk.global_position if clk.is_inside_tree() else clk.position,
			"gauge": node.get_node("gauge").position, "temp": node.get_node("temp").position,
			"chiller": node.get_node("chiller").position, "valve": base,
			"stack.top": _v("vgs.stack_top"), "flare.pipe": node.get_node("flare_pipe").position,
			"siren": node.get_node("siren").position + Vector3(0, 12.4, 0), "switch": sw.position,
			"switch.lever": lever_tip,
			"flush": node.get_node("flush").position + Vector3(0, 0.9, 0),
			"caustic": node.get_node("caustic").position + Vector3(0, 0.8, 0)}


func _v(k: String) -> Vector3:
	var a: Array = A.get(k, [0, 0, 0])
	return Vector3(a[0], a[1], a[2])


func _pose_plume(node: Node3D, p: Dictionary, t: float) -> void:
	var pl := node.get_node("plume")
	var top := _v("vgs.stack_top")
	if not p.has("plume") or t < float(p["plume"]["from"]):
		for c in pl.get_children():
			c.visible = false
		return
	var t0 := float(p["plume"]["from"])
	var r := Kit.rng("plume")
	var wind := Vector3(0.55, 0, 1.0).normalized()       # toward the city (south-east of the plant: +x +z here)
	for i in PLUME_N:
		var jx := r.randf_range(-1, 1)
		var jz := r.randf_range(-1, 1)
		var size := r.randf_range(0.8, 1.25)
		var mi := pl.get_child(i) as MeshInstance3D
		# blob i leaves the stack top at t0 + i * spacing, repeating
		var age := fmod(t - t0 + PLUME_LIFE - float(i) * PLUME_LIFE / PLUME_N, PLUME_LIFE)
		var since := t - t0
		if age > since:
			mi.visible = false
			continue
		mi.visible = true
		var k := age / PLUME_LIFE
		var up := 6.0 * (1.0 - exp(-age * 1.6))                  # the jet's rise, then heavy: it sinks
		var sink := 5.5 * pow(maxf(0.0, age - 1.2), 1.35)
		var dist := 2.5 * age + 1.4 * age * age
		mi.position = top + Vector3(0, up - sink, 0) + wind * dist + Vector3(jx, 0, jz) * (0.6 + 2.2 * k)
		mi.position.y = maxf(mi.position.y, 1.0 + 2.0 * k)
		var rad := (1.1 + 4.5 * k) * size
		mi.scale = Vector3(rad, rad * 0.8, rad)


func _pose_flush(node: Node3D, p: Dictionary, t: float) -> void:
	var sp := node.get_node("flush/spray")
	var span = p.get("flush", [])
	var on: bool = span is Array and span.size() == 2 and t >= float(span[0]) and t < float(span[1])
	var r := Kit.rng("flush")
	for i in sp.get_child_count():
		var mi := sp.get_child(i) as MeshInstance3D
		mi.visible = on
		if not on:
			continue
		var ph := fmod(t * 1.8 + float(i) / sp.get_child_count(), 1.0)
		var d := Vector3(r.randf_range(-1, 1), r.randf_range(0.2, 1.0), r.randf_range(-1, 1)).normalized()
		var sp0 := r.randf_range(0.8, 1.6)
		mi.position = Vector3(0.0, 1.25, 0.05) + d * ph * sp0 * 0.5 + Vector3(0, -2.5 * ph * ph * 0.5, 0)


func _pose_sprays(node: Node3D, p: Dictionary, t: float) -> void:
	var mmi := node.get_node("sprays/drops") as MultiMeshInstance3D
	var mm := mmi.multimesh
	var span = p.get("sprays", [])
	var on: bool = span is Array and span.size() == 2 and t >= float(span[0]) and t < float(span[1])
	mmi.visible = on
	if not on:
		return
	var top := _v("vgs.stack_top")
	var since := t - float(span[0])
	for c in CREWS.size():
		var nozzle: Vector3 = CREWS[c] + Vector3(0, 1.3, 0)
		var target := Vector3(top.x, 0, top.z) + Vector3(0.8 * (c - 1), 0, 0)
		var horiz := (target - nozzle)
		horiz.y = 0
		var dist := horiz.length() * 0.92
		var dir := horiz.normalized()
		var peak := 11.0 + 1.5 * c        # the curtains reached ~10 m; the gas left the stack ~33 m up (research F8)
		for i in DROPS:
			var u := fmod(float(i) / DROPS + t * 0.55, 1.0)
			var visible := u < minf(1.0, since * 0.9)
			var y := 4.0 * peak * u * (1.0 - u)
			var pos := nozzle + dir * dist * u + Vector3(0, y, 0)
			var sc := (0.6 + 1.6 * u) if visible else 0.0
			mm.set_instance_transform(c * DROPS + i, Transform3D(Basis().scaled(Vector3.ONE * sc), pos))
