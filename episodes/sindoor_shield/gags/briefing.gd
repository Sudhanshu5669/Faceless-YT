## 12 May National Media Centre briefing, staged from the audience.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

var _flash: OmniLight3D


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	var black := Kit.mat("#172032", 0.46)
	var wood := Kit.mat("#89513b", 0.47)
	var metal := Kit.mat("#8d8790", 0.55, 0.37)
	Kit.box(root, Vector3(17, 0.25, 21), Vector3(0, -0.125, 0.2), Kit.mat("#5f4c54", 0.85))
	Kit.box(root, Vector3(17, 6.3, 0.28), Vector3(0, 3.13, -6.7), Kit.mat("#bd946c", 0.82))
	Kit.box(root, Vector3(17, 0.23, 21), Vector3(0, 5.9, 0.2), Kit.mat("#efe4d5", 0.86))
	Kit.box(root, Vector3(13.8, 0.40, 7.5), Vector3(0, 0.17, -3.0), wood)
	Kit.box(root, Vector3(8.6, 3.05, 0.14), Vector3(0, 3.63, -6.45), black)
	Kit.quad(root, Vector2(8.4, 2.87), Vector3(0, 3.63, -6.36), Kit.flat("#101927"))
	Kit.text(root, "OPERATION", 0.42, "#f3efed", Vector3(0, 4.38, -6.24), Vector3.ZERO, true, 1.1)
	Kit.text(root, "SINDOOR", 0.71, "#fff8f0", Vector3(0, 3.76, -6.24), Vector3.ZERO, true, 1.1)
	Kit.box(root, Vector3(1.78, 0.035, 0.02), Vector3(0, 3.2, -6.22), Kit.lit("#dd514a", 1.4))
	Kit.text(root, "NATIONAL MEDIA CENTRE", 0.19, "#ffede2", Vector3(0, 2.84, -6.24), Vector3.ZERO, false, 1.05)
	for side in [-1.0, 1.0]:
		Kit.box(root, Vector3(0.22, 6.1, 21), Vector3(side * 8.4, 3.04, 0.2), Kit.mat("#9b785e", 0.88))
		for i in 4:
			var z := -4.3 + i * 3.5
			Kit.box(root, Vector3(0.14, 0.045, 2.4), Vector3(side * 3.8, 5.76, z), Kit.lit("#ffeee3", 2.1))
		var p := Vector3(side * 4.95, 1.0, -5.65)
		Kit.cyl(root, 0.036, 0.036, 2.43, p + Vector3.UP * 1.14, metal, 10)
		var tex := StandardMaterial3D.new()
		tex.albedo_texture = Kit.texture("incoming/sindoor_shield/tex/flag_india.png")
		tex.cull_mode = BaseMaterial3D.CULL_DISABLED
		Kit.quad(root, Vector2(1.06, 0.69), p + Vector3(0.53, 1.91, 0.03), tex)
		Kit.spot(root, Vector3(side * 3.5, 5.25, 0.75), Vector3(side * 1.25, 1.65, -3.8), "#fff1df", 5.2, 13.0, 46, false, 0.0)
	Kit.slab(root, Vector3(8.2, 0.16, 1.28), 0.035, Vector3(0, 1.35, -3.42), wood)
	Kit.box(root, Vector3(8.0, 0.91, 0.10), Vector3(0, 0.85, -2.88), black)
	for i in 4:
		var x := (i - 1.5) * 1.85
		Kit.box(root, Vector3(0.63, 0.028, 0.30), Vector3(x, 1.457, -3.08), Kit.mat("#dfd5c4"))
		Kit.cyl(root, 0.090, 0.090, 0.028, Vector3(x + 0.35, 1.455, -3.66), black, 12)
		Kit.rod(root, Vector3(x + 0.35, 1.465, -3.66), Vector3(x + 0.23, 1.68, -3.49), 0.012, black, 8)
		Kit.ball(root, 0.036, Vector3(x + 0.23, 1.68, -3.49), black, 10, Vector3(1, 0.8, 1.6))
	Kit.text(root, "AIR MARSHAL A. K. BHARTI", 0.082, "#f8e4ce", Vector3(0.925, 1.305, -2.85), Vector3.ZERO, true, 1.0)
	var evidence := Node3D.new()
	evidence.position = Vector3(0, 1.08, -0.65)
	root.add_child(evidence)
	Kit.box(evidence, Vector3(2.7, 0.11, 1.08), Vector3.ZERO, black)
	Kit.box(evidence, Vector3(2.55, 0.025, 0.98), Vector3(0, 0.063, 0), Kit.mat("#3c4a52"))
	for i in 2:
		var sample := Node3D.new()
		sample.position = Vector3(-0.63 + i * 1.28, 0.15, -0.03)
		evidence.add_child(sample)
		if i == 0:
			Kit.slab(sample, Vector3(0.21, 0.09, 0.52), 0.04, Vector3(0.12, 0, 0), metal, Vector3(0, 0.22, 0))
			Kit.box(sample, Vector3(0.76, 0.035, 0.24), Vector3(-0.08, 0.01, 0.045), metal, Vector3(0.05, -0.51, 0.14))
			Kit.rod(sample, Vector3(0.18, 0.04, -0.22), Vector3(0.28, 0.04, -0.39), 0.019, black)
		else:
			var fragment := Kit.cyl(sample, 0.11, 0.13, 0.45, Vector3(0.04, 0.015, 0.05), metal, 16, Vector3(1.44, 0, 0.51))
			fragment.rotation.y = -0.3
			Kit.box(sample, Vector3(0.24, 0.035, 0.19), Vector3(-0.21, -0.02, -0.13), metal, Vector3(0.21, 0.78, 0.15))
	_flash = Kit.omni(root, Vector3(-0.5, 2.82, 2.6), "#e4efff", 0.0, 9.0, false, 0.0)
	return root


func pose(_node: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var first := float(p["flash"])
	var time := t - first
	_flash.light_energy = 1.9 * (1.0 - Motion.out_cubic(Motion.seg(time, 0, 0.16))) if time >= 0.0 else 0.0
	return {}
