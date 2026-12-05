extends "flyover_look.gd"
## Three shots on the same flyover. Every pose and camera is evaluated from time.

const REEL_FPS := 24
const FRAME_COUNT := 252
const WALK_START := 3.23
const FIRST_PLANT := 4.13
const SECOND_PLANT := 4.88
const RAIL_CONTACT := 5.35
const DISTANT_SOUND := 6.45
const SPARTAN_AT := Vector3(-1.15, DECK, 0.58)
const SAMURAI_AT := Vector3(0.52, DECK, -0.26)
const VIKING_Z := 1.85
const RAIL_GRIP := Vector3(5.40, DECK + 1.14, VIKING_Z + 0.21)

var spartan: Node3D
var viking: Node3D
var samurai: Node3D
var spartan_rig: Skeleton3D
var viking_rig: Skeleton3D
var samurai_rig: Skeleton3D
var joints := {}
var focus: CameraAttributesPractical
var dust: MultiMesh
var dust_sites: Array[Vector3] = []

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var samples := "--samples" in args
	var out := ProjectSettings.globalize_path("res://../episodes/beast_royale/preview/reel_frames")
	if DirAccess.make_dir_recursive_absolute(out) != OK:
		push_error("Cannot create reel output directory")
		quit(1)
		return
	root.size = Vector2i(1920, 1080) if not samples else Vector2i(1280, 720)
	root.content_scale_size = root.size
	root.msaa_3d = Viewport.MSAA_2X
	rng.seed = 83600
	world = Node3D.new()
	root.add_child(world)
	make_light()
	direct_light()
	make_city()
	make_road()
	dress_overgrowth()
	make_birds()
	make_dust()
	if not cast_reel():
		quit(1)
		return
	camera = Camera3D.new()
	world.add_child(camera)
	camera.current = true
	camera.near = 0.05
	camera.far = 1100.0
	focus = CameraAttributesPractical.new()
	camera.attributes = focus
	var first := args.find("--first")
	var last := args.find("--last")
	var first_frame := 0 if first < 0 else clampi(args[first + 1].to_int(), 0, FRAME_COUNT - 1)
	var past_last := FRAME_COUNT if last < 0 else clampi(args[last + 1].to_int() + 1, first_frame + 1, FRAME_COUNT)
	var frames := range(first_frame, past_last)
	if samples:
		frames = [0, 33, 68, 75, 87, 99, 116, 130, 146, 160, 183, 213, 251]
	for frame: int in frames:
		direct_frame(float(frame) / REEL_FPS)
		await RenderingServer.frame_post_draw
		var name_out := ("sample_" if samples else "reel_") + "%04d.png" % frame
		if root.get_texture().get_image().save_png(out.path_join(name_out)) != OK:
			push_error("Cannot save %s" % name_out)
			quit(1)
			return
		if samples or frame % (REEL_FPS * 2) == 0:
			print("Beast Royale reel frame ", frame)
	quit()

func direct_light() -> void:
	var environment := world.find_children("*", "WorldEnvironment", false, false)[0] as WorldEnvironment
	var lighting := environment.environment
	lighting.ambient_light_energy = 0.39
	lighting.ambient_light_color = Color("#aecbdc")
	lighting.fog_light_color = Color("#9db8b0")
	lighting.fog_density = 0.0019
	lighting.volumetric_fog_enabled = true
	lighting.volumetric_fog_density = 0.005
	lighting.volumetric_fog_albedo = Color("#c6d4bf")
	lighting.volumetric_fog_length = 105.0
	lighting.volumetric_fog_temporal_reprojection_enabled = false
	lighting.glow_enabled = true
	lighting.glow_intensity = 0.26
	lighting.glow_bloom = 0.05
	var sun := world.find_children("*", "DirectionalLight3D", false, false)[0] as DirectionalLight3D
	sun.light_energy = 1.66
	sun.rotation_degrees = Vector3(-26, -140, 0)
	sun.light_color = Color("#ffe1a6")
	sun.directional_shadow_max_distance = 170.0
	var bounce := OmniLight3D.new()
	world.add_child(bounce)
	bounce.position = Vector3(2.0, DECK + 3.25, 4.18)
	bounce.light_color = Color("#c7deef")
	bounce.light_energy = 0.34
	bounce.omni_range = 11.0

func cast_reel() -> bool:
	spartan = import_actor("spartan", SPARTAN_AT, 0.90)
	viking = import_actor("viking", Vector3(3.59, DECK, VIKING_Z), 0.92)
	samurai = import_actor("samurai", SAMURAI_AT, 1.76 / Kit.size("sketchfab_samurai/scene").y)
	if spartan == null or viking == null or samurai == null:
		return false
	spartan_rig = spartan.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	viking_rig = viking.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for rig in [spartan_rig, viking_rig]:
		var map := {}
		for name_key: String in ["head","pelvis","spine_02","spine_03",
				"upperarm_l","lowerarm_l","hand_l","upperarm_r","lowerarm_r","hand_r",
				"thigh_l","calf_l","foot_l","thigh_r","calf_r","foot_r"]:
			for bone in rig.get_bone_count():
				if rig.get_bone_name(bone).begins_with(name_key + "_"):
					map[name_key] = bone
					break
			if not map.has(name_key):
				push_error("Missing cast bone %s" % name_key)
				return false
		joints[rig] = map
	samurai_rig = bind_samurai_head(samurai)
	return true

func import_actor(name_in: String, at: Vector3, size: float) -> Node3D:
	var id := "sketchfab_%s/scene" % name_in
	var scene := Kit.scene(id)
	if scene == null:
		push_error("Missing %s" % id)
		return null
	var actor := pivot(world, at)
	var model := scene.instantiate() as Node3D
	actor.add_child(model)
	model.scale = Vector3.ONE * size
	model.position.y = -0.015 if name_in != "samurai" else -Kit.ground_offset(id).y * size
	soften_cast_materials(model)
	return actor

## Shot-specific neck skin. Positions are baked to the actor's metre space.
## All body and scabbard vertices stay on the root. The neck blends into the helmet.
func bind_samurai_head(actor: Node3D) -> Skeleton3D:
	var imported := actor.get_child(0) as Node3D
	var rig := Skeleton3D.new()
	actor.add_child(rig)
	rig.add_bone("body")
	rig.add_bone("neck")
	rig.set_bone_parent(1, 0)
	var neck := Transform3D(Basis.IDENTITY, Vector3(0.0, 1.42, -0.025))
	rig.set_bone_rest(1, neck)
	rig.reset_bone_poses()
	var skin := Skin.new()
	skin.add_bind(0, Transform3D.IDENTITY)
	skin.add_bind(1, neck.affine_inverse())
	for node in imported.find_children("*", "MeshInstance3D", true, false):
		var source := node as MeshInstance3D
		var into_actor: Transform3D = actor.global_transform.affine_inverse() * source.global_transform
		var normals_basis := into_actor.basis.orthonormalized()
		var rebuilt := ArrayMesh.new()
		for surface in source.mesh.get_surface_count():
			var arrays := source.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var tangents: PackedFloat32Array
			if arrays[Mesh.ARRAY_TANGENT] != null:
				tangents = arrays[Mesh.ARRAY_TANGENT]
			var bones := PackedInt32Array()
			var weights := PackedFloat32Array()
			bones.resize(vertices.size() * 4)
			weights.resize(vertices.size() * 4)
			for i in vertices.size():
				vertices[i] = into_actor * vertices[i]
				if i < normals.size():
					normals[i] = normals_basis * normals[i]
				var offset := 4 * i
				if offset + 3 < tangents.size():
					var tangent := normals_basis * Vector3(tangents[offset], tangents[offset + 1], tangents[offset + 2])
					tangents[offset] = tangent.x
					tangents[offset + 1] = tangent.y
					tangents[offset + 2] = tangent.z
				var weight := smoothstep(1.39, 1.55, vertices[i].y)
				bones[offset + 1] = 1
				weights[offset] = 1.0 - weight
				weights[offset + 1] = weight
			arrays[Mesh.ARRAY_VERTEX] = vertices
			arrays[Mesh.ARRAY_NORMAL] = normals
			if not tangents.is_empty():
				arrays[Mesh.ARRAY_TANGENT] = tangents
			arrays[Mesh.ARRAY_BONES] = bones
			arrays[Mesh.ARRAY_WEIGHTS] = weights
			for channel in range(Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM3 + 1):
				arrays[channel] = null
			rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			assert(rebuilt.get_surface_count() == surface + 1, "Samurai skin failed to build")
			rebuilt.surface_set_material(surface, source.get_active_material(surface))
		var bound := MeshInstance3D.new()
		bound.mesh = rebuilt
		bound.skin = skin
		bound.skeleton = NodePath("..")
		rig.add_child(bound)
	imported.free()
	return rig

func direct_frame(t: float) -> void:
	pose(t)
	pose_dust(t)
	pose_viking(t)
	pose_listeners(t)
	if t < 3.0:
		establish(t)
	elif t < 6.42:
		follow_viking(t)
	else:
		listeners(t)

func establish(t: float) -> void:
	var u := smoothstep(0.0, 3.35, t)
	camera.position = Vector3(20.5, 44.0, 18.1).lerp(Vector3(8.6, 31.9, 9.8), u)
	camera.fov = lerpf(52.0, 44.0, u)
	camera.look_at(Vector3(0.8, 30.1, -34.0).lerp(Vector3(1.78, DECK + 0.98, -2.6), u))
	focus.dof_blur_far_enabled = false
	focus.dof_blur_near_enabled = false

func follow_viking(t: float) -> void:
	var u := smoothstep(3.0, 6.42, t)
	camera.position = Vector3(4.44, DECK + 1.28, 5.48).lerp(Vector3(5.05, DECK + 1.63, 4.75), u)
	camera.fov = lerpf(46.0, 36.0, u)
	var target := viking.position + Vector3(0.14 + 0.30 * u, 0.92 + 0.22 * u, -0.09)
	camera.look_at(target)
	focus_at(camera.position.distance_to(target), 0.08)

func listeners(t: float) -> void:
	var u := smoothstep(6.42, 10.5, t)
	camera.position = Vector3(-0.27, DECK + 1.71, 3.15).lerp(Vector3(-0.56, DECK + 1.63, 2.67), u)
	camera.fov = lerpf(40.0, 37.0, u)
	camera.look_at(Vector3(-0.36 + 0.23 * u, DECK + 1.50, 0.07))
	var near_actor := SPARTAN_AT + Vector3(0, 1.60, 0)
	var far_actor := SAMURAI_AT + Vector3(0, 1.57, 0)
	var rack := smoothstep(7.07, 8.15, t)
	focus_at(lerpf(camera.position.distance_to(near_actor), camera.position.distance_to(far_actor), rack), 0.20)

func focus_at(distance: float, strength: float) -> void:
	focus.dof_blur_far_enabled = true
	focus.dof_blur_near_enabled = true
	focus.dof_blur_far_distance = distance + 0.33
	focus.dof_blur_far_transition = 4.2
	focus.dof_blur_near_distance = distance - 0.25
	focus.dof_blur_near_transition = 0.85
	focus.dof_blur_amount = strength

func pose_viking(t: float) -> void:
	var travel := smoothstep(WALK_START, SECOND_PLANT, t)
	var brace := smoothstep(4.70, 5.62, t)
	var listen := smoothstep(DISTANT_SOUND, DISTANT_SOUND + 0.65, t)
	var first_shift := smoothstep(WALK_START, FIRST_PLANT, t)
	var second_shift := smoothstep(FIRST_PLANT - 0.09, SECOND_PLANT, t)
	var lean_shift := smoothstep(SECOND_PLANT, RAIL_CONTACT, t)
	viking.position.x = 3.59 + 0.45 * first_shift + 0.61 * second_shift + 0.32 * lean_shift
	viking.rotation.y = 1.33 + 0.22 * travel
	viking_rig.reset_bone_poses()
	rest_arms(viking_rig)
	var step_weight := sin(travel * TAU)
	var pelvis_sink := 0.055 + 0.035 * absf(step_weight) + brace * 0.13 + 0.079 * exp(-pow((t - FIRST_PLANT) / 0.34, 2.0))
	move_joint(viking_rig, "pelvis", Vector3(0.034 * step_weight, -pelvis_sink, 0.035 * step_weight))
	turn_joint(viking_rig, "spine_02", Vector3.BACK, -0.13 * brace)
	turn_joint(viking_rig, "spine_03", Vector3.UP, -0.07 * step_weight)
	turn_joint(viking_rig, "head", Vector3.BACK, -0.20 * brace + 0.085 * listen)
	turn_joint(viking_rig, "head", Vector3.UP, -0.14 * (1.0 - travel) - 0.26 * listen)
	for side in ["l", "r"]:
		var left: bool = side == "l"
		var z := VIKING_Z + (-0.20 if left else 0.21)
		var from := Vector3(3.65 if left else 3.54, DECK + 0.122, z)
		var to := Vector3(4.56 if left else 4.84, DECK + 0.122, z + (0.025 if left else -0.018))
		var lift := WALK_START if left else FIRST_PLANT - 0.16
		var down := FIRST_PLANT if left else SECOND_PLANT
		var foot := step_target(from, to, t, lift, down, 0.105)
		var boot_rotation := joint_world_basis(viking_rig, "foot_" + side)
		solve_limb(viking_rig, "thigh_" + side, "calf_" + side, "foot_" + side, foot, Vector3.RIGHT)
		set_joint_basis(viking_rig, "foot_" + side, boot_rotation)
	var reach := smoothstep(4.71, RAIL_CONTACT, t)
	var wrist := joint_position(viking_rig, "hand_r")
	var swing := Vector3(-0.16 * step_weight, 0.025 * absf(step_weight), 0.02)
	var goal := (wrist + swing).lerp(RAIL_GRIP, reach)
	solve_limb(viking_rig, "upperarm_r", "lowerarm_r", "hand_r", goal, Vector3.BACK + Vector3.DOWN * 0.65)
	turn_joint(viking_rig, "hand_r", Vector3.BACK, -0.44 * reach)
	turn_joint(viking_rig, "upperarm_l", Vector3.BACK, -0.25 * step_weight * (1.0 - brace))

func step_target(from: Vector3, to: Vector3, t: float, lift: float, down: float, height: float) -> Vector3:
	var p := clampf((t - lift) / (down - lift), 0.0, 1.0)
	return from.lerp(to, smoothstep(0.0, 1.0, p)) + Vector3.UP * (height * sin(PI * p))

func pose_listeners(t: float) -> void:
	var quick_read := smoothstep(6.49, 6.83, t)
	var relax := smoothstep(7.25, 8.3, t)
	var breath := sin(t * 2.1) * 0.012
	spartan.position = SPARTAN_AT
	spartan.rotation.y = 0.12 + 0.35 * quick_read - 0.075 * relax
	spartan_rig.reset_bone_poses()
	rest_arms(spartan_rig)
	turn_joint(spartan_rig, "spine_03", Vector3.RIGHT, breath - 0.065 * quick_read)
	turn_joint(spartan_rig, "head", Vector3.UP, 0.40 * quick_read - 0.15 * relax)
	turn_joint(spartan_rig, "head", Vector3.RIGHT, 0.16 * quick_read)
	turn_joint(spartan_rig, "lowerarm_l", Vector3.UP, -0.22 * quick_read)
	var samurai_read := smoothstep(7.02, 7.86, t)
	var scan := smoothstep(8.8, 10.10, t)
	samurai.rotation.y = 0.21 + 0.16 * samurai_read
	samurai.position.y = DECK + 0.004 * sin(1.8 * t)
	samurai_rig.set_bone_pose_rotation(1, Quaternion.from_euler(Vector3(
		0.03 + 0.21 * samurai_read - 0.10 * scan, 0.38 * samurai_read + 0.10 * scan, -0.035 * samurai_read)))

func joint_position(rig: Skeleton3D, id: String) -> Vector3:
	return rig.to_global(rig.get_bone_global_pose(joints[rig][id]).origin)

func joint_world_basis(rig: Skeleton3D, id: String) -> Basis:
	return rig.global_basis.orthonormalized() * rig.get_bone_global_pose(joints[rig][id]).basis

func set_joint_basis(rig: Skeleton3D, id: String, orientation: Basis) -> void:
	var index: int = joints[rig][id]
	var transform := rig.get_bone_global_pose(index)
	transform.basis = rig.global_basis.orthonormalized().inverse() * orientation
	rig.set_bone_global_pose(index, transform)

func turn_joint(rig: Skeleton3D, id: String, axis: Vector3, angle: float) -> void:
	set_joint_basis(rig, id, Basis(axis.normalized(), angle) * joint_world_basis(rig, id))

func move_joint(rig: Skeleton3D, id: String, shift: Vector3) -> void:
	var index: int = joints[rig][id]
	var transform := rig.get_bone_global_pose(index)
	transform.origin += rig.global_basis.inverse() * shift
	rig.set_bone_global_pose(index, transform)

func solve_limb(rig: Skeleton3D, start: String, middle: String, end: String, target: Vector3, bend: Vector3) -> void:
	var proximal := joint_position(rig, start)
	var joint := joint_position(rig, middle)
	var tip := joint_position(rig, end)
	var first := proximal.distance_to(joint)
	var second := joint.distance_to(tip)
	var axis := (target - proximal).normalized()
	if axis.is_zero_approx():
		return
	var distance := clampf(proximal.distance_to(target), absf(first - second) + 0.002, first + second - 0.002)
	var offset := (first * first - second * second + distance * distance) / (2.0 * distance)
	var bend_axis := (bend - axis * bend.dot(axis)).normalized()
	var mid_target := proximal + axis * offset + bend_axis * sqrt(maxf(0.0, first * first - offset * offset))
	var aim := Quaternion((joint - proximal).normalized(), (mid_target - proximal).normalized())
	set_joint_basis(rig, start, Basis(aim) * joint_world_basis(rig, start))
	joint = joint_position(rig, middle)
	tip = joint_position(rig, end)
	aim = Quaternion((tip - joint).normalized(), (proximal + axis * distance - joint).normalized())
	set_joint_basis(rig, middle, Basis(aim) * joint_world_basis(rig, middle))

func make_dust() -> void:
	var dust_rng := RandomNumberGenerator.new()
	dust_rng.seed = 9644
	dust = MultiMesh.new()
	dust.transform_format = MultiMesh.TRANSFORM_3D
	var mote := SphereMesh.new()
	mote.radius = 0.013
	mote.height = 0.026
	mote.radial_segments = 5
	mote.rings = 3
	dust.mesh = mote
	dust.instance_count = 64
	for i in dust.instance_count:
		dust_sites.append(Vector3(dust_rng.randf_range(-3, 5.8), DECK + dust_rng.randf_range(0.28, 4.5), dust_rng.randf_range(-9, 6)))
	var clouds := MultiMeshInstance3D.new()
	world.add_child(clouds)
	clouds.multimesh = dust
	clouds.material_override = mat("#bab788")
	clouds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func pose_dust(t: float) -> void:
	for i in dust_sites.size():
		var at := dust_sites[i] + Vector3(sin(0.45*t+i)*0.3, sin(0.6*t+i*3)*0.22, 0.28*t)
		var size := 0.18 + 0.55 * pow(0.5 + 0.5*sin(i*3.1+t), 2.0)
		dust.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), at))
