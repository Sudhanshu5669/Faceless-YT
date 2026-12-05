## The Gujarat government's Geology and Mining lab, 1969 (line 3): a window with a shaft of light, rock samples in a
## cabinet, a strata chart, a white-tiled bench with glassware, a Bunsen burner and a dish of yellow powder; a tear-off
## calendar (the library:display gag, listed separately) flips to 1969 on its word. The camera orbits in on Patel, who
## stands behind the bench in a lab coat, tired, then lifts a conical flask to the window light and swirls it on
## "technician". A desk card with his name pops on "Patel".
##
## Local frame: the bench runs along x at z = 0, the customers' (camera) side is +z; Patel stands behind it (z < 0).
##
## mode "quit" (line 7): the same room three years on; Patel is gone, his lab coat hangs on a peg, the calendar (a separate
## gag) flips to 1972, and the camera pushes in on the coat.
##
## params (scene seconds, from narration word references):
##   name       "Patel" (the desk card pops)
##   lift       the start of the flask's rise ("government")
##   swirl      "technician" (the swirl and the squint)
##   end        the end of the camera's orbit
##   patel      actor id
## anchors: camera, focus (the driven camera), flask, burner
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const BENCH_TOP := 0.9
const CENTRE := Vector3(0.0, 1.12, -0.55)       # the camera looks at Patel's face

const CHECKER := """
shader_type spatial;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float c = mod(floor(wp.x / 0.4) + floor(wp.z / 0.4), 2.0);
	ALBEDO = mix(vec3(0.84, 0.82, 0.74), vec3(0.50, 0.60, 0.53), c);
	ROUGHNESS = 0.55;
}
"""

var _fan: Node3D
var _flame: MeshInstance3D
var _flame_light: OmniLight3D
var _flask: Node3D
var _card: Node3D
var _motes: MultiMesh
var _mote_seed := []


func _glass() -> StandardMaterial3D:
	return Kit.mat(Color(0.82, 0.95, 1.0, 0.22), 0.08, 0.0, 0.9)


func _flask_node(liquid: String, big := 1.0) -> Node3D:
	## A conical (Erlenmeyer) flask, ~0.2 m tall, base at the origin.
	var n := Node3D.new()
	Kit.cyl(n, 0.03 * big, 0.085 * big, 0.14 * big, Vector3(0, 0.07 * big, 0), _glass(), 24)
	Kit.cyl(n, 0.028 * big, 0.028 * big, 0.08 * big, Vector3(0, 0.18 * big, 0), _glass(), 18)
	Kit.cyl(n, 0.034 * big, 0.034 * big, 0.012 * big, Vector3(0, 0.222 * big, 0), _glass(), 18)
	Kit.cyl(n, 0.045 * big, 0.082 * big, 0.075 * big, Vector3(0, 0.0425 * big, 0), Kit.mat(liquid, 0.3, 0.0, 0.8), 24)
	return n


func _beaker(parent: Node3D, pos: Vector3, liquid: String, h := 0.12, r := 0.045) -> void:
	Kit.cyl(parent, r, r, h, pos + Vector3(0, h * 0.5, 0), _glass(), 20)
	Kit.cyl(parent, r * 0.94, r * 0.94, h * 0.55, pos + Vector3(0, h * 0.28, 0), Kit.mat(liquid, 0.3, 0.0, 0.8), 20)


func _rock(parent: Node3D, pos: Vector3, color: String, size: float, seed: int) -> void:
	var r := Kit.rng("lab_rock", seed)
	var rock := Kit.ball(parent, size, pos + Vector3(0, size * 0.55, 0), Kit.mat(color, 0.85), 10,
		Vector3(r.randf_range(0.85, 1.25), r.randf_range(0.6, 0.9), r.randf_range(0.8, 1.15)))
	rock.rotation = Vector3(r.randf_range(0, 1.2), r.randf_range(0, TAU), r.randf_range(0, 1.0))


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = String(g.get("id", "lab"))
	var mint := Kit.mat("#8ec4ad", 0.85)
	var cream := Kit.mat("#f1ead2", 0.9)
	# --- the room: checker floor, walls with a mint dado, ceiling, beams
	var floor := Kit.box(root, Vector3(7.0, 0.12, 8.0), Vector3(0, -0.06, 0.4), Kit.shader(CHECKER))
	floor.material_override = Kit.shader(CHECKER)
	Kit.box(root, Vector3(7.0, 3.4, 0.14), Vector3(0, 1.7, -1.8), cream)
	Kit.box(root, Vector3(7.0, 1.3, 0.16), Vector3(0, 0.65, -1.79), mint)
	Kit.box(root, Vector3(0.14, 3.4, 8.0), Vector3(-3.5, 1.7, 0.4), cream)
	Kit.box(root, Vector3(0.14, 3.4, 8.0), Vector3(3.5, 1.7, 0.4), cream)
	Kit.box(root, Vector3(0.16, 1.3, 8.0), Vector3(-3.49, 0.65, 0.4), mint)
	Kit.box(root, Vector3(0.16, 1.3, 8.0), Vector3(3.49, 0.65, 0.4), mint)
	Kit.box(root, Vector3(7.2, 0.14, 8.2), Vector3(0, 3.4, 0.4), Kit.mat("#e8e2cf", 0.9))
	# --- the window (left), its shaft of light
	Kit.box(root, Vector3(1.5, 1.5, 0.05), Vector3(-2.4, 1.95, -1.72), Kit.lit("#fffaf0", 2.6))
	for x in [-3.15, -2.4, -1.65]:
		Kit.box(root, Vector3(0.06, 1.56, 0.07), Vector3(x, 1.95, -1.7), Kit.mat("#8a8a84", 0.5, 0.6))
	for y in [1.2, 1.95, 2.7]:
		Kit.box(root, Vector3(1.62, 0.06, 0.07), Vector3(-2.4, y, -1.7), Kit.mat("#8a8a84", 0.5, 0.6))
	Kit.spot(root, Vector3(-2.7, 2.6, -2.4), Vector3(0.2, 0.9, 0.2), "#fff1d6", 12.0, 9.0, 22.0, true, 1.0)
	# --- a nameboard over the door, a strata chart, the rock cabinet
	Kit.box(root, Vector3(1.5, 0.52, 0.05), Vector3(0.42, 2.66, -1.7), Kit.mat("#5a3a22", 0.7))
	Kit.text(root, "GEOLOGY &", 0.12, "#f1e7c8", Vector3(0.42, 2.8, -1.67))
	Kit.text(root, "MINING DEPARTMENT", 0.1, "#f1e7c8", Vector3(0.42, 2.58, -1.67))
	Kit.box(root, Vector3(0.82, 1.0, 0.04), Vector3(-1.2, 1.95, -1.73), Kit.mat("#4a3524", 0.7))
	var strata := ["#d9c28a", "#b4793c", "#8e4c34", "#c9a15a", "#6a5a4c", "#d2b27a", "#7a6a58"]
	for i in strata.size():
		Kit.box(root, Vector3(0.72, 0.125, 0.02), Vector3(-1.2, 1.5 + i * 0.125, -1.7), Kit.mat(strata[i], 0.9))
	var specimens := ["#2f8f6b", "#a6502d", "#e8e4da", "#232323", "#c9b24a", "#7a5aa0", "#3b6aa8"]
	Kit.box(root, Vector3(1.5, 1.7, 0.4), Vector3(2.5, 0.85, -1.5), Kit.mat("#6b4a30", 0.75))
	for row in 4:
		Kit.box(root, Vector3(1.4, 0.04, 0.34), Vector3(2.5, 0.35 + row * 0.38, -1.48), Kit.mat("#8a623e", 0.7))
		for k in 5:
			_rock(root, Vector3(1.96 + k * 0.27, 0.37 + row * 0.38, -1.4), specimens[(row + k) % specimens.size()], 0.07, row * 7 + k)
	Kit.box(root, Vector3(1.46, 1.66, 0.02), Vector3(2.5, 0.85, -1.27), Kit.mat(Color(0.8, 0.93, 1.0, 0.16), 0.08, 0.0, 0.9))
	# --- the bench (a tall wooden bench with a white tiled top)
	Kit.box(root, Vector3(3.4, BENCH_TOP - 0.06, 0.8), Vector3(0, (BENCH_TOP - 0.06) * 0.5, 0.0), Kit.mat("#8a623e", 0.7))
	Kit.box(root, Vector3(3.5, 0.06, 0.88), Vector3(0, BENCH_TOP - 0.03, 0.0), Kit.mat("#f4f6f3", 0.35))
	for i in 3:
		Kit.box(root, Vector3(1.0, BENCH_TOP - 0.2, 0.02), Vector3(-1.1 + i * 1.1, 0.42, 0.41), Kit.mat("#6e4b2d", 0.7))
	# glassware, a rack of test tubes, a burette stand, a dish of yellow powder, a mortar
	_beaker(root, Vector3(-1.55, BENCH_TOP, 0.12), "#5aa5d8")
	_beaker(root, Vector3(-1.32, BENCH_TOP, 0.2), "#e8b04a", 0.15, 0.05)
	var f1 := _flask_node("#d96a8a")
	f1.position = Vector3(-1.72, BENCH_TOP, 0.0)
	root.add_child(f1)
	var f2 := _flask_node("#6bc47a", 0.9)
	f2.position = Vector3(1.3, BENCH_TOP, 0.05)
	root.add_child(f2)
	Kit.box(root, Vector3(0.5, 0.03, 0.12), Vector3(-0.95, BENCH_TOP + 0.09, 0.2), Kit.mat("#8a623e", 0.7))
	for i in 6:
		var tx := -1.15 + i * 0.08
		Kit.cyl(root, 0.014, 0.014, 0.13, Vector3(tx, BENCH_TOP + 0.075, 0.2), _glass(), 12)
		Kit.cyl(root, 0.012, 0.012, 0.05 + 0.01 * (i % 3), Vector3(tx, BENCH_TOP + 0.045, 0.2),
			Kit.mat(["#d96a8a", "#6bc47a", "#e8b04a"][i % 3], 0.3), 12)
	Kit.cyl(root, 0.03, 0.03, 0.012, Vector3(0.92, BENCH_TOP + 0.006, 0.12), _glass(), 22)
	var powder := Kit.ball(root, 0.036, Vector3(0.92, BENCH_TOP + 0.014, 0.12), Kit.mat("#f2d21c", 0.9), 12, Vector3(1.0, 0.35, 1.0))
	powder.name = "yellow_powder"
	Kit.cyl(root, 0.04, 0.035, 0.05, Vector3(1.08, BENCH_TOP + 0.025, 0.22), Kit.mat("#9a948a", 0.6, 0.3), 16)
	Kit.rod(root, Vector3(1.3, BENCH_TOP, -0.2), Vector3(1.3, BENCH_TOP + 0.55, -0.2), 0.008, Kit.mat("#4a4a48", 0.4, 0.8), 8)
	Kit.cyl(root, 0.08, 0.09, 0.015, Vector3(1.3, BENCH_TOP + 0.008, -0.2), Kit.mat("#4a4a48", 0.4, 0.8), 18)
	Kit.rod(root, Vector3(1.3, BENCH_TOP + 0.5, -0.2), Vector3(1.12, BENCH_TOP + 0.5, -0.2), 0.006, Kit.mat("#4a4a48", 0.4, 0.8), 8)
	# the Bunsen burner and its flame
	Kit.cyl(root, 0.03, 0.04, 0.02, Vector3(0.72, BENCH_TOP + 0.01, 0.22), Kit.mat("#3a3a38", 0.4, 0.8), 16)
	Kit.cyl(root, 0.012, 0.012, 0.11, Vector3(0.72, BENCH_TOP + 0.075, 0.22), Kit.mat("#b0a060", 0.3, 0.9), 12)
	_flame = Kit.cyl(root, 0.0, 0.016, 0.07, Vector3(0.72, BENCH_TOP + 0.165, 0.22), Kit.lit("#7fb8ff", 3.0), 12)
	_flame_light = Kit.omni(root, Vector3(0.72, BENCH_TOP + 0.2, 0.22), "#8fc0ff", 0.6, 1.2, false, 0.3)
	# the desk card (pops on the name)
	_card = Node3D.new()
	_card.position = Vector3(-0.3, BENCH_TOP + 0.045, 0.3)
	root.add_child(_card)
	Kit.box(_card, Vector3(0.3, 0.09, 0.012), Vector3.ZERO, Kit.mat("#f7f3e4", 0.7), Vector3(-0.35, 0, 0))
	Kit.text(_card, "K. PATEL", 0.045, "#2a2a2a", Vector3(0, 0, 0.008), Vector3(-0.35, 0, 0))
	# --- a shelf of reagent bottles on the right wall side, a stool, a cupboard
	Kit.box(root, Vector3(2.6, 0.04, 0.3), Vector3(0.1, 1.62, -1.62), Kit.mat("#6a4529", 0.7))
	for i in 9:
		var amber := i % 3 != 2
		Kit.cyl(root, 0.035, 0.035, 0.15, Vector3(-1.0 + i * 0.28, 1.7, -1.6), Kit.mat("#a85a1c" if amber else "#e8e4da", 0.25, 0.0, 0.8), 14)
		Kit.cyl(root, 0.015, 0.015, 0.04, Vector3(-1.0 + i * 0.28, 1.805, -1.6), Kit.mat("#2a2a2a", 0.6), 10)
	# --- light: two fluorescent tubes, a ceiling fan
	for x in [-1.1, 1.1]:
		Kit.box(root, Vector3(0.06, 0.04, 1.2), Vector3(x, 3.3, -0.3), Kit.lit("#f4fbff", 2.6))
		Kit.omni(root, Vector3(x, 3.0, -0.3), "#eaf6ff", 1.2, 6.0, false, 0.4)
	Kit.omni(root, Vector3(0.0, 1.6, 2.2), "#fff3dc", 1.1, 6.0, false, 0.2)
	_fan = KitDB.static_node("kenney_furniture/ceilingFan", 0.2)
	_fan.position = Vector3(1.4, 3.3, 0.6)
	root.add_child(_fan)
	# --- the flask Patel lifts
	_flask = _flask_node("#f0a030", 1.15)
	root.add_child(_flask)
	_motes = _mote_field(root, 150)
	if String(g.get("params", {}).get("mode", "intro")) == "quit":
		_flask.visible = false
		_card.visible = false
		_coat(root)
	return root


func _coat(root: Node3D) -> void:
	## His white lab coat on a wooden peg rail, sleeves hanging.
	var x := 0.7
	Kit.box(root, Vector3(0.9, 0.07, 0.06), Vector3(x, 1.75, -1.7), Kit.mat("#5a3a22", 0.7))
	Kit.rod(root, Vector3(x, 1.75, -1.7), Vector3(x, 1.75, -1.58), 0.02, Kit.mat("#5a3a22", 0.7), 8)
	var white := Kit.mat("#f4f6f3", 0.9)
	Kit.box(root, Vector3(0.5, 0.78, 0.09), Vector3(x, 1.28, -1.55), white)
	Kit.box(root, Vector3(0.22, 0.7, 0.08), Vector3(x - 0.34, 1.32, -1.54), white, Vector3(0, 0, 0.12))
	Kit.box(root, Vector3(0.22, 0.7, 0.08), Vector3(x + 0.34, 1.32, -1.54), white, Vector3(0, 0, -0.12))
	Kit.box(root, Vector3(0.18, 0.1, 0.1), Vector3(x - 0.15, 1.58, -1.5), white, Vector3(0, 0, 0.5))
	Kit.box(root, Vector3(0.18, 0.1, 0.1), Vector3(x + 0.15, 1.58, -1.5), white, Vector3(0, 0, -0.5))
	Kit.box(root, Vector3(0.14, 0.12, 0.02), Vector3(x - 0.15, 1.2, -1.495), Kit.mat("#e6e8e3", 0.9))
	Kit.box(root, Vector3(0.14, 0.12, 0.02), Vector3(x + 0.15, 1.2, -1.495), Kit.mat("#e6e8e3", 0.9))
	Kit.rod(root, Vector3(x - 0.2, 1.68, -1.5), Vector3(x - 0.17, 1.4, -1.5), 0.012, Kit.mat("#2a2a2a", 0.6), 6)    # a pen in the pocket
	Kit.box(root, Vector3(0.14, 0.03, 0.4), Vector3(x + 0.0, 0.35, -1.0), Kit.mat("#b0b0a8", 0.7))                     # his empty stool's shadow


func _mote_field(root: Node3D, n: int) -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2(0.011, 0.011)
	var m := Kit.shader("""
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
void fragment() {
	float a = smoothstep(0.5, 0.0, length(UV - 0.5));
	ALBEDO = vec3(1.0, 0.95, 0.8) * a * 0.34;
}
""")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var r := Kit.rng("lab_motes")
	for i in n:
		_mote_seed.append([Vector3(r.randf_range(-2.2, 1.0), r.randf_range(0.6, 2.8), r.randf_range(-1.4, 1.2)),
			r.randf_range(0, TAU), r.randf_range(0.2, 0.5)])
	return mm


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var lift := float(p.get("lift", 0.0))
	var swirl := float(p.get("swirl", 1.0))
	var quit := String(p.get("mode", "intro")) == "quit"
	var patel = null if quit else ctx["actor"].call(String(p["patel"]))
	# --- the flask: on the bench, then lifted to the window light and swirled
	var rest := Vector3(0.42, BENCH_TOP + 0.035, -0.22)
	var hold := Vector3(0.36, 1.2, -0.26)
	var up := Motion.smooth(Motion.seg(t, lift, swirl - 0.05))
	var ang := (t - swirl) * 9.0
	var wob := Motion.seg(t, swirl, swirl + 0.2)
	var hand := Motion.arc(rest + Vector3(0, 0.08, 0), hold, 0.05, up) + Vector3(cos(ang), 0, sin(ang)) * 0.022 * wob
	if patel != null:
		patel.aim_hand("l", origin + hand, 1.0)
		var h: Vector3 = patel.bone_world("hand_l") - origin
		_flask.position = h + Vector3(0, -0.09, 0.02)
	else:
		_flask.position = hand
	_flask.rotation = Vector3(0.0, 0.0, -0.35 * up + 0.12 * sin(ang) * wob)
	# --- the card pops on the name
	var name_t := float(p.get("name", 0.0))
	_card.scale = Vector3.ONE * maxf(Motion.out_back(Motion.seg(t, name_t, name_t + 0.2), 2.2), 0.001)
	_card.visible = t >= name_t and not quit
	_flask.visible = not quit
	# --- the room: fan, burner flame, dust
	_fan.rotation.y = t * 3.4
	_flame.scale = Vector3(1.0, 0.85 + 0.2 * sin(t * 23.0) * sin(t * 7.0), 1.0)
	_flame_light.light_energy = 0.55 + 0.12 * sin(t * 19.0)
	var cam: Camera3D = node.get_viewport().get_camera_3d() if node.is_inside_tree() else null
	var basis := cam.global_transform.basis if cam != null else Basis()
	for i in _mote_seed.size():
		var s: Array = _mote_seed[i]
		var ph: float = s[1] + t * s[2]
		var pos: Vector3 = s[0] + Vector3(sin(ph) * 0.25, sin(ph * 0.7) * 0.15, cos(ph * 0.8) * 0.25)
		_motes.set_instance_transform(i, Transform3D(basis, pos))
	if quit:
		var kq := Motion.smooth(Motion.seg(t, start, float(p["end"])))
		var qpos := Vector3(1.9, 1.55, 3.3).lerp(Vector3(0.62, 1.35, 1.25), kq)
		var qat := Vector3(0.4, 1.2, -1.2).lerp(Vector3(0.68, 1.3, -1.55), kq)
		return {"camera": origin + qpos, "focus": origin + qat, "flask": origin}
	# --- the camera: an orbit in from the left, at eye level, to a close two-thirds view of Patel
	var end := float(p["end"])
	var k := Motion.smooth(Motion.seg(t, start, end))
	var a0 := deg_to_rad(-38.0)
	var a1 := deg_to_rad(-3.0)
	var angle := lerpf(a0, a1, k)
	var radius := lerpf(4.2, 2.3, k)
	var height := lerpf(1.75, 1.3, k)
	var cam_pos := CENTRE + Vector3(sin(angle) * radius, height - CENTRE.y, cos(angle) * radius)
	var focus := CENTRE.lerp(Vector3(0.12, 1.14, -0.5), k)
	return {"camera": origin + cam_pos, "focus": origin + focus, "flask": origin + _flask.position}
