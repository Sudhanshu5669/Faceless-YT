## The Hindustan Lever boardroom (line 14): a long polished table, executives in safari suits and ties, a whiteboard
## where "STING" is spelled out and then unpacked word by word: S = Strategy, T = To, I = Inhibit, N = Nirma's,
## G = Growth, each on its word. A calendar (library:display, listed separately) flips to 1988 and a Wheel packet rolls
## onto the table on "Wheel". Period lettering only (no modern HUL logo).
##
## params: sting, s, t, i, n, g (the five words' times), wheel (the time), end
## anchors: camera, focus, board
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var Common
var _letters: Array[Label3D] = []
var _words: Array[Label3D] = []
var _bars: Array[Node3D] = []
var _wheel: Node3D
var _motes := []


func build(g: Dictionary) -> Node3D:
	Common = load(Paths.repo_path("episodes/nirma_surf/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "sting"))
	var navy := Kit.mat("#2c3a5a", 0.85)
	Kit.box(root, Vector3(8, 0.12, 7), Vector3(0, -0.06, 0.4), Kit.mat("#6a5a4a", 0.6))
	Kit.box(root, Vector3(8, 3.4, 0.14), Vector3(0, 1.7, -2.4), Kit.mat("#c9b48a", 0.85))
	Kit.box(root, Vector3(8, 1.0, 0.16), Vector3(0, 0.5, -2.39), navy)
	Kit.box(root, Vector3(0.14, 3.4, 7), Vector3(-4.0, 1.7, 0.4), Kit.mat("#c9b48a", 0.85))
	Kit.box(root, Vector3(0.14, 3.4, 7), Vector3(4.0, 1.7, 0.4), Kit.mat("#c9b48a", 0.85))
	Kit.box(root, Vector3(8, 0.14, 7), Vector3(0, 3.4, 0.4), Kit.mat("#5a3a28", 0.8))
	Kit.text(root, "HINDUSTAN LEVER LIMITED", 0.14, "#c9a23a", Vector3(0, 3.15, -2.3))
	# the long table with a green baize runner and chairs
	Kit.box(root, Vector3(4.4, 0.1, 1.5), Vector3(0, 0.82, -0.3), Kit.mat("#7a4a2a", 0.4))
	for x in [-1.9, 1.9]:
		Kit.box(root, Vector3(0.2, 0.8, 1.2), Vector3(x, 0.4, -0.3), Kit.mat("#5a3520", 0.6))
	Kit.box(root, Vector3(3.6, 0.012, 0.5), Vector3(0, 0.88, -0.3), Kit.mat("#2f6e63", 0.9))
	for k in 4:
		Kit.cyl(root, 0.06, 0.06, 0.1, Vector3(-1.2 + k * 0.8, 0.94, -0.1), Common.glass(), 12)
	# the whiteboard: STING in big marker letters, the meanings beneath
	Kit.box(root, Vector3(2.9, 1.95, 0.06), Vector3(0, 2.2, -2.28), Kit.mat("#8a8a86", 0.5, 0.5))
	Kit.box(root, Vector3(2.8, 1.85, 0.03), Vector3(0, 2.2, -2.24), Kit.mat("#fbfbf8", 0.35))
	var marker := ["#d11f2e", "#d11f2e", "#d11f2e", "#d11f2e", "#d11f2e"]
	var meanings := ["STRATEGY", "TO", "INHIBIT", "NIRMA'S", "GROWTH"]
	Kit.text(root, "OPERATION", 0.15, "#2a2a28", Vector3(0, 3.0, -2.2))
	for i in 5:
		var y := 2.66 - i * 0.28
		_letters.append(Kit.text(root, "STING"[i], 0.26, marker[i], Vector3(-0.85, y, -2.2)))
		_words.append(Kit.text(root, meanings[i], 0.17, "#2a2a28", Vector3(0.1, y - 0.01, -2.2)))
	# the Wheel packet that rolls onto the table
	_wheel = Common.packet("wheel")
	_wheel.visible = false
	root.add_child(_wheel)
	Kit.omni(root, Vector3(0.0, 3.0, 0.4), "#fff0d2", 0.9, 7.0, false, 0.3)
	Kit.omni(root, Vector3(0.0, 1.6, 3.0), "#f6f2e8", 0.6, 7.0, false, 0.2)
	_motes = Common.motes(root, 70, Vector3(-2, 0.8, -1.5), Vector3(2, 3.0, 1.8), 0.014, Color(1, 0.95, 0.85), 0.22, "sting_motes")
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var origin: Vector3 = (ctx["holder"] as Node3D).position
	var start := float(g["t"])
	var times := [float(p["s"]), float(p["t"]), float(p["i"]), float(p["n"]), float(p["g"])]
	var sting := float(p["sting"])
	for i in 5:
		# the five letters land together on "STING", each lighting up and its meaning writing on its own word
		var land := Motion.out_back(Motion.seg(t, sting + i * 0.05, sting + i * 0.05 + 0.22), 2.2)
		_letters[i].visible = t >= sting + i * 0.05
		_letters[i].scale = Vector3.ONE * maxf(land, 0.001) * (1.0 + 0.25 * Motion.impact(t - times[i], 1.0, 4.0, 8.0))
		var show := Motion.out_back(Motion.seg(t, times[i], times[i] + 0.2), 1.8)
		_words[i].visible = t >= times[i]
		_words[i].scale = Vector3.ONE * maxf(show, 0.001)
	# the Wheel packet rolls across the table from the left on "Wheel" and stops at the end of the board
	var w := float(p["wheel"])
	var k := Motion.seg(t, w, w + 0.7)
	_wheel.visible = t >= w
	_wheel.scale = Vector3.ONE * 1.2
	_wheel.position = Vector3(lerpf(-1.8, 0.2, Motion.out_cubic(k)), 0.95, 0.0)
	_wheel.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	_wheel.position.y = 0.95 + 0.08 * Motion.impact(t - (w + 0.7), 1.0, 5.0, 9.0)
	Common.drift(_motes, node, t, 0.01)
	# the camera: a high wide of the room, a push to the whiteboard on "STING", a drop to the table on "Wheel"
	var k0 := Motion.smooth(Motion.seg(t, start, sting + 0.2))
	var cam := Vector3(1.2, 1.9, 4.8).lerp(Vector3(0.1, 1.6, 2.8), k0)
	var focus := Vector3(0.0, 1.6, -1.0).lerp(Vector3(0.0, 1.85, -2.2), k0)
	var k1 := Motion.smooth(Motion.seg(t, w - 0.4, w + 0.6))
	cam = cam.lerp(Vector3(1.3, 1.7, 2.9), k1)
	focus = focus.lerp(Vector3(-0.3, 1.0, -0.2), k1)
	return {"camera": origin + cam, "focus": origin + focus, "board": origin + Vector3(0, 2.2, -2.2)}
