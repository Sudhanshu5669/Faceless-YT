## The Salon Carré of the Louvre, August 1911 (references: the 1911 police photograph of the empty wall and
## Giuseppe Castiglione's 1861-75 painting of the room, both in incoming/paintings_monalisa/ref_*).
## A long hall under a gilded cove and a glass roof; walls in deep red cloth hung frame to frame with old masters in
## carved gilt frames; a dark carved dado with lozenge panels; herringbone parquet; red velvet benches; a brass post
## and rail in front of the Mona Lisa, which hangs low in her walnut box frame on four iron pegs.
##
## Local frame: floor at y 0, room centre at the origin. The Mona Lisa wall is the north wall (z = -D/2) and faces +z;
## cameras usually stand at +z looking -z. The east wall (x = +W/2) opens onto the Grande Galerie.
##
## params:
##   mona       "hung" (default) | "empty" (four bare pegs) | "back" (1914: hung again, a velvet rope)
##   peruggia   actor id of Peruggia; his hands follow the glass pane
##   glass_in   t   the pane seats in the box (it travels in over 0.7 s before)
##   tap        t   his knuckle taps the glass
##   hold_from  t   the pane is in his hands from this time (default glass_in - 1.6)
##   stool      [x, z] of Peruggia's library ladder (default [-0.85, -6.95]: beside the box, so he works across it)
##   sun        [azimuth_deg, elevation_deg] of the look's sun, so the light shafts line up (default [200, 58])
##   shafts     strength of the visible light shafts (default 0.11)
##   lift       {actor, start, off}: removal on Monday, with the case and glass moving as one piece
##   discovery  {start, notice, guard, end}: Béroud and the guard find four bare pegs on Tuesday
## anchors: mona (the painting's face), glass, box, stool, pegs, easel, door_e, cana
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const W := 24.0
const D := 15.0
const WALL_H := 9.6
const COVE := 3.0
const DADO := 1.3
const TEX := "incoming/polyhaven_monalisa/textures/"
const PAINT := "incoming/paintings_monalisa/tex/"
const FRAME := "incoming/polyhaven_monalisa/models/fancy_picture_frame_02/fancy_picture_frame_02_2k.gltf"
const FRAME_B := "incoming/polyhaven_monalisa/models/fancy_picture_frame_01/fancy_picture_frame_01_2k.gltf"

## The Mona Lisa's box, hero-scaled (1.4x the real 77 x 53 cm panel) so it reads next to a toon head.
const ML_W := 0.74
const ML_H := 1.08
const BOX_W := 1.16
const BOX_H := 1.52
const BOX_D := 0.15
const BOX_Y := DADO + 0.06 + BOX_H * 0.5
const EASEL_HOME := Vector3(-W * 0.5 + 3.6, 0, 2.2)
const EASEL_DISCOVERY := Vector3(0.08, 0, -5.00)

## Hang: [file, width, height, wall, u (m along the wall from its centre, to the viewer's right), y centre, frame, flip]
## frame: "a" carved rococo (fancy_picture_frame_02), "b" lighter carved (01), "plain" a deep gilt moulding.
const HANG := [
	["titian_avalos_louvre", 1.25, 1.12, "n", -2.15, 2.05, "a", false],
	["correggio_mystical_marriage", 1.2, 1.18, "n", 2.15, 2.05, "a", false],
	["entombment", 3.3, 2.06, "n", 0.0, 4.55, "plain", false],
	["virgin_of_the_rocks", 1.45, 2.3, "n", -4.7, 2.75, "a", false],
	["madonna_st_john", 1.1, 1.66, "n", 4.5, 2.4, "a", false],
	["castiglione", 0.9, 1.1, "n", 4.5, 4.6, "b", false],
	["young_beggar", 1.05, 1.3, "n", -4.7, 5.25, "b", false],
	["charles_i", 2.3, 2.95, "n", -8.6, 3.4, "plain", false],
	["concert_champetre", 1.9, 1.5, "n", 8.5, 2.6, "a", false],
	["madonna_st_john", 1.0, 1.52, "n", 8.5, 4.9, "b", true],
	["castiglione", 1.0, 1.22, "n", -2.2, 6.7, "b", true],
	["young_beggar", 1.0, 1.24, "n", 2.2, 6.7, "b", false],
	["wedding_at_cana", 9.4, 6.3, "w", 0.0, 5.0, "plain", false],
	["castiglione", 0.95, 1.16, "w", -5.9, 2.2, "a", false],
	["titian_avalos_louvre", 1.2, 1.08, "w", 5.9, 2.15, "a", true],
	["entombment", 2.4, 1.5, "e", -6.4, 2.4, "plain", true],
	["virgin_of_the_rocks", 1.3, 2.06, "e", 6.5, 2.65, "a", true],
	["concert_champetre", 1.7, 1.35, "e", -6.4, 4.6, "a", true],
	["charles_i", 1.9, 2.44, "e", 6.5, 5.6, "plain", true],
	["correggio_mystical_marriage", 1.6, 1.57, "e", 0.0, 7.4, "a", true],
	["madonna_st_john", 1.1, 1.66, "s", -4.5, 2.4, "a", true],
	["concert_champetre", 2.2, 1.75, "s", 4.6, 2.5, "plain", true],
	["charles_i", 2.2, 2.82, "s", -8.5, 3.3, "plain", true],
	["young_beggar", 1.2, 1.5, "s", 8.6, 2.5, "a", true],
	["wedding_at_cana", 5.0, 3.35, "s", 0.0, 6.5, "plain", true],
]

const GLASS_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, shadows_disabled;
uniform float sweep = -1.0;
uniform float base = 0.035;
void fragment() {
	float fres = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 3.0);
	float band = smoothstep(0.06, 0.0, abs((UV.x + UV.y * 0.55) - sweep * 1.8)) * 0.8 + smoothstep(0.02, 0.0, abs((UV.x + UV.y * 0.55) - sweep * 1.8 + 0.12)) * 0.5;
	ALBEDO = vec3(0.92, 0.96, 1.0);
	ROUGHNESS = 0.03;
	SPECULAR = 1.0;
	METALLIC = 0.0;
	EMISSION = vec3(1.0, 0.98, 0.92) * band * 0.9;
	ALPHA = clamp(base + fres * 0.35 + band * 0.45, 0.0, 0.85);
}
"""

const BEAM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 color : source_color = vec3(1.0, 0.92, 0.75);
uniform float strength = 0.1;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
void fragment() {
	float edge = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float across = 1.0 - abs(UV.x * 2.0 - 1.0);
	float along = UV.y;
	float a = strength * pow(edge, 1.5) * smoothstep(0.0, 0.5, across) * (0.45 + 0.55 * (1.0 - along)) * smoothstep(0.0, 0.08, along) * smoothstep(0.0, 0.18, 1.0 - along);
	float d = texture(depth_tex, SCREEN_UV).r;
	vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	float scene_z = -up.z / up.w;
	a *= clamp((scene_z + VERTEX.z) / 1.5, 0.0, 1.0) * smoothstep(0.6, 3.0, -VERTEX.z);
	ALBEDO = color * a;
}
"""

const MOTE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 color : source_color = vec3(1.0, 0.94, 0.8);
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	ALBEDO = color * smoothstep(1.0, 0.0, r) * 0.55 * COLOR.a;
}
"""

var _p := {}
var _root: Node3D
var _glass: MeshInstance3D
var _glass_mat: ShaderMaterial
var _box: Node3D
var _painting: Node3D
var _easel: Node3D
var _easel_painting: MeshInstance3D
var _motes: MultiMesh
var _mote_seed := []


func validate(g: Dictionary) -> Array:
	var e := []
	var p: Dictionary = g.get("params", {})
	for k in p:
		if not (k in ["mona", "peruggia", "glass_in", "tap", "hold_from", "sun", "shafts", "stool", "lift", "discovery"]):
			e.append("salon_carre: unknown param '%s'" % k)
	if not (String(p.get("mona", "hung")) in ["hung", "empty", "back"]):
		e.append("salon_carre: mona must be hung | empty | back")
	return e


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	_root = Node3D.new()
	_room(_root)
	for h in HANG:
		_hang(_root, h)
	_fill_walls(_root)
	_mona(_root)
	_furniture(_root)
	_light(_root)
	_dust(_root)
	return _root


# --- the room -----------------------------------------------------------------------------------------------------

func _tex(name: String, scale: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	return Kit.textured(TEX + name + "_diff_2k.jpg", TEX + name + "_nor_gl_2k.jpg", TEX + name + "_rough_2k.jpg",
		Vector3.ONE * scale, tint, true)


func _gold() -> StandardMaterial3D:
	return Kit.mat("#c79a45", 0.36, 0.55, 0.7)


func _room(root: Node3D) -> void:
	var floor_m := _tex("herringbone_parquet", 0.42, Color("e0c29a"))
	Kit.box(root, Vector3(W + 1.0, 0.1, D + 1.0), Vector3(0, -0.05, 0), floor_m)
	var cloth := _tex("quatrefoil_jacquard_fabric", 1.6, Color("9c3032"))
	var dark := _tex("old_wood_floor", 0.9, Color("5a3a28"))
	var gold := _gold()
	# Walls: [inward normal, length, door width]
	var walls := {"n": [Vector3(0, 0, 1), W, 0.0], "s": [Vector3(0, 0, -1), W, 3.6], "w": [Vector3(1, 0, 0), D, 0.0],
		"e": [Vector3(-1, 0, 0), D, 3.6]}
	for k in walls:
		var nrm: Vector3 = walls[k][0]
		var length: float = walls[k][1]
		var door: float = walls[k][2]
		var right := Vector3.UP.cross(nrm)
		var base := -nrm * ((D if k in ["n", "s"] else W) * 0.5)
		var rot := Vector3(0, atan2(nrm.x, nrm.z), 0)
		var segs := [[-length * 0.5, length * 0.5]] if door == 0.0 else [[-length * 0.5, -door * 0.5], [door * 0.5, length * 0.5]]
		for sg in segs:
			var a: float = sg[0]
			var b: float = sg[1]
			var mid := (a + b) * 0.5
			var w := b - a
			Kit.box(root, Vector3(w, WALL_H, 0.3), base - nrm * 0.15 + right * mid + Vector3(0, WALL_H * 0.5, 0), cloth, rot)
			# Dado: dark carved wood with a moulded rail, lozenge panels and a skirting.
			Kit.box(root, Vector3(w, DADO, 0.12), base + nrm * 0.06 + right * mid + Vector3(0, DADO * 0.5, 0), dark, rot)
			Kit.box(root, Vector3(w, 0.09, 0.2), base + nrm * 0.1 + right * mid + Vector3(0, DADO + 0.02, 0), Kit.mat("#3e2618", 0.5), rot)
			Kit.box(root, Vector3(w, 0.03, 0.21), base + nrm * 0.1 + right * mid + Vector3(0, DADO - 0.05, 0), gold, rot)
			Kit.box(root, Vector3(w, 0.16, 0.16), base + nrm * 0.08 + right * mid + Vector3(0, 0.08, 0), Kit.mat("#2c1a10", 0.5), rot)
			var n := int(floor(w / 1.6))
			for i in n:
				var u := a + (float(i) + 0.5) * w / float(n)
				var lz := Kit.box(root, Vector3(0.5, 0.5, 0.03), base + nrm * 0.13 + right * u + Vector3(0, DADO * 0.48, 0),
					Kit.mat("#4a2e1e", 0.45), rot)
				lz.rotate_object_local(Vector3(0, 0, 1), PI / 4)
				Kit.ball(root, 0.05, base + nrm * 0.15 + right * u + Vector3(0, DADO * 0.48, 0), gold, 12)
		if door > 0.0:
			var top := 5.6
			Kit.box(root, Vector3(door, WALL_H - top, 0.3), base - nrm * 0.15 + Vector3(0, top + (WALL_H - top) * 0.5, 0), cloth, rot)
			for s in [-1.0, 1.0]:
				Kit.box(root, Vector3(0.28, top + 0.3, 0.36), base + right * (door * 0.5 + 0.1) * s + Vector3(0, (top + 0.3) * 0.5, 0), gold, rot)
				Kit.box(root, Vector3(0.6, top + 0.3, 0.5), base - nrm * 0.25 + right * (door * 0.5 + 0.3) * s + Vector3(0, (top + 0.3) * 0.5, 0), dark, rot)
			Kit.box(root, Vector3(door + 0.5, 0.36, 0.42), base + Vector3(0, top + 0.12, 0), gold, rot)
			_gallery_beyond(root, base, -nrm, right, rot, door, top)
	# Cornice, gilded cove and the flat ceiling around the glass roof.
	var cream := _tex("painted_plaster_wall", 0.5, Color("efe2c6"))
	for k in ["n", "s", "w", "e"]:
		var nrm: Vector3 = walls[k][0]
		var length: float = walls[k][1]
		var span := D if k in ["n", "s"] else W
		var rot := Vector3(0, atan2(nrm.x, nrm.z), 0)
		var base := -nrm * (span * 0.5)
		Kit.box(root, Vector3(length + 0.6, 0.5, 0.5), base + nrm * 0.1 + Vector3(0, WALL_H + 0.25, 0), gold, rot)
		Kit.box(root, Vector3(length + 0.6, 0.14, 0.62), base + nrm * 0.18 + Vector3(0, WALL_H + 0.55, 0), Kit.mat("#e9d9b8", 0.6), rot)
		# The cove: a slope from the cornice up and in, cream with gilded ribs and medallions.
		var cv := Kit.box(root, Vector3(length - 1.0, 0.12, COVE * 1.45), base + nrm * (COVE * 0.5 + 0.3) + Vector3(0, WALL_H + 0.62 + COVE * 0.5, 0),
			cream, rot)
		cv.rotate_object_local(Vector3(1, 0, 0), -PI / 4)
		var right := Vector3.UP.cross(nrm)
		var ribs := int(floor(length / 2.4))
		for i in ribs + 1:
			var u := -length * 0.5 + 0.5 + float(i) * (length - 1.0) / float(ribs)
			var rb := Kit.box(root, Vector3(0.14, 0.18, COVE * 1.45), base + nrm * (COVE * 0.5 + 0.32) + right * u + Vector3(0, WALL_H + 0.66 + COVE * 0.5, 0),
				gold, rot)
			rb.rotate_object_local(Vector3(1, 0, 0), -PI / 4)
			if i < ribs:
				var mu := u + (length - 1.0) / float(ribs) * 0.5
				# Between the ribs: a painted panel in a gilt surround, as in the 1875 painting of the room.
				var pn := Node3D.new()
				root.add_child(pn)
				pn.position = base + nrm * (COVE * 0.5 + 0.42) + right * mu + Vector3(0, WALL_H + 0.72 + COVE * 0.5, 0)
				pn.rotation = rot
				pn.rotate_object_local(Vector3(1, 0, 0), -PI / 4)
				var pw := (length - 1.0) / float(ribs) * 0.62
				Kit.box(pn, Vector3(pw + 0.24, 0.06, COVE * 0.9), Vector3(0, 0.04, 0), gold)
				var art: String = ["concert_champetre", "wedding_at_cana", "entombment", "madonna_st_john"][(i + k.length()) % 4]
				var q := Kit.quad(pn, Vector2(pw, COVE * 0.78), Vector3(0, 0.08, 0), _painting_mat(art, i % 2 == 1), Vector3(-PI / 2, 0, 0))
				q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				Kit.ball(root, 0.22, base + nrm * (COVE * 0.12 + 0.35) + right * (u) + Vector3(0, WALL_H + 0.7 + COVE * 0.12, 0), gold, 12)
	# Flat ceiling ring and the glass roof (muntins cast the grid of sunlight on the floor).
	var top_y := WALL_H + 0.6 + COVE
	var sky_w := W - 2.0 * (COVE + 0.6) - 2.2
	var sky_d := D - 2.0 * (COVE + 0.6) - 1.6
	var ring_w := (W - sky_w) * 0.5
	var ring_d := (D - sky_d) * 0.5
	for s in [-1.0, 1.0]:
		Kit.box(root, Vector3(W, 0.3, ring_d), Vector3(0, top_y + 0.15, s * (D * 0.5 - ring_d * 0.5)), cream)
		Kit.box(root, Vector3(ring_w, 0.3, sky_d), Vector3(s * (W * 0.5 - ring_w * 0.5), top_y + 0.15, 0), cream)
		Kit.box(root, Vector3(sky_w + 0.5, 0.35, 0.25), Vector3(0, top_y + 0.05, s * (sky_d * 0.5 + 0.12)), gold)
		Kit.box(root, Vector3(0.25, 0.35, sky_d + 0.5), Vector3(s * (sky_w * 0.5 + 0.12), top_y + 0.05, 0), gold)
	var iron := Kit.mat("#3a3632", 0.6)
	var nx := 10
	var nz := 4
	for i in nx + 1:
		var x := -sky_w * 0.5 + sky_w * float(i) / nx
		Kit.box(root, Vector3(0.07, 0.12, sky_d), Vector3(x, top_y + 0.9, 0), iron)
	for j in nz + 1:
		var z := -sky_d * 0.5 + sky_d * float(j) / nz
		Kit.box(root, Vector3(sky_w, 0.12, 0.07), Vector3(0, top_y + 0.9, z), iron)
	var pane := Kit.quad(root, Vector2(sky_w, sky_d), Vector3(0, top_y + 0.92, 0), Kit.flat(Color(0.95, 0.97, 1.0, 0.18)), Vector3(-PI / 2, 0, 0))
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A roof above the glass so the room isn't open to the sky at the edges.
	for s in [-1.0, 1.0]:
		Kit.box(root, Vector3(W + 2, 0.2, ring_d), Vector3(0, top_y + 1.4, s * (D * 0.5 - ring_d * 0.5 + 0.5)), Kit.mat("#6a6058", 0.8))
		Kit.box(root, Vector3(ring_w, 0.2, D + 2), Vector3(s * (W * 0.5 - ring_w * 0.5 + 0.5), top_y + 1.4, 0), Kit.mat("#6a6058", 0.8))


## Through a doorway: the Grande Galerie running away, lit from its roof, a few frames and a distant figure-free floor.
func _gallery_beyond(root: Node3D, base: Vector3, out: Vector3, right: Vector3, rot: Vector3, door: float, top: float) -> void:
	var length := 26.0
	var width := 8.0
	var floor_m := _tex("herringbone_parquet", 0.42, Color("d8b890"))
	var wall := _tex("painted_plaster_wall", 0.6, Color("b89a78"))
	var c := base + out * (length * 0.5 + 0.3)
	Kit.box(root, Vector3(width, 0.1, length), c + Vector3(0, -0.05, 0), floor_m, rot)
	for s in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.3, 7.5, length), c + right * (width * 0.5) * s + Vector3(0, 3.75, 0), wall, rot)
		for i in 5:
			var along := -length * 0.5 + 3.0 + float(i) * 4.8
			var pc: Vector3 = c + right * (width * 0.5 - 0.2) * s + out * along + Vector3(0, 2.6 + 0.4 * float(i % 2), 0)
			var fr := Kit.box(root, Vector3(0.1, 1.7, 1.4 + 0.3 * float(i % 3)), pc, _gold(), rot)
			fr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			Kit.box(root, Vector3(0.12, 1.4, 1.1 + 0.3 * float(i % 3)), pc - right * s * 0.02, Kit.mat(["#5a4a32", "#3a3a2c", "#6a503a"][i % 3], 0.8), rot)
	Kit.box(root, Vector3(width, 0.3, length), c + Vector3(0, 7.6, 0), Kit.flat(Color("fff6e4")), rot)
	Kit.box(root, Vector3(width, 7.5, 0.3), c + out * (length * 0.5) + Vector3(0, 3.75, 0), wall, rot)


# --- paintings -----------------------------------------------------------------------------------------------------

func _wall_frame(wall: String) -> Array:
	var nrm := {"n": Vector3(0, 0, 1), "s": Vector3(0, 0, -1), "w": Vector3(1, 0, 0), "e": Vector3(-1, 0, 0)}[wall] as Vector3
	var span := D if wall in ["n", "s"] else W
	return [nrm, Vector3.UP.cross(nrm), -nrm * (span * 0.5)]


func _painting_mat(file: String, flip: bool) -> StandardMaterial3D:
	var m := Kit.textured(PAINT + file + ".jpg", "", "", Vector3(-1 if flip else 1, 1, 1))
	m.roughness = 0.55
	m.metallic_specular = 0.35
	return m


func _hang(root: Node3D, h: Array) -> void:
	var file: String = h[0]
	var w: float = h[1]
	var ht: float = h[2]
	var f := _wall_frame(String(h[3]))
	var nrm: Vector3 = f[0]
	var right: Vector3 = f[1]
	var base: Vector3 = f[2]
	var at := base + right * float(h[4]) + Vector3(0, float(h[5]), 0)
	var node := Node3D.new()
	root.add_child(node)
	node.position = at
	node.rotation = Vector3(0, atan2(nrm.x, nrm.z), 0)
	_framed(node, file, w, ht, String(h[6]), bool(h[7]))


## Salon hang: fill the rest of every wall frame to frame, up to the cornice, around the pictures placed by hand
## (deterministic: rng from the gag). Sizes and frames vary; repeats are mirrored so they don't read as copies.
func _fill_walls(root: Node3D) -> void:
	var files := ["castiglione", "charles_i", "concert_champetre", "correggio_mystical_marriage", "entombment",
		"madonna_st_john", "titian_avalos_louvre", "virgin_of_the_rocks", "young_beggar", "wedding_at_cana"]
	var aspect := {"castiglione": 0.8, "charles_i": 0.78, "concert_champetre": 1.26, "correggio_mystical_marriage": 1.0,
		"entombment": 1.6, "madonna_st_john": 0.66, "titian_avalos_louvre": 1.03, "virgin_of_the_rocks": 0.63,
		"young_beggar": 0.8, "wedding_at_cana": 1.49}
	var rng := Kit.rng("salon_hang")
	for wall in ["n", "s", "w", "e"]:
		var span := W if wall in ["n", "s"] else D
		var taken := []
		for h in HANG:
			if String(h[3]) == wall:
				var fw := float(h[1]) * 0.5 + 0.35
				var fh := float(h[2]) * 0.5 + 0.35
				taken.append(Rect2(float(h[4]) - fw, float(h[5]) - fh, fw * 2.0, fh * 2.0))
		if wall == "n":
			taken.append(Rect2(-BOX_W * 0.5 - 0.3, DADO, BOX_W + 0.6, BOX_H + 0.5))
		if wall in ["s", "e"]:
			taken.append(Rect2(-2.4, 0.0, 4.8, 6.3))
		var y := DADO + 0.25
		var rows := [[DADO + 0.2, 2.0], [3.5, 1.6], [5.3, 1.7], [7.2, 1.9]]
		for row in rows:
			var y0: float = row[0]
			var rh: float = row[1]
			var u := -span * 0.5 + 0.5
			while u < span * 0.5 - 0.6:
				var f: String = files[rng.randi() % files.size()]
				var a: float = aspect[f]
				var ht := rh * rng.randf_range(0.62, 0.92)
				var w := ht * a
				if u + w > span * 0.5 - 0.4:
					break
				var cy := y0 + rh * 0.5 + rng.randf_range(-0.08, 0.08)
				var r := Rect2(u - 0.1, cy - ht * 0.5 - 0.1, w + 0.2, ht + 0.2)
				var clash := false
				for tr in taken:
					if (tr as Rect2).intersects(r):
						clash = true
						break
				if clash:
					u += 0.35
					continue
				taken.append(r)
				var fr: String = ["a", "b", "plain"][rng.randi() % 3] if w < 1.6 else "plain"
				_hang(root, [f, w, ht, wall, u + w * 0.5, cy, fr, rng.randf() < 0.5])
				u += w + rng.randf_range(0.28, 0.5) + (0.3 if fr != "plain" else 0.0)


## A framed painting on a node facing +Z (its back on the wall plane).
func _framed(node: Node3D, file: String, w: float, ht: float, frame: String, flip: bool) -> void:
	if frame == "plain":
		var fw := clampf(minf(w, ht) * 0.07, 0.12, 0.34)
		var gold := _gold()
		var dark := Kit.mat("#8a6a2e", 0.45, 0.4, 0.6)
		for s in [-1.0, 1.0]:
			Kit.slab(node, Vector3(w + fw * 2.0, 0.12, fw), fw * 0.3, Vector3(0, (ht * 0.5 + fw * 0.5) * s, 0.06), gold, Vector3(PI / 2, 0, 0))
			Kit.slab(node, Vector3(fw, 0.12, ht), fw * 0.3, Vector3((w * 0.5 + fw * 0.5) * s, 0, 0.06), gold, Vector3(PI / 2, 0, 0))
			Kit.box(node, Vector3(w + 0.04, 0.035, 0.04), Vector3(0, (ht * 0.5 + 0.01) * s, 0.1), dark)
			Kit.box(node, Vector3(0.035, ht + 0.04, 0.04), Vector3((w * 0.5 + 0.01) * s, 0, 0.1), dark)
		Kit.quad(node, Vector2(w, ht), Vector3(0, 0, 0.045), _painting_mat(file, flip))
		return
	var src := FRAME if frame == "a" else FRAME_B
	var canvas := Vector2(0.392, 0.5) if frame == "a" else Vector2(0.539, 0.4)
	var model := Kit.model(src)
	var s := Vector3(w / canvas.x, ht / canvas.y, (w / canvas.x + ht / canvas.y) * 0.5 * 0.8)
	model.scale = s
	node.add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name).ends_with("canvas"):
			(mi as MeshInstance3D).material_override = _painting_mat(file, flip)
			(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The Mona Lisa: the panel in its gilt frame inside Peruggia's walnut box with the glass front, on four iron pegs.
func _mona(root: Node3D) -> void:
	var f := _wall_frame("n")
	var nrm: Vector3 = f[0]
	var base: Vector3 = f[2]
	var holder := Node3D.new()
	holder.name = "mona_wall"
	holder.position = base + Vector3(0, BOX_Y, 0)
	root.add_child(holder)
	var iron := Kit.mat("#2a2522", 0.5, 0.3)
	for p in [Vector2(-0.34, 0.47), Vector2(0.34, 0.47), Vector2(-0.34, -0.34), Vector2(0.34, -0.34)]:
		var peg := Kit.rod(holder, Vector3(p.x, p.y, 0.0), Vector3(p.x, p.y + 0.02, 0.07), 0.016, iron, 8)
		peg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_box = Node3D.new()
	_box.name = "box"
	holder.add_child(_box)
	var walnut := Kit.mat("#4a2c1a", 0.42, 0.0, 0.6)
	var t := 0.09
	for s in [-1.0, 1.0]:
		Kit.slab(_box, Vector3(BOX_W, BOX_D, t), 0.015, Vector3(0, (BOX_H * 0.5 - t * 0.5) * s, BOX_D * 0.5), walnut, Vector3(PI / 2, 0, 0))
		Kit.slab(_box, Vector3(t, BOX_D, BOX_H), 0.015, Vector3((BOX_W * 0.5 - t * 0.5) * s, 0, BOX_D * 0.5), walnut, Vector3(PI / 2, 0, 0))
	Kit.box(_box, Vector3(BOX_W - 0.1, BOX_H - 0.1, 0.02), Vector3(0, 0, 0.01), Kit.mat("#2a1810", 0.7))
	# A small brass plate under the box, as in the 1911 photograph.
	Kit.box(_box, Vector3(0.3, 0.05, 0.012), Vector3(0, -BOX_H * 0.5 - 0.09, 0.006), Kit.mat("#b8923e", 0.35, 0.5))
	_painting = Node3D.new()
	_painting.position = Vector3(0, 0, 0.03)
	_box.add_child(_painting)
	_framed(_painting, "mona_lisa", ML_W, ML_H, "a", false)
	_painting.scale = Vector3(1, 1, 0.45)
	_glass_mat = Kit.shader(GLASS_SHADER)
	_glass = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(BOX_W - 0.2, BOX_H - 0.2)
	_glass.mesh = qm
	_glass.material_override = _glass_mat
	_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(_glass)


func _furniture(root: Node3D) -> void:
	var velvet := _tex("velour_velvet", 2.0, Color("c23a3e"))
	var wood := Kit.mat("#3a2416", 0.45)
	var gold := _gold()
	# Two long velvet benches down the middle (Castiglione's painting shows them), and stools by the walls.
	for s in [-1.0, 1.0]:
		var c := Vector3(s * 4.2, 0, 1.2)
		Kit.slab(root, Vector3(3.0, 0.16, 0.9), 0.08, c + Vector3(0, 0.44, 0), velvet)
		Kit.box(root, Vector3(2.9, 0.28, 0.8), c + Vector3(0, 0.22, 0), wood)
		for dx in [-1.3, 1.3]:
			Kit.ball(root, 0.06, c + Vector3(dx, 0.04, 0.32), gold, 10)
			Kit.ball(root, 0.06, c + Vector3(dx, 0.04, -0.32), gold, 10)
	# The brass post and rail in front of the Mona Lisa wall (the post stands right under her in the photograph).
	var brass := Kit.mat("#c9a24a", 0.3, 0.6)
	var rail_z := -D * 0.5 + 1.05
	var posts := [-3.4, 0.0, 3.4]
	for x in posts:
		Kit.cyl(root, 0.035, 0.05, 0.95, Vector3(x, 0.475, rail_z), brass, 12)
		Kit.ball(root, 0.07, Vector3(x, 0.98, rail_z), brass, 12)
		Kit.cyl(root, 0.14, 0.16, 0.05, Vector3(x, 0.025, rail_z), brass, 16)
	Kit.rod(root, Vector3(posts[0], 0.9, rail_z), Vector3(posts[-1], 0.9, rail_z), 0.018, brass, 8)
	# Peruggia's two-step library ladder at the Mona Lisa.
	var sp: Array = _p.get("stool", [-0.85, -6.95])
	var st := Vector3(float(sp[0]), 0, float(sp[1]))
	Kit.box(root, Vector3(0.62, 0.05, 0.34), st + Vector3(0, 0.45, 0), Kit.mat("#8a6a48", 0.6))
	Kit.box(root, Vector3(0.62, 0.05, 0.26), st + Vector3(0, 0.22, 0.2), Kit.mat("#8a6a48", 0.6))
	for sx in [-0.29, 0.29]:
		Kit.rod(root, st + Vector3(sx, 0, -0.16), st + Vector3(sx, 0.45, -0.14), 0.02, Kit.mat("#6a4a30", 0.6), 6)
		Kit.rod(root, st + Vector3(sx, 0, 0.36), st + Vector3(sx, 0.45, 0.14), 0.02, Kit.mat("#6a4a30", 0.6), 6)
	# A copyist's easel by the west wall with a half-finished copy of the Concert champêtre.
	_easel = Node3D.new()
	_easel.position = EASEL_HOME
	root.add_child(_easel)
	var oak := Kit.mat("#8a6440", 0.55)
	Kit.rod(_easel, Vector3(-0.35, 0, 0.15), Vector3(0, 1.9, 0), 0.025, oak, 6)
	Kit.rod(_easel, Vector3(0.35, 0, 0.15), Vector3(0, 1.9, 0), 0.025, oak, 6)
	Kit.rod(_easel, Vector3(0, 0, -0.5), Vector3(0, 1.75, -0.02), 0.025, oak, 6)
	Kit.box(_easel, Vector3(0.8, 0.04, 0.08), Vector3(0, 0.82, 0.12), oak)
	_easel_painting = Kit.quad(_easel, Vector2(0.78, 0.62), Vector3(0, 1.16, 0.132),
		_painting_mat("concert_champetre", false), Vector3(-0.1, 0, 0))
	Kit.box(_easel, Vector3(0.8, 0.64, 0.02), Vector3(0, 1.16, 0.1), Kit.mat("#e8e0cc", 0.9), Vector3(-0.1, 0, 0))
	Kit.box(_easel, Vector3(0.4, 0.1, 0.28), Vector3(0.55, 0.05, 0.35), Kit.mat("#5a3a22", 0.6))


# --- light and air -----------------------------------------------------------------------------------------------

func _sun_dir() -> Vector3:
	var s: Array = _p.get("sun", [200.0, 58.0])
	var az := deg_to_rad(float(s[0]))
	var el := deg_to_rad(float(s[1]))
	# Direction the light travels (from the sky down into the room).
	return -Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el))


func _light(root: Node3D) -> void:
	var top_y := WALL_H + 0.6 + COVE + 0.9
	var dir := _sun_dir()
	var strength := float(_p.get("shafts", 0.11))
	var m := Kit.shader(BEAM_SHADER)
	m.set_shader_parameter("strength", strength)
	# Shafts: slanted slabs of light from the glass roof's bays down to the floor.
	var drop := top_y / maxf(-dir.y, 0.2)
	var rng := Kit.rng("salon_shafts")
	for i in 7:
		var x := -7.5 + float(i) * 2.5 + rng.randf_range(-0.4, 0.4)
		var z := rng.randf_range(-1.4, 1.0)
		var a := Vector3(x, top_y, z)
		var b := a + dir * drop
		var mi := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(rng.randf_range(0.9, 1.6), a.distance_to(b))
		mi.mesh = qm
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		mi.position = (a + b) * 0.5
		mi.look_at_from_position(mi.position, mi.position + Vector3(0, 0, 1).slide(dir.normalized()), dir.normalized())
		mi.rotate_object_local(Vector3(1, 0, 0), PI)
		var cross := mi.duplicate() as MeshInstance3D
		root.add_child(cross)
		cross.transform = mi.transform
		cross.rotate_object_local(Vector3(0, 1, 0), PI / 2)
	# Warm bounce from the parquet and a soft wash on the Mona Lisa wall.
	Kit.omni(root, Vector3(0, 2.2, 0), "#ffd9a8", 0.6, 16.0, false, 0.0)
	var wash := Kit.spot(root, Vector3(0, 7.5, -1.5), Vector3(0, 2.0, -D * 0.5), "#fff1d8", 2.2, 14.0, 30.0, true, 0.2)
	wash.spot_attenuation = 0.8


func _dust(root: Node3D) -> void:
	_motes = MultiMesh.new()
	_motes.transform_format = MultiMesh.TRANSFORM_3D
	_motes.use_colors = true
	var qm := QuadMesh.new()
	qm.size = Vector2(0.018, 0.018)
	_motes.mesh = qm
	var n := 420
	_motes.instance_count = n
	var rng := Kit.rng("salon_motes")
	for i in n:
		_mote_seed.append([rng.randf_range(-9.0, 9.0), rng.randf_range(0.4, 9.0), rng.randf_range(-6.5, 3.5),
			rng.randf_range(0.0, TAU), rng.randf_range(0.03, 0.09), rng.randf_range(0.3, 1.0)])
		_motes.set_instance_color(i, Color(1, 1, 1, _mote_seed[i][5]))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _motes
	mmi.material_override = Kit.shader(MOTE_SHADER)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mmi)


# --- every frame -------------------------------------------------------------------------------------------------

func _pose_lift(node: Node3D, t: float, ctx: Dictionary) -> void:
	var lift: Dictionary = _p.get("lift", {})
	var start := float(lift.get("start", INF))
	_box.position = Vector3.ZERO
	_box.rotation = Vector3.ZERO
	if t < start:
		return
	var off := float(lift["off"])
	var rise := Motion.out_cubic(Motion.seg(t, off - 0.30, off))
	var pull := Motion.in_out(Motion.seg(t, off - 0.06, off + 0.43))
	var cradle := Motion.in_out(Motion.seg(t, off + 0.23, off + 1.0))
	_box.position = Vector3(0.15 * pull - 1.36 * cradle, 0.15 * rise - 0.83 * cradle, 0.91 * pull)
	_box.rotation = Vector3(-0.09 * cradle, -0.14 * cradle, 0.11 * cradle)
	_glass.position = node.to_local(_box.to_global(Vector3(0, 0, BOX_D + 0.006)))
	_glass.rotation = _box.rotation
	var actor = ctx["actor"].call(String(lift["actor"]))
	if actor == null:
		return
	var grip := Motion.in_out(Motion.seg(t, off - 0.68, off - 0.29))
	actor.aim_hand("l", _box.to_global(Vector3(-0.53 + 0.69 * cradle, -0.39, lerpf(0.13, 0.0, pull))), grip)
	actor.aim_hand("r", _box.to_global(Vector3(-0.28 + 0.70 * cradle, -0.68, lerpf(0.12, 0.0, pull))), grip)
	var glance := sin(PI * Motion.seg(t, start, off - 0.38))
	actor.tilt_head(-0.14 + 0.37 * cradle, -0.62 * glance)


func _pose_discovery(t: float, discovery: Dictionary, ctx: Dictionary) -> void:
	var start := float(discovery["start"])
	var notice := float(discovery["notice"])
	var gesture := float(discovery["guard"])
	var look_up := Motion.in_out(Motion.seg(t, notice - 0.28, notice))
	var dismiss := Motion.in_out(Motion.seg(t, gesture - 0.24, gesture + 0.12))
	dismiss *= 1.0 - Motion.in_out(Motion.seg(t, gesture + 0.34, gesture + 0.66))
	var painter = ctx["actor"].call("beroud")
	if painter != null:
		var place := Motion.in_out(Motion.seg(t, start, start + 0.36)) * (1.0 - look_up)
		painter.aim_hand("l", _easel.to_global(Vector3(-0.40, 0.99, 0.13)), place)
		painter.tilt_head(0.16 - 0.47 * look_up, -0.58 * look_up + 0.61 * dismiss)
	var guard = ctx["actor"].call("discovery_guard")
	if guard != null:
		var shoulder: Vector3 = guard.bone_world("upperarm_l")
		guard.aim_hand("l", shoulder + Vector3(0.48, 0.28, 0.29), dismiss)
		guard.tilt_head(-0.13 * dismiss, -0.42 * dismiss)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var mode := String(_p.get("mona", "hung"))
	var discovery: Dictionary = _p.get("discovery", {})
	var discovered := t >= float(discovery.get("start", INF))
	var copyist_present := discovered and t < float(discovery.get("end", INF))
	_box.visible = mode != "empty" and not discovered
	_easel.position = EASEL_DISCOVERY if copyist_present else EASEL_HOME
	_easel.rotation.y = 0.28 if copyist_present else 0.0
	_easel_painting.visible = not copyist_present
	# The glass pane: in Peruggia's hands, then pressed into the box face and seated on `glass_in`.
	var box_face := Vector3(0, BOX_Y, -D * 0.5 + BOX_D + 0.006)
	var seat_t := float(_p.get("glass_in", -100.0))
	var hold_t := float(_p.get("hold_from", seat_t - 1.6))
	var held := box_face + Vector3(0.0, -0.08, 0.34)
	var k := Motion.in_out(Motion.seg(t, seat_t - 0.7, seat_t))
	var pos := held.lerp(box_face, k)
	var tilt := lerpf(0.22, 0.0, k)
	var settle := Motion.impact(t - seat_t, 0.012, 9.0, 14.0) if t >= seat_t else 0.0
	pos.z += settle
	_glass.visible = mode != "empty" and not discovered and t >= hold_t
	_glass.position = pos
	_glass.rotation = Vector3(-tilt, 0, 0)
	var tap_t := float(_p.get("tap", -100.0))
	_glass_mat.set_shader_parameter("sweep", lerpf(-0.6, 1.6, Motion.seg(t, seat_t - 0.05, seat_t + 0.75)) if t < tap_t else
		lerpf(-0.6, 1.6, Motion.seg(t, tap_t, tap_t + 0.6)))
	# Peruggia's hands on the pane's edges, then the knuckle tap.
	var pid := String(_p.get("peruggia", ""))
	if pid != "" and ctx.has("actor"):
		var a = ctx["actor"].call(pid)
		if a != null and t >= hold_t:
			var half := (BOX_W - 0.2) * 0.5
			var rw := 1.0 - Motion.seg(t, seat_t + 0.3, seat_t + 0.7)
			var lw := 1.0
			var r_at := node.to_global(pos + Vector3(-half * 0.9, -0.28, 0.04))
			var l_at := node.to_global(pos + Vector3(-half * 0.85, 0.2, 0.04))
			if t > seat_t + 0.3:
				var tk := Motion.seg(t, tap_t - 0.28, tap_t)
				var back := Motion.seg(t, tap_t, tap_t + 0.22)
				var knock := node.to_global(box_face + Vector3(-0.2, 0.05, 0.02 + 0.1 * (1.0 - Motion.out_cubic(tk)) + 0.1 * Motion.in_out(back)))
				var rest := node.to_global(box_face + Vector3(-0.45, 0.1, 0.12))
				l_at = rest.lerp(knock, Motion.in_out(Motion.seg(t, seat_t + 0.3, tap_t - 0.3)) if t < tap_t - 0.28 else 1.0)
				if t >= tap_t - 0.28:
					l_at = knock
			a.aim_hand("l", l_at, lw)
			a.aim_hand("r", r_at, rw)
			var glance := Motion.in_out(Motion.seg(t, tap_t + 0.12, tap_t + 0.42))
			a.tilt_head(-0.1 + 0.08 * glance, 0.35 - 0.8 * glance)
	_pose_lift(node, t, ctx)
	if copyist_present:
		_pose_discovery(t, discovery, ctx)
	# Dust drifting in the light.
	for i in _mote_seed.size():
		var s: Array = _mote_seed[i]
		var ph := float(s[3]) + t * float(s[4]) * 6.0
		var p := Vector3(float(s[0]) + sin(ph) * 0.25, fposmod(float(s[1]) + t * float(s[4]), 9.0) + 0.3, float(s[2]) + cos(ph * 0.7) * 0.25)
		_motes.set_instance_transform(i, Transform3D(Basis.IDENTITY, p))
	var face := _box.to_global(Vector3(0, 0, BOX_D + 0.02))
	return {
		"mona": face, "glass": node.to_global(pos), "box": face,
		"stool": node.to_global(Vector3(float(_p.get("stool", [-0.85, -6.95])[0]), 0.47, float(_p.get("stool", [-0.85, -6.95])[1]))),
		"pegs": node.to_global(Vector3(0, BOX_Y, -D * 0.5 + 0.03)),
		"easel": _easel.to_global(Vector3(0, 1.2, 0.1)),
		"door_e": node.to_global(Vector3(W * 0.5, 2.5, 0)),
		"cana": node.to_global(Vector3(-W * 0.5 + 0.1, 5.0, 0)),
	}
