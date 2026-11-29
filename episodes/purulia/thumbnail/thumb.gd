## The thumbnail set piece: a villager clutching one of the rifles, cargo parachutes filling the sky behind him and
## the plane leaving. Built on the video's own village (gags/field.gd). Not part of the video.
##
## params: hero (actor id), cam [x, y, z] and look [x, y, z] (gag-local, the shot's camera), lens (mm),
## aspect (width / height), chutes [[u, v, depth, radius], ...] (u, v = screen fractions of the canopy centre),
## plane [u, v, depth], night (bool)
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Paths = preload("res://scripts/core/paths.gd")

var C
var _p := {}
var _gun: Node3D


func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## The gag-local point seen at screen fraction (u, v) at `depth` along the camera's axis.
func _screen(u: float, v: float, depth: float) -> Vector3:
	var eye := _v(_p["cam"])
	var fwd := (_v(_p["look"]) - eye).normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	var up := right.cross(fwd)
	var half: float = 18.0 / float(_p["lens"])
	return eye + fwd * depth + right * (u - 0.5) * 2.0 * half * float(_p["aspect"]) * depth + up * (0.5 - v) * 2.0 * half * depth


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "thumb"))
	var night: bool = _p.get("night", false)
	var k := 0
	for a: Array in _p["chutes"]:
		var r: float = a[3]
		var chute = C.parachute(root, r, "#a9a86a" if k % 3 else "#d8c58c", k)
		chute.position = _screen(a[0], a[1], a[2]) - Vector3(0, r * 1.9, 0)
		chute.rotation = Vector3(0.0, k * 0.7, (C.h(k, 5) - 0.5) * 0.32)
		Kit.box(chute, Vector3(r * 0.62, r * 0.3, r * 0.36), Vector3(0, -r * 0.1, 0), Kit.mat("#4c5630", 0.75))
		Kit.box(chute, Vector3(r * 0.64, r * 0.05, r * 0.38), Vector3(0, -r * 0.1, 0), Kit.mat("#23261a", 0.6))
		# a warm kick from the sunrise side so each canopy separates from the sky
		Kit.omni(chute, Vector3(-r * 2.2, r * 1.4, r * 1.6), "#9ab8ff" if night else "#ffb070", 4.5 if night else 1.8, r * 4.5, false, 0.0)
		k += 1
	var pl: Array = _p.get("plane", [])
	if not pl.is_empty():
		var plane = C.cargo_plane(root, {"hole": true})
		plane["gear"].visible = false
		plane["root"].position = _screen(pl[0], pl[1], pl[2])
		plane["root"].rotation = Vector3(0.10, -0.55, 0.16)
		C.fly(plane, 0.3)
		for sx: float in [-6.5, 0.0, 6.5]:
			C.halo(plane["root"], Vector3(sx, 3.2 if sx == 0.0 else 4.5, -12.0 if sx == 0.0 else -3.5), 2.6, Color(0.75, 0.62, 0.4))
	_gun = C.node(root)
	C.rifle(_gun, Vector3.ZERO, Vector3.ZERO, 1.0, false)
	# Light the subject: warm key from front left, a hard rim from behind right, a low fill.
	var h := _v(_p["hero_at"])
	Kit.spot(root, h + Vector3(-1.5, 2.3, 2.0), h + Vector3(0, 0.85, 0), "#ffd9b0", 1.7 if night else 0.8, 7.0, 30.0, true, 0.5)
	Kit.spot(root, h + Vector3(1.5, 2.1, -1.5), h + Vector3(0, 0.95, 0), "#7fa8ff" if night else "#ff9a50", 9.0, 6.0, 34.0, false, 1.0)
	Kit.spot(root, h + Vector3(-1.7, 1.6, -1.2), h + Vector3(0, 0.9, 0), "#ff9a50", 4.5, 5.0, 32.0, false, 0.8)
	Kit.omni(root, h + Vector3(0.9, 0.5, 1.5), "#8fa6e0", 0.25, 3.5, false, 0.0)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var inv := gt.affine_inverse()
	var hero = ctx["actor"].call(String(_p.get("hero", ""))) if ctx.has("actor") else null
	if hero != null and hero.visible:
		var at: Vector3 = inv * hero.global_position
		var s: float = _p.get("gun_scale", 1.25)
		var tilt: float = _p.get("gun_tilt", 0.3)
		var centre: Vector3 = at + _v(_p.get("gun_at", [0.0, 0.62, 0.42]))
		var basis := Basis(Vector3(0, 0, 1), tilt)
		_gun.transform = Transform3D(basis.scaled(Vector3.ONE * s), centre)
		# he faces +z: his right hand is toward -x (the pistol grip), his left toward +x (the handguard)
		hero.aim_hand("r", gt * (centre + basis * Vector3(-0.10, -0.075, 0.0) * s), 1.0)
		hero.aim_hand("l", gt * (centre + basis * Vector3(0.15, -0.02, -0.01) * s), 1.0)
	return {}
