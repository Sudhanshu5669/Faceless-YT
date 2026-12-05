## The thumbnail set piece: Patel laughing, holding up an oversized yellow Nirma packet, the Hindustan Lever tower behind
## him (the video's own giant.gd, bare). Not part of the video.
##
## params: hero (actor id), hero_at [x, y, z], packet [x, y, z] (offset of the packet's centre from the hero), scale
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Paths = preload("res://scripts/core/paths.gd")

var _p := {}
var _pk: Node3D


func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	var Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "thumb"))
	_pk = Common.packet("nirma")
	root.add_child(_pk)
	var h := _v(_p["hero_at"])
	# a warm key from the front left, a hard rim from behind on both sides, a cool fill
	Kit.spot(root, h + Vector3(-1.6, 2.2, 2.6), h + Vector3(0, 1.0, 0), "#fff0dc", 1.8, 9.0, 30.0, true, 0.2)
	Kit.spot(root, h + Vector3(1.8, 2.4, -1.8), h + Vector3(0, 1.1, 0), "#ffd08a", 7.0, 7.0, 34.0, false, 0.3)
	Kit.spot(root, h + Vector3(-1.9, 2.0, -1.6), h + Vector3(0, 1.0, 0), "#ffd08a", 4.0, 7.0, 34.0, false, 0.3)
	Kit.omni(root, h + Vector3(1.2, 0.8, 2.0), "#9ab4ff", 0.35, 4.0, false, 0.0)
	Kit.spot(root, h + Vector3(-0.8, 1.6, 3.4), h + Vector3(-0.5, 1.1, 0.6), "#fff6e0", 3.0, 6.0, 26.0, false, 0.0)   # light on the packet
	return root


func pose(node: Node3D, g: Dictionary, _t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var hero = ctx["actor"].call(String(_p.get("hero", ""))) if ctx.has("actor") else null
	if hero != null and hero.visible:
		var at: Vector3 = gt.affine_inverse() * hero.global_position
		var s: float = _p.get("scale", 3.0)
		var centre: Vector3 = at + _v(_p["packet"])
		_pk.scale = Vector3.ONE * s
		_pk.position = centre
		_pk.rotation = Vector3(0.0, 0.2, -0.16)
		hero.aim_hand("r", gt * (centre + Vector3(0.19 * s * 0.3, -0.05 * s, 0.03 * s)), 1.0)
		hero.aim_hand("l", gt * (at + Vector3(0.3, 0.55, 0.15)), 0.6)
	return {}
