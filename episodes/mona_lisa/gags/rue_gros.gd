## Dramatized Auteuil apartment entrance, 37 rue Gros, on the evening of 7 September 1911.
## See Criminocorpus, "Le poète incarcéré : reconstruction", for the address and the concierge.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const TEX := "incoming/polyhaven_monalisa/textures/"
const LANTERN := "incoming/polyhaven_monalisa/models/Lantern_01/Lantern_01_2k.gltf"


func _surface(name: String, scale: float, tint: String) -> StandardMaterial3D:
	return Kit.textured(TEX + name + "_diff_2k.jpg", TEX + name + "_nor_gl_2k.jpg",
		TEX + name + "_rough_2k.jpg", Vector3.ONE * scale, Color(tint), true)


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var stone := Kit.textured(TEX + "painted_plaster_wall_diff_2k.jpg", TEX + "large_sandstone_blocks_nor_gl_2k.jpg",
		TEX + "painted_plaster_wall_rough_2k.jpg", Vector3.ONE * 0.39, Color("#e3cdac"), true)
	var plaster := _surface("painted_plaster_wall", 0.50, "#dfc094")
	var paving := _surface("granite_tile", 0.44, "#c8beae")
	var oak := _surface("old_wood_floor", 0.65, "#46615a")
	var iron := Kit.mat("#283e39", 0.43, 0.55)
	var glass := Kit.mat(Color(0.74, 0.81, 0.74, 0.25), 0.35)
	Kit.box(root, Vector3(27, 0.20, 10), Vector3(0, -0.25, 6), _surface("cobblestone_floor_08", 0.33, "#a7a3a1"))
	Kit.box(root, Vector3(27, 0.17, 4.9), Vector3(0, -0.085, 0.1), paving)
	Kit.box(root, Vector3(27, 0.24, 0.25), Vector3(0, -0.10, 2.52), stone)
	# The porte cochère opens on a deep passage. Stone returns and the warm lodge make the doorway readable.
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(11.6, 8.8, 1.44), Vector3(side * 7.19, 4.4, -0.72), stone)
		Kit.box(root, Vector3(0.20, 3.85, 1.70), Vector3(side * 1.29, 1.92, -0.78), plaster)
		Kit.box(root, Vector3(0.20, 3.62, 4.6), Vector3(side * 1.37, 1.81, -3.7), plaster)
		Kit.box(root, Vector3(0.18, 3.22, 1.22), Vector3(side * 1.23, 1.63, -1.33), oak)
		for y in [0.44, 0.83, 1.47, 2.21, 2.94]:
			Kit.box(root, Vector3(0.04, 0.05, 1.09), Vector3(side * 1.12, y, -1.33), iron)
		for x in [3.06, 6.35, 9.55]:
			_window(root, side * x, 1.88, oak, iron, glass)
			_window(root, side * x, 5.11, oak, iron, glass)
	Kit.box(root, Vector3(2.78, 5.00, 1.62), Vector3(0, 6.31, -0.73), stone)
	Kit.box(root, Vector3(2.95, 0.24, 0.59), Vector3(0, 3.85, 0.03), plaster)
	Kit.box(root, Vector3(2.48, 0.67, 0.12), Vector3(0, 3.43, -0.33), glass)
	for x in [-0.99, -0.66, -0.33, 0.0, 0.33, 0.66, 0.99]:
		Kit.rod(root, Vector3(x, 3.10, -0.25), Vector3(x, 3.75, -0.25), 0.013, iron, 8)
	Kit.box(root, Vector3(2.70, 0.19, 5.5), Vector3(0, 3.72, -3.91), plaster)
	Kit.box(root, Vector3(2.70, 0.19, 4.2), Vector3(0, -0.095, -4.1), paving)
	Kit.box(root, Vector3(2.78, 3.72, 0.20), Vector3(0, 1.86, -6.35), oak)
	Kit.slab(root, Vector3(0.35, 0.24, 0.031), 0.012, Vector3(0, 3.83, 0.35), Kit.mat("#203e62", 0.36))
	Kit.text(root, "37", 0.16, "#f5ead4", Vector3(0, 3.83, 0.374))
	var lantern := Kit.model(LANTERN)
	lantern.position = Vector3(-0.93, 2.58, -0.53)
	root.add_child(lantern)
	Kit.spot(root, Vector3(-0.81, 2.72, -1.38), Vector3(0.10, 0.80, 1.32), "#ffce90", 4.4, 7.4, 49, false, 0.75)
	Kit.omni(root, Vector3(0.56, 2.22, -3.20), "#ffc28b", 1.75, 5.8, false, 0.35)
	Kit.spot(root, Vector3(-1.64, 3.07, 3.85), Vector3(0, 1.62, 0), "#ecf1ff", 2.64, 7.6, 43, false, 0.22)
	return root


func _window(root: Node3D, x: float, y: float, oak: Material, iron: Material, glass: Material) -> void:
	Kit.slab(root, Vector3(1.54, 2.45, 0.17), 0.035, Vector3(x, y, 0.11), oak)
	Kit.box(root, Vector3(1.33, 2.21, 0.04), Vector3(x, y, 0.21), glass)
	for dx in [-0.56, 0.0, 0.56]:
		Kit.box(root, Vector3(0.065, 2.2, 0.08), Vector3(x + dx, y, 0.24), oak)
	Kit.box(root, Vector3(1.42, 0.07, 0.08), Vector3(x, y + 0.42, 0.24), oak)
	for i in 9:
		Kit.rod(root, Vector3(x - 0.69 + i * 0.17, y - 1.05, 0.37),
			Vector3(x - 0.69 + i * 0.17, y - 0.43, 0.37), 0.011, iron, 8)
	Kit.rod(root, Vector3(x - 0.76, y - 0.43, 0.37), Vector3(x + 0.76, y - 0.43, 0.37), 0.023, iron, 8)


func pose(_node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var beat := float(g["params"]["poet"])
	var glance := Motion.in_out(Motion.seg(t, beat - 0.21, beat + 0.12))
	var poet = ctx["actor"].call("apollinaire")
	if poet != null:
		poet.tilt_head(0.14 * glance, -0.58 * glance)
	return {}
