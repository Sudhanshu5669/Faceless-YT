## The thumbnail set piece: lights the hero in front of the raised S-400 and raises one hand in a wave.
## Built on top of the video's own Adampur (gags/adampur.gd). Not part of the video.
##
## params: hero (actor id), hero_at [x, y, z] (gag-local), cam and look [x, y, z] (the shot's camera), lens (mm),
## aspect (width / height), flag [u, v, depth, width] (u, v = screen fractions of the tricolour's centre)
extends RefCounted

const Kit = preload("res://scripts/world/gag_kit.gd")

const FLAG := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
void vertex() {
	VERTEX.z += sin(UV.x * 7.0 - 1.2) * 0.07 * UV.x;
	VERTEX.y -= UV.x * UV.x * 0.05;
}
void fragment() {
	vec3 c = texture(tex, UV).rgb * (0.84 + 0.16 * sin(UV.x * 7.0 + 0.4));
	ALBEDO = c * 0.55;
	EMISSION = c * 0.3;
	ROUGHNESS = 0.9;
}
"""

var _p := {}


func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## The gag-local point seen at screen fraction (u, v) at `depth` along the camera's axis.
func _screen(u: float, v: float, depth: float) -> Vector3:
	var eye := _v(_p["cam"])
	var fwd := (_v(_p["look"]) - eye).normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	var up := right.cross(fwd)
	var half: float = 18.0 / float(_p["lens"])
	return eye + fwd * depth + right * (u - 0.5) * 2.0 * half * float(_p["aspect"]) * depth + up * (0.5 - v) * 2.0 * half * depth


## The tricolour flying from its pole, placed by where it should sit in the picture.
func _flag(root: Node3D, a: Array) -> void:
	var at := _screen(a[0], a[1], a[2])
	var w: float = a[3]
	var mat := Kit.shader(FLAG)
	mat.set_shader_parameter("tex", Kit.texture("incoming/sindoor_shield/tex/flag_india.png"))
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, w / 1.5)
	pm.subdivide_width = 32
	pm.subdivide_depth = 12
	pm.orientation = PlaneMesh.FACE_Z
	var cloth := MeshInstance3D.new()
	cloth.mesh = pm
	cloth.material_override = mat
	cloth.position = at
	root.add_child(cloth)
	var pole := at + Vector3(-w / 2.0 - 0.02, 0, 0)
	Kit.rod(root, Vector3(pole.x, 0, pole.z), pole + Vector3(0, w / 3.0 + 0.04, 0), 0.025, Kit.mat("#e4e4de", 0.35, 0.6), 12)
	Kit.ball(root, 0.045, pole + Vector3(0, w / 3.0 + 0.07, 0), Kit.mat("#d9ae3a", 0.3, 0.9))


func build(g: Dictionary) -> Node3D:
	_p = g.get("params", {})
	var root := Node3D.new()
	root.name = String(g.get("id", "thumb"))
	# Light the subject: warm key from front left, hard warm rim from behind on both sides, a cool low fill.
	var h := _v(_p["hero_at"])
	Kit.spot(root, h + Vector3(-1.6, 2.4, 2.4), h + Vector3(0, 0.95, 0), "#fff0dc", 0.9, 8.0, 28.0, true, 0.3)
	Kit.spot(root, h + Vector3(1.6, 2.2, -1.5), h + Vector3(0, 1.05, 0), "#ffd08a", 7.0, 6.0, 34.0, false, 0.4)
	Kit.spot(root, h + Vector3(-1.8, 1.8, -1.3), h + Vector3(0, 1.0, 0), "#ffd08a", 4.0, 6.0, 32.0, false, 0.3)
	Kit.omni(root, h + Vector3(1.2, 0.7, 1.7), "#9ab4ff", 0.3, 4.0, false, 0.0)
	if _p.has("flag"):
		_flag(root, _p["flag"])
	return root


func pose(node: Node3D, g: Dictionary, _t: float, ctx: Dictionary) -> Dictionary:
	_p = g.get("params", {})
	# No dust motes in a still: at thumbnail size they read as specks of dirt.
	for m in node.get_tree().root.find_children("*", "MultiMeshInstance3D", true, false):
		m.visible = false
	var hero = ctx["actor"].call(String(_p.get("hero", ""))) if ctx.has("actor") else null
	if hero != null:
		# Clearer lenses: the video's pale glass hides the eyes at thumbnail size.
		for m: MeshInstance3D in hero.find_children("*", "MeshInstance3D", true, false):
			var lens := m.material_override as StandardMaterial3D
			if lens != null and lens.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
				lens.albedo_color = Color(0.5, 0.74, 1.0, 0.17)  # still reads as glass
				lens.metallic_specular = 0.15
	# The apron's light mast at x -10 would run through the flag.
	for m: MeshInstance3D in node.get_tree().root.find_children("*", "MeshInstance3D", true, false):
		var at := m.global_position
		if absf(at.x + 10.0) < 0.2 and absf(at.z + 24.0) < 0.2:
			m.visible = false
	return {}
