extends "cinematic_reel.gd"
## Day Four, lines 105–110. The storm masks the escape.

const Cast = preload("res://scripts/actors/cast.gd")
const Retarget = preload("res://scripts/actors/retarget.gd")
const HERO := "sketchfab_spartan/scene"
const TAKE := "mocap_beast_storm_carry"
const FPS_OUT := 24
var hero: Dictionary
var crowd: Array[Dictionary]
var armor: Node3D
var crate: Node3D
var sky_flash: DirectionalLight3D
var flood: ShaderMaterial
var rain: MultiMesh
var drops: Array[Vector4]
var hit_times: Array[Dictionary]
var spray: MultiMesh
var motion_name := TAKE

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var quick := "--samples" in args
	if "--blocking" in args:
		motion_name = "Walk_Formal"
	var folder := ProjectSettings.globalize_path("res://../episodes/beast_royale/preview/storm_frames")
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(1)
		return
	if not Cast.anim_library().has_animation(motion_name):
		push_error("Kimodo take is missing")
		quit(1)
		return
	root.size = Vector2i(960,540) if quick else Vector2i(1920,1080)
	root.content_scale_size = root.size
	root.msaa_3d = Viewport.MSAA_2X
	rng.seed = 401736
	world = Node3D.new()
	root.add_child(world)
	make_light()
	storm_lighting()
	square()
	performance()
	weather_meshes()
	camera = Camera3D.new()
	world.add_child(camera)
	camera.current = true
	camera.near = 0.07
	camera.far = 210
	focus = CameraAttributesPractical.new()
	camera.attributes = focus
	measure_contacts(folder)
	var frames := range(144)
	if quick:
		frames = [0,19,40,65,85,104,131,143]
	for frame: int in frames:
		storm_at(frame / float(FPS_OUT))
		await RenderingServer.frame_post_draw
		var name_out := ("study_" if quick else "storm_") + "%04d.png" % frame
		if root.get_texture().get_image().save_png(folder.path_join(name_out)) != OK:
			quit(1)
			return
		if quick or frame % FPS_OUT == 0:
			print("Storm escape frame ",frame)
	quit()

func storm_lighting() -> void:
	var env_node := world.find_children("*","WorldEnvironment",false,false)[0] as WorldEnvironment
	var env := env_node.environment
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#486574")
	env.ambient_light_color = Color("#88b4cc")
	env.ambient_light_energy = 0.44
	env.fog_light_color = Color("#688491")
	env.fog_density = 0.016
	env.fog_sun_scatter = 0.04
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.015
	env.volumetric_fog_albedo = Color("#afc4c9")
	env.volumetric_fog_length = 63.0
	env.volumetric_fog_temporal_reprojection_enabled = false
	env.ssr_enabled = true
	env.ssr_max_steps = 52
	env.glow_enabled = true
	env.glow_bloom = 0.04
	env.glow_intensity = 0.33
	for node in world.find_children("*","DirectionalLight3D",false,false):
		(node as DirectionalLight3D).visible = false
	sky_flash = DirectionalLight3D.new()
	world.add_child(sky_flash)
	sky_flash.rotation_degrees = Vector3(-37,148,0)
	sky_flash.light_color = Color("#abd9ff")
	sky_flash.light_energy = 0.54
	sky_flash.light_volumetric_fog_energy = 0.48
	sky_flash.shadow_enabled = true
	storm_spot(Vector3(-5.4,4.65,-3.3),Vector3(1.0,0.85,2.6),"#ffc488",7.5,18.5,36)
	storm_spot(Vector3(1.4,4.8,-17.3),Vector3(-0.6,0.1,-4.1),"#91caef",6.1,24,39)
	storm_spot(Vector3(3.9,3.6,5.0),Vector3(-0.3,1.28,1.0),"#c4d9e5",3.1,16,40)
	storm_spot(Vector3(5.55,4.0,-7.5),Vector3(0,0,-3),"#6ba4bd",3.0,17,42)

func storm_spot(at: Vector3, target: Vector3, tint: String, energy: float, reach: float, cone: float) -> void:
	var light := SpotLight3D.new()
	world.add_child(light)
	light.position = at
	light.look_at(target)
	light.light_color = Color(tint)
	light.light_energy = energy
	light.light_volumetric_fog_energy = 0.42
	light.spot_range = reach
	light.spot_angle = cone
	light.spot_angle_attenuation = 0.65
	light.shadow_enabled = true

func square() -> void:
	box(world,Vector3(0,-0.38,-8),Vector3(43,0.72,86),"#39484a")
	for side in [-1.0,1.0]:
		var x: float = side * 6.6
		box(world,Vector3(x+side*2.0,3.4,-6.0),Vector3(3.6,6.8,28.0),"#596768")
		for i in range(10):
			var z := 6.0-i*2.9
			var facade := asset("quaternius_downtown/Trim_FirstFloor_Window_001",world,Vector3(x+side*0.65,0.27,z-1.45),1.0,-side*PI/2)
			tint_storm(facade,Color("#8a999b"))
			box(world,Vector3(x,2.45,z),Vector3(0.66,4.91,0.79),"#6c7677")
			box(world,Vector3(x,0.19,z),Vector3(1.03,0.39,1.05),"#757f7d")
			box(world,Vector3(x,4.79,z),Vector3(0.99,0.38,1.09),"#768582")
			box(world,Vector3(x,5.07,z-1.44),Vector3(1.30,0.52,2.91),"#798281")
			if i%2 == 0:
				hanging(world,Vector3(x-side*0.24,5.41,z-0.76),rng.randf_range(1.7,4.9),0.63)
				asset("quaternius_nature_mega/Fern_1",world,Vector3(x-side*0.76,0,z+0.76),0.56,1.87)
	for i in range(22):
		var z := rng.randf_range(-83,-22)
		var x := rng.randf_range(10.0,40.0)*(-1 if i%2 == 0 else 1)
		asset("kenney_commercial/building-skyscraper-%s" % "abcde"[i%5],world,Vector3(x,0,z),rng.randf_range(4.8,11),i%4*PI*0.5)
	for x in [-3.7,3.7]:
		box(world,Vector3(x,2.6,-22),Vector3(1.04,5.2,1.8),"#778284")
	box(world,Vector3(0,5.2,-22),Vector3(8.50,0.79,1.90),"#798382")
	for i in range(130):
		var x := rng.randf_range(-5.6,5.6)
		if absf(x)<1.25:
			continue
		var z := rng.randf_range(-22,8)
		var piece := box(world,Vector3(x,0.04,z),Vector3(rng.randf_range(0.12,0.49),rng.randf_range(0.07,0.15),rng.randf_range(0.15,0.58)),"#526362")
		piece.rotation = Vector3(rng.randf_range(-0.21,0.18),rng.randf()*TAU,rng.randf_range(-0.17,0.14))
	var wreck := asset("kenney_cars/sedan",world,Vector3(4.25,0.008,-4.7),1.37,-0.65)
	wreck.rotation.z = -0.13
	tint_storm(wreck,Color("#566568"))
	for coords: Vector2 in [Vector2(-4.0,1.65),Vector2(4.65,-11.6),Vector2(-4.5,-8.3),Vector2(4.75,6.2)]:
		asset("quaternius_nature_mega/Fern_1",world,Vector3(coords.x,0,coords.y),1.16,rng.randf()*TAU)
	for position: Vector3 in [Vector3(-5.15,4.64,-3.4),Vector3(4.75,3.77,-10.2)]:
		var glass := box(world,position,Vector3(0.31,0.20,0.27),"#cd8e58")
		var lamp := StandardMaterial3D.new()
		lamp.emission_enabled = true
		lamp.emission = Color("#ffbe73")
		lamp.emission_energy_multiplier = 1.8
		glass.material_override = lamp

func tint_storm(model: Node3D, tint: Color) -> void:
	for node in model.find_children("*","MeshInstance3D",true,false):
		var mesh := node as MeshInstance3D
		for i in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(i) as BaseMaterial3D
			if source == null:
				continue
			var material := source.duplicate() as BaseMaterial3D
			material.albedo_color *= tint
			mesh.set_surface_override_material(i,material)

func performer(id: String, motion: String, at: Vector3, scale_in: float, yaw: float) -> Dictionary:
	var body := Cast.body_instance("male",id)
	world.add_child(body)
	body.position=at
	body.scale=Vector3.ONE*scale_in
	body.rotation.y=yaw
	var player := body.get_node("AnimationPlayer") as AnimationPlayer
	player.play(motion)
	var target := Cast.model_skeleton(body,id)
	var source := body.get_node(Cast.MANNEQUIN_SKELETON) as Skeleton3D
	return {"body":body,"player":player,"target":target,"retarget":Retarget.new(source,target,Retarget.rig_for(id),body),"at":at}

func performance() -> void:
	hero = performer(HERO,motion_name,Vector3(-0.34,0.014,-0.63),0.98,-0.05)
	spartan = hero["body"]
	spartan_rig = hero["target"]
	var map: Dictionary = Retarget.rigs()["sketchfab_spartan"]["bones"].duplicate()
	for key in map:
		map[key] = spartan_rig.find_bone(map[key])
	joints[spartan_rig] = map
	var original := spartan.get_node("model") as Node3D
	for node in original.find_children("*","MeshInstance3D",true,false):
		var mesh := node as MeshInstance3D
		var material := mesh.get_active_material(0)
		if material != null and material.resource_name in ["Shield","Sword"]:
			mesh.visible = false
	soften_cast_materials(original)
	armor = pivot(world,Vector3.ZERO)
	cuirass(armor)
	crate = supply_case()
	var routes := [
		[Vector3(1.47,0,2.56),Vector3(-3.85,0,-0.13),0.65],
		[Vector3(-2.48,0,0.70),Vector3(1.6,0,-0.75),0.13],
		[Vector3(1.54,0,-1.46),Vector3(0.08,0,1.64),0.80],
		[Vector3(-1.93,0,-2.6),Vector3(0.75,0,1.10),1.31]]
	for i in range(23):
		routes.append([Vector3(rng.randf_range(-5.0,5.0),0.0,rng.randf_range(-21,-4.2)),
			Vector3(rng.randf_range(-2.3,2.3),0.0,rng.randf_range(-2.1,2.5)),rng.randf_range(0.0,5.0)])
	var clothes := ["Casual","Worker","Adventurer","Farmer","Casual2"]
	for i in routes.size():
		var course: Vector3 = routes[i][1]
		var who := performer("quaternius_modular_men/%s" % clothes[i%clothes.size()],"Zombie_Walk_Fwd",
			routes[i][0],rng.randf_range(0.9,1.08),atan2(course.x,course.z))
		who["course"]=course
		who["phase"]=routes[i][2]
		tint_storm((who["body"] as Node3D).get_node("model") as Node3D,Color("#4e676d").lerp(Color("#8d9a93"),rng.randf()*0.54))
		crowd.append(who)

func supply_case() -> Node3D:
	var parent := pivot(world,Vector3.ZERO)
	var stock := asset("quaternius_fantasy_props/Crate_Metal",parent,Vector3.ZERO,1.0)
	tint_storm(stock,Color("#899b9e"))
	var fitting := wet_metal("#7d8a83",0.56,0.31)
	for side in [-1.0,1.0]:
		var grip_from := Vector3(side*0.456,0.339,-0.34)
		var grip_to := Vector3(side*0.456,0.339,-0.18)
		tube(parent,grip_from,grip_to,0.026,"#798983").material_override=fitting
		for end: Vector3 in [grip_from,grip_to]:
			tube(parent,end,end-Vector3(side*0.07,0,0),0.025,"#798983").material_override=fitting
		var latch := box(parent,Vector3(side*0.25,0.66,0.436),Vector3(0.106,0.185,0.057),"#7d8a83")
		latch.material_override=fitting
		for y in [0.609,0.715]:
			var pin := oval(parent,Vector3(side*0.25,y,0.467),Vector3(0.020,0.019,0.012),"#c4cbc2")
			pin.material_override=fitting
	var status_panel := box(parent,Vector3(0,0.63,0.439),Vector3(0.20,0.056,0.017),"#333b39")
	status_panel.material_override=wet_metal("#39403b",0.41,0.47)
	var glow := StandardMaterial3D.new()
	glow.albedo_color=Color("#dfa858")
	glow.emission_enabled=true
	glow.emission=Color("#ffb85e")
	glow.emission_energy_multiplier=1.85
	for i in range(3):
		box(parent,Vector3(-0.059+i*0.044,0.631,0.450),Vector3(0.029,0.012,0.005),"#ffb85e").material_override=glow
	return parent

func cuirass(parent: Node3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [Vector4(-0.39,0.207,0.148,0.015),Vector4(-0.28,0.227,0.165,0.019),
		Vector4(-0.13,0.250,0.181,0.031),Vector4(0.012,0.238,0.166,0.026),Vector4(0.093,0.152,0.111,0.015)]
	var points: Array[Vector3] = []
	const DIVISIONS := 28
	for layer: Vector4 in rings:
		for j in range(DIVISIONS):
			var a := TAU*j/DIVISIONS
			points.append(Vector3(layer.y*cos(a),layer.x,layer.z*sin(a)+layer.w))
	for ring in range(rings.size()-1):
		for j in range(DIVISIONS):
			var a := ring*DIVISIONS+j
			var b := ring*DIVISIONS+(j+1)%DIVISIONS
			for i in [a,b,a+DIVISIONS,b,b+DIVISIONS,a+DIVISIONS]:
				surface.add_vertex(points[i])
	surface.generate_normals()
	var material := wet_metal("#a57b4e",0.65,0.31)
	instance(parent,surface.commit(),Vector3.ZERO,material)
	for ring in [0,rings.size()-1]:
		for j in range(DIVISIONS):
			tube(parent,points[ring*DIVISIONS+j],points[ring*DIVISIONS+(j+1)%DIVISIONS],0.008,"#b78c56").material_override=material
	var shield := asset("quaternius_fantasy_props/Shield_Wooden",parent,Vector3(0.0,-0.44,-0.23),1.17,PI)
	shield.rotation.z = 0.16
	tint_storm(shield,Color("#7f6d56"))

func wet_metal(tint: String, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color=Color(tint)
	material.metallic=metallic
	material.roughness=roughness
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	return material

func evaluate(who: Dictionary, t: float) -> void:
	(who["player"] as AnimationPlayer).seek(t,true)
	(who["retarget"] as RefCounted).apply()

func carry(t: float) -> Vector3:
	if motion_name == "Walk_Formal":
		spartan.position.z=-0.63+t*0.63
		evaluate(hero,fposmod(t*0.69, (hero["player"] as AnimationPlayer).current_animation_length))
		turn_joint(spartan_rig,"spine_03",Vector3.RIGHT,0.10)
	else:
		evaluate(hero,t)
	var hips:=joint_position(spartan_rig,"pelvis")
	var chest:=joint_position(spartan_rig,"spine_03")
	var bone: int = joints[spartan_rig]["spine_03"]
	var rest := spartan_rig.global_basis.orthonormalized() * spartan_rig.get_bone_global_rest(bone).basis
	var delta := joint_world_basis(spartan_rig,"spine_03") * rest.inverse()
	var level := delta.orthonormalized() * Basis(Vector3.UP,spartan.rotation.y)
	armor.global_transform=Transform3D(level,chest+Vector3(0,-0.056,0))
	var glance := smoothstep(1.62,2.19,t)-smoothstep(2.67,3.38,t)
	turn_joint(spartan_rig,"Head",Vector3.UP,-0.31*glance)
	var origin:=hips+level.z*0.34+Vector3(0,-0.16+0.009*sin(t*5.2),0)
	crate.global_transform=Transform3D(level.scaled(Vector3.ONE*0.62),origin)
	for side: String in ["l","r"]:
		var sign_x := 1.0 if side=="l" else -1.0
		var handle := origin+level*Vector3(0.282*sign_x,0.21,-0.16)
		solve_limb(spartan_rig,"upperarm_"+side,"lowerarm_"+side,"hand_"+side,handle,
			Vector3.RIGHT*sign_x+Vector3.BACK*0.38+Vector3.DOWN)
	return hips

func measure_contacts(folder: String) -> void:
	for side: String in ["l","r"]:
		var values: Array[Vector3] = []
		for i in range(180):
			carry(i/30.0)
			values.append(joint_position(spartan_rig,"foot_"+side))
		var previous := -1.0
		for i in range(3,values.size()-3):
			var t := i/30.0
			var point := values[i]
			if t-previous>0.69 and point.y<0.21 and point.y<values[i-3].y-0.010 and point.y<values[i+2].y+0.006:
				hit_times.append({"time":t,"at":Vector3(point.x,0.045,point.z+0.065)})
				previous=t
	hit_times.sort_custom(func(a,b): return a["time"] < b["time"])
	var times: Array[float] = []
	for hit in hit_times:
		times.append(hit["time"])
	var f := FileAccess.open(folder.path_join("../storm_footfalls.json"),FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(times))
	print("Measured water contacts ",times)

func storm_at(t: float) -> void:
	var hips:=carry(t)
	for i in crowd.size():
		var who := crowd[i]
		var player := who["player"] as AnimationPlayer
		var across := smoothstep(0.0,2.11,t) if i==0 else t/6.0
		(who["body"] as Node3D).position=who["at"]+who["course"]*across
		evaluate(who,fposmod(t*(0.68+0.059*(i%5))+who["phase"],player.current_animation_length))
	var blend := smoothstep(0.0,5.95,t)
	var lens := Vector3(1.24,1.32,2.76).lerp(Vector3(0.70,1.42,2.23),blend)
	lens.y += 0.014*sin(t*2.1)+0.008*sin(t*4.7)
	camera.position=Vector3(hips.x,0,hips.z)+lens
	camera.fov=lerpf(47,42,blend)
	var target:=hips+Vector3(-0.12,0.215,0.052)
	camera.look_at(target)
	focus_at(camera.position.distance_to(target),0.085)
	sky_flash.light_energy=0.54+0.27*exp(-pow((t-1.15)/0.13,2.0))+0.77*exp(-pow((t-3.82)/0.095,2.0))
	flood.set_shader_parameter("shot_time",t)
	animate_weather(t)

func weather_meshes() -> void:
	var sheet := PlaneMesh.new()
	sheet.size=Vector2(30,62)
	flood=ShaderMaterial.new()
	flood.shader=preload("storm_water.gdshader")
	instance(world,sheet,Vector3(0,0.026,-12),flood).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var drop := BoxMesh.new()
	drop.size=Vector3(0.0036,1,0.0036)
	var rain_material := StandardMaterial3D.new()
	rain_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.albedo_color=Color(0.58,0.72,0.79,0.36)
	rain=storm_batch(drop,1800,rain_material)
	for i in rain.instance_count:
		drops.append(Vector4(rng.randf_range(-8,8),rng.randf_range(0,6.7),
			rng.randf_range(-22,9),rng.randf_range(6.7,13.1)))
	var splash := SphereMesh.new()
	splash.radial_segments=6
	splash.rings=3
	splash.radius=0.5
	splash.height=1.0
	spray=storm_batch(splash,180,wet_metal("#9ab7bd",0.22,0.26))

func storm_batch(shape: Mesh,count: int,material: Material) -> MultiMesh:
	var multi := MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.mesh=shape
	multi.instance_count=count
	var node := MultiMeshInstance3D.new()
	world.add_child(node)
	node.multimesh=multi
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return multi

func animate_weather(t: float) -> void:
	var slant:=Basis(Vector3.BACK,0.18)
	for i in drops.size():
		var drop:=drops[i]
		var y:=fposmod(drop.y-drop.w*t,6.7)
		rain.set_instance_transform(i,Transform3D(slant.scaled(Vector3(1,drop.w*0.027,1)),
			Vector3(drop.x+(6.7-y)*0.14,y,drop.z)))
	for i in spray.instance_count:
		var wave:=i/20
		var at:=Vector3(0,-3,0)
		var size:=0.001
		if wave<hit_times.size():
			var hit:=hit_times[wave]
			var elapsed: float=t-hit["time"]-0.003*(i%20)
			if elapsed>=0.0 and elapsed<0.29:
				var a:=i*2.399963
				var velocity:=Vector3(cos(a)*(0.7+i%7*0.14),0.92+i%9*0.11,sin(a)*(0.76+i%4*0.22))
				at=hit["at"]+velocity*elapsed-Vector3.UP*5.3*elapsed*elapsed
				size=maxf(0.004,0.023-0.061*elapsed)
		spray.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(size,size*1.5,size)),at))
