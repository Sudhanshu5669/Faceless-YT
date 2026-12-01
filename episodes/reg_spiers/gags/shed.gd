## Heathrow 1964 Export Cargo Shed + Rainy Apron (shots: h_stamp, h_shut).
## Local frame: shed interior z -4.5..+4.0, open bay doors at z -4.5 looking out onto the floodlit wet apron
## (z -5..-80) where the 1964 twin-prop cargo airliner waits at (-3.2, 0, -25.0).
## Hero crate starts on the roller bed at (0, 0.14, 0.25) and rolls out toward -z on `roll`.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const STAMP_PHASES := [["wind", 0.24], ["slam", 0.10], ["recoil", 0.14], ["settle", 0.40]]

var C
var _p := {}
var _crate: Dictionary = {}
var _crate_node: Node3D
var _stamp: Node3D
var _dust: Array = []
var _plane: Dictionary = {}
var _beacons: Array = []


func _t(key: String, fallback: float = 1e9) -> float:
	return float(_p.get(key, fallback))


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "shed"))

	# Floors: interior concrete + wet dark exterior tarmac
	var conc = C.tex(C.DM, "concrete_floor_worn_001", 0.22, Color(0.55, 0.56, 0.58))
	var tarmac = C.tex(C.DM, "concrete_floor_worn_001", 0.10, Color(0.28, 0.30, 0.34))
	tarmac.roughness = 0.28
	tarmac.metallic_specular = 0.85
	Kit.box(root, Vector3(14.0, 0.2, 10.0), Vector3(0, -0.1, 0.5), conc)
	Kit.box(root, Vector3(140.0, 0.2, 110.0), Vector3(0, -0.11, -59.5), tarmac)

	# Warehouse walls (open loading door at z = -4.5, width 5.2 m, height 4.4 m)
	var iron = C.tex(C.BG, "corrugated_iron_02", 0.28, Color(0.45, 0.48, 0.52))
	var brick = C.tex(C.BG, "plastered_wall_04", 0.3, Color(0.44, 0.40, 0.38))
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.3, 6.0, 10.0), Vector3(sx * 6.5, 3.0, 0.5), iron)
		Kit.box(root, Vector3(4.0, 6.0, 0.35), Vector3(sx * 4.6, 3.0, -4.5), brick)
	Kit.box(root, Vector3(13.2, 1.6, 0.35), Vector3(0, 5.2, -4.5), iron)
	Kit.box(root, Vector3(13.2, 0.25, 10.0), Vector3(0, 6.0, 0.5), iron)
	# Roll-up steel shutter rolled at top of doorway
	Kit.cyl(root, 0.24, 0.24, 5.4, Vector3(0, 4.35, -4.45), Kit.mat("#383e44", 0.45, 0.6), 16, Vector3(0, 0, PI * 0.5))
	# Painted cargo shed header sign (placed high at y 3.85 so clear of lower-third captions)
	Kit.box(root, Vector3(4.2, 0.52, 0.1), Vector3(0, 3.85, -4.25), Kit.mat("#192c46", 0.6))
	Kit.text(root, "HEATHROW EXPORT CARGO", 0.24, "#ece6d4", Vector3(0, 3.85, -4.18), Vector3.ZERO)

	# Roller conveyor track leading from crate spot out through the bay door onto the apron
	var rail := Kit.mat("#484e54", 0.4, 0.75)
	var roller_m := Kit.mat("#7a828a", 0.35, 0.85)
	for sx: float in [-0.46, 0.46]:
		Kit.box(root, Vector3(0.06, 0.08, 11.0), Vector3(sx, 0.10, -4.8), rail)
	for k in 30:
		Kit.cyl(root, 0.036, 0.036, 0.86, Vector3(0, 0.115, 0.65 - k * 0.36), roller_m, 12, Vector3(0, 0, PI * 0.5))

	# Background cargo stacks inside shed for depth & framing
	var stack_wood = C.tex(C.BG, "weathered_brown_planks", 1.3, Color(0.72, 0.56, 0.38))
	for c: Array in [[-2.6, 0.0, -1.6, 1.1, 0.9, 1.0, 0.15], [-2.5, 0.9, -1.5, 0.85, 0.65, 0.8, -0.2],
			[2.5, 0.0, -1.8, 1.2, 1.0, 0.9, -0.18], [2.4, 1.0, -1.7, 0.75, 0.6, 0.75, 0.25],
			[-3.4, 0.0, 0.4, 1.0, 1.1, 0.9, 0.08], [3.2, 0.0, 0.6, 0.95, 0.85, 0.95, -0.1]]:
		Kit.box(root, Vector3(c[3], c[4], c[5]), Vector3(c[0], float(c[1]) + float(c[4]) * 0.5, c[2]), stack_wood, Vector3(0, c[6], 0))

	# Hanging industrial tungsten lamps inside shed + pools
	for lx: float in [-2.0, 2.0]:
		var lp := Vector3(lx, 3.6, -1.2)
		Kit.rod(root, Vector3(lx, 6.0, -1.2), lp, 0.015, Kit.mat("#1c1e22", 0.5), 6)
		Kit.cyl(root, 0.12, 0.36, 0.22, lp, Kit.mat("#28382c", 0.4, 0.5), 16)
		Kit.ball(root, 0.09, lp - Vector3(0, 0.08, 0), Kit.lit("#ffe6b0", 7.0), 10)
		C.halo(root, lp - Vector3(0, 0.12, 0), 2.8, Color(0.42, 0.30, 0.14))
	# Key & rim lights inside shed (keep face lights controlled so white toon head keeps shading!)
	Kit.spot(root, Vector3(-1.4, 3.2, 1.8), Vector3(0.0, 0.95, -0.2), "#ffdca8", 2.2, 7.0, 32.0, true, 1.1)
	Kit.spot(root, Vector3(2.2, 3.5, -3.2), Vector3(0.0, 1.0, -0.4), "#6e9cff", 3.6, 8.0, 34.0, false, 1.2)

	# Exterior rainy apron: floodlight masts, distant hangars, yellow taxi stripes, parked 1964 airliner
	for sx: float in [-12.0, 12.0]:
		Kit.box(root, Vector3(0.3, 0.015, 70.0), Vector3(sx, 0.008, -38.0), Kit.mat("#c89818", 0.7))
	for m: Array in [[-14.0, -14.0], [11.0, -18.0]]:
		var base := Vector3(m[0], 0, m[1])
		Kit.rod(root, base, base + Vector3(0, 14.0, 0), 0.18, Kit.mat("#3e444a", 0.5, 0.6), 8)
		Kit.ball(root, 0.22, base + Vector3(0, 14.2, 0), Kit.lit("#ffe9be", 12.0), 8)
		C.halo(root, base + Vector3(0, 14.2, 0), 7.5, Color(0.4, 0.34, 0.22))
		Kit.spot(root, base + Vector3(0, 13.8, 0), Vector3(-2.5, 0.2, -23.0), "#ffe2b0", 9.0, 50.0, 38.0, false, 1.8)
	var hangar_m = C.tex(C.BG, "corrugated_iron_02", 0.18, Color(0.36, 0.40, 0.46))
	Kit.box(root, Vector3(28, 10, 14), Vector3(22.0, 5.0, -52.0), hangar_m, Vector3(0, -0.3, 0))
	Kit.box(root, Vector3(24, 9, 12), Vector3(-26.0, 4.5, -56.0), hangar_m, Vector3(0, 0.25, 0))

	_plane = C.cargo_plane(root, {"skin": "#bcc2c6", "stripe": "#1e4278"})
	_plane["root"].position = Vector3(-1.8, 0.0, -17.5)
	_plane["root"].rotation.y = -0.55
	Kit.spot(root, Vector3(4.0, 7.5, -9.0), Vector3(-1.8, 2.5, -17.5), "#ffe8be", 14.0, 26.0, 40.0, false, 1.5)
	Kit.spot(root, Vector3(2.5, 5.2, -3.5), Vector3(-0.4, 0.6, -6.2), "#ffd898", 7.0, 12.0, 38.0, false, 1.2)
	# Fine exterior rain streaks outside the bay door (z < -6, never near the camera lens)
	var rain_m := Kit.mat("#8ca8d8", 0.2)
	rain_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_m.albedo_color = Color(0.65, 0.78, 0.96, 0.28)
	for k in 55:
		var rx: float = (float(C.h(k, 31)) - 0.5) * 14.0
		var ry: float = 0.5 + float(C.h(k, 32)) * 6.5
		var rz: float = -6.2 - float(C.h(k, 33)) * 15.0
		var st := Kit.box(root, Vector3(0.012, 0.65 + float(C.h(k, 34)) * 0.5, 0.012), Vector3(rx, ry, rz), rain_m, Vector3(0.0, 0.0, 0.08))
		st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Hero 5-ft wooden crate + rubber stamp + subtle dust puffs
	_crate_node = C.node(root, Vector3(0.0, 0.14, 0.25))
	_crate = C.spiers_crate(_crate_node, {"arrows": true, "stamped": false})
	_stamp = C.rubber_stamp(root)
	var dust_m := Kit.mat("#c8bca8", 1.0)
	for k in 8:
		var dm := dust_m.duplicate() as StandardMaterial3D
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.albedo_color = Color(0.78, 0.72, 0.62, 0.32)
		var puff := Kit.ball(root, 0.042, Vector3.ZERO, dm, 8)
		puff.visible = false
		_dust.append(puff)

	return root


func pose(node: Node3D, _g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	C.fly(_plane, t, 19.0)

	var t_hit := _t("stamp_hit", 1e9)
	var t_open := _t("lid_open", 1e9)
	var t_shut := _t("lid_shut", 1e9)
	var t_roll := _t("roll_start", 1e9)
	var stamped := t >= t_hit and t < t_open

	# --- Crate position, lid angle, squash ---
	var crate_z := 0.25
	var crate_y := 0.14
	var crate_yaw := 0.0
	var sq := Vector3.ONE
	if t >= t_hit and t < t_open:
		sq = Motion.squash(Motion.impact(t - t_hit, 0.22))
	if t >= t_shut:
		sq = Motion.squash(Motion.impact(t - t_shut, 0.26))
	if t >= t_roll:
		var u := clampf((t - t_roll) / 0.82, 0.0, 1.0)
		var k := Motion.in_cubic(u)
		crate_z = lerpf(0.25, -5.0, k)
		crate_yaw = lerpf(0.0, 0.12, k)
		crate_y = 0.14 if crate_z > -4.6 else maxf(0.08, 0.14 - (absf(crate_z) - 4.6) * 0.04)

	_crate_node.position = Vector3(0.0, crate_y, crate_z)
	_crate_node.visible = t < _t("hook_end")
	_crate_node.rotation.y = crate_yaw
	_crate["root"].scale = sq

	var lid_x := 0.0
	if t >= t_open and t < t_shut:
		var u_shut := clampf((t - (t_shut - 0.16)) / 0.16, 0.0, 1.0)
		lid_x = lerpf(-1.62, 0.0, Motion.in_cubic(u_shut))
	elif t >= t_shut:
		lid_x = 0.0
	_crate["lid"].rotation.x = lid_x
	_crate["stamp"].visible = t >= t_hit

	# --- Stamp + Reg hand IK in h_stamp ---
	var reg1 = ctx["actor"].call(String(_p.get("reg1", ""))) if ctx.has("actor") else null
	var show_stamp: bool = (reg1 != null and reg1.visible and t < t_open)
	_stamp.visible = show_stamp
	if show_stamp:
		var t0 := t_hit - 0.34
		var ph := Motion.phase(t, t0, STAMP_PHASES)
		var rest_pos := Vector3(-0.36, 1.04, 0.16)
		var high_pos := Vector3(-0.42, 1.24, 0.14)
		var hit_pos := Vector3(0.0, 0.96, 0.28)
		var lift_pos := Vector3(-0.44, 1.14, 0.14)
		var spos := rest_pos
		var srot := Vector3(-0.2, 0.0, 0.15)
		match ph["name"]:
			"wind":
				var k := Motion.out_cubic(ph["k"])
				spos = rest_pos.lerp(high_pos, k)
				srot = Vector3(lerpf(-0.2, -0.45, k), 0.0, lerpf(0.15, 0.25, k))
			"slam":
				var k := Motion.in_cubic(ph["k"])
				spos = high_pos.lerp(hit_pos, k)
				srot = Vector3(lerpf(-0.45, 0.0, k), 0.0, lerpf(0.25, 0.0, k))
			"recoil":
				var k := Motion.out_cubic(ph["k"])
				spos = hit_pos.lerp(lift_pos, k)
				srot = Vector3(0.0, 0.0, lerpf(0.0, 0.2, k))
			"settle":
				spos = lift_pos
				srot = Vector3(0.0, 0.0, 0.2)
		_stamp.position = spos
		_stamp.rotation = srot
		var handle_world: Vector3 = gt * (spos + Vector3(0, 0.20, 0))
		reg1.aim_hand("r", handle_world, 1.0)
		if t >= t_hit:
			reg1.tilt_head(0.14, 0.0)
		else:
			reg1.tilt_head(-0.08, 0.0)

	# --- Dust puffs on stamp hit and lid slam ---
	var puff_t := t_hit if t < t_open else t_shut
	var dt := t - puff_t
	for i in _dust.size():
		var puff: MeshInstance3D = _dust[i]
		if dt >= 0.0 and dt < 0.42:
			puff.visible = true
			var u := dt / 0.42
			var ang := float(i) * TAU / float(_dust.size())
			var rad := 0.22 + 0.34 * Motion.out_cubic(u)
			puff.position = Vector3(cos(ang) * rad, 0.98 + 0.08 * sin(u * PI), 0.26 + sin(ang) * rad * 0.55)
			puff.scale = Vector3(1.1, 0.5, 1.1) * (0.5 + 1.1 * u) * (1.0 - 0.5 * u)
			var m := puff.material_override as StandardMaterial3D
			m.albedo_color.a = 0.34 * (1.0 - u)
		else:
			puff.visible = false

	# --- Reg inside crate in h_shut ---
	var reg2 = ctx["actor"].call(String(_p.get("reg2", ""))) if ctx.has("actor") else null
	if reg2 != null and reg2.visible:
		reg2.sit_on_floor(0.26, 0.16)
		var duck := clampf((t - (t_shut - 0.16)) / 0.14, 0.0, 1.0) if t >= t_shut - 0.16 else 0.0
		if duck > 0.0:
			reg2.position.y -= 0.18 * duck
		reg2.visible = t < t_shut + 0.03
		if reg2.visible:
			var lid_front: Vector3 = gt * Vector3(0.0, 0.92 + sin(-lid_x) * 0.78, -0.20 + cos(lid_x) * 0.90)
			reg2.aim_hand("r", lid_front + Vector3(-0.22, 0, 0), 1.0)
			reg2.aim_hand("l", lid_front + Vector3(0.22, 0, 0), 1.0)
			reg2.tilt_head(-0.28, 0.0)

	return {"crate": gt * (_crate_node.position + Vector3(0, 0.45, 0)),
		"plane": gt * _plane["root"].position}
