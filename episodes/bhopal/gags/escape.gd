## Old Bhopal, a couple of km south of the plant, about 1 a.m. on 3 December 1984 (line 19; research K8): Keswani's
## lane. He ties wet handkerchiefs over his family's faces; his brother takes their parents on one two-wheeler, he takes
## his wife and sister on his Lambretta, toward Idgah Hills (we do not show the destination).
##
## Local frame: the lane runs along z (the riders leave toward -z), 6 m wide; Keswani's door at (2.9, 0, 0) on the +x
## side, facing -x. The haze of gas lies low in the lane.
## params:
##   cloths: [{actor, from}]                 a wet white handkerchief on that actor's face from `from` (grows 0.2 s)
##   tie:    {actor, target, from, to}       `actor`'s hands at the back of `target`'s head, tugging the knot
##   ride:   [{scooter: 0|1, from, to, dist, riders: [actor, ...]}]  scooter rolls `dist` m toward -z (eased in);
##           riders sit on it (the first drives, hands on the bars)
##   haze:   0..1                            gas haze density (default 0.6)
## Anchors: door, scooter_0, scooter_1
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const DOOR := Vector3(2.9, 0, 0)
const PARK := [Vector3(-0.7, 0, -1.6), Vector3(-2.0, 0, -3.0)]   # Keswani's Lambretta, his brother's scooter
const SEATS := [Vector3(0.12, 0.74, 0), Vector3(0.42, 0.74, 0), Vector3(0.7, 0.78, 0)]   # model local: front is -x
const BARS := Vector3(-0.6, 0.98, 0.0)

var scooters: Array = []
var cloth_mat: StandardMaterial3D
var knot_mesh: SphereMesh
var cloths := {}
var haze_mat: ShaderMaterial
var haze: Array = []


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "escape"
	_lane(root)
	for i in 2:
		var s := Kit.model("godot/assets/sketchfab_lambretta/lambretta.glb")
		s.name = "scooter_%d" % i
		s.position = PARK[i]
		s.rotation.y = -PI / 2
		root.add_child(s)
		scooters.append(s)
	# the brother's is a different scooter: same body, repainted
	_recolour(scooters[1], Color("#b8452f"))
	cloth_mat = Kit.mat(Color("#f1efe8"), 0.95).duplicate()      # our own copy: Kit materials are shared
	cloth_mat.emission_enabled = true
	cloth_mat.emission = Color("#d9d6cc")
	cloth_mat.emission_energy_multiplier = 0.35
	_haze(root)
	return root


func _recolour(n: Node, c: Color) -> void:
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		for k in mi.get_surface_override_material_count():
			var base := mi.mesh.surface_get_material(k)
			if base is StandardMaterial3D:
				var dup := (base as StandardMaterial3D).duplicate() as StandardMaterial3D
				dup.albedo_color = c
				mi.set_surface_override_material(k, dup)


func _lane(root: Node3D) -> void:
	var d := Node3D.new()
	d.name = "lane"
	root.add_child(d)
	var r := Kit.rng("old_bhopal_lane")
	# the lane: packed earth with a cement strip down the middle and an open drain at each side
	Kit.box(d, Vector3(40, 0.1, 90), Vector3(0, -0.05, -20), Kit.mat(Color("#6b5a48"), 0.95))
	Kit.box(d, Vector3(1.6, 0.02, 90), Vector3(0.3, 0.01, -20), Kit.mat(Color("#8a8478"), 0.9))
	for sx in [-2.75, 2.75]:
		Kit.box(d, Vector3(0.35, 0.03, 90), Vector3(sx, 0.015, -20), Kit.mat(Color("#2e2a26"), 0.6))
	# houses on both sides: two and three storeys, limewash in old-Bhopal colours, jharokhas, shuttered shops
	var walls := ["#7fa7b8", "#d99a8a", "#d9b562", "#9fbf9a", "#c9a3c4", "#e0d6c2", "#8fb3a0"]
	var wood := Kit.mat(Color("#4a2f1d"), 0.8)
	var shutter := Kit.mat(Color("#5f6a70"), 0.5, 0.4)
	for side in [-1.0, 1.0]:
		var z := 14.0
		var k := 0
		while z > -62.0:
			var w := r.randf_range(4.0, 6.5)
			var h: float = [6.2, 6.2, 9.0][r.randi() % 3] if not (side > 0 and z > 2.0 and z - w < -2.0) else 6.6
			var col := Color(walls[(k + (3 if side > 0 else 0)) % walls.size()])
			var cz: float = z - w / 2
			var face: float = side * 3.0
			var hm := Kit.mat(col.darkened(r.randf_range(0.0, 0.15)), 0.95)
			Kit.box(d, Vector3(5.0, h, w - 0.08), Vector3(face + side * 2.5, h / 2, cz), hm)
			Kit.box(d, Vector3(0.25, 0.3, w), Vector3(face, h + 0.15, cz), Kit.mat(col.darkened(0.3), 0.9))   # parapet
			# ground floor: a door or a shop shutter
			var door_z := cz + r.randf_range(-0.8, 0.8)
			if side > 0 and absf(cz) < 2.5:
				door_z = DOOR.z
			if r.randf() < 0.4 and not (side > 0 and absf(cz) < 2.5):
				Kit.box(d, Vector3(0.06, 2.3, 2.4), Vector3(face - side * 0.03, 1.15, door_z), shutter)
			else:
				Kit.box(d, Vector3(0.08, 2.1, 1.0), Vector3(face - side * 0.04, 1.05, door_z), wood)
				Kit.box(d, Vector3(0.1, 0.1, 1.2), Vector3(face - side * 0.05, 2.15, door_z), Kit.mat(Color("#2a1d14"), 0.8))
			# first floor: a jharokha (a carved wooden balcony on brackets) or two shuttered windows
			if r.randf() < 0.55:
				var jz := cz + r.randf_range(-0.6, 0.6)
				Kit.box(d, Vector3(0.7, 0.9, 1.7), Vector3(face - side * 0.35, 3.6, jz), wood)
				Kit.box(d, Vector3(0.75, 0.12, 1.9), Vector3(face - side * 0.37, 4.1, jz), Kit.mat(Color("#3a2416"), 0.8))
				Kit.box(d, Vector3(0.04, 0.5, 1.2), Vector3(face - side * 0.71, 3.7, jz), Kit.lit(Color("#ffc46e"), 0.8) if r.randf() < 0.5 else wood)
				for b in [-0.6, 0.6]:
					Kit.box(d, Vector3(0.5, 0.12, 0.1), Vector3(face - side * 0.25, 3.1, jz + b), wood, Vector3(0, 0, side * 0.6))
			else:
				for wz in [-0.9, 0.9]:
					var lit := r.randf() < 0.45
					Kit.box(d, Vector3(0.06, 1.0, 0.7), Vector3(face - side * 0.03, 3.7, cz + wz), Kit.lit(Color("#ffc46e"), 1.1) if lit else wood)
			if h > 7.0:
				Kit.box(d, Vector3(0.06, 0.9, 0.6), Vector3(face - side * 0.03, 6.6, cz), wood)
			# a wire and a sign now and then
			if r.randf() < 0.3:
				Kit.box(d, Vector3(0.05, 0.5, 1.8), Vector3(face - side * 0.06, 2.55, cz), Kit.mat(Color(["#c0392b", "#1f6f8b", "#e2b23a"][r.randi() % 3]), 0.7))
			z -= w
			k += 1
	# Keswani's door: lit inside, a bulb over it
	Kit.box(d, Vector3(0.04, 2.05, 0.95), Vector3(DOOR.x - 0.02, 1.03, DOOR.z), Kit.lit(Color("#ffcf86"), 1.5))
	Kit.ball(d, 0.06, Vector3(DOOR.x - 0.25, 2.45, DOOR.z), Kit.lit(Color("#ffd9a0"), 6.0), 10)
	Kit.omni(d, Vector3(DOOR.x - 0.6, 2.4, DOOR.z), Color("#ffc27a"), 2.2, 7.0, true)
	# the neighbour's lit doorway across the lane fills their faces
	Kit.box(d, Vector3(0.04, 2.05, 0.95), Vector3(-2.98, 1.03, 0.8), Kit.lit(Color("#ffcf86"), 1.2))
	Kit.omni(d, Vector3(-2.2, 1.7, 0.6), Color("#ffd2a0"), 1.1, 6.0, false)
	# a lamp pole down the lane and a minaret over the roofs at the far end (old Bhopal's skyline)
	var pole := Kit.mat(Color("#5d6166"), 0.5, 0.5)
	for lz in [-14.0, -34.0]:
		Kit.cyl(d, 0.06, 0.08, 5.6, Vector3(-2.6, 2.8, lz), pole, 8)
		Kit.ball(d, 0.12, Vector3(-1.9, 5.5, lz), Kit.lit(Color("#ffb257"), 5.0), 10)
		Kit.omni(d, Vector3(-1.9, 5.2, lz), Color("#ffa148"), 2.6, 13.0, false)
	var stone := Kit.mat(Color("#c9b9a6"), 0.9)
	Kit.cyl(d, 0.9, 1.1, 22.0, Vector3(-5.0, 11.0, -72.0), stone, 16)
	Kit.cyl(d, 1.3, 1.3, 0.5, Vector3(-5.0, 15.0, -72.0), stone, 16)
	Kit.ball(d, 1.0, Vector3(-5.0, 22.6, -72.0), stone, 16)
	Kit.cyl(d, 0.05, 0.02, 1.6, Vector3(-5.0, 24.0, -72.0), Kit.mat(Color("#d8b25a"), 0.4, 0.8), 6)
	# a cycle against a wall, pots by a door, a charpoy stood on end
	Kit.box(d, Vector3(0.9, 1.9, 0.08), Vector3(-2.9, 0.95, 4.5), Kit.mat(Color("#7a5232"), 0.9), Vector3(0, 0.0, 0.08))
	for j in 3:
		Kit.ball(d, 0.22, Vector3(2.55, 0.2, 2.2 + j * 0.5), Kit.mat(Color("#a0522d"), 0.8), 12, Vector3(1, 1.1, 1))


func _haze(root: Node3D) -> void:
	haze_mat = ShaderMaterial.new()
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode depth_draw_never, cull_back, diffuse_lambert_wrap, specular_disabled;
uniform float strength = 0.5;
void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = vec3(0.82, 0.86, 0.78);
	ALPHA = clamp(pow(facing, 2.5) * strength, 0.0, 1.0);
	BACKLIGHT = vec3(0.5);
}
"""
	haze_mat.shader = s
	var sm := SphereMesh.new()
	sm.radial_segments = 16
	sm.rings = 8
	sm.material = haze_mat
	var r := Kit.rng("lane_haze")
	for i in 70:
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rad := r.randf_range(1.6, 3.2)
		mi.position = Vector3(r.randf_range(-2.6, 2.6), r.randf_range(0.2, 1.6), r.randf_range(-60.0, 12.0))
		mi.scale = Vector3(rad * 1.2, rad * 0.45, rad * 1.6)
		mi.set_meta("p0", mi.position)
		root.add_child(mi)
		haze.append(mi)


func _cloth(id: String) -> Node3D:
	if cloths.has(id):
		return cloths[id]
	var n := Node3D.new()
	n.name = "cloth_" + id
	# handkerchiefs in the colours people had: pale blue, cream check, green, rose; wet, so a shade darker
	var cols := ["#9fb9d8", "#e3d49a", "#a9c9a0", "#d9a3a8", "#b4c3d6"]
	var m := cloth_mat.duplicate() as StandardMaterial3D
	m.albedo_color = Color(cols[absi(id.hash()) % cols.size()])
	m.emission = m.albedo_color.darkened(0.3)
	m.next_pass = Kit.mat(Color("#1c1a18"), 1.0)
	(m.next_pass as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_FRONT
	(m.next_pass as StandardMaterial3D).grow = true
	(m.next_pass as StandardMaterial3D).grow_amount = 0.004
	(m.next_pass as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	Kit.ball(n, 1.0, Vector3.ZERO, m, 20, Vector3(0.62, 0.4, 0.34))
	Kit.ball(n, 0.16, Vector3(0, 0.05, -1.92), m, 10, Vector3(1.0, 0.8, 0.7))     # the knot at the back
	Kit.ball(n, 0.1, Vector3(-0.08, -0.12, -2.0), m, 8, Vector3(0.5, 1.6, 0.5))   # its tail
	cloths[id] = n
	return n


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var hz := float(p.get("haze", 0.6))
	haze_mat.set_shader_parameter("strength", 0.42 * hz)
	for mi in haze:
		var p0: Vector3 = mi.get_meta("p0")
		mi.position = p0 + Vector3(0.4 * sin(t * 0.21 + p0.z), 0, 0.6 * t)
	# scooters roll away toward -z, eased in like a real pull-away
	var at_rest := [PARK[0], PARK[1]]
	for rd in p.get("ride", []):
		var i := int(rd["scooter"])
		var k := clampf((t - float(rd["from"])) / maxf(0.01, float(rd["to"]) - float(rd["from"])), 0.0, 1.0)
		var go := float(rd.get("dist", 12.0)) * k * k
		var sc := scooters[i] as Node3D
		sc.position = PARK[i] + Vector3(0, 0, -go)
		sc.rotation = Vector3(0, -PI / 2, 0.02 * sin(t * 9.0 + i) * minf(1.0, k * 6.0))    # a little bounce on the ruts
		at_rest[i] = sc.position
		var riders: Array = rd.get("riders", [])
		for j in riders.size():
			var a = ctx["actor"].call(String(riders[j]))
			if a == null:
				continue
			var seat: Vector3 = sc.to_global(SEATS[mini(j, 2)])
			a.perch(seat, 0.12 if j == 0 else 0.05)
			a.place_hips(seat + Vector3(0, 0.07, 0), 0.18)
			var fwd := sc.global_transform.basis * Vector3(-1, 0, 0)
			a.aim_foot("l", sc.to_global(SEATS[mini(j, 2)] + Vector3(-0.28, -0.6, -0.16)), Vector3(0, 0.7, 0) + fwd)
			a.aim_foot("r", sc.to_global(SEATS[mini(j, 2)] + Vector3(-0.28, -0.6, 0.16)), Vector3(0, 0.7, 0) + fwd)
			if j == 0:
				a.aim_hand("l", sc.to_global(BARS + Vector3(0, 0, 0.27)), 1.0)
				a.aim_hand("r", sc.to_global(BARS + Vector3(0, 0, -0.27)), 1.0)
			else:      # hold on to the one in front
				var front = ctx["actor"].call(String(riders[j - 1]))
				if front != null:
					var c: Vector3 = front.bone_world("spine_02")
					a.aim_hand("l", c + Vector3(0.12, -0.05, 0), 0.8)
					a.aim_hand("r", c + Vector3(-0.12, -0.05, 0), 0.8)
	# the knot: his hands at the back of her head, tugging
	for tk in ["tie", "tie2"]:
		if not p.has(tk):
			continue
		var tie: Dictionary = p[tk]
		var a = ctx["actor"].call(String(tie["actor"]))
		var b = ctx["actor"].call(String(tie["target"]))
		if a != null and b != null and t >= float(tie["from"]) and t <= float(tie["to"]):
			var hp: Vector3 = b.anchor_points()[String(tie["target"]) + ".head"]["pos"]
			var bf: Vector3 = b.anchor_points()[String(tie["target"])]["forward"]
			var side := Vector3(bf.z, 0, -bf.x)
			var tug: float = 0.03 * sin((t - float(tie["from"])) * 14.0)
			var back: Vector3 = hp - bf * (b._head_r * 0.95) + Vector3.UP * (-0.05 + tug)
			var w: float = Motion.smooth(clampf((t - float(tie["from"])) / 0.25, 0.0, 1.0)) * Motion.smooth(clampf((float(tie["to"]) - t) / 0.2, 0.0, 1.0))
			a.aim_hand("l", back + side * 0.07, w)
			a.aim_hand("r", back - side * 0.07, w)
	# the handkerchiefs
	for c in p.get("cloths", []):
		var id := String(c["actor"])
		var a = ctx["actor"].call(id)
		var cl := _cloth(id)
		if cl.get_parent() == null:
			node.add_child(cl)
		var k := clampf((t - float(c["from"])) / 0.2, 0.0, 1.0)
		cl.visible = a != null and a.visible and k > 0.0
		if not cl.visible:
			continue
		var ap: Dictionary = a.anchor_points()
		var hp: Vector3 = ap[id + ".head"]["pos"]
		var f: Vector3 = ap[id]["forward"]
		var hr: float = a._head_r
		cl.global_transform = Transform3D(Basis(Vector3.UP, atan2(f.x, f.z)).scaled(Vector3.ONE * hr * lerpf(0.6, 1.0, Motion.smooth(k))),
			hp + Vector3.UP * (-hr * 0.36) + f * (hr * 0.78))
	return {"door": node.to_global(DOOR + Vector3(-0.6, 1.2, 0)), "scooter_0": node.to_global(at_rest[0] + Vector3(0, 1.0, 0)),
		"scooter_1": node.to_global(at_rest[1] + Vector3(0, 1.0, 0))}
