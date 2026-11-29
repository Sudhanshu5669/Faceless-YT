## library:display — numbers on real objects (afterhour rule: a number never floats; it lives on a display that fits
## the place). One gag, six kinds:
##
##   led_board    a dark LED board with a bezel (casino jackpot, money tally, stock ticker); can hang from the ceiling
##   calendar     a wall calendar whose pages flip to the spoken year/month (every time jump in the episode)
##   phone        a phone with a counter on its screen; screen states (a green NOW), buzzes
##   stopwatch    an analogue stopwatch whose hand sweeps to the value, with a small readout
##   tv_chart     a monitor drawing a line chart; it can turn red and dive (profit → losses)
##   scale        a hanging spring scale whose needle swings to the weight
##
##   {"id": "money", "script": "library:display", "t": <time>, "at": <point>, "face": <camera side>,
##    "params": {"kind": "led_board", "size": 1.0,
##               "count": {"from": 6200, "to": 10000, "land": {"line": "n12", "word": "10,000"}},
##               "prefix": "$", "suffix": "", "decimals": 0, "commas": true, "group": "western",
##               "then": [[{"line": "n12", "word": "day"}, "$10,000 / DAY"]],
##               "title": "", "color": "#39ff7a", "land_color": "#ffd84a", "enter": "none", "hang": false}}
##
## count: {"from", "to", "land"} (eases from `from` at the gag's t to `to` at `land`), or {"keys": [[t, v], ...]}.
## then: [[time, "text"], ...] replaces the shown text from that time (the unit lands on its own word).
## enter: "none" (already in the place; the default: real objects don't pop) or "pop" (out-back scale-in).
##
## Kind params:
##   calendar   "pages": ["2006", "2007", ...] or [{"top": "JUNE", "big": "2014"}, ...], "header" (default top text),
##              "flips": {"from": <time>, "land": <time>} (the last page lands on `land`), "header_color"
##   phone      "caption" (under the number, e.g. "SPINS"), "screen" (screen colour), "states": [[time,
##              {"text", "caption", "screen", "ink"}], ...], "buzz": [time, ...], "rec": true (a red REC dot)
##   stopwatch  "full" (value of one full turn, default 1.0), readout uses prefix/suffix/decimals
##   tv_chart   "title", "points": [0..1, ...], "draw": {"from", "until"}, "turn": {"t", "points", "color", "dur"},
##              "line_color"
##   scale      "max" (full dial), readout uses prefix/suffix/decimals
##
## Anchors: "<id>.top" (above the object, for stacking reveals in 9:16), "<id>.screen" (its face), "<id>.hook"
## (scale: where the load hangs; phone: the bottom edge, for a hand).
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Toon = preload("res://scripts/actors/toon.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const Reveals = preload("res://scripts/timeline/reveals.gd")

const KINDS := ["led_board", "calendar", "phone", "stopwatch", "tv_chart", "scale"]
const PARAMS := ["kind", "size", "count", "prefix", "suffix", "decimals", "commas", "group", "then", "title", "color",
	"land_color", "enter", "hang", "pages", "header", "header_color", "flips", "caption", "screen", "states", "buzz",
	"rec", "full", "points", "draw", "turn", "line_color", "max"]
const FLIP := 0.18          # seconds a calendar page takes to flip
const BUZZ := 0.35          # seconds a phone buzz lasts
const CHART_SEGS := 24      # line resolution of tv_chart

var _n := {}                # named nodes of this instance
var _top_y := 1.0
var _screen_y := 0.5
var _hook_y := 0.0


func validate(g: Dictionary) -> Array:
	var e := []
	var p: Dictionary = g.get("params", {})
	for k in p:
		if not (k in PARAMS):
			e.append("display: unknown param '%s' (known: %s)" % [k, ", ".join(PackedStringArray(PARAMS))])
	var kind := String(p.get("kind", ""))
	if not (kind in KINDS):
		e.append("display: kind must be one of %s" % [KINDS])
		return e
	if p.has("count"):
		var c = p["count"]
		if typeof(c) != TYPE_DICTIONARY or not (c.has("keys") or c.has("to")):
			e.append("display: count is {from, to, land} or {keys: [[t, v], ...]}")
	elif kind in ["led_board", "phone", "stopwatch", "scale"] and not p.has("then") and not p.has("states"):
		e.append("display %s: needs a 'count' (or 'then' text)" % kind)
	if kind == "calendar":
		if typeof(p.get("pages")) != TYPE_ARRAY or (p["pages"] as Array).is_empty():
			e.append("display calendar: needs 'pages' (e.g. [\"2006\", \"2007\", \"2008\", \"2009\"])")
		elif (p["pages"] as Array).size() > 1 and typeof(p.get("flips")) != TYPE_DICTIONARY:
			e.append("display calendar: several pages need 'flips': {from, land}")
	if kind == "tv_chart" and (typeof(p.get("points")) != TYPE_ARRAY or (p["points"] as Array).size() < 2):
		e.append("display tv_chart: needs 'points' (two or more values 0..1)")
	if String(p.get("enter", "none")) not in ["none", "pop"]:
		e.append("display: enter must be \"none\" or \"pop\"")
	return e


# --- build ---------------------------------------------------------------------------------------

func build(g: Dictionary) -> Node3D:
	var p: Dictionary = g.get("params", {})
	var s := float(p.get("size", 1.0))
	var root := Node3D.new()
	var body := Node3D.new()
	body.name = "body"
	root.add_child(body)
	_n["body"] = body
	match String(p["kind"]):
		"led_board":
			_build_led(body, p, s)
		"calendar":
			_build_calendar(body, p, s)
		"phone":
			_build_phone(body, p, s)
		"stopwatch":
			_build_stopwatch(body, p, s)
		"tv_chart":
			_build_chart(body, p, s)
		"scale":
			_build_scale(body, p, s)
	return root


func _label(parent: Node3D, txt: String, h: float, col: Color, pos: Vector3, glow: float = 0.0, bold: bool = true) -> Label3D:
	var l := Kit.text(parent, txt, h, col, pos, Vector3.ZERO, bold, glow)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## Glowing screen text: an emissive TextMesh (a Label3D can't go brighter than white, and the tone mapper greys it).
func _glow_text(parent: Node3D, txt: String, h: float, col: Color, pos: Vector3, energy: float = 1.6) -> MeshInstance3D:
	var tm := TextMesh.new()
	tm.font = Reveals.font()
	tm.text = txt
	tm.font_size = 64
	tm.pixel_size = h / 64.0
	tm.depth = h * 0.04
	tm.curve_step = 2.0
	var mi := MeshInstance3D.new()
	mi.mesh = tm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


func _glow_color(mi: MeshInstance3D, col: Color, energy: float) -> void:
	var m := mi.material_override as StandardMaterial3D
	if m.albedo_color != col or not is_equal_approx(m.emission_energy_multiplier, energy):
		m.albedo_color = col
		m.emission = col
		m.emission_energy_multiplier = energy


func _build_led(b: Node3D, p: Dictionary, s: float) -> void:
	var w := 1.6 * s
	var h := 0.55 * s
	var y := h * 0.5
	var title := String(p.get("title", ""))
	if title != "":
		h += 0.2 * s
	var cy := h * 0.5
	Kit.slab(b, Vector3(w + 0.08 * s, 0.12 * s, h + 0.08 * s), 0.05 * s, Vector3(0, cy, -0.03 * s), Toon.material(Color("d9a521"), Toon.OUTLINE * 0.6), Vector3(PI / 2, 0, 0))
	Kit.slab(b, Vector3(w, 0.1 * s, h), 0.035 * s, Vector3(0, cy, 0), Kit.mat("#101014", 0.6), Vector3(PI / 2, 0, 0))
	# Bulbs round the bezel, like a casino sign.
	var bulb := Kit.lit("#ffe9a8", 2.2)
	var nx := 9
	for i in nx:
		var x := lerpf(-w * 0.5, w * 0.5, float(i) / (nx - 1))
		Kit.ball(b, 0.018 * s, Vector3(x, cy + h * 0.5 + 0.02 * s, 0.03 * s), bulb, 10)
		Kit.ball(b, 0.018 * s, Vector3(x, cy - h * 0.5 - 0.02 * s, 0.03 * s), bulb, 10)
	var col := Color(String(p.get("color", "#39ff7a")))
	if title != "":
		_glow_text(b, title, 0.11 * s, Color("ffd84a"), Vector3(0, h - 0.13 * s, 0.056 * s), 1.2)
	_n["value"] = _glow_text(b, "", 0.3 * s, col, Vector3(0, y, 0.056 * s), 1.4)
	_n["value_h"] = 0.3 * s
	_n["value_w"] = w * 0.92
	Kit.omni(b, Vector3(0, cy, 0.6 * s), col, 0.5, 2.2 * s)
	if bool(p.get("hang", false)):
		var chrome := Kit.mat("#b8bcc4", 0.3, 0.9)
		for sx in [-1.0, 1.0]:
			Kit.rod(b, Vector3(sx * w * 0.35, h + 0.04 * s, 0), Vector3(sx * w * 0.35, h + 1.6 * s, 0), 0.012 * s, chrome)
	_top_y = h + 0.15 * s
	_screen_y = cy


func _calendar_page(b: Node3D, name: String, w: float, h: float, z: float, hc: Color, s: float) -> Node3D:
	var pivot := Node3D.new()      # hinge at the top edge
	pivot.name = name
	pivot.position = Vector3(0, h, z)
	b.add_child(pivot)
	var paper := Toon.material(Color("fbf7ee"), 0.0)
	Kit.box(pivot, Vector3(w, h, 0.006 * s), Vector3(0, -h * 0.5, 0), paper)
	Kit.box(pivot, Vector3(w, h * 0.2, 0.008 * s), Vector3(0, -h * 0.1, 0.001), Toon.material(hc, 0.0))
	var top := _label(pivot, "", h * 0.09, Color.WHITE, Vector3(0, -h * 0.1, 0.007 * s))
	top.name = "top"
	var big := _label(pivot, "", h * 0.2, hc, Vector3(0, -h * 0.36, 0.005 * s))
	big.name = "big"
	# The day grid: 7 x 5 small squares, one circled.
	var cell := Kit.mat("#d8d2c4", 0.9)
	for r in 5:
		for c in 7:
			var x := lerpf(-w * 0.38, w * 0.38, float(c) / 6.0)
			var y := -h * 0.56 - float(r) * h * 0.08
			Kit.box(pivot, Vector3(w * 0.075, h * 0.05, 0.002 * s), Vector3(x, y, 0.004 * s), cell)
	return pivot


func _build_calendar(b: Node3D, p: Dictionary, s: float) -> void:
	var w := 0.6 * s
	var h := 0.8 * s
	var hc := Color(String(p.get("header_color", "#d8312b")))
	Kit.box(b, Vector3(w + 0.04 * s, h + 0.04 * s, 0.01 * s), Vector3(0, h * 0.5, -0.008 * s), Toon.material(Color("6b4a2e"), Toon.OUTLINE * 0.4))
	_n["back"] = _calendar_page(b, "back", w, h, 0.0, hc, s)
	_n["front"] = _calendar_page(b, "front", w, h, 0.01 * s, hc, s)
	(_n["front"] as Node3D).set_meta("y0", h)
	(_n["front"] as Node3D).set_meta("z0", 0.01 * s)
	_n["cal_h"] = h
	var ring := Kit.mat("#9aa0a8", 0.3, 0.9)
	for i in 6:
		var x := lerpf(-w * 0.4, w * 0.4, float(i) / 5.0)
		Kit.cyl(b, 0.012 * s, 0.012 * s, 0.03 * s, Vector3(x, h + 0.005 * s, 0.012 * s), ring, 10, Vector3(0, 0, PI / 2))
	Kit.ball(b, 0.015 * s, Vector3(0, h + 0.05 * s, -0.005 * s), ring)   # the nail
	_top_y = h + 0.12 * s
	_screen_y = h * 0.5


func _build_phone(b: Node3D, p: Dictionary, s: float) -> void:
	var w := 0.13 * s
	var h := 0.26 * s
	Kit.slab(b, Vector3(w, 0.018 * s, h), 0.018 * s, Vector3(0, h * 0.5, 0), Toon.material(Color("1a1b20"), Toon.OUTLINE * 0.4), Vector3(PI / 2, 0, 0))
	var scr := StandardMaterial3D.new()
	scr.albedo_color = Color(String(p.get("screen", "#0d1420")))
	scr.emission_enabled = true
	scr.emission = scr.albedo_color
	scr.emission_energy_multiplier = 0.55
	_n["screen_mat"] = scr
	Kit.slab(b, Vector3(w * 0.88, 0.002 * s, h * 0.9), 0.012 * s, Vector3(0, h * 0.5, 0.0095 * s), scr, Vector3(PI / 2, 0, 0))
	Kit.box(b, Vector3(w * 0.3, h * 0.025, 0.002 * s), Vector3(0, h * 0.93, 0.0115 * s), Kit.mat("#000000", 0.5))   # the notch
	_n["value"] = _glow_text(b, "", h * 0.17, Color.WHITE, Vector3(0, h * 0.55, 0.011 * s), 1.4)
	_n["value_h"] = h * 0.17
	_n["value_w"] = w * 0.8
	_n["caption"] = _glow_text(b, String(p.get("caption", "")), h * 0.07, Color("b9c4d6"), Vector3(0, h * 0.4, 0.011 * s), 1.0)
	if bool(p.get("rec", false)):
		Kit.ball(b, 0.007 * s, Vector3(-w * 0.3, h * 0.84, 0.012 * s), Kit.lit("#ff2d2d", 3.0), 8)
		_glow_text(b, "REC", h * 0.045, Color("ff5a5a"), Vector3(-w * 0.16, h * 0.84, 0.011 * s), 1.2)
	_top_y = h + 0.08 * s
	_screen_y = h * 0.5
	_hook_y = 0.0


func _build_stopwatch(b: Node3D, p: Dictionary, s: float) -> void:
	var r := 0.22 * s
	var cy := r
	var chrome := Toon.material(Color("c9ccd2"), Toon.OUTLINE * 0.5)
	Kit.cyl(b, r, r, 0.08 * s, Vector3(0, cy, 0), chrome, 40, Vector3(PI / 2, 0, 0))
	Kit.cyl(b, r * 0.88, r * 0.88, 0.01 * s, Vector3(0, cy, 0.042 * s), Toon.material(Color("fdfdfb"), 0.0), 40, Vector3(PI / 2, 0, 0))
	Kit.cyl(b, 0.035 * s, 0.035 * s, 0.06 * s, Vector3(0, cy + r + 0.03 * s, 0), chrome, 16)              # crown
	Kit.cyl(b, 0.05 * s, 0.05 * s, 0.02 * s, Vector3(0, cy + r + 0.07 * s, 0), chrome, 16)
	var ink := Kit.mat("#222222", 0.8)
	for i in 60:
		var a := TAU * float(i) / 60.0
		var long := i % 5 == 0
		var rr := r * (0.78 if long else 0.81)
		Kit.box(b, Vector3(0.006 * s if long else 0.003 * s, (0.05 if long else 0.025) * s, 0.002 * s),
			Vector3(sin(a) * rr, cy + cos(a) * rr, 0.048 * s), ink, Vector3(0, 0, -a))
	var hand := Node3D.new()
	hand.position = Vector3(0, cy, 0.052 * s)
	b.add_child(hand)
	Kit.box(hand, Vector3(0.008 * s, r * 0.78, 0.003 * s), Vector3(0, r * 0.3, 0), Kit.mat("#e02424", 0.6))
	Kit.ball(b, 0.016 * s, Vector3(0, cy, 0.054 * s), Kit.mat("#e02424", 0.6), 12)
	_n["hand"] = hand
	_n["value"] = _label(b, "", 0.06 * s, Color("222222"), Vector3(0, cy - r * 0.42, 0.049 * s), 0.0)
	_n["value_h"] = 0.06 * s
	_n["value_w"] = r * 0.9
	_top_y = cy + r + 0.15 * s
	_screen_y = cy


func _build_chart(b: Node3D, p: Dictionary, s: float) -> void:
	var w := 1.4 * s
	var h := 0.85 * s
	var cy := h * 0.5 + 0.1 * s
	Kit.slab(b, Vector3(w + 0.06 * s, 0.07 * s, h + 0.06 * s), 0.025 * s, Vector3(0, cy, 0), Toon.material(Color("17181c"), Toon.OUTLINE * 0.5), Vector3(PI / 2, 0, 0))
	Kit.box(b, Vector3(w, h, 0.004 * s), Vector3(0, cy, 0.037 * s), Kit.lit("#0e2340", 0.9))
	var grid := Kit.lit("#2a4f7a", 0.8)
	for i in 5:
		Kit.box(b, Vector3(w * 0.86, 0.004 * s, 0.002 * s), Vector3(0, cy - h * 0.36 + h * 0.16 * i, 0.04 * s), grid)
	_label(b, String(p.get("title", "")), h * 0.09, Color.WHITE, Vector3(0, cy + h * 0.4, 0.041 * s), 1.3)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(String(p.get("line_color", "#3dff8a"))) * 1.6
	_n["line_mat"] = m
	var seg := BoxMesh.new()
	seg.size = Vector3(1.0, 0.018 * s, 0.006 * s)
	var segs := []
	for i in CHART_SEGS:
		var mi := MeshInstance3D.new()
		mi.mesh = seg
		mi.material_override = m
		b.add_child(mi)
		segs.append(mi)
	_n["segs"] = segs
	var head := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.035 * s
	cone.height = 0.07 * s
	head.mesh = cone
	head.material_override = m
	b.add_child(head)
	_n["head"] = head
	_n["plot"] = Rect2(-w * 0.43, cy - h * 0.36, w * 0.86, h * 0.64)
	_n["plot_z"] = 0.045 * s
	Kit.omni(b, Vector3(0, cy, 0.7 * s), Color("7fb2ff"), 0.4, 2.0 * s)
	_top_y = cy + h * 0.5 + 0.15 * s
	_screen_y = cy


func _build_scale(b: Node3D, p: Dictionary, s: float) -> void:
	var r := 0.2 * s
	var cy := 0.45 * s
	var brass := Toon.material(Color("d6a63a"), Toon.OUTLINE * 0.5)
	var steel := Kit.mat("#a9aeb6", 0.35, 0.9)
	Kit.cyl(b, r, r, 0.07 * s, Vector3(0, cy, 0), brass, 40, Vector3(PI / 2, 0, 0))
	Kit.cyl(b, r * 0.86, r * 0.86, 0.01 * s, Vector3(0, cy, 0.037 * s), Toon.material(Color("fbf8f0"), 0.0), 40, Vector3(PI / 2, 0, 0))
	var ink := Kit.mat("#2a2a2a", 0.8)
	for i in 11:
		var a := deg_to_rad(lerpf(-135.0, 135.0, float(i) / 10.0))
		Kit.box(b, Vector3(0.006 * s, 0.035 * s, 0.002 * s), Vector3(sin(a) * r * 0.72, cy + cos(a) * r * 0.72, 0.043 * s), ink, Vector3(0, 0, -a))
	var needle := Node3D.new()
	needle.position = Vector3(0, cy, 0.047 * s)
	b.add_child(needle)
	Kit.box(needle, Vector3(0.008 * s, r * 0.7, 0.003 * s), Vector3(0, r * 0.28, 0), Kit.mat("#d42020", 0.6))
	Kit.ball(b, 0.015 * s, Vector3(0, cy, 0.05 * s), Kit.mat("#d42020", 0.6), 12)
	_n["needle"] = needle
	_n["value"] = _label(b, "", 0.055 * s, Color("2a2a2a"), Vector3(0, cy - r * 0.45, 0.044 * s), 0.0)
	_n["value_h"] = 0.055 * s
	_n["value_w"] = r * 0.9
	# Top ring and hook; the bottom hook is where the load hangs.
	Kit.rod(b, Vector3(0, cy + r, 0), Vector3(0, cy + r + 0.12 * s, 0), 0.01 * s, steel)
	Kit.cyl(b, 0.04 * s, 0.04 * s, 0.012 * s, Vector3(0, cy + r + 0.16 * s, 0), steel, 16, Vector3(PI / 2, 0, 0))
	Kit.rod(b, Vector3(0, cy - r, 0), Vector3(0, cy - r - 0.12 * s, 0), 0.01 * s, steel)
	Kit.cyl(b, 0.035 * s, 0.035 * s, 0.012 * s, Vector3(0, cy - r - 0.15 * s, 0), steel, 16, Vector3(PI / 2, 0, 0))
	_hook_y = cy - r - 0.18 * s
	_top_y = cy + r + 0.3 * s
	_screen_y = cy


# --- pose ----------------------------------------------------------------------------------------

## The counted value at t (the reveals counter rule: ease out from `from` at t0 to `to` at `land`).
static func value_at(c: Dictionary, t: float, t0: float) -> Dictionary:
	var keys: Array = c.get("keys", [])
	if keys.is_empty():
		keys = [[t0, float(c.get("from", 0.0))], [float(c.get("land", t0 + 1.5)), float(c["to"])]]
	var v := float(keys[0][1])
	for i in range(1, keys.size()):
		var ta := float(keys[i - 1][0])
		var tb := float(keys[i][0])
		if t >= tb:
			v = float(keys[i][1])
		elif t > ta:
			var k := (t - ta) / maxf(tb - ta, 0.001)
			v = lerpf(float(keys[i - 1][1]), float(keys[i][1]), 1.0 - pow(1.0 - k, 3.0))
			break
	var land := float(keys[-1][0])
	return {"v": float(keys[-1][1]) if t >= land else v, "landed": t >= land, "since": t - land}


func _text_at(p: Dictionary, t: float, t0: float) -> Dictionary:
	var out := {"text": "", "landed": false, "since": -1.0, "v": 0.0}
	if p.has("count"):
		var r := value_at(p["count"], t, t0)
		out.merge(r, true)
		out["text"] = Reveals.format_number(float(r["v"]), int(p.get("decimals", 0)), bool(p.get("commas", true)),
			String(p.get("prefix", "")), String(p.get("suffix", "")), String(p.get("group", "western")))
	for th in p.get("then", []):
		if t >= float(th[0]):
			out["text"] = String(th[1])
			out["landed"] = true
			out["since"] = t - float(th[0])
	return out


func _set_text(l: Node3D, txt: String) -> void:
	var tm: TextMesh = (l as MeshInstance3D).mesh as TextMesh if l is MeshInstance3D else null
	var cur: String = tm.text if tm != null else (l as Label3D).text
	if cur == txt:
		return
	# Shrink long text to fit the face (approximate glyph width 0.6 em).
	var h := float(_n.get("value_h", 0.1))
	var fit := float(_n.get("value_w", 1.0)) / maxf(0.001, txt.length() * 0.6 * h)
	var px := h * minf(1.0, fit) / 64.0
	if tm != null:
		tm.text = txt
		tm.pixel_size = px
	else:
		(l as Label3D).text = txt
		(l as Label3D).pixel_size = px


func pose(node: Node3D, g: Dictionary, t: float, ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g.get("params", {})
	var t0 := float(g.get("t", 0.0))
	var s := float(p.get("size", 1.0))
	var body: Node3D = _n["body"]
	body.scale = Vector3.ONE
	body.position = Vector3.ZERO
	body.rotation = Vector3.ZERO
	if String(p.get("enter", "none")) == "pop":
		body.scale = Vector3.ONE * maxf(0.001, Motion.out_back(clampf((t - t0) / 0.3, 0.0, 1.0), 1.6))
	var land_col := Color(String(p.get("land_color", "#ffd84a")))
	match String(p["kind"]):
		"led_board":
			var r := _text_at(p, t, t0)
			var l: MeshInstance3D = _n["value"]
			_set_text(l, String(r["text"]))
			var base := Color(String(p.get("color", "#39ff7a")))
			var pulse := 1.0
			if bool(r["landed"]):
				var k := clampf(float(r["since"]) / 0.35, 0.0, 1.0)
				pulse = 1.0 + 0.5 * sin(k * PI)
				base = land_col
			_glow_color(l, base, 1.4 * pulse)
			l.scale = Vector3.ONE * (1.0 + 0.1 * (pulse - 1.0) * 2.0)
		"calendar":
			_pose_calendar(p, t)
		"phone":
			_pose_phone(p, t, t0, s, body)
		"stopwatch":
			var r2 := _text_at(p, t, t0)
			_set_text(_n["value"], String(r2["text"]))
			var full := float(p.get("full", 1.0))
			(_n["hand"] as Node3D).rotation.z = -TAU * float(r2["v"]) / maxf(full, 0.0001)
		"tv_chart":
			_pose_chart(p, t)
		"scale":
			var r3 := _text_at(p, t, t0)
			_set_text(_n["value"], String(r3["text"]))
			var mx := float(p.get("max", 100.0))
			var a := lerpf(-135.0, 135.0, clampf(float(r3["v"]) / maxf(mx, 0.0001), 0.0, 1.0))
			if bool(r3["landed"]):
				a += 8.0 * exp(-float(r3["since"]) * 5.0) * sin(float(r3["since"]) * 22.0)   # the needle settles
				body.position.y = -0.015 * s * exp(-float(r3["since"]) * 4.0) * cos(float(r3["since"]) * 14.0)
			(_n["needle"] as Node3D).rotation.z = -deg_to_rad(a)
	var gt := node.global_transform
	return {"top": gt * Vector3(0, _top_y, 0), "screen": gt * Vector3(0, _screen_y, 0.05 * s),
		"hook": gt * Vector3(0, _hook_y, 0)}


func _page_parts(p: Dictionary, i: int) -> Array:
	var pages: Array = p["pages"]
	var pg = pages[clampi(i, 0, pages.size() - 1)]
	if typeof(pg) == TYPE_DICTIONARY:
		return [String(pg.get("top", p.get("header", ""))), String(pg.get("big", ""))]
	return [String(p.get("header", "")), str(pg)]


func _fill_page(page: Node3D, parts: Array) -> void:
	var top := page.get_node("top") as Label3D
	var big := page.get_node("big") as Label3D
	if top.text != parts[0]:
		top.text = parts[0]
	if big.text != parts[1]:
		big.text = parts[1]


func _pose_calendar(p: Dictionary, t: float) -> void:
	var n := (p["pages"] as Array).size()
	var front: Node3D = _n["front"]
	var back: Node3D = _n["back"]
	if n <= 1:
		_fill_page(front, _page_parts(p, 0))
		back.visible = false
		return
	var f: Dictionary = p["flips"]
	var a := float(f.get("from", 0.0))
	var b := float(f["land"])
	var gap := (b - a) / float(n - 1)
	var dur := minf(FLIP, gap * 0.8)
	var cur := 0
	var phase := 0.0
	for j in n - 1:
		var end := a + gap * float(j + 1)
		if t >= end:
			cur = j + 1
		elif t > end - dur:
			cur = j
			phase = (t - (end - dur)) / dur
			break
		else:
			break
	_fill_page(front, _page_parts(p, cur))
	_fill_page(back, _page_parts(p, cur + 1))
	back.visible = phase > 0.0
	# The page is torn off: it lifts toward the camera, rises and is gone before it can block the frame.
	var k := 1.0 - pow(1.0 - phase, 2.0)
	front.rotation.x = -deg_to_rad(75.0) * k
	front.position.y = float(front.get_meta("y0", front.position.y)) + 0.25 * k * float(_n.get("cal_h", 0.8))
	front.position.z = float(front.get_meta("z0", front.position.z)) + 0.1 * k
	front.visible = phase < 0.6


func _pose_phone(p: Dictionary, t: float, t0: float, s: float, body: Node3D) -> void:
	var r := _text_at(p, t, t0)
	var txt := String(r["text"])
	var cap := String(p.get("caption", ""))
	var scr := Color(String(p.get("screen", "#0d1420")))
	var ink := Color.WHITE
	for st in p.get("states", []):
		if t >= float(st[0]):
			var d: Dictionary = st[1]
			txt = String(d.get("text", txt))
			cap = String(d.get("caption", cap))
			scr = Color(String(d.get("screen", scr.to_html())))
			ink = Color(String(d.get("ink", "#ffffff")))
	if bool(r["landed"]) and p.has("count") and not p.has("states"):
		ink = Color(String(p.get("land_color", "#3dff8a")))
	var l: MeshInstance3D = _n["value"]
	_set_text(l, txt)
	_glow_color(l, ink, 1.4)
	var ctm := (_n["caption"] as MeshInstance3D).mesh as TextMesh
	if ctm.text != cap:
		ctm.text = cap
	var m: StandardMaterial3D = _n["screen_mat"]
	if m.albedo_color != scr:
		m.albedo_color = scr
		m.emission = scr
	for bz in p.get("buzz", []):
		var k := t - float(bz)
		if k >= 0.0 and k < BUZZ:
			var amp := (1.0 - k / BUZZ) * 0.006 * s
			body.position.x += sin(k * 140.0) * amp
			body.rotation.z += sin(k * 110.0 + 1.0) * amp * 3.0


func _chart_y(pts: Array, x: float) -> float:
	var n := pts.size()
	var f := clampf(x, 0.0, 1.0) * float(n - 1)
	var i := mini(int(f), n - 2)
	return lerpf(float(pts[i]), float(pts[i + 1]), f - float(i))


func _pose_chart(p: Dictionary, t: float) -> void:
	var pts: Array = p["points"]
	var col := Color(String(p.get("line_color", "#3dff8a")))
	var mix := 0.0
	var turn: Dictionary = p.get("turn", {})
	if not turn.is_empty():
		mix = Motion.in_out(clampf((t - float(turn["t"])) / float(turn.get("dur", 0.6)), 0.0, 1.0)) if t > float(turn["t"]) else 0.0
		col = col.lerp(Color(String(turn.get("color", "#ff3b30"))), mix)
	var drawn := 1.0
	if p.has("draw"):
		var d: Dictionary = p["draw"]
		drawn = clampf((t - float(d.get("from", 0.0))) / maxf(0.01, float(d["until"]) - float(d.get("from", 0.0))), 0.0, 1.0)
		drawn = 1.0 - pow(1.0 - drawn, 2.0)
	(_n["line_mat"] as StandardMaterial3D).albedo_color = col * 1.6
	var rect: Rect2 = _n["plot"]
	var z := float(_n["plot_z"])
	var segs: Array = _n["segs"]
	var to_pts: Array = turn.get("points", pts)
	var last := Vector3.ZERO
	var dir := Vector3.RIGHT
	for i in segs.size():
		var x0 := float(i) / segs.size()
		var x1 := float(i + 1) / segs.size()
		var mi: MeshInstance3D = segs[i]
		if x0 >= drawn:
			mi.visible = false
			continue
		x1 = minf(x1, drawn)
		var y0 := lerpf(_chart_y(pts, x0), _chart_y(to_pts, x0), mix)
		var y1 := lerpf(_chart_y(pts, x1), _chart_y(to_pts, x1), mix)
		var a := Vector3(rect.position.x + rect.size.x * x0, rect.position.y + rect.size.y * y0, z)
		var b := Vector3(rect.position.x + rect.size.x * x1, rect.position.y + rect.size.y * y1, z)
		mi.visible = true
		mi.position = (a + b) * 0.5
		mi.rotation = Vector3(0, 0, atan2(b.y - a.y, b.x - a.x))
		mi.scale = Vector3(a.distance_to(b) + 0.004, 1, 1)
		last = b
		dir = (b - a).normalized()
	var head: MeshInstance3D = _n["head"]
	head.visible = drawn > 0.02
	head.position = last
	head.rotation = Vector3(0, 0, atan2(dir.y, dir.x) - PI / 2)
