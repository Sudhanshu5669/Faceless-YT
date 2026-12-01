## Location scenery shared by the Reg Spiers coverage in each bay.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const DB = preload("res://scripts/world/kit_db.gd")
const Paths = preload("res://scripts/core/paths.gd")

var C
var _place: String
var _plane: Dictionary
var _rain: Array[MeshInstance3D] = []


func build(g: Dictionary) -> Node3D:
	C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
	_place = g["params"]["place"]
	var root := Node3D.new()
	match _place:
		"london": _street(root)
		"lodging", "workshop", "insert": _room(root, _place)
		"hold": _hold(root)
		"paris": _paris(root)
		"perth": _perth(root)
		"road": _road(root)
		"adelaide": _porch(root)
	return root


func _wood(tint: String, tiles: float = 1.2) -> StandardMaterial3D:
	return C.tex(C.BG, "weathered_brown_planks", tiles, Color(tint))


func _stone(tint: String, tiles: float = 0.40) -> StandardMaterial3D:
	return C.tex(C.DM, "concrete_floor_worn_001", tiles, Color(tint))


func _plaster(tint: String) -> StandardMaterial3D:
	return C.tex(C.BG, "plastered_wall_04", 0.45, Color(tint))


func _practical(root: Node3D, at: Vector3, target: Vector3, tone: String, power: float) -> void:
	Kit.rod(root, at, at + Vector3.UP * 0.74, 0.014, Kit.mat("#292626"))
	Kit.cyl(root, 0.09, 0.23, 0.16, at, Kit.mat("#343b3b", 0.48))
	Kit.cyl(root, 0.19, 0.19, 0.025, at - Vector3.UP * 0.085, Kit.lit(tone, 2.8))
	Kit.spot(root, at, target, tone, power, 8, 37, true, 1.1)


func _fill(root: Node3D, color: String, strength: float = 2.4) -> void:
	Kit.spot(root, Vector3(-1.6, 2.85, 2.24), Vector3(0, 0.8, 0), color, strength, 7, 37, true)
	Kit.spot(root, Vector3(1.52, 2.1, -1.4), Vector3(0, 0.85, 0.05), "#95baff", 1.9, 6, 39, false)


func _window(root: Node3D, x: float, y: float, z: float, width: float, height: float, tint: String) -> void:
	var bezel := Kit.mat("#373838", 0.58)
	Kit.box(root, Vector3(width + 0.15, height + 0.16, 0.12), Vector3(x, y, z), bezel)
	Kit.box(root, Vector3(width, height, 0.027), Vector3(x, y, z + 0.071), Kit.lit(tint, 1.2))
	Kit.box(root, Vector3(width, 0.036, 0.04), Vector3(x, y, z + 0.10), bezel)
	Kit.box(root, Vector3(0.036, height, 0.04), Vector3(x, y, z + 0.10), bezel)
	Kit.box(root, Vector3(width + 0.24, 0.065, 0.23), Vector3(x, y - height * 0.5, z + 0.06), bezel)


func _street(root: Node3D) -> void:
	var pavement := _stone("#585a61", 0.75)
	pavement.roughness = 0.28
	var brick := _plaster("#786052")
	var trim := Kit.mat("#353b44")
	Kit.box(root, Vector3(24, 0.16, 42), Vector3(0, -0.08, -5), pavement)
	Kit.box(root, Vector3(10, 0.11, 5), Vector3(0, -0.048, -0.5), _stone("#5d5557"))
	for k in range(-3, 4):
		var x := k * 3.0
		Kit.box(root, Vector3(2.96, 7.4, 0.4), Vector3(x, 3.7, -4.4), brick)
		Kit.box(root, Vector3(0.19, 7.4, 0.24), Vector3(x - 1.48, 3.7, -4.13), trim)
		for y in [2.25, 4.5, 6.4]:
			_window(root, x, y, -4.13, 0.91, 1.12, "#594530" if k % 2 == 0 else "#223043")
	Kit.box(root, Vector3(10, 0.13, 1.1), Vector3(0, 2.78, -3.7), trim)
	var pole := Vector3(-0.91, 0, -0.93)
	Kit.cyl(root, 0.041, 0.07, 3.1, pole + Vector3.UP * 1.55, trim, 16)
	Kit.rod(root, pole + Vector3.UP * 3, Vector3(-0.30, 3.06, -0.70), 0.037, trim)
	_practical(root, Vector3(-0.34, 2.91, -0.67), Vector3(0, 0.45, 0.20), "#ffc181", 4.5)
	_fill(root, "#ffc997", 4.0)
	var drop := Kit.mat("#86aecf")
	drop.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.albedo_color.a = 0.36
	for k in 63:
		var rain := Kit.box(root, Vector3(0.004, 0.23, 0.004), Vector3.ZERO, drop, Vector3(0, 0, -0.14))
		rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_rain.append(rain)


func _room(root: Node3D, place: String) -> void:
	var is_shop := place == "workshop"
	var floor_mat := _wood("#71513c", 0.75)
	var wall := _wood("#6b4d39", 0.82) if is_shop else _plaster("#9a7959")
	var trim := _wood("#4f3729", 1.5)
	Kit.box(root, Vector3(12, 0.19, 14), Vector3(0, -0.095, -1), floor_mat)
	Kit.box(root, Vector3(10, 3.6, 0.23), Vector3(0, 1.8, -3.55), wall)
	Kit.box(root, Vector3(0.22, 3.6, 9), Vector3(-3.9, 1.8, -0.9), wall)
	Kit.box(root, Vector3(0.22, 3.6, 9), Vector3(3.9, 1.8, -0.9), wall)
	Kit.box(root, Vector3(8, 0.15, 8), Vector3(0, 3.57, -0.9), trim)
	_window(root, 0.28, 2.00, -3.41, 2.02, 1.35, "#547494")
	for x in [-3.45, -2.05, 2.05, 3.45]:
		Kit.box(root, Vector3(0.12, 3.6, 0.13), Vector3(x, 1.8, -3.40), trim)
	if is_shop:
		for k in 4:
			var y := 0.58 + k * 0.49
			Kit.box(root, Vector3(2.34, 0.08, 0.35), Vector3(-1.98, y, -3.13), trim)
			for j in 3:
				Kit.cyl(root, 0.064, 0.067, 0.15, Vector3(-2.74 + j * 0.23 + k * 0.25, y + 0.12, -3.10),
					Kit.mat(["#675a46", "#4b6a61", "#7f4d31"][j], 0.52), 16)
		for k in 7:
			Kit.box(root, Vector3(0.18, 2.32 - k * 0.09, 0.046), Vector3(1.88 + k * 0.14, 1.15 - k * 0.045, -3.10), trim, Vector3(-0.12, 0, -0.13))
	else:
		Kit.box(root, Vector3(1.4, 0.74, 0.5), Vector3(-1.72, 0.37, -2.85), trim)
		Kit.box(root, Vector3(0.72, 0.014, 0.49), Vector3(-1.76, 0.75, -2.85), Kit.mat("#b9a180"))
	_practical(root, Vector3(-0.9, 2.48, 0.78), Vector3(0, 0.8, 0), "#ffcd96", 4.0)
	_fill(root, "#ffcf9c")


func _hold(root: Node3D) -> void:
	var floor := _stone("#4b4b53", 0.71)
	var skin := Kit.mat("#3c424c", 0.49, 0.18)
	var ribs := Kit.mat("#82878b", 0.42, 0.25)
	var webbing := Kit.mat("#8a6d47", 0.85)
	Kit.box(root, Vector3(4.88, 0.16, 17), Vector3(0, -0.08, -3.5), floor)
	for i in range(-4, 5):
		Kit.box(root, Vector3(0.023, 0.014, 17), Vector3(i * 0.53, 0.005, -3.5), ribs)
	for side in [-1, 1]:
		Kit.box(root, Vector3(0.20, 2.26, 17), Vector3(side * 2.46, 1.08, -3.5), skin)
		for i in 10:
			var z := 3.4 - i * 1.47
			Kit.rod(root, Vector3(side * 2.35, 0.06, z), Vector3(side * 2.28, 2.01, z), 0.046, ribs)
			Kit.rod(root, Vector3(side * 2.28, 2.01, z), Vector3(side * 1.70, 2.62, z), 0.046, ribs)
			Kit.rod(root, Vector3(side * 1.70, 2.62, z), Vector3(0, 2.84, z), 0.046, ribs)
		Kit.rod(root, Vector3(side * 2.28, 1.34, -11.7), Vector3(side * 2.28, 1.34, 4.4), 0.023, webbing)
	Kit.box(root, Vector3(4.45, 0.14, 17), Vector3(0, 2.87, -3.5), skin)
	Kit.box(root, Vector3(4.88, 2.7, 0.16), Vector3(0, 1.35, -11.2), skin)
	for z in [-7.7, -4.0, -1.35]:
		Kit.box(root, Vector3(0.37, 0.069, 0.20), Vector3(-0.75, 2.59, z), Kit.lit("#ff6150", 3.5))
		Kit.spot(root, Vector3(-0.75, 2.52, z), Vector3(0, 0.3, z + 0.8), "#ff675b", 5.3, 6, 40, false, 1.2)
	_fill(root, "#ffd4bb", 2.35)
	_dress_crates(root, [[-1.54, -3.0], [1.64, -3.8], [-1.76, -6.1], [1.6, -7.2]])


func _dress_crates(root: Node3D, spots: Array) -> void:
	for p: Array in spots:
		var crate := DB.static_node("quaternius_fantasy_props/Crate_Wooden", 0.86)
		if crate != null:
			root.add_child(crate)
			crate.position = Vector3(p[0], 0.02, p[1])


func _paris(root: Node3D) -> void:
	Kit.box(root, Vector3(125, 0.20, 102), Vector3(0, -0.1, -20), _stone("#548089", 0.16))
	var cream := _plaster("#807b68")
	var blue := Kit.mat("#213b57")
	Kit.box(root, Vector3(23, 6.2, 0.35), Vector3(0, 3.07, -19.8), cream)
	for x in range(-9, 10, 3):
		_window(root, x, 3.05, -19.55, 2.11, 2.10, "#687d8b")
	Kit.box(root, Vector3(6.1, 0.76, 0.12), Vector3(0, 5.3, -19.49), blue)
	Kit.text(root, "PARIS · ORLY", 0.51, "#eee5d3", Vector3(0, 5.3, -19.405))
	_plane = C.cargo_plane(root, {"skin": "#b6c4c6", "stripe": "#2f5270"})
	_plane["root"].position = Vector3(-6.4, 0, -25.8)
	_plane["root"].rotation.y = 0.93
	_plane["root"].scale = Vector3.ONE * 0.70
	Kit.spot(root, Vector3(-8, 7, -9), Vector3(-5, 1, -25), "#adc8e5", 25, 34, 40, false)
	_dress_crates(root, [[-2.0, -2.5], [1.78, -3.0]])
	_fill(root, "#ffd9b9", 3.1)


func _perth(root: Node3D) -> void:
	var tin: StandardMaterial3D = C.tex(C.BG, "corrugated_iron_02", 0.38, Color("#8e8375"))
	var rail := Kit.mat("#444344", 0.48)
	Kit.box(root, Vector3(17, 0.20, 16), Vector3(0, -0.10, -2), _stone("#7f6c51"))
	for side in [-1, 1]:
		Kit.box(root, Vector3(0.20, 5.5, 15.0), Vector3(side * 4.0, 2.75, -2), tin)
		Kit.box(root, Vector3(2.67, 5.5, 0.24), Vector3(side * 3.1, 2.75, -3.9), tin)
	Kit.box(root, Vector3(9.0, 1.8, 0.24), Vector3(0, 4.7, -3.9), tin)
	Kit.box(root, Vector3(8.23, 0.21, 15), Vector3(0, 5.5, -2), tin)
	Kit.box(root, Vector3(4.5, 0.12, 0.14), Vector3(0, 2.99, -3.70), rail)
	Kit.box(root, Vector3(13, 0.23, 6), Vector3(0, -0.12, -7.5), _stone("#a58b66"))
	Kit.box(root, Vector3(18, 8, 0.10), Vector3(0, 3.6, -10.9), Kit.lit("#697e83", 0.75))
	_dress_crates(root, [[-2.7, -1.7], [-2.7, -0.8], [2.7, -2.15]])
	_practical(root, Vector3(0.72, 3.69, 1.05), Vector3(0, 0.35, 0.0), "#ffd4a8", 5.3)
	Kit.spot(root, Vector3(0.50, 3.02, -3.50), Vector3(0, 0.45, 0.0), "#edcea0", 4.8, 8.5, 32, false, 1.4)
	_fill(root, "#ffe0b4", 2.0)


func _road(root: Node3D) -> void:
	var earth := _stone("#9b6042", 0.31)
	var road := _stone("#5a554e", 0.24)
	Kit.box(root, Vector3(125, 0.22, 125), Vector3(0, -0.11, -9), earth)
	Kit.box(root, Vector3(100, 0.055, 4.9), Vector3(0, -0.02, -3.3), road)
	for i in range(-10, 11):
		Kit.box(root, Vector3(1.65, 0.012, 0.035), Vector3(i * 4.2, 0.017, -3.3), Kit.mat("#ccbb98"))
	for i in 20:
		var x: float = -31 + i * 3.20
		var z: float = -7.1 - 4.4 * C.h(i, 18)
		Kit.cyl(root, 0.023, 0.027, 0.70, Vector3(x, 0.35, -6.3), Kit.mat("#775d43"), 7)
		Kit.ball(root, 0.38 + 0.68 * C.h(i, 20), Vector3(x, 0.25, z), Kit.mat("#78784a"), 10, Vector3(1.45, 0.67, 1))
	for y in [0.23, 0.48]:
		Kit.rod(root, Vector3(-36, y, -6.3), Vector3(36, y, -6.3), 0.011, Kit.mat("#776c57"))
	_fill(root, "#ffdfb7", 1.28)


func _porch(root: Node3D) -> void:
	var render := _plaster("#d4bd95")
	var trim := _wood("#786047", 1.5)
	var pavement := _stone("#9b8f78")
	var brick := _stone("#a8694a", 0.95)
	Kit.box(root, Vector3(50, 0.20, 38), Vector3(0, -0.11, 5), Kit.mat("#888c52"))
	Kit.box(root, Vector3(6.60, 0.14, 4.3), Vector3(0, -0.07, -0.9), pavement)
	Kit.box(root, Vector3(2.02, 0.10, 14), Vector3(0, -0.055, 5.0), pavement)
	for side in [-1, 1]:
		Kit.box(root, Vector3(3.4, 3.12, 0.22), Vector3(side * 2.3, 1.56, -0.23), render)
		Kit.box(root, Vector3(3.4, 0.78, 0.23), Vector3(side * 2.3, 0.39, -0.23), brick)
		Kit.box(root, Vector3(0.15, 2.8, 0.15), Vector3(side * 2.8, 1.4, 1.12), trim)
		_window(root, side * 1.63, 1.60, -0.09, 0.99, 1.05, "#534b40")
		Kit.box(root, Vector3(0.20, 3.1, 3.60), Vector3(side * 3.6, 1.55, -1.91), render)
	Kit.box(root, Vector3(7.25, 0.22, 4.35), Vector3(0, 2.91, -0.51), trim, Vector3(0.11, 0, 0))
	Kit.box(root, Vector3(7.85, 3.12, 0.24), Vector3(0, 1.56, -3.18), render)
	Kit.box(root, Vector3(1.27, 0.63, 0.22), Vector3(0, 2.69, -0.23), render)
	Kit.box(root, Vector3(20, 0.13, 3.35), Vector3(0, -0.025, 6.28), pavement)
	for x in [-4.2, 4.2]:
		for k in 9:
			Kit.box(root, Vector3(0.10, 0.69, 0.064), Vector3(x + (k - 4) * 0.31, 0.34, 2.65), Kit.mat("#bbb196"))
		Kit.box(root, Vector3(2.71, 0.068, 0.053), Vector3(x, 0.54, 2.67), trim)
	_fill(root, "#ffe7bb", 1.65)
	Kit.spot(root, Vector3(1.4, 2.2, 1.4), Vector3(0, 0.84, 0), "#ffe0b6", 3.0, 6.0, 43, false)


func pose(_root: Node3D, _g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	if not _plane.is_empty():
		C.fly(_plane, t, 10.0)
	for i in _rain.size():
		var y := fposmod(C.h(i, 5) * 4.5 - t * (3.9 + 0.9 * C.h(i, 7)), 4.5)
		_rain[i].position = Vector3((C.h(i, 3) - 0.5) * 8.4 + y * 0.14, y, -0.8 - C.h(i, 8) * 3.0)
	return {}
