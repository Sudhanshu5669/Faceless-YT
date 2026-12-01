## Period courtroom and a separate prison cell. Layout and courtroom gestures are dramatized.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const ASSETS := "incoming/polyhaven_monalisa/"


func validate(g: Dictionary) -> Array:
	var p: Dictionary = g.get("params", {})
	if p.get("mode") == "cell" and p.size() == 1:
		return []
	if p.get("mode") == "court" and p.has("defence") and p.size() == 2:
		return []
	return ["florence_trial: expected mode 'cell' or mode 'court' with a defence time"]


func _surface(name: String, tint: String, scale: float) -> StandardMaterial3D:
	var path := ASSETS + "textures/" + name
	return Kit.textured(path + "_diff_2k.jpg", path + "_nor_gl_2k.jpg", path + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var stone := _surface("plastered_stone_wall", "#ddd1b7", 0.63)
	var walnut := _surface("old_wood_floor", "#705241", 0.69)
	var plaster := _surface("painted_plaster_wall", "#dbc6a6", 0.64)
	if g["params"]["mode"] == "cell":
		_cell(root, stone, walnut)
	else:
		_court(root, stone, walnut, plaster)
	return root


func _court(root: Node3D, stone: Material, walnut: Material, plaster: Material) -> void:
	var wall := _surface("quatrefoil_jacquard_fabric", "#7f5950", 1.15)
	var bench_top := Kit.mat("#6a3e37", 0.87)
	Kit.box(root, Vector3(12.7, 0.20, 13.1), Vector3(0, -0.10, 0), _surface("herringbone_parquet", "#b89c83", 0.55))
	Kit.box(root, Vector3(12.7, 0.21, 13.1), Vector3(0, 6.20, 0), plaster)
	Kit.box(root, Vector3(12.7, 6.10, 0.22), Vector3(0, 3.05, -6.43), wall)
	Kit.box(root, Vector3(12.7, 6.10, 0.22), Vector3(0, 3.05, 6.43), plaster)
	Kit.box(root, Vector3(12.6, 0.31, 0.33), Vector3(0, 5.51, -6.26), walnut)
	for x in [-5.26, -2.76, 2.76, 5.26]:
		Kit.box(root, Vector3(0.26, 4.63, 0.24), Vector3(x, 3.15, -6.25), stone)
		Kit.slab(root, Vector3(0.46, 0.21, 0.30), 0.022, Vector3(x, 5.37, -6.16), stone)
	for side in [-1.0, 1.0]:
		var x: float = side * 6.26
		Kit.box(root, Vector3(0.18, 6.10, 13.02), Vector3(x, 3.05, 0), plaster)
		Kit.box(root, Vector3(0.14, 1.04, 12.9), Vector3(x - side * 0.13, 0.52, 0), walnut)
		for z in [-4.43, -1.53, 1.48, 4.39]:
			Kit.box(root, Vector3(0.34, 5.46, 0.27), Vector3(x - side * 0.21, 2.73, z), stone)
			Kit.box(root, Vector3(0.49, 0.19, 0.44), Vector3(x - side * 0.23, 5.48, z), stone)
		Kit.box(root, Vector3(0.41, 0.29, 12.8), Vector3(x - side * 0.21, 5.72, 0), walnut)
	for i in 3:
		var height := 0.18 * (i + 1)
		Kit.box(root, Vector3(7.7, height, 2.55 - i * 0.31), Vector3(0, height * 0.5, -4.87 - i * 0.15), stone)
	Kit.slab(root, Vector3(6.45, 0.91, 0.86), 0.043, Vector3(0, 0.99, -4.72), walnut)
	Kit.slab(root, Vector3(6.69, 0.14, 1.01), 0.035, Vector3(0, 1.48, -4.72), walnut)
	for x in [-2.13, 0.0, 2.13]:
		Kit.slab(root, Vector3(1.68, 0.54, 0.043), 0.017, Vector3(x, 1.07, -4.266), bench_top)
		Kit.slab(root, Vector3(0.27, 0.067, 0.20), 0.010, Vector3(x + 0.35, 1.585, -4.59), Kit.mat("#bca37d"))
	for z in [-0.30, 1.11, 2.52, 3.93]:
		for side in [-1.0, 1.0]:
			var x: float = side * 3.76
			Kit.slab(root, Vector3(3.82, 0.094, 0.42), 0.022, Vector3(x, 0.40, z), walnut)
			Kit.box(root, Vector3(3.81, 0.47, 0.084), Vector3(x, 0.65, z + 0.22), bench_top)
			for offset in [-1.63, 1.63]:
				Kit.box(root, Vector3(0.088, 0.37, 0.33), Vector3(x + offset, 0.19, z), walnut)
	var rail := Kit.mat("#976640", 0.51)
	for x in [-0.94, -0.47, 0.0, 0.47, 0.94]:
		Kit.cyl(root, 0.026, 0.033, 0.87, Vector3(x, 0.435, 0.86), rail, 10)
	Kit.slab(root, Vector3(2.08, 0.10, 0.14), 0.027, Vector3(0, 0.92, 0.86), walnut)
	var light := Kit.lit("#fff1ce", 1.30)
	for z in [-2.95, 0.05, 3.10]:
		Kit.box(root, Vector3(0.04, 2.65, 1.32), Vector3(-6.14, 3.98, z), light)
		for dz in [-0.69, 0.0, 0.69]:
			Kit.box(root, Vector3(0.13, 2.77, 0.065), Vector3(-6.10, 3.98, z + dz), walnut)
		Kit.spot(root, Vector3(-5.94, 5.01, z), Vector3(0.20, 0.97, z - 0.65), "#ffe1a9", 6.9, 11.7, 31.0, true, 1.48)
	Kit.spot(root, Vector3(2.85, 4.26, 2.20), Vector3(0.06, 1.10, -0.12), "#e9e2d3", 3.3, 8.1, 39.0, false, 0.22)
	Kit.spot(root, Vector3(0.0, 5.50, -6.01), Vector3(0.0, 1.63, -4.18), "#f4c194", 3.3, 6.0, 38.0, false, 0.36)


func _cell(root: Node3D, stone: Material, walnut: Material) -> void:
	var iron := Kit.mat("#364347", 0.46, 0.22)
	Kit.box(root, Vector3(4.32, 0.19, 5.0), Vector3(0, -0.095, 0), stone)
	Kit.box(root, Vector3(4.32, 3.40, 0.19), Vector3(0, 1.70, -2.44), stone)
	Kit.box(root, Vector3(0.18, 3.40, 5.0), Vector3(2.10, 1.70, 0), stone)
	Kit.box(root, Vector3(0.18, 3.40, 5.0), Vector3(-2.10, 1.70, 0), stone)
	Kit.box(root, Vector3(4.32, 0.18, 5.0), Vector3(0, 3.43, 0), stone)
	var bed := Kit.model(ASSETS + "models/old_bed_frame/old_bed_frame_2k.gltf")
	root.add_child(bed)
	bed.position = Vector3(-1.12, 0, -0.88)
	bed.scale = Vector3(0.95, 0.73, 0.87)
	Kit.slab(root, Vector3(0.81, 0.14, 1.62), 0.044, Vector3(-1.12, 0.42, -0.88), Kit.mat("#9b9c7d"))
	Kit.box(root, Vector3(1.17, 0.90, 0.035), Vector3(-0.51, 2.37, -2.31), Kit.lit("#d5e5ea", 1.31))
	for x in [-1.05, -0.84, -0.62, -0.40, -0.18, 0.04]:
		Kit.rod(root, Vector3(x, 1.92, -2.25), Vector3(x, 2.82, -2.25), 0.028, iron, 10)
	Kit.box(root, Vector3(1.21, 0.09, 0.18), Vector3(-0.51, 1.91, -2.25), walnut)
	for x in [-1.89, -1.33, -0.76, -0.19, 0.38, 0.95, 1.52, 2.07]:
		Kit.rod(root, Vector3(x, 0, 1.66), Vector3(x, 3.38, 1.66), 0.026, iron, 10)
	Kit.spot(root, Vector3(-0.62, 2.69, -2.11), Vector3(-0.72, 0.84, 0.15), "#e0eded", 5.5, 6.0, 35.0, true, 1.36)
	Kit.spot(root, Vector3(1.36, 2.41, 1.48), Vector3(-0.50, 1.17, -0.62), "#ffe8be", 3.5, 6.0, 40.0, false, 0.21)


func pose(_node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	if g["params"]["mode"] == "court":
		var beat := float(g["params"]["defence"])
		var defendant = ctx["actor"].call("trial_peruggia")
		if defendant != null:
			var emphasis := Motion.in_out(Motion.seg(t, beat - 0.37, beat + 0.04))
			emphasis *= 1.0 - Motion.in_out(Motion.seg(t, beat + 0.12, beat + 0.55))
			var chest: Vector3 = defendant.bone_world("spine_03")
			defendant.aim_hand("r", chest + Vector3(0.10, 0.09, -0.09), emphasis, 0.043)
			defendant.tilt_head(-0.23 * emphasis, 0.14 * emphasis)
	return {}
