## The Quai du Louvre, Paris, August 1911: the Louvre's long river front (arcaded ground floor, pedimented windows,
## pilasters, a balustrade and a slate mansard with dormers; a domed pavilion flying the tricolour; the three-arched
## gate of the Guichets with iron gates), the cobbled quay with plane trees, cast-iron gas lamps and the bouquinistes'
## green boxes on the river parapet; the Seine with a barge; across the water the Pont des Arts, the Left Bank and the
## dome of the Institut de France; the Eiffel Tower far downriver. Life: horse-drawn fiacres both ways, pigeons that
## lift off when someone walks through them.
##
## Local frame: the road runs along X (west = -X, toward the Eiffel Tower). The Louvre is on the north side (-Z), its
## façade at z = FZ facing +Z; the river parapet at z = PZ; the water beyond, the Left Bank at z ~ 160. Ground y 0.
##
## params:
##   pigeons      [x, z] where the flock pecks on the river-side pavement (default [0, 5])
##   lift         t   the flock bursts up and flies off over the river
##   fiacres      [[x0, lane, speed, phase, optional_start], ...] lane: 0 eastbound, 1 westbound
##   gate         "open" | "closed" | {"close": t}  (the Guichets' iron gates swing shut on t)
##   notice       true: the enamel plaque "LE MUSÉE EST FERMÉ LE LUNDI" on the gate pier
##   service      t   time of the cut to the open service entrance and its morning crew
##   escape       {start, lift}: a second flock near the escaping Peruggia
##   crisis       {start, close, reopen}: guards close the gates, then visitors return a week later
## anchors: gate, notice, pigeons, door_service, pavilion, bridge, eiffel, institut, quay_mid
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Toon = preload("res://scripts/actors/toon.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const TEX := "incoming/polyhaven_monalisa/textures/"
const HORSE := "incoming/quaternius_horse/horse.glb"
const FZ := -16.0          # Louvre façade plane
const PZ := 8.0            # river parapet
const LEN := 240.0         # façade length shown
const BAY := 6.0
const GATE_X := -12.0      # the Guichets (three arches)
const GATE_HALF_WIDTH := 2.0 * BAY
const PASSAGE_DEPTH := 22.4
const PAVEMENT_Y := 0.14
const PAV_X := 70.0        # the domed pavilion
const DOOR_X := 21.0       # the workers' service door
const SERVICE_FRONT := FZ + 1.15
const SERVICE_BACK := FZ - 4.5
const SERVICE_HEIGHT := 4.125
const WATER_Y := -6.5

const WATER := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform float t = 0.0;
uniform vec3 deep : source_color = vec3(0.13, 0.2, 0.2);
uniform vec3 shallow : source_color = vec3(0.24, 0.32, 0.3);
varying vec3 wp;
//NOISE
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += 0.04 * sin(wp.x * 0.4 + t * 1.2) + 0.03 * sin(wp.z * 0.6 - t * 0.8);
}
void fragment() {
	vec2 p = wp.xz;
	float n1 = fbm(vec3(p * 0.15 + vec2(t * 0.25, 0.0), t * 0.05));
	float n2 = fbm(vec3(p * 0.8 + vec2(t * 0.6, t * 0.05), t * 0.1));
	vec3 nrm = normalize(vec3((n1 - 0.5) * 0.3 + (n2 - 0.5) * 0.2, 1.0, (n2 - 0.5) * 0.3));
	NORMAL = normalize((VIEW_MATRIX * vec4(nrm, 0.0)).xyz);
	ALBEDO = mix(deep, shallow, n1 * 0.7);
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
}
"""

## A Haussmann front drawn on a box face: cream stone, six storeys of tall windows with dark panes, iron balconies on
## the 2nd and 5th floors, a slate mansard band at the top. UV.x runs along the street, UV.y up (0 at the pavement).
const FACADE := """
shader_type spatial;
uniform float width = 40.0;
uniform float height = 22.0;
uniform vec3 stone : source_color = vec3(0.86, 0.8, 0.68);
uniform vec3 roof : source_color = vec3(0.32, 0.35, 0.4);
uniform float seed = 0.0;
float h1(float x) { return fract(sin(x * 91.7 + seed * 13.1) * 43758.5); }
void fragment() {
	float x = UV.x * width;
	float y = (1.0 - UV.y) * height;
	float bld = floor(x / 14.0);
	vec3 col = stone * (0.92 + 0.12 * h1(bld));
	float roof_y = height - 3.8;
	if (y > roof_y) {
		col = roof * (0.9 + 0.2 * h1(bld + 3.0));
		float dx = fract(x / 2.6);
		if (y < height - 1.4 && dx > 0.35 && dx < 0.65) col = vec3(0.12, 0.13, 0.16);
	} else {
		float floor_h = roof_y / 6.0;
		float fy = fract(y / floor_h);
		float fl = floor(y / floor_h);
		float wx = fract(x / 2.6);
		bool win = wx > 0.28 && wx < 0.72 && fy > 0.18 && fy < 0.82 && fl >= 1.0;
		bool shop = fl < 1.0 && wx > 0.12 && wx < 0.88 && fy < 0.8;
		if (win) col = vec3(0.1, 0.12, 0.15) + vec3(0.25, 0.22, 0.16) * step(0.86, h1(floor(x / 2.6) + fl * 17.0));
		if (shop) col = vec3(0.18, 0.15, 0.12) + vec3(0.3, 0.18, 0.08) * step(0.7, h1(floor(x / 2.6)));
		if ((fl == 2.0 || fl == 5.0) && fy > 0.16 && fy < 0.24) col = vec3(0.08, 0.08, 0.09);
		if (fy < 0.035) col *= 0.82;
	}
	ALBEDO = col;
	ROUGHNESS = 0.85;
}
"""

var _p := {}
var _water_mat: ShaderMaterial
var _fiacres := []      # [node, horse_anim_player, anim_name, wheels[], x0, lane, speed]
var _gates := []        # [node, side]
var _birds := []        # [node, wing_l, wing_r, seed...]
var _barge: Node3D
var _flag: MeshInstance3D
var _flag_mat: ShaderMaterial
var _service_leaves: Array[Node3D] = []
var _service_ladder: Node3D
var _service_bucket: Node3D


func validate(g: Dictionary) -> Array:
	var e := []
	for k in g.get("params", {}):
		if not (k in ["pigeons", "lift", "fiacres", "gate", "notice", "service", "escape", "crisis"]):
			e.append("quai: unknown param '%s'" % k)
	return e


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	var root := Node3D.new()
	_ground(root)
	_louvre(root)
	_quay_dressing(root)
	_river(root)
	_left_bank(root)
	_eiffel(root)
	_fiacre_build(root)
	_pigeon_build(root)
	if _p.has("service"):
		_service_tools(root)
	return root


func _tex(name: String, scale: float, tint: Color = Color.WHITE) -> StandardMaterial3D:
	return Kit.textured(TEX + name + "_diff_2k.jpg", TEX + name + "_nor_gl_2k.jpg", TEX + name + "_rough_2k.jpg",
		Vector3.ONE * scale, tint, true)


# --- ground --------------------------------------------------------------------------------------------------------

func _ground(root: Node3D) -> void:
	var cobbles := _tex("cobblestone_floor_08", 0.45, Color("cfc6b8"))
	var paving := _tex("granite_tile", 0.35, Color("d9d2c4"))
	var curb := Kit.mat("#b8b0a2", 0.8)
	# The road between the two pavements, the Louvre-side pavement, the river-side pavement.
	Kit.box(root, Vector3(LEN + 200, 0.2, 14.0), Vector3(0, -0.1, -5.0), cobbles)
	Kit.box(root, Vector3(LEN + 200, 0.34, 4.0), Vector3(0, PAVEMENT_Y - 0.17, FZ + 2.0), paving)
	Kit.box(root, Vector3(LEN + 200, 0.34, 6.0), Vector3(0, PAVEMENT_Y - 0.17, 5.0), paving)
	for z in [FZ + 4.0, 2.0]:
		Kit.box(root, Vector3(LEN + 200, 0.18, 0.25), Vector3(0, PAVEMENT_Y - 0.08, z), curb)
	# The parapet along the river: dressed stone, a coping, and the quay wall dropping to the water.
	var stone := _tex("large_sandstone_blocks", 0.5, Color("e2d6c0"))
	Kit.box(root, Vector3(LEN + 200, 1.05, 0.6), Vector3(0, 0.52, PZ + 0.3), stone)
	Kit.box(root, Vector3(LEN + 200, 0.12, 0.8), Vector3(0, 1.08, PZ + 0.3), Kit.mat("#d8ccb4", 0.75))
	Kit.box(root, Vector3(LEN + 200, -WATER_Y + 1.0, 1.0), Vector3(0, WATER_Y * 0.5 - 0.5, PZ + 0.8), stone)


# --- the Louvre's river front --------------------------------------------------------------------------------------

func _louvre(root: Node3D) -> void:
	# Pale cleaned limestone: smooth plaster colour with the ashlar joints of the sandstone blocks in relief.
	var stone := Kit.textured(TEX + "painted_plaster_wall_diff_2k.jpg", TEX + "large_sandstone_blocks_nor_gl_2k.jpg",
		TEX + "painted_plaster_wall_rough_2k.jpg", Vector3.ONE * 0.3, Color("ffe6bc"), true)
	var trim := Kit.textured(TEX + "painted_plaster_wall_diff_2k.jpg", "", TEX + "painted_plaster_wall_rough_2k.jpg",
		Vector3.ONE * 0.5, Color("fff0d2"), true)
	var dark := Kit.mat("#20262c", 0.55, 0.0, 0.35)
	var slate := _tex("roof_slates_02", 0.5, Color("8a95a6"))
	var lead := Kit.mat("#5a6470", 0.55, 0.3)
	var n := int(LEN / BAY)
	for i in n:
		var x := -LEN * 0.5 + (float(i) + 0.5) * BAY
		var on_gate := absf(x - GATE_X) < GATE_HALF_WIDTH
		var on_pav := absf(x - PAV_X) < 15.0
		var on_service := is_equal_approx(x, DOOR_X)
		var z0 := FZ + (2.5 if on_pav else 0.0)
		var lift := 2.0 if on_pav else 0.0
		# Wall slab for the bay (ground + piano nobile), with a plinth.
		if on_service:
			var service_height := 15.5 - SERVICE_HEIGHT
			Kit.box(root, Vector3(BAY, service_height, 1.2), Vector3(x, SERVICE_HEIGHT + service_height * 0.5, z0 - 0.6), stone)
			Kit.box(root, Vector3(1.45, SERVICE_HEIGHT, 1.2), Vector3(x - 2.275, SERVICE_HEIGHT * 0.5, z0 - 0.6), stone)
			Kit.box(root, Vector3(BAY, 0.35, 1.5), Vector3(x, 7.0, z0 - 0.5), trim)
		elif not on_gate:
			Kit.box(root, Vector3(BAY, 15.5 + lift, 1.2), Vector3(x, (15.5 + lift) * 0.5, z0 - 0.6), stone)
			Kit.box(root, Vector3(BAY, 0.8, 1.45), Vector3(x, 0.4, z0 - 0.55), trim)
			Kit.box(root, Vector3(BAY, 0.35, 1.5), Vector3(x, 7.0, z0 - 0.5), trim)
		if not on_gate and absf(x - DOOR_X) > 2.0:
			# Ground floor: an arched window, a keystone.
			Kit.box(root, Vector3(2.5, 4.2, 0.3), Vector3(x, 3.1, z0 + 0.02), dark)
			Kit.cyl(root, 1.25, 1.25, 0.3, Vector3(x, 5.2, z0 + 0.04), dark, 20, Vector3(PI / 2, 0, 0))
			Kit.box(root, Vector3(0.45, 0.7, 0.35), Vector3(x, 6.6, z0 + 0.1), trim)
			for k in 3:
				Kit.box(root, Vector3(0.06, 4.0, 0.08), Vector3(x - 0.62 + k * 0.62, 3.1, z0 + 0.18), Kit.mat("#3a3a36", 0.5))
		# Piano nobile: a tall window with a pediment (triangular / segmental alternating), pilasters between bays.
		var wy := 10.6 + lift * 0.5
		Kit.box(root, Vector3(2.2, 4.4, 0.3), Vector3(x, wy, z0 + 0.02), dark)
		Kit.box(root, Vector3(2.7, 0.25, 0.45), Vector3(x, wy - 2.35, z0 + 0.15), trim)
		Kit.box(root, Vector3(0.22, 4.6, 0.3), Vector3(x - 1.2, wy, z0 + 0.12), trim)
		Kit.box(root, Vector3(0.22, 4.6, 0.3), Vector3(x + 1.2, wy, z0 + 0.12), trim)
		if i % 2 == 0:
			for s in [-1.0, 1.0]:
				Kit.box(root, Vector3(1.6, 0.22, 0.4), Vector3(x + 0.68 * s, wy + 2.75, z0 + 0.18), trim, Vector3(0, 0, -0.42 * s))
		else:
			var seg_p := Kit.cyl(root, 1.4, 1.4, 0.4, Vector3(x, wy + 2.65, z0 + 0.15), trim, 20, Vector3(PI / 2, 0, 0))
			seg_p.scale = Vector3(1, 1, 0.35)
		for k in 3:
			Kit.box(root, Vector3(0.05, 4.2, 0.08), Vector3(x - 0.55 + k * 0.55, wy, z0 + 0.18), Kit.mat("#3a3a36", 0.5))
		Kit.box(root, Vector3(0.55, 8.4, 0.35), Vector3(x - BAY * 0.5, 11.3 + lift * 0.5, z0 + 0.12), trim)
		# Entablature, balustrade, mansard with a dormer, a chimney every third bay.
		var top := 15.5 + lift
		Kit.box(root, Vector3(BAY, 0.7, 1.8), Vector3(x, top + 0.35, z0 - 0.4), trim)
		for k in 6:
			Kit.cyl(root, 0.09, 0.12, 0.75, Vector3(x - BAY * 0.5 + 0.5 + k * 1.0, top + 1.1, z0 - 0.1), trim, 8)
		Kit.box(root, Vector3(BAY, 0.18, 0.5), Vector3(x, top + 1.55, z0 - 0.1), trim)
		var roof := Kit.box(root, Vector3(BAY, 0.4, 8.5), Vector3(x, top + 4.0, z0 - 3.4), slate)
		roof.rotation = Vector3(-1.05, 0, 0)
		if not on_pav:
			Kit.box(root, Vector3(1.6, 2.2, 1.6), Vector3(x, top + 3.0, z0 - 1.5), trim)
			Kit.box(root, Vector3(1.0, 1.4, 0.2), Vector3(x, top + 2.9, z0 - 0.68), dark)
			for s in [-1.0, 1.0]:
				Kit.box(root, Vector3(1.0, 0.16, 1.7), Vector3(x + 0.42 * s, top + 4.3, z0 - 1.5), lead, Vector3(0, 0, -0.5 * s))
		if i % 3 == 1:
			Kit.box(root, Vector3(0.9, 3.0, 1.4), Vector3(x + 1.8, top + 6.5, z0 - 5.0), stone)
	# The wing behind the façade: 22 m deep, its own roof, so nothing reads as a cut-out from any angle.
	for span in [[-LEN * 0.5, GATE_X - GATE_HALF_WIDTH], [GATE_X + GATE_HALF_WIDTH, DOOR_X - 1.55],
			[DOOR_X + 3.0, LEN * 0.5]]:
		var left: float = span[0]
		var right: float = span[1]
		Kit.box(root, Vector3(right - left, 15.5, 20.0), Vector3((right + left) * 0.5, 7.75, FZ - 11.2), stone)
	Kit.box(root, Vector3(4.55, 15.5 - SERVICE_HEIGHT, 20.0),
		Vector3(DOOR_X + 0.725, (15.5 + SERVICE_HEIGHT) * 0.5, FZ - 11.2), stone)
	Kit.box(root, Vector3(4.55, SERVICE_HEIGHT, PASSAGE_DEPTH - 4.5),
		Vector3(DOOR_X + 0.725, SERVICE_HEIGHT * 0.5, (SERVICE_BACK + FZ - PASSAGE_DEPTH) * 0.5), stone)
	Kit.box(root, Vector3(LEN, 6.5, 14.0), Vector3(0, 18.6, FZ - 12.0), slate)
	_pavilion(root, slate, lead, trim)
	_guichets(root, stone)
	_service_door(root, trim)


func _pavilion(root: Node3D, slate: Material, lead: Material, trim: Material) -> void:
	var z0 := FZ + 2.5
	var top := 17.5
	# A tall square dome (a pavillon roof) over the projecting pavilion, a lantern, the tricolour.
	var d := Kit.box(root, Vector3(29.0, 9.0, 14.0), Vector3(PAV_X, top + 6.0, z0 - 6.5), slate)
	d.scale = Vector3(1, 1, 1)
	for s in [-1.0, 1.0]:
		var face := Kit.box(root, Vector3(29.0, 0.5, 10.0), Vector3(PAV_X, top + 6.0, z0 - 6.5 + 4.6 * s), slate)
		face.rotation = Vector3(0.62 * s, 0, 0)
	Kit.ball(root, 7.5, Vector3(PAV_X, top + 10.0, z0 - 6.5), slate, 24, Vector3(1.9, 0.9, 1.0))
	Kit.box(root, Vector3(3.0, 3.0, 3.0), Vector3(PAV_X, top + 17.0, z0 - 6.5), lead)
	Kit.ball(root, 1.6, Vector3(PAV_X, top + 19.0, z0 - 6.5), lead, 16)
	Kit.rod(root, Vector3(PAV_X, top + 19.0, z0 - 6.5), Vector3(PAV_X, top + 27.0, z0 - 6.5), 0.08, Kit.mat("#d8d4cc", 0.4), 8)
	_flag_mat = Kit.shader("""
shader_type spatial;
render_mode cull_disabled;
uniform float t = 0.0;
void vertex() {
	float u = UV.x;
	VERTEX.z += sin(u * 7.0 - t * 6.0) * 0.18 * u + sin(u * 13.0 - t * 9.0) * 0.05 * u;
	VERTEX.y -= u * u * 0.25;
}
void fragment() {
	vec3 c = UV.x < 0.333 ? vec3(0.0, 0.15, 0.53) : (UV.x < 0.667 ? vec3(0.96, 0.96, 0.94) : vec3(0.86, 0.1, 0.17));
	ALBEDO = c;
	ROUGHNESS = 0.8;
}
""")
	var qm := QuadMesh.new()
	qm.size = Vector2(4.5, 3.0)
	qm.subdivide_width = 16
	_flag = MeshInstance3D.new()
	_flag.mesh = qm
	_flag.material_override = _flag_mat
	root.add_child(_flag)
	_flag.position = Vector3(PAV_X + 2.3, top + 25.4, z0 - 6.5)


## The Guichets: three arched passages through the wing (the middle one tall), iron gates in each.
func _guichets(root: Node3D, stone: Material) -> void:
	var iron := Kit.mat("#1e2420", 0.5, 0.4)
	var gold := Kit.mat("#c8a048", 0.35, 0.6)
	var passage_floor := Kit.mat("#9a948a", 0.9)
	var pier_start := GATE_X - GATE_HALF_WIDTH
	for k in 3:
		var cx: float = GATE_X + (k - 1) * 6.2
		var w: float = 4.6 if k == 1 else 3.4
		var h: float = 7.6 if k == 1 else 5.8
		_guichets_pier(root, pier_start, cx - w * 0.5, stone)
		pier_start = cx + w * 0.5
		_passage_vault(root, cx, w * 0.5, h, stone)
		Kit.box(root, Vector3(w, 0.1, PASSAGE_DEPTH),
			Vector3(cx, PAVEMENT_Y - 0.05, FZ - PASSAGE_DEPTH * 0.5), passage_floor)
		# The gates: two leaves of bars with gilded tips, hinged at the piers.
		for side in [-1.0, 1.0]:
			var leaf := Node3D.new()
			root.add_child(leaf)
			leaf.position = Vector3(cx + side * (w * 0.5 - 0.05), PAVEMENT_Y, FZ + 0.1)
			var leaf_width := w * 0.5 - 0.06
			var bars: int = int(leaf_width / 0.16)
			for b in bars:
				var bx: float = -side * (0.08 + b * 0.16)
				Kit.rod(leaf, Vector3(bx, 0.05, 0), Vector3(bx, h * 0.62, 0), 0.022, iron, 6)
				Kit.cyl(leaf, 0.0, 0.04, 0.16, Vector3(bx, h * 0.62 + 0.08, 0), gold, 6)
			Kit.box(leaf, Vector3(leaf_width, 0.07, 0.05), Vector3(-side * leaf_width * 0.5, h * 0.15, 0), iron)
			Kit.box(leaf, Vector3(leaf_width, 0.07, 0.05), Vector3(-side * leaf_width * 0.5, h * 0.5, 0), iron)
			Kit.box(leaf, Vector3(0.05, h * 0.55, 0.05), Vector3(-side * (leaf_width - 0.025), h * 0.325, 0), iron)
			_gates.append([leaf, side])
	_guichets_pier(root, pier_start, GATE_X + GATE_HALF_WIDTH, stone)
	_carrousel(root, stone)
	if bool(_p.get("notice", false)):
		var plate := Kit.box(root, Vector3(1.1, 0.7, 0.04), Vector3(GATE_X + 3.1, 2.3, FZ + 0.52), Kit.mat("#f2f0ea", 0.25, 0.0, 0.8))
		plate.name = "notice"
		Kit.box(root, Vector3(1.16, 0.76, 0.03), Vector3(GATE_X + 3.1, 2.3, FZ + 0.5), Kit.mat("#1f3a7a", 0.3))
		Kit.text(root, "LE MUSÉE\nEST FERMÉ\nLE LUNDI", 0.13, "#1f3a7a", Vector3(GATE_X + 3.1, 2.3, FZ + 0.55))


func _guichets_pier(root: Node3D, left: float, right: float, stone: Material) -> void:
	Kit.box(root, Vector3(right - left, 15.5, PASSAGE_DEPTH),
		Vector3((left + right) * 0.5, 7.75, FZ - PASSAGE_DEPTH * 0.5), stone)


func _passage_vault(root: Node3D, cx: float, radius: float, height: float, stone: Material) -> void:
	# The curved ceiling meets the piers at the spring line. The front and rear faces fill above the same curve.
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var depth := Vector3(0, 0, -PASSAGE_DEPTH)
	var left := Vector3(cx - radius, height - radius, FZ)
	for step in range(1, 25):
		var angle := PI * float(step) / 24.0
		var right := Vector3(cx - radius * cos(angle), height - radius + radius * sin(angle), FZ)
		var top_left := Vector3(left.x, 15.5, FZ)
		var top_right := Vector3(right.x, 15.5, FZ)
		_vault_quad(mesh, 0, left, top_left, top_right, right)
		_vault_quad(mesh, 1, right + depth, top_right + depth, top_left + depth, left + depth)
		_vault_quad(mesh, 2, left, right, right + depth, left + depth)
		left = right
	mesh.generate_normals()
	var vault := MeshInstance3D.new()
	vault.mesh = mesh.commit()
	vault.material_override = stone
	root.add_child(vault)


func _vault_quad(mesh: SurfaceTool, smooth_group: int, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	mesh.set_smooth_group(smooth_group)
	for point in [a, b, c, a, c, d]:
		mesh.add_vertex(point)


## Beyond the passages: the Cour du Carrousel, sunlit, with the far wing of the palace across it.
func _carrousel(root: Node3D, stone: Material) -> void:
	Kit.box(root, Vector3(200.0, 0.2, 120.0), Vector3(GATE_X, -0.1, FZ - 82.0), Kit.mat("#cfc6b4", 0.9))
	var m := Kit.shader(FACADE)
	m.set_shader_parameter("width", 200.0)
	m.set_shader_parameter("height", 24.0)
	m.set_shader_parameter("stone", Vector3(0.93, 0.87, 0.76))
	m.set_shader_parameter("seed", 9.0)
	Kit.box(root, Vector3(200.0, 24.0, 10.0), Vector3(GATE_X, 12.0, FZ - 148.0), stone)
	var face := Kit.quad(root, Vector2(200.0, 24.0), Vector3(GATE_X, 12.0, FZ - 142.95), m)
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The workers' entrance, with a short recessed vestibule and a staffed lodge window.
func _service_door(root: Node3D, trim: Material) -> void:
	var wood := Kit.mat("#4a3524", 0.6)
	var panel := Kit.mat("#6a5139", 0.6)
	var lodge_x := DOOR_X + 1.88
	var lintel_y := 3.35
	var mid_z := (FZ + SERVICE_FRONT) * 0.5
	var depth := SERVICE_FRONT - FZ
	Kit.box(root, Vector3(4.97, 0.75, depth), Vector3(DOOR_X + 0.9, 3.75, mid_z), trim)
	Kit.box(root, Vector3(0.43, lintel_y, depth), Vector3(DOOR_X - 1.32, lintel_y * 0.5, mid_z), trim)
	Kit.box(root, Vector3(0.28, lintel_y, depth), Vector3(DOOR_X + 1.25, lintel_y * 0.5, mid_z), trim)
	Kit.box(root, Vector3(0.75, lintel_y, depth), Vector3(DOOR_X + 2.97, lintel_y * 0.5, mid_z), trim)
	Kit.box(root, Vector3(1.2, 0.85, depth), Vector3(lodge_x + 0.08, 0.425, mid_z), trim)
	Kit.box(root, Vector3(1.2, 1.12, depth), Vector3(lodge_x + 0.08, 2.79, mid_z), trim)
	Kit.box(root, Vector3(1.38, 0.12, 0.35), Vector3(lodge_x + 0.08, 0.87, SERVICE_FRONT), wood)
	Kit.box(root, Vector3(0.046, 1.43, 0.09), Vector3(lodge_x + 0.51, 1.54, SERVICE_FRONT), wood)
	Kit.box(root, Vector3(1.2, 0.065, 0.1), Vector3(lodge_x + 0.08, 2.18, SERVICE_FRONT), wood)
	# The pavement continues as stone inside the vestibule. Warm plaster and a dado catch the street light.
	var vestibule_depth := FZ - SERVICE_BACK
	var vestibule_z := (FZ + SERVICE_BACK) * 0.5
	Kit.box(root, Vector3(4.55, 0.2, vestibule_depth),
		Vector3(DOOR_X + 0.725, PAVEMENT_Y - 0.1, vestibule_z), _tex("granite_tile", 0.35, Color("c5ad91")))
	Kit.box(root, Vector3(0.12, 1.16, vestibule_depth), Vector3(DOOR_X - 1.45, 0.66, vestibule_z), panel)
	Kit.box(root, Vector3(0.18, 3.3, vestibule_depth + depth),
		Vector3(DOOR_X + 1.34, 1.65, (SERVICE_FRONT + SERVICE_BACK) * 0.5), trim)
	Kit.box(root, Vector3(1.1, 1.43, 0.04), Vector3(lodge_x + 0.08, 1.55, FZ + 0.22), Kit.lit("#9b7445", 0.25))
	var lodge_light := OmniLight3D.new()
	lodge_light.position = Vector3(lodge_x + 0.35, 2.0, FZ + 0.7)
	lodge_light.light_color = Color("ffd79f")
	lodge_light.light_energy = 0.37
	lodge_light.omni_range = 2.0
	root.add_child(lodge_light)
	for side in [-1.0, 1.0]:
		var leaf := Node3D.new()
		leaf.position = Vector3(DOOR_X + side * 1.09, PAVEMENT_Y, SERVICE_FRONT - 0.05)
		root.add_child(leaf)
		var x: float = -side * 0.54
		Kit.box(leaf, Vector3(1.08, 3.15, 0.09), Vector3(x, 1.59, 0), wood)
		for y in [0.8, 2.16]:
			Kit.box(leaf, Vector3(0.84, 1.09, 0.04), Vector3(x, y, 0.055), panel)
		Kit.ball(leaf, 0.05, Vector3(-side * 0.91, 1.2, 0.08), Kit.mat("#a1814a", 0.45, 0.35), 10)
		_service_leaves.append(leaf)
	Kit.box(root, Vector3(2.4, 0.31, 0.05), Vector3(DOOR_X, 3.63, SERVICE_FRONT + 0.03), Kit.mat("#efe8d8", 0.7))
	Kit.text(root, "ENTRÉE DU SERVICE", 0.15, "#2a2a30", Vector3(DOOR_X, 3.63, SERVICE_FRONT + 0.07))


func _service_tools(root: Node3D) -> void:
	_service_bucket = _catalog("quaternius_fantasy_props/Bucket_Metal", 0.82)
	root.add_child(_service_bucket)
	_service_bucket.visible = false
	_service_ladder = Node3D.new()
	root.add_child(_service_ladder)
	_service_ladder.visible = false
	# The museum's small wood ladder from the Salon Carré, carried folded by its top step.
	var step := Kit.mat("#8a6a48", 0.6)
	var rail := Kit.mat("#6a4a30", 0.6)
	Kit.box(_service_ladder, Vector3(0.35, 0.05, 0.24), Vector3(0, -0.042, 0), step)
	Kit.box(_service_ladder, Vector3(0.35, 0.045, 0.21), Vector3(0, -0.25, 0.05), step)
	for x in [-0.15, 0.15]:
		Kit.rod(_service_ladder, Vector3(x, -0.44, -0.1), Vector3(x, -0.04, -0.09), 0.018, rail, 6)
		Kit.rod(_service_ladder, Vector3(x, -0.44, 0.18), Vector3(x, -0.04, 0.09), 0.018, rail, 6)


func _pose_service(node: Node3D, t: float, ctx: Dictionary) -> void:
	var start := float(_p.get("service", INF))
	var escape: Dictionary = _p.get("escape", {})
	var active := t >= start and t < float(escape.get("start", INF))
	for i in _service_leaves.size():
		_service_leaves[i].rotation.y = (1.0 if i == 0 else -1.0) * (1.5 if active else 0.0)
	if _service_ladder == null:
		return
	_service_ladder.visible = active
	_service_bucket.visible = active
	if not active:
		return
	var ladder_carrier = ctx["actor"].call("q_ladder")
	var bucket_carrier = ctx["actor"].call("q_bucket")
	_service_ladder.position = node.to_local(ladder_carrier.bone_world("hand_r"))
	_service_ladder.rotation = Vector3(0.14 + 0.09 * sin(7.0 * (t - start)), ladder_carrier.rotation.y, 0.0)
	_service_bucket.position = node.to_local(bucket_carrier.bone_world("hand_l")) - Vector3.UP * 0.26
	_service_bucket.rotation = Vector3(0.12 * sin(8.0 * (t - start) - 0.4), bucket_carrier.rotation.y, 0.0)
	var porter = ctx["actor"].call("q_porter")
	var yawn := Motion.in_out(Motion.seg(t - start, 0.75, 1.35)) * (1.0 - Motion.in_out(Motion.seg(t - start, 1.4, 2.05)))
	porter.tilt_head(-0.25 * yawn, 0.0)


# --- dressing: trees, lamps, bouquinistes -----------------------------------------------------------------------

func _quay_dressing(root: Node3D) -> void:
	var iron := Kit.mat("#24302a", 0.45, 0.35)
	var green := Kit.mat("#2e4a36", 0.55)
	var rng := Kit.rng("quai_dress")
	var x := -LEN * 0.5 + 4.0
	var i := 0
	while x < LEN * 0.5:
		# Plane trees on the river pavement.
		var tid: String = ["quaternius_nature_mega/CommonTree_1", "quaternius_nature_mega/CommonTree_2", "quaternius_nature_mega/CommonTree_4"][i % 3]
		var tree := _catalog(tid, 1.55 + rng.randf_range(-0.1, 0.15))
		if tree != null:
			root.add_child(tree)
			tree.position = Vector3(x + rng.randf_range(-0.6, 0.6), 0.14, 4.4)
			tree.rotation.y = rng.randf_range(0, TAU)
		Kit.cyl(root, 0.62, 0.62, 0.05, Vector3(x, 0.15, 4.4), Kit.mat("#3a3632", 0.6, 0.4), 16)
		# A gas lamp between every other pair of trees.
		if i % 2 == 0:
			_lamp(root, Vector3(x + 4.5, 0.14, 2.6), iron)
			_lamp(root, Vector3(x + 4.5, 0.14, FZ + 3.4), iron)
		# Bouquinistes' boxes on the parapet (most open, lids up, prints pinned inside).
		for b in 2:
			var bx: float = x + 1.5 + b * 2.4
			var open := rng.randf() < 0.7
			Kit.box(root, Vector3(2.0, 0.55, 0.62), Vector3(bx, 1.42, PZ + 0.3), green)
			if open:
				var lid := Kit.box(root, Vector3(2.0, 0.6, 0.05), Vector3(bx, 1.95, PZ + 0.55), green)
				lid.rotation = Vector3(-0.25, 0, 0)
				Kit.box(root, Vector3(1.8, 0.45, 0.02), Vector3(bx, 1.92, PZ + 0.5), Kit.mat(["#e8dcc0", "#d8c8a0", "#f0e6d0"][b], 0.9), Vector3(-0.25, 0, 0))
		x += 9.0
		i += 1


func _lamp(root: Node3D, at: Vector3, iron: Material) -> void:
	Kit.cyl(root, 0.16, 0.22, 0.6, at + Vector3(0, 0.3, 0), iron, 12)
	Kit.cyl(root, 0.06, 0.1, 3.4, at + Vector3(0, 2.3, 0), iron, 10)
	Kit.cyl(root, 0.26, 0.18, 0.55, at + Vector3(0, 4.25, 0), Kit.mat(Color(0.95, 0.93, 0.85, 0.55), 0.1, 0.0, 0.9), 6)
	Kit.cyl(root, 0.0, 0.3, 0.3, at + Vector3(0, 4.65, 0), iron, 6)
	Kit.ball(root, 0.06, at + Vector3(0, 4.85, 0), iron, 8)


func _catalog(id: String, scale: float) -> Node3D:
	var KitDB = load("res://scripts/world/kit_db.gd")
	if KitDB == null:
		return null
	return KitDB.instance(id, scale)


# --- the river and the far bank ------------------------------------------------------------------------------------

func _river(root: Node3D) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(3000, 340)
	plane.subdivide_width = 300
	plane.subdivide_depth = 40
	var w := MeshInstance3D.new()
	w.mesh = plane
	_water_mat = Kit.shader(WATER)
	w.material_override = _water_mat
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(w)
	w.position = Vector3(0, WATER_Y, PZ + 170.0)
	# A barge loaded with sand, a little wheelhouse.
	_barge = Node3D.new()
	root.add_child(_barge)
	Kit.slab(_barge, Vector3(26.0, 2.2, 5.2), 1.2, Vector3(0, 0.4, 0), Kit.mat("#2a2622", 0.6))
	Kit.box(_barge, Vector3(18.0, 0.9, 4.2), Vector3(-2.0, 1.7, 0), Kit.mat("#c9a878", 0.95))
	Kit.box(_barge, Vector3(2.6, 2.2, 3.0), Vector3(10.5, 2.4, 0), Kit.mat("#7a3a2a", 0.6))
	Kit.box(_barge, Vector3(2.8, 0.2, 3.2), Vector3(10.5, 3.55, 0), Kit.mat("#2a2622", 0.6))
	# The Pont des Arts: a deck on seven iron arches between stone piers, a railing.
	var bx := -55.0
	var span := 150.0
	var iron := Kit.mat("#3a4048", 0.5, 0.4)
	var stone := _tex("large_sandstone_blocks", 0.4, Color("e2d6c0"))
	Kit.box(root, Vector3(10.0, 0.35, span), Vector3(bx, 0.9, PZ + span * 0.5), Kit.mat("#8a6a4a", 0.8))
	for s in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.08, 1.0, span), Vector3(bx + 4.9 * s, 1.5, PZ + span * 0.5), iron)
	for k in 7:
		var z0: float = PZ + k * span / 7.0
		var z1: float = z0 + span / 7.0
		var pier := Kit.box(root, Vector3(9.0, -WATER_Y + 0.6, 2.0), Vector3(bx, WATER_Y * 0.5 + 0.3, z1), stone)
		pier.visible = k < 6
		for s in [-1.0, 1.0]:
			var prev: Vector3 = Vector3(bx + 4.4 * s, 0.7, z0)
			for j in range(1, 13):
				var f: float = float(j) / 12.0
				var p: Vector3 = Vector3(bx + 4.4 * s, 0.0, lerpf(z0, z1, f))
				p.y = 0.7 - (1.0 - sin(f * PI)) * 4.5
				Kit.rod(root, prev, p, 0.12, iron, 6)
				prev = p


func _left_bank(root: Node3D) -> void:
	var z := PZ + 160.0
	var rng := Kit.rng("left_bank")
	var x := -700.0
	var k := 0
	while x < 700.0:
		var w := rng.randf_range(30.0, 60.0)
		var h := rng.randf_range(19.0, 24.0)
		if absf(x + w * 0.5 - (-55.0)) < 45.0:
			x += w
			continue
		var m := Kit.shader(FACADE)
		m.set_shader_parameter("width", w)
		m.set_shader_parameter("height", h)
		m.set_shader_parameter("seed", float(k))
		Kit.box(root, Vector3(w, h, 14.0), Vector3(x + w * 0.5, h * 0.5, z + 7.0), Kit.mat("#cfc4ac", 0.85))
		var face := Kit.quad(root, Vector2(w, h), Vector3(x + w * 0.5, h * 0.5, z - 0.02), m, Vector3(0, PI, 0))
		face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		x += w
		k += 1
	# The Institut de France across the Pont des Arts: two curved wings and the dome on its drum.
	var stone := Kit.mat("#ddd0b4", 0.8)
	var ix := -55.0
	Kit.box(root, Vector3(80.0, 16.0, 16.0), Vector3(ix, 8.0, z + 12.0), stone)
	Kit.cyl(root, 9.0, 9.0, 12.0, Vector3(ix, 22.0, z + 8.0), stone, 32)
	for c in 16:
		var a: float = float(c) / 16.0 * TAU
		Kit.cyl(root, 0.45, 0.45, 9.0, Vector3(ix + cos(a) * 9.5, 21.5, z + 8.0 + sin(a) * 9.5), Kit.mat("#efe4cc", 0.7), 8)
	Kit.ball(root, 9.6, Vector3(ix, 28.0, z + 8.0), Kit.mat("#4a5a68", 0.4, 0.4), 32, Vector3(1, 1.1, 1))
	Kit.cyl(root, 1.6, 2.0, 5.0, Vector3(ix, 40.0, z + 8.0), Kit.mat("#c8a048", 0.35, 0.6), 12)


## The Eiffel Tower, far downriver to the west-south-west: a silhouette in the haze.
func _eiffel(root: Node3D) -> void:
	var t := Node3D.new()
	root.add_child(t)
	t.position = Vector3(-2300.0, 0, 760.0)
	var bronze := Kit.mat("#5a4e44", 0.7, 0.2)
	for s in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var a: Vector3 = Vector3(s.x * 62.0, 0, s.y * 62.0)
		var b: Vector3 = Vector3(s.x * 22.0, 57.0, s.y * 22.0)
		var c: Vector3 = Vector3(s.x * 11.0, 116.0, s.y * 11.0)
		Kit.rod(t, a, b, 6.5, bronze, 4, 4.5)
		Kit.rod(t, b, c, 4.5, bronze, 4, 3.0)
	Kit.box(t, Vector3(70.0, 5.0, 70.0), Vector3(0, 57.0, 0), bronze)
	Kit.box(t, Vector3(40.0, 4.0, 40.0), Vector3(0, 116.0, 0), bronze)
	Kit.rod(t, Vector3(0, 116.0, 0), Vector3(0, 276.0, 0), 9.0, bronze, 4, 2.0)
	Kit.box(t, Vector3(16.0, 6.0, 16.0), Vector3(0, 276.0, 0), bronze)
	Kit.rod(t, Vector3(0, 279.0, 0), Vector3(0, 300.0, 0), 1.0, bronze, 4)


# --- life: fiacres and pigeons ------------------------------------------------------------------------------------

func _fiacre_build(root: Node3D) -> void:
	var list: Array = _p.get("fiacres", [[-60.0, 0, 3.2, 0.0], [40.0, 1, 2.8, 0.4], [-120.0, 0, 3.0, 0.7], [110.0, 1, 3.4, 0.2]])
	for f in list:
		var node := Node3D.new()
		root.add_child(node)
		var body_c: String = ["#14161a", "#1e2a24", "#2a1a1a"][_fiacres.size() % 3]
		var shiny := Kit.mat(body_c, 0.5, 0.0, 0.45)
		var wheel_m := Kit.mat(String(["#b8322a", "#d8a830", "#b8322a"][_fiacres.size() % 3]), 0.5)
		# The cab: a body with a rounded roof, windows, the coachman's box in front, lamps.
		Kit.slab(node, Vector3(1.9, 1.15, 1.35), 0.2, Vector3(-0.2, 1.3, 0), shiny)
		Kit.slab(node, Vector3(1.6, 0.15, 1.45), 0.25, Vector3(-0.25, 1.95, 0), shiny)
		for s in [-1.0, 1.0]:
			Kit.box(node, Vector3(0.6, 0.45, 0.02), Vector3(-0.2, 1.45, 0.68 * s), Kit.mat("#202a30", 0.1, 0.0, 1.0))
			Kit.ball(node, 0.09, Vector3(0.85, 1.55, 0.72 * s), Kit.lit("#fff0c0", 0.5), 8)
		Kit.box(node, Vector3(0.7, 0.35, 1.2), Vector3(0.95, 1.65, 0), shiny)
		_coachman(node, Vector3(0.95, 1.85, 0))
		var wheels := []
		for w in [[-0.75, 0.62], [0.65, 0.46]]:
			for s in [-1.0, 1.0]:
				var wh := Node3D.new()
				node.add_child(wh)
				wh.position = Vector3(float(w[0]), float(w[1]), 0.78 * s)
				var r: float = float(w[1])
				var rim := MeshInstance3D.new()
				var tm := TorusMesh.new()
				tm.inner_radius = r - 0.06
				tm.outer_radius = r
				tm.rings = 24
				tm.ring_segments = 6
				rim.mesh = tm
				rim.material_override = Kit.mat("#1a1a1a", 0.5)
				rim.rotation = Vector3(PI / 2, 0, 0)
				wh.add_child(rim)
				for sp in 10:
					var a: float = float(sp) / 10.0 * TAU
					Kit.rod(wh, Vector3.ZERO, Vector3(cos(a), sin(a), 0) * (r - 0.05), 0.018, wheel_m, 5)
				Kit.ball(wh, 0.07, Vector3.ZERO, wheel_m, 8)
				wheels.append([wh, r])
		# Shafts to the horse.
		for s in [-1.0, 1.0]:
			Kit.rod(node, Vector3(0.9, 1.0, 0.42 * s), Vector3(3.3, 1.15, 0.36 * s), 0.035, Kit.mat("#3a2a1a", 0.6), 6)
		var horse := Kit.model(HORSE)
		var bb := Kit.bounds(horse)
		var sc := 2.15 / maxf(bb.size.y, 0.01)
		horse.scale = Vector3.ONE * sc
		var holder := Node3D.new()
		node.add_child(holder)
		holder.add_child(horse)
		holder.position = Vector3(2.55, 0, 0)
		holder.rotation.y = PI / 2
		horse.position = -Vector3(bb.position.x + bb.size.x * 0.5, bb.position.y, bb.position.z + bb.size.z * 0.5) * sc
		var ap := horse.find_child("*", true, false) as AnimationPlayer
		for c in horse.find_children("*", "AnimationPlayer", true, false):
			ap = c as AnimationPlayer
		var anim := ""
		if ap != null:
			for nm in ap.get_animation_list():
				if String(nm).ends_with("Walk"):
					anim = nm
		var from := float(f[4]) if f.size() > 4 else 0.0
		_fiacres.append([node, ap, anim, wheels, float(f[0]), int(f[1]), float(f[2]), float(f[3]), from])


## A coachman on the box: a dark caped coat, a white toon head, a top hat, the reins in front.
func _coachman(node: Node3D, at: Vector3) -> void:
	var coat := Toon.material(Color("2a2a30"), Toon.OUTLINE * 0.7)
	Kit.ball(node, 0.26, at + Vector3(0, 0.25, 0), coat, 16, Vector3(1.0, 1.2, 1.0))
	Kit.ball(node, 0.27, at + Vector3(0.02, 0.78, 0), Toon.material(Color("f2f2ee"), Toon.OUTLINE * 0.7), 20)
	Kit.cyl(node, 0.17, 0.16, 0.3, at + Vector3(0.02, 1.15, 0), Toon.material(Color("141416"), Toon.OUTLINE * 0.5), 16)
	Kit.cyl(node, 0.28, 0.28, 0.02, at + Vector3(0.02, 1.0, 0), Toon.material(Color("141416"), 0.0), 16)
	Kit.ball(node, 0.05, at + Vector3(0.28, 0.8, 0.1), Toon.material(Color("17171a"), 0.0), 8)
	Kit.ball(node, 0.05, at + Vector3(0.28, 0.8, -0.1), Toon.material(Color("17171a"), 0.0), 8)


func _pigeon_build(root: Node3D) -> void:
	var at: Array = _p.get("pigeons", [0.0, 5.0])
	var rng := Kit.rng("pigeons")
	var grey := Toon.material(Color("8a93a4"), Toon.OUTLINE * 0.4)
	var dark := Toon.material(Color("5a6274"), Toon.OUTLINE * 0.3)
	for i in 16:
		var b := Node3D.new()
		root.add_child(b)
		var home := Vector3(float(at[0]) + rng.randf_range(-2.2, 2.2), 0.15, float(at[1]) + rng.randf_range(-1.2, 1.2))
		Kit.ball(b, 0.11, Vector3(0, 0.12, 0), grey, 12, Vector3(1.3, 0.95, 0.9))
		var head := Kit.ball(b, 0.06, Vector3(0.12, 0.22, 0), dark, 10)
		Kit.cyl(b, 0.0, 0.015, 0.04, Vector3(0.18, 0.21, 0), Toon.material(Color("d8b060"), 0.0), 6, Vector3(0, 0, -PI / 2))
		var wl := Kit.ball(b, 0.09, Vector3(-0.02, 0.15, 0.07), dark, 10, Vector3(1.2, 0.25, 0.8))
		var wr := Kit.ball(b, 0.09, Vector3(-0.02, 0.15, -0.07), dark, 10, Vector3(1.2, 0.25, 0.8))
		_birds.append([b, wl, wr, head, home, rng.randf_range(0, TAU), rng.randf_range(-0.6, 0.6), rng.randf_range(0.0, 0.35),
			rng.randf_range(0.0, TAU)])


# --- every frame -------------------------------------------------------------------------------------------------

func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	_water_mat.set_shader_parameter("t", t)
	_flag_mat.set_shader_parameter("t", t)
	_barge.position = Vector3(-90.0 + t * 1.6, WATER_Y, PZ + 40.0)
	# Fiacres roll at a walk; wheels turn with the distance; the horse's walk cycle follows.
	for f in _fiacres:
		var n: Node3D = f[0]
		n.visible = t >= float(f[8])
		var lane: int = f[5]
		var sp: float = f[6]
		var dir := 1.0 if lane == 0 else -1.0
		var x: float = f[4] + dir * sp * t
		n.position = Vector3(x, 0.0, -2.0 if lane == 0 else -7.4)
		n.rotation.y = 0.0 if lane == 0 else PI
		for w in f[3]:
			(w[0] as Node3D).rotation.z = -sp * t / float(w[1])
		var ap: AnimationPlayer = f[1]
		if ap != null and String(f[2]) != "":
			var a := ap.get_animation(String(f[2]))
			ap.play(String(f[2]))
			ap.seek(fposmod(t * sp / 2.2 * a.length / 1.0 + float(f[7]), a.length), true)
	# The gates.
	var gate = _p.get("gate", "open")
	var shut := 0.0
	if gate is Dictionary:
		shut = Motion.in_out(Motion.seg(t, float(gate.get("close", 1e9)), float(gate.get("close", 1e9)) + 1.4))
	elif String(gate) == "closed":
		shut = 1.0
	var crisis: Dictionary = _p.get("crisis", {})
	if t >= float(crisis.get("start", INF)):
		var close_t := float(crisis["close"])
		shut = Motion.in_out(Motion.seg(t, close_t - 0.63, close_t))
		if t >= float(crisis["reopen"]):
			shut = 0.0
	for gl in _gates:
		(gl[0] as Node3D).rotation.y = float(gl[1]) * lerpf(-1.45, 0.0, shut)
	_pose_service(node, t, ctx)
	# Pigeons: pecking and shuffling, then all up at `lift` and away over the river.
	var lift := float(_p.get("lift", 1e9))
	var escape: Dictionary = _p.get("escape", {})
	var second_flock := t >= float(escape.get("start", INF))
	if second_flock:
		lift = float(escape["lift"])
	for b in _birds:
		var bn: Node3D = b[0]
		var home: Vector3 = b[4]
		if second_flock:
			home += Vector3(8.0, 0, 0.0)
		var ph: float = b[5]
		var delay: float = b[7]
		var lt := t - lift - delay
		if lt < 0.0:
			var wander := Vector3(sin(t * 0.4 + ph) * 0.25, 0, cos(t * 0.33 + ph) * 0.2)
			bn.position = home + wander
			bn.rotation.y = float(b[6]) + sin(t * 0.7 + ph) * 0.8
			(b[3] as Node3D).position.y = 0.22 - 0.06 * maxf(0.0, sin(t * 7.0 + ph * 3.0))
			(b[1] as Node3D).rotation.x = 0.0
			(b[2] as Node3D).rotation.x = 0.0
		else:
			var away := Vector3(cos(float(b[8])) * 0.6, 0.0, 1.0).normalized()
			var up := 1.0 - exp(-lt * 1.6)
			bn.position = home + away * (lt * 5.5 + lt * lt * 1.5) + Vector3(0, up * 7.0 + lt * 0.8, 0)
			bn.rotation.y = atan2(-away.z, away.x)
			var flap := sin(lt * 34.0 + ph) * 0.9
			(b[1] as Node3D).rotation.x = flap
			(b[2] as Node3D).rotation.x = -flap
	return {
		"gate": node.to_global(Vector3(GATE_X, 3.0, FZ + 0.2)),
		"notice": node.to_global(Vector3(GATE_X + 3.1, 2.3, FZ + 0.6)),
		"pigeons": node.to_global(Vector3(float(_p.get("pigeons", [0.0, 5.0])[0]), 0.3, float(_p.get("pigeons", [0.0, 5.0])[1]))),
		"door_service": node.to_global(Vector3(DOOR_X, 1.8, SERVICE_FRONT)),
		"pavilion": node.to_global(Vector3(PAV_X, 20.0, FZ + 2.5)),
		"bridge": node.to_global(Vector3(-55.0, 1.5, PZ + 30.0)),
		"eiffel": node.to_global(Vector3(-2300.0, 150.0, 760.0)),
		"institut": node.to_global(Vector3(-55.0, 28.0, PZ + 168.0)),
		"quay_mid": node.to_global(Vector3(0, 1.5, 0)),
	}
