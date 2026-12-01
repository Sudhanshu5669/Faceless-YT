## London Airport ticket counter. A dramatized insert for the unaffordable fare.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")
const DESK_Y := 0.82
const COIN_RADIUS := 0.041
const DROP_TIME := 0.17
const RELEASE := Vector3(-0.15, 1.00, 0.24)
const CONTACT := Vector3(-0.10, DESK_Y + COIN_RADIUS, 0.33)
const REST := Vector3(-0.04, DESK_Y + 0.006, 0.45)

var _airport
var _aircraft: Dictionary
var _coin: MeshInstance3D


func build(_g: Dictionary) -> Node3D:
	_airport = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
	var root := Node3D.new()
	var window_frame := Kit.mat("#303f48", 0.45)
	var stone := Kit.mat("#4b555a", 0.5)
	var teak := _airport.tex(_airport.BG, "weathered_brown_planks", 0.8, Color("#895b45")) as StandardMaterial3D
	var linoleum := Kit.mat("#62665f", 0.43)
	Kit.box(root, Vector3(18, 0.2, 18), Vector3(0, -0.1, 2), stone)
	Kit.box(root, Vector3(120, 0.2, 95), Vector3(0, -0.13, -54.5), linoleum)
	Kit.box(root, Vector3(18, 0.20, 16), Vector3(0, 4.3, 1), stone)
	Kit.box(root, Vector3(18, 0.84, 0.25), Vector3(0, 0.40, -7), stone)
	for i in range(-6, 7):
		Kit.box(root, Vector3(0.11, 3.6, 0.20), Vector3(i * 1.4, 2.55, -7), window_frame)
	for height in [0.86, 3.65]:
		Kit.box(root, Vector3(18, 0.10, 0.19), Vector3(0, height, -7), window_frame)
	for x in [-4.0, -1.9, 1.9, 4.0]:
		var pendant := Vector3(x, 3.53, -3.58)
		Kit.rod(root, pendant, pendant + Vector3.UP * 0.73, 0.012, window_frame)
		Kit.cyl(root, 0.11, 0.29, 0.18, pendant, window_frame, 24)
		Kit.cyl(root, 0.24, 0.24, 0.024, pendant - Vector3.UP * 0.1, Kit.lit("#ffe4ba", 4.0))
		Kit.spot(root, pendant, Vector3(x, 0, -2.3), "#ffdfb7", 3.0, 5.5, 31, false)

	# Teak counter, aluminium nosing and an unbranded paper ticket.
	Kit.box(root, Vector3(1.90, 0.75, 0.60), Vector3(0, 0.375, 0.55), teak)
	Kit.box(root, Vector3(1.98, 0.07, 0.72), Vector3(0, DESK_Y - 0.035, 0.53), linoleum)
	Kit.box(root, Vector3(1.98, 0.024, 0.019), Vector3(0, 0.777, 0.895), window_frame)
	var ticket := _airport.node(root, Vector3(0.21, DESK_Y + 0.003, 0.48)) as Node3D
	ticket.rotation.y = -0.14
	Kit.box(ticket, Vector3(0.31, 0.004, 0.15), Vector3.ZERO, Kit.mat("#f4e1b6"))
	Kit.box(ticket, Vector3(0.064, 0.004, 0.15), Vector3(-0.121, 0.001, 0), Kit.mat("#994435"))
	Kit.text(ticket, "AUSTRALIA", 0.039, "#263648", Vector3(0.022, 0.006, -0.015), Vector3(-PI / 2, 0, 0))
	for z in [0.026, 0.043, 0.056]:
		Kit.box(ticket, Vector3(0.16, 0.001, 0.002), Vector3(0.035, 0.004, z), window_frame)
	_coin = Kit.cyl(root, COIN_RADIUS, COIN_RADIUS, 0.010, RELEASE, Kit.mat("#b77a43", 0.31, 0.22), 40)
	Kit.cyl(_coin, 0.033, 0.033, 0.002, Vector3(0, 0.006, 0), Kit.mat("#dcac71", 0.41, 0.1), 32)

	_aircraft = _airport.cargo_plane(root, {"skin": "#b7c3cc", "stripe": "#254b65"})
	_aircraft["root"].position = Vector3(-4, 0, -39)
	_aircraft["root"].rotation.y = 0.8
	_aircraft["root"].scale = Vector3.ONE * 0.58
	for x in [-12.0, 8.0]:
		Kit.spot(root, Vector3(x, 8, -22), Vector3(-4, 2, -39), "#a7caff", 26, 38, 34, false, 1.1)
	for i in range(15):
		var marker := Kit.ball(root, 0.08, Vector3(-20 + i * 3, 0.06, -20 - i * 0.55), Kit.lit("#91b9f7", 2.2), 8)
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Kit.spot(root, Vector3(-1.25, 2.65, 1.85), Vector3(0, 1.05, 0.04), "#ffdfb7", 2.8, 6, 35, true)
	Kit.spot(root, Vector3(1.28, 2.4, -2.2), Vector3(0, 1.1, -0.13), "#9dc9ff", 3.5, 6, 32, false, 1.3)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var dt: float = t - float(g["params"]["coin_lands"])
	var reg = ctx["actor"].call(g["params"]["actor"])
	if reg != null:
		var show_coin := Motion.in_out(clampf((dt + 0.50) / 0.24, 0, 1))
		var withdraw := Motion.out_cubic(clampf((dt + 0.03) / 0.40, 0, 1))
		var hand := RELEASE + Vector3(-0.06, 0.10, -0.20) * (1.0 - show_coin)
		hand += Vector3(-0.06, -0.10, -0.27) * withdraw
		reg.aim_hand("r", node.to_global(hand), 1.0)
		reg.tilt_head(lerpf(0.10, 0.26, show_coin) - 0.37 * withdraw, 0.18 * withdraw)
		if dt < -DROP_TIME:
			_coin.position = node.to_local(reg.bone_world("hand_r")) + Vector3(0.018, 0.008, 0.027)
	if dt < -DROP_TIME:
		_coin.rotation = Vector3(1.11, -0.12, 0.25)
	elif dt < 0.0:
		var fall := (dt + DROP_TIME) / DROP_TIME
		_coin.position = Vector3(lerpf(RELEASE.x, CONTACT.x, fall),
			lerpf(RELEASE.y, CONTACT.y, fall * fall), lerpf(RELEASE.z, CONTACT.z, fall))
		_coin.rotation = Vector3(lerpf(1.11, PI / 2, fall), -0.12, 0.25 * (1.0 - fall))
	else:
		var progress := clampf(dt / 0.37, 0, 1)
		var settle := Motion.out_cubic(progress)
		var tip := PI / 2 * cos(progress * TAU) * (1.0 - settle)
		_coin.position = CONTACT.lerp(REST, settle)
		_coin.position.y = DESK_Y + maxf(0.006, COIN_RADIUS * absf(sin(tip)))
		_coin.rotation = Vector3(tip, -0.12 + settle * 2.4, 0)
	_airport.fly(_aircraft, t, 12.0)
	return {}
