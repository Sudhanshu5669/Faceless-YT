## A radar station at night: a wide window on a turning dish, a round green scope, and a big knife switch pulled by a
## gloved hand with no face. Switching off stops the dish and kills the scope. A card marks it as Bleach's claim.
##
## Local frame: the console wall at z -1.6, floor y 0; the dish stands outside at (0, 0, -16).
##
## params (times): off (the switch is thrown)
## anchors: dish, scope, switch
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

var C
var _p := {}
var _dish: Node3D
var _scope: ShaderMaterial
var _lever: Node3D
var _hand: Node3D
var _lamps: Array = []
var _green: OmniLight3D


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	C = load(Paths.repo_path("episodes/purulia/gags/common.gd"))
	var root := Node3D.new()
	root.name = String(g.get("id", "radar"))
	var wall = Kit.mat("#3c4640", 0.75, 0.2)
	var dark = Kit.mat("#14181a", 0.5, 0.3)
	var steel = Kit.mat("#a8b0b4", 0.35, 0.8)
	Kit.box(root, Vector3(10.0, 0.1, 6.0), Vector3(0, -0.05, 1.0), dark)
	Kit.box(root, Vector3(10.0, 1.9, 0.2), Vector3(0, 0.95, -1.75), wall)
	Kit.box(root, Vector3(10.0, 1.4, 0.2), Vector3(0, 4.9, -1.75), wall)
	for sx: float in [-1.0, 1.0]:
		Kit.box(root, Vector3(3.4, 2.4, 0.2), Vector3(sx * 3.2, 3.0, -1.75), wall)
	for x: float in [-1.5, 0.0, 1.5]:
		Kit.box(root, Vector3(0.07, 2.4, 0.12), Vector3(x, 3.0, -1.7), dark)
	# Outside: grass, a steel tower, the dish.
	Kit.box(root, Vector3(80, 0.1, 60), Vector3(0, -0.12, -32), Kit.mat("#0e1a14", 1.0))
	var base := Vector3(0, -0.8, -12.5)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			Kit.rod(root, base + Vector3(sx * 2.2, 0, sz * 2.2), base + Vector3(sx * 0.8, 6.2, sz * 0.8), 0.13, steel, 8)
	for y: float in [2.0, 4.2]:
		var w := 2.2 - y * 0.226
		for sx: float in [-1.0, 1.0]:
			Kit.rod(root, base + Vector3(-w, y, sx * w), base + Vector3(w, y + 1.6, sx * w), 0.06, steel, 6)
	Kit.cyl(root, 1.2, 1.2, 0.35, base + Vector3(0, 6.35, 0), dark, 20)
	_dish = C.node(root, base + Vector3(0, 7.6, 0))
	Kit.rod(_dish, Vector3(0, -1.2, 0), Vector3(0, 0, 0), 0.22, steel, 10)
	var mesh_m = Kit.mat("#c8ccc4", 0.45, 0.5)
	for k in 11:
		var u := (k - 5) / 5.0
		var z := u * u * 1.1
		Kit.box(_dish, Vector3(0.58, 3.0 - u * u * 1.1, 0.07), Vector3(u * 2.9, 0.5, z), mesh_m, Vector3(0, -atan(u * 0.75), 0))
	for y: float in [-0.9, 0.5, 1.8]:
		for k in 10:
			var u0 := (k - 5) / 5.0
			var u1 := (k - 4) / 5.0
			Kit.rod(_dish, Vector3(u0 * 2.9, y, u0 * u0 * 1.1 + 0.06), Vector3(u1 * 2.9, y, u1 * u1 * 1.1 + 0.06), 0.035, steel, 6)
	Kit.rod(_dish, Vector3(0, -0.9, 0.05), Vector3(0, 0.4, 1.7), 0.04, steel, 6)
	Kit.box(_dish, Vector3(0.7, 0.18, 0.2), Vector3(0, 0.45, 1.7), dark)
	_lamps.append(Kit.ball(_dish, 0.14, Vector3(0, 2.15, 0.1), Kit.lit("#ff2818", 8.0), 8))
	Kit.omni(root, base + Vector3(-6.0, 8.0, 5.0), "#8aa8ff", 5.0, 16.0, false, 0.0)
	Kit.omni(root, base + Vector3(5.0, 3.0, 4.0), "#ffb060", 2.0, 10.0, false, 0.0)
	# The console and the scope.
	Kit.box(root, Vector3(4.2, 0.95, 0.75), Vector3(0, 0.47, -1.25), Kit.mat("#56625a", 0.55, 0.4))
	Kit.box(root, Vector3(4.3, 0.06, 0.85), Vector3(0, 0.98, -1.22), dark)
	_scope = Kit.shader("""
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float t = 0.0;
uniform float power = 1.0;
//NOISE
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	if (r > 1.0) discard;
	float a = atan(p.y, p.x);
	float sweep = fract((a / 6.2831) - t * 0.55);
	float trail = pow(sweep, 5.0);
	float rings = smoothstep(0.02, 0.0, abs(fract(r * 4.0) - 0.5) - 0.47);
	float cross = smoothstep(0.012, 0.0, min(abs(p.x), abs(p.y)));
	float clutter = smoothstep(0.68, 0.85, fbm(vec3(p * 7.0, 4.0))) * smoothstep(0.75, 0.2, r);
	float blip = smoothstep(0.06, 0.0, length(p - vec2(-0.38, -0.46))) * (0.35 + trail);
	vec3 col = vec3(0.01, 0.07, 0.035) + vec3(0.15, 0.9, 0.35) * (trail * 0.65 + rings * 0.22 + cross * 0.2 + clutter * (0.25 + trail));
	col += vec3(0.9, 1.0, 0.9) * blip;
	float flash = smoothstep(0.35, 0.8, power) * (1.0 - smoothstep(0.8, 1.0, power));
	float dot = smoothstep(0.07, 0.0, r) * smoothstep(0.0, 0.25, power) * (1.0 - step(0.8, power));
	ALBEDO = col * step(0.8, power) + vec3(0.6, 1.0, 0.7) * (smoothstep(0.03, 0.0, abs(p.y)) * flash + dot) + vec3(0.004, 0.012, 0.008);
}
""").duplicate() as ShaderMaterial
	var scope_at := Vector3(-0.38, 1.55, -1.02)
	Kit.cyl(root, 0.58, 0.64, 0.24, scope_at + Vector3(0, 0, -0.14), dark, 40, Vector3(PI * 0.5 - 0.22, 0, 0))
	var q := Kit.quad(root, Vector2(1.04, 1.04), scope_at + Vector3(0, 0.0, 0.0), _scope, Vector3(-0.22, 0, 0))
	q.name = "scope"
	var tm := TorusMesh.new()
	tm.inner_radius = 0.52
	tm.outer_radius = 0.6
	C.mesh(root, tm, steel, scope_at).rotation.x = PI * 0.5 - 0.22
	_green = Kit.omni(root, scope_at + Vector3(0, 0, 0.6), "#50ff90", 1.1, 2.8, false, 0.5)
	for k in 12:
		var l := Kit.ball(root, 0.022, Vector3(-1.85 + (k % 6) * 0.12, 1.12 + (k / 6) * 0.13, -0.92), Kit.lit("#ffb040" if k % 3 else "#40ff70", 4.0), 8)
		_lamps.append(l)
	# The knife switch on its board.
	var sw := Vector3(0.72, 1.4, -0.95)
	Kit.box(root, Vector3(0.62, 0.95, 0.1), sw + Vector3(0, 0, -0.08), Kit.mat("#c8b060", 0.6))
	Kit.box(root, Vector3(0.52, 0.85, 0.02), sw + Vector3(0, 0, -0.02), dark)
	for y: float in [-0.28, 0.28]:
		for x: float in [-0.12, 0.12]:
			Kit.box(root, Vector3(0.07, 0.1, 0.1), sw + Vector3(x, y, 0.02), Kit.mat("#d8905a", 0.25, 0.95))
	_lever = C.node(root, sw + Vector3(0, -0.28, 0.06))
	for x: float in [-0.12, 0.12]:
		Kit.box(_lever, Vector3(0.04, 0.58, 0.035), Vector3(x, 0.29, 0), Kit.mat("#e0a068", 0.25, 0.95))
	Kit.rod(_lever, Vector3(-0.2, 0.58, 0), Vector3(0.2, 0.58, 0), 0.035, Kit.mat("#a81810", 0.4), 12)
	Kit.omni(root, sw + Vector3(0.45, 0.5, 0.55), "#ff7040", 0.8, 2.0, false, 0.2)
	# The hand: a dark gloved fist and sleeve reaching in from the right, nobody attached in frame.
	_hand = C.node(root)
	var glove = Kit.mat("#8a5a34", 0.55)
	Kit.ball(_hand, 0.085, Vector3.ZERO, glove, 18, Vector3(1.2, 0.95, 1.0))
	for k in 4:
		Kit.rod(_hand, Vector3(-0.075 + k * 0.047, 0.045, -0.05), Vector3(-0.075 + k * 0.047, -0.05, -0.065), 0.022, glove, 8)
	Kit.rod(_hand, Vector3(0.06, -0.03, 0.03), Vector3(1.1, -0.5, 0.55), 0.085, Kit.mat("#3a4660", 0.7), 12, 0.15)
	Kit.omni(_hand, Vector3(0.1, 0.35, 0.4), "#ffd0a0", 0.7, 1.4, false, 0.0)
	var cal := Vector3(0.17, 1.3, -0.84)
	Kit.box(root, Vector3(0.36, 0.42, 0.05), cal, Kit.mat("#ece6d6", 0.9))
	Kit.box(root, Vector3(0.36, 0.1, 0.056), cal + Vector3(0, 0.16, 0), Kit.mat("#a81810", 0.6))
	Kit.text(root, "DEC 1995", 0.058, "#f4eee0", cal + Vector3(0, 0.16, 0.032), Vector3.ZERO)
	Kit.text(root, "17", 0.2, "#16120e", cal + Vector3(0, -0.05, 0.028), Vector3.ZERO)
	Kit.omni(root, cal + Vector3(0.0, 0.3, 0.32), "#ffd8a0", 0.35, 0.8, false, 0.0)
	# The card that says whose story this is.
	Kit.box(root, Vector3(0.92, 0.2, 0.03), Vector3(0.0, 2.28, -1.55), Kit.mat("#ece6d6", 0.9))
	Kit.text(root, "BLEACH'S CLAIM", 0.095, "#8a140e", Vector3(0.0, 2.28, -1.525), Vector3.ZERO)
	Kit.omni(root, Vector3(-1.6, 2.6, 0.8), "#5a78c0", 0.8, 4.0, false, 0.3)
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	var gt := node.global_transform
	var off := float(_p.get("off", 1e9))
	var k := Motion.in_cubic(clampf((t - (off - 0.28)) / 0.28, 0.0, 1.0))
	var angle := k * 1.45
	if t > off:
		angle = 1.45 + 0.1 * Motion.wobble(t - off, 5.0, 9.0)
	_lever.rotation.x = angle
	var grip: Vector3 = _lever.position + Basis(Vector3.RIGHT, _lever.rotation.x) * Vector3(0.12, 0.58, 0)
	var reach := Motion.out_cubic(clampf((t - (off - 1.3)) / 0.8, 0.0, 1.0))
	_hand.visible = t > off - 1.3
	_hand.position = grip + Vector3(0.9, -0.2, 0.4) * (1.0 - reach)
	var power := 1.0 - clampf((t - off) / 0.7, 0.0, 1.0)
	_scope.set_shader_parameter("t", t)
	_scope.set_shader_parameter("power", power)
	_green.light_energy = 1.1 * power
	# The dish turns, then winds down.
	var spin := t
	if t > off:
		var u := minf(t - off, 1.6)
		spin = off + u - u * u / 3.2
	_dish.rotation.y = 0.5 * sin(spin * 0.2) + spin * 1.35
	for i in _lamps.size():
		(_lamps[i] as Node3D).visible = t < off + 0.05 * i and (i == 0 or fmod(t * 1.7 + i * 0.31, 1.0) < 0.75)
	return {"dish": gt * (_dish.position + Vector3(0, 0.5, 0)), "scope": gt * Vector3(-0.38, 1.55, -1.0),
		"switch": gt * Vector3(0.72, 1.4, -0.9)}
