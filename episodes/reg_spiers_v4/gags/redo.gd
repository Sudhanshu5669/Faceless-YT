## Reg Spiers v4: the three setups re-staged from the user's notes (2026-11-29).
##   birthday  : a London street under Big Ben; Reg walks past a beggar who asks for money, opens his wallet, a fly
##               flies out (broke), the beggar's face falls; Reg looks at his daughter's photo in the wallet.
##   freight   : the open apron at London Airport, crowded with ground crew; Reg pushes the crate on a low dolly
##               (crate to scale); a real-size cargo plane takes off nose-first behind on "fly"; C.O.D. + notes.
##   build_box : a dense workshop; John hammers the crate, Reg stands against a height chart (6′ 1″ on "one."),
##               John measures the box with a tape measure (5 FT on "five").
## Same contract as gags/sequences.gd: params carry the word events; actors are "<beat>_<role>".
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")
const DB = preload("res://scripts/world/kit_db.gd")
const BIGBEN := "incoming/reg_spiers/bigben.glb"
const TOOLS_DIR := "incoming/reg_spiers/tools"
const FOOT := 1.58 / 6.0833        # the height chart is drawn so 6′ 1″ is the top of Reg's toon head (height 1.58)

var C = load(Paths.repo_path("episodes/reg_spiers/gags/common.gd"))
var P = load(Paths.repo_path("episodes/reg_spiers/gags/props.gd")).new()
var S = load(Paths.repo_path("episodes/reg_spiers_v4/gags/stage.gd")).new()
var root: Node3D
var beat: String
var timings: Dictionary
var things = {}
var crate: Dictionary


func build(g: Dictionary) -> Node3D:
	root = Node3D.new()
	timings = g["params"]
	beat = timings["sequence"]
	match beat:
		"birthday": _build_street()
		"freight": _build_runway()
		"build_box": _build_workshop()
	return root


func event(key: String) -> float:
	return float(timings[key])


func u(t: float, a: float, b: float) -> float:
	return Motion.smooth(Motion.seg(t, a, b))


func hand(actor, side: String, target: Vector3, weight: float = 1.0) -> void:
	actor.aim_hand(side, root.to_global(target), weight)


func place(actor, at: Vector3, yaw: float) -> void:
	actor.global_position = root.to_global(at)
	actor.rotation.y = yaw


func role(ctx: Dictionary, id: String):
	return ctx["actor"].call("%s_%s" % [beat, id])


func V(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


func pose(_node: Node3D, _g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	match beat:
		"birthday": return _street(t, ctx)
		"freight": return _runway(t, ctx)
		"build_box": return _workshop(t, ctx)
	return {}


# =================================================================================================================
# London street under Big Ben
# =================================================================================================================

const REG_STOP := Vector3(4.05, 0, -0.30)
const STEP := Vector3(5.12, 0.22, -1.45)       # top centre of the beggar's doorstep


func _build_street() -> void:
	var asphalt = Kit.mat("#55575d", 0.86)
	var flags: StandardMaterial3D = C.tex(C.DM, "concrete_floor_worn_001", 0.55, Color("#d9d2c3"))
	var kerb = Kit.mat("#b9b3a7", 0.8)
	Kit.box(root, V(7.0, 0.1, 190), V(0, -0.05, -70), asphalt)
	for side in [-1.0, 1.0]:
		Kit.box(root, V(2.6, 0.16, 190), V(side * 4.3, 0.03, -70), flags)
		Kit.box(root, V(0.16, 0.18, 190), V(side * 3.02, 0.04, -70), kerb)
	for i in 40:
		Kit.box(root, V(0.13, 0.012, 1.6), V(0, 0.006, 6.0 - i * 4.0), Kit.mat("#f2efe6", 0.7))
	# Terraced houses, painted stucco in London pastels, both sides of the street.
	var paints = ["#f1e6cc", "#dcebe1", "#f3d8cc", "#e9e2b4", "#d9e3f1", "#f4efe7"]
	var doors = ["#1f3b73", "#b3262f", "#1f6b4c", "#202020", "#c99a2e", "#6b2a5a"]
	var glass = Kit.mat("#3b4a5c", 0.18, 0.2)
	var white = Kit.mat("#fbfaf5", 0.6)
	for side in [-1.0, 1.0]:
		for i in 22:
			var z = 9.0 - i * 6.2
			var hgt = 9.6 + 1.4 * C.h(i, int(side) + 5)
			var x = side * 5.75
			Kit.box(root, V(0.5, hgt, 6.2), V(x, hgt * 0.5, z), Kit.mat(paints[(i + int(side + 1)) % paints.size()], 0.85))
			Kit.box(root, V(0.7, 0.35, 6.3), V(x - side * 0.05, hgt + 0.1, z), white)
			var face = x - side * 0.27
			for col in 3:
				var wz = z - 2.0 + col * 2.0
				for row in 3:
					var wy = 2.9 + row * 2.3
					Kit.box(root, V(0.06, 1.45, 0.95), V(face, wy, wz), white)
					Kit.box(root, V(0.07, 1.25, 0.78), V(face - side * 0.01, wy, wz), glass)
			Kit.box(root, V(0.07, 2.1, 0.95), V(face, 1.05, z - 2.0), Kit.mat(doors[i % doors.size()], 0.5))
			Kit.box(root, V(0.55, 0.22, 1.3), V(face - side * 0.27, 0.11, z - 2.0), kerb)
			Kit.box(root, V(0.05, 0.5, 6.2), V(face - side * 0.02, 0.25, z), Kit.mat("#7e776c", 0.8))
	# The beggar's doorstep (beside the action), the red telephone box and lamp posts.
	Kit.box(root, V(0.55, 0.22, 1.3), STEP - V(0, 0.11, 0), kerb)
	_phone_box(V(3.55, 0, -4.6))
	for k in 8:
		_lamp_post(V(3.25, 0, -10.0 - k * 13.0))
		_lamp_post(V(-3.25, 0, -4.5 - k * 13.0))
	# Big Ben at the end of the street (Daqian Dong, CC-BY 3.0; see ASSETS.md).
	_big_ben(V(-2.0, 0, -122.0), 74.0)
	# Props: the beggar's cap with a few coins, Reg's wallet (with the photo), the fly.
	things["cap"] = _cap()
	things["wallet"] = _wallet()
	things["fly"] = _fly()
	Kit.spot(root, V(2.2, 3.4, 1.6), V(4.4, 0.8, -1.1), "#fff1dc", 2.6, 9, 40, true)


func _phone_box(at: Vector3) -> void:
	var red = Kit.mat("#c8102e", 0.45)
	var box = P.node(root, at)
	Kit.box(box, V(0.92, 2.45, 0.92), V(0, 1.225, 0), red)
	Kit.box(box, V(0.98, 0.12, 0.98), V(0, 2.5, 0), red)
	Kit.box(box, V(0.7, 0.18, 0.7), V(0, 2.65, 0), red)
	var pane = Kit.mat("#d5e2ea", 0.2, 0.1)
	for f in 4:
		var a = f * PI * 0.5
		var n = Vector3(sin(a), 0, cos(a))
		for r in 6:
			for c in 3:
				var p = n * 0.465 + Vector3(cos(a), 0, -sin(a)) * (c - 1) * 0.2 + Vector3(0, 0.85 + r * 0.22, 0)
				Kit.box(box, V(0.16, 0.18, 0.16), p, pane)
		var sign = Kit.text(box, "TELEPHONE", 0.085, "#f6f2e8", n * 0.5 + Vector3(0, 2.33, 0), Vector3(0, a, 0), true, 1.1)
		sign.shaded = false


func _lamp_post(at: Vector3) -> void:
	var iron = Kit.mat("#1d2024", 0.5, 0.3)
	Kit.cyl(root, 0.06, 0.1, 4.2, at + V(0, 2.1, 0), iron, 12)
	Kit.cyl(root, 0.18, 0.12, 0.42, at + V(0, 4.4, 0), Kit.lit("#fff2cf", 0.6), 8)
	Kit.cyl(root, 0.06, 0.2, 0.16, at + V(0, 4.68, 0), iron, 8)


func _big_ben(at: Vector3, height: float) -> void:
	if FileAccess.file_exists(Paths.repo_path(BIGBEN)):
		var tower: Node3D = Kit.model(BIGBEN)
		if tower != null:
			var holder = P.node(root, at)
			holder.add_child(tower)
			var b: AABB = Kit.bounds(tower)
			var s: float = height / maxf(0.01, b.size.y)
			tower.scale = Vector3.ONE * s
			tower.position = -Vector3(b.position.x + b.size.x * 0.5, b.position.y, b.position.z + b.size.z * 0.5) * s
			return
	# Fallback when the model is missing: a stone tower with a clock face and a spire.
	var stone = Kit.mat("#cdbb8a", 0.8)
	Kit.box(root, V(12, height * 0.72, 12), at + V(0, height * 0.36, 0), stone)
	Kit.cyl(root, 4.6, 4.6, 0.4, at + V(0, height * 0.64, 6.2), Kit.mat("#f2ead2"), 32, Vector3(PI / 2, 0, 0))
	Kit.cyl(root, 0.1, 8.5, height * 0.28, at + V(0, height * 0.86, 0), Kit.mat("#3c4a4e"), 4)


func _cap() -> Node3D:
	var cap = P.node(root)
	var felt = Kit.mat("#3a3530", 0.95)
	Kit.cyl(cap, 0.115, 0.125, 0.012, V(0, 0, 0), felt, 24)
	Kit.cyl(cap, 0.085, 0.095, 0.07, V(0, -0.035, 0), felt, 24)
	for i in 3:
		Kit.cyl(cap, 0.017, 0.017, 0.004, V(-0.03 + i * 0.03, -0.06 + i * 0.004, 0.01 * i), Kit.mat("#b98d3c", 0.35, 0.7), 14)
	return cap


func _wallet() -> Dictionary:
	var base = P.node(root)
	var leather = Kit.mat("#5e3927", 0.81)
	Kit.slab(base, V(0.14, 0.014, 0.11), 0.008, V(0.07, 0, 0), leather)
	P.portrait(base, V(0.07, 0.008, 0.0)).scale = Vector3.ONE * 0.52
	var flap = P.node(base, V(0, 0, 0))
	Kit.slab(flap, V(0.14, 0.012, 0.11), 0.008, V(-0.07, 0.002, 0), leather)
	base.visible = false
	base.scale = Vector3.ONE * 1.7
	return {"base": base, "flap": flap}


func _fly() -> Node3D:
	var fly = P.node(root)
	var black = Kit.mat("#141416", 0.35)
	Kit.ball(fly, 0.022, V(0, 0, 0), black, 12, Vector3(1.0, 0.85, 1.35))
	Kit.ball(fly, 0.014, V(0, 0.004, 0.028), black, 10)
	for s in [-1.0, 1.0]:
		Kit.ball(fly, 0.006, V(s * 0.009, 0.01, 0.036), Kit.mat("#8a1a1a", 0.3), 8)
	var wing = Kit.mat("#d8e6f2", 0.1)
	wing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wing.albedo_color.a = 0.55
	for s in [-1.0, 1.0]:
		var w = P.node(fly, V(s * 0.012, 0.016, -0.004))
		w.name = "wing_l" if s < 0 else "wing_r"
		Kit.ball(w, 0.026, V(s * 0.024, 0, -0.008), wing, 10, Vector3(1.0, 0.12, 0.55))
	fly.visible = false
	return fly


func _street(t: float, ctx: Dictionary) -> Dictionary:
	var reg = role(ctx, "reg")
	var beggar = role(ctx, "beggar")
	var stop = event("stop")
	var ask = event("ask")
	var wallet_t = event("wallet")
	var fly_t = event("fly")
	var photo = event("photo")
	# Reg walks down the pavement toward us and slows to a stop beside the doorstep.
	var walk = Motion.out_cubic(Motion.seg(t, stop - 2.4, stop))
	var at = REG_STOP + V(0, 0, -3.1 * (1.0 - walk))
	var turn = u(t, ask - 0.1, ask + 0.45) * (1.0 - 0.6 * u(t, photo - 0.4, photo))
	var yaw = -(PI - 0.5) * turn
	place(reg, at, yaw)
	var fwd = Vector3(sin(yaw), 0, cos(yaw))
	var side = Vector3(-fwd.z, 0, fwd.x)
	# The beggar on his doorstep, cap held out on "stuck", dropped when the fly comes out.
	place(beggar, STEP + V(0.05, -0.22, 0), -0.5)
	beggar.perch(root.to_global(STEP + V(0.02, 0.02, 0)), 0.1)
	beggar.place_hips(root.to_global(STEP + V(-0.12, 0.05, 0)), 0.1)
	for s in [-1.0, 1.0]:
		beggar.aim_foot("l" if s < 0 else "r", root.to_global(V(STEP.x - 0.2 + 0.11 * s, 0.03, STEP.z + 0.45)), root.global_basis * V(-0.4, 0.4, 1.0))
	var offer = u(t, ask - 0.35, ask + 0.15)
	var slump = u(t, fly_t + 0.25, fly_t + 0.7)
	var cap_at = V(4.95, 0.34, -1.0).lerp(V(4.65, 0.62, -0.7), offer * (1.0 - slump)).lerp(V(4.95, 0.3, -1.0), slump)
	cap_at.y += 0.015 * sin(t * 7.0) * offer * (1.0 - slump)
	var cap: Node3D = things.cap
	cap.position = cap_at
	cap.rotation.z = 0.25 * offer * (1.0 - slump)
	hand(beggar, "r", cap_at + V(0.02, 0.03, 0.06))
	beggar.tilt_head(0.25 - 0.45 * offer + 0.55 * slump, 0.35 * offer)
	beggar.body.rotation.x = 0.12 * slump - 0.05 * offer
	# Wallet: from the back pocket, opened in both hands on "London,"; turned up to look at the photo.
	var w: Dictionary = things.wallet
	var base: Node3D = w.base
	var draw = u(t, wallet_t - 0.55, wallet_t - 0.1)
	var open = Motion.out_back(Motion.seg(t, wallet_t - 0.1, wallet_t + 0.25), 1.4)
	var look = u(t, photo - 0.35, photo + 0.05)
	base.visible = t > wallet_t - 0.55
	var front = at + fwd * (0.3 - 0.05 * look) + V(0, 0.86 + 0.1 * look, 0)
	var pocket = at - fwd * 0.12 - side * 0.17 + V(0, 0.58, 0)
	base.position = pocket.lerp(front, draw)
	base.rotation = V(0, yaw, 0)
	base.rotate_object_local(Vector3.RIGHT, 0.35 + 0.5 * look)
	(w.flap as Node3D).rotation.z = PI * clampf(open, 0.0, 1.05)
	if base.visible:
		hand(reg, "r", base.position - side * 0.11 + V(0, 0.02, 0), 1.0)
		hand(reg, "l", base.position + side * 0.1 + V(0, 0.02, 0) if open > 0.5 else pocket, open)
	reg.tilt_head(0.10 + 0.35 * draw + 0.25 * look, 0.0)
	# The fly: out of the open wallet on "broke,", a lazy buzzing spiral up and away past the beggar.
	var fly: Node3D = things.fly
	var k = t - fly_t + 0.05
	fly.visible = k >= 0.0 and k < 2.6
	if fly.visible:
		var p0 = base.position + V(0, 0.03, 0)
		fly.position = p0 + V(0.55 * k + 0.12 * sin(k * 7.0) * minf(1.0, k * 2.0), 0.42 * k + 0.05 * sin(k * 11.0),
			-0.25 * k + 0.12 * cos(k * 6.0) * minf(1.0, k * 2.0))
		fly.rotation.y = atan2(0.55 + 0.84 * cos(k * 7.0), -0.25 - 0.72 * sin(k * 6.0))
		var flap = 0.9 * sin(t * 140.0)
		(fly.get_node("wing_l") as Node3D).rotation.z = flap
		(fly.get_node("wing_r") as Node3D).rotation.z = -flap
	# Two passers-by further up the street.
	for i in 2:
		var wkr = role(ctx, "walker%d" % i)
		if wkr != null:
			var z0 = -9.0 - i * 6.0
			place(wkr, V(-4.1 + 0.4 * i, 0, z0 + (t - stop) * (0.9 if i == 0 else -0.8)), 0.0 if i == 0 else PI)
	return {"wallet": root.to_global(base.position)}


# =================================================================================================================
# London Airport apron
# =================================================================================================================

func _build_runway() -> void:
	var concrete: StandardMaterial3D = C.tex(C.DM, "concrete_floor_worn_001", 0.2, Color("#d4d1c8"))
	var asphalt = Kit.mat("#46484c", 0.86)
	var grass = Kit.mat("#6fa34a", 0.95)
	var paint = Kit.mat("#f3efe2", 0.7)
	var yellow = Kit.mat("#f1c232", 0.6)
	Kit.box(root, V(260, 0.1, 260), V(0, -0.08, -60), grass)
	Kit.box(root, V(90, 0.12, 40), V(0, -0.02, -8), concrete)
	Kit.box(root, V(260, 0.12, 14), V(0, -0.02, -44), asphalt)
	for i in 30:
		Kit.box(root, V(4.0, 0.012, 0.35), V(-120 + i * 8.5, 0.045, -44), paint)
	for x in [-6.0, 6.0]:
		Kit.box(root, V(0.16, 0.012, 40), V(x, 0.045, -8), yellow)
	Kit.box(root, V(90, 0.012, 0.16), V(0, 0.045, -18), yellow)
	# Terminal ("LONDON AIRPORT", as Heathrow was called until 1966) and the control tower.
	var plaster: StandardMaterial3D = C.tex(C.BG, "plastered_wall_04", 0.4, Color("#f1ead8"))
	Kit.box(root, V(48, 8, 10), V(-18, 4, -70), plaster)
	Kit.box(root, V(50, 0.5, 11), V(-18, 8.2, -70), Kit.mat("#24426d", 0.5))
	for i in 14:
		Kit.box(root, V(2.4, 2.6, 0.1), V(-38.5 + i * 3.0, 3.2, -64.95), Kit.mat("#7fa3c4", 0.15, 0.2))
	var sign = Kit.text(root, "LONDON AIRPORT", 1.7, "#24426d", V(-18, 6.4, -64.9), Vector3.ZERO, true)
	sign.shaded = true
	Kit.cyl(root, 2.2, 2.6, 18, V(14, 9, -72), plaster, 20)
	Kit.cyl(root, 3.6, 3.2, 3.0, V(14, 19.5, -72), Kit.mat("#5d8db5", 0.15, 0.3), 20)
	Kit.cyl(root, 3.9, 3.9, 0.4, V(14, 21.2, -72), Kit.mat("#24426d", 0.5), 20)
	# A parked cargo plane being loaded (nose to the left), a belt loader up to its door.
	var parked: Dictionary = C.cargo_plane(root, {"skin": "#e9ecef", "stripe": "#c8102e"})
	parked["root"].position = V(7.5, 0, -15.5)
	parked["root"].rotation.y = PI / 2
	parked["root"].scale = Vector3.ONE * 0.8
	things["parked"] = parked
	var belt = P.node(root, V(4.2, 0, -14.0))
	Kit.box(belt, V(0.9, 0.12, 4.4), V(0, 1.2, 0), Kit.mat("#2a2b2e", 0.8), V(0.55, 0, 0))
	Kit.box(belt, V(1.2, 0.6, 2.2), V(0, 0.3, 1.2), yellow)
	belt.rotation.y = -0.3
	# Baggage tractors and cart trains, cones.
	for c in 2:
		var train = P.node(root, V(-7.5 + c * 3.2, 0, -7.0 - c * 4.0))
		train.rotation.y = 0.2 - c * 0.5
		Kit.box(train, V(1.3, 0.9, 1.9), V(0, 0.55, 0), Kit.mat("#e0762a", 0.6))
		Kit.box(train, V(1.0, 0.6, 0.8), V(0, 1.25, -0.3), Kit.mat("#2a2b2e", 0.5))
		for j in 3:
			var cz = 2.0 + j * 2.4
			Kit.box(train, V(1.4, 0.12, 2.0), V(0, 0.45, cz), Kit.mat("#6b7176", 0.6))
			for w in [-0.6, 0.6]:
				Kit.cyl(train, 0.18, 0.18, 0.12, V(w, 0.18, cz), Kit.mat("#1c1c1e", 0.9), 12, Vector3(0, 0, PI / 2))
			for q in 3:
				var parcel = DB.static_node("quaternius_fantasy_props/Crate_Wooden", 0.5 + 0.1 * C.h(j * 3 + q, c))
				if parcel != null:
					train.add_child(parcel)
					parcel.position = V(-0.35 + q * 0.35, 0.51, cz - 0.4 + 0.4 * (q % 2))
	for i in 6:
		var cone = DB.static_node("kenney_cars/cone-flat", 1.2)
		if cone != null:
			root.add_child(cone)
			cone.position = V(-3.0 + i * 1.3, 0, -18.4)
	# Reg's crate on a low dolly (to scale with Reg), with its C.O.D. tag; the notes that rain on "paid".
	things["dolly"] = P.node(root)
	var steel = Kit.mat("#5b6b70", 0.6, 0.3)
	Kit.slab(things.dolly, V(1.62, 0.07, 0.98), 0.02, V(0, 0.12, 0), steel)
	for x in [-0.66, 0.66]:
		for z in [-0.36, 0.36]:
			Kit.cyl(things.dolly, 0.075, 0.075, 0.07, V(x, 0.075, z), Kit.mat("#1c1c1e", 0.9), 12, Vector3(0, 0, PI / 2))
	Kit.rod(things.dolly, V(-0.5, 0.15, -0.5), V(-0.5, 0.95, -0.62), 0.025, steel)
	Kit.rod(things.dolly, V(0.5, 0.15, -0.5), V(0.5, 0.95, -0.62), 0.025, steel)
	Kit.rod(things.dolly, V(-0.5, 0.95, -0.62), V(0.5, 0.95, -0.62), 0.03, Kit.mat("#1c1c1e", 0.9))
	crate = S.crate(things.dolly, V(0, 0.155, 0.02), false)
	crate.root.scale = Vector3.ONE * 0.72
	things["tag"] = P.paper(crate.root, V(0.07, 0.832, 0.09), "CASH ON DELIVERY")
	things.tag.scale = Vector3.ONE * 1.32
	things["bills"] = _banknotes()
	# The plane that takes off on "fly" (nose first, along the runway, left to right).
	var flyer: Dictionary = C.cargo_plane(root, {"skin": "#f4f4f1", "stripe": "#1f4e8c"})
	things["flyer"] = flyer
	Kit.spot(root, V(-2.5, 5.0, 4.0), V(0, 0.8, -0.6), "#fff1dc", 2.0, 14, 40, true)


func _banknotes() -> Array:
	var bills = []
	var paper = Kit.mat("#a1ab7a", 0.92)
	var ink = Kit.mat("#667356", 0.94)
	for i in 4:
		var note: Node3D = P.node(root)
		Kit.box(note, V(0.20, 0.009, 0.11), Vector3.ZERO, paper)
		Kit.box(note, V(0.174, 0.002, 0.087), V(0, 0.006, 0), ink)
		Kit.box(note, V(0.161, 0.002, 0.074), V(0, 0.008, 0), paper)
		Kit.text(note, "£", 0.042, "#e5d9a0", V(0, 0.011, 0), V(-PI / 2, 0, 0))
		bills.append(note)
	return bills


func _runway(t: float, ctx: Dictionary) -> Dictionary:
	var start = event("start")
	var reg = role(ctx, "reg")
	var fly = event("fly")
	var stamp = event("stamp")
	C.fly(things.parked, t, 0.0)
	# Reg pushes the dolly toward us across the apron.
	var roll = Motion.out_cubic(Motion.seg(t, start - 1.2, fly + 0.3))
	var at = V(0.25 - 0.3 * roll, 0, -3.2 + 3.0 * roll)
	var dolly: Node3D = things.dolly
	dolly.position = at
	dolly.rotation.y = 0.12 * (1.0 - roll)
	place(reg, at + V(0.0, 0, -0.95), 0.12 * (1.0 - roll))
	reg.body.rotation.x = 0.22 * (1.0 - roll)
	var crane = u(t, fly - 0.15, fly + 0.3)
	reg.tilt_head(-0.05 - 0.45 * crane * (1.0 - u(t, stamp - 0.5, stamp)) + 0.45 * u(t, stamp - 0.3, stamp + 0.1), 0.35 * crane * (1.0 - u(t, stamp - 0.5, stamp)))
	hand(reg, "r", root.to_local(dolly.to_global(V(0.4, 0.95, -0.62))))
	hand(reg, "l", root.to_local(dolly.to_global(V(-0.4, 0.95, -0.62))))
	# Ground crew walking across the apron (each with a job; the rest work in place).
	for i in 6:
		var crew = role(ctx, "crew%d" % i)
		if crew == null:
			continue
		var dir = 1.0 if i % 2 == 0 else -1.0
		var x0 = -9.0 * dir + float(i) * 0.7
		var z0 = -5.0 - float(i) * 1.7
		place(crew, V(x0 + dir * (t - start + 2.0) * 1.05, 0, z0), dir * PI / 2)
	# The take-off: rolls fast along the runway left to right, lifts off around "fly".
	var plane: Dictionary = things.flyer
	var pr: Node3D = plane["root"]
	var k = Motion.seg(t, fly - 1.8, fly + 1.6)
	pr.visible = k > 0.0 and k < 1.0
	var x = lerpf(-95.0, 75.0, k)
	var lift = maxf(0.0, (k - 0.48) / 0.52)
	pr.position = V(x, 14.0 * lift * lift, -44.0)
	pr.rotation = V(0.16 * minf(1.0, lift * 3.0), -PI / 2, 0)
	C.fly(plane, t, 24.0)
	(plane["gear"] as Node3D).visible = lift < 0.6
	# The C.O.D. notes rain onto the lid on "paid".
	for i in 4:
		var note: Node3D = things.bills[i]
		var down = Motion.in_cubic(Motion.seg(t, stamp - 0.33 + 0.07 * i, stamp + 0.02 + 0.07 * i))
		note.visible = down > 0.0
		var lid = root.to_local(crate.root.to_global(V(0, 0.80, 0)))
		note.position = lid + V(-0.3 + 0.18 * i, 0.04 + 0.48 * (1.0 - down) + 0.012 * i, 0.16 + 0.08 * sin(i * 2.0) - 0.24 * (1.0 - down))
		note.rotation.y = 0.34 - i * 0.19
		note.rotation.z = -0.18 * sin(5.0 * PI * down) * (1.0 - down)
	return {}


# =================================================================================================================
# Dense workshop, height chart, tape measure
# =================================================================================================================

const CHART := Vector3(3.76, 0, -1.55)        # the height chart on the right wall (faces -x)
const TALL := Vector3(3.42, 0, -1.55)         # where Reg stands against it


func _build_workshop() -> void:
	S.scene(root, "workshop")
	crate = S.crate(root, Vector3.ZERO, false)
	things["hammer"] = P.hammer(root, Vector3.ZERO)
	things["nail"] = Kit.cyl(root, 0.008, 0.008, 0.071, V(-0.38, 0.869, 0.30), Kit.mat("#928371"), 10)
	_bench(V(-3.25, 0, -1.25))
	_pegboard(V(-3.76, 1.75, -1.25))
	_sawhorses(V(2.2, 0, 0.9))
	_clutter()
	_height_chart()
	things["tape"] = _tape()
	var lamp = V(0.0, 3.0, 0.3)
	Kit.rod(root, lamp + V(0, 0.55, 0), lamp, 0.01, Kit.mat("#222"))
	Kit.cyl(root, 0.08, 0.26, 0.2, lamp, Kit.mat("#2f5a3e", 0.5), 16)
	Kit.spot(root, lamp - V(0, 0.08, 0), V(0, 0.8, 0), "#ffe2b5", 3.2, 6, 48, true)
	Kit.spot(root, V(1.2, 2.6, -0.4), TALL + V(0, 1.0, 0), "#fff0dc", 0.9, 6, 40, true)


func _bench(at: Vector3) -> void:
	var bench = DB.static_node("quaternius_fantasy_props/Workbench", 1.0)
	if bench != null:
		root.add_child(bench)
		bench.position = at
		bench.rotation.y = PI / 2
	var top = at + V(0.05, 0.92, 0)
	# A vice, a plane, chisels, shavings, a coffee tin of nails on the bench.
	var iron = Kit.mat("#3c5a7a", 0.45, 0.4)
	Kit.box(root, V(0.22, 0.16, 0.18), top + V(0.25, 0.08, 0.55), iron)
	Kit.rod(root, top + V(0.38, 0.1, 0.55), top + V(0.6, 0.1, 0.55), 0.012, Kit.mat("#aaa", 0.3, 0.8))
	Kit.box(root, V(0.08, 0.07, 0.26), top + V(0.1, 0.035, -0.2), Kit.mat("#a0703f", 0.6))
	Kit.box(root, V(0.06, 0.03, 0.18), top + V(0.1, 0.08, -0.2), Kit.mat("#c43c2c", 0.5))
	for i in 3:
		Kit.rod(root, top + V(0.0, 0.015, 0.1 + i * 0.07), top + V(0.25, 0.015, 0.12 + i * 0.07), 0.009, Kit.mat("#c9a06a", 0.6))
	Kit.cyl(root, 0.06, 0.06, 0.12, top + V(0.15, 0.06, -0.5), Kit.mat("#b23b2a", 0.45, 0.3), 14)
	for i in 12:
		Kit.ball(root, 0.02, top + V(-0.2 + 0.05 * C.h(i, 3), 0.005, -0.1 + 0.3 * C.h(i, 4)), Kit.mat("#e3c18c", 0.9), 6, Vector3(1.4, 0.3, 0.7))


## Pegboard of tools with painted outlines: downloaded tool models when present (incoming/reg_spiers/tools/*.glb),
## built ones otherwise.
func _pegboard(at: Vector3) -> void:
	var board = P.node(root, at)
	board.rotation.y = PI / 2
	Kit.box(board, V(2.2, 1.3, 0.03), V(0, 0, 0), Kit.mat("#d9b37a", 0.8))
	for r in 12:
		for c in 21:
			Kit.cyl(board, 0.008, 0.008, 0.032, V(-1.0 + c * 0.1, -0.55 + r * 0.1, 0.002), Kit.mat("#7a5a35"), 6, Vector3(PI / 2, 0, 0))
	var models = _tool_models()
	var slots = [V(-0.85, 0.25, 0.04), V(-0.5, 0.25, 0.04), V(-0.15, 0.25, 0.04), V(0.2, 0.25, 0.04), V(0.55, 0.25, 0.04),
		V(0.85, 0.25, 0.04), V(-0.85, -0.3, 0.04), V(-0.45, -0.3, 0.04), V(0.0, -0.3, 0.04), V(0.45, -0.3, 0.04), V(0.85, -0.3, 0.04)]
	for i in slots.size():
		var slot: Vector3 = slots[i]
		Kit.box(board, V(0.22, 0.4, 0.002), slot - V(0, 0, 0.022), Kit.mat("#fbf6ea", 0.9))
		if i < models.size():
			var m: Node3D = models[i]
			board.add_child(m)
			var b: AABB = Kit.bounds(m)
			var s: float = 0.36 / maxf(0.01, maxf(b.size.x, maxf(b.size.y, b.size.z)))
			m.scale = Vector3.ONE * s
			m.position = slot - (b.position + b.size * 0.5) * s + V(0, 0, 0.03)
		else:
			_built_tool(board, i, slot)


func _tool_models() -> Array:
	var out = []
	var dir = DirAccess.open(Paths.repo_path(TOOLS_DIR))
	if dir == null:
		return out
	var names = []
	for f in dir.get_files():
		if f.ends_with(".glb") or f.ends_with(".gltf"):
			names.append(f)
	names.sort()
	for f in names:
		var m: Node3D = Kit.model(TOOLS_DIR + "/" + f)
		if m != null:
			out.append(m)
	return out


func _built_tool(board: Node3D, i: int, at: Vector3) -> void:
	var steel = Kit.mat("#a9adb2", 0.3, 0.85)
	var handle = Kit.mat(["#c43c2c", "#e8b923", "#2f6db5", "#3b8c4a", "#a0703f"][i % 5], 0.5)
	match i % 6:
		0:   # hand saw
			Kit.box(board, V(0.12, 0.32, 0.004), at + V(0, -0.04, 0), steel)
			Kit.box(board, V(0.1, 0.1, 0.03), at + V(0, 0.15, 0), Kit.mat("#a0703f", 0.6))
		1:   # hammer
			Kit.rod(board, at + V(0, -0.17, 0), at + V(0, 0.12, 0), 0.016, Kit.mat("#a0703f", 0.6))
			Kit.box(board, V(0.15, 0.05, 0.05), at + V(0, 0.15, 0), Kit.mat("#4a4d52", 0.4, 0.5))
		2:   # adjustable wrench
			Kit.rod(board, at + V(0, -0.16, 0), at + V(0, 0.1, 0), 0.016, steel)
			Kit.cyl(board, 0.045, 0.045, 0.02, at + V(0, 0.14, 0), steel, 14, Vector3(PI / 2, 0, 0))
		3:   # screwdriver
			Kit.cyl(board, 0.022, 0.022, 0.12, at + V(0, 0.1, 0), handle, 10)
			Kit.cyl(board, 0.006, 0.006, 0.18, at + V(0, -0.05, 0), steel, 8)
		4:   # pliers
			Kit.rod(board, at + V(-0.03, -0.16, 0), at + V(0, 0.08, 0), 0.012, handle)
			Kit.rod(board, at + V(0.03, -0.16, 0), at + V(0, 0.08, 0), 0.012, handle)
			Kit.box(board, V(0.03, 0.09, 0.02), at + V(0, 0.13, 0), steel)
		5:   # chisel
			Kit.cyl(board, 0.02, 0.02, 0.11, at + V(0, 0.11, 0), Kit.mat("#a0703f", 0.6), 10)
			Kit.box(board, V(0.03, 0.17, 0.008), at + V(0, -0.04, 0), steel)


func _sawhorses(at: Vector3) -> void:
	var pine = P.wood("#c39762")
	for dz in [-0.55, 0.55]:
		var h = P.node(root, at + V(0, 0, dz))
		Kit.box(h, V(0.9, 0.08, 0.09), V(0, 0.68, 0), pine)
		for dx in [-0.35, 0.35]:
			for s in [-1.0, 1.0]:
				Kit.box(h, V(0.06, 0.72, 0.06), V(dx, 0.34, s * 0.12), pine, V(s * 0.22, 0, 0))
	Kit.box(root, V(0.28, 0.04, 1.8), at + V(0, 0.74, 0), pine)
	Kit.box(root, V(0.28, 0.04, 1.8), at + V(0.05, 0.78, 0.1), P.wood("#b5844f"))


func _clutter() -> void:
	for spec in [["quaternius_fantasy_props/Barrel", V(-3.2, 0, 0.9), 1.0], ["quaternius_fantasy_props/Crate_Wooden", V(3.1, 0, 0.6), 0.7],
			["quaternius_fantasy_props/Crate_Wooden", V(3.2, 0.7, 0.55), 0.55], ["quaternius_fantasy_props/Shelf_Small_Bottles", V(-0.2, 2.4, -3.3), 1.0],
			["quaternius_fantasy_props/Barrel_Apples", V(-3.1, 0, 1.75), 0.9]]:
		var n = DB.static_node(spec[0], spec[2])
		if n != null:
			root.add_child(n)
			n.position = spec[1]
	# Toolbox, paint tins, a coil of rope, a broom, sacks.
	var red = Kit.mat("#c8102e", 0.45, 0.3)
	Kit.box(root, V(0.55, 0.26, 0.26), V(-1.4, 0.13, 1.2), red)
	Kit.rod(root, V(-1.6, 0.32, 1.2), V(-1.2, 0.32, 1.2), 0.015, Kit.mat("#222"))
	for i in 5:
		Kit.cyl(root, 0.11, 0.11, 0.15, V(2.9 - 0.25 * (i % 3), 0.075 + 0.15 * float(i / 3), -2.9), Kit.mat(["#2f6db5", "#e8b923", "#3b8c4a", "#e0762a", "#f4efe7"][i], 0.4, 0.3), 16)
	Kit.cyl(root, 0.25, 0.25, 0.1, V(3.7, 1.6, 0.3), Kit.mat("#c9a35f", 0.9), 20, Vector3(0, 0, PI / 2))
	Kit.rod(root, V(3.6, 0.05, 1.5), V(3.75, 1.5, 1.55), 0.018, Kit.mat("#a0703f"))
	Kit.box(root, V(0.3, 0.12, 0.08), V(3.6, 0.08, 1.5), Kit.mat("#d6b45a", 0.95))
	for i in 3:
		Kit.ball(root, 0.24, V(-2.7 + 0.45 * i, 0.22, 2.2), Kit.mat("#b59a6a", 0.95), 12, Vector3(1.0, 0.9, 0.8))


func _height_chart() -> void:
	var chart = P.node(root, CHART)
	chart.rotation.y = -PI / 2
	things["chart"] = chart
	Kit.box(chart, V(0.6, 7.0 * FOOT + 0.12, 0.03), V(0, 3.5 * FOOT + 0.06, 0), Kit.mat("#f7f3e6", 0.85))
	Kit.box(chart, V(0.64, 0.05, 0.04), V(0, 7.0 * FOOT + 0.12, 0), Kit.mat("#3a6fb0", 0.6))
	var ink = Kit.mat("#2b2b2b", 0.7)
	for inch in range(0, 85):
		var y = float(inch) / 12.0 * FOOT
		var long = inch % 12 == 0
		var w = 0.2 if long else (0.12 if inch % 6 == 0 else 0.07)
		Kit.box(chart, V(w, 0.006 if not long else 0.01, 0.004), V(0.3 - w * 0.5, y, 0.017), ink)
		if long and inch > 0:
			var l = Kit.text(chart, "%d ft" % (inch / 12), 0.07, "#2b2b2b", V(0.05, y + 0.04, 0.019), Vector3.ZERO, true)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	# The sliding head bar and the reading plate.
	var bar = P.node(chart)
	things["bar"] = bar
	Kit.box(bar, V(0.62, 0.035, 0.32), V(-0.05, 0, 0.17), P.wood("#a0703f"))
	var plate = P.node(chart, V(-0.02, 6.0833 * FOOT + 0.16, 0.03))
	things["plate"] = plate
	Kit.box(plate, V(0.34, 0.12, 0.012), V(0, 0, 0), Kit.mat("#c8102e", 0.5))
	var l2 = Kit.text(plate, "6′ 1″", 0.09, "#ffffff", V(0, 0, 0.008), Vector3.ZERO, true, 1.2)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _tape() -> Dictionary:
	var case_ = P.node(root)
	Kit.cyl(case_, 0.055, 0.055, 0.04, V(0, 0, 0), Kit.mat("#e8b923", 0.45, 0.2), 20, Vector3(PI / 2, 0, 0))
	Kit.cyl(case_, 0.02, 0.02, 0.045, V(0, 0, 0), Kit.mat("#2b2b2b", 0.5), 12, Vector3(PI / 2, 0, 0))
	var blade = P.node(root)
	var strip = Kit.box(blade, V(1.0, 0.003, 0.026), V(0.5, 0, 0), Kit.mat("#f2cf2e", 0.4, 0.2))
	var marks = []
	for f in range(1, 6):
		var m = P.node(blade, V(f * 0.3048, 0.003, 0))
		Kit.box(m, V(0.004, 0.002, 0.024), Vector3.ZERO, Kit.mat("#c8102e"))
		var l = Kit.text(m, "%d FT" % f if f == 5 else str(f), 0.03 if f < 5 else 0.045, "#1b1b1b", V(0.02, 0.003, 0), V(-PI / 2, 0, 0), true)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		marks.append(m)
	var hook = Kit.box(blade, V(0.012, 0.025, 0.028), V(1.0, -0.01, 0), Kit.mat("#a9adb2", 0.3, 0.8))
	blade.visible = false
	return {"case": case_, "blade": blade, "strip": strip, "marks": marks, "hook": hook}


func _workshop(t: float, ctx: Dictionary) -> Dictionary:
	var john = role(ctx, "john")
	var reg = role(ctx, "reg")
	var hit = event("hammer")
	var tall_from = event("tall")
	var one = event("measure")
	var tape_from = event("tape")
	var five = event("fold")
	# 1. John drives the last nail (v3's hammer swing), Reg watching beside the crate.
	var drive = Motion.in_cubic(Motion.seg(t, hit - 0.22, hit))
	var wind = u(t, hit - 0.57, hit - 0.22)
	var back = u(t, hit, hit + 0.60)
	var hammer: Node3D = things.hammer
	hammer.position = V(-0.51 - 0.12 * wind * (1.0 - drive), 0.96 + 0.41 * wind * (1.0 - drive), 0.21 + 0.14 * drive).lerp(V(-0.44, 0.843, 0.22), back)
	hammer.rotation.z = lerpf(0.40, -2.43, drive) + 0.84 * back
	(things.nail as Node3D).position.y = 0.867 - drive * 0.044
	if t < tape_from:
		place(john, V(-0.44, 0, -0.41), 0.0)
		john.body.rotation.z = -0.16 * (wind - drive) + 0.06 * Motion.wobble(t - hit, 4.0, 6.0)
		john.body.rotation.x = 0.12 + 0.18 * drive * (1.0 - back)
		hand(john, "r", hammer.position)
		hammer.global_position = john.bone_world("hand_r") + V(-0.014, 0.0, 0.017)
		john.tilt_head(0.36, 0.22)
	# 2. Reg against the height chart: the head bar drops onto his head on "one.", the 6′ 1″ plate pops.
	if t < tall_from:
		place(reg, V(0.32, 0, -0.43), 0.0)
		reg.tilt_head(0.25, -0.2)
	else:
		place(reg, TALL, -PI / 2)
		reg.tilt_head(-0.06, 0.0)
	var drop = Motion.out_bounce(Motion.seg(t, one - 0.45, one))
	(things.bar as Node3D).position = V(0, lerpf(6.9, 6.0833, drop) * FOOT + 0.0, 0)
	var pop = Motion.out_back(Motion.seg(t, one, one + 0.25), 2.0)
	(things.plate as Node3D).scale = Vector3.ONE * maxf(0.001, pop)
	# 3. John measures the box: the tape case in his right hand at the right end, the blade shoots out along the
	#    lid's front edge and the hook catches the far end on "five".
	var tape: Dictionary = things.tape
	var blade: Node3D = tape.blade
	var case_: Node3D = tape.case
	case_.visible = t >= tape_from
	blade.visible = t >= tape_from
	if t >= tape_from:
		place(john, V(1.18, 0, 0.32), -PI / 2)
		var at_case = V(0.80, 0.86, 0.42)
		case_.position = at_case
		case_.rotation = V(0, PI / 2, 0)
		var ext = Motion.out_cubic(Motion.seg(t, tape_from + 0.15, five)) * 1.5240
		blade.position = at_case + V(-0.03, -0.035, 0)
		blade.rotation.y = PI
		(tape.strip as Node3D).scale.x = maxf(0.001, ext)
		(tape.strip as Node3D).position.x = ext * 0.5
		(tape.hook as Node3D).position.x = ext
		for f in 5:
			(tape.marks[f] as Node3D).visible = ext >= (f + 1) * 0.3048 - 0.001
		hand(john, "r", at_case + V(0.03, 0.03, 0))
		hand(john, "l", root.to_local(crate.root.to_global(V(0.6, 0.8, 0.3))), 0.6)
		john.tilt_head(0.45, 0.15 * sin(clampf(ext / 1.524, 0, 1) * PI))
		john.body.rotation.x = 0.15
	return {}
