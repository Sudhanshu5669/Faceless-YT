## A Gujarati kirana counter in 1969 and its brass balance (the hook, and again at the end): the shopkeeper sets a blue
## Surf packet on the left pan on "Surf", thirteen one-rupee coins stack beside it on "thirteen"; Patel sets a yellow
## Nirma packet on the right pan on "Yours" and three coins follow on "three". The beam swings on every weight (a
## damped spring per event), so the Surf pan ends low and the Nirma pan high. The price board (chalk on a green board)
## lands "₹13" and "₹3" on the same words. Everything is a pure function of the scene time.
##
## Local frame: the counter runs along x at z = 0, its customers' side +z (where the camera stands); the shopkeeper
## stands behind it (z < 0). The balance stands on the counter at x = 0.
##
## params (times are scene seconds, from narration word references):
##   surf, thirteen, yours, three   the four landing moments
##   shopkeeper, patel              actor ids (their free hands carry the packets)
## anchors: pan_l, pan_r (pan tops), board (price board centre), counter_top, beam
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const TOP := 0.66            # counter top height (low, so the toons' faces stand clear above the pans)
const PIVOT_Y := 1.14        # the beam's pivot
const ARM := 0.30            # half beam
const HANG := 0.30           # a pan hangs this far below the beam end
const K := 0.085             # radians of tilt per unit of weight difference
const COIN_W := 0.35
const COIN_H := 0.0105

var _beam: Node3D
var _pan := {}               # "l" / "r" -> Node3D (pan top, level)
var _packet := {}            # "l" -> Surf, "r" -> Nirma (lying flat when on a pan)
var _coins := {"l": [], "r": []}
var _fan: Node3D
var _motes: MultiMesh
var _mote_seed := []
var _price := {}
var _mode := "hook"
var _fly: Array[Node3D] = []         # queue mode: the packets that fly from the counter pile to the customers
var _blue: Array[Node3D] = []        # queue mode: the Surf stack that slumps
var _slate: Node3D                   # name mode: the slate of letters
var _letters: Array[Label3D] = []
var _bubbles: Array[Label3D] = []


func _brass() -> StandardMaterial3D:
	return Kit.mat("#c9a23a", 0.26, 1.0)


func _packet_node(kind: String) -> Node3D:
	## A 1 kg powder pouch, standing, its printed face toward +z (size ~0.19 x 0.27 x 0.05).
	var n := Node3D.new()
	var yellow := kind == "nirma"
	var body_color := "#f2c30f" if yellow else "#1b4ea6"
	Kit.slab(n, Vector3(0.19, 0.27, 0.05), 0.014, Vector3.ZERO, Kit.mat(body_color, 0.55))
	Kit.slab(n, Vector3(0.20, 0.018, 0.058), 0.007, Vector3(0, 0.1405, 0), Kit.mat(body_color, 0.6))      # the sealed top
	Kit.slab(n, Vector3(0.20, 0.018, 0.058), 0.007, Vector3(0, -0.1405, 0), Kit.mat(body_color, 0.6))
	if yellow:
		Kit.slab(n, Vector3(0.17, 0.085, 0.004), 0.008, Vector3(0, 0.03, 0.0255), Kit.mat("#c8201e", 0.5))   # red panel
		var logo := Kit.quad(n, Vector2(0.15, 0.068), Vector3(0, 0.03, 0.0285), _logo_material())
		logo.name = "logo"
		Kit.text(n, "WASHING POWDER", 0.018, "#2a2a2a", Vector3(0, -0.04, 0.0265))
		Kit.slab(n, Vector3(0.17, 0.05, 0.004), 0.006, Vector3(0, -0.095, 0.0255), Kit.mat("#ffffff", 0.6))
		Kit.text(n, "1 KG", 0.026, "#c8201e", Vector3(0, -0.095, 0.0285))
	else:
		Kit.slab(n, Vector3(0.17, 0.11, 0.004), 0.01, Vector3(0, 0.04, 0.0255), Kit.mat("#f2f6ff", 0.5))      # white panel
		Kit.text(n, "Surf", 0.085, "#d11f2e", Vector3(0, 0.045, 0.0285))
		Kit.slab(n, Vector3(0.17, 0.035, 0.004), 0.006, Vector3(0, -0.06, 0.0255), Kit.mat("#d11f2e", 0.5))
		Kit.text(n, "HINDUSTAN LEVER", 0.014, "#ffffff", Vector3(0, -0.06, 0.0285))
		Kit.text(n, "1 KG", 0.026, "#ffffff", Vector3(0, -0.105, 0.0285))
	return n


func _logo_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Kit.texture("library/logos/nirma_surf/nirma.svg")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _jar(parent: Node3D, pos: Vector3, fill: String, r := 0.075, h := 0.2) -> void:
	Kit.cyl(parent, r, r, h, pos + Vector3(0, h * 0.5, 0), Kit.mat(Color(0.85, 0.95, 0.95, 0.16), 0.1, 0.0, 0.9), 20)
	Kit.cyl(parent, r * 0.93, r * 0.93, h * 0.8, pos + Vector3(0, h * 0.42, 0), Kit.mat(fill, 0.85), 20)
	Kit.cyl(parent, r * 1.02, r * 1.02, 0.03, pos + Vector3(0, h + 0.012, 0), _brass(), 20)


func _sacks(root: Node3D) -> void:
	## Jute sacks of grain on the floor in front of the counter, their mouths rolled down.
	for s in [[-1.15, 0.62, 0.1], [-0.72, 0.7, -0.2], [1.2, 0.66, 0.15], [0.78, 0.7, 0.0]]:
		var sack := Node3D.new()
		sack.position = Vector3(s[0], 0.0, s[1])
		sack.rotation.y = s[2]
		root.add_child(sack)
		Kit.slab(sack, Vector3(0.4, 0.5, 0.26), 0.1, Vector3(0, 0.25, 0), Kit.mat("#b99b63", 0.95))
		Kit.slab(sack, Vector3(0.42, 0.08, 0.28), 0.12, Vector3(0, 0.52, 0), Kit.mat("#a98a54", 0.95))
		Kit.box(sack, Vector3(0.3, 0.1, 0.01), Vector3(0, 0.3, 0.131), Kit.mat("#7a2f25", 0.9))


func _shelf(parent: Node3D, y: float) -> void:
	Kit.box(parent, Vector3(4.4, 0.045, 0.34), Vector3(0, y, -1.43), Kit.mat("#6a4529", 0.7))
	for x in [-2.1, 0.0, 2.1]:
		Kit.box(parent, Vector3(0.05, 0.1, 0.3), Vector3(x, y - 0.07, -1.43), Kit.mat("#4a2f1b", 0.8))


func build(g: Dictionary) -> Node3D:
	_mode = String(g.get("params", {}).get("mode", "hook"))
	var root := Node3D.new()
	root.name = String(g.get("id", "counter"))
	# --- the shop: floor, walls, a plank ceiling
	var stone := Kit.mat("#a88d6a", 0.85)
	Kit.box(root, Vector3(6.4, 0.12, 12.0), Vector3(0, -0.06, 2.3), stone)
	for i in 22:
		Kit.box(root, Vector3(6.4, 0.004, 0.03), Vector3(0, 0.001, -3.0 + i * 0.5), Kit.mat("#8a7152", 0.9))
	var cream := Kit.mat("#f0d9a6", 0.9)
	var teal := Kit.mat("#2b7e76", 0.8)
	Kit.box(root, Vector3(6.4, 3.3, 0.14), Vector3(0, 1.65, -1.65), cream)
	Kit.box(root, Vector3(6.4, 1.05, 0.16), Vector3(0, 0.52, -1.64), teal)                                # painted dado
	Kit.box(root, Vector3(0.14, 3.3, 12.0), Vector3(-3.2, 1.65, 2.3), cream)
	Kit.box(root, Vector3(0.14, 3.3, 12.0), Vector3(3.2, 1.65, 2.3), cream)
	Kit.box(root, Vector3(6.6, 0.14, 12.2), Vector3(0, 3.3, 2.3), Kit.mat("#8c5d36", 0.8))
	for x in [-2.6, -1.3, 0.0, 1.3, 2.6]:
		Kit.box(root, Vector3(0.16, 0.2, 12.0), Vector3(x, 3.18, 2.3), Kit.mat("#6b4328", 0.8))
	# --- the counter
	Kit.box(root, Vector3(2.9, TOP - 0.05, 0.62), Vector3(0, (TOP - 0.05) * 0.5, 0.0), Kit.mat("#8a5a33", 0.7))
	Kit.box(root, Vector3(3.0, 0.05, 0.7), Vector3(0, TOP - 0.025, 0.0), Kit.mat("#b07a45", 0.5))
	for i in 5:
		Kit.box(root, Vector3(0.5, TOP - 0.2, 0.02), Vector3(-1.1 + i * 0.55, (TOP - 0.05) * 0.5, 0.315), teal)
	_sacks(root)
	# --- the raised platform behind the counter, with its white cotton sheet (the shopkeeper's "gaadi")
	Kit.box(root, Vector3(3.2, 0.25, 1.1), Vector3(0, 0.125, -0.85), Kit.mat("#7a5a3a", 0.7))
	Kit.box(root, Vector3(3.0, 0.04, 0.98), Vector3(0, 0.27, -0.85), Kit.mat("#f3efe6", 0.95))
	# --- shelves with jars and stacks of packets
	for y in [1.2, 1.68, 2.16, 2.64]:
		_shelf(root, y)
	var fills := ["#d9a21b", "#b4351c", "#f1ead7", "#6b8f3a", "#8a5a2b", "#e0b46a"]
	var k := 0
	for row in 3:
		for slot in 11:
			var x := -2.0 + slot * 0.4 + (0.1 if row % 2 else 0.0)
			if absf(x) < 0.55 and row == 0:
				continue
			_jar(root, Vector3(x, 1.2 + row * 0.48 + 0.023, -1.43), fills[k % fills.size()])
			k += 1
	for i in 5:   # stacks of Surf and Nirma on the lowest shelf, where a kirana keeps its soaps
		var s := _packet_node("surf")
		s.position = Vector3(-1.9 + i * 0.22, 1.2 + 0.023 + 0.135, -1.43)
		s.rotation.y = 0.05 * (i - 2)
		root.add_child(s)
		var n := _packet_node("nirma")
		n.position = Vector3(1.0 + i * 0.22, 1.2 + 0.023 + 0.135, -1.43)
		n.rotation.y = -0.05 * (i - 2)
		root.add_child(n)
	# --- the price board (a green blackboard in a wooden frame, hung from the beams in front of the shelves) and the calendar
	Kit.box(root, Vector3(1.56, 0.96, 0.06), Vector3(0, 2.45, -0.95), Kit.mat("#5a3a22", 0.7))
	Kit.box(root, Vector3(1.46, 0.86, 0.02), Vector3(0, 2.45, -0.915), Kit.mat("#1f4a3a", 0.95))
	for x in [-0.62, 0.62]:
		Kit.rod(root, Vector3(x, 2.93, -0.95), Vector3(x, 3.1, -0.95), 0.008, Kit.mat("#2a2a2a", 0.6, 0.8), 6)
	_price["head"] = Kit.text(root, "PER KG", 0.07, "#e9e6da", Vector3(0, 2.76, -0.9))
	_price["surf_l"] = Kit.text(root, "SURF", 0.17, "#e9e6da", Vector3(-0.4, 2.55, -0.9))
	_price["nirma_l"] = Kit.text(root, "NIRMA", 0.17, "#f4d83c", Vector3(-0.32, 2.25, -0.9))
	_price["surf"] = Kit.text(root, "₹13", 0.22, "#ff9d8a", Vector3(0.4, 2.55, -0.9))
	_price["nirma"] = Kit.text(root, "₹3", 0.22, "#f4d83c", Vector3(0.4, 2.25, -0.9))
	Kit.box(root, Vector3(0.36, 0.48, 0.015), Vector3(-1.6, 2.95, -1.57), Kit.mat("#f2ead2", 0.9))                  # the wall calendar
	Kit.box(root, Vector3(0.36, 0.15, 0.016), Vector3(-1.6, 3.1, -1.565), Kit.mat("#b02a22", 0.8))
	Kit.text(root, "1969", 0.085, "#ffffff", Vector3(-1.6, 3.105, -1.553))
	Kit.text(root, "15", 0.17, "#2a2a2a", Vector3(-1.6, 2.9, -1.558))
	# --- a window on the left with its light, a hanging bulb, the fan
	Kit.box(root, Vector3(0.04, 1.3, 1.1), Vector3(-3.12, 1.9, -0.55), Kit.lit("#fff1cf", 2.4))
	for z in [-1.0, -0.55, -0.1]:
		Kit.box(root, Vector3(0.06, 1.3, 0.04), Vector3(-3.1, 1.9, z), Kit.mat("#3a2a1c", 0.8))
	Kit.box(root, Vector3(0.06, 0.04, 1.14), Vector3(-3.1, 1.9, -0.55), Kit.mat("#3a2a1c", 0.8))
	Kit.spot(root, Vector3(-3.5, 2.9, -0.45), Vector3(0.1, 0.9, 0.0), "#ffd9a0", 14.0, 10.0, 24.0, true, 1.0)
	Kit.omni(root, Vector3(0.9, 2.7, 0.7), "#ffd7a1", 1.6, 5.0, false, 0.6)
	Kit.omni(root, Vector3(-0.6, 2.4, 1.0), "#ffe9c8", 1.0, 5.0, false, 0.3)
	Kit.cyl(root, 0.012, 0.012, 0.5, Vector3(0.9, 3.03, 0.7), Kit.mat("#2a2a2a", 0.6), 8)
	Kit.ball(root, 0.05, Vector3(0.9, 2.76, 0.7), Kit.lit("#fff0c8", 3.0))
	_fan = KitDB.static_node("kenney_furniture/ceilingFan", 0.2)
	_fan.position = Vector3(-0.8, 3.05, -0.4)
	root.add_child(_fan)
	# --- the balance
	Kit.cyl(root, 0.12, 0.14, 0.04, Vector3(0, TOP + 0.02, -0.05), _brass(), 28)
	Kit.cyl(root, 0.015, 0.02, PIVOT_Y - TOP - 0.04, Vector3(0, (PIVOT_Y + TOP) * 0.5, -0.05), _brass(), 14)
	Kit.ball(root, 0.03, Vector3(0, PIVOT_Y + 0.03, -0.05), _brass(), 16)
	_beam = Node3D.new()
	_beam.position = Vector3(0, PIVOT_Y, -0.05)
	root.add_child(_beam)
	Kit.box(_beam, Vector3(ARM * 2 + 0.04, 0.02, 0.02), Vector3.ZERO, _brass())
	for s in [-1.0, 1.0]:
		Kit.ball(_beam, 0.02, Vector3(s * ARM, 0, 0), _brass(), 12)
	for side in ["l", "r"]:
		var pan := Node3D.new()
		root.add_child(pan)
		_pan[side] = pan
		Kit.cyl(pan, 0.25, 0.21, 0.03, Vector3(0, -0.015, 0), _brass(), 32)
		Kit.cyl(pan, 0.23, 0.23, 0.004, Vector3(0, 0.001, 0), Kit.mat("#8a6a22", 0.4, 0.8), 32)
		for a in 3:
			var ang := a * TAU / 3.0
			var rod := Kit.rod(pan, Vector3(cos(ang) * 0.21, -0.02, sin(ang) * 0.21), Vector3(0, HANG, 0), 0.0035, Kit.mat("#8a8a80", 0.4, 0.9), 6)
			rod.name = "string_%d" % a
	# --- loads: a packet each, and the coins
	_packet["l"] = _packet_node("surf")
	_packet["r"] = _packet_node("nirma")
	for side in ["l", "r"]:
		root.add_child(_packet[side])
		var n: int = 13 if side == "l" else 3
		for i in n:
			var coin := Kit.cyl(root, 0.045, 0.045, COIN_H, Vector3.ZERO, Kit.mat("#e6e6de" if i % 2 == 0 else "#b9b9b0", 0.28, 0.9), 18)
			coin.hide()
			_coins[side].append(coin)
	# --- dust in the light shaft
	_motes = _mote_field(root, 160)
	if _mode != "hook":
		_packet["l"].visible = false
		_packet["r"].visible = false
		for side in ["l", "r"]:
			for c in _coins[side]:
				c.visible = false
	if _mode == "queue":
		_build_queue(root)
	if _mode == "name":
		_build_name(root)
	return root


func _build_queue(root: Node3D) -> void:
	## A pile of yellow packets on the counter's customer side, a tall stack of blue ones that slumps, and the open street
	## behind where the queue stands.
	for i in 6:
		var pk := _packet_node("nirma")
		pk.position = Vector3(0.62 + (i % 3) * 0.0, TOP + 0.034 + (i / 2) * 0.052, 0.12 - (i % 2) * 0.2)
		pk.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
		root.add_child(pk)
		_fly.append(pk)
	for i in 5:
		var bp := _packet_node("surf")
		bp.position = Vector3(-0.78, TOP + 0.034 + i * 0.056, 0.05)
		bp.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
		root.add_child(bp)
		_blue.append(bp)
	# the street at the open end: a bright wall of colour so the queue stands against the shop front, not the void
	Kit.box(root, Vector3(6.4, 3.3, 0.14), Vector3(0, 1.65, 7.4), Kit.lit("#ffe8b8", 1.2))
	for k in 4:
		Kit.box(root, Vector3(1.3, 2.0 + (k % 2), 0.2), Vector3(-2.4 + k * 1.6, 1.0 + (k % 2) * 0.5, 7.2), Kit.mat(["#e8a4a0", "#8fc4b0", "#e8b86a", "#b9d0a2"][k], 0.9))


func _build_name(root: Node3D) -> void:
	## The slate: NIRUPAMA chalked on it, one letter at a time; later U-P-A fade and the rest close up to NIRMA.
	_slate = Node3D.new()
	root.add_child(_slate)
	Kit.box(_slate, Vector3(0.5, 0.3, 0.025), Vector3(0, 0.0, 0.0), Kit.mat("#5a3a22", 0.7))
	Kit.box(_slate, Vector3(0.45, 0.25, 0.012), Vector3(0, 0.0, 0.015), Kit.mat("#1f4a3a", 0.95))
	var word := "NIRUPAMA"
	for i in word.length():
		var l := Kit.text(_slate, word[i], 0.085, "#f4f0e0", Vector3(0, 0, 0.026))
		_letters.append(l)
	for i in 6:
		var b := Kit.text(root, "Nirma!", 0.16, "#ffd24a", Vector3.ZERO, Vector3.ZERO, true, 0.0, Color(0.1, 0.05, 0.0, 0.9))
		b.visible = false
		_bubbles.append(b)


func _mote_field(root: Node3D, n: int) -> MultiMesh:
	var q := QuadMesh.new()
	q.size = Vector2(0.011, 0.011)
	var m := Kit.shader("""
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
void fragment() {
	float a = smoothstep(0.5, 0.0, length(UV - 0.5));
	ALBEDO = vec3(1.0, 0.9, 0.7) * a * 0.32;
}
""")
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var r := Kit.rng("counter_motes")
	for i in n:
		_mote_seed.append([Vector3(r.randf_range(-2.4, 0.9), r.randf_range(0.6, 2.7), r.randf_range(-1.0, 1.6)),
			r.randf_range(0, TAU), r.randf_range(0.2, 0.5)])
	return mm


## The beam's tilt (radians, positive = the left pan down) at time t: every weight set down is a damped step.
func _angle(t: float, ev: Array) -> float:
	var a := 0.0
	for e in ev:
		var dt: float = t - float(e[0])
		if dt > 0.0:
			a += float(e[1]) * (1.0 - exp(-5.5 * dt) * cos(11.0 * dt))
	return clampf(a * K, -0.4, 0.4)


func _events(p: Dictionary) -> Array:
	var ev := [[float(p["surf"]), 1.0], [float(p["yours"]), -1.0]]
	for i in 13:
		ev.append([float(p["thirteen"]) + i * 0.04, COIN_W])
	for i in 3:
		ev.append([float(p["three"]) + i * 0.07, -COIN_W])
	return ev


func _hand(actor, side: String) -> Vector3:
	return actor.bone_world("hand_" + side)


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	if _mode != "hook":
		return _pose_other(node, g, t, ctx)
	var ev := _events(p)
	var ang := _angle(t, ev)
	var beam_c := Vector3(0, PIVOT_Y, -0.05)
	_beam.rotation = Vector3(0, 0, ang)
	var end_l := beam_c + Vector3(-cos(ang) * ARM, -sin(ang) * ARM, 0)
	var end_r := beam_c + Vector3(cos(ang) * ARM, sin(ang) * ARM, 0)
	(_pan["l"] as Node3D).position = end_l + Vector3(0, -HANG, 0)
	(_pan["r"] as Node3D).position = end_r + Vector3(0, -HANG, 0)
	for side in ["l", "r"]:                 # the strings run from the beam end to the pan rim
		for a in 3:
			var rod := (_pan[side] as Node3D).get_node("string_%d" % a) as Node3D
			rod.visible = true
	# --- the packets: carried by a hand, then lying on the pan
	var carriers := {"l": [p["shopkeeper"], "r", float(p["surf"])], "r": [p["patel"], "r", float(p["yours"])]}
	for side in ["l", "r"]:
		var info: Array = carriers[side]
		var actor = ctx["actor"].call(String(info[0]))
		var land: float = info[2]
		var pk := _packet[side] as Node3D
		var pan := _pan[side] as Node3D
		var rest_hand: Vector3 = origin + Vector3(-0.62 if side == "l" else 0.62, 0.93, -0.25)
		var top: Vector3 = origin + pan.position + Vector3(0, 0.05, 0)
		var approach := Motion.smooth(Motion.seg(t, land - 0.55, land))
		var lift := Motion.arc(rest_hand, top + Vector3(0, 0.07, 0), 0.14, approach)
		if actor != null:
			actor.aim_hand(String(info[1]), lift, 1.0 if t < land + 0.25 else 1.0 - Motion.smooth(Motion.seg(t, land + 0.25, land + 0.8)), 0.0)
		if t < land:
			var h: Vector3 = _hand(actor, String(info[1])) if actor != null else lift
			pk.position = h - origin + Vector3(0, 0.02, 0.03)
			pk.rotation = Vector3(-PI * 0.5 * approach, 0.0, 0.0)
			pk.scale = Vector3.ONE * 1.25
		else:
			var rest := 0.034
			var settle := Motion.impact(t - land, 0.012, 5.0, 9.0)
			pk.position = pan.position + Vector3(0, rest + settle, 0)
			pk.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
			pk.scale = Motion.squash(Motion.impact(t - land, 0.1, 5.0, 11.0)) * 1.25
	# --- the coins: a stack that grows beside the packet
	for side in ["l", "r"]:
		var base_t: float = float(p["thirteen"]) if side == "l" else float(p["three"])
		var gap := 0.04 if side == "l" else 0.07
		var pan := _pan[side] as Node3D
		var coins: Array = _coins[side]
		for i in coins.size():
			var coin := coins[i] as Node3D
			var tc: float = base_t + i * gap
			var fall := Motion.in_cubic(clampf((t - (tc - 0.17)) / 0.17, 0.0, 1.0))
			coin.visible = t > tc - 0.17
			var local := Vector3(0.175 if side == "l" else -0.175, 0.0, 0.0)
			coin.position = pan.position + local + Vector3(0, 0.014 + i * COIN_H * 1.32 + (1.0 - fall) * 0.30, 0)
			coin.rotation = Vector3(0, i * 0.7, (1.0 - fall) * 1.2)
	# --- the price board words pop on their words
	var pops := {"surf_l": float(p["surf"]), "surf": float(p["thirteen"]), "nirma_l": float(p["yours"]), "nirma": float(p["three"])}
	for key in pops:
		var lab := _price[key] as Label3D
		var k := Motion.out_back(Motion.seg(t, pops[key], pops[key] + 0.22), 2.2)
		lab.visible = t >= pops[key]
		lab.scale = Vector3.ONE * maxf(k, 0.001)
	# --- the room is alive: the fan turns, the dust drifts through the shaft
	_fan.rotation.y = t * 3.2
	var cam: Camera3D = node.get_viewport().get_camera_3d() if node.is_inside_tree() else null
	var basis := cam.global_transform.basis if cam != null else Basis()
	for i in _mote_seed.size():
		var s: Array = _mote_seed[i]
		var ph: float = s[1] + t * s[2]
		var pos: Vector3 = s[0] + Vector3(sin(ph) * 0.25, sin(ph * 0.7) * 0.15 - t * 0.02, cos(ph * 0.8) * 0.25)
		_motes.set_instance_transform(i, Transform3D(basis, pos))
	# --- the camera: a crane down from a high wide, a push in to the pans, a drift toward Patel for his grin
	var start := float(g["t"])
	var surf := float(p["surf"])
	var yours := float(p["yours"])
	var end := float(p["move_end"])
	var cam_pos := Vector3(1.5, 2.4, 7.2)
	var cam_at := Vector3(0.0, 1.4, -0.4)
	var k1 := Motion.smooth(Motion.seg(t, start + 0.05, surf - 0.1))
	cam_pos = cam_pos.lerp(Vector3(0.8, 1.6, 4.1), k1)
	cam_at = cam_at.lerp(Vector3(0.0, 1.35, -0.1), k1)
	var k2 := Motion.smooth(Motion.seg(t, surf - 0.1, yours))
	cam_pos = cam_pos.lerp(Vector3(0.0, 1.2, 2.5), k2)
	cam_at = cam_at.lerp(Vector3(0.0, 1.5, -0.1), k2)
	var k3 := Motion.smooth(Motion.seg(t, yours, end))
	cam_pos = cam_pos.lerp(Vector3(-0.05, 1.2, 2.4), k3)
	cam_at = cam_at.lerp(Vector3(0.1, 1.52, -0.1), k3)
	return {"camera": origin + cam_pos, "focus": origin + cam_at,
		"pan_l": origin + (_pan["l"] as Node3D).position, "pan_r": origin + (_pan["r"] as Node3D).position,
		"board": origin + Vector3(0, 2.45, -0.9), "counter_top": origin + Vector3(0, TOP, 0.0), "beam": origin + beam_c}


## --- the queue (line 12) and the name (line 17) callbacks to the counter -------------------------------------------
func _levels(t: float, ang: float, origin: Vector3) -> void:
	var beam_c := Vector3(0, PIVOT_Y, -0.05)
	_beam.rotation = Vector3(0, 0, ang)
	var end_l := beam_c + Vector3(-cos(ang) * ARM, -sin(ang) * ARM, 0)
	var end_r := beam_c + Vector3(cos(ang) * ARM, sin(ang) * ARM, 0)
	(_pan["l"] as Node3D).position = end_l + Vector3(0, -HANG, 0)
	(_pan["r"] as Node3D).position = end_r + Vector3(0, -HANG, 0)


func _pose_other(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	# the board is fully lettered, the fan turns, the dust drifts
	for key in _price:
		var lab := _price[key] as Label3D
		lab.visible = true
		lab.scale = Vector3.ONE
	_fan.rotation.y = t * 3.2
	var cam: Camera3D = node.get_viewport().get_camera_3d() if node.is_inside_tree() else null
	var basis := cam.global_transform.basis if cam != null else Basis()
	for i in _mote_seed.size():
		var s: Array = _mote_seed[i]
		var ph: float = s[1] + t * s[2]
		var pos: Vector3 = s[0] + Vector3(sin(ph) * 0.25, sin(ph * 0.7) * 0.15, cos(ph * 0.8) * 0.25)
		_motes.set_instance_transform(i, Transform3D(basis, pos))
	if _mode == "queue":
		return _pose_queue(g, t, ctx, origin, start)
	return _pose_name(g, t, ctx, origin, start)


func _pose_queue(g: Dictionary, t: float, ctx: Dictionary, origin: Vector3, start: float) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	_levels(t, 0.0, origin)
	var first := float(p["first"])
	var gap := float(p["gap"])
	var stack_fall := float(p["slump"])
	var patel = ctx["actor"].call(String(p["patel"]))
	var folks: Array = p["customers"]
	var pile := Vector3(0.62, TOP + 0.14, 0.0)
	for i in _fly.size():
		var ti := first + i * gap
		var customer = ctx["actor"].call(String(folks[i % folks.size()]))
		var pk := _fly[i]
		var k := Motion.seg(t, ti, ti + 0.5)
		var dest: Vector3 = (customer.global_position - origin) + Vector3(0.0, 0.62, 0.34) if customer != null else pile
		if t < ti:
			pk.position = Vector3(0.62, TOP + 0.034 + (i / 2) * 0.052, 0.12 - (i % 2) * 0.2)
			pk.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
			pk.scale = Vector3.ONE
		elif k < 1.0:
			var from := Vector3(0.62, TOP + 0.5, 0.05)
			pk.position = Motion.arc(from, dest, 0.5, Motion.smooth(k))
			pk.rotation = Vector3(-PI * 0.5 + k * 3.0, 0.0, k * 2.0)
		else:
			pk.position = dest + Vector3(0.0, sin(t * 6.0 + i) * 0.01, 0.0)
			pk.rotation = Vector3(0.0, 0.0, 0.0)
		if customer != null and t >= ti + 0.35:
			customer.aim_hand("r", origin + dest + Vector3(0.0, -0.08, 0.0), Motion.smooth(Motion.seg(t, ti + 0.35, ti + 0.6)))
	if patel != null:
		var busy := Motion.seg(t, first - 0.2, first + _fly.size() * gap)
		var bob := 0.5 + 0.5 * sin((t - first) * (TAU / gap))
		patel.aim_hand("r", origin + pile + Vector3(-0.1, 0.1 + 0.25 * bob, 0.0), busy)
	for i in _blue.size():
		var bp := _blue[i]
		var kf := Motion.out_bounce(Motion.seg(t, stack_fall + i * 0.06, stack_fall + i * 0.06 + 0.5))
		bp.rotation = Vector3(-PI * 0.5, 0.0, -1.25 * kf * (1.0 if i % 2 == 0 else -0.8))
		bp.position = Vector3(-0.78 - 0.14 * kf * (i - 2) * 0.5, TOP + 0.034 + i * 0.056 * (1.0 - kf) + 0.02 * kf, 0.05 + 0.08 * kf)
	var k0 := Motion.smooth(Motion.seg(t, start, start + 2.8))
	var cam := Vector3(0.0, 2.05, -0.62).lerp(Vector3(0.1, 1.85, -0.4), k0)
	var focus := Vector3(0.0, 0.85, 3.4).lerp(Vector3(0.1, 0.9, 3.0), k0)
	return {"camera": origin + cam, "focus": origin + focus}


func _pose_name(g: Dictionary, t: float, ctx: Dictionary, origin: Vector3, start: float) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var settle := float(p["settle"])
	var written := float(p["written"])
	var fade := float(p["fade"])
	var says := float(p["says"])
	# a level beam: the slate (left) and the yellow packet (right) balance, with one last swing as the packet is set down
	_levels(t, 0.07 * Motion.wobble(t - settle, 2.8, 4.5), origin)
	var pl := _pan["l"] as Node3D
	var pr := _pan["r"] as Node3D
	_slate.position = pl.position + Vector3(0, 0.2, 0.0)
	_slate.rotation = Vector3(-0.35, 0.0, 0.0)
	var pk := _packet["r"] as Node3D
	pk.visible = true
	pk.position = pr.position + Vector3(0, 0.034, 0)
	pk.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	pk.scale = Vector3.ONE * 1.25
	var sp := 0.052
	for i in _letters.size():
		var l := _letters[i]
		var show := Motion.out_back(Motion.seg(t, written + i * 0.07, written + i * 0.07 + 0.18), 1.8)
		var gone := Motion.smooth(Motion.seg(t, fade, fade + 0.3))
		var slot := float(i) - 3.5
		if i >= 3 and i <= 5:
			l.scale = Vector3.ONE * maxf(show * (1.0 - gone), 0.001)
		else:
			var new_idx := float(i) if i < 3 else float(i - 3)
			var new_slot := new_idx - 2.0
			slot = lerpf(slot, new_slot, gone)
			l.scale = Vector3.ONE * maxf(show, 0.001)
		l.position = Vector3(slot * sp, 0.0, 0.026)
		l.visible = t >= written + i * 0.07
	# the crowd says it: a bubble over each customer, one after another
	var folks: Array = p["customers"]
	for i in _bubbles.size():
		var who = ctx["actor"].call(String(folks[i % folks.size()]))
		var b := _bubbles[i]
		var ti := says + i * 0.16
		b.visible = who != null and t >= ti
		if who != null:
			b.position = (who.global_position - origin) + Vector3(0.0, 1.0, 0.2)
			b.scale = Vector3.ONE * maxf(Motion.out_back(Motion.seg(t, ti, ti + 0.22), 2.2), 0.001)
	# the camera: close on the balance, a slow push, then a pull back to the opening wide
	var k0 := Motion.smooth(Motion.seg(t, start, written + 1.0))
	var cam := Vector3(0.0, 1.22, 2.7).lerp(Vector3(0.0, 1.2, 2.35), k0)
	var focus := Vector3(0.0, 1.05, -0.05)
	var k1 := Motion.smooth(Motion.seg(t, fade - 0.2, says + 0.9))
	cam = cam.lerp(Vector3(0.0, 3.1, 8.6), k1)
	focus = focus.lerp(Vector3(0.0, 1.1, 0.6), k1)
	return {"camera": origin + cam, "focus": origin + focus}
