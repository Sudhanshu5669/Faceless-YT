## Cinematic exterior tableaux. Models are set dressing and the sky lights
## are hand-blocked for the lens.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const KitDB = preload("res://scripts/world/kit_db.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const BL := "incoming/sindoor_shield/blender/"
const PLAIN := "incoming/polyhaven_pokhran/textures/dry_ground_01_"

var _paths: Array[Dictionary] = []
var _lights: Array[Node3D] = []
var _hero: Array[Node3D] = []
var _lamp: OmniLight3D
var _gun: Node3D
var _radar: Node3D
var _muzzle: Node3D
var _gun_pivot: Node3D


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var p: Dictionary = g["params"]
	var place := String(p["place"])
	var sand := place == "desert"
	var ground := Kit.textured(PLAIN + "diff_2k.jpg", PLAIN + "nor_gl_2k.jpg",
		PLAIN + "rough_2k.jpg", Vector3.ONE * 0.24, Color("#bc895c") if sand else Color("#6d794f"), true)
	Kit.box(root, Vector3(215, 0.32, 215), Vector3(0, -0.16, -38), ground)
	var rng := Kit.rng(String(g["id"]))
	if sand:
		for i in 10:
			var pos := Vector3(-84.0 + i * 19.0, -3.2, rng.randf_range(-110, -61))
			Kit.ball(root, 1.0, pos, ground, 16, Vector3(rng.randf_range(14.0, 32.0), rng.randf_range(3.0, 10.0), 12.5))
	else:
		for i in 19:
			var pos := Vector3(-75.0 + i * 8.2, 0.0, rng.randf_range(-62.0, -39.0))
			var tree := KitDB.instance("quaternius_nature/CommonTree_%d" % (i % 3 + 1), rng.randf_range(1.6, 2.9))
			root.add_child(tree)
			tree.position = pos
		for j in 21:
			var z := -12.0 - j * 1.3
			Kit.box(root, Vector3(61.0, 0.076, 0.46), Vector3(-6.0, 0.008, z), ground)
		for i in 9:
			var x := 17.0 + rng.randf_range(0.0, 6.0)
			var z := -i * 4.9
			Kit.rod(root, Vector3(x, 0, z), Vector3(x, 1.32, z), 0.061, Kit.mat("#494037"))
		for i in 6:
			var x := -26.0 + i * 9.5
			Kit.box(root, Vector3(0.29, 0.22, 0.23), Vector3(x, 0.14, -33), Kit.lit("#ffd489", 1.8))
	match place:
		"amritsar":
			_display(root, BL + "akash.glb", Vector3(-4.1, 0, -4.4), 9.5, -14)
			_gun = _display(root, BL + "l70.glb", Vector3(3.4, 0.0, -6.0), 4.1, 22, true)
			_muzzle = _gun.find_child("suppressor_lip", true, false) as Node3D
			_gun_pivot = _gun.find_child("elevate", true, false) as Node3D
		"jammu", "ceasefire":
			_gun = _display(root, BL + "l70.glb", Vector3(0.0, 0, -1.0), 4.4, 51, true)
		"radar":
			_radar = _display(root, "incoming/sindoor_shield/sketchfab/p15_radar/scene.gltf", Vector3(0, 0, -4.5), 7.7, 38)
		"sirsa":
			_display(root, BL + "mrsam.glb", Vector3(-3.2, 0, -2.0), 8.2, -20, true)
			_display(root, BL + "s400.glb", Vector3(4.3, 0, -13.4), 14.6, 18, true)
	for path in p.get("paths", []):
		_paths.append(path)
		var streak := Node3D.new()
		var scale_hint := float(path.get("size", 1.0))
		var tint := Color(path.get("color", "#ffbb74"))
		Kit.ball(streak, 0.135 * scale_hint, Vector3.ZERO, Kit.lit(tint.lightened(0.62), 7.0), 10)
		for i in 12:
			var k := float(i) / 12.0
			var shade := Color(tint, (1.0 - k) * 0.3 + 0.04)
			Kit.ball(streak, 0.15 * scale_hint, Vector3(0, 0, 0.42 * (i + 1) * scale_hint),
				Kit.flat(shade, true), 10, Vector3(1.0 + 0.6 * k, 1.0 + 0.6 * k, 3.6))
		root.add_child(streak)
		_lights.append(streak)
	_lamp = Kit.omni(root, Vector3(1.0, 2.6, -3.0), "#ffc078", 0.0, 21.0)
	if place in ["amritsar", "jammu", "sirsa", "radar"]:
		Kit.spot(root, Vector3(-9.0, 7.2, -16.7), Vector3(0, 1.5, -3.0), "#7fbdff", 11.0, 34.0, 46, false, 0.42)
		Kit.spot(root, Vector3(8.0, 6.0, 10.6), Vector3(0, 0.8, -5.0), "#fed2a5", 5.5, 31.0, 41, false, 0.0)
	if place == "swarm":
		Kit.spot(root, Vector3(0.0, 19.0, -8.0), Vector3(0, 8.5, -29.0), "#a6caff", 11.0, 48.0, 56, false, 0.0)
		for i in int(p.get("count", 14)):
			var model := BL + "ram_uav_clean/scene.gltf"
			if i % 3 == 2:
				model = "incoming/sindoor_shield/sketchfab/fpv_drone/scene.gltf"
			var drone := _display(root, model, Vector3.ZERO, 2.6 if i % 3 != 2 else 0.99, 0)
			Kit.ball(drone, 0.066, Vector3(0.06, 0.08, 0.2), Kit.lit("#ff835b", 3.2), 8)
			if i % 3 != 2:
				Kit.ball(drone, 0.046, Vector3(0.81, 0.12, -0.16), Kit.lit("#ff3e2d", 2.5), 8)
				Kit.ball(drone, 0.046, Vector3(-0.81, 0.12, -0.16), Kit.lit("#bbfbaf", 2.5), 8)
			_hero.append(drone)
	return root


func _display(root: Node3D, path: String, position: Vector3, width: float, yaw: float, weathered: bool = false) -> Node3D:
	var holder := Node3D.new()
	var model := Kit.model(path)
	var bounds := Kit.bounds(model)
	var ratio := width / maxf(maxf(bounds.size.x, bounds.size.z), 0.001)
	model.scale = Vector3.ONE * ratio
	model.position = Vector3(-bounds.get_center().x, -bounds.position.y, -bounds.get_center().z) * ratio
	if weathered:
		Kit.use_vertex_colors(model)
	holder.add_child(model)
	holder.position = position
	holder.rotation.y = deg_to_rad(yaw)
	root.add_child(holder)
	return holder


func _point(path: Dictionary, key: String) -> Vector3:
	var v: Array = path[key]
	return Vector3(float(v[0]), float(v[1]), float(v[2]))


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var age := float(ctx["age"])
	var energy := 0.0
	var anchors := {}
	for i in _paths.size():
		var path := _paths[i]
		var start := float(path["start"])
		var end := float(path["end"])
		var u := Motion.seg(t, start, end)
		var light := _lights[i]
		var a := _point(path, "a")
		var b := _point(path, "b")
		var arc := float(path.get("arc", 1.0))
		var position := a.lerp(b, u) + Vector3.UP * (sin(PI * u) * arc)
		var direction := (b - a + Vector3.UP * (PI * arc * cos(PI * u))).normalized()
		light.visible = t >= start and t < end
		light.transform = Transform3D(Basis.looking_at(direction), position)
		anchors["light_%d" % i] = node.to_global(position)
		if light.visible:
			energy += 2.1 * exp(-absf(age - (start - float(g["t"]))) * 2.35)
	_lamp.light_energy = energy
	if _gun != null and p.get("place") == "ceasefire":
		_gun.rotation.y = deg_to_rad(lerpf(51.0, 35.0, Motion.smooth(Motion.seg(t, float(p["settle"]), float(p["settle"]) + 0.55))))
	if _radar != null:
		_radar.rotation.y = deg_to_rad(38.0 + sin(age * 0.75) * 8.0)
	if _muzzle != null and _gun_pivot != null and p.has("stage_fire"):
		var dt := t - float(p["stage_fire"])
		var pulse := exp(-fposmod(dt, 0.128) * 27.0) if dt >= 0.0 and dt < 1.65 else 0.0
		_gun_pivot.rotation.z = deg_to_rad(18.0 + pulse * 2.1)
		anchors["flash"] = _muzzle.global_position
		anchors["flight"] = _muzzle.global_position + _gun_pivot.global_basis.x.normalized()
	for i in _hero.size():
		var phase := i * 1.31
		var z := -24.0 - (i / 3) * 8.6 + age * (7.6 + (i % 3) * 1.2)
		var drone := _hero[i]
		if i == 0:
			drone.position = Vector3(0.18 + sin(age * 1.6) * 0.68, 8.8 + sin(age * 1.1) * 0.3, -12.0 + age * 5.9)
		else:
			drone.position = Vector3(sin(phase) * (2.2 + (i % 4) * 0.86), 8.2 + cos(phase) * 3.2, z)
		drone.rotation = Vector3(sin(age * 1.8 + phase) * 0.08, PI, sin(age + phase) * 0.19)
	return anchors
