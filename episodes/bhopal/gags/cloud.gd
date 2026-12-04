## The MIC cloud over Jayaprakash Nagar, the night of 2-3 December 1984 (line 18), and its haze at dawn (line 20).
## Place at the world origin (the plant's coordinates: the wall at z 72, the basti from z 78 south; the north-south lane
## at x -18.5..-11 looks up at the vent stack, gags/plant.gd).
##
## The cloud: soft gas blobs in a low body that rolls south-east from the plant. Its leading edge is keyed:
##   params.front = [[t, z], ...]   the front's z (eased between keys); the body trails 70 m behind it
##   params.top   = metres           the body's height over the basti (default 6: it slides over the roofs, MIC is heavy)
##   params.shown_from = t           nothing before (the lane is clear and asleep)
##   params.dawn  = [t0, t1]         the cloud thins to a pale haze lying in the lanes (for line 20)
##   params.empty = t                 from t the cots are empty, the quilts thrown on the ground (the people have run)
## Dressing: sodium lamps along the stack lane, charpoys with sleepers wrapped in quilts at the lane sides, lit windows.
## Anchors: front, lane, lane_far (the lane's north end at the wall)
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")

const N := 420
const LANE_X := -14.75
const X0 := -70.0
const X1 := 60.0

var mat: ShaderMaterial
var blobs: Array = []
var seeds: Array = []
var sleepers: Array = []


func build(g: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "cloud"
	_material()
	_dress(root)
	var body := Node3D.new()
	body.name = "body"
	root.add_child(body)
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 18
	sm.rings = 9
	sm.material = mat
	var r := Kit.rng("mic_cloud")
	for i in N:
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
		blobs.append(mi)
		# x across the body, depth behind the front (0..1), height fraction, size, roll phase; a third hug the lane
		var x := r.randf_range(X0, X1) if i % 3 else LANE_X + r.randf_range(-3.0, 3.0)
		seeds.append([x, pow(r.randf(), 0.8), r.randf(), r.randf_range(0.7, 1.3), r.randf_range(0, TAU)])
	return root


func _material() -> void:
	mat = ShaderMaterial.new()
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode depth_draw_never, cull_back, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D nz : hint_default_white, repeat_enable, filter_linear_mipmap;
uniform float strength = 0.5;
uniform vec3 tint = vec3(0.86, 0.88, 0.8);
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = texture(nz, wpos.xz * 0.03 + vec2(TIME * 0.0, 0.0) + wpos.y * 0.02).r;
	ALBEDO = tint;
	ALPHA = clamp(pow(facing, 2.0) * (0.25 + 0.95 * n) * strength, 0.0, 1.0);
	BACKLIGHT = vec3(0.55);
}
"""
	mat.shader = s
	var n := FastNoiseLite.new()
	n.seed = 1984
	n.frequency = 0.03
	var nt := NoiseTexture2D.new()
	nt.noise = n
	nt.seamless = true
	nt.generate_mipmaps = true
	mat.set_shader_parameter("nz", nt)


func _dress(root: Node3D) -> void:
	var d := Node3D.new()
	d.name = "dress"
	root.add_child(d)
	var pole := Kit.mat(Color("#5d6166"), 0.5, 0.5)
	var r := Kit.rng("basti_night")
	# sodium lamps on poles along the stack lane, alternating sides
	var k := 0
	for z in [84.0, 99.0, 114.0, 129.0, 144.0]:
		var side := -1.0 if k % 2 == 0 else 1.0
		var x := LANE_X + side * 3.3
		Kit.cyl(d, 0.06, 0.08, 6.0, Vector3(x, 3.0, z), pole, 8)
		Kit.rod(d, Vector3(x, 5.9, z), Vector3(x - side * 1.2, 6.1, z), 0.04, pole)
		Kit.ball(d, 0.13, Vector3(x - side * 1.2, 6.0, z), Kit.lit(Color("#ffb257"), 5.0), 12)
		var l := Kit.omni(d, Vector3(x - side * 1.2, 5.6, z), Color("#ffa148"), 3.5, 16.0, k == 2)
		l.name = "lamp_%d" % k
		k += 1
	# charpoys at the lane sides with sleepers under quilts (the night was cold; people slept out in the lanes too)
	var wood := Kit.mat(Color("#6e4a2a"), 0.7)
	var weave := Kit.mat(Color("#c9b48a"), 0.9)
	var quilts := ["#9b2f3a", "#3d5a8a", "#c2873a", "#6b3d7a", "#2f6e5a"]
	for j in 7:
		var z := 86.0 + j * 9.0 + r.randf_range(-2, 2)
		var x := LANE_X + (-1.0 if j % 2 else 1.0) * r.randf_range(1.6, 2.2)
		var c := Node3D.new()
		c.position = Vector3(x, 0, z)
		c.rotation.y = PI / 2 + r.randf_range(-0.2, 0.2)
		d.add_child(c)
		Kit.box(c, Vector3(1.9, 0.06, 0.85), Vector3(0, 0.42, 0), weave)
		for lx in [-0.9, 0.9]:
			for lz in [-0.38, 0.38]:
				Kit.box(c, Vector3(0.06, 0.42, 0.06), Vector3(lx, 0.21, lz), wood)
		if j != 3:
			sleepers.append(Kit.ball(c, 0.32, Vector3(0.05, 0.6, 0), Kit.mat(Color(quilts[j % quilts.size()]), 0.9), 16, Vector3(2.6, 0.6, 1.0)))
			sleepers.append(Kit.ball(c, 0.12, Vector3(-0.78, 0.55, 0), Kit.mat(Color("#e8e2d2"), 0.9), 12, Vector3(1.2, 0.7, 1.4)))
			# the quilt thrown back on the ground beside it (seen once they have gone)
			var q := Kit.ball(c, 0.3, Vector3(0.3, 0.06, 0.75), Kit.mat(Color(quilts[j % quilts.size()]), 0.9), 14, Vector3(2.4, 0.25, 1.3))
			q.visible = false
			q.set_meta("thrown", true)
			sleepers.append(q)
	# lit windows: small warm panes scattered over the basti fronts (z 78 row, facing the wall) and the lane
	for j in 26:
		var x := r.randf_range(-60.0, 50.0)
		if absf(x - LANE_X) < 7.0:
			continue
		Kit.box(d, Vector3(0.7, 0.8, 0.03), Vector3(x, r.randf_range(1.4, 1.8), 77.95), Kit.lit(Color("#ffc874"), 1.6))
	# a dog asleep in the lane
	Kit.ball(d, 0.22, Vector3(LANE_X + 0.8, 0.18, 108.0), Kit.mat(Color("#8a6a48"), 0.9), 12, Vector3(1.8, 0.8, 1.0))


func _keyed(keys: Array, t: float, default: float) -> float:
	if keys.is_empty():
		return default
	if t <= float(keys[0][0]):
		return float(keys[0][1])
	for i in range(1, keys.size()):
		if t < float(keys[i][0]):
			var k := (t - float(keys[i - 1][0])) / maxf(0.01, float(keys[i][0]) - float(keys[i - 1][0]))
			return lerpf(float(keys[i - 1][1]), float(keys[i][1]), Motion.smooth(k))
	return float(keys[-1][1])


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var front := _keyed(p.get("front", []), t, 60.0)
	var top := float(p.get("top", 6.0))
	var on := t >= float(p.get("shown_from", -INF))
	var gone := t >= float(p.get("empty", INF))        # at dawn the cots are empty, quilts thrown on the ground
	for sl in sleepers:
		sl.visible = gone if sl.has_meta("thrown") else not gone
	var dawn_k := 0.0
	if p.has("dawn"):
		var dw: Array = p["dawn"]
		dawn_k = clampf((t - float(dw[0])) / maxf(0.01, float(dw[1]) - float(dw[0])), 0.0, 1.0) if t >= float(dw[0]) else 0.0
	mat.set_shader_parameter("strength", lerpf(0.85, 0.35, dawn_k))
	mat.set_shader_parameter("tint", Vector3(0.86, 0.88, 0.8).lerp(Vector3(1.0, 0.86, 0.82), dawn_k))
	for i in N:
		var mi := blobs[i] as MeshInstance3D
		mi.visible = on
		if not on:
			continue
		var s: Array = seeds[i]
		var depth := float(s[1]) * 70.0                       # metres behind the front
		var z := front - depth
		# the front edge rolls: blobs near it rise and tumble forward
		var near := clampf(1.0 - depth / 12.0, 0.0, 1.0)
		var roll := float(s[4]) + t * 1.6
		var h := lerpf(0.6, top, float(s[2]))
		if dawn_k > 0.0:
			h = lerpf(h, 0.4 + 1.6 * float(s[2]), dawn_k)
		var y := h * (1.0 - 0.35 * near) + near * 1.4 * sin(roll)
		z += near * 1.0 * cos(roll)
		# heavier near the plant end (behind), drifting east with the wind
		var x := float(s[0]) + 0.08 * depth + 0.6 * sin(t * 0.3 + float(s[4]))
		mi.position = Vector3(x, maxf(y, 0.3), z)
		var rad := float(s[3]) * lerpf(2.6, 4.2, float(s[2])) * (0.75 + 0.25 * near)
		if dawn_k > 0.0:
			rad *= lerpf(1.0, 1.6, dawn_k)
		mi.scale = Vector3(rad * 1.3, rad * 0.7, rad * 1.3)
	return {"front": Vector3(LANE_X, 1.5, front), "lane": Vector3(LANE_X, 1.4, 115.0), "lane_far": Vector3(LANE_X, 1.5, 76.0)}
