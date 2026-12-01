## A macro insert. Moving corneal glints carry the incoming lights across the iris.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")
const Motion = preload("res://scripts/timeline/motion.gd")
const EYE := """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float t;
uniform float streak_time;
//NOISE
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.75, -3.10);
	p.x += 0.12;
	float grain = n3(vec3(p * 76.0, 6.2));
	float fine = n3(vec3(p * vec2(340.0, 170.0), 3.7));
	float light = exp(-length((p - vec2(-0.32, 0.32)) * vec2(0.9, 0.62)) * 1.32);
	vec3 skin = mix(vec3(0.12, 0.054, 0.045), vec3(0.57, 0.34, 0.23), light);
	skin *= 0.89 + grain * 0.16 + fine * 0.13;
	skin += vec3(0.025, 0.038, 0.078) * smoothstep(-0.42, 0.79, p.x);
	float cheek = exp(-pow((p.y + 0.66 + p.x * 0.18) * 1.73, 2.0));
	float socket = exp(-length((p + vec2(0.12, 0.015)) * vec2(0.84, 2.24)) * 1.93);
	float bridge = exp(-pow((p.x - 0.79 + p.y * 0.16) * 6.9, 2.0)) * (1.0 - smoothstep(0.2, 0.93, p.y));
	skin += vec3(0.19, 0.081, 0.042) * cheek * smoothstep(0.06, 0.62, light);
	skin *= 1.0 - socket * 0.38;
	skin += vec3(0.09, 0.075, 0.052) * bridge;
	float opening = 0.86 + smoothstep(0.08, 0.42, t) * 0.20;
	float width = 0.73;
	float curve = pow(max(0.0, 1.0 - pow(p.x / width, 2.0)), 1.16);
	float mid = 0.09 * p.x;
	float upper = mid + curve * 0.27 * opening;
	float lower = mid - curve * 0.18;
	float mask = smoothstep(0.0, 0.012, min(upper - p.y, p.y - lower)) * (1.0 - smoothstep(0.71, width, abs(p.x)));
	float top_lid = exp(-abs(p.y - upper) * 97.0) * smoothstep(0.03, 0.17, curve);
	float lower_lid = exp(-abs(p.y - lower) * 83.0) * smoothstep(0.03, 0.15, curve);
	float fold = exp(-abs(p.y - upper - 0.053 - p.x * 0.019) * 48.0) * smoothstep(0.11, 0.65, curve);
	vec3 skin_lit = skin * (1.0 - top_lid * 0.79 - fold * 0.23) + lower_lid * vec3(0.105, 0.04, 0.026);
	skin_lit += exp(-pow((p.y - upper - 0.025) * 24.0, 2.0)) * curve * vec3(0.037, 0.022, 0.024);
	float lash_index = (p.x + 0.71) * 44.0;
	float lash_seed = n3(vec3(floor(lash_index), 2, 2));
	float lash_height = 0.025 + 0.051 * abs(p.x) + 0.062 * lash_seed;
	float above = p.y - upper;
	float lash_width = mix(0.16, 0.035, clamp(above / max(0.02, lash_height), 0.0, 1.0));
	float lash = 1.0 - smoothstep(lash_width * 0.35, lash_width, abs(fract(lash_index - above * (14.0 + 22.0 * p.x) + 0.4 * lash_seed) - 0.5));
	lash *= smoothstep(0.0, 0.012, above) * (1.0 - smoothstep(lash_height * 0.42, lash_height, above)) * smoothstep(0.02, 0.20, curve);
	skin_lit *= 1.0 - lash * 0.8;
	float brow_y = 0.48 + 0.09 * cos(p.x * 3.0) + 0.08 * p.x;
	float eyebrow = exp(-pow(abs((p.y - brow_y) * 20.0), 2.0)) * (1.0 - smoothstep(0.46, 0.74, abs(p.x + 0.02)));
	float hairs = (p.x + 0.76) * 97.0 - (p.y - brow_y) * mix(27.0, 96.0, smoothstep(-0.64, 0.31, p.x));
	float strand = 1.0 - smoothstep(0.035, 0.29, abs(fract(hairs + grain * 0.48) - 0.5));
	skin_lit = mix(skin_lit, vec3(0.036, 0.021, 0.024) * (0.56 + fine * 0.8), eyebrow * (0.46 + 0.48 * strand));
	vec2 iris = p - vec2(-0.02 + 0.052 * smoothstep(0.15, 1.1, streak_time), 0.06 + 0.034 * smoothstep(0.01, 0.52, t));
	float r = length(iris);
	float angle = atan(iris.y, iris.x);
	float fibers = 0.5 + 0.25 * sin(angle * 63.0 + r * 74.0) + 0.25 * sin(angle * 123.0 - r * 19.0);
	float iris_ring = n3(vec3(cos(angle) * 19.0, sin(angle) * 19.0, r * 27.0));
	vec3 dark = vec3(0.13, 0.071, 0.035);
	vec3 amber = vec3(0.48, 0.26, 0.092);
	vec3 iris_c = mix(dark, amber, fibers * 0.62 + iris_ring * 0.38);
	iris_c *= (1.0 - smoothstep(0.153, 0.189, r) * 0.87) * (0.82 + 0.18 * sin(angle + 1.8));
	iris_c = mix(vec3(0.008, 0.007, 0.01), iris_c, smoothstep(0.072, 0.087, r));
	vec3 white = mix(vec3(0.25, 0.235, 0.29), vec3(0.73, 0.72, 0.69), clamp(curve, 0.0, 1.0));
	float corner = smoothstep(0.5, 0.74, abs(p.x));
	white = mix(white, vec3(0.47, 0.20, 0.18), corner * 0.68);
	float duct = exp(-pow(length((p - vec2(0.66, 0.059)) * vec2(18.0, 37.0)), 2.0));
	white = mix(white, vec3(0.46, 0.19, 0.156), duct * 0.89);
	float veins = smoothstep(0.82, 0.98, n3(vec3(p * vec2(26, 79.0), 1.0)));
	white = mix(white, vec3(0.57, 0.24, 0.24), veins * corner * 0.26);
	vec3 cornea = mix(iris_c, white, smoothstep(0.18, 0.196, r));
	cornea *= clamp((upper - p.y) * 12.0 + 0.44, 0.44, 1.0);
	float key = exp(-pow(length((iris - vec2(-0.066, 0.091)) * vec2(1.0, 1.5)) * 39.0, 2.0));
	vec3 glint = vec3(1.15, 1.26, 1.38) * key;
	for (int i = 0; i < 3; i++) {
		float phase = clamp((streak_time + 0.47 - float(i) * 0.19) / 1.55, 0.0, 1.0);
		float k = phase * phase;
		vec2 q = p - vec2(-0.24 + k * 0.58, 0.18 - k * 0.20 + float(i) * 0.03);
		float d = length(vec2(q.x * 0.47, q.y + q.x * 0.37));
		float halo = exp(-d * d * 1390.0);
		float core = exp(-d * d * 10100.0);
		glint += mix(vec3(1.79, 0.80, 0.38), vec3(1.48, 1.57, 1.80), float(i) * 0.5)
			* (halo * 0.44 + core * (0.87 + k)) * smoothstep(0.0, 0.09, phase) * (1.0 - smoothstep(0.81, 1.0, phase));
	}
	vec3 col = mix(skin_lit, cornea + glint, mask);
	float tear = exp(-pow((p.y - lower - 0.009) * 190.0, 2.0)) * (1.0 - smoothstep(0.45, 0.73, abs(p.x + 0.15)));
	col += tear * vec3(0.20, 0.15, 0.14) * (0.37 + 0.63 * grain);
	col *= 1.0 - 0.37 * smoothstep(0.23, 1.48, length(p));
	ALBEDO = col;
}
"""

var _mat: ShaderMaterial


func build(_g: Dictionary) -> Node3D:
	var root := Node3D.new()
	_mat = Kit.shader(EYE)
	Kit.quad(root, Vector2(2.57, 4.58), Vector3.ZERO, _mat)
	return root


func pose(root: Node3D, g: Dictionary, t: float, _ctx: Dictionary) -> Dictionary:
	var p: Dictionary = g["params"]
	var age := t - float(p["cut"])
	_mat.set_shader_parameter("t", age)
	_mat.set_shader_parameter("streak_time", t - float(p["race"]))
	return {"camera": root.to_global(Vector3(0, 0.02, 3.41 - Motion.out_cubic(Motion.seg(age, 0.0, 2.7)) * 0.35)),
		"focus": root.to_global(Vector3(-0.12, 0.06, 0))}
