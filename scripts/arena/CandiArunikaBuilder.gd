class_name CandiArunikaBuilder
extends Node3D
## Membangun arena 3D prototype "Candi Arunika" (Candi Kuno Saat Matahari Terbenam)
## dengan estetika Modern PSX Remake yang ringan untuk perangkat Android.

@export var arena_data: ArenaData


func _ready() -> void:
	_build_environment()
	_build_stage_geometry()
	_build_temple_backdrop()
	_build_sunset_embers()


func _build_environment() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = arena_data.sky_top_color if arena_data else Color(0.14, 0.09, 0.24, 1.0)
	sky_mat.sky_horizon_color = arena_data.sky_horizon_color if arena_data else Color(0.92, 0.44, 0.22, 1.0)
	sky_mat.ground_bottom_color = Color(0.10, 0.06, 0.08, 1.0)
	sky_mat.ground_horizon_color = Color(0.55, 0.25, 0.16, 1.0)
	sky_mat.sun_angle_max = 18.0
	sky.sky_material = sky_mat

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = arena_data.ambient_color if arena_data else Color(0.95, 0.68, 0.48, 1.0)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = arena_data.fog_color if arena_data else Color(0.74, 0.36, 0.24, 1.0)
	env.fog_density = 0.014

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	# Satu DirectionalLight3D matahari terbenam (hemat performa Android)
	var sun := DirectionalLight3D.new()
	sun.name = "SunsetLight"
	sun.light_color = Color(1.0, 0.72, 0.46, 1.0)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	sun.shadow_bias = 0.06
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.rotation_degrees = Vector3(-28.0, 24.0, 0.0)
	add_child(sun)

	# Fill light lembut dari sisi berlawanan agar siluet karakter tetap terbaca tajam
	var rim_fill := DirectionalLight3D.new()
	rim_fill.name = "TwilightRimLight"
	rim_fill.light_color = Color(0.45, 0.52, 0.92, 1.0)
	rim_fill.light_energy = 0.45
	rim_fill.shadow_enabled = false
	rim_fill.rotation_degrees = Vector3(-18.0, -145.0, 0.0)
	add_child(rim_fill)


func _build_stage_geometry() -> void:
	var mat_stone := _make_mat(Color(0.28, 0.24, 0.25, 1.0), 0.90, 0.05)
	var mat_stone_dark := _make_mat(Color(0.18, 0.15, 0.17, 1.0), 0.92, 0.05)
	var mat_gold_inlay := _make_mat(Color(0.86, 0.62, 0.24, 1.0), 0.45, 0.45)

	# Lantai utama + collision StaticBody3D (Layer 1 = ArenaWorld)
	var floor_body := StaticBody3D.new()
	floor_body.name = "ArenaFloor"
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	add_child(floor_body)

	var floor_col := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(24.0, 1.0, 8.0)
	floor_col.shape = floor_shape
	floor_col.position = Vector3(0.0, -0.5, 0.0)
	floor_body.add_child(floor_col)

	var floor_mesh := _add_box(floor_body, Vector3(22.0, 1.0, 7.2), Vector3(0.0, -0.5, 0.0), mat_stone)
	floor_mesh.receive_shadows = true

	# Undakan batu candi di tepi depan & belakang
	_add_box(self, Vector3(24.0, 0.7, 9.2), Vector3(0.0, -0.85, 0.0), mat_stone_dark)

	# Garis arena emas (fighting strip) agar jarak mudah dibaca pemain
	_add_box(self, Vector3(18.2, 0.03, 0.24), Vector3(0.0, 0.015, 1.45), mat_gold_inlay)
	_add_box(self, Vector3(18.2, 0.03, 0.24), Vector3(0.0, 0.015, -1.45), mat_gold_inlay)
	_add_box(self, Vector3(0.18, 0.03, 2.9), Vector3(0.0, 0.015, 0.0), mat_gold_inlay)


func _build_temple_backdrop() -> void:
	var mat_andesite := _make_mat(Color(0.24, 0.20, 0.22, 1.0), 0.88, 0.05)
	var mat_moss := _make_mat(Color(0.18, 0.30, 0.20, 1.0), 0.92, 0.0)
	var mat_ember := _make_mat(Color(1.0, 0.48, 0.14, 1.0), 0.3, 0.0, Color(1.0, 0.42, 0.10, 1.0))

	var backdrop := Node3D.new()
	backdrop.name = "CandiBackdrop"
	add_child(backdrop)

	# Gerbang Candi Bentar (belah dua khas Nusantara) di latar belakang tengah
	for side in [-1.0, 1.0]:
		var gate_x: float = side * 3.1
		for tier in range(5):
			var w: float = 2.4 - float(tier) * 0.34
			var h: float = 1.15
			var y: float = 0.55 + float(tier) * 1.12
			var shift_x: float = side * float(tier) * 0.14
			_add_box(backdrop, Vector3(w, h, 1.8 - float(tier) * 0.18), Vector3(gate_x + shift_x, y, -6.4), mat_andesite)

	# Pilar batu + anglo api di kiri dan kanan arena
	for px in [-9.2, -5.8, 5.8, 9.2]:
		_add_box(backdrop, Vector3(1.1, 3.6, 1.1), Vector3(px, 1.8, -3.6), mat_andesite)
		_add_box(backdrop, Vector3(1.35, 0.35, 1.35), Vector3(px, 3.7, -3.6), mat_moss)
		# Api anglo (tanpa OmniLight tambahan agar hemat GPU Android)
		_add_box(backdrop, Vector3(0.45, 0.55, 0.45), Vector3(px, 4.1, -3.6), mat_ember)

	# Siluet candi utama di kejauhan (tengah belakang)
	for tier in range(4):
		var s: float = 6.5 - float(tier) * 1.35
		_add_box(backdrop, Vector3(s, 1.8, s * 0.7), Vector3(0.0, 0.9 + float(tier) * 1.75, -13.5), mat_andesite)


func _build_sunset_embers() -> void:
	# Partikel bara/debu senja yang sangat ringan (18 partikel saja)
	var particles := GPUParticles3D.new()
	particles.name = "SunsetEmbers"
	particles.amount = 18
	particles.lifetime = 4.5
	particles.position = Vector3(0.0, 2.0, -2.0)

	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(9.5, 2.2, 2.5)
	pmat.direction = Vector3(0.2, 1.0, 0.0)
	pmat.initial_velocity_min = 0.35
	pmat.initial_velocity_max = 0.85
	pmat.gravity = Vector3(0.0, 0.12, 0.0)
	pmat.scale_min = 0.05
	pmat.scale_max = 0.11
	particles.process_material = pmat

	var quad := BoxMesh.new()
	quad.size = Vector3(0.08, 0.08, 0.08)
	var emat := _make_mat(Color(1.0, 0.68, 0.28, 1.0), 0.2, 0.0, Color(1.0, 0.55, 0.18, 1.0))
	quad.material = emat
	particles.draw_pass_1 = quad
	add_child(particles)


func _add_box(parent: Node, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _make_mat(albedo: Color, rough: float, metal: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = rough
	mat.metallic = metal
	if emission != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = 2.0
	return mat
