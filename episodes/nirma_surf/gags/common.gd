## Shared pieces for the nirma_surf gags: the two detergent packets, a dust-mote field, glass and brass materials.
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")


static func brass() -> StandardMaterial3D:
	return Kit.mat("#c9a23a", 0.26, 1.0)


static func glass() -> StandardMaterial3D:
	return Kit.mat(Color(0.82, 0.95, 1.0, 0.22), 0.08, 0.0, 0.9)


static func logo_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = Kit.texture("library/logos/nirma_surf/nirma.svg")
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


## A 1 kg powder pouch standing, its printed face toward +z (size ~0.19 x 0.27 x 0.05).
## kind: "nirma" (yellow, the Nirma wordmark) or "surf" (blue, period lettering "Surf" under Hindustan Lever).
static func packet(kind: String) -> Node3D:
	var n := Node3D.new()
	var yellow := kind == "nirma"
	var body_color := "#f2c30f" if yellow else ("#f4f6f4" if kind == "wheel" else "#1b4ea6")
	Kit.slab(n, Vector3(0.19, 0.27, 0.05), 0.014, Vector3.ZERO, Kit.mat(body_color, 0.55))
	Kit.slab(n, Vector3(0.20, 0.018, 0.058), 0.007, Vector3(0, 0.1405, 0), Kit.mat(body_color, 0.6))
	Kit.slab(n, Vector3(0.20, 0.018, 0.058), 0.007, Vector3(0, -0.1405, 0), Kit.mat(body_color, 0.6))
	if yellow:
		Kit.slab(n, Vector3(0.17, 0.085, 0.004), 0.008, Vector3(0, 0.03, 0.0255), Kit.mat("#c8201e", 0.5))
		var logo := Kit.quad(n, Vector2(0.15, 0.068), Vector3(0, 0.03, 0.0285), logo_material())
		logo.name = "logo"
		Kit.text(n, "WASHING POWDER", 0.018, "#2a2a2a", Vector3(0, -0.04, 0.0265))
		Kit.slab(n, Vector3(0.17, 0.05, 0.004), 0.006, Vector3(0, -0.095, 0.0255), Kit.mat("#ffffff", 0.6))
		Kit.text(n, "1 KG", 0.026, "#c8201e", Vector3(0, -0.095, 0.0285))
	elif kind == "wheel":
		Kit.slab(n, Vector3(0.17, 0.07, 0.004), 0.008, Vector3(0, 0.09, 0.0255), Kit.mat("#1f7a3a", 0.5))
		Kit.cyl(n, 0.055, 0.055, 0.006, Vector3(0, -0.01, 0.027), Kit.mat("#f2a21a", 0.5), 28, Vector3(PI * 0.5, 0, 0))
		Kit.cyl(n, 0.032, 0.032, 0.008, Vector3(0, -0.01, 0.0295), Kit.mat("#f4f6f4", 0.5), 24, Vector3(PI * 0.5, 0, 0))
		Kit.text(n, "Wheel", 0.06, "#ffffff", Vector3(0, 0.09, 0.0285))
		Kit.text(n, "HINDUSTAN LEVER", 0.014, "#1f7a3a", Vector3(0, -0.085, 0.0285))
		Kit.text(n, "1 KG", 0.026, "#1f7a3a", Vector3(0, -0.115, 0.0285))
	else:
		Kit.slab(n, Vector3(0.17, 0.11, 0.004), 0.01, Vector3(0, 0.04, 0.0255), Kit.mat("#f2f6ff", 0.5))
		Kit.text(n, "Surf", 0.085, "#d11f2e", Vector3(0, 0.045, 0.0285))
		Kit.slab(n, Vector3(0.17, 0.035, 0.004), 0.006, Vector3(0, -0.06, 0.0255), Kit.mat("#d11f2e", 0.5))
		Kit.text(n, "HINDUSTAN LEVER", 0.014, "#ffffff", Vector3(0, -0.06, 0.0285))
		Kit.text(n, "1 KG", 0.026, "#ffffff", Vector3(0, -0.105, 0.0285))
	return n


## A field of drifting billboard motes. Returns [MultiMesh, seeds]; call drift() every frame.
static func motes(root: Node3D, n: int, lo: Vector3, hi: Vector3, size: float, tint: Color, strength: float, name: String) -> Array:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := Kit.shader("""
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
uniform vec3 tint = vec3(1.0, 0.92, 0.75);
uniform float strength = 0.4;
void fragment() {
	float a = smoothstep(0.5, 0.0, length(UV - 0.5));
	ALBEDO = tint * a * strength;
}
""")
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("strength", strength)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = n
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	var r := Kit.rng(name)
	var seeds := []
	for i in n:
		seeds.append([Vector3(r.randf_range(lo.x, hi.x), r.randf_range(lo.y, hi.y), r.randf_range(lo.z, hi.z)),
			r.randf_range(0, TAU), r.randf_range(0.2, 0.5)])
	return [mm, seeds]


static func drift(field: Array, node: Node3D, t: float, rise := 0.0) -> void:
	var mm: MultiMesh = field[0]
	var seeds: Array = field[1]
	var cam: Camera3D = node.get_viewport().get_camera_3d() if node.is_inside_tree() else null
	var basis := cam.global_transform.basis if cam != null else Basis()
	for i in seeds.size():
		var s: Array = seeds[i]
		var ph: float = s[1] + t * s[2]
		var pos: Vector3 = s[0] + Vector3(sin(ph) * 0.25, sin(ph * 0.7) * 0.15 + t * rise, cos(ph * 0.8) * 0.25)
		mm.set_instance_transform(i, Transform3D(basis, pos))
