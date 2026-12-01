## Physical actions and hand contacts for the short narrative shots.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")
const DESK := 0.802
const CAN_AT := Vector3(0.16, 0.825, 0.18)
const FOLD_AT := Vector3(0, 0, 0)

var P = load(Paths.repo_path("episodes/reg_spiers/gags/props.gd")).new()
var C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
var _root: Node3D
var _beat: String
var _crate: Dictionary
var _phone: Dictionary
var _prop: Node3D
var _extra: Node3D
var _detail: Node3D
var _lamp: SpotLight3D
var _elements: Array[Node3D] = []
var _lights: Array[OmniLight3D] = []


func build(g: Dictionary) -> Node3D:
	_root = Node3D.new()
	_beat = g["params"]["beat"]
	match _beat:
		"rain_pockets": _pockets()
		"photo_cal", "john_cal":
			P.desk(_root)
			_extra = P.calendar(_root, Vector3(0.14, DESK + 0.004, 0.32))
			_prop = P.pencil(_root, Vector3.ZERO)
			_detail = _mark()
			if _beat == "photo_cal":
				var photo: Node3D = P.portrait(_root, Vector3(-0.19, DESK + 0.004, 0.33))
				photo.rotation.y = 0.15
		"cargo_heave":
			_scale()
		"cod_stamp", "fake_map", "unpaid_bill":
			P.desk(_root)
			var header := "CASH ON DELIVERY" if _beat == "cod_stamp" else "CARGO WAYBILL"
			_extra = P.paper(_root, Vector3(0, DESK, 0.37), header)
			if _beat == "cod_stamp":
				_prop = C.rubber_stamp(_root)
				_prop.scale = Vector3.ONE * 0.55
				_detail = Kit.text(_root, "C.O.D.", 0.055, "#a22c24", Vector3(0, DESK + 0.008, 0.24), Vector3(-PI / 2, 0, 0))
			elif _beat == "fake_map":
				_prop = P.pencil(_root, Vector3.ZERO)
				_detail = P.paper(_root, Vector3.ZERO)
				_detail.scale.z = 0.51
			else:
				_prop = P.paper(_root, Vector3.ZERO, "UNPAID")
				_detail = P.paper(_root, Vector3(-0.13, DESK + 0.014, 0.38))
				_detail.rotation.y = 0.16
		"john_build":
			_build_crate(Vector3(0, 0.04, 0.16), false)
			_prop = P.hammer(_root, Vector3.ZERO)
			_detail = Kit.cyl(_root, 0.010, 0.010, 0.076, Vector3(-0.37, 0.88, 0.35), Kit.mat("#a59c8f"), 10)
		"height_comp":
			_height_rule()
		"fold_in", "pack_items", "bottle_water", "bottle_empty":
			_build_crate(FOLD_AT, false)
			_crate["lid"].rotation.x = -1.48
			if _beat == "pack_items":
				_pack()
			if _beat.begins_with("bottle"):
				_prop = P.bottle(_root, Vector3.ZERO, _beat == "bottle_water")
		"paint_label":
			_build_crate(Vector3(0, 0.22, 0), false)
			_prop = P.paper(_root, Vector3.ZERO, "PLASTIC PAINT")
			_prop.rotation.x = PI / 2
		"delay_board":
			_build_crate(Vector3(0, 0.14, 0), true)
			_prop = _door(Vector3(-1.92, 0, -1.55), false, 1.95)
			_lamp = Kit.spot(_root, Vector3(0.20, 1.45, 1.31), Vector3(0, 0.50, 0.15), "#a1bfd2", 1.1, 5, 30, false)
		"hold_open", "hold_can", "hold_tilt", "hold_dive", "hold_orphan_can", "paris_find", "paris_fist":
			_build_crate(FOLD_AT, true)
			if _beat not in ["hold_open", "hold_dive"]:
				_prop = P.can(_root, CAN_AT)
			if _beat in ["hold_tilt", "hold_dive", "hold_orphan_can"]:
				_extra = _strap(Vector3(-0.53, 2.52, -0.26), 1.25)
			if _beat == "paris_fist":
				_extra = P.paper(_root, Vector3(0, 0.823, 0.20), "LONDON")
		"hold_pee":
			_build_crate(Vector3(0.80, 0, -0.62), true)
			_prop = P.can(_root, Vector3.ZERO)
		"bombay_calm", "bombay_flash", "shush_lips", "strip_clothes":
			_extra = _strap(Vector3(-0.46, 1.14, 0.02), 0.65)
			_lamp = Kit.spot(_root, Vector3(-0.70, 1.06, 0.16), Vector3(0, 0.65, 0), "#fff2cd", 2.0, 2.6, 25, false)
			if _beat == "strip_clothes":
				_prop = _fabric("#587386")
			if _beat == "bombay_calm":
				_prop = P.torch(_root, Vector3(-0.44, 0.048, 0.29), true)
		"perth_dump", "perth_voices", "perth_cut":
			_build_crate(FOLD_AT, true)
			_extra = _door(Vector3(-1.72, 0, -3.75), false, 3.55)
			if _beat == "perth_cut":
				_prop = P.pencil(_root, Vector3.ZERO)
				Kit.box(_prop, Vector3(0.009, 0.09, 0.025), Vector3(0, -0.068, 0), Kit.mat("#9a9d98", 0.33, 0.36))
		"perth_hitch":
			_prop = P.from_catalog("kenney_cars/truck-flat", _root, 1.67)
			if _prop != null:
				_prop.rotation.y = -PI / 2
		"adelaide_hug", "reg_wince", "mum_press":
			_prop = _door(Vector3(-0.61, 0, -0.22), true, 1.21)
			if _beat == "mum_press":
				for i in 6:
					_elements.append(P.camera(_root))
					_lights.append(Kit.omni(_root, Vector3.ZERO, "#ffe4cc", 0.0, 3.8, false))
			if _beat == "adelaide_hug":
				_bunting()
		"john_phone", "john_call", "loop_crate":
			P.desk(_root)
			_phone = P.phone(_root, Vector3(0.16, DESK, 0.37))
			_prop = P.hammer(_root, Vector3(-0.18, DESK + 0.031, 0.41))
			_prop.rotation.z = -PI / 2
	return _root


func _build_crate(at: Vector3, marked: bool) -> void:
	_crate = C.spiers_crate(_root, {"label": marked})
	_crate["root"].position = at


func _pockets() -> void:
	var cloth := Kit.mat("#9c9e91", 0.91)
	for side in [-1, 1]:
		var flap: Node3D = P.node(_root)
		Kit.box(flap, Vector3(0.15, 0.082, 0.022), Vector3.ZERO, cloth, Vector3(0.25, 0, side * 0.28))
		Kit.box(flap, Vector3(0.126, 0.013, 0.029), Vector3(0, -0.043, 0), Kit.mat("#c1b9a1"))
		_elements.append(flap)


func _mark() -> Node3D:
	var mark: Node3D = P.node(_root, Vector3(0.14, DESK + 0.014, 0.34))
	for i in 20:
		var angle := i * TAU / 20.0
		Kit.ball(mark, 0.0036, Vector3(cos(angle) * 0.022, 0, sin(angle) * 0.016), Kit.mat("#9a4335"), 6)
	return mark


func _scale() -> void:
	var iron := Kit.mat("#596c6c", 0.53, 0.29)
	var body := Kit.mat("#455651")
	Kit.slab(_root, Vector3(0.91, 0.13, 0.64), 0.025, Vector3(0, 0.074, 0.20), body)
	_extra = P.node(_root, Vector3(0, 0.47, 0.17))
	Kit.box(_extra, Vector3(0.82, 0.042, 0.56), Vector3.ZERO, iron)
	Kit.box(_root, Vector3(0.28, 0.31, 0.25), Vector3(0, 0.27, 0.20), body)
	Kit.cyl(_root, 0.115, 0.115, 0.028, Vector3(0.02, 0.28, 0.40), Kit.mat("#d7cbac"), 26, Vector3(PI / 2, 0, 0))
	_detail = P.node(_root, Vector3(0.02, 0.28, 0.419))
	Kit.box(_detail, Vector3(0.009, 0.078, 0.006), Vector3(0, 0.041, 0), Kit.mat("#832b22"))
	_prop = P.from_catalog("quaternius_fantasy_props/Crate_Wooden", _extra, 0.64)


func _height_rule() -> void:
	var rule := P.wood("#b28c60") as StandardMaterial3D
	Kit.box(_root, Vector3(0.092, 1.92, 0.046), Vector3(0.33, 0.96, -0.39), rule)
	for j in 25:
		Kit.box(_root, Vector3(0.042 if j % 4 == 0 else 0.023, 0.004, 0.005),
			Vector3(0.319, 0.1 + j * 0.071, -0.363), Kit.mat("#513c28"))
	_prop = P.node(_root, Vector3(0.34, 1.47, -0.34))
	Kit.box(_prop, Vector3(0.27, 0.025, 0.068), Vector3(-0.06, 0, 0), Kit.mat("#a86240"))
	_detail = P.node(_root, Vector3(0.46, 1.77, -0.29))
	Kit.box(_detail, Vector3(0.32, 0.133, 0.018), Vector3.ZERO, Kit.mat("#d9bc87"))
	Kit.text(_detail, "6′ 1″", 0.091, "#302c25", Vector3(0, 0, 0.013))


func _strap(at: Vector3, length: float) -> Node3D:
	var pivot: Node3D = P.node(_root, at)
	Kit.box(pivot, Vector3(0.065, length, 0.014), Vector3(0, -length / 2, 0), Kit.mat("#766142", 0.91))
	Kit.box(pivot, Vector3(0.082, 0.080, 0.021), Vector3(0, -length, 0), Kit.mat("#8b8982", 0.41, 0.24))
	return pivot


func _fabric(tint: String) -> Node3D:
	var fabric: Node3D = P.node(_root)
	var material := Kit.mat(tint, 0.91)
	for i in 7:
		Kit.slab(fabric, Vector3(0.23, 0.035, 0.069), 0.015, Vector3(0, i * 0.007, (i - 3) * 0.038),
			material, Vector3(0.12 * sin(i * 1.3), 0, 0.08 * cos(i)))
	return fabric


func _pack() -> void:
	_elements.append(P.can(_root, Vector3.ZERO))
	_elements.append(P.torch(_root, Vector3.ZERO))
	_elements.append(_fabric("#697252"))
	_elements.append(P.bottle(_root, Vector3.ZERO, true))
	_elements.append(P.bottle(_root, Vector3.ZERO, false))


func _door(at: Vector3, timber: bool, width: float) -> Node3D:
	var door: Node3D = P.node(_root, at)
	var material: Material = P.wood("#75634d") if timber else C.tex(C.BG, "corrugated_iron_02", 0.5, Color("#645f55"))
	var height := 2.11 if timber else 3.64
	Kit.box(door, Vector3(width, height, 0.065), Vector3(width / 2, height / 2, 0), material)
	for y in [0.17, height - 0.16]:
		Kit.box(door, Vector3(width - 0.12, 0.073, 0.025), Vector3(width / 2, y, 0.042), Kit.mat("#484440"))
	Kit.ball(door, 0.046, Vector3(width - 0.16, 0.93, 0.072), Kit.mat("#a2885d", 0.46, 0.20), 14)
	return door


func _bunting() -> void:
	var cord := Kit.mat("#c5ad81")
	Kit.rod(_root, Vector3(-1.36, 1.97, -0.27), Vector3(1.38, 2.0, -0.27), 0.007, cord)
	for i in 9:
		var flag: Node3D = P.node(_root, Vector3(-1.20 + i * 0.30, 1.98, -0.265))
		var color: String = ["#ad593b", "#cda453", "#739798"][i % 3]
		Kit.box(flag, Vector3(0.145, 0.125, 0.012), Vector3(0, -0.06, 0), Kit.mat(color), Vector3(0, 0, 0.15))
		_elements.append(flag)


func _actor(ctx: Dictionary, suffix: String):
	return ctx["actor"].call("%s_%s" % [_beat, suffix])


func _hand(who, side: String, point: Vector3) -> void:
	if who != null and who.visible:
		who.aim_hand(side, _root.to_global(point), 1.0)


func _move_actor(who, point: Vector3) -> void:
	if who != null and who.visible:
		who.global_position = _root.to_global(point)


func _act(dt: float, length: float = 0.42) -> float:
	return Motion.in_out(Motion.seg(dt, -length, 0))


func _ease(dt: float, length: float = 0.34) -> float:
	return Motion.out_cubic(Motion.seg(dt, 0, length))


func pose(_node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var dt := t - float(p["hit"])
	var travel := _act(dt)
	var settle := _ease(dt)
	var lead = _actor(ctx, "lead")
	var other = _actor(ctx, "other")
	match _beat:
		"rain_pockets":
			for i in 2:
				var side := -1.0 if i == 0 else 1.0
				var reach := _act(dt - i * 0.04, 0.53)
				var at := Vector3(side * lerpf(0.17, 0.38, reach), 0.55 + reach * 0.12, -0.16 + reach * 0.18)
				_hand(lead, "r" if i == 0 else "l", at)
				_elements[i].position = at + Vector3(side * -0.064, -0.045, 0.021)
				_elements[i].scale.x = maxf(0.04, reach)
				_elements[i].rotation.z = side * (0.52 + Motion.wobble(dt, 4.3, 7.0) * 0.13)
			lead.tilt_head(0.19 + travel * 0.18, -0.10 * settle)
		"photo_cal", "john_cal":
			var tip := Vector3(0.14 + 0.022 * cos(travel * TAU), DESK + 0.035, 0.34 + 0.016 * sin(travel * TAU))
			_prop.position = tip + Vector3(0, (1.0 - travel) * 0.11, 0)
			_prop.rotation.x = -0.35
			_prop.rotation.z = -0.38 if _beat == "photo_cal" else -0.38 - settle * 0.70
			_hand(lead, "l", _prop.to_global(Vector3(0, 0.078, 0)))
			_hand(lead, "r", Vector3(-0.24, DESK + 0.045, 0.26))
			lead.tilt_head(0.51 - settle * 0.08, 0.14)
			for i in _detail.get_child_count():
				_detail.get_child(i).visible = i < travel * _detail.get_child_count()
		"cargo_heave":
			var lift := _act(dt, 0.59)
			_extra.position.y = lerpf(0.57, 0.385, lift) - Motion.wobble(dt, 5.8, 8.0) * 0.025
			_detail.rotation.z = -Motion.out_back(settle) * 1.02
			if _prop != null:
				_prop.position = Vector3(0, lerpf(0.46, 0.025, lift), lerpf(-0.11, 0, lift))
				_prop.rotation.z = lerpf(-0.17, 0.0, lift)
				_hand(lead, "r", _prop.to_global(Vector3(-0.25, 0.26, 0.17)))
				_hand(other, "r", _prop.to_global(Vector3(0.25, 0.24, 0.14)))
			lead.tilt_head(0.19, -0.22 * settle)
		"cod_stamp":
			var strike := Motion.in_cubic(Motion.seg(dt, -0.18, 0))
			var wind := _act(dt + 0.14, 0.24)
			_prop.position = Vector3(0, DESK + 0.016 + (0.06 + wind * 0.15) * (1.0 - strike) + 0.15 * settle, 0.29)
			_prop.rotation.z = -0.28 * (1.0 - strike) + 0.31 * settle
			_hand(lead, "l", _prop.to_global(Vector3(0, 0.21, 0)))
			_detail.visible = dt >= 0
		"john_build":
			var swing := Motion.in_cubic(Motion.seg(dt, -0.19, 0))
			var hammer_head := Motion.arc(Vector3(-0.48, 1.27, 0.33), Vector3(-0.37, 0.96, 0.35), 0.025, swing)
			hammer_head.y += 0.13 * settle
			_prop.rotation.z = lerpf(0.24, -2.45, swing) + 0.74 * settle
			_prop.position = hammer_head - _prop.basis * Vector3(-0.055, 0.25, 0.018)
			_hand(lead, "r", _prop.position)
			_prop.position = _root.to_local(lead.bone_world("hand_r")) + Vector3(-0.014, 0, 0.020)
			_hand(other, "r", Vector3(0.36, 0.88, 0.22))
			_detail.position.y = 0.89 - swing * 0.046
			lead.tilt_head(0.39 + 0.14 * swing, 0.10)
		"height_comp":
			_prop.position.y = lerpf(1.31, 1.60, travel)
			_detail.position.y = 1.52 + travel * 0.23
			_hand(other, "r", _prop.position + Vector3(0.03, 0.01, 0.03))
			lead.tilt_head(-0.06 - 0.12 * travel, 0.10)
		"fold_in":
			_move_actor(lead, Vector3(0, 0.09, -0.06))
			lead.sit_on_floor(0.20 + travel * 0.08, 0.06, 0.02 + travel * 0.15)
			_crate["lid"].rotation.x = lerpf(-1.36, -0.91, travel) + 0.16 * settle
			_hand(other, "r", _root.to_local(_crate["lid"].to_global(Vector3(0.56, 0.02, 0.61))))
			_hand(lead, "l", Vector3(0.29, 0.68, 0.31))
			lead.tilt_head(0.14, -0.10)
		"pack_items":
			lead.sit_on_floor(0.28, 0.06)
			var items: Array = p["items"]
			var stops := [Vector3(-0.36, 0.67, 0.27), Vector3(-0.13, 0.71, 0.27),
				Vector3(0.12, 0.70, 0.26), Vector3(0.32, 0.65, 0.27), Vector3(0.46, 0.64, 0.27)]
			var active := 0
			for i in _elements.size():
				var age := t - float(items[mini(i, 3)]) - (0.075 if i == 4 else 0.0)
				var goal: Vector3 = stops[i]
				var handoff := _act(age, 0.35)
				_elements[i].position = Motion.arc(Vector3(0.49, 1.08, 0.14), goal, 0.18, handoff)
				_elements[i].rotation.z = (1.0 - handoff) * -0.48 + Motion.wobble(age, 6.0, 11.0) * 0.07
				_elements[i].visible = age >= -0.37
				if age >= -0.37:
					active = i
			_hand(other, "r", _elements[active].position + Vector3(0.07, 0.08, 0))
			_hand(lead, "l", _elements[active].position + Vector3(-0.045, 0.05, 0.018))
			lead.tilt_head(0.24, 0.15)
		"bottle_water", "bottle_empty":
			lead.sit_on_floor(0.23, 0.06)
			_prop.position = Motion.arc(Vector3(-0.23, 0.58, 0.29), Vector3(-0.33, 0.73, 0.42), 0.09, travel)
			_prop.rotation.z = -(0.12 + travel * 0.32) if _beat == "bottle_water" else -0.08 - settle * 0.09
			_hand(lead, "r", _prop.position + Vector3(0.02, 0.07, 0.02))
			lead.tilt_head(0.08, -travel * 0.25)
		"paint_label":
			_prop.position = Vector3(lerpf(0.20, 0.0, travel), lerpf(0.90, 0.62, travel), lerpf(0.73, 0.499, travel))
			_prop.rotation.z = (1.0 - travel) * 0.23
			_hand(lead, "l", _prop.position + Vector3(lerpf(0.12, -0.013, settle), 0.027, 0.04))
			lead.tilt_head(0.31, 0.12)
		"fake_map":
			_prop.position = Vector3(lerpf(-0.12, 0.11, travel), DESK + 0.045, 0.37 + 0.015 * sin(travel * 14))
			_prop.rotation.z = -0.41
			_hand(lead, "l", _prop.position + Vector3(0.025, 0.067, -0.01))
			_detail.position = Vector3(0, DESK + 0.021, 0.235 + settle * 0.06)
			_detail.rotation.x = -sin(settle * PI) * 1.72
			lead.tilt_head(0.44, 0.14)
		"unpaid_bill":
			_prop.position = Motion.arc(Vector3(0.23, DESK + 0.16, 0.24), Vector3(0, DESK + 0.025, 0.41), 0.08, travel)
			_prop.rotation.y = lerpf(0.35, -0.12, travel)
			_prop.rotation.x = (1.0 - travel) * 0.37
			_hand(lead, "l", _prop.position + Vector3(0.14, 0.025, -0.04) + Vector3(0.03, 0.1, -0.18) * settle)
		"delay_board":
			var close := Motion.smooth(Motion.seg(t, float(p["start"]) + 0.32, float(p["end"]) - 0.12))
			_prop.position.x = -2.21 + close * 2.14
			_lamp.light_energy = 1.3 * (1.0 - close) + 0.12
			_crate["lid"].rotation.x = -0.75 * (1.0 - 0.23 * close)
			_move_actor(lead, Vector3(0, 0.19, -0.24))
			lead.sit_on_floor(0.25, 0.19, 0.10)
			lead.tilt_head(0.20 + 0.11 * close, -0.10)
		"hold_open", "hold_pee", "hold_can", "hold_tilt", "hold_dive", "hold_orphan_can", "paris_find", "paris_fist":
			_air_travel(lead, other, dt, travel, settle)
		"bombay_calm", "bombay_flash", "shush_lips", "strip_clothes":
			_in_crate(lead, dt, travel, settle)
		"perth_dump", "perth_voices", "perth_cut", "perth_hitch":
			_perth(ctx, lead, dt, travel, settle)
		"adelaide_hug", "mum_press", "reg_wince":
			_adelaide(ctx, lead, other, dt, travel, settle)
		"john_phone", "john_call", "loop_crate":
			_call(lead, dt, travel, settle)
	return {}


func _air_travel(lead, other, dt: float, travel: float, settle: float) -> void:
	var hinge: Node3D
	if not _crate.is_empty():
		hinge = _crate["lid"]
	match _beat:
		"hold_open":
			var rise := _act(dt, 0.61)
			hinge.rotation.x = -1.37 * rise - 0.07 * Motion.wobble(dt, 5.0, 8.0)
			_move_actor(lead, Vector3(0.11 + rise * 0.54, lerpf(-0.56, -0.02, rise), 0.01 - 0.25 * rise))
			_hand(lead, "r", _root.to_local(hinge.to_global(Vector3(0.43, 0.01, 0.67))))
			_hand(lead, "l", Vector3(0.70, 0.79, 0.15))
			lead.tilt_head(-0.12 * (1.0 - rise), 0.25)
		"hold_pee":
			lead.rotation.y = 2.49
			_prop.position = Vector3(0.25, 0.48 - settle * 0.039, -0.13)
			_hand(lead, "l", _prop.position + Vector3(-0.049, 0.12, 0.02))
			lead.tilt_head(0.24 - 0.18 * settle, -0.20)
		"hold_can":
			_prop.position = Motion.arc(Vector3(0.26, 1.09, -0.04), CAN_AT, 0.058, travel)
			_prop.rotation.z = Motion.wobble(dt, 6.0, 12.0) * 0.065
			_hand(lead, "l", _prop.position + Vector3(0.05 + 0.07 * settle, 0.105 + 0.08 * settle, -0.01 - settle * 0.18))
			lead.tilt_head(0.34, 0.18)
		"hold_tilt":
			_extra.rotation.z = sin(travel * PI / 2) * 0.24 + Motion.wobble(dt, 2.8, 3.6) * 0.12
			_prop.rotation.z = -0.21 * travel
			_hand(lead, "r", Vector3(-0.46, 1.21, -0.21))
			lead.tilt_head(-0.13 * settle, -0.43)
		"hold_dive":
			var dive := Motion.in_cubic(Motion.seg(dt, -0.48, 0))
			hinge.rotation.x = lerpf(-1.49, 0, dive)
			_move_actor(lead, Vector3(0.59 * (1.0 - dive), -0.64 * dive, -0.08 + 0.11 * dive))
			_hand(lead, "r", _root.to_local(hinge.to_global(Vector3(0.29, 0.014, 0.59))))
			lead.tilt_head(0.41 * dive, -0.19)
			lead.visible = dt < -0.018
			_extra.rotation.z = 0.26 + 0.08 * sin(dt * 3.4)
		"hold_orphan_can":
			var wobble := Motion.wobble(dt, 5.0, 5.5)
			_prop.position = CAN_AT + Vector3(-0.36 * travel, 0.015 * absf(wobble), 0.03 * travel)
			_prop.rotation.z = 0.22 * sin(travel * PI) + 0.24 * wobble
			_extra.rotation.z = 0.21 + 0.14 * sin(dt * 4.12)
		"paris_find":
			_prop.position = Motion.arc(CAN_AT, Vector3(0.26, 1.12, -0.04), 0.07, travel)
			_prop.rotation.z = 0.17 * settle
			_hand(lead, "l", _prop.position + Vector3(0.057, 0.07, 0.018))
			other.tilt_head(-0.15 * settle, -0.29)
			lead.tilt_head(0.16, 0.30)
		"paris_fist":
			_prop.position = CAN_AT + Vector3(0.28, 0, -0.03)
			_hand(lead, "l", Vector3(0.14 * (1.0 - travel), 0.85 + (1.0 - travel) * 0.25, 0.18))
			lead.tilt_head(travel * 0.31, 0.39 * settle)


func _in_crate(lead, dt: float, travel: float, settle: float) -> void:
	lead.sit_on_floor(0.29, 0.04, 0.09 + 0.06 * sin(dt * 2.5))
	var chest := Vector3(-0.36, 0.65, 0.02)
	_extra.rotation.x = 0.12 * sin(dt * 4.4)
	match _beat:
		"bombay_calm":
			_lamp.light_energy = 0.10
			_hand(lead, "r", chest + Vector3(0.075, -0.08, 0.08) * settle)
			lead.tilt_head(0.12, -0.11)
		"bombay_flash":
			_lamp.light_energy = 0.10 if dt < 0 else 2.9 - 1.6 * settle
			_hand(lead, "r", chest + Vector3(0.14, -0.10, 0.05) * (1.0 - travel))
			lead.tilt_head(-0.24 * settle, -0.21)
		"shush_lips":
			_lamp.light_energy = 0.45 + 0.20 * sin(dt * 4.0)
			var head: Vector3 = _root.to_local(lead.bone_world("Head"))
			_hand(lead, "r", chest.lerp(head + Vector3(-0.10, -0.14, 0.21), travel))
			lead.tilt_head(0.18, 0.16)
		"strip_clothes":
			_lamp.light_energy = 0.47
			var fall := Motion.in_cubic(Motion.seg(dt, 0, 0.42))
			_prop.position = Motion.arc(Vector3(-0.28, 0.69, 0.44), Vector3(0.22, 0.075, 0.61), 0.13, fall)
			_prop.rotation.z = -0.23 - fall * 0.43
			_hand(lead, "r", Vector3(-0.29, 0.69, 0.35) + Vector3(0.11, -0.19, -0.12) * settle)
			lead.tilt_head(0.33 * settle, -0.06)


func _perth(ctx: Dictionary, lead, dt: float, travel: float, settle: float) -> void:
	match _beat:
		"perth_dump":
			var drop := Motion.in_cubic(Motion.seg(dt, -0.43, 0))
			_crate["root"].position.y = 0.44 * (1.0 - drop) + absf(Motion.wobble(dt, 5.6, 9.0)) * 0.025
			_crate["root"].rotation.z = -0.12 * (1.0 - drop)
			_hand(lead, "r", Vector3(-0.48, _crate["root"].position.y + 0.75 + settle * 0.18, 0.20))
			_hand(lead, "l", Vector3(0.48, _crate["root"].position.y + 0.75 + settle * 0.18, 0.20))
		"perth_voices":
			var shut := _act(dt, 0.64)
			_extra.position.x = lerpf(0.98, -1.76, shut)
			for i in 2:
				var walker = _actor(ctx, "walk%d" % i)
				_move_actor(walker, Vector3(-0.43 + 0.9 * i, 0, -1.40 - i * 0.34 - shut * 3.1))
				walker.visible = dt < -0.09
		"perth_cut":
			_move_actor(lead, Vector3(0, 0.15, -0.18))
			lead.sit_on_floor(0.24, 0.07)
			_extra.position.x = -1.76
			_crate["lid"].rotation.x = -0.07 - settle * 1.02
			_prop.position = Vector3(-0.27 + 0.032 * sin(dt * 29) * (1.0 - travel), 0.79 + settle * 0.15, 0.37 - settle * 0.24)
			_prop.rotation.z = -1.15 + settle * 0.39
			_hand(lead, "r", _prop.position)
			_hand(lead, "l", _root.to_local(_crate["lid"].to_global(Vector3(0.27, 0.035, 0.69))))
			lead.tilt_head(0.13 - 0.31 * settle, -0.09)
		"perth_hitch":
			var arrive := Motion.in_out(Motion.seg(dt, -0.76, 0.02))
			if _prop != null:
				_prop.position = Vector3(lerpf(8.0, -0.34, arrive), 0, -3.50)
			_hand(lead, "l", Vector3(0.26 + travel * 0.33, 0.78 + travel * 0.28, -0.08))
			lead.tilt_head(-0.12, 0.47 * travel - 0.14 * settle)


func _adelaide(ctx: Dictionary, lead, other, dt: float, travel: float, settle: float) -> void:
	if _beat == "mum_press":
		_prop.rotation.y = -1.51 * _act(dt, 0.62)
		_hand(lead, "l", _root.to_local(_prop.to_global(Vector3(1.05, 0.94, 0.04))))
		for i in _elements.size():
			var reporter = _actor(ctx, "press%d" % i)
			var aim := _root.to_local(reporter.global_position)
			var lift := _act(dt + 0.07 - i * 0.033, 0.34)
			var front := Vector3(0, 0, -0.31)
			_elements[i].position = aim + front + Vector3(0.08 * sin(i), 0.91 + lift * 0.22, 0)
			_elements[i].rotation.y = PI
			_hand(reporter, "l", _elements[i].position + Vector3(-0.09, -0.02, 0.014))
			_hand(reporter, "r", _elements[i].position + Vector3(0.09, -0.02, 0.014))
			_lights[i].position = _elements[i].position + Vector3(0.1, 0.20, -0.15)
			var lag := dt - (i % 3) * 0.11
			_lights[i].light_energy = 2.2 * sin(lag * PI / 0.078) if lag > 0 and lag < 0.078 else 0.0
	else:
		_prop.rotation.y = -1.48
		if _beat == "adelaide_hug":
			var close := _act(dt, 0.52)
			_move_actor(lead, Vector3(-0.13, -0.15 * close, -0.22))
			_move_actor(other, Vector3(0.49 - close * 0.36, 0, 0.18 - close * 0.07))
			other.rotation.y = -0.66 * close
			_hand(lead, "l", Vector3(0.29, 0.83 - close * 0.19, 0.09))
			_hand(lead, "r", Vector3(-0.27 + close * 0.25, 0.86 - close * 0.18, 0.44))
			_hand(other, "r", Vector3(0.22 - close * 0.27, 0.65, 0.07))
			lead.tilt_head(0.27 * travel, 0.43)
			for i in _elements.size():
				_elements[i].rotation.x = 0.22 * sin(dt * 3.0 + i * 0.4)
		else:
			_move_actor(lead, Vector3(0.23, -0.04, -0.41 + travel * 0.30))
			lead.tilt_head(0.12 * settle, -0.36 * travel)
			other.tilt_head(-0.11, 0.24 * settle)


func _call(lead, dt: float, travel: float, settle: float) -> void:
	var receiver: Node3D = _phone["receiver"]
	var cradle := Vector3(0.16, DESK + 0.19, 0.288)
	var ear := Vector3(0.29, 1.26, -0.13)
	if _beat == "john_phone":
		_prop.position.y = DESK + 0.031 + (1 - travel) * 0.17
		_hand(lead, "r", _prop.position + Vector3(-0.047, 0.027, -0.015) * (1 - settle))
		lead.tilt_head(0.47, 0.13)
	else:
		var lift := travel if _beat == "john_call" else 1.0 - travel
		receiver.position = Motion.arc(cradle, ear, 0.12, lift)
		receiver.rotation.z = -1.09 * lift
		receiver.rotation.y = 0.23 * lift
		_hand(lead, "l", receiver.position + Vector3(0.02, 0.024, 0.01) + Vector3(0.02, 0.12, -0.02) * settle * (1.0 - lift))
		var dial: Node3D = _phone["dial"]
		dial.rotation.y = -0.72 * sin(lift * PI)
		lead.tilt_head(0.35 - lift * 0.31, 0.18)
