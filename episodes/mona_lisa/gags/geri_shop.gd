## Alfredo Geri's shop at 12 Borgo Ognissanti. The account slip is a dramatized shop prop.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const ASSETS := "incoming/polyhaven_monalisa/"
const NOTE_START := Vector3(0.17, 0.789, -0.31)
const NOTE_END := Vector3(-0.10, 0.789, 0.13)
var _slip: Node3D


func validate(g: Dictionary) -> Array:
	if g.get("params", {}).keys() != ["price"]:
		return ["geri_shop: expected the 'price' time"]
	return []


func _surface(name: String, tint: String, scale: float) -> StandardMaterial3D:
	var path := ASSETS + "textures/" + name
	return Kit.textured(path + "_diff_2k.jpg", path + "_nor_gl_2k.jpg", path + "_rough_2k.jpg",
		Vector3.ONE * scale, Color(tint), true)


func _prop(root: Node3D, name: String, at: Vector3, size: Vector3 = Vector3.ONE, rotation: Vector3 = Vector3.ZERO) -> Node3D:
	var prop := Kit.model(ASSETS + "models/" + name + "/" + name + "_2k.gltf")
	root.add_child(prop)
	prop.position = at
	prop.scale = size
	prop.rotation = rotation
	return prop


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var wall := _surface("painted_plaster_wall", "#bba68e", 0.51)
	var walnut := _surface("old_wood_floor", "#76523e", 0.58)
	var green := Kit.mat("#526357", 0.76)
	Kit.box(root, Vector3(7.1, 0.19, 8.6), Vector3(0, -0.095, 0), _surface("herringbone_parquet", "#d1b69a", 0.62))
	Kit.box(root, Vector3(7.1, 0.19, 8.6), Vector3(0, 4.63, 0), wall)
	Kit.box(root, Vector3(7.1, 4.56, 0.20), Vector3(0, 2.28, -4.22), wall)
	Kit.box(root, Vector3(7.1, 4.56, 0.20), Vector3(0, 2.28, 4.22), wall)
	for side in [-1.0, 1.0]:
		var x: float = side * 3.46
		Kit.box(root, Vector3(0.19, 4.56, 8.6), Vector3(x, 2.28, 0), wall)
		Kit.box(root, Vector3(0.09, 1.1, 8.4), Vector3(x - side * 0.12, 0.55, 0), green)
		Kit.box(root, Vector3(0.16, 0.10, 8.4), Vector3(x - side * 0.12, 1.1, 0), walnut)
	Kit.box(root, Vector3(6.9, 1.11, 0.11), Vector3(0, 0.54, -4.07), green)
	Kit.box(root, Vector3(7.0, 0.13, 0.14), Vector3(0, 4.39, -4.05), walnut)
	_display(root, walnut, green)
	_counter(root, walnut)
	Kit.spot(root, Vector3(-2.48, 3.28, 3.15), Vector3(0.11, 0.92, -0.42),
		"#ffe4b4", 7.4, 9.2, 38.0, true, 1.65)
	Kit.spot(root, Vector3(2.77, 3.08, -1.30), Vector3(0.26, 0.99, -0.33),
		"#fff0d1", 3.0, 7.0, 41.0, false, 0.28)
	Kit.spot(root, Vector3(-1.22, 3.42, -2.80), Vector3(-0.74, 1.52, -4.04),
		"#d3dad0", 3.1, 5.1, 41.0, false, 0.40)
	return root


func _display(root: Node3D, walnut: Material, green: Material) -> void:
	# Tall shopfront glazing behind the camera supplies the warm afternoon key.
	for x in [-2.29, -0.63]:
		Kit.box(root, Vector3(1.38, 2.71, 0.026), Vector3(x, 2.42, 4.098), Kit.lit("#ffecc8", 1.6))
		for zbar in [-0.69, 0.0, 0.69]:
			Kit.box(root, Vector3(0.062, 2.75, 0.12), Vector3(x + zbar, 2.42, 4.04), walnut)
		for y in [1.07, 2.02, 3.73]:
			Kit.box(root, Vector3(1.46, 0.072, 0.12), Vector3(x, y, 4.04), walnut)
	_prop(root, "GothicCabinet_01", Vector3(-2.61, 0, -3.73), Vector3.ONE * 1.08)
	_prop(root, "painted_wooden_cabinet", Vector3(2.39, 0, -3.78), Vector3.ONE * 1.13)
	_prop(root, "vintage_cabinet_01", Vector3(-3.03, 0, 0.87), Vector3(0.91, 1.02, 0.90),
		Vector3(0, PI / 2.0, 0))
	_prop(root, "painted_wooden_bench", Vector3(2.61, 0, 1.91), Vector3.ONE * 0.76,
		Vector3(0, -PI / 2.0, 0))
	_prop(root, "ornate_mirror_01", Vector3(2.36, 2.47, -4.07), Vector3.ONE * 0.96)
	for x in [-1.30, -0.24, 0.98]:
		var at := Vector3(x, 1.35 + 0.15 * cos(x * 4.0), -3.93)
		_prop(root, "fancy_picture_frame_01", at, Vector3.ONE * 1.08, Vector3(-0.11, 0.04, 0.06 * x))
	for x in [-2.37, 0.81]:
		Kit.slab(root, Vector3(0.57, 0.86, 0.54), 0.035, Vector3(x, 0.43, -1.86), green)
	_prop(root, "marble_bust_01", Vector3(-2.37, 0.86, -1.86), Vector3.ONE * 1.14)
	_prop(root, "antique_ceramic_vase_01", Vector3(0.81, 0.86, -1.86), Vector3.ONE)
	_prop(root, "marble_bust_01", Vector3(2.28, 0.62, 2.39), Vector3.ONE * 0.90, Vector3(0, -0.44, 0))


func _counter(root: Node3D, walnut: Material) -> void:
	_prop(root, "WoodenTable_01", Vector3.ZERO, Vector3(1.15, 1.42, 1.25))
	_prop(root, "wooden_stool_01", Vector3(0.23, 0, -0.68))
	_prop(root, "vintage_oil_lamp", Vector3(-0.78, 0.782, -0.17), Vector3.ONE * 0.66)
	Kit.slab(root, Vector3(0.47, 0.059, 0.36), 0.012, Vector3(-0.71, 0.808, 0.13), walnut, Vector3(0, -0.12, 0))
	Kit.slab(root, Vector3(0.45, 0.035, 0.34), 0.007, Vector3(-0.71, 0.808, 0.13), Kit.mat("#ddd0ac"),
		Vector3(0, -0.12, 0))
	Kit.slab(root, Vector3(0.31, 0.012, 0.19), 0.004, Vector3(0.68, 0.788, -0.04), Kit.mat("#b1a189"),
		Vector3(0, 0.23, 0))
	_slip = Node3D.new()
	root.add_child(_slip)
	Kit.slab(_slip, Vector3(0.51, 0.014, 0.254), 0.005, Vector3.ZERO, Kit.mat("#eee0bd", 0.80))
	var ink := Kit.text(_slip, "L. 500.000", 0.085, "#403229", Vector3(0.0, 0.014, 0.013),
		Vector3(-PI / 2.0, 0, 0), true)
	ink.shaded = false
	var rule := Kit.mat("#b6a384", 0.96)
	for z in [-0.073, 0.068]:
		Kit.box(_slip, Vector3(0.44, 0.004, 0.0015), Vector3(0, 0.006, z), rule)


func pose(_node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var price := float(g["params"]["price"])
	var slide := Motion.out_cubic(Motion.seg(t, price - 0.34, price + 0.06))
	_slip.position = NOTE_START.lerp(NOTE_END, slide)
	_slip.rotation.y = lerpf(-0.33, -0.04, slide)
	var dealer = ctx["actor"].call("geri_counter")
	if dealer != null:
		var contact := Motion.in_out(Motion.seg(t, price - 0.56, price - 0.32))
		contact *= 1.0 - Motion.in_out(Motion.seg(t, price + 0.01, price + 0.30))
		dealer.aim_hand("r", _slip.to_global(Vector3(0.02, 0.034, -0.103)), contact, 0.08)
		dealer.tilt_head(0.23 * (1.0 - slide), -0.11)
	return {"price": _slip.global_position}
