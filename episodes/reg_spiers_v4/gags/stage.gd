## Scene dressing and prop fixtures shared by the Reg Spiers setups.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Paths = preload("res://scripts/core/paths.gd")
const DB = preload("res://scripts/world/kit_db.gd")

var C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
var P = load(Paths.repo_path("episodes/reg_spiers/gags/props.gd")).new()


func scene(root: Node3D, place: String, at: Vector3 = Vector3.ZERO) -> Node3D:
	var scenery = load(Paths.repo_path("episodes/reg_spiers/gags/scenery.gd")).new()
	var bay: Node3D = scenery.build({"params": {"place": place}})
	root.add_child(bay)
	bay.position = at
	if place in ["lodging", "workshop", "insert", "hold", "paris", "perth", "adelaide"]:
		Kit.spot(bay, Vector3(1.65, 2.62, 2.21), Vector3(0, 0.84, 0.11),
			"#ffe2bf", 1.7, 6.8, 42, false, 0.55)
		Kit.spot(bay, Vector3(-1.1, 2.51, -1.63), Vector3(0.15, 0.91, 0.06),
			"#9dbfc5", 3.0, 6.8, 32, false, 0.9)
	match place:
		"lodging", "workshop", "insert": _room_depth(bay, place)
		"hold": _hold_depth(bay)
		"paris", "perth": _freight_depth(bay)
		"adelaide": _street_depth(bay)
	return bay


func _room_depth(bay: Node3D, place: String) -> void:
	var timber: StandardMaterial3D = P.wood("#76533b")
	var brass := Kit.mat("#aa8151", 0.48, 0.22)
	if place == "workshop":
		for x in [-1.76, 1.79]:
			Kit.box(bay, Vector3(0.087, 2.67, 0.109), Vector3(x, 1.33, -1.05), timber)
			for y in [0.69, 1.13, 1.72]:
				Kit.box(bay, Vector3(0.46, 0.05, 0.30), Vector3(x, y, -0.98), timber)
				for i in 3:
					Kit.cyl(bay, 0.047 + i * 0.013, 0.075, 0.11 + i * 0.03,
						Vector3(x - 0.14 + i * 0.12, y + 0.10, -0.91), brass, 12)
		return
	var hanger: Node3D = P.node(bay, Vector3(-1.52, 1.76, -0.75))
	Kit.rod(hanger, Vector3(0, -1.57, 0), Vector3(0, 0.49, 0), 0.028, brass)
	for a in [-1, 1]:
		Kit.rod(hanger, Vector3.ZERO, Vector3(0.26 * a, 0.14, -0.028), 0.014, brass)
	Kit.slab(bay, Vector3(0.54, 0.42, 0.23), 0.041, Vector3(1.45, 0.23, -0.78), Kit.mat("#685340"))


func _hold_depth(bay: Node3D) -> void:
	var metal := Kit.mat("#687375", 0.47, 0.12)
	for i in 7:
		var z := -0.58 - 0.91 * i
		for x in [-1.8, 1.8]:
			Kit.rod(bay, Vector3(x, 0.14, z), Vector3(x, 1.92, z), 0.036, metal)
			Kit.rod(bay, Vector3(x, 1.92, z), Vector3(x * 0.63, 2.49, z), 0.036, metal)
		if i % 2 == 0:
			Kit.cyl(bay, 0.13, 0.17, 0.079, Vector3(0, 2.46, z), Kit.lit("#ffd69d", 1.7), 14)
	Kit.spot(bay, Vector3(0.63, 2.24, -2.59), Vector3(-0.46, 0.70, 0.20), "#8eaebc", 5.0, 6.1, 29, true, 1.35)


func _freight_depth(bay: Node3D) -> void:
	var metal := Kit.mat("#7b8277", 0.55, 0.14)
	for i in 8:
		var x := -1.90 if i % 2 == 0 else 1.95
		var z := -0.68 - 0.59 * i
		var parcel: Node3D = DB.static_node("quaternius_fantasy_props/Crate_Wooden", 0.61 + C.h(i, 22) * 0.30)
		if parcel != null:
			bay.add_child(parcel)
			parcel.position = Vector3(x, 0, z)
			parcel.rotation.y = 0.18 * sin(i * 2.0)
		Kit.box(bay, Vector3(0.09, 3.6, 0.10), Vector3(x * 1.39, 1.8, z), metal)
	Kit.spot(bay, Vector3(-1.45, 3.25, -2.20), Vector3(0.1, 0.12, 0.22), "#d2dccc", 4.3, 9, 32, true, 1.4)


func _street_depth(bay: Node3D) -> void:
	var paint := Kit.mat("#b7b29b", 0.84)
	var leaves := Kit.mat("#60684a", 0.94)
	for side in [-1, 1]:
		for i in 14:
			var x: float = side * (1.85 + i * 0.26)
			Kit.box(bay, Vector3(0.074, 0.63, 0.058), Vector3(x, 0.31, 4.05), paint)
		Kit.rod(bay, Vector3(side * 1.85, 0.46, 4.05), Vector3(side * 5.3, 0.46, 4.05), 0.028, paint)
		for i in 7:
			Kit.ball(bay, 0.31 + C.h(i, side + 9) * 0.47,
				Vector3(side * (1.49 + i * 0.57), 0.37, 3.91 + i * 0.10), leaves, 10, Vector3(1.26, 0.74, 1.0))


func crate(root: Node3D, at: Vector3, marked: bool = true) -> Dictionary:
	var box: Dictionary = C.spiers_crate(root, {"label": false})
	box["root"].position = at
	var sign: Node3D = P.node(box["root"], Vector3(0.06, 0.40, 0.505))
	var stock := Kit.mat("#e7d3a4", 0.91)
	Kit.box(sign, Vector3(0.57, 0.22, 0.008), Vector3.ZERO, stock)
	Kit.text(sign, "PLASTIC PAINT", 0.057, "#3f3022", Vector3(0, 0.046, 0.006))
	Kit.text(sign, "PERTH W.A. · C.O.D.", 0.038, "#824d37", Vector3(0, -0.037, 0.006))
	sign.visible = marked
	box["label"] = sign
	var iron := Kit.mat("#a39a79", 0.64, 0.18)
	Kit.box(box["root"], Vector3(0.105, 0.050, 0.026), Vector3(-0.47, 0.753, 0.475), iron)
	Kit.box(box["lid"], Vector3(0.082, 0.07, 0.031), Vector3(-0.47, 0.012, 0.925), iron)
	return box


func fabric(parent: Node3D, tint: String) -> Node3D:
	var cloth: Node3D = P.node(parent)
	var m := Kit.mat(tint, 0.96)
	for i in 5:
		Kit.slab(cloth, Vector3(0.31, 0.038, 0.20 - i * 0.013), 0.015,
			Vector3(0.013 * cos(i), i * 0.021, 0.015 * sin(i)), m, Vector3(0, 0.08 * sin(i), 0.08 * cos(i)))
	return cloth


func shed(root: Node3D) -> Dictionary:
	var concrete: StandardMaterial3D = C.tex(C.DM, "concrete_floor_worn_001", 0.47, Color("#92938b"))
	var metal: StandardMaterial3D = C.tex(C.BG, "corrugated_iron_02", 0.52, Color("#4b615e"))
	var glass := Kit.lit("#93a9a4", 0.75)
	var steel := Kit.mat("#5f716d", 0.45, 0.16)
	var frame := Kit.mat("#40504c", 0.53, 0.12)
	Kit.box(root, Vector3(12, 0.19, 14), Vector3(0, -0.095, -1.4), concrete)
	Kit.box(root, Vector3(12, 0.19, 14), Vector3(0, 4.2, -1.4), metal)
	for side in [-1, 1]:
		Kit.box(root, Vector3(0.13, 4.2, 13), Vector3(side * 4.9, 2.1, -1.3), metal)
		Kit.box(root, Vector3(3.96, 4.2, 0.17), Vector3(side * 3.66, 2.1, -5.10), metal)
		Kit.box(root, Vector3(0.09, 0.12, 7.62), Vector3(side * 0.43, 0.13, -3.05), steel)
	Kit.box(root, Vector3(11, 0.82, 0.21), Vector3(0, 3.80, -5.10), metal)
	Kit.box(root, Vector3(77, 9, 0.12), Vector3(0, 3.1, -38.0), glass)
	Kit.box(root, Vector3(70, 0.15, 42), Vector3(0, -0.10, -21.3), concrete)
	for i in 8:
		var z := 4.2 - i * 1.32
		Kit.box(root, Vector3(10.2, 0.14, 0.16), Vector3(0, 3.85, z), frame)
		for side in [-1, 1]:
			Kit.box(root, Vector3(0.13, 3.8, 0.17), Vector3(side * 4.6, 1.90, z), frame)
			Kit.rod(root, Vector3(side * 3.76, 3.82, z), Vector3(side * 4.55, 2.97, z), 0.055, steel)
	for x in [-2.62, 2.62]:
		Kit.box(root, Vector3(0.065, 0.009, 22), Vector3(x, 0.008, -4.3), Kit.mat("#b2a16c"))
	for i in 21:
		Kit.cyl(root, 0.036, 0.036, 0.86, Vector3(0, 0.15, 0.49 - i * 0.36), steel, 12, Vector3(0, 0, PI / 2))
	for x in [-2.8, 2.7]:
		var lamp := Vector3(x, 3.30, -1.71)
		Kit.cyl(root, 0.13, 0.30, 0.19, lamp, frame, 24)
		Kit.cyl(root, 0.265, 0.265, 0.016, lamp + Vector3.DOWN * 0.10, Kit.lit("#ffdeab", 2.8))
		Kit.spot(root, lamp, Vector3(x * 0.26, 0.3, 0.15), "#ffdeab", 5.1, 9, 38, true, 1.1)
	for at: Vector3 in [Vector3(2.05, 0, -2.58), Vector3(-2.15, 0, -3.06), Vector3(-2.60, 0, -4.35)]:
		var load_crate := DB.static_node("quaternius_fantasy_props/Crate_Wooden", 0.85)
		if load_crate != null:
			root.add_child(load_crate)
			load_crate.position = at
	var craft: Dictionary = C.cargo_plane(root, {"skin": "#9faeae", "stripe": "#456b67"})
	craft["root"].position = Vector3(-0.8, 0, -22.0)
	craft["root"].scale = Vector3.ONE * 0.95
	craft["root"].rotation.y = -0.69
	Kit.spot(root, Vector3(0.74, 4.25, -6.5), Vector3(-1, 1.83, -16.0), "#c2d5ce", 21, 27, 43, false)
	Kit.spot(root, Vector3(-1.85, 2.7, 2.7), Vector3(0.11, 0.84, -0.12), "#ffdeb8", 4.55, 8, 40, true)
	Kit.spot(root, Vector3(0.90, 3.66, -4.8), Vector3(0.1, 0.12, 1.04), "#d4e2d2", 7.5, 13.0, 24, false, 1.75)
	return craft


func trolley(parent: Node3D) -> Dictionary:
	var base: Node3D = P.node(parent)
	var steel := Kit.mat("#596d68", 0.68, 0.24)
	var rubber := Kit.mat("#292b27", 0.94)
	var wheels: Array[Node3D] = []
	Kit.slab(base, Vector3(1.69, 0.11, 1.07), 0.031, Vector3(0, 0.23, 0), steel)
	for x in [-0.66, 0.66]:
		Kit.rod(base, Vector3(x, 0.26, -0.50), Vector3(x * 0.72, 0.86, -0.71), 0.029, steel)
		for z in [-0.37, 0.38]:
			var wheel: Node3D = P.node(base, Vector3(x, 0.113, z))
			Kit.cyl(wheel, 0.112, 0.112, 0.100, Vector3.ZERO, rubber, 18, Vector3(0, 0, PI / 2))
			Kit.cyl(wheel, 0.054, 0.054, 0.112, Vector3.ZERO, steel, 12, Vector3(0, 0, PI / 2))
			Kit.box(wheel, Vector3(0.119, 0.023, 0.069), Vector3.ZERO, steel)
			wheels.append(wheel)
	Kit.rod(base, Vector3(-0.48, 0.86, -0.71), Vector3(0.48, 0.86, -0.71), 0.032, rubber)
	return {"base": base, "wheels": wheels}


func apron(root: Node3D) -> Dictionary:
	var concrete: StandardMaterial3D = C.tex(C.DM, "concrete_floor_worn_001", 0.18, Color("#c9c3a4"))
	var plaster: StandardMaterial3D = C.tex(C.BG, "plastered_wall_04", 0.38, Color("#e1d9ac"))
	var trim := Kit.mat("#9e6949", 0.73)
	var pane := Kit.mat("#4d6867", 0.42)
	Kit.box(root, Vector3(160, 0.17, 130), Vector3(0, -0.085, -34), concrete)
	Kit.box(root, Vector3(41, 6.7, 9.8), Vector3(6, 3.35, -35.6), plaster)
	Kit.box(root, Vector3(43, 0.41, 11), Vector3(6, 6.88, -35.6), trim)
	Kit.text(root, "BOMBAY AIRPORT", 0.71, "#ece2bf", Vector3(5, 5.48, -30.66))
	for i in 10:
		var x := -13.0 + i * 4.1
		Kit.box(root, Vector3(2.68, 2.74, 0.08), Vector3(x, 2.75, -30.66), pane)
		C.palm(root, Vector3(-31.2 + i * 7.37, 0, -28.5), 7.2 + float(C.h(i, 11)) * 2.5, i + 21)
	Kit.cyl(root, 1.10, 1.71, 12.4, Vector3(-17.9, 6.2, -31), plaster, 18)
	Kit.cyl(root, 2.35, 2.03, 1.9, Vector3(-17.9, 13.28, -31), pane, 16)
	Kit.cyl(root, 2.49, 2.49, 0.21, Vector3(-17.9, 14.24, -31), trim, 16)
	var plane: Dictionary = C.cargo_plane(root, {"skin": "#d4d6c6", "stripe": "#aa4e3b"})
	plane["root"].position = Vector3(-7.3, 0, -19.4)
	plane["root"].rotation.y = 0.76
	plane["root"].scale = Vector3.ONE * 0.75
	for x in [-6.4, 6.4]:
		Kit.box(root, Vector3(0.14, 0.009, 27), Vector3(x, 0.004, -12), Kit.mat("#ba8544"))
	return plane


func inside(root: Node3D, at: Vector3 = Vector3.ZERO) -> Dictionary:
	var room: Node3D = P.node(root, at)
	var wood: StandardMaterial3D = P.wood("#8d6043")
	var glow := Kit.lit("#ffe3a9", 2.5)
	Kit.box(room, Vector3(1.97, 0.048, 2.06), Vector3(0, 0.02, -0.13), wood)
	Kit.box(room, Vector3(1.97, 0.048, 2.06), Vector3(0, 1.38, -0.13), wood)
	for i in 6:
		var y := 0.10 + i * 0.225
		Kit.box(room, Vector3(1.96, 0.188, 0.043), Vector3(0, y, -0.99), wood)
		if i < 5:
			Kit.box(room, Vector3(1.91, 0.026, 0.010), Vector3(0, y + 0.111, -1.036), glow)
		for side in [-1, 1]:
			Kit.box(room, Vector3(0.048, 0.188, 1.92), Vector3(side * 0.97, y, -0.11), wood)
	var sun := Kit.spot(room, Vector3(-0.75, 1.03, 0.72), Vector3(0, 0.70, 0.07), "#ffc57c", 1.8, 3.6, 36, false)
	Kit.omni(room, Vector3(0.68, 0.76, -0.55), "#ff843d", 0.77, 2.6, false)
	return {"room": room, "glow": glow, "sun": sun}


func door(root: Node3D, at: Vector3, width: float, timber: bool) -> Node3D:
	var leaf: Node3D = P.node(root, at)
	var h := 2.13 if timber else 3.58
	var frame := Kit.mat("#695848", 0.80)
	var skin: Material = P.wood("#a38059") if timber else C.tex(C.BG, "corrugated_iron_02", 0.49, Color("#6c795f"))
	Kit.box(leaf, Vector3(width, h, 0.056), Vector3(width / 2, h / 2, 0), skin)
	for y in [0.24, h - 0.23]:
		Kit.box(leaf, Vector3(width - 0.11, 0.095, 0.025), Vector3(width / 2, y, 0.035), frame)
	Kit.ball(leaf, 0.043, Vector3(width - 0.13, 0.96, 0.056), Kit.mat("#a69162", 0.41, 0.23), 16)
	return leaf
