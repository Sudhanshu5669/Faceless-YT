## Peruggia's rented room and the adjoining wood cupboard at 5 rue de l'Hôpital-Saint-Louis.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const ASSETS := "incoming/polyhaven_monalisa/"
const PANEL := Vector3(-0.80, 1.15, -3.67)
const DESK := Vector3(0.54, 0.78, -0.10)
const CHEST := Vector3(-0.58, 0.0, 0.64)
const LETTER := Vector3(0.55, 0.789, -0.035)
const SIGNATURE := Vector3(-0.148, 0.009, 0.070)

var _notebook: Node3D
var _pencil: Node3D
var _hinge: Node3D
var _flame: MeshInstance3D
var _candlelight: OmniLight3D
var _letter: Node3D
var _pen: Node3D
var _signature: Label3D


func validate(g: Dictionary) -> Array:
	var params: Dictionary = g.get("params", {})
	var errors: Array = []
	var mode := String(params.get("mode", "day"))
	if mode not in ["day", "night"]:
		return ["room: mode must be day or night"]
	var times := ["question", "leave"] if mode == "day" else ["trunk", "letter", "signature"]
	for key in params:
		if key != "mode" and key not in times:
			errors.append("room: unknown param '%s'" % key)
	for key in times:
		if not params.has(key):
			errors.append("room: missing time '%s'" % key)
	return errors


func _surface(name: String, tint: String, scale: float) -> StandardMaterial3D:
	var prefix := ASSETS + "textures/" + name
	return Kit.textured(prefix + "_diff_2k.jpg", prefix + "_nor_gl_2k.jpg",
		prefix + "_rough_2k.jpg", Vector3.ONE * scale, Color(tint), true)


func _model(root: Node3D, name: String, at: Vector3, scale: Vector3 = Vector3.ONE, yaw: float = 0.0) -> Node3D:
	var item := Kit.model(ASSETS + "models/" + name + "/" + name + "_2k.gltf")
	root.add_child(item)
	item.position = at
	item.scale = scale
	item.rotation.y = yaw
	return item


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var night := String(g.get("params", {}).get("mode", "day")) == "night"
	var plaster := _surface("painted_plaster_wall", "#d9bf95", 0.48)
	var timber := _surface("old_wood_floor", "#957761", 0.64)
	var trim := _surface("old_wood_floor", "#798c79", 0.70)
	Kit.box(root, Vector3(3.14, 0.18, 6.65), Vector3(0, -0.09, -0.85), timber)
	Kit.box(root, Vector3(3.14, 0.16, 6.65), Vector3(0, 2.87, -0.85), plaster)
	Kit.box(root, Vector3(0.16, 2.8, 6.65), Vector3(1.48, 1.4, -0.85), plaster)
	Kit.box(root, Vector3(3.14, 2.8, 0.18), Vector3(0, 1.4, -4.13), plaster)
	Kit.box(root, Vector3(3.14, 2.8, 0.15), Vector3(0, 1.4, 2.48), plaster)
	# The back partition has two real openings: the cupboard light over the bed and the hall door.
	Kit.box(root, Vector3(1.36, 0.88, 0.23), Vector3(-0.80, 0.44, -2.43), plaster)
	Kit.box(root, Vector3(1.36, 0.93, 0.23), Vector3(-0.80, 2.32, -2.43), plaster)
	Kit.box(root, Vector3(0.28, 0.98, 0.23), Vector3(-1.35, 1.37, -2.43), plaster)
	Kit.box(root, Vector3(0.50, 2.8, 0.23), Vector3(0.13, 1.40, -2.43), plaster)
	Kit.box(root, Vector3(0.26, 2.8, 0.23), Vector3(1.35, 1.40, -2.43), plaster)
	Kit.box(root, Vector3(1.15, 0.72, 0.23), Vector3(0.86, 2.44, -2.43), plaster)
	for x in [-1.20, -0.12, 0.39, 1.23]:
		var tall: bool = x > 0.0
		Kit.box(root, Vector3(0.072, 2.15 if tall else 1.04, 0.30),
			Vector3(x, 1.05 if tall else 1.37, -2.43), trim)
	Kit.box(root, Vector3(1.16, 0.073, 0.38), Vector3(-0.66, 0.91, -2.40), trim)
	Kit.box(root, Vector3(1.16, 0.083, 0.31), Vector3(-0.66, 1.84, -2.42), trim)
	# A half shutter makes the view depend on the angle from the bed. From the table it masks the panel.
	Kit.box(root, Vector3(0.51, 0.91, 0.045), Vector3(-0.38, 1.37, -2.34), trim)
	for y in [1.11, 1.61]:
		Kit.box(root, Vector3(0.50, 0.052, 0.04), Vector3(-0.38, y, -2.306), timber)
	Kit.box(root, Vector3(0.97, 0.086, 0.30), Vector3(0.81, 2.10, -2.43), trim)
	Kit.slab(root, Vector3(0.78, 2.04, 0.048), 0.016, Vector3(1.20, 1.02, -2.87), timber,
		Vector3(0, 1.46, 0))
	Kit.box(root, Vector3(0.12, 2.8, 1.65), Vector3(-0.12, 1.4, -3.36), timber)
	_window(root, plaster, trim, night)
	_furnish(root, timber, night)
	if night:
		_night_props(root, timber)
		return root
	Kit.spot(root, Vector3(-1.16, 2.14, 0.18), Vector3(0.30, 0.67, -0.65),
		"#fff2cf", 5.4, 5.9, 46.0, true, 1.45)
	Kit.spot(root, Vector3(1.10, 2.64, 1.35), Vector3(-0.25, 1.00, -0.38),
		"#ffe8cc", 2.4, 5.7, 48.0, false, 0.12)
	Kit.spot(root, Vector3(-0.55, 1.66, -2.47), PANEL,
		"#ffdba4", 1.65, 2.4, 37.0, false, 0.31)
	Kit.spot(root, Vector3(0.71, 2.43, -3.48), Vector3(0.8, 0.51, -2.54),
		"#d9e5e7", 1.5, 3.6, 36.0, false, 0.12)
	return root


func _window(root: Node3D, plaster: Material, trim: Material, night: bool) -> void:
	for part in [
		[Vector3(0.17, 2.8, 2.27), Vector3(-1.48, 1.4, -3.02)],
		[Vector3(0.17, 2.8, 1.43), Vector3(-1.48, 1.4, -1.18)],
		[Vector3(0.17, 2.8, 1.77), Vector3(-1.48, 1.4, 1.57)],
		[Vector3(0.17, 0.93, 1.15), Vector3(-1.48, 0.46, 0.10)],
		[Vector3(0.17, 0.42, 1.15), Vector3(-1.48, 2.59, 0.10)],
	]:
		Kit.box(root, part[0], part[1], plaster)
	var pane := Kit.lit("#476986", 0.55) if night else Kit.lit("#fff1c9", 1.27)
	Kit.box(root, Vector3(0.045, 1.49, 1.18), Vector3(-1.57, 1.66, 0.10), pane)
	for z in [-0.46, 0.10, 0.66]:
		Kit.box(root, Vector3(0.12, 1.49, 0.06), Vector3(-1.45, 1.66, z), trim)
	for y in [0.93, 1.79, 2.40]:
		Kit.box(root, Vector3(0.17, 0.064, 1.22), Vector3(-1.43, y, 0.10), trim)


func _furnish(root: Node3D, timber: Material, night: bool) -> void:
	_model(root, "old_bed_frame", Vector3(-0.78, 0, -1.34), Vector3(0.95, 0.68, 0.92))
	Kit.slab(root, Vector3(0.83, 0.16, 1.73), 0.065, Vector3(-0.78, 0.43, -1.34), Kit.mat("#d8c7a3"))
	Kit.slab(root, Vector3(0.78, 0.052, 1.32), 0.023, Vector3(-0.78, 0.52, -1.16), Kit.mat("#6d8582"))
	Kit.slab(root, Vector3(0.60, 0.12, 0.34), 0.05, Vector3(-0.78, 0.54, -1.98), Kit.mat("#d8ccac"),
		Vector3(0, 0.09, 0))
	_model(root, "WoodenTable_01", Vector3(0.69, 0, 0.15), Vector3(0.54, 1.41, 1.19))
	_model(root, "vintage_oil_lamp", Vector3(0.99, 0.778, 0.24), Vector3.ONE * 0.8)
	_model(root, "wooden_stool_01", Vector3(0.57, 0, -0.38) if night else Vector3(0.77, 0, 0.87))
	_model(root, "wooden_bucket_01", Vector3(0.80, 0, -3.67), Vector3.ONE * 0.80)
	# Wood stored behind the partition. The portrait leans on the deeper pile, below the inspector's eyeline.
	var end_grain := Kit.mat("#b88d60", 0.98)
	for row in 5:
		for piece in 4:
			var radius := 0.076 + 0.009 * sin(piece * 7.0 + row)
			var at := Vector3(-1.07 + piece * 0.164 + (row % 2) * 0.052, 0.073 + row * 0.143,
				-3.82 + 0.037 * sin(piece + row * 4.0))
			var axis := Vector3(PI / 2.0, 0.039 * sin(piece * 4.0 + row), 0)
			Kit.cyl(root, radius, radius * 1.13, 0.47, at, timber, 7, axis)
			Kit.cyl(root, radius * 0.84, radius * 0.91, 0.012, at + Vector3(0, 0, 0.236), end_grain, 7, axis)
	if night:
		return
	_model(root, "wooden_crate_01", Vector3(-0.81, 0, 1.36), Vector3(1.10, 1.17, 1.20), 0.21)
	var tilt := Vector3(-0.14, -0.05, 0.035)
	Kit.slab(root, Vector3(0.55, 0.79, 0.029), 0.007, PANEL, timber, tilt)
	Kit.quad(root, Vector2(0.53, 0.77), PANEL + Vector3(0, 0, 0.020),
		Kit.textured("incoming/paintings_monalisa/tex/mona_lisa.jpg"), tilt)
	_notebook = Node3D.new()
	root.add_child(_notebook)
	Kit.slab(_notebook, Vector3(0.22, 0.026, 0.15), 0.007, Vector3.ZERO, Kit.mat("#665b49"))
	Kit.box(_notebook, Vector3(0.21, 0.015, 0.139), Vector3(0, 0.016, 0), Kit.mat("#e4d5af"))
	_pencil = Node3D.new()
	_notebook.add_child(_pencil)
	Kit.box(_pencil, Vector3(0.009, 0.119, 0.009), Vector3(0, 0.064, 0), Kit.mat("#59432e"))
	_pencil.rotation.z = 0.45


func _night_props(root: Node3D, timber: Material) -> void:
	var crate := _model(root, "wooden_crate_01", CHEST, Vector3(1.47, 1.47, 1.88))
	_hinge = Node3D.new()
	crate.add_child(_hinge)
	_hinge.position = Vector3(0, 0.32, -0.192)
	var lid := crate.find_child("*lid*", true, false) as Node3D
	if lid != null:
		lid.owner = null
		lid.reparent(_hinge, false)
		lid.position -= _hinge.position
	var cloth := Kit.mat("#a79476", 0.94)
	Kit.slab(root, Vector3(0.98, 0.05, 0.59), 0.021, CHEST + Vector3(0, 0.234, 0), cloth)
	var flat := Vector3(-PI / 2.0, PI / 2.0, 0)
	Kit.slab(root, Vector3(0.80, 0.026, 0.55), 0.007, CHEST + Vector3(0, 0.281, 0.01), timber)
	Kit.quad(root, Vector2(0.53, 0.77), CHEST + Vector3(0, 0.299, 0.01),
		Kit.textured("incoming/paintings_monalisa/tex/mona_lisa.jpg"), flat)
	var candle := Vector3(0.26, 0.78, 0.30)
	Kit.cyl(root, 0.068, 0.055, 0.018, candle, Kit.mat("#83633a", 0.42), 24)
	Kit.cyl(root, 0.022, 0.024, 0.12, candle + Vector3.UP * 0.064, Kit.mat("#dec291", 0.65), 18)
	Kit.cyl(root, 0.0027, 0.0027, 0.012, candle + Vector3.UP * 0.128, Kit.mat("#31291d"), 8)
	_flame = Kit.ball(root, 0.017, candle + Vector3.UP * 0.151, Kit.lit("#ffb453", 3.4))
	_candlelight = Kit.omni(root, _flame.position + Vector3.UP * 0.045, "#ffb665", 1.13, 2.95, false, 0.44)
	Kit.spot(root, Vector3(-1.33, 2.10, 0.13), Vector3(-0.22, 0.53, 0.26),
		"#8bb9ec", 2.1, 3.2, 48.0, true, 0.86)
	# Soft candle bounce keeps the portrait readable deep inside the crate.
	Kit.spot(root, Vector3(0.11, 1.49, 1.08), CHEST + Vector3.UP * 0.24,
		"#ffd7a3", 1.28, 2.85, 43.0, false, 0.08)
	Kit.spot(root, Vector3(-1.04, 2.27, -0.30), Vector3(-1.36, 1.84, -0.86),
		"#c6d9ee", 0.50, 1.6, 41.0, false, 0.06)
	_build_letter(root)


func _build_letter(root: Node3D) -> void:
	_letter = Node3D.new()
	root.add_child(_letter)
	_letter.position = LETTER
	Kit.slab(_letter, Vector3(0.347, 0.008, 0.252), 0.003, Vector3.ZERO, Kit.mat("#ecd8b1", 0.88))
	Kit.slab(_letter, Vector3(0.172, 0.012, 0.116), 0.005, Vector3(0.23, -0.004, -0.10),
		Kit.mat("#bea583", 0.89), Vector3(0, -0.27, 0))
	# The archived signature is legible. The out-of-focus body of the prop letter is suggested by ink strokes.
	var ink := Kit.mat("#564331", 0.97)
	for row in 6:
		for word in 4:
			var width := 0.032 + 0.019 * (0.5 + 0.5 * sin(row * 2.3 + word * 5.2))
			Kit.box(_letter, Vector3(width, 0.001, 0.002),
				Vector3(-0.12 + word * 0.07, 0.004, -0.090 + row * 0.018), ink,
				Vector3(0, 0.035 * sin(row + word), 0))
	_signature = Kit.text(_letter, "", 0.043, "#453629", SIGNATURE, Vector3(-PI / 2.0, 0, 0), false)
	_signature.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_signature.shaded = false
	var script_font := SystemFont.new()
	script_font.font_names = PackedStringArray(["Segoe Script", "Georgia"])
	_signature.font = script_font
	_pen = Node3D.new()
	_letter.add_child(_pen)
	_pen.rotation = Vector3(-0.24, 0, 0.49)
	Kit.cyl(_pen, 0.006, 0.005, 0.137, Vector3(0, 0.077, 0), Kit.mat("#382925", 0.54), 10)
	Kit.cyl(_pen, 0.004, 0.001, 0.015, Vector3(0, 0.008, 0), Kit.mat("#9a8461", 0.28), 8)


func _pose_night(node: Node3D, params: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var trunk := float(params["trunk"])
	var letter := float(params["letter"])
	var signature := float(params["signature"])
	var flicker := sin(t * 15.0) * 0.045 + sin(t * 26.0) * 0.029
	_flame.scale = Vector3(0.64, 1.55 + flicker * 3.0, 0.64)
	_flame.rotation.z = sin(t * 8.0) * 0.16
	_candlelight.light_energy = 1.13 + flicker
	var close := Motion.in_out(Motion.seg(t, trunk - 0.12, trunk + 0.33))
	_hinge.rotation.x = lerpf(-1.24, 0.0, close)
	_hinge.rotation.x -= 0.030 * Motion.impact(t - trunk - 0.33, 1.0) if t >= trunk + 0.33 else 0.0
	var keeper = ctx["actor"].call("room_keeper")
	if keeper != null:
		var reach := Motion.in_out(Motion.seg(t, trunk - 0.40, trunk - 0.12))
		reach *= 1.0 - Motion.in_out(Motion.seg(t, trunk + 0.34, trunk + 0.59))
		keeper.aim_hand("l", _hinge.to_global(Vector3(0.28, 0.033, 0.335)), reach)
		keeper.tilt_head(0.30 - 0.13 * close, -0.21)
	_letter.visible = t >= letter
	if _letter.visible:
		var progress := Motion.in_out(Motion.seg(t, signature - 0.34, signature + 0.38))
		var signed_text := "Leonard V."
		_signature.text = signed_text.left(floori(progress * signed_text.length()))
		_pen.position = SIGNATURE + Vector3(
			0.225 * progress + 0.017 * sin(t * 19.0) * (1.0 - progress),
			0.029 * Motion.out_cubic(Motion.seg(t, signature + 0.39, signature + 0.62)),
			0.015 * sin(progress * TAU * 4.0) * (1.0 - progress))
		var writer = ctx["actor"].call("room_writer")
		if writer != null:
			writer.aim_hand("r", _pen.to_global(Vector3(0, 0.082, 0)), 1.0, 0.08)
			writer.tilt_head(0.13, -0.07)
	return {"trunk": node.to_global(CHEST), "signature": node.to_global(LETTER + SIGNATURE)}


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	if g["params"].get("mode", "day") == "night":
		return _pose_night(node, g["params"], t, ctx)
	var question := float(g["params"]["question"])
	var leave := float(g["params"]["leave"])
	var inspector = ctx["actor"].call("room_inspector")
	_pencil.position = Vector3(-0.041 + 0.024 * sin((t - question) * 16.0), 0.027, 0.024)
	_notebook.position = DESK
	_notebook.rotation = Vector3(0, 0.17, 0)
	if inspector != null:
		var jot := Motion.in_out(Motion.seg(t, question - 0.24, question + 0.13))
		var lift := Motion.in_out(Motion.seg(t, leave - 0.43, leave - 0.09))
		inspector.aim_hand("r", _pencil.to_global(Vector3(0, 0.069, 0)), jot * (1.0 - lift))
		inspector.tilt_head(0.19 * (1.0 - lift), 0.08)
		var hand: Vector3 = inspector.bone_world("hand_r")
		_notebook.position = DESK.lerp(node.to_local(hand), lift)
		_notebook.rotation.z = lift * 0.85
	return {"picture": node.to_global(PANEL)}
