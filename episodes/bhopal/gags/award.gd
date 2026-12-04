## 1985: the B.D. Goenka Award for Excellence in Journalism (lines 22-23; research K9). A hall with a stage, the
## award's banner, stage light in haze, rows of chairs for the audience (seated actors placed by make_episode.py at
## the `seat_<row>_<col>` positions below). The plaque passes from the presenter's hands to Keswani's on "award"; on
## "spectacular failure" he holds it low and looks down at it.
##
## Local frame: the audience faces -z; the stage front edge at z -2, its floor at STAGE_Y; Keswani's mark at MARK.
## params:
##   giver, taker: actor ids
##   handover: {from, to}       the plaque travels from the giver's hands to the taker's
##   low: t                     from t the taker holds it low, in front of his belly
## Anchors: mark, plaque, banner
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const STAGE_Y := 0.75
const MARK := Vector3(0.0, STAGE_Y, -3.0)
const GIVER := Vector3(-0.75, STAGE_Y, -3.05)
const ROWS := 5
const COLS := 8

var plaque: Node3D


static func seat(row: int, col: int) -> Vector3:
	var gap := 1.2 if col >= COLS / 2 else 0.0              # an aisle down the middle
	return Vector3(-4.6 + col * 1.05 + gap, 0.0, 0.6 + row * 1.15)


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "award"
	var r := Kit.rng("award_hall")
	# the hall: a long room, cream walls with wood panelling, a red carpet aisle
	Kit.box(root, Vector3(16, 0.1, 22), Vector3(0, -0.04, 2.0), Kit.mat(Color("#6e4f3a"), 0.8))
	Kit.box(root, Vector3(1.1, 0.01, 12), Vector3(0.0, 0.012, 4.0), Kit.mat(Color("#8e1f26"), 0.95))
	var wall := Kit.mat(Color("#e9dcc4"), 0.95)
	var panel := Kit.mat(Color("#5b3a26"), 0.7)
	Kit.box(root, Vector3(16, 7, 0.3), Vector3(0, 3.5, -5.6), Kit.mat(Color("#3b1d22"), 0.9))     # back wall behind the stage
	for sx in [-8.0, 8.0]:
		Kit.box(root, Vector3(0.3, 7, 22), Vector3(sx, 3.5, 2.0), wall)
		Kit.box(root, Vector3(0.32, 1.2, 22), Vector3(sx, 0.6, 2.0), panel)
		for wz in [-1.0, 3.0, 7.0]:      # tall windows with heavy curtains, drawn
			Kit.box(root, Vector3(0.34, 3.2, 1.3), Vector3(sx, 3.4, wz), Kit.mat(Color("#7d1f2a"), 0.95))
	Kit.box(root, Vector3(16, 0.3, 22), Vector3(0, 7.0, 2.0), Kit.mat(Color("#d8cdb8"), 0.95))
	# the stage: a wooden platform with a skirt, steps in front, a velvet backdrop and side drapes
	Kit.box(root, Vector3(10, STAGE_Y, 3.6), Vector3(0, STAGE_Y / 2, -3.8), Kit.mat(Color("#7a5236"), 0.7))
	Kit.box(root, Vector3(10.02, STAGE_Y - 0.05, 0.02), Vector3(0, STAGE_Y / 2, -1.99), Kit.mat(Color("#1f3c6e"), 0.9))
	for st in 3:
		Kit.box(root, Vector3(1.4, STAGE_Y * (st + 1) / 4.0, 0.3), Vector3(3.6, STAGE_Y * (st + 1) / 8.0, -1.85 + (2 - st) * 0.3), Kit.mat(Color("#6a4630"), 0.7))
	Kit.box(root, Vector3(10, 4.6, 0.1), Vector3(0, STAGE_Y + 2.3, -5.4), Kit.mat(Color("#7a1a24"), 0.95))
	for sx in [-4.6, 4.6]:
		Kit.box(root, Vector3(0.9, 4.6, 0.2), Vector3(sx, STAGE_Y + 2.3, -5.2), Kit.mat(Color("#94222e"), 0.95))
	# the banner (the award's name, as on the 1985 stage)
	var ban := Node3D.new()
	ban.name = "banner"
	ban.position = Vector3(0, STAGE_Y + 3.15, -5.3)
	root.add_child(ban)
	Kit.box(ban, Vector3(6.4, 1.3, 0.03), Vector3.ZERO, Kit.mat(Color("#f3ead2"), 0.9))
	Kit.box(ban, Vector3(6.5, 0.06, 0.04), Vector3(0, 0.66, 0), Kit.mat(Color("#b8862e"), 0.4, 0.6))
	Kit.box(ban, Vector3(6.5, 0.06, 0.04), Vector3(0, -0.66, 0), Kit.mat(Color("#b8862e"), 0.4, 0.6))
	Kit.text(ban, "B.D. GOENKA AWARD", 0.34, Color("#7a1a24"), Vector3(0, 0.24, 0.02), Vector3.ZERO, true)
	Kit.text(ban, "FOR EXCELLENCE IN JOURNALISM  ·  1985", 0.2, Color("#3b2a1a"), Vector3(0, -0.22, 0.02), Vector3.ZERO, true)
	# marigold strings along the stage edge and a table with a white cloth, flowers, the other plaques
	var mari := Kit.mat(Color("#f29a1d"), 0.8)
	for j in 40:
		var x := -4.9 + j * 0.25
		Kit.ball(root, 0.05, Vector3(x, STAGE_Y - 0.08 - 0.12 * sin(PI * fmod(j / 8.0, 1.0)), -1.97), mari, 8)
	Kit.box(root, Vector3(1.8, 0.75, 0.7), Vector3(-3.0, STAGE_Y + 0.375, -4.2), Kit.mat(Color("#f4f2ec"), 0.95))
	Kit.ball(root, 0.22, Vector3(-3.4, STAGE_Y + 0.9, -4.2), mari, 12, Vector3(1, 0.8, 1))
	for j in 3:
		Kit.box(root, Vector3(0.28, 0.36, 0.04), Vector3(-2.9 + j * 0.35, STAGE_Y + 0.93, -4.3), Kit.mat(Color("#4a2c1a"), 0.6), Vector3(-0.2, 0, 0))
	# a microphone on a stand at his mark
	var steel := Kit.mat(Color("#2a2c30"), 0.4, 0.7)
	var mic := MARK + Vector3(0.42, 0, 0.42)
	Kit.cyl(root, 0.012, 0.012, 1.25, mic + Vector3(0, 0.625, 0), steel, 8)
	Kit.cyl(root, 0.14, 0.16, 0.03, mic + Vector3(0, 0.015, 0), steel, 16)
	Kit.rod(root, mic + Vector3(0, 1.25, 0), mic + Vector3(-0.22, 1.32, -0.12), 0.01, steel)
	Kit.cyl(root, 0.025, 0.03, 0.15, mic + Vector3(-0.26, 1.34, -0.14), steel, 10, Vector3(-0.6, 0, 0.9))
	# rows of chairs (folding steel chairs with cane seats), the front row with white covers for the guests
	for row in ROWS:
		for col in COLS:
			var c := Node3D.new()
			c.position = seat(row, col)
			root.add_child(c)
			var cover := row == 0
			var sm := Kit.mat(Color("#f2efe6") if cover else Color("#b58b52"), 0.9)
			Kit.box(c, Vector3(0.46, 0.05, 0.44), Vector3(0, 0.44, 0), sm)
			Kit.box(c, Vector3(0.46, 0.5, 0.05), Vector3(0, 0.72, 0.22), Kit.mat(Color("#f2efe6"), 0.9) if cover else steel)
			for lx in [-0.2, 0.2]:
				for lz in [-0.18, 0.18]:
					Kit.box(c, Vector3(0.025, 0.44, 0.025), Vector3(lx, 0.22, lz), steel)
	# light: two follow spots from the back of the hall cutting the haze, warm footlights, a cool fill from above
	for sx in [-3.0, 3.0]:
		Kit.spot(root, Vector3(sx, 6.4, 9.5), MARK + Vector3(0, 1.2, 0), Color("#ffe6c4"), 4.5, 22.0, 9.0)
	Kit.spot(root, Vector3(0, 6.5, -1.0), MARK + Vector3(0, 0.5, 0), Color("#cfe0ff"), 2.0, 9.0, 40.0)
	Kit.spot(root, Vector3(0.5, STAGE_Y + 3.6, -5.0), MARK + Vector3(0, 1.6, 0), Color("#ffd9a8"), 3.0, 6.0, 25.0)   # a rim from behind
	Kit.omni(root, Vector3(0, STAGE_Y + 0.3, -1.6), Color("#ffc98a"), 1.2, 4.0, false)
	for j in 6:     # hanging lamps over the audience, dimmed
		Kit.ball(root, 0.16, Vector3(-4.5 + (j % 3) * 4.5, 5.6, 1.5 + (j / 3) * 4.0), Kit.lit(Color("#ffd9a0"), 1.6), 12)
	Kit.omni(root, Vector3(0, 5.2, 3.5), Color("#ffd29a"), 1.2, 12.0, false)
	# the plaque: walnut with a brass plate
	plaque = Node3D.new()
	plaque.name = "plaque"
	root.add_child(plaque)
	Kit.box(plaque, Vector3(0.3, 0.38, 0.03), Vector3.ZERO, Kit.mat(Color("#4a2a18"), 0.5))
	Kit.box(plaque, Vector3(0.22, 0.24, 0.006), Vector3(0, 0.02, 0.017), Kit.mat(Color("#c9a24a"), 0.3, 0.85))
	Kit.box(plaque, Vector3(0.18, 0.02, 0.002), Vector3(0, 0.1, 0.021), Kit.mat(Color("#5a4420"), 0.6))
	Kit.box(plaque, Vector3(0.14, 0.012, 0.002), Vector3(0, 0.05, 0.021), Kit.mat(Color("#5a4420"), 0.6))
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var giver = ctx["actor"].call(String(p.get("giver", "")))
	var taker = ctx["actor"].call(String(p.get("taker", "")))
	var hv: Dictionary = p.get("handover", {"from": 0.0, "to": 0.0})
	var k := clampf((t - float(hv["from"])) / maxf(0.01, float(hv["to"]) - float(hv["from"])), 0.0, 1.0)
	var e := Motion.smooth(k)
	# held at chest height in front of the giver -> between them (an arc) -> in front of the taker
	var a := GIVER + Vector3(0.3, 0.78, 0.28)
	var b := MARK + Vector3(-0.02, 0.76, 0.32)
	var pos := a.lerp(b, e) + Vector3(0, 0.06 * sin(PI * e), 0.05 * sin(PI * e))
	var low := t >= float(p.get("low", INF))
	if low:
		var kl := Motion.smooth(clampf((t - float(p["low"])) / 0.5, 0.0, 1.0))
		pos = b.lerp(MARK + Vector3(0.0, 0.62, 0.28), kl)
		plaque.rotation = Vector3(lerpf(0.0, -0.9, kl), 0, 0)      # face up toward him: he reads it
	else:
		plaque.rotation = Vector3(0, lerpf(0.5, 0.0, e), 0)
	plaque.position = pos
	var gw := 1.0 - Motion.smooth(clampf((k - 0.55) / 0.3, 0.0, 1.0))      # the giver lets go after the taker has it
	var tw := Motion.smooth(clampf((k - 0.35) / 0.3, 0.0, 1.0))
	var side := plaque.global_transform.basis.x.normalized()
	var c := plaque.global_position
	if giver != null and gw > 0.0:
		giver.aim_hand("l", c - side * 0.15, gw)
		giver.aim_hand("r", c + side * 0.15, gw)
	if taker != null and tw > 0.0:
		taker.aim_hand("l", c - side * 0.15, tw)
		taker.aim_hand("r", c + side * 0.15, tw)
	return {"mark": node.to_global(MARK + Vector3(0, 1.2, 0)), "plaque": c, "banner": node.to_global(Vector3(0, STAGE_Y + 3.15, -5.3))}
