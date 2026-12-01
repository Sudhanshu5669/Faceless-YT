## Props that need readable contact points in the Reg Spiers episode.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const DB = preload("res://scripts/world/kit_db.gd")
const Paths = preload("res://scripts/core/paths.gd")

var C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))


func node(parent: Node3D, at: Vector3 = Vector3.ZERO) -> Node3D:
	var object := Node3D.new()
	parent.add_child(object)
	object.position = at
	return object


func wood(tint: String = "#866448") -> StandardMaterial3D:
	return C.tex(C.BG, "weathered_brown_planks", 1.1, Color(tint))


func desk(root: Node3D) -> void:
	var oak := wood()
	Kit.slab(root, Vector3(1.70, 0.075, 0.67), 0.025, Vector3(0, 0.759, 0.36), oak)
	for x in [-0.72, 0.72]:
		for z in [0.11, 0.65]:
			Kit.box(root, Vector3(0.11, 0.72, 0.11), Vector3(x, 0.36, z), oak)
	Kit.box(root, Vector3(1.52, 0.13, 0.080), Vector3(0, 0.69, 0.65), oak)


func paper(parent: Node3D, at: Vector3, title: String = "") -> Node3D:
	var sheet := node(parent, at)
	var ink := Kit.mat("#625a42", 0.76)
	Kit.box(sheet, Vector3(0.38, 0.006, 0.28), Vector3.ZERO, Kit.mat("#f0ddae"))
	if not title.is_empty():
		Kit.text(sheet, title, 0.037, "#594433", Vector3(0, 0.007, -0.081), Vector3(-PI / 2, 0, 0))
	for i in 4:
		Kit.box(sheet, Vector3(0.25 - ((i % 3) * 0.036), 0.001, 0.003),
			Vector3(-0.025, 0.005, -0.026 + i * 0.035), ink)
	return sheet


func calendar(parent: Node3D, at: Vector3) -> Node3D:
	var page := node(parent, at)
	Kit.box(page, Vector3(0.32, 0.007, 0.36), Vector3.ZERO, Kit.mat("#eee0b9"))
	Kit.text(page, "OCTOBER", 0.041, "#914534", Vector3(0, 0.009, -0.126), Vector3(-PI / 2, 0, 0))
	for week in 5:
		for day in 7:
			var n := week * 7 + day - 2
			if n >= 1 and n <= 31:
				Kit.text(page, str(n), 0.022, "#46403b", Vector3(-0.127 + day * 0.042, 0.009, -0.079 + week * 0.050),
					Vector3(-PI / 2, 0, 0), false)
	return page


func portrait(parent: Node3D, at: Vector3) -> Node3D:
	var photo := node(parent, at)
	Kit.box(photo, Vector3(0.195, 0.010, 0.23), Vector3.ZERO, Kit.mat("#e8d7ba"))
	Kit.box(photo, Vector3(0.169, 0.006, 0.185), Vector3(0, 0.008, -0.008), Kit.mat("#8a8872"))
	Kit.ball(photo, 0.062, Vector3(0, 0.012, -0.028), Kit.mat("#604a31"), 16, Vector3(1.02, 0.10, 1.0))
	Kit.ball(photo, 0.043, Vector3(0, 0.020, -0.028), Kit.mat("#e7c9a1"), 16, Vector3(1, 0.08, 1.11))
	Kit.ball(photo, 0.067, Vector3(0, 0.015, 0.047), Kit.mat("#aa7737"), 16, Vector3(1, 0.06, 0.65))
	for x in [-0.016, 0.016]:
		Kit.ball(photo, 0.004, Vector3(x, 0.026, -0.033), Kit.mat("#664631"), 8)
	return photo


func can(parent: Node3D, at: Vector3, label: bool = true) -> Node3D:
	var tin := node(parent, at)
	var steel := Kit.mat("#a0a4a1", 0.36, 0.25)
	Kit.cyl(tin, 0.065, 0.065, 0.147, Vector3(0, 0.076, 0), steel)
	for i in 6:
		Kit.cyl(tin, 0.066, 0.066, 0.006, Vector3(0, 0.012 + i * 0.025, 0), steel)
	Kit.cyl(tin, 0.056, 0.056, 0.004, Vector3(0, 0.151, 0), Kit.mat("#4e4f4a", 0.52))
	if label:
		Kit.cyl(tin, 0.0665, 0.0665, 0.080, Vector3(0, 0.075, 0), Kit.mat("#b6633c"))
		Kit.text(tin, "BEANS", 0.025, "#f7dcaa", Vector3(0, 0.08, 0.068))
	return tin


func bottle(parent: Node3D, at: Vector3, water: bool) -> Node3D:
	var b := node(parent, at)
	var glass := Kit.mat("#8eaeaa" if water else "#354c33", 0.26, 0.10)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color.a = 0.58 if water else 0.83
	Kit.cyl(b, 0.063, 0.066, 0.19, Vector3(0, 0.099, 0), glass)
	Kit.cyl(b, 0.028, 0.063, 0.054, Vector3(0, 0.219, 0), glass)
	Kit.cyl(b, 0.027, 0.028, 0.049, Vector3(0, 0.268, 0), glass)
	Kit.cyl(b, 0.033, 0.032, 0.017, Vector3(0, 0.301, 0), Kit.mat("#ac875d" if water else "#55564c"))
	if water:
		Kit.cyl(b, 0.059, 0.061, 0.151, Vector3(0, 0.084, 0), Kit.mat("#648f9b", 0.16))
	return b


func torch(parent: Node3D, at: Vector3, on: bool = false) -> Node3D:
	var lamp := node(parent, at)
	var shell := Kit.mat("#3c584e", 0.42, 0.14)
	var horizontal := Vector3(PI / 2, 0, 0)
	Kit.cyl(lamp, 0.037, 0.037, 0.20, Vector3.ZERO, shell, 20, horizontal)
	Kit.cyl(lamp, 0.058, 0.042, 0.059, Vector3(0, 0, 0.117), shell, 20, horizontal)
	Kit.cyl(lamp, 0.046, 0.046, 0.007, Vector3(0, 0, 0.148),
		Kit.lit("#ffd595", 2.7) if on else Kit.mat("#bac7c5"), 20, horizontal)
	Kit.box(lamp, Vector3(0.024, 0.014, 0.034), Vector3(0, 0.040, 0.008), Kit.mat("#322e29"))
	return lamp


func hammer(parent: Node3D, at: Vector3) -> Node3D:
	var head := node(parent, at)
	Kit.rod(head, Vector3.ZERO, Vector3(0, 0.27, 0.018), 0.024, wood(), 12, 0.020)
	Kit.box(head, Vector3(0.172, 0.073, 0.071), Vector3(0.021, 0.249, 0.018), Kit.mat("#5b5c5e", 0.42, 0.34))
	Kit.cyl(head, 0.044, 0.035, 0.027, Vector3(-0.068, 0.249, 0.018), Kit.mat("#797e80", 0.34, 0.30),
		16, Vector3(0, 0, PI / 2))
	return head


func pencil(parent: Node3D, at: Vector3) -> Node3D:
	var pen := node(parent, at)
	Kit.cyl(pen, 0.011, 0.011, 0.15, Vector3(0, 0.077, 0), Kit.mat("#a9742e"), 6)
	Kit.cyl(pen, 0.011, 0.001, 0.028, Vector3(0, -0.013, 0), Kit.mat("#594834"), 6)
	return pen


func phone(parent: Node3D, at: Vector3) -> Dictionary:
	var phone_root := node(parent, at)
	var shell := Kit.mat("#211e1c", 0.30, 0.10)
	var rim := Kit.mat("#66625b", 0.40, 0.18)
	Kit.slab(phone_root, Vector3(0.34, 0.08, 0.29), 0.027, Vector3(0, 0.044, 0), shell)
	Kit.slab(phone_root, Vector3(0.30, 0.09, 0.24), 0.034, Vector3(0, 0.092, -0.023), shell, Vector3(-0.21, 0, 0))
	var dial := node(phone_root, Vector3(0, 0.141, 0.060))
	dial.rotation.x = 0.21
	Kit.cyl(dial, 0.089, 0.089, 0.012, Vector3.ZERO, rim, 32)
	Kit.cyl(dial, 0.042, 0.042, 0.014, Vector3(0, 0.003, 0), Kit.mat("#bfb493"), 24)
	for i in 10:
		var angle := i * TAU / 11.0
		Kit.cyl(dial, 0.012, 0.012, 0.012, Vector3(cos(angle) * 0.066, 0.008, sin(angle) * 0.066), shell, 14)
	for side in [-1, 1]:
		Kit.box(phone_root, Vector3(0.049, 0.052, 0.038), Vector3(side * 0.108, 0.153, -0.094), shell)
	var receiver := node(parent, at + Vector3(0, 0.19, -0.082))
	Kit.slab(receiver, Vector3(0.34, 0.045, 0.053), 0.021, Vector3.ZERO, shell)
	for side in [-1, 1]:
		Kit.cyl(receiver, 0.055, 0.061, 0.048, Vector3(side * 0.145, -0.007, 0), shell, 24)
	return {"root": phone_root, "receiver": receiver, "dial": dial}


func camera(parent: Node3D) -> Node3D:
	var body := node(parent)
	var leather := Kit.mat("#28292b", 0.74)
	var metal := Kit.mat("#706e69", 0.42, 0.25)
	Kit.slab(body, Vector3(0.24, 0.16, 0.094), 0.014, Vector3.ZERO, leather)
	Kit.cyl(body, 0.057, 0.057, 0.093, Vector3(0, -0.008, 0.081), metal, 24, Vector3(PI / 2, 0, 0))
	Kit.cyl(body, 0.042, 0.042, 0.009, Vector3(0, -0.008, 0.133), Kit.mat("#19354b", 0.17, 0.26), 22, Vector3(PI / 2, 0, 0))
	Kit.rod(body, Vector3(0.114, 0.053, 0), Vector3(0.14, 0.18, 0), 0.014, metal)
	Kit.cyl(body, 0.077, 0.059, 0.05, Vector3(0.14, 0.180, 0.036), metal, 21, Vector3(PI / 2, 0, 0))
	Kit.ball(body, 0.030, Vector3(0.14, 0.18, 0.068), Kit.lit("#ffdda0", 1.3), 12)
	return body


func from_catalog(id: String, parent: Node3D, scale: float) -> Node3D:
	var model := DB.static_node(id, scale)
	if model != null:
		parent.add_child(model)
	return model
