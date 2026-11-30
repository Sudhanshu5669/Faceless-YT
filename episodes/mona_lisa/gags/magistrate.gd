## Dramatized examining magistrate's office at the Palais de Justice, September 1911.
## `question` and `recognition` are scene times for the dossier and Picasso's raised eyeline.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const ASSETS := "incoming/polyhaven_monalisa/"
const SEAT_Y := 0.445
const PICASSO := Vector3(0.10, SEAT_Y, 0.95)
const JUDGE := Vector3(-0.23, SEAT_Y, -1.00)
const DESK_Y := 0.708

var _folder: Node3D


func validate(g: Dictionary) -> Array:
	var params: Dictionary = g.get("params", {})
	var fields := ["question", "recognition"]
	var errors := []
	for key in params:
		if key not in fields:
			errors.append("magistrate: unknown param '%s'" % key)
	for key in fields:
		if not params.has(key):
			errors.append("magistrate: missing time '%s'" % key)
	return errors


func _surface(name: String, scale: float, tint: String) -> StandardMaterial3D:
	var prefix := ASSETS + "textures/" + name
	return Kit.textured(prefix + "_diff_2k.jpg", prefix + "_nor_gl_2k.jpg", prefix + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func _furniture(root: Node3D, name: String, at: Vector3, size: Vector3, yaw: float = 0.0) -> Node3D:
	var model := Kit.model(ASSETS + "models/" + name + "/" + name + "_2k.gltf")
	root.add_child(model)
	model.position = at
	model.scale = size
	model.rotation.y = yaw
	return model


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var plaster := _surface("painted_plaster_wall", 0.54, "#e2d4bc")
	var parquet := _surface("herringbone_parquet", 0.53, "#d4b799")
	var walnut := _surface("old_wood_floor", 0.72, "#6d5543")
	var velvet := Kit.mat("#7b3537", 0.88)
	Kit.box(root, Vector3(8.5, 0.22, 10.4), Vector3(0, -0.11, 0), parquet)
	Kit.box(root, Vector3(8.5, 5.3, 0.24), Vector3(0, 2.65, -4.65), plaster)
	Kit.box(root, Vector3(0.24, 5.3, 9.8), Vector3(-4.18, 2.65, 0.20), plaster)
	Kit.box(root, Vector3(0.24, 5.3, 9.8), Vector3(4.18, 2.65, 0.20), plaster)
	Kit.box(root, Vector3(8.5, 5.3, 0.24), Vector3(0, 2.65, 4.93), plaster)
	Kit.box(root, Vector3(8.5, 0.20, 9.8), Vector3(0, 5.25, 0.20), plaster)
	Kit.box(root, Vector3(8.23, 0.13, 0.18), Vector3(0, 5.05, 4.73), walnut)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.14, 1.22, 9.6), Vector3(side * 4.02, 0.61, 0.20), walnut)
		Kit.box(root, Vector3(0.19, 0.11, 9.6), Vector3(side * 3.98, 1.22, 0.20), walnut)
	Kit.box(root, Vector3(8.23, 1.20, 0.10), Vector3(0, 0.60, 4.74), walnut)
	_window(root, Vector3(0.35, 2.68, 4.69), walnut, velvet)
	_window(root, Vector3(2.73, 2.68, 4.69), walnut, velvet)
	_furniture(root, "vintage_cabinet_01", Vector3(-2.45, 0, 4.46), Vector3.ONE, PI)
	_furniture(root, "vintage_cabinet_01", Vector3(-3.82, 0, 1.36), Vector3(0.72, 1, 1), PI / 2.0)
	var table := _furniture(root, "dining_table", Vector3.ZERO, Vector3(1.03, 0.9, 0.80))
	var tablecloth := table.find_child("*cloth*", true, false) as Node3D
	if tablecloth != null:
		tablecloth.hide()
	_furniture(root, "WoodenChair_01", Vector3(PICASSO.x, 0, PICASSO.z), Vector3(0.87, 0.46, 0.91), PI)
	_furniture(root, "WoodenChair_01", Vector3(JUDGE.x, 0, JUDGE.z), Vector3(0.87, 0.46, 0.91))
	_furniture(root, "vintage_oil_lamp", Vector3(0.80, DESK_Y, -0.04), Vector3.ONE * 0.66)
	Kit.box(root, Vector3(0.85, 0.014, 0.47), Vector3(-0.32, DESK_Y + 0.008, 0), Kit.mat("#4c5b48", 0.83))
	var paper := Kit.mat("#d5bf99", 0.9)
	var leather := Kit.mat("#423029", 0.59)
	for i in 4:
		var x := -0.88 + 0.014 * i
		Kit.box(root, Vector3(0.24, 0.022, 0.32), Vector3(x, DESK_Y + 0.012 + 0.022 * i, 0.17), leather)
		Kit.box(root, Vector3(0.224, 0.014, 0.308), Vector3(x, DESK_Y + 0.013 + 0.022 * i, 0.17), paper)
	_folder = Node3D.new()
	root.add_child(_folder)
	Kit.slab(_folder, Vector3(0.36, 0.042, 0.26), 0.012, Vector3.ZERO, Kit.mat("#785342", 0.81))
	Kit.box(_folder, Vector3(0.34, 0.029, 0.243), Vector3(0.003, 0.001, 0.005), paper)
	Kit.box(_folder, Vector3(0.36, 0.009, 0.26), Vector3(0, 0.020, 0), Kit.mat("#936e50", 0.86))
	Kit.spot(root, Vector3(0.65, 4.11, 4.28), Vector3(0.15, 1.0, 0.93), "#ffe1ae", 6.4, 9.2, 32, true, 1.00)
	Kit.spot(root, Vector3(2.75, 3.30, 0.78), Vector3(0.05, 1.02, 0.92), "#fff0d8", 3.15, 6.9, 38, false, 0.23)
	Kit.omni(root, Vector3(-2.03, 1.87, -0.74), "#c1d1ed", 1.29, 5.8, false, 0.11)
	return root


func _window(root: Node3D, center: Vector3, trim: Material, drape: Material) -> void:
	Kit.box(root, Vector3(1.56, 2.80, 0.12), center, Kit.lit("#fff1d4", 1.35))
	for x in [-0.79, 0.0, 0.79]:
		Kit.box(root, Vector3(0.08, 2.90, 0.20), center + Vector3(x, 0, -0.107), trim)
	for y in [-1.42, -0.35, 0.48, 1.42]:
		Kit.box(root, Vector3(1.68, 0.08, 0.20), center + Vector3(0, y, -0.107), trim)
	for side in [-1.0, 1.0]:
		for i in 5:
			var x: float = side * (0.64 + float(i) * 0.076)
			Kit.cyl(root, 0.061, 0.063, 3.0, center + Vector3(x, 0.025, -0.265 - 0.034 * cos(i * 1.5)), drape, 9)


func _seat(actor, root: Node3D, seat: Vector3, forward: float, lean: float) -> void:
	actor.perch(root.to_global(seat), lean)
	actor.place_hips(root.to_global(seat + Vector3(0, 0.075, forward * 0.08)), 0.16)
	actor.aim_foot("l", root.to_global(seat + Vector3(forward * 0.12, -0.34, forward * 0.32)), Vector3(0, 0.7, forward))
	actor.aim_foot("r", root.to_global(seat + Vector3(-forward * 0.12, -0.34, forward * 0.35)), Vector3(0, 0.7, forward))


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var question := float(g["params"]["question"])
	var recognition := float(g["params"]["recognition"])
	var slide := Motion.in_out(Motion.seg(t, question - 0.24, question + 0.22))
	_folder.position = Vector3(0.04, DESK_Y + 0.034, lerpf(-0.19, 0.21, slide))
	_folder.rotation.y = lerpf(-0.12, 0.14, slide)
	var judge = ctx["actor"].call("drioux")
	if judge != null:
		_seat(judge, node, JUDGE, 1.0, 0.13)
		var release := Motion.in_out(Motion.seg(t, question + 0.11, question + 0.34))
		judge.aim_hand("l", _folder.to_global(Vector3(-0.14, 0.03, -0.10)), 1.0 - release)
		judge.tilt_head(0.21 - 0.33 * slide, -0.14)
	var painter = ctx["actor"].call("picasso")
	if painter != null:
		var glance := Motion.in_out(Motion.seg(t, recognition - 0.31, recognition + 0.01))
		_seat(painter, node, PICASSO, -1.0, lerpf(0.06, -0.04, glance))
		painter.aim_hand("l", node.to_global(Vector3(-0.16, DESK_Y + 0.044, 0.40)), 0.95)
		painter.tilt_head(lerpf(0.31, -0.14, glance), lerpf(0.16, -0.11, glance))
	return {"dossier": _folder.global_position}
