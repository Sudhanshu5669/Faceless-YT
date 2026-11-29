## library:clip_screen — a real video clip playing on a device in the scene (afterhour: Jensen Huang's real "I've
## cleaned more toilets than all of you combined" plays on a tablet, with his real voice). The user allows real clips
## (2026-11-29); facts and quotes must stay accurate and every clip is credited (AGENTS.md rule 4).
##
## Cut the clip first:  python pipeline/tf.py clip <episode> <name> <video> --from 12.3 --to 15.8 --credit "..."
## (frames in episodes/<id>/clips/<name>/, its sound in episodes/<id>/audio/clip_<name>.wav for an sfx).
##
##   {"id": "jensen_clip", "script": "library:clip_screen", "t": <time>, "until": <time>, "at": <point>,
##    "face": <camera side>, "params": {"clip": "episodes/<id>/clips/<name>", "start": <time>, "device": "tablet",
##    "size": 1.0, "rate": 1.0, "loop": false, "enter": "none"}}
##
## device: "tablet" (landscape, dark bezel), "phone" (portrait body, the clip letterboxed), "tv" (monitor on a stand),
## "bare" (just the picture: a projection, a cinema screen). size: the screen's width in metres for "bare", a scale
## for the rest. start (default the gag's t): the clip's first frame; before it the first frame holds, after the end
## the last frame holds (or it loops). Frames are a pure function of time, so renders can seek.
## Anchors: "<id>.screen" (centre of the picture), "<id>.top".
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Toon = preload("res://scripts/actors/toon.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Paths = preload("res://scripts/core/paths.gd")

const DEVICES := ["tablet", "phone", "tv", "bare"]
const PARAMS := ["clip", "start", "device", "size", "rate", "loop", "enter"]

var _meta := {}
var _mat: ShaderMaterial
var _body: Node3D
var _frames := {}       # index -> ImageTexture (loaded on first use)
var _screen_c := Vector3.ZERO
var _top_y := 1.0


func validate(g: Dictionary) -> Array:
	var e := []
	var p: Dictionary = g.get("params", {})
	for k in p:
		if not (k in PARAMS):
			e.append("clip_screen: unknown param '%s' (known: %s)" % [k, ", ".join(PackedStringArray(PARAMS))])
	if String(p.get("device", "tablet")) not in DEVICES:
		e.append("clip_screen: device must be one of %s" % [DEVICES])
	var clip := String(p.get("clip", ""))
	if clip == "" or not FileAccess.file_exists(Paths.repo_path(clip + "/clip.json")):
		e.append("clip_screen: no clip at '%s' (cut one with: python pipeline/tf.py clip <episode> <name> <video> --from --to)" % clip)
	return e


static var _shader: Shader


static func _screen_shader() -> Shader:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = """
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
uniform sampler2D frame : source_color, filter_linear;
uniform float gain = 1.3;
void fragment() {
	ALBEDO = texture(frame, UV).rgb * gain;
}
"""
	return _shader


func _load_meta(clip: String) -> void:
	var r := Paths.load_json(Paths.repo_path(clip + "/clip.json"))
	_meta = r["data"] if r["ok"] else {"fps": 30, "frames": 1, "size": [16, 9]}


func _frame(clip: String, i: int) -> Texture2D:
	if not _frames.has(i):
		var img := Image.new()
		if img.load(Paths.repo_path("%s/%05d.jpg" % [clip, i + 1])) != OK:
			_frames[i] = null
		else:
			_frames[i] = ImageTexture.create_from_image(img)
	return _frames[i]


func build(g: Dictionary) -> Node3D:
	var p: Dictionary = g.get("params", {})
	_load_meta(String(p["clip"]))
	var s := float(p.get("size", 1.0))
	var sz: Array = _meta.get("size", [16, 9])
	var aspect := float(sz[1]) / maxf(1.0, float(sz[0]))   # h / w
	var root := Node3D.new()
	_body = Node3D.new()
	root.add_child(_body)
	# Unshaded: the picture is exactly the clip, untouched by the set's lights or sky (a lit material greyed its
	# blacks); `gain` lifts it past the tone mapper so a white frame still reads white.
	_mat = ShaderMaterial.new()
	_mat.shader = _screen_shader()
	var dark := Toon.material(Color("16171b"), Toon.OUTLINE * 0.5)
	var pw := 0.0
	var ph := 0.0
	var cy := 0.0
	match String(p.get("device", "tablet")):
		"tablet":
			pw = 0.55 * s
			ph = pw * aspect
			cy = ph * 0.5 + 0.04 * s
			Kit.slab(_body, Vector3(pw + 0.07 * s, 0.025 * s, ph + 0.07 * s), 0.03 * s, Vector3(0, cy, 0), dark, Vector3(PI / 2, 0, 0))
		"phone":
			var bw := 0.13 * s
			var bh := 0.26 * s
			pw = bw * 0.88
			ph = pw * aspect
			cy = bh * 0.5
			Kit.slab(_body, Vector3(bw, 0.018 * s, bh), 0.018 * s, Vector3(0, cy, 0), dark, Vector3(PI / 2, 0, 0))
			Kit.slab(_body, Vector3(bw * 0.88, 0.002 * s, bh * 0.9), 0.012 * s, Vector3(0, cy, 0.0095 * s), Kit.mat("#000000", 0.4), Vector3(PI / 2, 0, 0))
		"tv":
			pw = 1.3 * s
			ph = pw * aspect
			cy = ph * 0.5 + 0.55 * s
			Kit.slab(_body, Vector3(pw + 0.08 * s, 0.07 * s, ph + 0.08 * s), 0.02 * s, Vector3(0, cy, 0), dark, Vector3(PI / 2, 0, 0))
			Kit.box(_body, Vector3(0.08 * s, 0.5 * s, 0.06 * s), Vector3(0, 0.27 * s, -0.02 * s), dark)
			Kit.box(_body, Vector3(0.5 * s, 0.03 * s, 0.28 * s), Vector3(0, 0.015 * s, 0), dark)
		"bare":
			pw = s
			ph = pw * aspect
			cy = ph * 0.5
	var z: float = float({"tablet": 0.0135, "phone": 0.0115, "tv": 0.037, "bare": 0.0}[String(p.get("device", "tablet"))]) * s
	var q := Kit.quad(_body, Vector2(pw, ph), Vector3(0, cy, z), _mat)
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_screen_c = Vector3(0, cy, z)
	_top_y = cy + ph * 0.5 + 0.12 * s
	return root


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var t0 := float(g.get("t", 0.0))
	var start := float(p.get("start", t0))
	var fps := float(_meta.get("fps", 30))
	var n := int(_meta.get("frames", 1))
	var i := int(floor(maxf(0.0, t - start) * fps * float(p.get("rate", 1.0))))
	i = posmod(i, n) if bool(p.get("loop", false)) else clampi(i, 0, n - 1)
	var tex := _frame(String(p["clip"]), i)
	if tex != null and _mat.get_shader_parameter("frame") != tex:
		_mat.set_shader_parameter("frame", tex)
	_body.scale = Vector3.ONE
	if String(p.get("enter", "none")) == "pop":
		_body.scale = Vector3.ONE * maxf(0.001, Motion.out_back(clampf((t - t0) / 0.3, 0.0, 1.0), 1.6))
	var gt := node.global_transform
	return {"screen": gt * _screen_c, "top": gt * Vector3(0, _top_y, 0)}
