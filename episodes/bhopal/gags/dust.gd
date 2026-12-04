## The control room today (the last shot, line 25): the same four safety tiles from the hook, dead under dust. Dust
## motes turn in a shaft of daylight from a broken roof sheet; cobwebs in the corners of the panel; a fallen ceiling
## board on the floor. Place at the panel face (gags/plant.gd anchors: FX, PZ); local -x is into the panel.
## Anchors: shaft
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")

const N := 70

var motes: Array = []


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "dust"
	var r := Kit.rng("cr_dust")
	# the shaft: a spot from high up and the motes inside it
	Kit.spot(root, Vector3(1.6, 3.6, 1.4), Vector3(0.1, 1.1, 0.0), Color("#ffe8c4"), 6.0, 6.0, 16.0)
	var mm := Kit.lit(Color("#f3e6cf"), 0.35)
	for i in N:
		var m := Kit.ball(root, 0.0018 + 0.0022 * r.randf(), Vector3.ZERO, mm, 6)
		var u := r.randf()
		m.set_meta("s", [u, r.randf_range(-0.2, 0.2), r.randf_range(-0.2, 0.2), r.randf_range(0, TAU), r.randf_range(0.2, 0.6)])
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		motes.append(m)
	# grime: a brown film of dust over the panel face, thicker toward the bottom
	Kit.quad(root, Vector2(3.0, 2.2), Vector3(0.012, 1.2, 0.0), Kit.mat(Color(0.42, 0.37, 0.3, 0.4), 1.0), Vector3(0, PI / 2, 0))
	Kit.quad(root, Vector2(3.0, 0.8), Vector3(0.014, 0.55, 0.0), Kit.mat(Color(0.35, 0.3, 0.24, 0.35), 1.0), Vector3(0, PI / 2, 0))
	# cobwebs: thin grey threads fanned across the panel's top corners
	var web := Kit.mat(Color(0.85, 0.85, 0.82, 0.35), 1.0)
	for c in [Vector3(0.05, 2.1, -1.2), Vector3(0.05, 2.1, 1.2)]:
		for k in 7:
			var a := float(k) / 6.0 * PI / 2
			var sz := -1.0 if c.z > 0 else 1.0
			Kit.rod(root, c, c + Vector3(0.02, -0.35 * sin(a), sz * 0.35 * cos(a)), 0.0015, web, 4)
	# a fallen ceiling board and plaster crumbs on the floor in front of the panel
	Kit.box(root, Vector3(1.2, 0.02, 0.6), Vector3(1.4, 0.06, -0.4), Kit.mat(Color("#b9b2a2"), 0.95), Vector3(0.08, 0.5, 0.12))
	for k in 30:
		Kit.ball(root, 0.02 + 0.03 * r.randf(), Vector3(r.randf_range(0.4, 2.2), 0.01, r.randf_range(-1.2, 1.0)), Kit.mat(Color("#cfc8b8"), 0.95), 6, Vector3(1, 0.4, 1))
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	# the motes drift slowly down the shaft (from the roof toward the tiles) and turn
	var a := Vector3(1.6, 3.6, 1.4)
	var b := Vector3(0.1, 1.1, 0.0)
	for m in motes:
		var s: Array = m.get_meta("s")
		var u := fmod(float(s[0]) + t * 0.02 * float(s[4]), 1.0)
		var p := a.lerp(b, 0.25 + 0.75 * u)
		var w := float(s[3]) + t * float(s[4])
		m.position = p + Vector3(float(s[1]) + 0.05 * sin(w), 0.04 * cos(w * 1.3), float(s[2]) + 0.05 * cos(w)) * (0.4 + u)
	return {"shaft": node.to_global(Vector3(0.6, 1.6, 0.4))}
