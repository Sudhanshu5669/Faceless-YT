## Purulia, December 1995: a village of mud-walled houses on red laterite among paddy fields (dawn and night), the
## white three-storey building, the postman's road and the night train.
##
## Local frame: village at the origin (cameras look toward -z); the hero house door at (-2.9, 0.35, -2.1); the tree with
## the parachute at (2.4, 0, -3.4); the spilled box at (0.55, 0, -0.2); the crowd's box at (4.6, 0, -7.0); the pit at
## (-7, 0, 1.6); the well at (8, 0, 2); the selling spot at (-12, 0, 7); the white building at (45, 0, -34), its missed
## crates at (45, 0, -3). ROAD at x -90 (postman), TRAIN at x -180.
##
## params (all times): door (hero door opens), lid (hero box opens), loop (from here the door is shut and the box
## closed again, until door2), door2, rain [from, to] (parachutes falling over the fields), flight (plane passes over),
## miss [from, to], crowd_lid, drop (rifle into the well), swap (rifle for cash), ride [from, to], knock, lower
## (newspaper down). actors: digger, wellman, seller, buyer, postman
## anchors: door, box, tree_chute, plane, crowd_box, pit, well, swap_spot, bike, office_door, window
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const SADDLE := Vector3(0.18, 0.68, 0.0)   # top of the postman's saddle, bike frame
const CRANK := Vector3(0.08, 0.40, 0.0)
const PEDAL_R := 0.09
const GRIP := Vector3(-0.14, 0.93, 0.22)
const ROAD := Vector3(-90.0, 0.0, 0.0)
const TRAIN := Vector3(-180.0, 0.0, 0.0)
const WELL := Vector3(8.0, 0.0, 2.0)
const PIT := Vector3(-7.0, 0.0, 1.6)
const SELL := Vector3(-12.0, 0.0, 7.0)
const WHITE := Vector3(45.0, 0.0, -34.0)
const CROWD := Vector3(4.6, 0.0, -7.0)

var C
var FX
var _p := {}
var _door: Node3D
var _box := {}
var _spill: Node3D
var _crowd := {}
var _glint: OmniLight3D
var _hang: Node3D
var _rain: Array = []
var _miss: Array = []
var _plane := {}
var _plane_light: SpotLight3D
var _under: OmniLight3D
var _pit_dirt: Node3D
var _shovel: Node3D
var _wrapped: Node3D
var _well_gun: Node3D
var _splash
var _rings: Array = []
var _swap_gun: Node3D
var _swap_cash: Node3D
var _bike: Node3D
var _cranks: Array = []    # [arm, pedal block, side (+1 = his left, +z), phase]
var _wheels: Array = []
var _road_props: Array = []
var _envelope: Node3D
var _train_poles: Array = []
var _paper: Node3D


func _t(key: String, fallback: float = 1e9) -> float:
	return float(_p.get(key, fallback))


func _ground(root: Node3D) -> void:
	var soil := Kit.shader("""
shader_type spatial;
render_mode diffuse_burley;
varying vec3 wp;
//NOISE
void vertex() { wp = VERTEX; }
void fragment() {
	vec2 p = wp.xz;
	float big = fbm(vec3(p * 0.035, 1.0));
	float fine = fbm(vec3(p * 1.7, 3.0));
	float grit = n3(vec3(p * 14.0, 0.0));
	vec3 red = mix(vec3(0.36, 0.15, 0.08), vec3(0.55, 0.30, 0.16), fine);
	red *= 0.85 + 0.3 * grit;
	// paddy plots behind the village: stubble gold and green in a grid of earth bunds
	vec2 cell = floor(p / vec2(11.0, 8.0));
	vec2 f = fract(p / vec2(11.0, 8.0));
	float pick = h3(vec3(cell, 2.0));
	vec3 crop = pick > 0.55 ? mix(vec3(0.34, 0.27, 0.09), vec3(0.5, 0.39, 0.15), fine) : mix(vec3(0.10, 0.17, 0.05), vec3(0.22, 0.28, 0.09), fine);
	crop *= 0.8 + 0.4 * n3(vec3(p * vec2(6.0, 22.0), 2.0));
	float bund = max(step(f.x, 0.05) , step(f.y, 0.07));
	crop = mix(crop, red * 1.15, bund);
	float field = smoothstep(-11.0, -14.0, p.y + (big - 0.5) * 7.0) * step(abs(p.x - 45.0), 1000.0);
	field = max(field, smoothstep(19.0, 24.0, abs(p.x) + (big - 0.5) * 9.0));
	field *= 1.0 - smoothstep(26.0, 20.0, length(p - vec2(45.0, -30.0)));
	vec3 col = mix(red * mix(0.85, 1.15, big), crop, field);
	ALBEDO = col;
	ROUGHNESS = 0.97;
	SPECULAR = 0.15;
}
""")
	var pm := PlaneMesh.new()
	pm.size = Vector2(900, 700)
	C.mesh(root, pm, soil, Vector3(-60, 0, -120))
	# Far hills and a tree line.
	var hill := Kit.mat("#1d2418", 1.0)
	for k in 18:
		var x = -420.0 + k * 46.0 + C.h(k, 1) * 20.0
		var s = 30.0 + C.h(k, 2) * 40.0
		Kit.ball(root, s, Vector3(x, -s * 0.45, -300.0 - C.h(k, 3) * 60.0), hill, 20, Vector3(1.7, 0.75, 0.6))
	var centres := []
	for k in 150:
		var x = -300.0 + k * 3.6 + C.h(k, 4) * 4.0
		var r = 2.2 + 2.6 * C.h(k, 5)
		centres.append([Vector3(x, r * 0.8, -95.0 - C.h(k, 6) * 70.0), r])
	C.foliage(root, centres, 70, 1.0, Color("#1f3312"), 8)
	C.grass(root, Rect2(-24, -34, 50, 44), 2200, 0.16, Color("#6d6a28"), 21)
	C.grass(root, Rect2(22, -24, 46, 34), 1400, 0.22, Color("#5d6a24"), 31)


func _village(root: Node3D) -> void:
	C.hut(root, Vector3(-2.0, 0, -4.0), 0.0, 5.0, 3.8, false, 0, true)
	Kit.omni(root, Vector3(-3.0, 1.9, -2.5), "#ffb870", 0.5, 1.6, false, 0.0)
	var homes := [[-10.0, -9.0, 0.55, false, 1], [8.5, -12.5, -0.5, true, 2], [14.5, -3.0, -1.2, false, 3],
		[-14.0, -1.0, 1.2, true, 2], [-3.5, -18.0, 0.15, false, 1], [10.0, -24.0, -0.25, true, 0], [-17.0, -17.0, 0.7, false, 3]]
	for a: Array in homes:
		C.hut(root, Vector3(a[0], 0, a[1]), a[2], 4.6, 3.6, a[3], a[4])
	for a: Array in [[-6.6, -7.5, 6.5], [13.0, -9.0, 7.4], [-19.0, 4.0, 6.0], [18.0, 6.0, 5.4], [-12.0, -22.0, 7.0], [4.0, -27.0, 6.4]]:
		C.palm(root, Vector3(a[0], 0, a[1]), a[2], int(a[0] * 7 + 100))
	C.tree(root, Vector3(2.9, 0, -3.9), 5.4, 11, Color("#375a20"), 560)
	C.tree(root, Vector3(-21.0, 0, -8.0), 7.5, 23, Color("#2c4a1a"), 500)
	C.tree(root, Vector3(21.0, 0, -18.0), 8.5, 37, Color("#2c4a1a"), 500)
	# Pots, a woodpile, a string cot by the hero house.
	var clay := Kit.mat("#9a4a2a", 0.85)
	for a: Array in [[-4.55, -1.75, 0.27], [-4.1, -1.55, 0.2], [0.1, -1.8, 0.22]]:
		Kit.ball(root, a[2], Vector3(a[0], 0.35 + a[2] * 0.9, a[1]), clay, 18)
		Kit.cyl(root, a[2] * 0.55, a[2] * 0.45, 0.1, Vector3(a[0], 0.35 + a[2] * 1.9, a[1]), clay, 14)
	var wood: Material = Kit.mat("#5a3c24", 0.9)
	for k in 16:
		Kit.rod(root, Vector3(-5.6, 0.12 + (k / 5) * 0.13, 0.0 - (k % 5) * 0.14), Vector3(-4.7, 0.12 + (k / 5) * 0.13, 0.05 - (k % 5) * 0.14), 0.055, wood, 6)


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	FX = load(Paths.repo_path("episodes/bombay_gold/gags/fx.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "field"))
	_ground(root)
	_village(root)
	# The hero door (hinged on its left edge), a dark room behind it.
	_door = C.node(root, Vector3(-3.42, 0.35, -2.04))
	var wood = C.tex(C.BG, "weathered_brown_planks", 1.2, Color(0.4, 0.27, 0.18))
	Kit.box(_door, Vector3(1.04, 1.84, 0.07), Vector3(0.52, 0.92, 0), wood)
	for y: float in [0.35, 0.95, 1.55]:
		Kit.box(_door, Vector3(1.0, 0.07, 0.03), Vector3(0.52, y, 0.05), Kit.mat("#2a2018", 0.6, 0.5))
	Kit.ball(_door, 0.04, Vector3(0.9, 0.92, 0.07), Kit.mat("#8a7a50", 0.3, 0.8), 8)
	var porch := Kit.omni(root, Vector3(-2.0, 2.5, -1.3), "#ffb060", 0.7, 5.0, false, 0.15)
	porch.name = "porch"
	# The parachute caught in the tree, a box swinging under it.
	var chute = C.parachute(root, 1.35, "#8a8c52", 1)
	chute.position = Vector3(1.25, 1.55, -2.3)
	chute.rotation = Vector3(0.18, 0.0, -0.16)
	_hang = C.node(root, Vector3(1.25, 1.55, -2.3))
	Kit.box(_hang, Vector3(0.62, 0.3, 0.36), Vector3(0, -0.2, 0), Kit.mat("#56603a", 0.75))
	Kit.box(_hang, Vector3(0.64, 0.05, 0.38), Vector3(0, -0.2, 0), Kit.mat("#2c301e", 0.6))
	# The split box on the ground with rifles spilling.
	_box = C.ammo_crate(root, Vector3(0.55, 0.02, -0.1), -0.35, true)
	_spill = C.node(root, Vector3(0.55, 0.0, -0.1))
	C.rifle(_spill, Vector3(-0.35, 0.06, 0.62), Vector3(-PI * 0.5, 0.5, 0), 1.15)
	C.rifle(_spill, Vector3(0.45, 0.06, 0.75), Vector3(-PI * 0.5, -0.35, 0), 1.15)
	C.rifle(_spill, Vector3(0.85, 0.14, 0.2), Vector3(-1.25, -1.1, 0.2), 1.15)
	var loose := Kit.box(root, Vector3(1.2, 0.05, 0.55), Vector3(1.75, 0.06, 0.45), Kit.mat("#4a5432", 0.75), Vector3(0.05, 0.7, 0.04))
	loose.name = "plank"
	_glint = Kit.omni(root, Vector3(0.5, 0.9, 0.1), "#ffd9a0", 0.0, 2.2, false, 0.0)
	# The crowd's box.
	_crowd = C.ammo_crate(root, CROWD + Vector3(0, 0.5, 0), 0.0, true)
	Kit.box(root, Vector3(1.4, 0.5, 0.75), CROWD + Vector3(0, 0.25, 0), C.tex(C.BG, "brown_mud_02", 0.8))
	var c2 = C.parachute(root, 1.6, "#7d8350", 2)
	c2.position = CROWD + Vector3(-1.2, -2.2, -3.0)
	c2.rotation = Vector3(0.5, 0, 0.4)
	# Parachutes falling over the fields, and ones already down.
	for k in 26:
		var p = C.parachute(root, 1.9, "#8a8c52" if k % 3 else "#a8a27a", k)
		var base = Vector3(-34.0 + C.h(k, 41) * 68.0, 0, -18.0 - C.h(k, 42) * 62.0)
		var load_box := Kit.box(p, Vector3(1.0, 0.45, 0.6), Vector3(0, -0.2, 0), Kit.mat("#56603a", 0.75))
		load_box.name = "load"
		_rain.append({"n": p, "base": base, "h": 2.0 + C.h(k, 43) * 34.0, "v": 1.6 + C.h(k, 44) * 1.2, "ph": C.h(k, 45) * 6.0})
	# The white three-storey building.
	var white := Kit.mat("#e6e2d6", 0.85)
	var trim := Kit.mat("#bdb6a4", 0.85)
	Kit.box(root, Vector3(13.0, 10.2, 8.0), WHITE + Vector3(0, 5.1, 0), white)
	for f in 3:
		Kit.box(root, Vector3(13.6, 0.28, 8.6), WHITE + Vector3(0, 3.35 + f * 3.4, 0), trim)
		for k in 5:
			var wx := -5.0 + k * 2.5
			var win := Kit.box(root, Vector3(1.1, 1.9, 0.12), WHITE + Vector3(wx, 1.65 + f * 3.4, 4.0), Kit.mat("#232a30", 0.3, 0.4))
			win.name = "win_%d_%d" % [f, k]
			Kit.cyl(root, 0.55, 0.55, 0.12, WHITE + Vector3(wx, 2.6 + f * 3.4, 4.0), Kit.mat("#232a30", 0.3, 0.4), 20, Vector3(PI * 0.5, 0, 0))
			if (k + f * 2) % 3 == 0:
				var glow := Kit.box(root, Vector3(0.9, 1.7, 0.02), WHITE + Vector3(wx, 1.65 + f * 3.4, 4.08), Kit.lit("#ffb45a", 1.6))
				glow.name = "lit_%d_%d" % [f, k]
	for k in 24:
		Kit.box(root, Vector3(0.16, 0.8, 0.16), WHITE + Vector3(-6.4 + k * 0.557, 10.65, 4.05), white)
	Kit.box(root, Vector3(13.4, 0.16, 0.24), WHITE + Vector3(0, 11.1, 4.05), trim)
	Kit.box(root, Vector3(30.0, 1.6, 0.35), WHITE + Vector3(0, 0.8, 12.0), white)
	for k in 7:
		C.palm(root, WHITE + Vector3(-18.0 + k * 6.0, 0, -9.0 + (k % 2) * 3.0), 6.0 + C.h(k, 5) * 2.0, 90 + k)
	for sx: float in [-9.5, 9.5]:
		C.tree(root, WHITE + Vector3(sx, 0, 3.0), 6.5, 77 + int(sx), Color("#28461a"), 420)
	for sx: float in [-5.5, 0.0, 5.5]:
		Kit.omni(root, WHITE + Vector3(sx, 0.8, 6.0), "#ffb870", 1.5, 11.0, false, 0.8)
	# Its missed crates, far from the walls.
	for k in 5:
		var p = C.parachute(root, 2.0, "#8a8c52" if k % 2 else "#b0aa80", k + 40)
		var base = WHITE + Vector3(-10.0 + k * 5.0 + C.h(k, 61) * 2.0, 0, 29.0 + C.h(k, 62) * 7.0)
		var bx = C.ammo_crate(p, Vector3(0, -0.4, 0), C.h(k, 63) * 2.0, false)
		bx["root"].scale = Vector3.ONE * 1.6
		_miss.append({"n": p, "base": base, "h": 7.0 + C.h(k, 64) * 9.0, "k": k})
	# The plane that comes in low.
	_plane = C.cargo_plane(root, {"hole": true})
	_plane["gear"].visible = false
	for sx: float in [-6.5, 0.0, 6.5]:
		Kit.ball(_plane["root"], 0.16, Vector3(sx, 3.2 if sx == 0.0 else 4.5, -11.9 if sx == 0.0 else -3.4), Kit.lit("#fff2d0", 9.0), 10)
		C.halo(_plane["root"], Vector3(sx, 3.2 if sx == 0.0 else 4.5, -12.0 if sx == 0.0 else -3.5), 2.4, Color(0.6, 0.52, 0.36))
	_plane_light = Kit.spot(_plane["root"], Vector3(0, 1.4, 3.0), Vector3(0, -12.0, 5.0), "#ffd9a0", 0.0, 40.0, 38.0, false, 2.5)
	_under = Kit.omni(root, Vector3.ZERO, "#8fb0ff", 0.0, 26.0, false, 0.15)
	# The pit being dug.
	Kit.cyl(root, 0.62, 0.55, 0.04, PIT + Vector3(0, 0.025, 0), Kit.mat("#140a05", 1.0), 24)
	for k in 30:
		var a := k * TAU / 30.0
		Kit.ball(root, 0.07 + C.h(k, 66) * 0.08, PIT + Vector3(cos(a) * 0.68, 0.03, sin(a) * 0.64), C.tex(C.BG, "brown_mud_02", 0.9, Color(0.9, 0.62, 0.45)), 8, Vector3(1.0, 0.6, 1.0))
	var mud = C.tex(C.BG, "brown_mud_02", 0.9, Color(0.9, 0.62, 0.45))
	Kit.ball(root, 0.55, PIT + Vector3(0.95, -0.05, -0.25), mud, 20, Vector3(1.2, 0.55, 1.0))
	_pit_dirt = C.node(root, PIT)
	for k in 14:
		Kit.ball(_pit_dirt, 0.04 + C.h(k, 71) * 0.05, Vector3.ZERO, mud, 8)
	_shovel = C.node(root)
	Kit.rod(_shovel, Vector3(0, 0.15, 0), Vector3(0, -0.75, 0), 0.022, Kit.mat("#8a6236", 0.7), 8)
	Kit.box(_shovel, Vector3(0.24, 0.3, 0.025), Vector3(0, -0.9, 0), Kit.mat("#4a4e52", 0.35, 0.8))
	_wrapped = C.node(root, PIT + Vector3(-0.75, 0.07, 0.65))
	C.rifle(_wrapped, Vector3.ZERO, Vector3(-PI * 0.5, 0.35, 0), 1.2)
	Kit.box(_wrapped, Vector3(0.62, 0.02, 0.34), Vector3(0, -0.045, 0), Kit.mat("#c8b890", 1.0), Vector3(0, 0.35, 0))
	# The well: a stone ring, dark water, a wooden frame with a pulley and bucket.
	var stone = C.tex(C.BG, "seaworn_sandstone_brick", 0.9, Color(0.78, 0.66, 0.55))
	for k in 18:
		var a := k * TAU / 18.0
		Kit.box(root, Vector3(0.36, 0.75, 0.24), WELL + Vector3(cos(a) * 0.92, 0.375, sin(a) * 0.92), stone, Vector3(0, -a + PI * 0.5, 0))
		Kit.box(root, Vector3(0.4, 0.08, 0.34), WELL + Vector3(cos(a) * 0.92, 0.78, sin(a) * 0.92), stone, Vector3(0, -a + PI * 0.5, 0))
	Kit.cyl(root, 0.82, 0.82, 0.02, WELL + Vector3(0, 0.2, 0), Kit.mat("#06100e", 0.05, 0.3), 32)
	var frame := Kit.mat("#4a3020", 0.9)
	for sx: float in [-1.15, 1.15]:
		Kit.rod(root, WELL + Vector3(sx, 0, -0.2), WELL + Vector3(sx, 2.4, -0.2), 0.07, frame, 8)
	Kit.rod(root, WELL + Vector3(-1.3, 2.35, -0.2), WELL + Vector3(1.3, 2.35, -0.2), 0.06, frame, 8)
	Kit.cyl(root, 0.14, 0.14, 0.08, WELL + Vector3(0, 2.22, -0.2), frame, 14, Vector3(PI * 0.5, 0, 0))
	Kit.rod(root, WELL + Vector3(0.14, 2.2, -0.2), WELL + Vector3(0.5, 0.95, -0.75), 0.008, Kit.mat("#b8a070", 1.0), 5)
	Kit.cyl(root, 0.16, 0.13, 0.26, WELL + Vector3(0.55, 0.95, -0.82), Kit.mat("#7a7f82", 0.35, 0.8), 14)
	_well_gun = C.node(root)
	C.rifle(_well_gun, Vector3.ZERO, Vector3.ZERO, 1.2)
	_splash = FX.layer(root, 90, "spray")
	for k in 3:
		var tm := TorusMesh.new()
		tm.inner_radius = 0.97
		tm.outer_radius = 1.0
		var ring = C.mesh(root, tm, Kit.flat(Color(0.7, 0.85, 0.85, 0.5)), WELL + Vector3(0, 0.215, 0))
		_rings.append(ring)
	# The selling spot: a low mud wall in front, a lamp.
	var wall = C.tex(C.BG, "worn_mossy_plasterwall", 0.6, Color(0.8, 0.52, 0.36))
	Kit.box(root, Vector3(4.2, 0.42, 0.3), SELL + Vector3(0.1, 0.21, 1.25), wall)
	Kit.box(root, Vector3(5.0, 2.7, 0.35), SELL + Vector3(0.0, 1.35, -1.5), wall)
	_swap_gun = C.node(root)
	C.rifle(_swap_gun, Vector3.ZERO, Vector3.ZERO, 1.2)
	_swap_cash = C.node(root)
	for k in 4:
		Kit.box(_swap_cash, Vector3(0.26, 0.022, 0.13), Vector3(0.004 * k, k * 0.024, 0), Kit.mat("#c8a878" if k % 2 else "#a8bc8c", 0.8))
	Kit.box(_swap_cash, Vector3(0.05, 0.1, 0.136), Vector3(0, 0.036, 0), Kit.mat("#e8e4d8", 0.8))
	_postman_road(root)
	_train_set(root)
	return root


func _postman_road(root: Node3D) -> void:
	var dirt = C.tex(C.BG, "brown_mud_02", 0.35, Color(0.9, 0.66, 0.5))
	Kit.box(root, Vector3(44.0, 0.06, 4.0), ROAD + Vector3(0, 0.03, 0), dirt)
	# Scrolling roadside things (a treadmill: they pass while he pedals in place).
	for k in 14:
		var n = C.node(root, ROAD)
		if k % 3 == 0:
			C.palm(n, Vector3.ZERO, 5.0 + C.h(k, 91) * 2.0, 200 + k)
		else:
			C.foliage(n, [[Vector3(0, 0.45, 0), 0.65]], 90, 0.22, Color("#27401a"), 210 + k)
		_road_props.append({"n": n, "x": -22.0 + k * 3.2, "z": -2.9 - C.h(k, 92) * 3.0 if k % 4 else 3.3})
	_bike = C.node(root, ROAD)
	var steel := Kit.mat("#15181a", 0.35, 0.8)
	var rubber := Kit.mat("#0a0a0a", 0.9)
	for wx: float in [-0.58, 0.62]:
		var w = C.node(_bike, Vector3(wx, 0.36, 0))
		var tm := TorusMesh.new()
		tm.inner_radius = 0.31
		tm.outer_radius = 0.36
		C.mesh(w, tm, rubber).rotation.x = PI * 0.5
		for s in 8:
			var a := s * PI / 8.0
			Kit.rod(w, Vector3(cos(a), sin(a), 0) * 0.31, Vector3(cos(a), sin(a), 0) * -0.31, 0.004, Kit.mat("#a8acb0", 0.3, 0.9), 4)
		_wheels.append(w)
	var enamel := Kit.mat("#a8301e", 0.3, 0.45)      # a red frame, so his black legs read against it
	var seat := Vector3(0.22, 0.62, 0)
	var head := Vector3(-0.36, 0.80, 0)
	var rear := Vector3(0.62, 0.36, 0)
	for e: Array in [[rear, CRANK], [CRANK, seat], [rear, seat], [CRANK, head], [seat, head],
			[head, Vector3(-0.58, 0.36, 0)], [head, Vector3(-0.31, 0.95, 0)]]:
		Kit.rod(_bike, e[0], e[1], 0.02, enamel, 8)
	# swept-back handlebars, so his short arms reach the grips
	Kit.rod(_bike, Vector3(-0.31, 0.95, -GRIP.z), Vector3(-0.31, 0.95, GRIP.z), 0.016, steel, 8)
	for sz: float in [-1.0, 1.0]:
		Kit.rod(_bike, Vector3(-0.31, 0.95, sz * GRIP.z), Vector3(GRIP.x - 0.02, GRIP.y, sz * GRIP.z), 0.016, steel, 8)
		Kit.rod(_bike, Vector3(GRIP.x - 0.05, GRIP.y, sz * GRIP.z), Vector3(GRIP.x + 0.04, GRIP.y, sz * GRIP.z), 0.026, rubber, 8)
	Kit.box(_bike, Vector3(0.26, 0.05, 0.13), SADDLE - Vector3(0, 0.025, 0), Kit.mat("#3a2416", 0.7))
	var ring := TorusMesh.new()
	ring.inner_radius = 0.055
	ring.outer_radius = 0.075
	C.mesh(_bike, ring, steel, CRANK).rotation.x = PI * 0.5
	for k in 2:
		var side := 1.0 if k == 0 else -1.0
		var arm = C.node(_bike, CRANK + Vector3(0, 0, side * 0.045))
		Kit.rod(arm, Vector3.ZERO, Vector3(PEDAL_R, 0, 0), 0.012, steel, 6)
		var pedal = Kit.box(_bike, Vector3(0.09, 0.025, 0.08), CRANK, rubber)
		_cranks.append([arm, pedal, side, PI * k])
	Kit.box(_bike, Vector3(0.34, 0.28, 0.2), Vector3(0.6, 0.78, 0), Kit.mat("#8a2a1e", 0.8))
	Kit.cyl(_bike, 0.06, 0.08, 0.1, Vector3(-0.62, 0.82, 0), Kit.lit("#ffe0a0", 6.0), 12, Vector3(0, 0, PI * 0.5))
	Kit.spot(_bike, Vector3(-0.7, 0.85, 0), Vector3(-6.0, 0.0, 0.3), "#ffdc9c", 5.0, 14.0, 30.0, false, 2.0)
	Kit.omni(_bike, Vector3(0.5, 0.75, 1.3), "#ffd0a0", 0.9, 2.4, false, 0.2)      # a soft fill on his legs and the cranks
	# The district office: a porch, a shut green door, a bulb; parachutes lie in the field behind.
	var o := ROAD + Vector3(-34.0, 0, 0)
	var plaster = C.tex(C.BG, "peeling_painted_wall", 0.45, Color(0.9, 0.82, 0.6))
	Kit.box(root, Vector3(4.2, 3.4, 2.6), o + Vector3(-1.6, 1.7, -1.6), plaster)
	Kit.box(root, Vector3(4.8, 0.18, 4.0), o + Vector3(-1.6, 3.5, -1.0), C.tex(C.BG, "clay_roof_tiles_02", 0.8), Vector3(0.12, 0, 0))
	Kit.box(root, Vector3(1.1, 2.1, 0.1), o + Vector3(-1.2, 1.05, -0.26), Kit.mat("#24503c", 0.7))
	for sx: float in [-0.28, 0.28]:
		Kit.box(root, Vector3(0.4, 1.7, 0.03), o + Vector3(-1.2 + sx, 1.1, -0.19), Kit.mat("#2c5c46", 0.7))
	Kit.box(root, Vector3(0.1, 0.2, 0.06), o + Vector3(-1.15, 1.05, -0.17), Kit.mat("#9a8a50", 0.3, 0.8))
	Kit.ball(root, 0.09, o + Vector3(-1.2, 2.55, 0.0), Kit.lit("#ffcc70", 5.0), 10)
	Kit.omni(root, o + Vector3(-1.1, 2.45, 0.45), "#ffbc68", 2.4, 6.0, true, 0.8)
	for k in 3:
		Kit.box(root, Vector3(4.6, 0.14, 0.5), o + Vector3(-1.6, 0.07, 0.25 + k * 0.01), Kit.mat("#8a8276", 0.95))
		break
	for k in 6:
		var p = C.parachute(root, 1.5, "#a8a478", k + 70)
		p.position = o + Vector3(1.0 + k * 1.7 + C.h(k, 95), -2.1 + C.h(k, 96) * 4.5, -9.0 - C.h(k, 97) * 12.0)
		p.rotation = Vector3(0, 0, (C.h(k, 98) - 0.5) * 0.7)
	for k in 3:
		var p2 = C.parachute(root, 0.85, "#c0bc90", k + 80)
		p2.position = o + Vector3(1.9 + k * 1.05, -0.9 + 0.8 * C.h(k, 99), -3.4 - k * 2.2)
		p2.rotation = Vector3(0.1, 0, 0.5 - 0.45 * k)
	Kit.omni(root, o + Vector3(3.0, 2.2, -2.0), "#8aa8ff", 1.6, 9.0, false, 0.4)
	_envelope = C.node(root)
	Kit.box(_envelope, Vector3(0.3, 0.2, 0.012), Vector3.ZERO, Kit.mat("#d8c49a", 0.9))
	Kit.cyl(_envelope, 0.035, 0.035, 0.016, Vector3(0.0, 0.0, 0.0), Kit.mat("#9a1e1a", 0.5), 14, Vector3(PI * 0.5, 0, 0))


func _train_set(root: Node3D) -> void:
	var o := TRAIN
	var maroon := Kit.mat("#6a2a22", 0.45, 0.35)
	var cream := Kit.mat("#d8c8a0", 0.6)
	# The coach wall with one open window (1.5 x 1.3, centre y 2.0).
	Kit.box(root, Vector3(14.0, 1.35, 0.14), o + Vector3(0, 0.68, 0), maroon)
	Kit.box(root, Vector3(14.0, 1.2, 0.14), o + Vector3(0, 3.25, 0), maroon)
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(6.2, 1.35, 0.14), o + Vector3(sx * 3.9, 2.0, 0), maroon)
	Kit.box(root, Vector3(14.0, 0.14, 0.17), o + Vector3(0, 1.22, 0.01), cream)
	for wx: float in [-3.4, 3.4]:
		Kit.box(root, Vector3(1.5, 1.2, 0.04), o + Vector3(wx, 2.0, 0.08), Kit.lit("#a86a30", 0.7))
	for k in 6:
		Kit.rod(root, o + Vector3(-0.8, 1.36 + 0.05 * k, 0.1), o + Vector3(0.8, 1.36 + 0.05 * k, 0.1), 0.006, Kit.mat("#242020", 0.4, 0.8), 5)
		if k > 1:
			break
	Kit.box(root, Vector3(1.8, 2.2, 0.1), o + Vector3(0, 2.0, -1.3), Kit.mat("#7a6a48", 0.8))
	Kit.box(root, Vector3(1.6, 0.5, 0.5), o + Vector3(0, 1.1, -0.9), Kit.mat("#20344a", 0.7))
	Kit.omni(root, o + Vector3(0.45, 2.6, -0.5), "#ffcf88", 1.6, 2.6, true, 0.3)
	Kit.omni(root, o + Vector3(-3.2, 3.4, 2.6), "#6a8ae0", 2.6, 8.0, false, 0.5)
	Kit.omni(root, o + Vector3(3.4, 1.4, 2.2), "#ff9a50", 1.2, 6.0, false, 0.4)
	for k in 5:
		Kit.cyl(root, 0.42, 0.42, 0.3, o + Vector3(-5.6 + k * 2.8, 0.1, 0.1), Kit.mat("#14120f", 0.5, 0.7), 20, Vector3(PI * 0.5, 0, 0))
	_paper = C.node(root, o + Vector3(0, 1.9, -0.28))
	Kit.box(_paper, Vector3(0.78, 0.56, 0.008), Vector3.ZERO, Kit.mat("#d6d0bc", 0.95))
	Kit.text(_paper, "THE EVENING NEWS", 0.07, "#161410", Vector3(0, 0.21, 0.006), Vector3.ZERO)
	for k in 7:
		for sx: float in [-0.19, 0.19]:
			Kit.box(_paper, Vector3(0.32, 0.016, 0.002), Vector3(sx, 0.12 - k * 0.055, 0.006), Kit.mat("#55504a", 0.9))
	for k in 6:
		var pole = C.node(root, o)
		Kit.rod(pole, Vector3(0, 0, 0), Vector3(0, 5.0, 0), 0.035, Kit.mat("#0c0a08", 0.9), 8)
		Kit.box(pole, Vector3(0.9, 0.07, 0.07), Vector3(0, 4.6, 0), Kit.mat("#0c0a08", 0.9))
		_train_poles.append(pole)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	var loop_t := _t("loop")
	var looping := t >= loop_t
	# The hero door and box.
	var open_at := _t("door2") if looping else _t("door", 0.0)
	_door.rotation.y = -1.75 * Motion.out_back(clampf((t - open_at) / 0.55, 0.0, 1.0)) if t > open_at else 0.0
	var lid_t := _t("lid")
	var lk := 0.0 if looping or t < lid_t else Motion.out_back(clampf((t - lid_t) / 0.4, 0.0, 1.0))
	_box["lid"].rotation.x = -2.15 * lk
	_spill.visible = true
	_glint.light_energy = 1.6 * lk * (0.8 + 0.2 * sin(t * 7.0))
	_hang.rotation = Vector3(0.05 * sin(t * 1.3), 0, -0.16 + 0.09 * sin(t * 1.7))
	var ct := _t("crowd_lid")
	_crowd["lid"].rotation.x = -2.1 * (Motion.out_back(clampf((t - ct) / 0.5, 0.0, 1.0)) if t > ct else 0.0)
	# Parachutes over the fields.
	var rain: Array = _p.get("rain", [1e9, 1e9])
	var raining := t >= float(rain[0]) and t < float(rain[1])
	for r: Dictionary in _rain:
		var n: Node3D = r["n"]
		n.visible = raining
		if raining:
			var y: float = maxf(r["h"] - (t - float(rain[0])) * r["v"], -0.2)
			var down := y <= -0.15
			var sway: float = 0.0 if down else sin(t * 1.4 + r["ph"])
			n.position = (r["base"] as Vector3) + Vector3(sway * 0.8, y, 0)
			n.rotation = Vector3(0, r["ph"], sway * 0.12)
			if down:
				n.position.y = -2.4
				n.rotation = Vector3(0.45, r["ph"], 0.55)
	var miss: Array = _p.get("miss", [1e9, 1e9])
	var missing := t >= float(miss[0]) and t < float(miss[1])
	for m: Dictionary in _miss:
		var n: Node3D = m["n"]
		n.visible = missing
		if missing:
			var y: float = maxf(m["h"] - (t - float(miss[0])) * 5.2, 0.5)
			n.position = (m["base"] as Vector3) + Vector3(0.5 * sin(t * 1.5 + m["k"]) * minf(y * 0.2, 1.0), y, 0)
			n.rotation = Vector3(0, 0, 0.1 * sin(t * 1.8 + m["k"]) * minf(y * 0.2, 1.0))
	# The plane: comes from far ahead and roars over the roofs.
	var ft := _t("flight")
	var flying := t > ft - 2.0 and t < ft + 4.0
	_plane["root"].visible = flying
	var plane_pos := Vector3(0, 40, -300)
	if flying:
		var u := t - ft
		plane_pos = Vector3(0.8, 13.5 + 0.8 * sin(u * 1.1), -34.0 + u * 19.0)
		_plane["root"].position = plane_pos
		_plane["root"].rotation = Vector3(0.0, PI, 0.05 * sin(u * 1.7))
		C.fly(_plane, t)
		_plane_light.light_energy = 6.0
	_under.light_energy = 7.0 if flying else 0.0
	_under.position = plane_pos + Vector3(7.0, -4.0, 9.0)
	# Digging: the shovel in the digger's hands, clods flying.
	var digger = ctx["actor"].call(String(_p.get("digger", ""))) if ctx.has("actor") else null
	_shovel.visible = false
	if digger != null and digger.visible:
		var a: Vector3 = inv * digger.bone_world("hand_r")
		var b: Vector3 = inv * digger.bone_world("hand_l")
		var low := a if a.y < b.y else b
		var high := b if a.y < b.y else a
		var dir := (low - high)
		if dir.length() < 0.08:
			dir = Vector3(0.1, -1.0, 0.1)
		dir = dir.normalized().lerp(((PIT + Vector3(0, 0.1, 0)) - low).normalized(), 0.55).normalized()
		_shovel.visible = true
		_shovel.position = low
		var x := dir.cross(Vector3.FORWARD).normalized()
		_shovel.basis = Basis(x, -dir, x.cross(-dir).normalized())
	for k in _pit_dirt.get_child_count():
		var cl := _pit_dirt.get_child(k) as Node3D
		var ph = fmod(t * 1.25 + C.h(k, 72) * 0.25, 1.0)
		cl.visible = digger != null and digger.visible and ph < 0.75
		cl.position = Vector3(0.1 + ph * (0.9 + C.h(k, 73) * 0.4), 0.15 + 2.4 * ph * (0.75 - ph), -ph * 0.4 + (C.h(k, 74) - 0.5) * 0.4 * ph)
	# The well: a rifle held over the mouth, dropped on `drop`.
	var wm = ctx["actor"].call(String(_p.get("wellman", ""))) if ctx.has("actor") else null
	var drop := _t("drop")
	var hold := WELL + Vector3(0.0, 1.12, 0.8)
	if t < drop:
		var lift := Motion.smooth(clampf((t - (drop - 0.7)) / 0.5, 0.0, 1.0))
		var at := hold + Vector3(0, 0.12 * lift, -0.3 * lift)
		_well_gun.position = at
		_well_gun.rotation = Vector3(0, 0.0, 0.0)
		if wm != null and wm.visible:
			wm.aim_hand("r", gt * (at + Vector3(-0.22, -0.02, 0)), 1.0)
			wm.aim_hand("l", gt * (at + Vector3(0.24, 0.0, 0)), 1.0)
		_well_gun.visible = true
	else:
		var age := t - drop
		var y := 1.24 - 4.9 * age * age
		_well_gun.position = WELL + Vector3(0, y, 0.5 - 0.35 * minf(age * 3.0, 1.0))
		_well_gun.rotation = Vector3(0.0, age * 1.5, -age * 4.0)
		_well_gun.visible = y > 0.2
	FX.begin(_splash)
	var hit := drop + sqrt((1.24 - 0.22) / 4.9)
	var since := t - hit
	if since > 0.0 and since < 1.1:
		for k in 80:
			var a = C.h(k, 81) * TAU
			var sp = 0.2 + C.h(k, 82) * 1.0
			var v = Vector3(cos(a) * sp * 0.6, 1.2 + C.h(k, 83) * 3.2, sin(a) * sp * 0.6)
			var p: Vector3 = WELL + Vector3(0, 0.25, 0.12) + v * since + Vector3(0, -4.9 * since * since, 0)
			if p.y > 0.2:
				FX.add(_splash, p, 0.07 + 0.08 * since, Color(C.h(k, 84), 0, 0, 0.85 * (1.0 - since / 1.1)))
	var view := node.get_viewport().get_camera_3d()
	FX.finish(_splash, (inv * view.global_position) if view else Vector3(0, 5, 5), t)
	for k in 3:
		var ring: MeshInstance3D = _rings[k]
		var u := since - k * 0.16
		ring.visible = u > 0.0 and u < 0.7
		ring.scale = Vector3.ONE * (0.1 + clampf(u, 0.0, 0.7))
		ring.scale.y = 0.2
	# The swap: rifle one way, cash the other.
	var seller = ctx["actor"].call(String(_p.get("seller", ""))) if ctx.has("actor") else null
	var buyer = ctx["actor"].call(String(_p.get("buyer", ""))) if ctx.has("actor") else null
	var st := _t("swap")
	var k := Motion.smooth(clampf((t - (st - 0.35)) / 0.55, 0.0, 1.0))
	var left := SELL + Vector3(-0.42, 1.02, 0.18)
	var right := SELL + Vector3(0.42, 1.02, 0.18)
	var gun_at := left.lerp(right + Vector3(-0.05, -0.04, 0), k) + Vector3(0, 0.14 * sin(k * PI), 0)
	var cash_at := right.lerp(left + Vector3(0.05, 0.12, 0), k) + Vector3(0, 0.3 * sin(k * PI) + 0.06, 0.12)
	_swap_gun.position = gun_at
	_swap_gun.rotation = Vector3(0, 0, -0.08)
	_swap_cash.position = cash_at
	if seller != null and seller.visible:
		seller.aim_hand("r", gt * (gun_at + Vector3(-0.2, 0, 0) if k < 0.5 else cash_at), 1.0)
	if buyer != null and buyer.visible:
		buyer.aim_hand("l", gt * (cash_at if k < 0.5 else gun_at + Vector3(0.2, 0, 0)), 1.0)
	# The postman: the road scrolls past while he pedals, then he knocks.
	var ride: Array = _p.get("ride", [1e9, 1e9])
	var riding := t >= float(ride[0]) and t < float(ride[1])
	var travel := (t - float(ride[0])) * 5.0
	for r: Dictionary in _road_props:
		var n: Node3D = r["n"]
		var x: float = fposmod(r["x"] + travel + 22.0, 44.8) - 22.4
		n.position = ROAD + Vector3(x, 0, r["z"])
	_bike.position = ROAD + Vector3(0, 0.02 + 0.015 * sin(t * 11.0), 0)
	for w: Node3D in _wheels:
		w.rotation.z = travel * 2.8
	var pm = ctx["actor"].call(String(_p.get("postman", ""))) if ctx.has("actor") else null
	var turn := travel * 1.4
	for c: Array in _cranks:
		var side: float = c[2]
		var a: float = turn + float(c[3])
		(c[0] as Node3D).rotation.z = a
		(c[1] as Node3D).position = CRANK + Vector3(cos(a) * PEDAL_R, sin(a) * PEDAL_R, side * 0.1)
	if pm != null and pm.visible and riding:
		var bike := _bike.position
		pm.perch(gt * (bike + SADDLE + Vector3(0, 0.005, 0)), 0.3)
		pm.place_hips(gt * (bike + SADDLE + Vector3(0.02, -0.01, 0)), 0.18)
		for c: Array in _cranks:
			var side: float = c[2]      # he faces -x, so his left is +z
			var limb: String = "l" if side > 0 else "r"
			var pedal: Vector3 = bike + (c[1] as Node3D).position
			pm.aim_foot(limb, gt * (pedal + Vector3(0.015, 0.045, 0)), gt.basis * Vector3(-1.0, 0.6, side * 0.15))
			pm.aim_hand(limb, gt * (bike + Vector3(GRIP.x, GRIP.y + 0.01, side * GRIP.z)), 1.0)
	var knocker = ctx["actor"].call(String(_p.get("knocker", ""))) if ctx.has("actor") else null
	_envelope.visible = false
	if knocker != null and knocker.visible:
		var o := ROAD + Vector3(-35.2, 1.25, 0.02)
		var kt := _t("knock")
		var bang := 0.0
		for n2 in 3:
			bang = maxf(bang, exp(-pow((t - kt - n2 * 0.28) * 14.0, 2.0)))
		knocker.aim_hand("l", gt * (o + Vector3(0.08, 0.06, 0.22 - 0.18 * bang)), 1.0 if t < kt + 1.0 else 0.4)
		var held: Vector3 = o + Vector3(0.5, -0.1, 0.72)
		knocker.aim_hand("r", gt * held, 1.0)
		_envelope.position = held + Vector3(0.02, 0.12, 0.04)
		_envelope.rotation = Vector3(-0.2, 0.25, 0.12)
		_envelope.visible = true
	# The train: poles flick past; the newspaper comes down.
	for i in _train_poles.size():
		var pole: Node3D = _train_poles[i]
		pole.position = TRAIN + Vector3(fposmod(t * 19.0 + i * 4.7, 28.0) - 14.0, 0, 1.6)
	var lw := _t("lower")
	var down := Motion.smooth(clampf((t - lw) / 0.5, 0.0, 1.0))
	var rider = ctx["actor"].call(String(_p.get("rider", ""))) if ctx.has("actor") else null
	if rider != null and rider.visible:
		var local := gt.affine_inverse()
		var base: Vector3 = local * rider.global_position
		rider.tilt_head(-0.32 * (1.0 - down))      # chin up, so his glasses stay behind the page
		var grips: Array = []
		for sx: float in [1.0, -1.0]:      # he faces +z: his left is +x
			var limb := "l" if sx > 0 else "r"
			rider.aim_hand(limb, gt * (base + Vector3(sx * 0.31, lerpf(0.72, 0.47, down) + 0.006 * sin(t * 23.0), lerpf(0.3, 0.32, down))), 1.0)
			var hand: Vector3 = local * rider.bone_world("hand_" + limb)
			var elbow: Vector3 = local * rider.bone_world("lowerarm_" + limb)
			grips.append(hand + (hand - elbow).normalized() * 0.028)      # the middle of the ball hand
		var mid: Vector3 = (grips[0] + grips[1]) * 0.5
		var size := (absf(grips[0].x - grips[1].x) + 0.03) / 0.78
		var tilt := -0.75 * down
		_paper.scale = Vector3(size, size, 1.0)
		_paper.rotation.x = tilt
		_paper.position = mid + Basis(Vector3.RIGHT, tilt) * Vector3(0, 0.56 * size * lerpf(0.43, 0.3, down), -0.012)
	_paper.visible = rider != null and rider.visible
	return {"door": gt * Vector3(-2.9, 1.4, -2.0), "box": gt * Vector3(0.55, 0.4, -0.1), "tree_chute": gt * Vector3(1.25, 3.2, -2.3),
		"plane": gt * (plane_pos + Vector3(0, 3.0, 0)), "crowd_box": gt * (CROWD + Vector3(0, 0.9, 0)), "pit": gt * PIT,
		"well": gt * (WELL + Vector3(0, 0.8, 0)), "swap_spot": gt * (SELL + Vector3(0, 1.0, 0.18)), "bike": gt * (ROAD + Vector3(0, 1.0, 0)),
		"office_door": gt * (ROAD + Vector3(-35.2, 1.4, 0)), "window": gt * (TRAIN + Vector3(0, 2.0, 0))}
