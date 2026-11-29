## Airfare board, whip to Reg, then a scale-matched postcard transition.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")
const BOARD := Vector3(-1.14, 1.85, -1.37)
const REG := Vector3(0.82, 0, 0.08)
const STUDIO := Vector3(17, 0, 0)
const STREET := Vector3(33, 0, 0)
const BIG_CENTER := Vector3(0, 1.28, 0)
const POST_SCALE := 0.19
const CARD_START := Vector3(0.04, 1.29, 0.86)
const MATCH_VIEW := Vector3(-0.38, 0.025, 0.89)
const MATCH_AIM := Vector3(-0.38, 0, 0)
const SLOT_Y := 1.16

var C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
var _big: Node3D
var _small: Node3D
var _plane: Dictionary
var _rings: Array[MeshInstance3D] = []


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	_terminal(root)
	var studio: Node3D = C.node(root, STUDIO)
	Kit.box(studio, Vector3(13, 0.16, 9), Vector3(0, -0.08, 1.1), Kit.mat("#497779", 0.86))
	Kit.box(studio, Vector3(16, 7, 0.18), Vector3(0, 3.5, -1.70), Kit.mat("#38676c", 0.88))
	Kit.spot(studio, Vector3(-2.4, 4.2, 3.1), Vector3(0, 1.22, 0), "#fff1cb", 6.0, 9.0, 31, true)
	Kit.omni(studio, Vector3(1.6, 2.2, -0.65), "#81c0ce", 2.5, 7.0, false)
	_big = _postcard(studio)
	_big.position = BIG_CENTER
	for i in 3:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.96
		ring.outer_radius = 1.0
		ring.rings = 36
		ring.ring_segments = 6
		var ink := Kit.mat("#f7ca7f")
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var stroke: MeshInstance3D = C.mesh(studio, ring, ink, BIG_CENTER + Vector3(-0.43, 0, 0.16))
		stroke.rotation.x = PI / 2
		stroke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_rings.append(stroke)
	var street: Node3D = C.node(root, STREET)
	_street(street)
	_small = _postcard(street)
	_small.scale = Vector3.ONE * POST_SCALE
	return root


func _terminal(root: Node3D) -> void:
	var floor: StandardMaterial3D = C.tex(C.DM, "concrete_floor_worn_001", 0.43, Color("#869085"))
	var frame_m := Kit.mat("#405c57", 0.71)
	var stone := Kit.mat("#c7bd9c", 0.86)
	var brass := Kit.mat("#a78e55", 0.49, 0.23)
	Kit.box(root, Vector3(16, 0.20, 13), Vector3(0, -0.1, 0.9), floor)
	Kit.box(root, Vector3(16, 0.14, 13), Vector3(0, 4.2, 0.9), stone)
	Kit.box(root, Vector3(16, 0.75, 0.22), Vector3(0, 0.38, -5.57), stone)
	Kit.box(root, Vector3(16, 0.14, 0.22), Vector3(0, 3.82, -5.57), frame_m)
	for i in range(-6, 7):
		Kit.box(root, Vector3(0.075, 3.31, 0.13), Vector3(i * 1.31, 2.22, -5.57), frame_m)
	for i in range(-4, 5):
		var x := i * 1.84
		Kit.box(root, Vector3(0.115, 0.027, 10.1), Vector3(x, 0.007, 0.0), frame_m)
		Kit.box(root, Vector3(0.16, 0.22, 11.5), Vector3(x, 4.01, 0.10), frame_m)
	for i in 4:
		var x := -3.12 + i * 2.10
		var at := Vector3(x, 3.43, -2.47)
		Kit.rod(root, at, at + Vector3.UP * 0.72, 0.012, frame_m)
		Kit.cyl(root, 0.11, 0.29, 0.16, at, frame_m, 24)
		Kit.cyl(root, 0.24, 0.24, 0.017, at + Vector3.DOWN * 0.094, Kit.lit("#fff0be", 2.1), 20)
		Kit.spot(root, at, Vector3(x, 0.3, -0.15), "#ffdfac", 3.4, 8, 38, true)
	for x in [-0.72, 0.72]:
		Kit.rod(root, BOARD + Vector3(x, 0.27, -0.034), BOARD + Vector3(x, 2.29, -0.034), 0.020, brass)
	var sign: Node3D = C.node(root, BOARD)
	Kit.slab(sign, Vector3(1.55, 0.78, 0.095), 0.036, Vector3.ZERO, brass)
	Kit.slab(sign, Vector3(1.49, 0.72, 0.030), 0.022, Vector3(0, 0, 0.050), Kit.mat("#173935", 0.47))
	Kit.text(sign, "FLIGHTS TO", 0.104, "#eddeb3", Vector3(0, 0.258, 0.070), Vector3.ZERO, true, 0.88)
	Kit.text(sign, "AUSTRALIA", 0.164, "#fff1cc", Vector3(0, 0.060, 0.070), Vector3.ZERO, true, 1.01)
	Kit.text(sign, "$2,000", 0.225, "#ffd383", Vector3(0, -0.163, 0.071), Vector3.ZERO, true, 0.96)
	for side in [-1, 1]:
		Kit.cyl(root, 0.041, 0.093, 0.86, Vector3(1.95 + side * 0.58, 0.43, -1.37), brass, 14)
		Kit.ball(root, 0.057, Vector3(1.95 + side * 0.58, 0.89, -1.37), brass, 12)
	Kit.rod(root, Vector3(1.37, 0.80, -1.37), Vector3(2.53, 0.80, -1.37), 0.028, Kit.mat("#9a5442"))
	Kit.box(root, Vector3(71, 0.18, 42), Vector3(0, -0.10, -21), floor)
	_plane = C.cargo_plane(root, {"skin": "#d9dbd2", "stripe": "#476b69"})
	_plane["root"].position = Vector3(1.6, 0, -30)
	_plane["root"].rotation.y = 0.93
	_plane["root"].scale = Vector3.ONE * 0.50
	Kit.spot(root, Vector3(1.25, 2.15, 2.05), REG + Vector3.UP * 1.25, "#ffe7bf", 3.6, 6.0, 43, false)
	Kit.spot(root, Vector3(-0.24, 2.6, -1.6), REG + Vector3.UP * 1.15, "#bfecdf", 3.2, 6.0, 36, false)
	for x in [-3.9, 3.8]:
		Kit.spot(root, Vector3(x, 3.56, -4.90), Vector3(x * 0.22, 0.18, -0.45),
			"#f2d09c", 6.8, 13, 28, true, 1.65)


func _postcard(parent: Node3D) -> Node3D:
	var card := Node3D.new()
	parent.add_child(card)
	var bone := Kit.mat("#f5e4b6", 0.84)
	var ink := Kit.mat("#496b67", 0.92)
	var blue := Kit.mat("#377476", 0.90)
	var rust := Kit.mat("#b14b3d", 0.90)
	Kit.slab(card, Vector3(1.83, 1.13, 0.020), 0.008, Vector3.ZERO, bone)
	Kit.box(card, Vector3(1.77, 1.07, 0.003), Vector3(0, 0, 0.012), blue)
	Kit.box(card, Vector3(1.69, 0.99, 0.003), Vector3(0, 0, 0.015), bone)
	for i in 15:
		var x := -0.81 + i * 0.115
		for side in [-1, 1]:
			Kit.box(card, Vector3(0.055, 0.027, 0.002), Vector3(x, side * 0.514, 0.015),
				rust if i % 2 == 0 else blue, Vector3(0, 0, -0.28))
	Kit.slab(card, Vector3(0.68, 0.73, 0.012), 0.005, Vector3(-0.47, -0.016, 0.020), blue)
	Kit.slab(card, Vector3(0.63, 0.68, 0.013), 0.006, Vector3(-0.47, -0.016, 0.024), Kit.mat("#b7ccaa", 0.84))
	Kit.text(card, "AIR MAIL", 0.102, "#435e57", Vector3(0.21, 0.36, 0.022))
	Kit.text(card, "PERTH", 0.145, "#74483a", Vector3(0.31, -0.044, 0.022))
	Kit.text(card, "AUSTRALIA", 0.080, "#445f55", Vector3(0.31, -0.205, 0.022))
	for y in [-0.16, -0.30, -0.38]:
		Kit.box(card, Vector3(0.64, 0.005, 0.002), Vector3(0.30, y, 0.021), ink)
	Kit.box(card, Vector3(0.147, 0.19, 0.004), Vector3(0.715, 0.347, 0.022), Kit.mat("#8a5044"))
	Kit.box(card, Vector3(0.117, 0.157, 0.004), Vector3(0.715, 0.347, 0.025), Kit.mat("#d9856a"))
	Kit.text(card, "6d", 0.057, "#fae3aa", Vector3(0.715, 0.324, 0.029), Vector3.ZERO, false)
	return card


func _street(root: Node3D) -> void:
	var red := Kit.mat("#b83b2e", 0.46, 0.16)
	var dark_red := Kit.mat("#913328", 0.69)
	var graphite := Kit.mat("#272a27", 0.86)
	var lining := Kit.mat("#43201b", 1.0)
	var limestone: StandardMaterial3D = C.tex(C.BG, "plastered_wall_04", 0.53, Color("#c0a190"))
	var pavement: StandardMaterial3D = C.tex(C.DM, "concrete_floor_worn_001", 0.67, Color("#9b9480"))
	Kit.box(root, Vector3(16, 0.17, 11), Vector3(0, -0.085, 0.45), pavement)
	Kit.box(root, Vector3(12, 4.5, 0.23), Vector3(0, 2.23, -2.9), limestone)
	var sill := Kit.mat("#787973")
	for i in range(-2, 3):
		var x := i * 2.12
		Kit.box(root, Vector3(1.09, 1.96, 0.16), Vector3(x, 1.75, -2.73), sill)
		Kit.box(root, Vector3(0.93, 1.78, 0.04), Vector3(x, 1.75, -2.636), Kit.mat("#546d68"))
		Kit.box(root, Vector3(1.20, 0.075, 0.21), Vector3(x, 0.76, -2.65), sill)
		Kit.box(root, Vector3(1.04, 0.036, 0.03), Vector3(x, 1.73, -2.60), sill)
		Kit.box(root, Vector3(0.036, 1.82, 0.03), Vector3(x, 1.75, -2.60), sill)
	Kit.cyl(root, 0.327, 0.343, 0.23, Vector3(0, 0.115, 0), graphite, 40)
	Kit.cyl(root, 0.318, 0.324, 0.88, Vector3(0, 0.66, 0), red, 40)
	Kit.cyl(root, 0.329, 0.329, 0.027, Vector3(0, 1.11, 0), dark_red, 40)
	Kit.cyl(root, 0.326, 0.323, 0.195, Vector3(0, 1.315, 0), red, 40)
	Kit.cyl(root, 0.351, 0.349, 0.087, Vector3(0, 1.43, 0), dark_red, 40)
	Kit.ball(root, 0.348, Vector3(0, 1.47, 0), red, 36, Vector3(1, 0.22, 1))
	Kit.box(root, Vector3(0.45, 0.136, 0.055), Vector3(0, SLOT_Y + 0.008, 0.13), lining)
	for side in [-1, 1]:
		Kit.slab(root, Vector3(0.066, 0.117, 0.17), 0.012, Vector3(side * 0.262, SLOT_Y, 0.22), red)
	Kit.slab(root, Vector3(0.44, 0.033, 0.18), 0.011, Vector3(0, SLOT_Y + 0.047, 0.259), dark_red)
	Kit.slab(root, Vector3(0.44, 0.032, 0.17), 0.011, Vector3(0, SLOT_Y - 0.039, 0.259), red)
	Kit.slab(root, Vector3(0.27, 0.144, 0.014), 0.007, Vector3(0, 0.96, 0.323), Kit.mat("#eee3bf"))
	Kit.text(root, "POST OFFICE", 0.044, "#50342c", Vector3(0, 0.987, 0.333), Vector3.ZERO, true, 0.90)
	for y in [0.951, 0.929]:
		Kit.box(root, Vector3(0.163, 0.004, 0.003), Vector3(0, y, 0.334), graphite)
	Kit.spot(root, Vector3(1.45, 3.15, 2.15), Vector3(0, 1.06, 0.20), "#ffe9c8", 4.8, 9.0, 44, true)
	Kit.spot(root, Vector3(-1.65, 3.25, -1.75), Vector3(0, 1.10, 0.02), "#d3ede1", 3.1, 6.0, 38, false)


func pose(root: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var times: Dictionary = g["params"]
	var react := float(times["react"])
	var fall := float(times["fall"])
	var land := float(times["mailed"]) + 0.20
	var match_at := land + 0.26
	var insert := float(times["there"]) + 0.57
	var reg = ctx["actor"].call("reg_reaction")
	var figure = ctx["actor"].call("reg_postcard")
	var sender = ctx["actor"].call("sender")
	C.fly(_plane, t, 11.6)
	reg.visible = t < fall
	for i in 6:
		var traveller = ctx["actor"].call("traveller_%d" % i)
		traveller.visible = t < fall
		var lane := 0.91 if i % 2 == 0 else -0.82
		traveller.global_position += root.global_basis * Vector3(lane * t, 0, 0.15 * t)
	figure.visible = t >= fall
	sender.visible = t >= match_at
	var view: Array[Vector3]
	if t < fall:
		view = _reaction(root, reg, t, react, fall)
	elif t < match_at:
		view = _drop(figure, t, fall, land, match_at)
	else:
		view = _post(figure, sender, t, match_at, insert)
	return {"lens": root.to_global(view[0]), "aim": root.to_global(view[1])}


func _reaction(root: Node3D, reg, t: float, react: float, fall: float) -> Array[Vector3]:
	var turn := Motion.in_out(Motion.seg(t, react - 0.14, react + 0.20))
	var glance := Motion.out_cubic(Motion.seg(t, react + 0.08, react + 0.61))
	var dive := Motion.in_cubic(Motion.seg(t, fall - 0.14, fall))
	reg.rotation.y = lerpf(-0.86, 0.27, turn)
	reg.body.rotation.x = -0.12 * glance + 0.29 * dive
	reg.tilt_head(lerpf(-0.27, 0.12, glance), lerpf(-0.25, 0.11, turn))
	for i in 2:
		var side := -1 if i == 0 else 1
		reg.aim_hand("r" if i == 0 else "l", root.to_global(REG + Vector3(side * (0.27 + 0.045 * glance),
			0.64 + 0.32 * glance, 0.08 + 0.18 * glance)), turn)
	var at := Vector3(-1.61, 1.78, 2.10).lerp(Vector3(1.27, 1.51, 1.49), turn)
	at.z -= 0.17 * glance
	var aim := BOARD.lerp(REG + Vector3(0.00, 1.26, 0.03), turn)
	aim.y -= 1.04 * dive
	return [at, aim]


func _place_figure(figure, card: Node3D, offset: Vector3, size: Vector3, yaw: float, roll: float = 0.0) -> void:
	var pose_basis := (Basis(Vector3.BACK, roll) * Basis(Vector3.UP, yaw)).scaled(size)
	figure.global_transform = card.global_transform * Transform3D(pose_basis, offset)


func _drop(figure, t: float, fall: float, land: float, match_at: float) -> Array[Vector3]:
	var flight := Motion.seg(t, fall, land)
	var hit := Motion.out_cubic(Motion.seg(t, land, land + 0.13))
	var push := Motion.in_cubic(Motion.seg(t, land - 0.01, match_at))
	var roll := -0.15 * (1.0 - flight) + 0.08 * Motion.wobble(t - land, 6.0, 10.0)
	_big.rotation.z = roll
	var foot := Vector3(lerpf(-0.24, -0.47, flight), lerpf(1.08, -0.33, flight * flight), lerpf(0.55, 0.14, flight))
	foot.z = lerpf(foot.z, 0.045, hit)
	var size := Vector3(lerpf(0.61, 0.42, hit), lerpf(0.64, 0.41, hit), lerpf(0.62, 0.023, hit))
	_place_figure(figure, _big, foot, size, lerpf(-0.53, 0.035, flight), -0.28 * sin(flight * PI))
	if hit < 0.98:
		for i in 2:
			var side := -1 if i == 0 else 1
			figure.aim_hand("r" if i == 0 else "l",
				_big.to_global(foot + Vector3(side * 0.37 * (1.0 - hit), 0.57 - 0.22 * hit, 0.10)), 0.94)
	for i in _rings.size():
		var progress := Motion.seg(t, land + i * 0.028, land + i * 0.028 + 0.25)
		_rings[i].visible = progress > 0.0 and progress < 1.0 and t < match_at - 0.025
		_rings[i].scale = Vector3(1.0, 0.72, 1.0) * (0.08 + 0.68 * Motion.out_cubic(progress))
		(_rings[i].material_override as StandardMaterial3D).albedo_color.a = 0.65 * (1.0 - progress)
	var view := Vector3(0.03, 0.52, 3.85).lerp(MATCH_VIEW, push)
	var focus := Vector3(0, 0.35 * (1.0 - flight), 0.0).lerp(MATCH_AIM, push)
	return [STUDIO + BIG_CENTER + view, STUDIO + BIG_CENTER + focus]


func _post(figure, sender, t: float, match_at: float, insert: float) -> Array[Vector3]:
	var unfold := Motion.in_out(Motion.seg(t, match_at, match_at + 0.30))
	var turn := Motion.in_out(Motion.seg(t, match_at + 0.10, insert - 0.11))
	var push := Motion.in_cubic(Motion.seg(t, insert - 0.24, insert))
	var withdrawal := Motion.out_cubic(Motion.seg(t, insert, insert + 0.26))
	var lead_in := CARD_START.lerp(Vector3(0.02, SLOT_Y, 0.46), turn)
	_small.position = lead_in.lerp(Vector3(0.02, SLOT_Y, 0.15), push)
	_small.rotation = Vector3(turn * PI / 2, -0.14 * sin(turn * PI), -0.07 * sin(turn * PI))
	_small.visible = t < insert
	figure.visible = _small.visible
	var street := _small.get_parent_node_3d()
	sender.global_position = street.to_global(Vector3(-0.46, 0, 0.55))
	sender.rotation.y = 1.06
	var grip := _small.to_global(Vector3(-0.69, lerpf(-0.22, 0.45, turn), 0.027))
	var rest := street.to_global(Vector3(-0.30, 0.83, 0.66))
	sender.aim_hand("l", grip.lerp(rest, withdrawal), 1.0, 0.17)
	var hand: Vector3 = sender.bone_world("hand_l")
	_small.global_position += (hand - grip) * unfold * (1.0 - push)
	_place_figure(figure, _small, Vector3(-0.47, -0.33, 0.045), Vector3(0.42, 0.41, 0.023), 0.035)
	sender.tilt_head(0.19 + 0.24 * turn, -0.17)
	var from := CARD_START + MATCH_VIEW * POST_SCALE
	var to := Vector3(0.52, 1.52, 2.59)
	var aim := (CARD_START + MATCH_AIM * POST_SCALE).lerp(Vector3(-0.19, 1.11, 0.44), unfold)
	return [STREET + from.lerp(to, unfold), STREET + aim]
