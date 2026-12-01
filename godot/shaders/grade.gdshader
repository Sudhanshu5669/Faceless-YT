// Full-screen finishing pass: vignette and film grain.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float vignette = 0.0;
uniform float grain = 0.0;
// Scene time (set by main.gd), not engine TIME: a shot looks the same whatever was rendered before it.
global uniform float scene_time;
// Iris transitions (main.gd sets them per frame): 0 = circle, 1 = binoculars; radius in screen
// heights, >= 2 = no mask.
global uniform float iris_shape;
global uniform float iris_radius;
// Dissolve / flash into a shot (main.gd, Episode.transition_at): the previous shot's last frame (mode 0) or white
// (mode 1) laid over the new shot with weight transition_mix; the held frame keeps pushing in (transition_zoom).
global uniform float transition_mix;
global uniform float transition_mode;
global uniform float transition_zoom;
global uniform sampler2D transition_tex : filter_linear;
// CCTV look for a shot with "hud": {"style": "cctv"} (main.gd): desaturated, green-tinted, scanlines, grain.
global uniform float cctv;
// Screen origin, polarity (zero when inactive), silhouette threshold.
global uniform vec4 impact_frame;

vec3 impact_ink(vec3 scene, vec2 uv, vec2 pixel) {
	float luminance = dot(scene, vec3(0.2126, 0.7152, 0.0722));
	float silhouette = smoothstep(impact_frame.w - 0.04, impact_frame.w + 0.04, luminance);
	vec2 p = (uv - impact_frame.xy) * vec2(pixel.y / pixel.x, 1.0);
	float radius = length(p);
	float angle = atan(p.y, p.x) / 6.2831853 + 0.5;
	float spoke = angle * 88.0;
	float variation = fract(sin(mod(floor(spoke), 88.0) * 17.91 + 3.7) * 43758.5453);
	float line_width = mix(0.025, 0.17, variation * variation) * smoothstep(0.07, 0.4, radius);
	float line_distance = abs(fract(spoke) - 0.5);
	float edge = clamp(pixel.y * 15.0 / max(radius, 0.07), 0.004, 0.08);
	float ray = (1.0 - smoothstep(line_width, line_width + edge, line_distance))
		* smoothstep(0.08 + variation * 0.31, 0.16 + variation * 0.31, radius);
	float ink = max(silhouette, ray * (1.0 - 0.75 * silhouette));
	if (impact_frame.z < 0.0) {
		ink = 1.0 - ink;
	}
	return mix(vec3(0.018, 0.023, 0.037), vec3(1.0, 0.975, 0.905), ink);
}

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	vec2 q = SCREEN_UV - 0.5;
	c *= 1.0 - vignette * smoothstep(0.2, 0.85, length(q * vec2(1.2, 1.0)));
	float n = fract(sin(dot(SCREEN_UV * (1.0 + fract(scene_time * 7.0)), vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	c += n * grain * 0.12;
	if (cctv > 0.5) {
		float l = dot(c, vec3(0.299, 0.587, 0.114));
		c = mix(c, vec3(l) * vec3(0.92, 1.04, 0.95), 0.75);
		c *= 0.9 + 0.1 * sin(SCREEN_UV.y / SCREEN_PIXEL_SIZE.y * 1.6);
		c += n * 0.09;
		c *= 1.0 - 0.35 * smoothstep(0.35, 0.8, length(q * vec2(1.2, 1.0)));
	}
	if (iris_radius < 2.0) {
		vec2 px = q * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);  // aspect-correct, height = 1
		float d;
		if (iris_shape > 0.5) {
			// Two overlapping lenses side by side, a dark rim, spreading apart as they open.
			float sep = iris_radius * 0.62;
			d = min(length(px - vec2(-sep, 0.0)), length(px - vec2(sep, 0.0))) - iris_radius * 0.72;
		} else {
			d = length(px) - iris_radius;
		}
		c *= 1.0 - smoothstep(-0.012, 0.004, d);
		c *= 1.0 - 0.45 * smoothstep(-0.08, 0.0, d);  // soft inner rim, like looking through glass
	}
	if (transition_mix > 0.0) {
		vec3 o = vec3(1.0);
		if (transition_mode < 0.5) {
			o = texture(transition_tex, (SCREEN_UV - 0.5) / transition_zoom + 0.5).rgb;
		}
		c = mix(c, o, clamp(transition_mix, 0.0, 1.0));
	}
	if (impact_frame.z != 0.0) {
		c = impact_ink(c, SCREEN_UV, SCREEN_PIXEL_SIZE);
	}
	COLOR = vec4(c, 1.0);
}
