## Courtrooms and a statement podium: the 1997 judgment stamped (India), the CBI's denial at a podium, an evidence
## table with nothing on it, and a pale Danish court where the extradition file is pushed back and three judges close
## their folders with no verdict.
##
## Local frame: JUDGMENT at x 0 (desk top y 0.9), PODIUM x +20, EVIDENCE x +40, DANISH bench x +60 (judges behind the
## bench at z -1.2 facing +z; bench top y 1.05).
##
## params (times): stamp, denied, refuse [t, t], pending (the undecided sitting: file unstamped), close; actors: spokesman, judge
## anchors: judgment, podium, evidence, file, bench
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const PODIUM := Vector3(20.0, 0.0, 0.0)
const EVID := Vector3(40.0, 0.0, 0.0)
const DK := Vector3(60.0, 0.0, 0.0)

var C
var _p := {}
var _stamp: Node3D
var _mark: Node3D
var _gavel: Node3D
var _sheet: Node3D
var _denied: Node3D
var _file: Node3D
var _refused: Node3D
var _dkstamp: Node3D
var _folders: Array = []
var _dust: Array = []


func _stamp_block(parent: Node3D) -> Node3D:
	var n = C.node(parent)
	Kit.box(n, Vector3(0.44, 0.07, 0.16), Vector3(0, 0.035, 0), Kit.mat("#1a1410", 0.4))
	Kit.cyl(n, 0.04, 0.05, 0.14, Vector3(0, 0.14, 0), Kit.mat("#8a5a30", 0.45), 14)
	Kit.ball(n, 0.065, Vector3(0, 0.23, 0), Kit.mat("#8a5a30", 0.4), 16)
	return n


func _ink(parent: Node3D, word: String, w: float) -> Node3D:
	var n = C.node(parent)
	var red = Kit.mat("#b0140e", 0.5)
	for z: float in [-0.07, 0.07]:
		Kit.box(n, Vector3(w, 0.002, 0.014), Vector3(0, 0, z), red)
	for x: float in [-w * 0.5, w * 0.5]:
		Kit.box(n, Vector3(0.014, 0.002, 0.154), Vector3(x, 0, 0), red)
	Kit.text(n, word, 0.105, "#b0140e", Vector3(0, 0.003, 0), Vector3(-PI * 0.5, 0, 0))
	return n


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "court"))
	var wood = C.tex("incoming/polyhaven_doom/", "dark_wood", 0.6, Color(0.72, 0.5, 0.36))
	var floor_m = C.tex(C.BG, "terrazzo_tiles", 0.8, Color(0.45, 0.4, 0.36))
	var brass = Kit.mat("#b8892e", 0.3, 0.9)
	var paper = Kit.mat("#e8e2d0", 0.92)
	for o: Vector3 in [Vector3.ZERO, PODIUM, EVID]:
		Kit.box(root, Vector3(12.0, 0.1, 12.0), o + Vector3(0, -0.05, -1.0), floor_m)
		Kit.box(root, Vector3(9.0, 6.0, 0.3), o + Vector3(0, 3.0, -4.0), wood)
		for k in 9:
			Kit.box(root, Vector3(0.14, 6.0, 0.1), o + Vector3(-4.0 + k, 3.0, -3.82), wood)
		Kit.box(root, Vector3(9.0, 0.16, 0.16), o + Vector3(0, 1.3, -3.78), wood)
	# The judge's desk with the judgment on it.
	Kit.box(root, Vector3(2.6, 0.1, 1.1), Vector3(0, 0.85, 0), wood)
	Kit.box(root, Vector3(2.5, 0.8, 0.1), Vector3(0, 0.4, 0.5), wood)
	var j := Vector3(0.0, 0.91, 0.08)
	Kit.box(root, Vector3(0.72, 0.018, 0.9), j, paper, Vector3(0, 0.07, 0))
	var sheet = C.node(root, j + Vector3(0, 0.012, 0))
	sheet.rotation.y = 0.07
	Kit.text(sheet, "JUDGMENT", 0.085, "#14110c", Vector3(0, 0.001, -0.33), Vector3(-PI * 0.5, 0, 0))
	Kit.text(sheet, "1997", 0.075, "#14110c", Vector3(0, 0.001, -0.22), Vector3(-PI * 0.5, 0, 0))
	for k in 9:
		Kit.box(sheet, Vector3(0.54 - 0.1 * (k % 3), 0.001, 0.012), Vector3(0, 0.0, -0.12 + k * 0.05), Kit.mat("#6a6458", 0.9))
	_mark = _ink(root, "ON RECORD", 0.54)
	_mark.position = j + Vector3(0.06, 0.016, 0.26)
	_mark.rotation.y = -0.2
	_stamp = _stamp_block(root)
	Kit.box(root, Vector3(0.34, 0.06, 0.22), Vector3(-0.82, 0.93, 0.12), Kit.mat("#3a1e10", 0.4))
	_gavel = C.node(root, Vector3(-0.82, 1.0, 0.12))
	Kit.rod(_gavel, Vector3(-0.1, 0, 0), Vector3(0.1, 0, 0), 0.055, wood, 14)
	Kit.rod(_gavel, Vector3(0, 0, 0), Vector3(0.0, 0.02, 0.34), 0.018, wood, 8)
	Kit.spot(root, Vector3(-0.8, 3.0, 1.2), j, "#ffe8c0", 4.0, 6.0, 22.0, true, 1.4)
	Kit.omni(root, Vector3(1.4, 1.8, -1.2), "#7a90c8", 0.7, 3.5, false, 0.3)
	# The podium: microphones, the agency's name, a statement with a stamp.
	var p := PODIUM
	Kit.box(root, Vector3(1.1, 1.05, 0.55), p + Vector3(0, 0.52, 0), wood)
	Kit.box(root, Vector3(1.25, 0.07, 0.68), p + Vector3(0, 1.08, 0), wood)
	Kit.box(root, Vector3(0.86, 0.36, 0.03), p + Vector3(0, 0.66, 0.29), Kit.mat("#10284a", 0.5))
	Kit.text(root, "CBI", 0.24, "#f0e4b8", p + Vector3(0, 0.66, 0.31), Vector3.ZERO)
	for k in 4:
		var x := -0.42 + k * 0.28
		Kit.rod(root, p + Vector3(x, 1.1, 0.18), p + Vector3(x * 0.6, 1.36, 0.28), 0.011, Kit.mat("#141414", 0.35, 0.8), 6)
		Kit.ball(root, 0.045, p + Vector3(x * 0.6, 1.38, 0.29), Kit.mat(["#b0201a", "#1a4a9a", "#d8a020", "#202020"][k], 0.7), 12)
	_sheet = C.node(root, p + Vector3(0.0, 2.15, -0.9))
	Kit.box(_sheet, Vector3(1.15, 0.86, 0.025), Vector3.ZERO, paper)
	Kit.text(_sheet, "STATEMENT", 0.12, "#14110c", Vector3(0, 0.3, 0.016), Vector3.ZERO)
	for k in 7:
		Kit.box(_sheet, Vector3(0.9 - 0.14 * (k % 3), 0.018, 0.002), Vector3(0, 0.14 - k * 0.075, 0.015), Kit.mat("#6a6458", 0.9))
	_denied = C.node(_sheet, Vector3(0, -0.06, 0.03))
	var face = _ink(_denied, "DENIED", 0.52)
	face.rotation.x = PI * 0.5
	_denied.scale = Vector3.ONE * 1.8
	Kit.spot(root, p + Vector3(1.2, 3.4, 1.6), p + Vector3(0, 1.4, -0.4), "#f8f0e0", 5.0, 7.0, 26.0, true, 1.2)
	Kit.omni(root, p + Vector3(-1.6, 2.0, -1.0), "#5a78d0", 1.0, 4.0, false, 0.4)
	# The evidence table: a numbered tag with nothing beside it, under one hard lamp.
	var e := EVID
	Kit.box(root, Vector3(2.2, 0.09, 1.1), e + Vector3(0, 0.84, 0), Kit.mat("#7a7e82", 0.35, 0.7))
	for sx: float in [-0.95, 0.95]:
		for sz: float in [-0.42, 0.42]:
			Kit.rod(root, e + Vector3(sx, 0, sz), e + Vector3(sx, 0.84, sz), 0.035, Kit.mat("#4a4e52", 0.35, 0.8), 8)
	Kit.box(root, Vector3(0.7, 0.004, 0.5), e + Vector3(0, 0.89, 0.02), Kit.mat("#1c2a20", 0.95))
	var tag = C.node(root, e + Vector3(0.0, 0.93, 0.34))
	Kit.box(tag, Vector3(0.46, 0.12, 0.012), Vector3.ZERO, Kit.mat("#e8c83a", 0.6), Vector3(-0.35, 0, 0))
	Kit.text(tag, "PROOF", 0.07, "#14110c", Vector3(0, 0.002, 0.012), Vector3(-0.35, 0, 0))
	Kit.spot(root, e + Vector3(0.0, 3.4, 0.5), e + Vector3(0, 0.9, 0), "#fff4dc", 9.0, 5.0, 17.0, true, 3.2)
	Kit.cyl(root, 0.12, 0.34, 0.26, e + Vector3(0.0, 3.5, 0.5), Kit.mat("#20302a", 0.4, 0.4), 24)
	# The Danish court: pale oak, white walls, the flag, a long bench for three.
	var oak = C.tex(C.BG, "old_wooden_floor_02", 0.7, Color(1.05, 0.92, 0.72))
	Kit.box(root, Vector3(12.0, 0.1, 12.0), DK + Vector3(0, -0.05, -1.0), oak)
	Kit.box(root, Vector3(9.0, 6.0, 0.3), DK + Vector3(0, 3.0, -3.4), Kit.mat("#c8ccc8", 0.9))
	for sx: float in [-1.75, 1.75]:
		Kit.box(root, Vector3(0.85, 2.4, 0.08), DK + Vector3(sx, 2.7, -3.22), Kit.lit("#b8d0e8", 0.8))
		Kit.box(root, Vector3(0.05, 2.4, 0.05), DK + Vector3(sx, 2.7, -3.15), Kit.mat("#f0eee8", 0.6))
	Kit.box(root, Vector3(4.2, 1.0, 0.45), DK + Vector3(0, 0.5, -0.55), oak)
	Kit.box(root, Vector3(4.4, 0.08, 0.62), DK + Vector3(0, 1.05, -0.55), oak)
	for k in 9:
		Kit.box(root, Vector3(0.06, 0.9, 0.04), DK + Vector3(-1.9 + k * 0.475, 0.48, -0.31), Kit.mat("#8a6a44", 0.6))
	# Dannebrog on its stand.
	var f := DK + Vector3(0.0, 2.85, -3.15)
	Kit.box(root, Vector3(1.36, 0.98, 0.03), f, Kit.mat("#c8102e", 0.8))
	Kit.box(root, Vector3(1.36, 0.14, 0.035), f, Kit.mat("#f4f4f4", 0.8))
	Kit.box(root, Vector3(0.14, 0.98, 0.036), f + Vector3(-0.19, 0, 0), Kit.mat("#f4f4f4", 0.8))
	for k in 3:
		var x := -1.15 + k * 1.15
		var fo = C.node(root, DK + Vector3(x, 1.1, -0.5))
		Kit.box(fo, Vector3(0.5, 0.03, 0.36), Vector3(0, 0.0, 0), Kit.mat("#20406a", 0.6))
		Kit.box(fo, Vector3(0.46, 0.02, 0.32), Vector3(0, 0.025, 0), paper)
		var lid = C.node(fo, Vector3(-0.25, 0.045, 0))
		Kit.box(lid, Vector3(0.5, 0.018, 0.36), Vector3(0.25, 0, 0), Kit.mat("#2a5088", 0.55))
		_folders.append(lid)
	# The thick extradition file on the table in front, and the stamp that refuses it.
	var tab := DK + Vector3(0.0, 0.8, 0.85)
	Kit.box(root, Vector3(1.7, 0.08, 0.9), tab, oak)
	for sx: float in [-0.75, 0.75]:
		Kit.rod(root, tab + Vector3(sx, -0.8, 0), tab + Vector3(sx, 0, 0), 0.04, oak, 8)
	_file = C.node(root, tab + Vector3(0, 0.12, 0))
	Kit.box(_file, Vector3(0.7, 0.14, 0.5), Vector3.ZERO, Kit.mat("#e0d4b8", 0.92))
	Kit.box(_file, Vector3(0.74, 0.016, 0.54), Vector3(0, 0.078, 0), Kit.mat("#c89a52", 0.7))
	Kit.box(_file, Vector3(0.74, 0.016, 0.54), Vector3(0, -0.078, 0), Kit.mat("#c89a52", 0.7))
	Kit.text(_file, "EXTRADITION\nREQUEST: INDIA", 0.058, "#1a1408", Vector3(0, 0.09, -0.1), Vector3(-PI * 0.5, 0, 0))
	_refused = _ink(_file, "REFUSED", 0.54)
	_refused.position = Vector3(0.02, 0.095, 0.12)
	_refused.rotation.y = -0.15
	_dkstamp = _stamp_block(root)
	Kit.spot(root, DK + Vector3(-1.4, 3.8, 2.2), DK + Vector3(0, 0.9, 0.2), "#fff0dc", 4.5, 8.0, 30.0, true, 1.0)
	Kit.omni(root, DK + Vector3(2.0, 2.8, -1.6), "#a8c8f0", 1.2, 5.0, false, 0.4)
	return root


func _press(node: Node3D, base: Vector3, t: float, at: float) -> bool:
	var down := 0.0
	if t > at - 0.2:
		down = Motion.in_cubic(clampf((t - (at - 0.2)) / 0.2, 0.0, 1.0))
	if t > at + 0.09:
		down = 1.0 - Motion.out_cubic(clampf((t - at - 0.09) / 0.3, 0.0, 1.0))
	var lift := clampf((t - at - 0.09) / 0.3, 0.0, 1.0)
	node.position = base + Vector3(lift * 0.5, 0.5 * (1.0 - down), lift * 0.05)
	node.rotation = Vector3(0, -0.2, -0.4 * lift)
	return t >= at


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var st := float(_p.get("stamp", 1e9))
	_mark.visible = _press(_stamp, Vector3(0.06, 0.935, 0.34), t, st)
	var gv := clampf((t - (st + 0.35)) / 0.18, 0.0, 1.0)
	_gavel.rotation.x = -0.9 * sin(gv * PI)
	var dt := float(_p.get("denied", 1e9))
	_sheet.rotation = Vector3(0, 0.0, 0.02 * Motion.wobble(t - dt, 6.0, 8.0) if t > dt else 0.0)
	_denied.visible = t >= dt - 0.12
	var k := clampf((t - (dt - 0.12)) / 0.12, 0.0, 1.0)
	_denied.scale = Vector3.ONE * (1.7 + 2.0 * (1.0 - Motion.in_cubic(k)))
	var refuse: Array = _p.get("refuse", [1e9, 1e9])
	var r0 := float(refuse[0])
	var r1 := float(refuse[1])
	var base := DK + Vector3(0.0, 0.97, 0.85)
	# This November's sitting has no verdict: from `pending` the file is clean again.
	var pending := t >= float(_p.get("pending", 1e9))
	_refused.visible = _press(_dkstamp, base + Vector3(0.02, 0.0, 0.12), t, r0) and not pending
	_dkstamp.visible = t < r0 + 0.8 and not pending
	# After the stamp the file is shoved back across the table.
	var slide := Motion.out_back(clampf((t - r1) / 0.45, 0.0, 1.0), 1.2) if t > r1 and not pending else 0.0
	_file.position = DK + Vector3(0.0, 0.92, 0.85) + Vector3(0, 0, 0.3 * slide)
	_file.rotation = Vector3(0, 0.22 * slide, 0)
	var cl := float(_p.get("close", 1e9))
	for i in _folders.size():
		var lid: Node3D = _folders[i]
		var u := clampf((t - (cl + i * 0.1 - 0.3)) / 0.3, 0.0, 1.0)
		lid.rotation.z = 2.35 * (1.0 - Motion.in_cubic(u))
	return {"judgment": gt * Vector3(0, 0.92, 0.1), "podium": gt * (PODIUM + Vector3(0, 1.5, -0.4)),
		"evidence": gt * (EVID + Vector3(0, 0.92, 0.1)), "file": gt * _file.position, "bench": gt * (DK + Vector3(0, 1.4, -0.9))}
