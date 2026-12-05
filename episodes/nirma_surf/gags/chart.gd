## Patel's office in the 1980s (line 13): a wood-panelled room, a big wall chart of two sales curves, a calendar running
## 1981 -> 1985 (library:display, listed separately). The blue Surf line sags while the yellow Nirma line climbs and
## crosses it; on "ahead" the yellow arrowhead lands above the blue one. Patel, in a safari suit, stands by it, smug.
##
## params: draw (the start), ahead (the arrowhead lands), end (the camera's end)
## anchors: camera, focus
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const X0 := -0.62
const X1 := 0.62
const Y0 := 1.35
const Y1 := 2.15
const N := 9                       # points per line (1981 ... 1989)

var Common
var _yellow: Array[Node3D] = []
var _blue: Array[Node3D] = []
var _head_y: Node3D
var _head_b: Node3D
var _motes := []


func _pt(i: int, v: float) -> Vector3:
	return Vector3(lerpf(X0, X1, float(i) / (N - 1)), lerpf(Y0, Y1, v), -1.66)


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "chart"))
	var wood := Kit.mat("#8a5a38", 0.7)
	Kit.box(root, Vector3(6, 0.12, 6), Vector3(0, -0.06, 0.4), Kit.mat("#b08a5a", 0.6))
	Kit.box(root, Vector3(6, 3.2, 0.14), Vector3(0, 1.6, -1.8), Kit.mat("#c9a070", 0.75))
	for i in 12:
		Kit.box(root, Vector3(0.04, 3.2, 0.16), Vector3(-2.75 + i * 0.5, 1.6, -1.79), Kit.mat("#a8764a", 0.75))
	Kit.box(root, Vector3(0.14, 3.2, 6), Vector3(-3.0, 1.6, 0.4), Kit.mat("#c9a070", 0.75))
	Kit.box(root, Vector3(0.14, 3.2, 6), Vector3(3.0, 1.6, 0.4), Kit.mat("#c9a070", 0.75))
	Kit.box(root, Vector3(6, 0.14, 6), Vector3(0, 3.2, 0.4), Kit.mat("#e8e0cc", 0.9))
	# a desk with a lamp and a telephone's worth of clutter
	Kit.box(root, Vector3(1.8, 0.08, 0.8), Vector3(-1.5, 0.78, -0.9), wood)
	for s in [-0.8, 0.8]:
		Kit.box(root, Vector3(0.08, 0.78, 0.7), Vector3(-1.5 + s, 0.39, -0.9), wood)
	Kit.cyl(root, 0.07, 0.1, 0.03, Vector3(-1.9, 0.83, -0.9), Common.brass(), 16)
	Kit.cyl(root, 0.012, 0.012, 0.3, Vector3(-1.9, 0.98, -0.9), Common.brass(), 8)
	Kit.cyl(root, 0.14, 0.05, 0.12, Vector3(-1.9, 1.17, -0.9), Kit.mat("#2f6e63", 0.5, 0.2), 16)
	Kit.box(root, Vector3(0.4, 0.04, 0.3), Vector3(-1.4, 0.84, -0.9), Kit.mat("#f2efe4", 0.9))
	# the wall chart: a frame, a pale board, gridlines, a year axis
	Kit.box(root, Vector3(1.6, 1.16, 0.06), Vector3(0, 1.75, -1.74), Kit.mat("#5a3a22", 0.7))
	Kit.box(root, Vector3(1.5, 1.06, 0.02), Vector3(0, 1.75, -1.7), Kit.mat("#f6f1e0", 0.95))
	Kit.text(root, "SALES OF WASHING POWDER", 0.07, "#3a3a38", Vector3(0, 2.26, -1.685))
	for k in 5:
		Kit.box(root, Vector3(1.28, 0.006, 0.004), Vector3(0, lerpf(Y0, Y1, k / 4.0), -1.688), Kit.mat("#d6cfba", 0.9))
	for i in N:
		var yr := 1981 + i
		if i % 2 == 0:
			Kit.text(root, str(yr), 0.05, "#5a5a56", Vector3(lerpf(X0, X1, float(i) / (N - 1)), 1.26, -1.685))
	# two polylines: Surf (blue) drifting down, Nirma (yellow) climbing past it
	var surf := [0.72, 0.74, 0.7, 0.62, 0.52, 0.42, 0.34, 0.3, 0.26]
	var nirma := [0.18, 0.24, 0.32, 0.45, 0.58, 0.68, 0.78, 0.86, 0.92]
	for i in N - 1:
		var seg_b := Kit.rod(root, _pt(i, surf[i]), _pt(i + 1, surf[i + 1]), 0.012, Kit.mat("#2f6ed6", 0.5), 8)
		var seg_y := Kit.rod(root, _pt(i, nirma[i]), _pt(i + 1, nirma[i + 1]), 0.014, Kit.mat("#f2c30f", 0.5), 8)
		_blue.append(seg_b)
		_yellow.append(seg_y)
	_head_b = Kit.cyl(root, 0.0, 0.045, 0.1, _pt(N - 1, surf[N - 1]) + Vector3(0.02, -0.03, 0.0), Kit.mat("#2f6ed6", 0.5), 12, Vector3(0, 0, 2.0))
	_head_y = Kit.cyl(root, 0.0, 0.05, 0.11, _pt(N - 1, nirma[N - 1]) + Vector3(0.03, 0.04, 0.0), Kit.mat("#f2c30f", 0.5), 12, Vector3(0, 0, -1.1))
	Kit.omni(root, Vector3(0.0, 2.9, 1.2), "#fff0d8", 1.6, 6.0, false, 0.3)
	Kit.omni(root, Vector3(1.5, 1.7, 2.4), "#ffe2b8", 1.0, 6.0, false, 0.2)
	_motes = Common.motes(root, 70, Vector3(-1.8, 0.6, -1.0), Vector3(1.8, 2.6, 1.6), 0.014, Color(1, 0.92, 0.78), 0.25, "chart_motes")
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var ahead := float(p["ahead"])
	var span := maxf(ahead - start - 0.2, 0.5)
	for i in N - 1:
		var k := Motion.seg(t, start + 0.15 + span * float(i) / (N - 1), start + 0.15 + span * float(i + 1) / (N - 1))
		_blue[i].visible = k > 0.0
		_yellow[i].visible = k > 0.0
	_head_b.visible = t >= start + 0.15 + span
	var land := Motion.out_back(Motion.seg(t, ahead - 0.05, ahead + 0.25), 2.2)
	_head_y.visible = t >= ahead - 0.05
	_head_y.scale = Vector3.ONE * maxf(land, 0.001)
	Common.drift(_motes, node, t, 0.01)
	var k0 := Motion.smooth(Motion.seg(t, start, float(p["end"])))
	var cam := Vector3(0.7, 1.75, 3.4).lerp(Vector3(0.3, 1.72, 1.85), k0)
	var focus := Vector3(0.0, 1.7, -1.0).lerp(Vector3(0.15, 1.65, -0.9), k0)
	return {"camera": origin + cam, "focus": origin + focus}
