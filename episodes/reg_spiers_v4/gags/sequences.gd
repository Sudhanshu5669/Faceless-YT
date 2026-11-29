## Shared physical actions and camera paths for the Reg Spiers re-edit.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")
const DESK := 0.804
const OTHER_ROOM := Vector3(16, 0, 0)
const CAN_ON_LID := Vector3(0.18, 0.826, 0.17)

var S = load(Paths.repo_path("episodes/reg_spiers_v4/gags/stage.gd")).new()
var C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
var P = load(Paths.repo_path("episodes/reg_spiers/gags/props.gd")).new()
var root: Node3D
var beat: String
var timings: Dictionary
var things := {}
var crate: Dictionary
var plane: Dictionary


func build(g: Dictionary) -> Node3D:
	root = Node3D.new()
	timings = g["params"]
	beat = timings["sequence"]
	var place: String = timings["place"]
	match place:
		"shed": plane = S.shed(root)
		"bombay": plane = S.apron(root)
		"crate_in": things["room"] = S.inside(root)
		_: S.scene(root, place)
	match beat:
		"birthday":
			P.desk(root)
			things["wallet"] = P.node(root, Vector3(0, DESK + 0.030, 0.33))
			var leather := Kit.mat("#5e3927", 0.81)
			Kit.slab(things.wallet, Vector3(0.26, 0.026, 0.28), 0.012, Vector3.ZERO, leather)
			P.portrait(things.wallet, Vector3(0, 0.022, 0))
			things["flap"] = P.node(things.wallet, Vector3(-0.13, 0.044, 0))
			Kit.slab(things.flap, Vector3(0.26, 0.022, 0.28), 0.009, Vector3(0.13, 0, 0), leather)
			things["calendar"] = P.calendar(root, Vector3(0.35, DESK + 0.005, 0.15))
			things["calendar"].scale = Vector3.ONE * 0.85
			things["pocket"] = S.fabric(root, "#b0a58a")
		"freight":
			things["cart"] = S.trolley(root)
			crate = S.crate(things.cart.base, V(0, 0.285, -0.065), false)
			things["freight_tag"] = P.paper(crate.root, V(0.07, 0.832, 0.09), "CASH ON DELIVERY")
			things.freight_tag.scale = Vector3.ONE * 1.32
			things["bills"] = _banknotes(root)
			things["mini_plane"] = C.cargo_plane(root, {"skin": "#dad6bd", "stripe": "#925442"})
			things.mini_plane.root.scale = Vector3.ONE * 0.058
			things["crew_cart"] = S.trolley(root)
			P.from_catalog("quaternius_fantasy_props/Crate_Wooden", things.crew_cart.base, 0.63)
		"build_box":
			crate = S.crate(root, Vector3.ZERO, false)
			things["hammer"] = P.hammer(root, Vector3.ZERO)
			things["nail"] = Kit.cyl(root, 0.008, 0.008, 0.071, Vector3(-0.38, 0.869, 0.30), Kit.mat("#928371"), 10)
			things["rule"] = _rule()
		"packing":
			crate = S.crate(root, Vector3.ZERO, false)
			crate.lid.rotation.x = -1.26
			things["items"] = [P.can(root, Vector3.ZERO), P.torch(root, Vector3.ZERO),
				S.fabric(root, "#66735a"), P.bottle(root, Vector3.ZERO, true), P.bottle(root, Vector3.ZERO, false)]
		"waybill":
			P.desk(root)
			crate = S.crate(root, Vector3(-0.21, 0, 0.67), false)
			things["waybill"] = P.paper(root, Vector3(0.33, DESK + 0.006, 0.10), "CONSIGNEE")
			things["pencil"] = P.pencil(root, Vector3.ZERO)
		"delay":
			crate = S.crate(root, Vector3(0, 0.19, 0))
			things["door"] = S.door(root, Vector3(1.41, 0, -4.94), 3.3, false)
			things["notice"] = Kit.text(root, "FLIGHT DELAYED", 0.30, "#f2dfb4", Vector3(0, 3.48, -4.91))
		"cargo_hold":
			crate = S.crate(root, Vector3.ZERO)
			things["can"] = P.can(root, CAN_ON_LID)
			things["strap"] = _strap(Vector3(-0.48, 2.58, -0.15), 1.20)
			Kit.rod(root, V(1.42, 1.10, -0.66), V(1.42, 1.10, 1.28), 0.031, Kit.mat("#938e76"))
			things["warning"] = Kit.omni(root, V(0.17, 2.20, -1.24), "#d26b38", 0.05, 4.5, false)
			var step: Node3D = P.node(root, V(0.98, 0, -0.31))
			Kit.slab(step, V(0.47, 0.058, 0.37), 0.012, V(0, 0.26, 0), Kit.mat("#68695d"))
			for x in [-0.19, 0.19]:
				Kit.rod(step, V(x, 0.026, 0), V(x, 0.25, 0), 0.023, Kit.mat("#77786c"))
		"paris":
			crate = S.crate(root, Vector3.ZERO)
			things["can"] = P.can(root, CAN_ON_LID)
			things["slip"] = P.paper(root, Vector3(-0.18, 0.835, 0.24), "LONDON")
		"bombay_flip":
			crate = S.crate(root, Vector3.ZERO)
			things["room"] = S.inside(root, OTHER_ROOM)
			things["torch"] = P.torch(things.room.room, Vector3(-0.39, 0.089, 0.14), true)
		"heat":
			things["bottle"] = P.bottle(root, Vector3.ZERO, true)
			things["strap"] = _strap(Vector3(0.53, 1.34, -0.42), 0.91)
			things["shirt"] = S.fabric(root, "#4b687d")
			things["shade"] = Kit.spot(root, Vector3(0.52, 1.17, 1.22), Vector3(0, 0.55, -0.22), "#ffda9d", 1.6, 3.5, 27, false)
			things["shadow"] = Kit.box(root, V(0.63, 1.44, 0.13), V(-1.9, 0.68, 1.06), Kit.mat("#55493a"))
		"bond_shed":
			crate = S.crate(root, Vector3.ZERO)
			things["door"] = S.door(root, Vector3(0.93, 0, -3.72), 3.59, false)
			things["blue_door"] = Kit.spot(root, V(0.95, 2.5, -3.51), V(-0.11, 0.08, 0.66),
				"#a7d7e4", 6.4, 9.0, 30, true, 1.8)
			things["tool"] = P.pencil(root, Vector3.ZERO)
			Kit.box(things.tool, Vector3(0.010, 0.094, 0.028), Vector3(0, -0.071, 0), Kit.mat("#9a9d98", 0.41, 0.24))
		"home":
			S.scene(root, "adelaide", OTHER_ROOM)
			things["truck"] = P.from_catalog("kenney_cars/truck-flat", root, 1.62)
			things["porch"] = S.door(root, OTHER_ROOM + Vector3(-0.60, 0, -0.21), 1.22, true)
			things.porch.rotation.y = -1.48
			_bunting(OTHER_ROOM)
		"unpaid":
			P.desk(root)
			things["bill"] = P.paper(root, Vector3.ZERO, "UNPAID")
			P.paper(root, Vector3(-0.13, DESK + 0.002, 0.25), "CASH ON DELIVERY")
		"calling":
			_phone_desk(root)
		"press":
			var workshop: Node3D = S.scene(root, "workshop", OTHER_ROOM)
			_phone_desk(workshop)
			things["door"] = S.door(root, Vector3(-0.61, 0, -0.20), 1.22, true)
			Kit.box(root, V(1.19, 0.073, 0.18), V(0, 0.04, -0.20), P.wood("#7b604c"))
			_build_press_cameras()
			things["blank"] = P.paper(workshop, V(-0.26, DESK + 0.012, 0.39), "POST CARD")
			things["calendar"].visible = false
	return root


func _banknotes(parent: Node3D) -> Array[Node3D]:
	var bills: Array[Node3D] = []
	var paper := Kit.mat("#a1ab7a", 0.92)
	var ink := Kit.mat("#667356", 0.94)
	for i in 4:
		var note: Node3D = P.node(parent)
		Kit.box(note, V(0.20, 0.009, 0.11), Vector3.ZERO, paper)
		Kit.box(note, V(0.174, 0.002, 0.087), V(0, 0.006, 0), ink)
		Kit.box(note, V(0.161, 0.002, 0.074), V(0, 0.008, 0), paper)
		Kit.cyl(note, 0.029, 0.029, 0.003, V(0, 0.009, 0), ink, 16)
		Kit.text(note, "£", 0.042, "#e5d9a0", V(0, 0.011, 0), V(-PI / 2, 0, 0))
		bills.append(note)
	return bills


func _rule() -> Node3D:
	var rule: Node3D = P.node(root)
	Kit.box(rule, Vector3(0.073, 1.68, 0.038), Vector3(0, -0.84, 0), P.wood("#c39762"))
	for i in 26:
		Kit.box(rule, Vector3(0.048 if i % 4 == 0 else 0.022, 0.004, 0.004),
			Vector3(-0.012, -i * 0.063, 0.022), Kit.mat("#604533"))
	Kit.box(rule, Vector3(0.24, 0.103, 0.013), Vector3(0.05, -0.045, 0.010), Kit.mat("#ecce8e"))
	Kit.text(rule, "6′ 1″", 0.075, "#52402f", Vector3(0.046, -0.045, 0.019))
	return rule


func _strap(at: Vector3, length: float) -> Node3D:
	var pivot: Node3D = P.node(root, at)
	Kit.box(pivot, Vector3(0.065, length, 0.014), Vector3(0, -length * 0.5, 0), Kit.mat("#aa9062", 0.90))
	Kit.box(pivot, Vector3(0.083, 0.079, 0.022), Vector3(0, -length, 0), Kit.mat("#b3a992", 0.49, 0.18))
	return pivot


func _bunting(at: Vector3) -> void:
	Kit.rod(root, at + Vector3(-1.3, 2.03, -0.09), at + Vector3(1.3, 2.03, -0.09), 0.007, Kit.mat("#bd9c63"))
	for i in 9:
		var color: String = ["#a95c43", "#c2a655", "#708574"][i % 3]
		Kit.box(root, Vector3(0.13, 0.14, 0.012), at + Vector3(-1.19 + i * 0.30, 1.963, -0.08),
			Kit.mat(color), Vector3(0.14 * sin(i), 0, 0.13))


func _phone_desk(parent: Node3D) -> void:
	P.desk(parent)
	things["phone"] = P.phone(parent, Vector3(0.23, DESK, 0.38))
	things["calendar"] = P.calendar(parent, Vector3(-0.26, DESK + 0.003, 0.37))
	things["pencil"] = P.pencil(parent, Vector3.ZERO)


func _build_press_cameras() -> void:
	var cameras: Array[Node3D] = []
	var lights: Array[OmniLight3D] = []
	for i in 5:
		cameras.append(P.camera(root))
		lights.append(Kit.omni(root, Vector3.ZERO, "#ffead2", 0.0, 4.2, false))
	things["cameras"] = cameras
	things["flashes"] = lights


func event(key: String) -> float:
	return float(timings[key])


func u(t: float, a: float, b: float) -> float:
	return Motion.smooth(Motion.seg(t, a, b))


func hand(actor, side: String, target: Vector3, weight: float = 1.0) -> void:
	actor.aim_hand(side, root.to_global(target), weight)


func position(actor, at: Vector3) -> void:
	actor.global_position = root.to_global(at)


func role(ctx: Dictionary, id: String):
	return ctx["actor"].call("%s_%s" % [beat, id])


func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


func camera(t: float, poses: Array) -> Dictionary:
	var a: Array = poses.front()
	var b: Array = poses.back()
	for i in range(1, poses.size()):
		b = poses[i]
		if t < float(b[0]):
			break
		a = b
	var k := u(t, float(a[0]), float(b[0]))
	return {"lens": root.to_global((a[1] as Vector3).lerp(b[1], k)),
		"aim": root.to_global((a[2] as Vector3).lerp(b[2], k))}


func pose(_node: Node3D, _g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var start := event("start")
	var end := event("end")
	if not plane.is_empty():
		C.fly(plane, t, 12.0)
	match beat:
		"birthday": return _birthday(t, start, end, role(ctx, "reg"))
		"freight": return _freight(t, start, end, ctx)
		"build_box": return _workshop(t, start, end, ctx)
		"packing": return _packing(t, start, end, role(ctx, "reg"), role(ctx, "john"))
		"waybill": return _waybill(t, start, end, role(ctx, "john"))
		"delay": return _delay(t, start, end, role(ctx, "reg"))
		"cargo_hold": return _hold(t, start, end, role(ctx, "reg"))
		"paris": return _paris(t, start, end, role(ctx, "lead"), role(ctx, "mate"))
		"bombay_flip": return _bombay(t, start, end, ctx)
		"heat": return _heat(t, start, end, role(ctx, "reg"))
		"bond_shed": return _perth(t, start, end, role(ctx, "porter"), role(ctx, "reg"))
		"home": return _home(t, start, end, ctx)
		"unpaid": return _unpaid(t, start, end, role(ctx, "clerk"))
		"calling": return _calling(t, start, end, role(ctx, "john"))
		"press": return _press(t, start, end, ctx)
	return {}


func _birthday(t: float, start: float, end: float, reg) -> Dictionary:
	var empty := event("empty")
	var photo := event("photo")
	var open := Motion.out_cubic(Motion.seg(t, photo - 0.26, photo + 0.16))
	var turn := u(t, empty - 0.48, empty)
	var release := u(t, photo - 0.67, photo - 0.36)
	var hem := V(-0.21 - turn * 0.18, 0.66 + turn * 0.09, -0.08 + turn * 0.13)
	things.pocket.position = hem + V(-0.041, -0.03, 0.015)
	things.pocket.scale = Vector3.ONE * 0.58
	things.pocket.rotation.z = 0.45 * turn + Motion.wobble(t - empty, 5, 8) * 0.12
	things.pocket.visible = turn > 0.12 and release < 0.8
	things.flap.rotation.z = 2.96 * open
	hand(reg, "r", hem.lerp(V(-0.12 - 0.13 * open, DESK + 0.09 + 0.12 * sin(open * PI), 0.24), release))
	hand(reg, "l", V(0.15, DESK + 0.035, 0.19), open)
	reg.body.rotation.x = 0.06 + 0.12 * turn * (1.0 - open) - 0.08 * open
	reg.tilt_head(0.18 + 0.34 * open, -0.25 * (1.0 - release))
	return camera(t, [[start, V(-1.06, 1.57, 2.48), V(-0.07, 1.02, -0.07)],
		[empty, V(-0.82, 1.35, 1.97), V(-0.16, 0.86, 0.07)],
		[photo - 0.20, V(0.17, 1.74, 1.65), V(0.02, 1.01, 0.17)],
		[photo + 0.23, V(0.35, 1.71, 1.89), V(0.09, 0.91, 0.24)],
		[end, V(0.22, 1.73, 1.66), V(0.10, 0.89, 0.24)]])


func _freight(t: float, start: float, end: float, ctx: Dictionary) -> Dictionary:
	var reg = role(ctx, "reg")
	var weigh := event("weigh")
	var fly := event("fly")
	var stamp := event("stamp")
	var roll := Motion.out_cubic(Motion.seg(t, start - 0.60, fly + 0.45))
	var at := V(0.19 - 0.32 * roll, 0, -2.10 + 2.55 * roll)
	var load: Node3D = things.cart.base
	load.position = at
	load.rotation.y = -0.14 + 0.14 * roll
	for wheel in things.cart.wheels:
		wheel.rotation.x = 22.7 * roll
	position(reg, at + V(0.05, 0, -1.04))
	reg.rotation.y = -0.12 * (1.0 - roll)
	var crane := u(t, fly - 0.11, fly + 0.33)
	reg.body.rotation.x = 0.24 * (1.0 - roll) - 0.13 * crane
	reg.tilt_head(-0.08 - 0.51 * crane + 0.58 * u(t, stamp - 0.30, stamp + 0.1), 0.19 - 0.37 * crane)
	hand(reg, "r", root.to_local(load.to_global(V(-0.27, 0.86, -0.72))), 0.99)
	hand(reg, "l", root.to_local(load.to_global(V(0.29, 0.86, -0.72))), 0.99)
	for i in 10:
		var crew = role(ctx, "crew%d" % i)
		var initial: Vector3 = root.to_local(crew.global_position)
		var direction := 1.0 if i % 2 == 0 else -1.0
		position(crew, initial + V(direction * minf((t - start) * 0.58, 2.0), 0, -0.28 * (t - start)))
		crew.rotation.y = direction * 1.86
	things.crew_cart.base.position = V(-3.7 + (t - start) * 0.70, 0, -2.92)
	things.crew_cart.base.rotation.y = PI / 2
	var plane_time := Motion.seg(t, fly - 0.44, fly + 0.70)
	var model: Node3D = things.mini_plane.root
	model.visible = plane_time > 0.0 and plane_time < 1.0
	model.position = Motion.arc(V(-2.20, 1.58, -0.7), V(2.37, 1.78, -0.21), 0.61, plane_time)
	model.rotation = V(0.12, PI / 2.0, -0.34 + plane_time * 0.48)
	C.fly(things.mini_plane, t, 16.0)
	for i in 4:
		var note: Node3D = things.bills[i]
		var down := Motion.in_cubic(Motion.seg(t, stamp - 0.33 + 0.07 * i, stamp + 0.02 + 0.07 * i))
		note.visible = down > 0.0
		note.position = at + V(-0.34 + 0.18 * i, 1.12 + 0.48 * (1.0 - down) + 0.012 * i,
			0.24 + 0.09 * sin(i * 2.0) - 0.24 * (1.0 - down))
		note.rotation.y = 0.34 - i * 0.19
		note.rotation.z = -0.18 * sin(5.0 * PI * down) * (1.0 - down)
	return camera(t, [[start, V(-1.86, 2.53, 3.12), V(0, 1.18, -3.55)],
		[weigh + 0.24, V(-2.59, 1.35, 1.21), V(-0.05, 1.06, -0.48)],
		[fly - 0.20, V(-2.50, 1.35, 1.43), V(-0.07, 1.15, -0.35)],
		[fly + 0.23, V(-1.31, 1.55, 2.01), V(0.10, 1.69, -0.36)],
		[stamp, V(-0.42, 2.41, 1.88), V(-0.05, 1.15, 0.37)],
		[end, V(-0.18, 2.50, 1.70), V(-0.02, 1.15, 0.40)]])


func _workshop(t: float, start: float, end: float, ctx: Dictionary) -> Dictionary:
	var john = role(ctx, "john")
	var reg = role(ctx, "reg")
	var folded = role(ctx, "folded")
	var hit := event("hammer")
	var measure := event("measure")
	var fold := event("fold")
	var drive := Motion.in_cubic(Motion.seg(t, hit - 0.22, hit))
	var wind := u(t, hit - 0.57, hit - 0.22)
	var return_hammer := u(t, hit, hit + 0.60)
	var hammer: Node3D = things.hammer
	hammer.position = V(-0.51 - 0.12 * wind * (1.0 - drive), 0.96 + 0.41 * wind * (1.0 - drive),
		0.21 + 0.14 * drive).lerp(V(-0.44, 0.843, 0.22), return_hammer)
	hammer.rotation.z = lerpf(0.40, -2.43, drive) + 0.84 * return_hammer
	things.nail.position.y = 0.867 - drive * 0.044
	var lift := u(t, hit + 0.34, measure)
	var lay := u(t, measure + 0.11, fold)
	things.rule.position = V(0.59, 0.81 + lift * 0.79, -0.17).lerp(V(0.56, 0.825, 0.36), lay)
	things.rule.rotation.z = -PI / 2 * lay
	john.body.rotation.z = -0.16 * (wind - drive) + 0.06 * Motion.wobble(t - hit, 4.0, 6.0)
	john.body.rotation.x = 0.12 + 0.18 * drive * (1.0 - return_hammer)
	reg.body.rotation.x = -0.11 * wind * (1.0 - drive)
	if t < hit + 0.45:
		hand(john, "r", hammer.position)
		hammer.global_position = john.bone_world("hand_r") + V(-0.014, 0.0, 0.017)
	else:
		hand(john, "l", things.rule.position + V(-0.14, -0.17, 0.11), 1.0 - lay * 0.45)
	john.tilt_head(0.36 - lift * 0.31 + 0.24 * lay, 0.22)
	var change := fold - 0.46
	reg.visible = t < change
	folded.visible = t >= change
	crate.lid.rotation.x = -1.54 * u(t, measure + 0.17, change + 0.18)
	if folded.visible:
		_folded_actor(folded, 0.13 + 0.12 * u(t, change, fold), -0.125, 0.055)
		hand(folded, "r", V(-0.25, 0.73, 0.27))
		hand(folded, "l", V(0.27, 0.73, 0.26))
	return camera(t, [[start, V(-1.20, 1.20, 2.51), V(-0.24, 0.94, -0.05)],
		[hit + 0.09, V(-0.76, 1.60, 2.05), V(-0.25, 0.90, 0.08)],
		[measure, V(0.78, 1.39, 2.23), V(0.27, 1.19, -0.18)],
		[change - 0.04, V(0.64, 1.79, 2.16), V(0.14, 0.96, 0.02)],
		[fold + 0.13, V(0.35, 2.11, 2.23), V(0.01, 0.78, 0.08)],
		[end, V(0.22, 2.07, 2.00), V(0.03, 0.77, 0.12)]])


func _folded_actor(actor, drop: float, z: float, y: float) -> void:
	position(actor, V(0.07, y, z))
	actor.sit_on_floor(drop, y + 0.035, 0.09)
	var head: Vector3 = root.to_local(actor.anchor_points()[actor.actor_id + ".head"]["pos"])
	actor.global_position += root.global_basis * V(0, 0, minf(0.03, head.z) - head.z)


func _packing(t: float, start: float, end: float, reg, john) -> Dictionary:
	var water := event("water")
	var aside := event("empty")
	_folded_actor(reg, 0.19, -0.14, 0.10)
	var stops := [V(-0.40, 0.65, 0.27), V(-0.12, 0.69, 0.26), V(0.10, 0.65, 0.26),
		V(0.37, 0.59, 0.20), V(0.52, 0.59, 0.20)]
	var active := -1
	for i in 5:
		var dt := t - float(timings["items"][mini(i, 3)]) - (0.08 if i == 4 else 0.0)
		var slide := u(dt, -0.40, 0.0)
		var item: Node3D = things.items[i]
		item.visible = dt >= -0.46
		item.position = Motion.arc(V(-0.46, 1.10, 0.06), stops[i], 0.21, slide)
		item.rotation.z = -0.48 * (1.0 - slide) + Motion.wobble(dt, 7.0, 11.0) * 0.11
		if dt >= -0.40 and dt < 0.03:
			active = i
	if active >= 0:
		john.body.rotation.x = 0.15
		hand(john, "l", things.items[active].position + V(-0.045, 0.07, 0.04))
		hand(reg, "r", things.items[active].position + V(-0.04, 0.05, 0.03), u(t, float(timings.items[mini(active, 3)]) - 0.20, float(timings.items[mini(active, 3)])))
	var lift_water := u(t, water - 0.38, water) * (1.0 - u(t, aside - 0.48, aside - 0.14))
	var lift_empty := u(t, aside - 0.38, aside)
	for index in 2:
		var lift := lift_water if index == 0 else lift_empty
		var bottle: Node3D = things.items[3 + index]
		if lift > 0.0:
			bottle.position = stops[3 + index].lerp(V(0.26, 0.86, 0.28), lift)
			bottle.rotation.z = lift * -0.32
			hand(reg, "l", bottle.position + V(0.040, 0.079, 0.010), lift)
	reg.tilt_head(0.19, -0.07 + 0.29 * lift_empty)
	return camera(t, [[start, V(-0.31, 2.34, 2.55), V(-0.06, 0.81, 0.03)],
		[float(timings.items[1]), V(0.58, 2.18, 2.18), V(0.01, 0.80, 0.10)],
		[water - 0.18, V(0.35, 2.12, 1.91), V(0.10, 0.72, 0.15)],
		[water + 0.10, V(0.50, 1.71, 1.88), V(0.12, 0.88, 0.13)],
		[end, V(0.33, 1.60, 1.85), V(0.11, 0.88, 0.14)]])


func _waybill(t: float, start: float, end: float, john) -> Dictionary:
	var paint := event("paint")
	var fake := event("fake")
	var glue := u(t, paint - 0.49, paint)
	var press := u(t, paint, paint + 0.37)
	crate.label.visible = true
	crate.label.position = V(0.10 + (1.0 - glue) * 0.10, 0.40 + (1.0 - glue) * 0.15, 0.507 + (1.0 - glue) * 0.12)
	crate.label.rotation.z = -0.31 * (1.0 - glue)
	things.pencil.position = V(-0.12 + u(t, paint + 0.48, fake) * 0.47, DESK + 0.061, 0.15)
	things.pencil.rotation.z = -0.45
	var from: Vector3 = root.to_local(crate.label.global_position) + V(0.11 - 0.20 * press, 0.07, 0.035)
	if t < paint + 0.49:
		position(john, V(-0.34, 0, 0.47))
		john.body.rotation.x = 0.15 + 0.13 * press
		hand(john, "l", from)
	else:
		position(john, V(0.12, 0, -0.31))
		hand(john, "l", things.pencil.position + V(0.03, 0.075, 0.0))
	john.tilt_head(0.47, 0.11)
	return camera(t, [[start, V(-0.43, 0.99, 2.61), V(0.08, 0.63, 0.77)],
		[paint + 0.17, V(-0.47, 1.20, 2.10), V(-0.16, 0.59, 0.81)],
		[fake - 0.35, V(0.71, 1.83, 1.66), V(0.30, 0.85, 0.18)],
		[end, V(0.52, 1.98, 1.46), V(0.33, 0.81, 0.12)]])


func _delay(t: float, start: float, end: float, reg) -> Dictionary:
	var delay := event("delay")
	var day := event("day")
	var close := u(t, delay - 0.01, day + 0.25)
	things.door.position.x = lerpf(1.41, -1.65, close)
	plane.root.position.x = -3.8 + 2.9 * (t - start)
	plane.root.rotation.y = 1.14
	things.notice.visible = false   # v4: the departures board (library:display) says it
	crate.lid.rotation.x = -0.27 - 0.31 * u(t, day, end)
	_folded_actor(reg, 0.27, -0.24, 0.23)
	reg.tilt_head(0.07, -0.19)
	return camera(t, [[start, V(1.24, 2.61, 5.35), V(0, 1.59, -2.46)],
		[day + 0.11, V(0.67, 1.36, 3.02), V(0, 1.02, -0.70)],
		[end, V(-0.24, 1.11, 1.93), V(0.05, 0.87, 0.04)]])


func _hold(t: float, start: float, end: float, reg) -> Dictionary:
	var climb := event("climb")
	var relief := event("relief")
	var set_can := event("can")
	var pitch := event("pitch")
	var dive := event("dive")
	var slide := event("slide")
	var opening := u(t, climb - 0.80, climb - 0.40)
	var plant := u(t, climb - 0.71, climb - 0.44)
	var rise := u(t, climb - 0.42, climb + 0.06)
	var cross := Motion.out_cubic(Motion.seg(t, climb + 0.04, climb + 0.43))
	var land := Motion.in_cubic(Motion.seg(t, climb + 0.23, climb + 0.68))
	var leap := u(t, dive - 0.50, dive - 0.23)
	var retreat := u(t, dive - 0.35, dive - 0.10)
	var reopen := u(t, dive - 0.68, dive - 0.40)
	var drop := Motion.in_cubic(Motion.seg(t, dive - 0.19, dive + 0.09))
	var close_after_climb := u(t, climb + 0.50, relief - 0.17)
	crate.lid.rotation.x = -1.64 * maxf(opening * (1.0 - close_after_climb), reopen) * (1.0 - drop)
	var height := (lerpf(-0.64, 0.79, rise) * (1.0 - land)) if retreat <= 0.0 else lerpf(0.79 * leap, -0.69, drop)
	height = maxf(height, 0.79 * leap) if drop == 0.0 and leap > 0.0 else height
	var support := u(t, climb + 0.58, climb + 0.89)
	height += 0.13 * cross * (1.0 - support) * (1.0 - retreat)
	var pos := V(lerpf(0.18, 1.05, cross) * (1.0 - retreat), height, -0.20 + 0.09 * cross)
	position(reg, pos)
	reg.visible = t < dive + 0.035
	reg.rotation.y = 0.14 + u(t, climb + 0.35, relief) * 1.77 * (1.0 - u(t, relief + 0.19, set_can - 0.39))
	var heave := sin(rise * PI) * (1.0 - cross)
	reg.body.rotation.x = 0.20 * plant * (1.0 - cross) + 0.33 * heave + 0.37 * leap * (1.0 - drop)
	reg.body.rotation.z = -0.18 * heave + 0.23 * (1.0 - drop) * retreat
	if t < climb + 0.27 and reg.visible:
		hand(reg, "l", V(0.67, 0.742, -0.07), plant * (1.0 - cross))
		hand(reg, "r", V(0.38, 0.745, 0.41), plant * (1.0 - cross))
		reg.tilt_head(0.14 - 0.34 * rise, 0.31 * plant)
	if t >= climb - 0.21 and t < climb + 0.67:
		var boot := Motion.arc(V(0.49, 0.12, -0.15), V(0.93, 0.29, -0.25), 0.78, cross)
		reg.aim_foot("l", root.to_global(boot), root.global_basis * V(0.39, 0.17, 0.92))
		if cross < 0.62:
			reg.aim_foot("r", root.to_global(V(0.20, 0.10 + 0.57 * rise, -0.24)), root.global_basis * V(-0.33, 0.2, 1.0))
	var place_can := u(t, set_can - 0.48, set_can)
	var carry_can := V(0.99, 0.71 + 0.025 * sin(t * 4), 0.29).lerp(CAN_ON_LID, place_can)
	var tremor := Motion.wobble(t - slide, 5.3, 6.3)
	var can_slide := u(t, slide - 0.07, slide + 0.26)
	things.can.visible = t >= relief - 0.47
	things.can.position = carry_can + V(-0.37 * can_slide, absf(tremor) * 0.013, 0.085 * can_slide)
	things.can.rotation.z = -0.15 * sin(can_slide * PI) + 0.16 * tremor
	if t >= relief - 0.47 and t <= set_can + 0.19:
		hand(reg, "l", carry_can + V(0.04, 0.089, 0.016), 1.0 - u(t, set_can, set_can + 0.19))
	if t >= pitch - 0.25 and t < dive - 0.025:
		var brace := u(t, pitch - 0.25, pitch + 0.12)
		hand(reg, "l", V(1.40, 1.11, 0.11), brace * (1.0 - leap))
		hand(reg, "r", V(0.67, 0.76, 0.10), brace)
		reg.tilt_head(-0.24 + retreat * 0.45, -0.16)
	var flare := u(t, pitch - 0.20, pitch + 0.17) * (1.0 - u(t, dive - 0.12, dive + 0.15))
	things.warning.light_energy = 0.07 + flare * (1.1 + 0.27 * sin(9.0 * t))
	things.strap.rotation.z = u(t, pitch - 0.50, pitch) * 0.40 + 0.09 * Motion.wobble(t - pitch, 3.2, 4.5)
	var view := camera(t, [[start, V(-0.86, 0.99, 3.30), V(0.08, 0.86, -0.37)],
		[climb - 0.34, V(-0.40, 1.39, 2.72), V(0.23, 0.93, -0.04)],
		[climb - 0.02, V(0.47, 1.77, 3.10), V(0.42, 1.18, -0.04)],
		[climb + 0.51, V(0.89, 1.61, 2.90), V(0.67, 1.09, -0.04)],
		[relief, V(0.92, 1.55, 2.92), V(0.67, 1.02, 0.04)],
		[set_can, V(0.65, 1.67, 2.84), V(0.57, 1.02, 0.08)],
		[pitch, V(1.15, 1.20, 2.66), V(0.58, 1.01, -0.18)],
		[dive - 0.30, V(0.55, 2.03, 3.48), V(0.49, 1.31, -0.06)],
		[dive - 0.13, V(0.44, 1.94, 3.27), V(0.34, 1.30, 0.02)],
		[dive, V(0.29, 1.67, 2.48), V(0.20, 1.06, 0.10)],
		[end, V(0.04, 0.97, 1.29), V(-0.18, 0.90, 0.23)]])
	var track := u(t, dive - 0.27, dive - 0.16) * (1.0 - u(t, dive + 0.01, dive + 0.17))
	if track > 0.0:
		var head: Vector3 = root.to_local(reg.anchor_points()["cargo_hold_reg.head"]["pos"])
		var focus: Vector3 = root.to_local(view["aim"])
		focus.x = lerpf(focus.x, head.x, track)
		view["aim"] = root.to_global(focus)
	return view


func _paris(t: float, start: float, end: float, lead, mate) -> Dictionary:
	var find := event("find")
	var blame := event("blame")
	var lift := u(t, find - 0.32, find + 0.20)
	var recoil := Motion.out_cubic(Motion.seg(t, find + 0.08, find + 0.25))
	var point := u(t, blame - 0.38, blame)
	var flinch := recoil * (1.0 - 0.69 * u(t, find + 0.27, find + 0.57))
	things.can.position = Motion.arc(CAN_ON_LID + V(-0.37, 0, 0.085), V(-0.04, 1.05, 0.04), 0.050, lift)
	things.can.position += V(0.25 * flinch, -0.16 * flinch, 0.23 * flinch)
	things.can.rotation.z = 0.31 * flinch
	lead.body.rotation.x = 0.16 * lift - 0.39 * flinch
	lead.body.rotation.z = -0.38 * flinch + 0.08 * point
	mate.body.rotation.x = -0.19 * flinch + 0.15 * point
	hand(lead, "l", things.can.position + V(-0.052, 0.078, 0.035), lift)
	hand(lead, "r", V(-0.18, 0.86, 0.22), point)
	lead.tilt_head(0.27 - 0.42 * recoil, 0.27 * point)
	mate.tilt_head(-0.31 * recoil, -0.26 * lift)
	return camera(t, [[start, V(0.04, 0.97, 1.29), V(-0.18, 0.90, 0.23)],
		[find - 0.35, V(-0.32, 1.19, 2.28), V(-0.07, 1.04, 0.04)],
		[find, V(-0.48, 1.28, 1.88), V(-0.17, 1.05, 0.01)],
		[end, V(0.57, 1.62, 2.36), V(0.05, 0.97, 0.11)]])


func _bombay(t: float, start: float, end: float, ctx: Dictionary) -> Dictionary:
	var reg = role(ctx, "reg")
	var left = role(ctx, "left")
	var right = role(ctx, "right")
	var flash := event("flash")
	var flip := event("flip")
	var hours := event("hours")
	var cut := flash + 0.15
	var light := Motion.out_cubic(Motion.seg(t, flash - 0.03, flash + 0.12))
	var brace := u(t, flip - 1.12, flip - 0.58)
	var turn := lerpf(-0.065 * brace, PI, Motion.in_out(Motion.seg(t, flip - 0.62, flip)))
	things.room.glow.emission_energy_multiplier = 0.13 + light * 4.7
	things.room.sun.light_energy = 0.46 + 2.9 * light
	reg.visible = t < cut
	if reg.visible:
		position(reg, OTHER_ROOM + V(0, 0.07, -0.16))
		reg.sit_on_floor(0.25, 0.06)
		reg.tilt_head(0.12 - 0.27 * light, 0.22)
	left.visible = t >= cut and t < hours + 0.08
	right.visible = t >= cut and t < hours + 0.08
	crate.root.rotation.z = turn
	var pound := Motion.wobble(t - flip, 5.0, 7.8)
	crate.root.position.y = 0.75 * absf(sin(turn)) + 0.827 * maxf(0.0, -cos(turn)) + absf(pound) * 0.052
	crate.root.rotation.z += pound * 0.036
	if left.visible:
		var grip := 1.0 - u(t, flip, flip + 0.25)
		var step := u(t, flip + 0.14, hours + 0.08)
		position(left, V(-0.55 - step * 0.70, 0, -0.48 - step * 1.31))
		position(right, V(0.56 + step * 0.69, 0, -0.39 - step * 1.43))
		left.body.rotation.x = (0.17 + 0.28 * sin(turn)) * grip
		right.body.rotation.x = (0.20 + 0.25 * sin(turn)) * grip
		left.body.rotation.z = -0.19 * brace * grip
		right.body.rotation.z = 0.15 * brace * grip
		hand(left, "l", root.to_local(crate.root.to_global(V(-0.55, 0.69, -0.21))), grip)
		hand(right, "r", root.to_local(crate.root.to_global(V(0.53, 0.72, -0.22))), grip)
		left.tilt_head(0.16 + 0.18 * sin(turn), 0.29)
		right.tilt_head(0.19 + 0.14 * sin(turn), -0.27)
	if t < cut:
		return camera(t, [[start, OTHER_ROOM + V(0.15, 0.7, 1.63), OTHER_ROOM + V(0, 0.63, -0.05)],
			[flash - 0.04, OTHER_ROOM + V(0.09, 0.70, 1.42), OTHER_ROOM + V(-0.04, 0.66, -0.14)],
			[cut, OTHER_ROOM + V(-0.10, 0.60, 0.93), OTHER_ROOM + V(-0.22, 0.68, -0.31)]])
	return camera(t, [[cut, V(-0.96, 1.07, 2.72), V(0, 0.88, -0.25)],
		[flip - 0.32, V(-0.45, 0.94, 2.83), V(0.02, 0.93, -0.04)],
		[flip + 0.09, V(0.60, 1.27, 3.15), V(0.03, 0.99, -0.08)],
		[hours, V(1.03, 2.08, 3.80), V(0.02, 0.88, -0.31)],
		[end, V(2.40, 3.52, 6.40), V(0.09, 1.18, -1.54)]])


func _heat(t: float, start: float, end: float, reg) -> Dictionary:
	var gravity := event("gravity")
	var shush := event("shush")
	var cloth := event("cloth")
	var fall := Motion.in_cubic(Motion.seg(t, gravity - 0.61, gravity))
	var wobble := Motion.wobble(t - gravity, 7.0, 7.4)
	things.bottle.position = V(0.37 + 0.10 * fall, lerpf(1.03, 0.11, fall) + absf(wobble) * 0.045, 0.26)
	things.bottle.rotation.z = 0.38 + 1.21 * fall + 0.17 * wobble
	things.strap.rotation.z = 0.18 * sin(t * 5.0) * (1.0 - 0.7 * fall)
	var clamp_mouth := u(t, shush - 0.36, shush)
	var wilt := u(t, cloth + 0.27, end)
	position(reg, V(-0.12, 1.30 - 0.07 * wilt, -0.23))
	reg.sit_on_floor(0.18, 0.06, 0.02)
	reg.rotation.z = PI - 0.08 * wilt
	things.shadow.position.x = lerpf(-1.9, 1.9, Motion.seg(t, shush - 0.46, shush + 0.46))
	reg.body.rotation.x = 0.18 * clamp_mouth * (1.0 - wilt)
	var head: Vector3 = root.to_local(reg.anchor_points()["heat_reg.head"]["pos"])
	hand(reg, "r", V(-0.39, 0.71, 0.01).lerp(head + V(-0.055, 0.07, 0.245), clamp_mouth), clamp_mouth * (1.0 - u(t, cloth, cloth + 0.31)))
	reg.tilt_head(0.18 + 0.18 * wilt, -0.19)
	var drop := Motion.in_cubic(Motion.seg(t, cloth - 0.06, cloth + 0.37))
	things.shirt.visible = t > cloth - 0.16
	things.shirt.position = Motion.arc(V(-0.46, 0.71, -0.07), V(-0.58, 0.07, 0.17), 0.09, drop)
	things.shirt.rotation.z = -0.27 - 0.43 * drop
	things.shade.light_energy = 1.72 - 1.11 * sin(u(t, shush - 0.32, shush + 0.37) * PI)
	return camera(t, [[start, V(0.28, 0.78, 1.76), V(-0.09, 0.64, -0.14)],
		[gravity - 0.46, V(0.34, 0.91, 1.57), V(0.11, 0.67, -0.07)],
		[gravity + 0.10, V(0.31, 0.42, 1.67), V(0.14, 0.48, 0.10)],
		[shush, V(-0.16, 0.61, 1.48), V(-0.09, 0.50, -0.10)],
		[cloth, V(-0.25, 0.69, 1.55), V(-0.13, 0.54, 0.02)],
		[end, V(-0.22, 0.82, 1.58), V(-0.10, 0.54, 0.06)]])


func _perth(t: float, start: float, end: float, porter, reg) -> Dictionary:
	var drop := event("drop")
	var door := event("door")
	var escape := event("escape")
	var land := Motion.in_cubic(Motion.seg(t, drop - 0.43, drop))
	var wobble := Motion.wobble(t - drop, 6.0, 8.0)
	crate.root.position.y = 0.42 * (1.0 - land) + absf(wobble) * 0.035
	crate.root.rotation.z = 0.078 * wobble
	var walk := u(t, drop + 0.22, door)
	position(porter, V(0.08 + 0.72 * walk, 0, -0.50 - 3.0 * walk))
	porter.rotation.y = lerpf(0, PI, u(t, drop, drop + 0.34))
	porter.visible = t < door
	things.door.position.x = lerpf(3.49, 0.0, u(t, door - 0.65, door))
	things.blue_door.light_energy = 6.4 * (1.0 - u(t, door - 0.60, door)) + 0.18
	var crack := u(t, escape - 0.60, escape + 0.02)
	var emerge := u(t, escape - 0.13, escape + 0.29)
	crate.lid.rotation.x = -1.59 * crack
	reg.visible = t > escape - 0.21
	_folded_actor(reg, 0.35, -0.09, 0.14 + 0.20 * emerge)
	things.tool.visible = reg.visible and t < escape + 0.12
	things.tool.position = V(0.25, 0.842 + 0.052 * crack, 0.32)
	var saw := sin(40.0 * (t - escape)) * u(t, escape - 0.46, escape - 0.28) * (1.0 - emerge)
	things.tool.position.x += 0.069 * saw
	things.tool.rotation.z = -0.24 + crack * 0.76 + 0.15 * saw
	if things.tool.visible:
		hand(reg, "l", things.tool.position + V(-0.02, 0.08, -0.015))
	return camera(t, [[start, V(0.94, 0.64, 3.24), V(0.08, 0.86, -0.23)],
		[drop, V(0.68, 0.62, 2.40), V(0.06, 0.77, 0.07)],
		[door, V(0.50, 1.45, 2.59), V(0.14, 0.88, -0.34)],
		[escape, V(0.41, 1.18, 1.86), V(0.09, 0.86, 0.19)],
		[end, V(0.51, 1.47, 1.90), V(0.09, 0.95, 0.04)]])


func _home(t: float, start: float, end: float, ctx: Dictionary) -> Dictionary:
	var thumb = role(ctx, "thumb")
	var reg = role(ctx, "reg")
	var daughter = role(ctx, "daughter")
	var ride := event("ride")
	var change := event("change")
	var hug := event("hug")
	thumb.visible = t < change
	reg.visible = t >= change
	daughter.visible = reg.visible
	if thumb.visible:
		var lift := u(t, ride - 0.52, ride)
		hand(thumb, "l", V(0.54, 0.99, 0.12), lift)
		thumb.tilt_head(-0.12, 0.29 - 0.58 * lift)
		if things.truck != null:
			var drive := Motion.seg(t, ride - 0.81, change)
			things.truck.rotation.y = -PI / 2
			things.truck.position = V(lerpf(5.0, -2.0, drive), 0.05, -2.57)
		return camera(t, [[start, V(0.68, 1.18, 2.03), V(0.03, 0.86, -0.12)],
			[ride - 0.36, V(0.85, 1.29, 2.32), V(0.16, 0.89, -0.27)],
			[change, V(0.94, 1.31, 2.36), V(-0.19, 0.84, -0.21)]])
	var step := u(t, change + 0.06, hug)
	var embrace := u(t, hug - 0.22, hug + 0.25)
	things.porch.rotation.y = -1.48 * u(t, change - 0.12, change + 0.52)
	position(reg, OTHER_ROOM + V(-0.29 + 0.055 * embrace, 0, -0.13 + 0.10 * embrace))
	position(daughter, OTHER_ROOM + V(0.54 - 0.39 * step, 0, 0.19 - 0.02 * step))
	reg.rotation.y = 0.65 * embrace
	daughter.rotation.y = -1.25 * embrace
	reg.body.rotation.x = 0.24 * embrace
	daughter.body.rotation.x = 0.22 * embrace
	reg.tilt_head(0.20 * embrace, 0.22 * embrace)
	daughter.tilt_head(-0.16 * embrace, -0.23 * embrace)
	hand(reg, "l", OTHER_ROOM + V(0.12, 0.69, 0.25), embrace)
	hand(reg, "r", OTHER_ROOM + V(-0.08, 0.76, 0.29), embrace)
	hand(daughter, "r", OTHER_ROOM + V(-0.15, 0.79, 0.11), embrace)
	return camera(t, [[change, OTHER_ROOM + V(0.92, 1.23, 2.84), OTHER_ROOM + V(0.05, 0.88, -0.05)],
		[hug, OTHER_ROOM + V(0.68, 1.18, 2.15), OTHER_ROOM + V(-0.09, 0.92, 0.03)],
		[end, OTHER_ROOM + V(0.44, 1.12, 2.11), OTHER_ROOM + V(-0.12, 0.92, 0.03)]])


func _unpaid(t: float, start: float, end: float, clerk) -> Dictionary:
	var bill := event("bill")
	var push := u(t, bill - 0.42, bill)
	var release := u(t, bill, bill + 0.25)
	things.bill.position = Motion.arc(V(0.09, DESK + 0.033, 0.06), V(0.15, DESK + 0.006, 0.36), 0.047, push)
	things.bill.rotation.y = -0.11 * push
	hand(clerk, "l", things.bill.position + V(-0.04, 0.027, 0), 1.0 - release)
	clerk.body.rotation.x = 0.21 * (1.0 - release)
	clerk.tilt_head(0.22 + release * 0.10, -0.22 * release)
	return camera(t, [[start, V(0.83, 1.27, 2.15), V(0.07, 1.00, 0.12)],
		[bill, V(0.36, 1.68, 1.73), V(0.03, 0.92, 0.20)],
		[end, V(0.29, 1.58, 1.57), V(0.05, 0.85, 0.25)]])


func _receiver(at: Vector3, lift: float, john) -> void:
	var handset: Node3D = things.phone.receiver
	handset.position = Motion.arc(V(0.23, DESK + 0.19, 0.298), V(0.38, 1.27, -0.26), 0.02, lift)
	handset.position.x += 0.10 * sin(lift * PI)
	handset.rotation.z = -1.18 * lift
	handset.rotation.y = -0.44 * lift
	hand(john, "l", at + handset.position + V(0.033, 0.018, 0.025), Motion.smooth(clampf(lift * 5.0, 0, 1)))


func _calling(t: float, start: float, end: float, john) -> Dictionary:
	var quiet := event("quiet")
	var mark := event("mark")
	var call := event("call")
	var writing := u(t, mark - 0.64, mark - 0.33) * (1.0 - u(t, mark + 0.09, mark + 0.31))
	var scratch := u(t, mark - 0.28, mark + 0.08)
	things.pencil.position = V(-0.27 + 0.092 * scratch, DESK + 0.024 + 0.049 * writing, 0.36 + 0.053 * scratch)
	things.pencil.rotation.z = 1.25 - 0.74 * writing
	hand(john, "r", things.pencil.position + V(-0.025, 0.026, -0.038), writing)
	var lift := u(t, call - 0.33, call + 0.22)
	john.body.rotation.x = 0.22 * writing - 0.11 * lift
	_receiver(Vector3.ZERO, lift, john)
	things.phone.dial.rotation.y = u(t, call - 0.14, call + 0.19) * TAU
	john.tilt_head(0.20 * (1.0 - lift), 0.27 * lift - 0.22 * writing)
	return camera(t, [[start, V(0.82, 1.37, 2.12), V(0.11, 0.99, -0.03)],
		[quiet, V(0.46, 1.48, 2.03), V(0.11, 0.98, 0.05)],
		[mark, V(0.10, 1.64, 2.05), V(-0.14, 0.92, 0.14)],
		[end, V(0.48, 1.37, 1.94), V(0.10, 1.10, -0.09)]])


func _press(t: float, start: float, end: float, ctx: Dictionary) -> Dictionary:
	var door := event("door")
	var reveal := event("reg")
	var word := event("word")
	var cut := word - 0.66
	var reverse := door - 0.75   # v4: reporters are already there as the door opens
	var return_to_reg := reveal - 0.27
	var mum = role(ctx, "mum")
	var reg = role(ctx, "reg")
	var john = role(ctx, "john")
	mum.visible = t < cut
	reg.visible = t >= return_to_reg and t < cut
	john.visible = t >= cut
	things.door.rotation.y = -1.61 * u(t, door - 0.45, door + 0.11)
	var answer := u(t, door - 0.95, door - 0.36)
	position(mum, V(-0.30 + 0.13 * (1.0 - u(t, door - 0.12, door + 0.38)), 0, -1.04 + 0.35 * answer))
	hand(mum, "l", root.to_local(things.door.to_global(V(1.08, 0.97, -0.047))), answer * (1.0 - u(t, door - 0.15, door + 0.02)))
	mum.tilt_head(-0.14 * u(t, door - 0.12, door + 0.16), 0.18)
	mum.body.rotation.x = 0.14 * answer - 0.21 * u(t, door, door + 0.32)
	position(reg, V(0.36 - 0.04 * u(t, reveal - 0.53, reveal), 0, -0.88 + 0.20 * u(t, reveal - 0.53, reveal)))
	hand(reg, "l", V(0.55, 1.06, -0.19), 0.8 * u(t, reveal - 0.34, reveal + 0.1))
	for i in 5:
		var reporter = role(ctx, "press%d" % i)
		var cam: Node3D = things.cameras[i]
		var flash: OmniLight3D = things.flashes[i]
		reporter.visible = t >= reverse and t < return_to_reg
		reporter.rotation.y = PI + 0.24 * sin(i * 2.0)
		var lift := u(t, door - 0.24 + i * 0.09, door + 0.06 + i * 0.12)
		reporter.body.rotation.x = 0.03 + 0.06 * sin(i + t * 2.8) + 0.17 * lift
		cam.position = root.to_local(reporter.global_position) + V(0.03 + 0.06 * sin(i), 0.86 + 0.32 * lift, -0.28)
		cam.visible = reporter.visible
		cam.rotation.y = reporter.rotation.y
		hand(reporter, "r", cam.position + V(0.12, -0.051, 0.02))
		hand(reporter, "l", cam.position + V(-0.12, -0.052, 0.02))
		flash.position = cam.position + V(0, 0.18, -0.29)
		var fired := door + 0.06 + i * 0.38
		flash.light_energy = 2.35 * (1.0 - Motion.seg(t, fired, fired + 0.10)) if t >= fired and t < cut else 0.0
	if t < reverse:
		return camera(t, [[start, V(0.64, 1.54, -2.75), V(-0.08, 1.05, -0.63)],
			[reverse, V(0.53, 1.46, -2.33), V(-0.02, 1.09, -0.42)]])
	if t < return_to_reg:
		return camera(t, [[reverse, V(0.04, 1.65, -0.30), V(0, 1.11, 2.1)],
			[return_to_reg, V(0.04, 1.51, -0.37), V(-0.03, 1.05, 2.5)]])
	if t < cut:
		return camera(t, [[return_to_reg, V(0.33, 1.47, 2.43), V(0.11, 1.13, -0.65)],
			[reveal, V(0.38, 1.41, 2.24), V(0.15, 1.10, -0.58)],
			[cut, V(0.58, 1.39, 1.97), V(0.24, 1.10, -0.54)]])
	position(john, OTHER_ROOM + V(0, 0, -0.32))
	things.pencil.visible = false
	var lower := u(t, word - 0.37, word + 0.03)
	_receiver(OTHER_ROOM, 1.0 - lower, john)
	john.tilt_head(0.06 + 0.11 * lower, 0.19 - 0.15 * lower)
	return camera(t, [[cut, OTHER_ROOM + V(0.55, 1.45, 1.97), OTHER_ROOM + V(0.12, 1.09, -0.02)],
		[word, OTHER_ROOM + V(0.43, 1.39, 1.86), OTHER_ROOM + V(0.12, 1.04, 0.04)],
		[end, OTHER_ROOM + V(0.08, 1.84, 1.35), OTHER_ROOM + V(-0.16, 0.83, 0.35)]])
