## library:emote — manga emotion symbols by a character's head (afterhour: "?" over the confused manager, music notes
## while the player whistles innocently, a sweat drop on the man caught on CCTV, shake lines round a buzzing phone).
##
##   {"id": "huh", "script": "library:emote", "t": <time>, "until": <time>, "at": "boss.head", "face": <camera side>,
##    "params": {"kind": "question", "size": 1.0, "side": 1}}
##
## kinds: question ("?"), exclaim ("!"), notes (two notes drifting up and fading, on a loop), sweat (a drop that
##        slides down the temple), shake (vibration lines on both sides: a buzzing phone, a shiver),
##        sparkle (twinkling stars: a smug win), anger (the red cross-vein mark)
## side: 1 = to the character's screen right (default), -1 = left, 0 = straight above (stack in 9:16).
## It pops in with an overshoot at `t`, stays alive (bob, drift, flicker) and is gone at `until`.
## Anchor: "<id>.top" (just above the symbol).
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Toon = preload("res://scripts/actors/toon.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Reveals = preload("res://scripts/timeline/reveals.gd")

const KINDS := ["question", "exclaim", "notes", "sweat", "shake", "sparkle", "anger"]
const PARAMS := ["kind", "size", "side", "color"]

var _parts := []
var _root: Node3D


func validate(g: Dictionary) -> Array:
	var e := []
	var p: Dictionary = g.get("params", {})
	for k in p:
		if not (k in PARAMS):
			e.append("emote: unknown param '%s' (known: %s)" % [k, ", ".join(PackedStringArray(PARAMS))])
	if not (String(p.get("kind", "")) in KINDS):
		e.append("emote: kind must be one of %s" % [KINDS])
	return e


func _glyph(parent: Node3D, ch: String, h: float, col: Color) -> MeshInstance3D:
	var tm := TextMesh.new()
	tm.font = Reveals.font()
	tm.text = ch
	tm.font_size = 64
	tm.pixel_size = h / 64.0
	tm.depth = h * 0.18
	var mi := MeshInstance3D.new()
	mi.mesh = tm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = Toon.material(col, Toon.OUTLINE * 0.8)
	parent.add_child(mi)
	return mi


func _note(parent: Node3D, s: float, col: Color) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	var m := Toon.material(col, Toon.OUTLINE * 0.6)
	Kit.ball(n, 0.06 * s, Vector3(0, 0, 0), m, 16, Vector3(1.3, 0.9, 0.6))
	Kit.box(n, Vector3(0.018 * s, 0.22 * s, 0.018 * s), Vector3(0.068 * s, 0.11 * s, 0), m)
	Kit.box(n, Vector3(0.09 * s, 0.03 * s, 0.018 * s), Vector3(0.11 * s, 0.205 * s, 0), m, Vector3(0, 0, -0.5))
	return n


func build(g: Dictionary) -> Node3D:
	var p: Dictionary = g.get("params", {})
	var s := float(p.get("size", 1.0))
	_root = Node3D.new()
	var kind := String(p["kind"])
	match kind:
		"question":
			_parts.append(_glyph(_root, "?", 0.42 * s, Color(String(p.get("color", "#ffd43b")))))
		"exclaim":
			_parts.append(_glyph(_root, "!", 0.42 * s, Color(String(p.get("color", "#ff4747")))))
		"notes":
			for i in 2:
				_parts.append(_note(_root, s * (1.0 - 0.2 * i), Color(String(p.get("color", "#222831")))))
		"sweat":
			var m := Toon.material(Color(String(p.get("color", "#7fd3ff"))), Toon.OUTLINE * 0.6)
			var d := Node3D.new()
			_root.add_child(d)
			Kit.ball(d, 0.05 * s, Vector3.ZERO, m, 16, Vector3(0.85, 1.0, 0.5))
			Kit.cyl(d, 0.0, 0.042 * s, 0.07 * s, Vector3(0, 0.05 * s, 0), m, 16)
			_parts.append(d)
		"shake":
			var lm := Toon.material(Color(String(p.get("color", "#2b2b2b"))), 0.0)
			for side in [-1.0, 1.0]:
				for i in 3:
					var l := Kit.box(_root, Vector3(0.018 * s, 0.11 * s, 0.01 * s),
						Vector3(side * (0.36 + 0.05 * i) * s, (float(i) - 1.0) * 0.07 * s, 0), lm, Vector3(0, 0, side * (0.25 + 0.15 * (i - 1))))
					_parts.append(l)
		"sparkle":
			var sm := Kit.lit(String(p.get("color", "#fff2a8")), 2.4)
			for i in 3:
				var st := Node3D.new()
				_root.add_child(st)
				Kit.box(st, Vector3(0.024 * s, 0.16 * s, 0.01 * s), Vector3.ZERO, sm, Vector3(0, 0, 0))
				Kit.box(st, Vector3(0.024 * s, 0.16 * s, 0.01 * s), Vector3.ZERO, sm, Vector3(0, 0, PI / 2))
				_parts.append(st)
		"anger":
			var am := Toon.material(Color(String(p.get("color", "#ff2d2d"))), Toon.OUTLINE * 0.6)
			# The vein mark: four corner brackets with their corners pointing in (a 💢), a gap in the middle.
			for qx in [-1.0, 1.0]:
				for qy in [-1.0, 1.0]:
					var c := Vector3(qx * 0.03 * s, qy * 0.03 * s, 0)
					_parts.append(Kit.box(_root, Vector3(0.075 * s, 0.03 * s, 0.02 * s), c + Vector3(qx * 0.03 * s, 0, 0), am))
					_parts.append(Kit.box(_root, Vector3(0.03 * s, 0.075 * s, 0.02 * s), c + Vector3(0, qy * 0.03 * s, 0), am))
	return _root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var s := float(p.get("size", 1.0))
	var side := float(p.get("side", 1))
	var age: float = ctx["age"]
	var pop := maxf(0.001, Motion.out_back(clampf(age / 0.25, 0.0, 1.0), 2.0))
	# Beside the head (screen right by default) and a little up; side 0 sits straight above.
	var base := Vector3(-side * 0.42 * s, 0.32 * s if side != 0 else 0.55 * s, 0.05 * s)
	_root.position = base
	_root.scale = Vector3.ONE * pop
	var kind := String(p["kind"])
	match kind:
		"question", "exclaim":
			var mi: MeshInstance3D = _parts[0]
			mi.position = Vector3(0, 0.025 * s * sin(age * 4.0), 0)
			mi.rotation.z = 0.12 * sin(age * 3.0) * (1.0 if kind == "question" else 0.4)
		"notes":
			for i in _parts.size():
				var n: Node3D = _parts[i]
				var k := fmod(age * 0.7 + 0.5 * i, 1.0)          # each note rises, drifts and fades on a loop
				n.position = Vector3(-side * 0.12 * s * k + 0.05 * s * sin(age * 3.0 + i), 0.35 * s * k, 0)
				n.rotation.z = 0.3 * sin(age * 2.5 + i)
				n.scale = Vector3.ONE * maxf(0.001, sin(k * PI) * 1.1)
		"sweat":
			var d: Node3D = _parts[0]
			var k2 := fmod(age * 0.45, 1.0)
			_root.position = base + Vector3(side * 0.2 * s, -0.1 * s, 0.1 * s)
			d.position = Vector3(0, -0.14 * s * k2 * k2, 0)
			d.scale = Vector3.ONE * maxf(0.001, minf(1.0, (1.0 - k2) * 4.0))
		"shake":
			_root.position = Vector3(0, 0, 0.05 * s)
			for i in _parts.size():
				(_parts[i] as Node3D).visible = fmod(age * 9.0 + 0.33 * (i % 3), 1.0) < 0.6
		"sparkle":
			for i in _parts.size():
				var st: Node3D = _parts[i]
				var a := TAU * float(i) / 3.0
				st.position = Vector3(cos(a) * 0.14 * s, sin(a) * 0.12 * s, 0)
				st.scale = Vector3.ONE * maxf(0.001, 0.5 + 0.5 * sin(age * 7.0 + i * 2.1))
				st.rotation.z = age * 1.5
		"anger":
			_root.scale = Vector3.ONE * pop * (1.0 + 0.12 * maxf(0.0, sin(age * 10.0)))
	return {"top": node.global_transform * (base + Vector3(0, 0.3 * s, 0))}
