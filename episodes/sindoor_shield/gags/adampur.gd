## Adampur air base, Punjab, 13 May 2025: the morning the Prime Minister stood in front of the S-400 that Pakistan
## said it had destroyed (ThePrint, Tribune, 13 May 2025). The opening (line 2) and the loop (line 17).
##
## A wide worn concrete apron with yellow taxi lines and tyre marks; earth-covered hardened aircraft shelters (concrete
## arches) behind; an IAF MiG-29 (repainted, roundels) parked in front of one; the S-400 launcher on the apron's edge
## with its four canisters raised for launch; a low dais for the speech, the tricolour on its pole; light masts, a
## control tower and a line of pale-trunked trees far off in the haze. Airmen fill the apron (episode actors).
##
## Local frame: the dais at the origin, its front facing +z (where the airmen and cameras stand). The S-400 stands
## behind it (-z), side-on, canisters rising just behind the dais; the MiG-29 is left (-x), nose toward the camera.
##
## params:
##   raise      degrees the canisters stand at (default 86: near vertical, launch position)
##   raise_from [t, degrees]: the erector swings up from `degrees` at t (optional, for a reveal)
##   wind       flag wave strength (default 1.0)
##   key        [x, y, z] a soft warm key light from the camera side onto this point (the speaker's face)
## anchors: dais, modi (the speaker's mark on the dais), canisters (their top), launcher, mig, flag
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const PH := "incoming/polyhaven_doom/textures/"
const PP := "incoming/polyhaven_pokhran/textures/"
const BL := "incoming/sindoor_shield/blender/"
const TEXD := "incoming/sindoor_shield/tex/"

## S-400 placement: the erector hinge sits at the model's x = 3.06 (rear); put it just left of the dais centre and
## 8 m behind it (the truck runs off to the right), so the raised canisters stand right behind the speaker in the vertical frame.
const S400_POS := Vector3(-0.4, 0, -8.0)
const HINGE_X := 3.06

const FLAG_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float t = 0.0;
uniform float wind = 1.0;
void vertex() {
	float u = UV.x;
	float w = sin(u * 7.0 - t * 6.0) * 0.18 + sin(u * 13.0 - t * 9.5 + UV.y * 2.0) * 0.06;
	VERTEX.z += w * u * wind;
	VERTEX.y -= u * u * 0.08 * (1.2 - wind * 0.5);
	NORMAL = normalize(NORMAL + vec3(0.0, 0.0, -cos(u * 7.0 - t * 6.0) * 0.6 * u * wind));
}
void fragment() {
	vec4 c = texture(tex, UV);
	float shade = 0.82 + 0.18 * sin(UV.x * 7.0 - t * 6.0 + 1.2);
	ALBEDO = c.rgb * shade;
	ROUGHNESS = 0.85;
}
"""

## Fine motes of dust in the sun (alive air): each drifts on its own slow loop, pure in t.
const MOTE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
uniform float strength = 0.35;
void fragment() {
	vec2 d = UV - 0.5;
	float a = smoothstep(0.5, 0.0, length(d));
	ALBEDO = vec3(1.0, 0.92, 0.75) * a * strength;
}
"""

var _flag_mat: ShaderMaterial
var _erector: Node3D
var _motes: MultiMesh
var _mote_seed := []


func _surface(dir: String, name: String, scale: float, tint: String) -> StandardMaterial3D:
	return Kit.textured(dir + name + "_diff_2k.jpg", dir + name + "_nor_gl_2k.jpg", dir + name + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var concrete := _surface(PH, "concrete_floor_worn_001", 0.09, "#d9d4c8")
	var slab := _surface(PH, "concrete_floor_worn_001", 0.14, "#bdb6a8")
	var earth := _surface(PP, "dry_ground_01", 0.12, "#a9b07a")
	var grass := _surface(PP, "dry_ground_01", 0.18, "#93a35c")
	var yellow := Kit.mat("#e6b422", 0.7)
	var steel := Kit.mat("#59606a", 0.45, 0.6)
	var dark := Kit.mat("#2b2f35", 0.6, 0.3)
	# The apron, its expansion joints, taxi lines and tyre marks; grass beyond.
	Kit.box(root, Vector3(240, 0.4, 220), Vector3(0, -0.2, -40), grass)
	Kit.box(root, Vector3(150, 0.42, 90), Vector3(0, -0.19, -10), concrete)
	var joint := Kit.mat("#7d776c", 0.95)
	for i in range(-14, 15):
		Kit.box(root, Vector3(0.05, 0.01, 90), Vector3(i * 5.0, 0.015, -10), joint)
	for j in range(-9, 8):
		Kit.box(root, Vector3(150, 0.01, 0.05), Vector3(0, 0.015, -10 + j * 5.0), joint)
	Kit.box(root, Vector3(150, 0.012, 0.35), Vector3(0, 0.02, 14.0), yellow)
	Kit.box(root, Vector3(0.35, 0.012, 40), Vector3(-26, 0.02, -6.0), yellow)
	var tyre := Kit.mat(Color(0.09, 0.09, 0.09, 0.35), 0.9)
	tyre.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var r := Kit.rng(str(g["id"]), 1)
	for i in 14:
		var x := r.randf_range(-40, 40)
		Kit.box(root, Vector3(0.28, 0.013, r.randf_range(6, 18)), Vector3(x, 0.022, r.randf_range(-30, 10)), tyre,
			Vector3(0, r.randf_range(-0.25, 0.25), 0))
	# Hardened aircraft shelters: concrete arches, earth over their crowns, steel doors facing the apron.
	for s in [[Vector3(-24, 0, -34), 0.0], [Vector3(6, 0, -42), 0.0], [Vector3(36, 0, -38), -0.15],
			[Vector3(-58, 0, -40), 0.2], [Vector3(66, 0, -48), -0.3]]:
		_shelter(root, s[0], s[1], slab, earth, steel, dark)
	# The dais for the address: a low platform, a carpet, a lectern with a mic.
	Kit.box(root, Vector3(7.0, 0.45, 4.0), Vector3(0, 0.225, 0), Kit.mat("#d8d2c6", 0.8))
	Kit.box(root, Vector3(6.6, 0.02, 3.6), Vector3(0, 0.46, 0), Kit.mat("#7a1f2b", 0.95))
	Kit.box(root, Vector3(7.02, 0.36, 0.04), Vector3(0, 0.2, 2.01), Kit.mat("#2f4370", 0.9))
	# The S-400 with its canisters raised.
	var s400 := Kit.model(BL + "s400.glb")
	s400.position = S400_POS + Vector3(-HINGE_X, 0, 0)
	root.add_child(s400)
	Kit.use_vertex_colors(s400)
	_erector = s400.find_child("erector", true, false) as Node3D
	_set_raise(float(g["params"].get("raise", 86.0)))
	# The IAF MiG-29 before its shelter, nose toward the camera; chocks and a ladder.
	var mig := Kit.model(BL + "mig29_iaf/scene.gltf")
	mig.position = Vector3(-15, 0, -7)
	mig.rotation = Vector3(0, deg_to_rad(-55), 0)
	root.add_child(mig)
	# The tricolour on its pole beside the dais.
	_flagpole(root, Vector3(4.6, 0, -1.6), 9.0)
	_flagpole(root, Vector3(-30, 0, -20), 11.0)
	# Light masts, the control tower, the far tree line, the perimeter fence.
	for x in [-45.0, -10.0, 25.0, 55.0]:
		Kit.rod(root, Vector3(x, 0, -24), Vector3(x, 18, -24), 0.22, steel, 10)
		Kit.box(root, Vector3(2.4, 0.9, 0.5), Vector3(x, 18.3, -24), dark)
	Kit.box(root, Vector3(7, 16, 7), Vector3(48, 8, -70), Kit.mat("#d9d2c2", 0.85))
	Kit.box(root, Vector3(9, 3.4, 9), Vector3(48, 17.7, -70), Kit.mat(Color(0.25, 0.35, 0.42), 0.15, 0.4))
	Kit.box(root, Vector3(9.6, 0.4, 9.6), Vector3(48, 19.6, -70), Kit.mat("#cfc7b6", 0.8))
	for i in 34:
		_tree(root, Vector3(-120 + i * 7.3 + r.randf_range(-2, 2), 0, -95 + r.randf_range(-6, 6)), r.randf_range(3.6, 5.2), i)
	for i in 60:
		Kit.rod(root, Vector3(-110 + i * 3.7, 0, -78), Vector3(-110 + i * 3.7, 2.4, -78), 0.04, steel, 6)
	var mesh_fence := Kit.mat(Color(0.5, 0.52, 0.55, 0.35), 0.6, 0.5)
	mesh_fence.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Kit.box(root, Vector3(222, 2.2, 0.02), Vector3(1, 1.25, -78), mesh_fence)
	# A soft warm key on the speaker from the crowd side (the sun is behind the launcher, so faces need it).
	if g["params"].has("key"):
		var k: Array = g["params"]["key"]
		var kp := Vector3(float(k[0]), float(k[1]), float(k[2]))
		Kit.spot(root, kp + Vector3(2.2, 1.6, 5.5), kp, "#ffd8a8", 3.2, 14.0, 18.0, false, 0.2)
	# Sun motes (alive air in the light).
	_motes = _mote_field(root, 260)
	return root


func _set_raise(deg: float) -> void:
	if _erector != null:
		_erector.rotation = Vector3(0, 0, deg_to_rad(deg))


func _shelter(root: Node3D, pos: Vector3, yaw: float, slab: Material, earth: Material, steel: Material, dark: Material) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation = Vector3(0, yaw, 0)
	root.add_child(n)
	# A half-buried cylinder reads as the arch; the earth mound is a wider, flatter one over it.
	Kit.cyl(n, 11.5, 11.5, 30.0, Vector3(0, 0, 0), slab, 40, Vector3(PI / 2, 0, 0))
	var mound := Kit.cyl(n, 14.0, 14.0, 26.0, Vector3(0, -3.2, -1.5), earth, 40, Vector3(PI / 2, 0, 0))
	mound.scale = Vector3(1.0, 1.0, 0.92)
	# The front: a concrete face with the steel door in two leaves, ribbed.
	Kit.box(n, Vector3(23.5, 10.5, 0.8), Vector3(0, 5.25, 15.2), slab)
	Kit.box(n, Vector3(18.0, 7.6, 0.4), Vector3(0, 3.8, 15.7), steel)
	for i in 12:
		Kit.box(n, Vector3(0.18, 7.6, 0.25), Vector3(-8.25 + i * 1.5, 3.8, 15.95), dark)
	Kit.box(n, Vector3(0.12, 7.6, 0.5), Vector3(0, 3.8, 15.95), dark)


func _tree(root: Node3D, pos: Vector3, scale: float, idx: int) -> void:
	var sc := KitDB.scene("quaternius_nature/BirchTree_%d" % (1 + idx % 5))
	if sc == null:
		Kit.cyl(root, 0.0, 1.6 * scale, 4.0 * scale, pos + Vector3(0, 2.0 * scale, 0), Kit.mat("#4f6a3a", 0.9), 10)
		return
	var n := sc.instantiate() as Node3D
	n.position = pos
	n.scale = Vector3.ONE * scale
	n.rotation = Vector3(0, idx * 1.7, 0)
	root.add_child(n)


func _flagpole(root: Node3D, base: Vector3, h: float) -> void:
	Kit.rod(root, base, base + Vector3(0, h, 0), 0.06, Kit.mat("#d8d8d4", 0.35, 0.6), 12)
	Kit.ball(root, 0.12, base + Vector3(0, h + 0.1, 0), Kit.mat("#c9a23a", 0.3, 0.9))
	if _flag_mat == null:
		_flag_mat = Kit.shader(FLAG_SHADER)
		_flag_mat.set_shader_parameter("tex", Kit.texture(TEXD + "flag_india.png"))
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.7, 1.8)
	pm.subdivide_width = 24
	pm.subdivide_depth = 12
	pm.orientation = PlaneMesh.FACE_Z
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = _flag_mat
	mi.position = base + Vector3(1.38, h - 1.0, 0)
	root.add_child(mi)


func _mote_field(root: Node3D, n: int) -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2(0.03, 0.03)
	var m := Kit.shader(MOTE_SHADER)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var r := Kit.rng("adampur_motes")
	for i in n:
		_mote_seed.append([Vector3(r.randf_range(-6, 6), r.randf_range(0.6, 5.5), r.randf_range(-3, 10)), r.randf_range(0, TAU),
			r.randf_range(0.15, 0.4)])
	return mm


func pose(_node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var wind := float(p.get("wind", 1.0))
	if _flag_mat != null:
		_flag_mat.set_shader_parameter("t", t)
		_flag_mat.set_shader_parameter("wind", wind)
	var deg := float(p.get("raise", 86.0))
	if p.has("raise_from"):
		var rf: Array = p["raise_from"]
		var k := Motion.in_out(Motion.seg(t, float(rf[0]), float(rf[0]) + 2.4))
		deg = lerpf(float(rf[1]), deg, k)
	_set_raise(deg)
	# Motes drift slowly in the sunlight; the billboard faces the camera via the basis.
	if _motes != null:
		var cam: Camera3D = _node.get_viewport().get_camera_3d() if _node.is_inside_tree() else null
		var basis := cam.global_transform.basis if cam != null else Basis()
		for i in _mote_seed.size():
			var s: Array = _mote_seed[i]
			var ph: float = s[1] + t * s[2]
			var pos: Vector3 = s[0] + Vector3(sin(ph) * 0.4, sin(ph * 0.7) * 0.25 + t * 0.05, cos(ph * 0.8) * 0.4)
			_motes.set_instance_transform(i, Transform3D(basis, pos))
	var top := S400_POS + Vector3(0, 0, 0) + Vector3(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)), 0) * 10.0
	var o: Vector3 = (ctx["holder"] as Node3D).position
	var out := {
		"dais": Vector3(0, 0.46, 0),
		"modi": Vector3(0, 0.46, 0.3),
		"canisters": top + Vector3(0, 1.8, 0),
		"launcher": S400_POS + Vector3(5, 2, 0),
		"mig": Vector3(-15, 2, -7),
		"flag": Vector3(6, 8, -1.6),
	}
	for k in out:
		out[k] = o + out[k]
	return out
