## Period reconstruction of the arched entrance to Albergo Tripoli-Italia at Via Panzani 2.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const ASSETS := "incoming/polyhaven_monalisa/"
const SPRING := 2.43
const RADIUS := 1.19


func validate(g: Dictionary) -> Array:
	if g.get("params", {}).keys() != ["director"]:
		return ["tripoli_hotel: expected the 'director' time"]
	return []


func _surface(name: String, scale: float, tint: String) -> StandardMaterial3D:
	var path := ASSETS + "textures/" + name
	return Kit.textured(path + "_diff_2k.jpg", path + "_nor_gl_2k.jpg", path + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var stone := _surface("large_sandstone_blocks", 0.64, "#d9bfa1")
	var stucco := _surface("painted_plaster_wall", 0.54, "#ddc099")
	var paving := _surface("granite_tile", 0.47, "#c8bfae")
	var oak := _surface("old_wood_floor", 0.57, "#715347")
	var metal := Kit.mat("#344640", 0.52, 0.34)
	Kit.box(root, Vector3(17.0, 0.17, 6.9), Vector3(0, -0.085, -0.95), paving)
	Kit.box(root, Vector3(17.0, 0.22, 6.8), Vector3(0, -0.25, 5.91),
		_surface("cobblestone_floor_08", 0.44, "#b4a192"))
	Kit.box(root, Vector3(17.0, 0.21, 0.19), Vector3(0, -0.069, 2.51), stone)
	for side in [-1.0, 1.0]:
		var x: float = side * 4.71
		Kit.box(root, Vector3(7.06, 8.45, 0.49), Vector3(x, 4.225, -0.21), stucco)
		Kit.box(root, Vector3(6.83, 3.78, 0.33), Vector3(side * 4.70, 1.89, 0.065), stone)
		Kit.box(root, Vector3(0.16, 3.49, 5.15), Vector3(side * 1.22, 1.745, -2.78), stucco)
		Kit.box(root, Vector3(0.14, 1.15, 5.15), Vector3(side * 1.16, 0.575, -2.78), oak)
		for y in [2.02, 5.19, 7.46]:
			for column in [2.81, 5.7]:
				_window(root, Vector3(side * column, y, 0.27), stone, oak, metal)
		Kit.box(root, Vector3(0.29, 2.51, 0.45), Vector3(side * 1.26, 1.255, 0.14), stone)
		Kit.box(root, Vector3(0.083, 2.31, 1.22), Vector3(side * 1.08, 1.155, -0.96), oak)
		for y in [0.60, 1.36, 2.26]:
			Kit.box(root, Vector3(0.10, 0.043, 1.23), Vector3(side * 1.04, y, -0.96), metal)
	_arch(root, stone, stucco)
	Kit.box(root, Vector3(16.6, 0.17, 0.45), Vector3(0, 4.08, 0.07), stone)
	Kit.box(root, Vector3(16.6, 0.15, 0.38), Vector3(0, 6.30, -0.01), stone)
	_window(root, Vector3(0, 5.28, 0.07), stone, oak, metal)
	Kit.slab(root, Vector3(2.76, 0.35, 0.062), 0.018, Vector3(0, 3.87, 0.35), Kit.mat("#44584a", 0.59))
	Kit.text(root, "ALBERGO TRIPOLI-ITALIA", 0.178, "#f1d9a5", Vector3(0, 3.875, 0.39), Vector3.ZERO, false)
	Kit.slab(root, Vector3(0.24, 0.20, 0.04), 0.009, Vector3(1.48, 2.56, 0.25), Kit.mat("#d4cba8", 0.72))
	Kit.text(root, "2", 0.122, "#3c4545", Vector3(1.48, 2.56, 0.281))
	_entrance(root, paving, oak, metal, stucco)
	Kit.spot(root, Vector3(-3.15, 4.32, 3.67), Vector3(0.12, 1.14, -0.16),
		"#ffe4bc", 6.6, 9.6, 45.0, true, 0.83)
	Kit.spot(root, Vector3(0.62, 2.74, -1.95), Vector3(-0.23, 0.66, 0.94),
		"#ffd3a3", 4.0, 6.35, 41.0, false, 1.0)
	return root


func _arch(root: Node3D, stone: Material, stucco: Material) -> void:
	var inner_top := SPRING + RADIUS
	var opening_width := 2.37
	var cell := opening_width / 22.0
	for i in 22:
		var x := -opening_width * 0.5 + (i + 0.5) * cell
		var bottom := SPRING + sqrt(maxf(0.0, RADIUS * RADIUS - x * x))
		var height := inner_top + 0.18 - bottom
		Kit.box(root, Vector3(cell + 0.005, height, 0.48), Vector3(x, bottom + height * 0.5, -0.21), stucco)
	for i in 17:
		var step := PI / 17.0
		var a := step * (float(i) + 0.5)
		var r := RADIUS + 0.095
		Kit.slab(root, Vector3(step * r * 1.02, 0.26, 0.35), 0.015,
			Vector3(r * cos(a), SPRING + r * sin(a), 0.16), stone, Vector3(0, 0, a - PI / 2.0))
	Kit.box(root, Vector3(2.38, 4.67, 0.49), Vector3(0, inner_top + 0.16 + 2.335, -0.21), stucco)


func _window(root: Node3D, at: Vector3, stone: Material, oak: Material, metal: Material) -> void:
	Kit.slab(root, Vector3(1.28, 1.58, 0.20), 0.04, at, oak)
	Kit.box(root, Vector3(0.893, 1.28, 0.06), at + Vector3(0, 0, 0.12), Kit.lit("#a59777", 0.16))
	for x in [-0.43, 0.0, 0.43]:
		Kit.box(root, Vector3(0.046, 1.34, 0.087), at + Vector3(x, 0, 0.163), metal)
	for y in [-0.61, 0.21, 0.60]:
		Kit.box(root, Vector3(0.92, 0.038, 0.085), at + Vector3(0, y, 0.166), metal)
	Kit.slab(root, Vector3(1.45, 0.13, 0.36), 0.023, at + Vector3(0, -0.79, 0.062), stone)


func _entrance(root: Node3D, paving: Material, oak: Material, metal: Material, stucco: Material) -> void:
	var carpet := Kit.mat("#6f3331", 0.93)
	Kit.box(root, Vector3(2.49, 0.15, 5.15), Vector3(0, 3.41, -2.82), stucco)
	Kit.box(root, Vector3(2.58, 0.49, 0.32), Vector3(0, 3.60, -0.45), stucco)
	Kit.box(root, Vector3(2.45, 4.01, 0.23), Vector3(0, 2.0, -5.30), stucco)
	for i in 8:
		var height := 0.16 * (float(i) + 1.0)
		var z := -2.08 - i * 0.35
		Kit.box(root, Vector3(2.37, height, 0.36), Vector3(0, height * 0.5, z), paving)
		Kit.box(root, Vector3(1.08, 0.009, 0.36), Vector3(0, height + 0.008, z), carpet)
		for side in [-1.0, 1.0]:
			Kit.rod(root, Vector3(side * 0.99, height, z), Vector3(side * 0.99, height + 0.89, z), 0.016, metal, 8)
	for side in [-1.0, 1.0]:
		Kit.rod(root, Vector3(side * 0.99, 1.05, -2.02), Vector3(side * 0.99, 2.17, -4.58), 0.036, oak, 10)
	var lan := Kit.model(ASSETS + "models/Lantern_01/Lantern_01_2k.gltf")
	root.add_child(lan)
	lan.position = Vector3(-0.91, 2.67, -1.05)
	Kit.omni(root, Vector3(-0.76, 2.46, -1.17), "#ffd094", 1.62, 5.7, false, 0.38)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var director := float(g["params"]["director"])
	var geri = ctx["actor"].call("arrival_geri")
	if geri != null:
		var glance := Motion.in_out(Motion.seg(t, director - 0.26, director + 0.04))
		glance *= 1.0 - Motion.in_out(Motion.seg(t, director + 0.14, director + 0.48))
		geri.tilt_head(0.08 * glance, -0.71 * glance)
	return {"entrance": node.to_global(Vector3(0, 1.45, 0.15)),
		"sign": node.to_global(Vector3(0, 3.875, 0.39))}
