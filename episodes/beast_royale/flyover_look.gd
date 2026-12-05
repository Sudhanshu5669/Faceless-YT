extends SceneTree
## A standalone six-second art-direction test for Beast Royale.

const Kit = preload("res://scripts/world/kit_db.gd")
const DECK := 27.0
const DURATION := 6.0
const FPS := 30

var world: Node3D
var camera: Camera3D
var rng := RandomNumberGenerator.new()
var materials := {}
var mesh_cache := {}
var heroes: Array[Node3D] = []
var heads: Array[Node3D] = []
var cloaks: Array[Node3D] = []
var birds: Array[Node3D] = []
var plants: Array[Node3D] = []
var paint: Shader

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := ProjectSettings.globalize_path("res://../episodes/beast_royale/preview/frames")
	var directory_error := DirAccess.make_dir_recursive_absolute(out)
	if directory_error != OK:
		push_error("Could not create render directory: %s" % out)
		quit(1)
		return
	var samples := "--samples" in args
	root.size = Vector2i(1280, 720)
	root.content_scale_size = root.size
	root.msaa_3d = Viewport.MSAA_2X
	rng.seed = 83600
	world = Node3D.new()
	root.add_child(world)
	make_light()
	make_city()
	make_road()
	dress_overgrowth()
	if "--cast-stills" not in args:
		make_cast()
	make_birds()
	camera = Camera3D.new()
	world.add_child(camera)
	camera.current = true
	camera.far = 1100.0
	if "--cast-stills" in args:
		await render_cast_stills(out)
		return
	var frames := range(0, int(DURATION * FPS))
	if samples:
		frames = [0, 48, 95, 138, 179]
	for frame: int in frames:
		pose(float(frame) / FPS)
		await RenderingServer.frame_post_draw
		var result := root.get_texture().get_image().save_png(out.path_join("flyover_%04d.png" % frame))
		if result != OK:
			push_error("Could not save frame %d (%d)" % [frame, result])
			quit(1)
			return
		if frame % FPS == 0 or samples:
			print("Flyover frame ", frame)
	quit()

func make_light() -> void:
	paint = Shader.new()
	paint.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 pigment : source_color;
uniform float sheen = 0.2;
varying vec3 p;
float hash(vec3 i) { return fract(sin(dot(i, vec3(12.13, 73.49, 43.91))) * 43758.5453); }
float grain(vec3 v) {
	vec3 i = floor(v);
	vec3 f = fract(v);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex(){ p = VERTEX; }
void fragment(){
	vec3 brush = vec3(p.x + 0.36*p.y, p.y, p.z - 0.25*p.y);
	float strokes = grain(brush * vec3(17.0, 5.0, 19.0));
	float washes = grain(p * 1.8 + 6.0);
	ALBEDO = pigment.rgb * (0.71 + 0.34*washes + 0.22*strokes);
	ROUGHNESS = 0.89 - 0.30*sheen;
	METALLIC = sheen * 0.36;
	SPECULAR = 0.25 + sheen*0.12;
}
"""
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("#4a8fad")
	sky.sky_horizon_color = Color("#ffd9a7")
	sky.ground_horizon_color = Color("#ccd2a8")
	sky.ground_bottom_color = Color("#6a9892")
	sky.sun_angle_max = 22.0
	var sky_resource := Sky.new()
	sky_resource.sky_material = sky
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky_resource
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b3d9df")
	env.ambient_light_energy = 0.49
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.0028
	env.fog_light_color = Color("#9cbdb7")
	env.fog_sun_scatter = 0.44
	env.ssao_enabled = true
	env.ssao_radius = 1.5
	env.ssao_intensity = 1.7
	var environment := WorldEnvironment.new()
	environment.environment = env
	world.add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-25, -56, 0)
	sun.light_color = Color("#ffdb9f")
	sun.light_energy = 1.48
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 190
	world.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 157, 0)
	fill.light_color = Color("#a8d3e8")
	fill.light_energy = 0.30
	world.add_child(fill)

func mat(hex: String, sheen := 0.0) -> ShaderMaterial:
	var id := "%s_%s" % [hex, sheen]
	if not materials.has(id):
		var material := ShaderMaterial.new()
		material.shader = paint
		material.set_shader_parameter("pigment", Color(hex))
		material.set_shader_parameter("sheen", sheen)
		materials[id] = material
	return materials[id]

func instance(parent: Node3D, geometry: Mesh, at: Vector3, pigment: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = geometry
	item.material_override = pigment
	parent.add_child(item)
	item.position = at
	return item

func pivot(parent: Node3D, at: Vector3) -> Node3D:
	var item := Node3D.new()
	parent.add_child(item)
	item.position = at
	return item

func box(parent: Node3D, at: Vector3, size: Vector3, hex: String) -> MeshInstance3D:
	if not mesh_cache.has("box"):
		mesh_cache["box"] = BoxMesh.new()
	var item := instance(parent, mesh_cache["box"], at, mat(hex))
	item.scale = size
	return item

func oval(parent: Node3D, at: Vector3, size: Vector3, hex: String, sheen := 0.0) -> MeshInstance3D:
	if not mesh_cache.has("sphere"):
		var shape := SphereMesh.new()
		shape.radius = 0.5
		shape.height = 1.0
		shape.radial_segments = 14
		shape.rings = 8
		mesh_cache["sphere"] = shape
	var item := instance(parent, mesh_cache["sphere"], at, mat(hex, sheen))
	item.scale = size
	return item

func tube(parent: Node3D, from: Vector3, to: Vector3, radius: float, hex: String, taper := 1.0) -> MeshInstance3D:
	var key := "tube_%s" % taper
	if not mesh_cache.has(key):
		var shape := CylinderMesh.new()
		shape.top_radius = taper
		shape.bottom_radius = 1.0
		shape.height = 1.0
		shape.radial_segments = 10
		mesh_cache[key] = shape
	var item := instance(parent, mesh_cache[key], (from + to) * 0.5, mat(hex))
	var direction := to - from
	item.quaternion = Quaternion(Vector3.UP, direction.normalized())
	item.scale = Vector3(radius, direction.length(), radius)
	return item

func asset(id: String, parent: Node3D, at: Vector3, size: float, yaw := 0.0) -> Node3D:
	var item := pivot(parent, at)
	item.scale = Vector3.ONE * size
	item.rotation.y = yaw
	for part in Kit.parts(id):
		var mesh := instance(item, part["mesh"], Vector3.ZERO, null)
		mesh.transform = part["xf"]
	return item

func tree(at: Vector3, size: float) -> void:
	asset("quaternius_nature_mega/CommonTree_%d" % rng.randi_range(1, 5), world, at, size, rng.randf() * TAU)

func make_city() -> void:
	box(world, Vector3(0,-3,-165), Vector3(900,3,870), "#445d4c")
	box(world, Vector3(132,-1.2,-185), Vector3(120,1,650), "#5f9188")
	var concrete := ["#aaa88f", "#9ba696", "#828f89", "#c0b297", "#86998e"]
	for row in range(8):
		for col in range(12):
			var x := (col - 6) * 40.0 + rng.randf_range(-8, 8)
			var z := -36.0 - row * 43.0 + rng.randf_range(-8, 8)
			if absf(x) < 17.0 or (x > 82 and x < 191):
				continue
			var height := rng.randf_range(19, 86) * (1.0 if row < 5 else 1.2)
			if absf(x) < 48 and row == 0:
				height *= 0.72
			var width := rng.randf_range(12, 25)
			var depth := rng.randf_range(12, 26)
			if row > 2 or absf(x) > 95:
				asset("kenney_commercial/building-skyscraper-%s" % "abcde"[rng.randi_range(0, 4)], world,
					Vector3(x,0,z), height / 4.0, float(rng.randi_range(0, 3)) * PI * 0.5)
				tree(Vector3(x + 14,0,z + 10), rng.randf_range(2.0, 3.2))
			else:
				make_ruin(Vector3(x,0,z), Vector3(width,height,depth), concrete[rng.randi_range(0,4)])
	for i in range(45):
		tree(Vector3(rng.randf_range(-116,83),0,rng.randf_range(-205,28)), rng.randf_range(1.0,2.7))
	make_bridge()

func make_ruin(at: Vector3, size: Vector3, hex: String) -> void:
	var building := pivot(world, at)
	var floors := int(size.y / 4.0)
	var top := 4.0 * floors
	box(building, Vector3(0,top/2,0), Vector3(size.x*0.78, top, size.z*0.75), "#4b625c")
	for level in range(floors + 1):
		var y := level * 4.0
		var broken := level >= floors - 1
		var width := size.x * (rng.randf_range(0.52,0.91) if broken else 1.0)
		box(building, Vector3((width-size.x)*0.23,y,0), Vector3(width,0.53,size.z), hex)
	for col in range(7):
		var x := -size.x/2 + col*size.x/6
		var h := top - (rng.randf_range(1,8) if col >= 4 else 0.0)
		box(building, Vector3(x,h/2,size.z*0.48), Vector3(0.56,h,0.56), hex)
	for col in range(1,6):
		var z := -size.z/2 + col*size.z/6
		var h := top - rng.randf_range(0,4)
		for side in [-1,1]:
			box(building, Vector3(side*size.x*0.48,h/2,z), Vector3(0.54,h,0.54), hex)
	for i in range(8):
		var x := rng.randf_range(-size.x*0.43,size.x*0.43)
		var y := rng.randi_range(maxi(1,floors/3),floors)*4.0
		hanging(building, Vector3(x,y,size.z*0.52), rng.randf_range(2.8,12.0), 0.9)
	tree(at + Vector3(-size.x*0.20, top + 0.25, -size.z*0.09), rng.randf_range(0.65,1.4))

func make_bridge() -> void:
	var z := -187.0
	box(world, Vector3(105,31,z), Vector3(297,2.5,9), "#9a9d88")
	for x in [43.0,170.0]:
		for side in [-1,1]:
			box(world, Vector3(x,35,z+side*4.4), Vector3(3.4,72,3.4), "#a7ac95")
		for y in [42,59,71]:
			box(world, Vector3(x,y,z), Vector3(3.2,2.0,11), "#a7ac95")
	for side in [-1,1]:
		var last := Vector3(-40,36,z+side*4)
		for i in range(1,38):
			var x := -40.0+i*8.0
			var span := clampf(1.0-minf(absf(x-43), absf(x-170))/64.0,0,1)
			var point := Vector3(x,35+37*pow(span,2.0),z+side*4)
			tube(world,last,point,0.33,"#6a786b")
			tube(world,Vector3(x,32,z+side*4),point,0.095,"#859481")
			last = point

func hanging(parent: Node3D, at: Vector3, length: float, spread: float) -> void:
	var trail := pivot(parent, at)
	var previous := Vector3.ZERO
	for step in range(1,7):
		var u := step / 6.0
		var next := Vector3(sin(step*0.82)*spread*u, -length*u, sin(step*0.93)*spread*0.18)
		tube(trail,previous,next,0.022 + spread*0.03,"#535936")
		for side in [-1,1]:
			var leaf := oval(trail,next+Vector3(side*spread*0.28,0,0.08),
				Vector3.ONE*spread*lerpf(0.86,0.24,u)*Vector3(1.5,0.66,0.24), ["#84934d","#5a773e","#a3a759"][step%3])
			leaf.rotation.z = side*0.57
		previous = next

func make_road() -> void:
	for segment in range(13):
		var z := 8.0 - segment*9.0
		var shift := -0.010 * pow(maxf(0,-z),1.37)
		box(world,Vector3(shift,DECK-0.72,z),Vector3(11.5,1.44,8.94),"#a6a18c")
		box(world,Vector3(shift,DECK-0.05,z),Vector3(9.6,0.12,8.92),"#767f70")
		box(world,Vector3(shift,13,z),Vector3(3.3,26.5,2.6),"#888e79")
		box(world,Vector3(shift,24.1,z),Vector3(9.3,1.2,2.0),"#9a9f8b")
		for side in [-1,1]:
			var edge: float = shift + side*5.47
			box(world,Vector3(edge,DECK+0.29,z),Vector3(0.62,0.56,8.85),"#b4ad93")
			for offset in [-2.8,0.0,2.8]:
				box(world,Vector3(edge,DECK+0.66,z+offset),Vector3(0.16,0.80,0.16),"#706953")
			if segment != 2 or side == -1:
				box(world,Vector3(edge,DECK+1.06,z),Vector3(0.13,0.12,8.7),"#746754")
			for i in range(3):
				var zz := z+rng.randf_range(-4.0,4.0)
				var green := asset("quaternius_nature_mega/Fern_1",world,Vector3(edge-side*rng.randf_range(0.45,1.65),DECK,zz),rng.randf_range(0.32,0.93),rng.randf()*TAU)
				if segment < 3:
					plants.append(green)
				hanging(world,Vector3(edge+0.35*side,DECK+0.25,zz),rng.randf_range(1.0,5.2),rng.randf_range(0.25,0.7))
		if segment % 2 == 0:
			tree(Vector3(shift-3.6,DECK,z-3.1),rng.randf_range(0.65,1.2))
		if segment > 1 and segment % 2 == 0:
			tree(Vector3(shift+3.8,DECK,z+1),rng.randf_range(0.72,1.63))
		for i in range(6):
			var rock := box(world,Vector3(shift+rng.randf_range(-4.8,4.8),DECK+0.04,z+rng.randf_range(-4.3,4.3)),Vector3(rng.randf_range(0.1,0.45),0.09,rng.randf_range(0.17,0.59)),"#949880")
			rock.rotation.y = rng.randf()*TAU
		box(world,Vector3(shift-0.65,DECK+0.02,z+2),Vector3(0.10,0.02,1.5),"#b9ad78")

func dress_overgrowth() -> void:
	var dressing := RandomNumberGenerator.new()
	dressing.seed = 73600
	for segment in range(12):
		var z := 8.0 - segment*9.0
		var shift := -0.010 * pow(maxf(0,-z),1.37)
		for side in [-1.0,1.0]:
			for i in range(6):
				var x: float = shift + side*dressing.randf_range(3.05,5.17)
				var at := Vector3(x,DECK+0.018,z+dressing.randf_range(-4.25,4.25))
				var patch := oval(world,at,Vector3(dressing.randf_range(0.8,2.8),0.065,dressing.randf_range(0.5,1.7)),
					["#626d37","#737d42","#576944"][i%3])
				patch.rotation.y = dressing.randf()*TAU
				for blade in range(7):
					var base := at+Vector3(dressing.randf_range(-0.5,0.5),0.02,dressing.randf_range(-0.36,0.36))
					var top := base+Vector3(dressing.randf_range(-0.14,0.14),dressing.randf_range(0.12,0.33),dressing.randf_range(-0.12,0.12))
					tube(world,base,top,0.022,["#979349","#737f38","#818448"][blade%3],0.0)
			var split := Vector3(shift + side*4.69,DECK+0.020,z+dressing.randf_range(-1,1))
			for i in range(6):
				var next := split+Vector3(-side*dressing.randf_range(0.25,0.66),0,dressing.randf_range(-0.45,0.45))
				tube(world,split,next,0.019,"#4a5149")
				split = next
		if segment in [2,4,7]:
			var wreck := asset("kenney_cars/sedan",world,Vector3(shift+3.12,DECK-0.18,z-2),1.48,0.37+segment*0.32)
			wreck.rotation.z = 0.13
			for item in wreck.get_children():
				(item as MeshInstance3D).material_override = mat("#6d6652")
			asset("quaternius_nature_mega/Fern_1",world,wreck.position+Vector3(0.38,0.02,0.96),0.93,1.3)
	for i in range(37):
		var z := dressing.randf_range(-155,4)
		var x := dressing.randf_range(8.5,81)
		tree(Vector3(x,0,z),dressing.randf_range(1.0,2.22))
		var slab := box(world,Vector3(x+1.7,-1.29,z+1.4),Vector3(12,0.47,19),"#657466")
		slab.rotation.y = dressing.randf_range(-0.30,0.30)
	for i in range(19):
		var z := -35.0-i*5
		var x := 16.0 + 1.9*sin(i*1.1)
		box(world,Vector3(x,-1.15,z),Vector3(0.18,0.035,2.2),"#aaa58a")

func render_cast_stills(out: String) -> void:
	var names := ["spartan", "viking", "samurai"]
	var positions := [Vector3(-1.55, DECK, -0.40), Vector3(0, DECK, 0.22), Vector3(1.48, DECK, -0.05)]
	var cast: Array[Node3D] = []
	for i in range(names.size()):
		var id := "sketchfab_%s/scene" % names[i]
		var scene := Kit.scene(id)
		if scene == null:
			push_error("Missing cast asset %s" % id)
			quit(1)
			return
		var actor := pivot(world, positions[i])
		actor.rotation.y = [-0.05, 0.06, 0.20][i]
		var model := scene.instantiate() as Node3D
		actor.add_child(model)
		soften_cast_materials(model)
		if i < 2:
			model.position.y = -0.016
			var skeleton := model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
			rest_arms(skeleton)
		else:
			# The unrigged Samurai is authored in a larger, vertically offset scene.
			var model_scale := 1.78 / Kit.size(id).y
			model.scale = Vector3.ONE * model_scale
			model.position.y = -Kit.ground_offset(id).y * model_scale
		cast.append(actor)
	pose(5.8)
	camera.position = Vector3(2.44, 28.55, 6.0)
	camera.fov = 32.0
	camera.look_at(Vector3(0, 27.97, -0.30))
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(out.path_join("../cast_lineup.png")) != OK:
		quit(1)
		return
	for i in range(cast.size()):
		var actor := cast[i]
		for other in cast:
			other.visible = other == actor
		var at := actor.position
		camera.position = at + Vector3(0.76, 1.67, 2.68)
		camera.fov = 34.0
		camera.look_at(at + Vector3(0, 1.48 if i < 2 else 1.33, 0.0))
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(out.path_join("../cast_%s.png" % names[i])) != OK:
			quit(1)
			return
	quit()

func soften_cast_materials(model: Node3D) -> void:
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		for surface in mesh.mesh.get_surface_count():
			var original := mesh.get_active_material(surface) as BaseMaterial3D
			if original == null:
				continue
			var material := original.duplicate() as BaseMaterial3D
			material.metallic *= 0.72
			material.metallic_specular *= 0.72
			material.normal_scale *= 0.77
			mesh.set_surface_override_material(surface, material)

func rest_arms(skeleton: Skeleton3D) -> void:
	for side in ["l", "r"]:
		var upper := -1
		var lower := -1
		for bone in skeleton.get_bone_count():
			var bone_name := skeleton.get_bone_name(bone)
			if bone_name.begins_with("upperarm_%s_" % side):
				upper = bone
			if bone_name.begins_with("lowerarm_%s_" % side):
				lower = bone
		if upper < 0 or lower < 0:
			continue
		var shoulder := skeleton.to_global(skeleton.get_bone_global_pose(upper).origin)
		var elbow := skeleton.to_global(skeleton.get_bone_global_pose(lower).origin)
		var direction := (elbow - shoulder).normalized()
		var relaxed := Vector3(signf(direction.x) * 0.29, -0.94, 0.15).normalized()
		var adjustment := Basis(Quaternion(direction, relaxed))
		var upper_pose := skeleton.get_bone_global_pose(upper)
		var frame := skeleton.global_basis.orthonormalized()
		upper_pose.basis = frame.inverse() * adjustment * frame * upper_pose.basis
		skeleton.set_bone_global_pose(upper, upper_pose)

func make_cast() -> void:
	make_warrior(Vector3(-1.65,DECK,-0.40), 0, 1.05)
	make_warrior(Vector3(0,DECK,0.30), 1, 0.99)
	make_warrior(Vector3(1.53,DECK,-0.06), 2, 0.94)

func make_warrior(at: Vector3, kind: int, height: float) -> void:
	var actor := pivot(world,at)
	actor.scale = Vector3.ONE*height
	heroes.append(actor)
	var tunic: String = ["#803f35","#976938","#283b57"][kind]
	var skin: String = ["#b1815b","#c2936a","#a97959"][kind]
	var belt := "#433932"
	var dark := "#34383b"
	var gold := "#b8884c"
	for side in [-1,1]:
		var x: float = side*0.126
		var foot := Vector3(x+side*0.035,0.08,side*0.09)
		var knee := Vector3(x+side*0.023,0.46,side*0.045+0.046)
		var thigh := Vector3(x,0.91,0)
		tube(actor,foot,knee,0.082,belt if kind!=0 else gold,1.08)
		tube(actor,knee,thigh,0.11,tunic,1.16)
		oval(actor,foot+Vector3(0,0,0.045),Vector3(0.18,0.14,0.32),belt)
		if kind==0:
			oval(actor,(foot+knee)*0.5+Vector3(0,0,0.06),Vector3(0.13,0.38,0.08),gold,0.7)
		elif kind==2:
			for i in range(4):
				box(actor,knee+Vector3(0,-i*0.073,0.071),Vector3(0.14,0.07,0.035),dark)
	oval(actor,Vector3(0,0.92,0),Vector3(0.47,0.32,0.31),tunic)
	var chest := oval(actor,Vector3(0,1.25,0),Vector3(0.57,0.68,0.34),gold if kind==0 else tunic,0.74 if kind==0 else 0.05)
	chest.rotation.x = -0.07
	box(actor,Vector3(0,1.02,0.02),Vector3(0.45,0.085,0.32),belt)
	box(actor,Vector3(0,1.02,0.186),Vector3(0.09,0.067,0.016),gold)
	tube(actor,Vector3(0,1.42,0),Vector3(0,1.68,0.01),0.075,skin)
	for side in [-1,1]:
		var shoulder := Vector3(side*0.26,1.43,0.0)
		var elbow := Vector3(side*0.37,1.19,0.085)
		var hand := Vector3(side*0.35,1.10,0.28 if side==1 else 0.18)
		oval(actor,shoulder,Vector3(0.21,0.24,0.24),tunic)
		tube(actor,elbow,shoulder,0.09,tunic,1.17)
		tube(actor,elbow,hand,0.067,skin,0.87)
		oval(actor,hand,Vector3(0.135,0.14,0.11),skin)
		if kind==2:
			for plate in range(4):
				var armor := box(actor,shoulder+Vector3(side*0.046,0.015-plate*0.055,0.06),Vector3(0.22,0.061,0.25),dark)
				armor.rotation.z = -side*0.31
	var head := pivot(actor,Vector3(0,1.70,0.018))
	heads.append(head)
	oval(head,Vector3(0,0,0),Vector3(0.225,0.293,0.215),skin)
	oval(head,Vector3(0,-0.048,0.094),Vector3(0.163,0.116,0.07),skin)
	oval(head,Vector3(0,-0.004,0.112),Vector3(0.055,0.077,0.054),skin)
	for side in [-1,1]:
		oval(head,Vector3(side*0.053,0.019,0.100),Vector3(0.051,0.022,0.018),"#413832")
		oval(head,Vector3(side*0.112,-0.012,0.002),Vector3(0.042,0.068,0.047),skin)
	var garment := pivot(actor,Vector3(0,1.47,-0.13))
	cloaks.append(garment)
	match kind:
		0:
			oval(head,Vector3(0,0.064,-0.01),Vector3(0.26,0.192,0.26),gold,0.92)
			for side in [-1,1]:
				var cheek := oval(head,Vector3(side*0.103,-0.044,0.058),Vector3(0.066,0.187,0.139),gold,0.92)
				cheek.rotation.x = -0.19
			tube(head,Vector3(0,-0.035,0.136),Vector3(0,0.088,0.111),0.019,gold,1.3)
			oval(head,Vector3(0,0.155,-0.042),Vector3(0.096,0.13,0.31),"#983e38")
			for i in range(7):
				var t := i/6.0
				oval(garment,Vector3((t-0.5)*0.46,-0.60,-0.15-0.09*sin(t*PI)),Vector3(0.13,1.29,0.115),"#963b37" if i%2==0 else "#a4493a")
			var shield := pivot(actor,Vector3(-0.39,1.13,0.34))
			shield.rotation.y = -0.16
			tube(shield,Vector3.ZERO,Vector3(0,0,0.08),0.405,"#855938")
			oval(shield,Vector3(0,0,0.075),Vector3(0.78,0.78,0.19),"#bd864b",0.9)
			oval(shield,Vector3(0,0,0.175),Vector3(0.22,0.22,0.055),"#d09c59",0.9)
			tube(actor,Vector3(0.36,0.04,0.3),Vector3(0.41,2.22,0.29),0.023,"#79604a")
			tube(actor,Vector3(0.41,2.19,0.29),Vector3(0.417,2.45,0.29),0.042,"#bbb0a0",0.0)
		1:
			oval(head,Vector3(0,-0.076,0.057),Vector3(0.202,0.193,0.175),"#6c4b35")
			oval(head,Vector3(0,0.080,-0.011),Vector3(0.253,0.19,0.24),"#77786b",0.8)
			box(head,Vector3(0,0.030,0.112),Vector3(0.23,0.031,0.032),"#8e7c5c")
			box(head,Vector3(0,-0.005,0.125),Vector3(0.024,0.096,0.026),"#89887b")
			tube(actor,Vector3(-0.21,1.45,0.149),Vector3(0.22,1.00,0.151),0.035,belt)
			var shield := asset("quaternius_fantasy_props/Shield_Wooden",actor,Vector3(-0.38,0.71,0.25),1.16)
			shield.rotation.y = -0.35
			var axe := asset("quaternius_fantasy_props/Axe_Bronze",actor,Vector3(0.34,0.30,0.32),1.55)
			axe.rotation.z = -0.10
		2:
			oval(head,Vector3(0,0.079,-0.018),Vector3(0.30,0.217,0.27),dark,0.64)
			oval(head,Vector3(0,0.055,0.063),Vector3(0.32,0.046,0.163),"#495468",0.55)
			for row in range(4):
				for side in [-1,1]:
					var plate := box(head,Vector3(side*(0.11+row*0.014),0.042-row*0.038,-0.032),
						Vector3(0.078,0.032,0.164),"#344660")
					plate.rotation.z = side*0.21
			oval(head,Vector3(0,0.108,0.112),Vector3(0.071,0.100,0.030),gold)
			for row in range(6):
				box(actor,Vector3(0,1.39-row*0.061,0.17),Vector3(0.40,0.049,0.054),"#374658" if row%2==0 else "#4d5760")
				for col in range(5):
					box(actor,Vector3(-0.16+col*0.08,1.389-row*0.061,0.200),Vector3(0.014,0.033,0.015),"#a77753")
			for side in [-1,1]:
				for row in range(4):
					box(actor,Vector3(side*0.18,0.96-row*0.058,0.123),Vector3(0.19,0.051,0.09),"#374658")
			var previous := Vector3(0.42,0.12,0.24)
			for i in range(1,13):
				var u := i/12.0
				var next := Vector3(0.42-0.19*sin(u*PI),0.12+u*2.16,0.24)
				tube(actor,previous,next,0.0125,"#806044")
				previous = next
			tube(actor,Vector3(0.42,0.12,0.24),previous,0.003,"#aea48c")

func make_birds() -> void:
	for i in range(18):
		var bird := pivot(world,Vector3.ZERO)
		birds.append(bird)
		oval(bird,Vector3.ZERO,Vector3(0.14,0.12,0.52),"#344749")
		for side in [-1,1]:
			var wing := pivot(bird,Vector3(side*0.04,0,0))
			var tip := oval(wing,Vector3(side*0.26,0,0),Vector3(0.53,0.035,0.23),"#435259")
			tip.rotation.y = side*0.31

func pose(t: float) -> void:
	var rise := smoothstep(0.0,4.95,t)
	var finish := smoothstep(3.67,6.0,t)
	camera.position = Vector3(22.5,50.0,22.4).lerp(Vector3(4.2,29.1,7.25),rise)
	camera.position += Vector3(-1.45,0.04,-1.3)*finish
	var target := Vector3(0.5,31.9,-41.0).lerp(Vector3(-0.20,28.10,-0.2),smoothstep(0.0,4.8,t))
	target.x -= 0.48*finish
	camera.look_at(target)
	camera.fov = lerpf(56.0,34.0,smoothstep(1.6,5.8,t))
	for i in range(heroes.size()):
		var notice := smoothstep(3.80+i*0.18,4.49+i*0.25,t)
		heroes[i].rotation.y = [-0.27,0.02,0.42][i] + notice*[0.62,0.30,-0.31][i]
		heroes[i].rotation.z = 0.012*sin(t*2.4+i) - notice*0.052
		heads[i].rotation.y = 0.11*sin(t*1.7+i) + notice*[0.44,0.38,-0.36][i]
		heads[i].rotation.x = -0.035 + notice*0.20
		cloaks[i].rotation.x = 0.13 + 0.10*sin(t*4.1+i)
		cloaks[i].rotation.z = 0.07*sin(t*3.7+i)
	for i in range(plants.size()):
		plants[i].rotation.z = 0.055*sin(t*2.33+i*0.6)
		plants[i].rotation.x = 0.032*cos(t*2.7+i*0.8)
	for i in range(birds.size()):
		var bird := birds[i]
		bird.position = Vector3(-43.0+t*12.0 + (i%6)*2.7 + i*0.61,
			43.0+sin(t*0.8+i)*2.0+(i%4)*1.79, -61.0-t*4.3-(i/6)*8.6+cos(i*2.0)*3.0)
		bird.rotation.y = -1.20
		for wing in range(2):
			(bird.get_child(wing+1) as Node3D).rotation.z = (2*wing-1)*sin(t*12.0+i*0.72)*0.46
