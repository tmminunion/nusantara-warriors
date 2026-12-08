class_name AdventureLevelBuilder
extends Node3D
## Membangun 3 Stage 2.5D Platformer ala Super Mario untuk Petualangan The Cup Tip:
## Stage 1: WORLD 1-1 PULAU TEMBAGA (cerah tropis)
## Stage 2: WORLD 1-2 PABRIK SENJA (industrial matahari terbenam)
## Stage 3: WORLD 1-3 BENTENG BARA (benteng vulkanik & lava)

signal coin_collected(amount: int)
signal enemy_defeated(points: int, pos: Vector3)
signal mystery_bonked(reward_type: String, pos: Vector3)
signal flag_reached(is_checkpoint: bool, pos: Vector3)

const STAGE_NAMES: Array[String] = [
	"WORLD 1-1: PULAU TEMBAGA",
	"WORLD 1-2: PABRIK SENJA",
	"WORLD 1-3: BENTENG BARA"
]

var current_stage_index: int = 0
var spawn_point: Vector3 = Vector3(0.0, 2.0, 0.0)


func build_stage(stage_idx: int) -> String:
	current_stage_index = clampi(stage_idx, 0, 2)
	for child in get_children():
		child.queue_free()

	_build_environment(current_stage_index)
	match current_stage_index:
		0:
			_build_stage_1()
		1:
			_build_stage_2()
		_:
			_build_stage_3()

	return STAGE_NAMES[current_stage_index]


func _build_environment(stage_idx: int) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var smat := ProceduralSkyMaterial.new()

	if stage_idx == 0:
		smat.sky_top_color = Color(0.16, 0.56, 0.96, 1.0)
		smat.sky_horizon_color = Color(0.66, 0.88, 1.0, 1.0)
		smat.ground_horizon_color = Color(0.28, 0.62, 0.88, 1.0)
		env.ambient_light_color = Color(0.85, 0.92, 1.0, 1.0)
		env.fog_light_color = Color(0.72, 0.88, 1.0, 1.0)
	elif stage_idx == 1:
		smat.sky_top_color = Color(0.18, 0.12, 0.34, 1.0)
		smat.sky_horizon_color = Color(0.96, 0.48, 0.22, 1.0)
		smat.ground_horizon_color = Color(0.45, 0.22, 0.18, 1.0)
		env.ambient_light_color = Color(1.0, 0.78, 0.58, 1.0)
		env.fog_light_color = Color(0.82, 0.44, 0.26, 1.0)
	else:
		smat.sky_top_color = Color(0.10, 0.04, 0.12, 1.0)
		smat.sky_horizon_color = Color(0.84, 0.24, 0.10, 1.0)
		smat.ground_horizon_color = Color(0.50, 0.12, 0.06, 1.0)
		env.ambient_light_color = Color(1.0, 0.60, 0.44, 1.0)
		env.fog_light_color = Color(0.55, 0.16, 0.10, 1.0)

	sky.sky_material = smat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.65
	env.fog_enabled = true
	env.fog_density = 0.008

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.45
	sun.light_color = Color(1.0, 0.96, 0.88) if stage_idx == 0 else Color(1.0, 0.74, 0.48)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.rotation_degrees = Vector3(-36.0, 28.0, 0.0)
	add_child(sun)


func _build_stage_1() -> void:
	spawn_point = Vector3(0.0, 1.8, 0.0)
	var mat_grass := _make_mat(Color(0.22, 0.74, 0.30, 1.0), 0.82, 0.0)
	var mat_earth := _make_mat(Color(0.50, 0.32, 0.18, 1.0), 0.90, 0.0)
	var mat_pipe := _make_mat(Color(0.14, 0.76, 0.42, 1.0), 0.32, 0.35)
	var mat_cloud := _make_mat(Color(0.96, 0.98, 1.0, 1.0), 0.95, 0.0)

	# Segmen tanah awal + bukit + celah jurang ala World 1-1 Mario
	_add_ground(6.0, 18.0, 0.0, mat_grass, mat_earth)
	_add_ground(24.0, 14.0, 0.0, mat_grass, mat_earth)
	_add_ground(44.0, 14.0, 0.5, mat_grass, mat_earth)
	_add_ground(68.0, 16.0, 0.0, mat_grass, mat_earth)
	_add_ground(92.0, 20.0, 0.0, mat_grass, mat_earth)

	# Pipa hijau industrial + platform melayang
	_add_pipe(11.0, 0.0, 2.2, mat_pipe)
	_add_pipe(29.0, 0.0, 2.8, mat_pipe)
	_add_platform(18.5, 2.8, 3.6, mat_earth)
	_add_platform(36.0, 2.4, 3.4, mat_earth)
	_add_platform(56.0, 3.2, 3.6, mat_earth)

	# Platform bergerak menyeberangi jurang besar
	_add_moving_platform(Vector3(52.5, 1.2, 0.0), Vector3(6.5, 0.0, 0.0), 1.45)
	_add_moving_platform(Vector3(77.5, 1.5, 0.0), Vector3(5.0, 1.8, 0.0), 1.35)

	# Peti '?' Mystery Blocks
	_add_mystery(Vector3(6.0, 3.3, 0.0), "coin")
	_add_mystery(Vector3(7.5, 3.3, 0.0), "shield")
	_add_mystery(Vector3(24.0, 3.5, 0.0), "coin")
	_add_mystery(Vector3(44.0, 4.0, 0.0), "heart")
	_add_mystery(Vector3(68.0, 3.5, 0.0), "coin")

	# Deretan koin emas di lintasan lompatan
	_add_coin_arc(14.5, 1.6, 4, 1.4)
	_add_coin_line(17.2, 4.0, 3, 1.3)
	_add_coin_arc(33.0, 2.2, 5, 1.4)
	_add_coin_line(42.0, 2.2, 4, 1.4)
	_add_coin_arc(62.0, 2.6, 4, 1.5)
	_add_coin_line(70.0, 1.8, 4, 1.4)

	# Musuh Slag-Bot & Weld-Drone
	_add_enemy(Vector3(8.5, 0.0, 0.0), "walker", 2.5, 2.2)
	_add_enemy(Vector3(23.5, 0.0, 0.0), "walker", 3.2, 2.5)
	_add_enemy(Vector3(44.5, 0.5, 0.0), "walker", 3.4, 2.6)
	_add_enemy(Vector3(56.0, 5.0, 0.0), "flyer", 3.0, 2.4)
	_add_enemy(Vector3(69.0, 0.0, 0.0), "walker", 3.6, 2.8)
	_add_enemy(Vector3(87.0, 0.0, 0.0), "walker", 2.8, 2.6)

	# Tangga balok menuju tiang bendera finish (ikonik Mario!)
	for s in range(4):
		_add_platform(90.0 + float(s) * 1.4, 0.6 + float(s) * 0.9, 1.4, mat_earth)

	# Checkpoint tengah & Tiang Bendera Finish
	_add_flag(Vector3(48.0, 0.5, 0.0), true)
	_add_flag(Vector3(98.5, 0.0, 0.0), false)

	# Awan latar belakang ringan
	for cx in [8.0, 26.0, 48.0, 72.0, 94.0]:
		_add_decor_box(Vector3(5.2, 1.3, 1.8), Vector3(cx, 9.2 + fmod(cx, 3.0), -8.5), mat_cloud)


func _build_stage_2() -> void:
	spawn_point = Vector3(0.0, 1.8, 0.0)
	var mat_steel := _make_mat(Color(0.32, 0.36, 0.44, 1.0), 0.48, 0.65)
	var mat_copper := _make_mat(Color(0.84, 0.46, 0.20, 1.0), 0.35, 0.72)

	_add_ground(5.0, 15.0, 0.0, mat_copper, mat_steel)
	_add_ground(24.0, 12.0, 1.0, mat_copper, mat_steel)
	_add_ground(46.0, 14.0, 0.5, mat_copper, mat_steel)
	_add_ground(72.0, 14.0, 1.5, mat_copper, mat_steel)
	_add_ground(96.0, 18.0, 0.0, mat_copper, mat_steel)

	_add_moving_platform(Vector3(14.5, 0.8, 0.0), Vector3(4.5, 1.4, 0.0), 1.6)
	_add_moving_platform(Vector3(32.5, 1.6, 0.0), Vector3(6.5, 0.0, 0.0), 1.75)
	_add_moving_platform(Vector3(56.0, 1.2, 0.0), Vector3(7.5, 1.2, 0.0), 1.85)
	_add_moving_platform(Vector3(81.5, 2.0, 0.0), Vector3(5.5, -1.2, 0.0), 1.70)

	_add_platform(24.0, 4.4, 4.2, mat_steel)
	_add_platform(46.0, 4.2, 4.4, mat_steel)
	_add_platform(72.0, 5.2, 4.2, mat_steel)

	_add_mystery(Vector3(7.0, 3.4, 0.0), "shield")
	_add_mystery(Vector3(24.0, 7.6, 0.0), "coin")
	_add_mystery(Vector3(46.0, 3.8, 0.0), "heart")
	_add_mystery(Vector3(72.0, 4.8, 0.0), "coin")

	_add_coin_line(22.2, 5.6, 4, 1.2)
	_add_coin_arc(36.0, 3.2, 5, 1.4)
	_add_coin_line(44.2, 5.4, 4, 1.2)
	_add_coin_arc(60.0, 3.4, 5, 1.5)
	_add_coin_line(70.2, 6.4, 4, 1.2)

	_add_enemy(Vector3(24.0, 1.0, 0.0), "walker", 3.2, 3.0)
	_add_enemy(Vector3(36.0, 4.5, 0.0), "flyer", 3.5, 2.8)
	_add_enemy(Vector3(46.0, 0.5, 0.0), "walker", 3.6, 3.1)
	_add_enemy(Vector3(60.0, 4.8, 0.0), "flyer", 4.0, 3.0)
	_add_enemy(Vector3(72.0, 1.5, 0.0), "walker", 3.4, 3.2)
	_add_enemy(Vector3(93.0, 0.0, 0.0), "walker", 3.0, 3.0)

	_add_flag(Vector3(50.0, 0.5, 0.0), true)
	_add_flag(Vector3(101.0, 0.0, 0.0), false)


func _build_stage_3() -> void:
	spawn_point = Vector3(0.0, 1.8, 0.0)
	var mat_basalt := _make_mat(Color(0.20, 0.16, 0.20, 1.0), 0.88, 0.12)
	var mat_trim := _make_mat(Color(0.92, 0.36, 0.12, 1.0), 0.40, 0.45, Color(0.85, 0.26, 0.06, 1.0))
	var mat_lava := _make_mat(Color(1.0, 0.34, 0.06, 1.0), 0.2, 0.0, Color(1.0, 0.30, 0.04, 1.0))

	# Danau lava menyala di bawah arena (dekorasi visual; jatuh di y < -8 memicu damage)
	_add_decor_box(Vector3(140.0, 0.5, 16.0), Vector3(54.0, -4.6, 0.0), mat_lava)

	_add_ground(5.0, 14.0, 0.0, mat_trim, mat_basalt)
	_add_ground(24.0, 11.0, 1.2, mat_trim, mat_basalt)
	_add_ground(46.0, 12.0, 1.0, mat_trim, mat_basalt)
	_add_ground(70.0, 12.0, 1.8, mat_trim, mat_basalt)
	_add_ground(96.0, 18.0, 0.5, mat_trim, mat_basalt)

	_add_moving_platform(Vector3(14.0, 1.0, 0.0), Vector3(5.0, 1.6, 0.0), 1.9)
	_add_moving_platform(Vector3(32.0, 1.6, 0.0), Vector3(7.0, 0.0, 0.0), 2.0)
	_add_moving_platform(Vector3(54.5, 1.4, 0.0), Vector3(8.0, 1.6, 0.0), 2.1)
	_add_moving_platform(Vector3(79.0, 2.2, 0.0), Vector3(7.5, -1.0, 0.0), 2.0)

	_add_mystery(Vector3(6.5, 3.4, 0.0), "shield")
	_add_mystery(Vector3(24.0, 4.6, 0.0), "coin")
	_add_mystery(Vector3(46.0, 4.4, 0.0), "heart")
	_add_mystery(Vector3(70.0, 5.2, 0.0), "shield")

	_add_coin_arc(16.0, 3.2, 4, 1.4)
	_add_coin_arc(35.0, 3.6, 5, 1.4)
	_add_coin_arc(58.0, 3.8, 5, 1.5)
	_add_coin_arc(82.0, 3.6, 5, 1.4)

	_add_enemy(Vector3(24.0, 1.2, 0.0), "walker", 3.0, 3.3)
	_add_enemy(Vector3(35.0, 4.6, 0.0), "flyer", 3.8, 3.2)
	_add_enemy(Vector3(46.0, 1.0, 0.0), "walker", 3.5, 3.4)
	_add_enemy(Vector3(58.0, 5.0, 0.0), "flyer", 4.2, 3.4)
	_add_enemy(Vector3(70.0, 1.8, 0.0), "walker", 3.4, 3.5)
	_add_enemy(Vector3(82.0, 4.6, 0.0), "flyer", 4.0, 3.4)
	_add_enemy(Vector3(93.0, 0.5, 0.0), "walker", 3.2, 3.4)

	_add_flag(Vector3(49.5, 1.0, 0.0), true)
	_add_flag(Vector3(101.5, 0.5, 0.0), false)


func _add_ground(center_x: float, width: float, top_y: float, top_mat: Material, body_mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.position = Vector3(center_x, top_y - 2.0, 0.0)
	add_child(sb)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width, 4.0, 3.2)
	col.shape = box
	sb.add_child(col)

	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(width, 3.5, 3.0)
	body.mesh = bm
	body.position = Vector3(0.0, -0.25, 0.0)
	body.material_override = body_mat
	sb.add_child(body)

	var cap := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(width + 0.14, 0.52, 3.16)
	cap.mesh = cm
	cap.position = Vector3(0.0, 1.74, 0.0)
	cap.material_override = top_mat
	sb.add_child(cap)


func _add_platform(center_x: float, top_y: float, width: float, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.position = Vector3(center_x, top_y - 0.35, 0.0)
	add_child(sb)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width, 0.70, 2.4)
	col.shape = box
	sb.add_child(col)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(width, 0.70, 2.2)
	mi.mesh = bm
	mi.material_override = mat
	sb.add_child(mi)


func _add_pipe(x: float, base_y: float, height: float, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.position = Vector3(x, base_y + height * 0.5, 0.0)
	add_child(sb)

	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.5, height, 2.0)
	col.shape = box
	sb.add_child(col)

	var shaft := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.68
	cm.bottom_radius = 0.68
	cm.height = height
	shaft.mesh = cm
	shaft.material_override = mat
	sb.add_child(shaft)

	var rim := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.82
	rm.bottom_radius = 0.82
	rm.height = 0.38
	rim.mesh = rm
	rim.position = Vector3(0.0, height * 0.5 - 0.16, 0.0)
	rim.material_override = mat
	sb.add_child(rim)


func _add_moving_platform(start_pos: Vector3, offset: Vector3, spd: float) -> void:
	var mp := MovingPlatform.new()
	mp.position = start_pos
	mp.move_offset = offset
	mp.speed = spd
	add_child(mp)


func _add_mystery(pos: Vector3, reward: String) -> void:
	var mb := MysteryBlock.new()
	mb.position = pos
	mb.reward_type = reward
	mb.block_bonked.connect(func(r: String, wp: Vector3) -> void: mystery_bonked.emit(r, wp))
	add_child(mb)


func _add_coin_line(start_x: float, y: float, count: int, spacing: float) -> void:
	for i in range(count):
		var c := AdventureCoin.new()
		c.position = Vector3(start_x + float(i) * spacing, y, 0.0)
		c.collected.connect(func(v: int) -> void: coin_collected.emit(v))
		add_child(c)


func _add_coin_arc(start_x: float, base_y: float, count: int, spacing: float) -> void:
	for i in range(count):
		var frac: float = float(i) / maxf(1.0, float(count - 1))
		var arc_y: float = sin(frac * PI) * 1.9
		var c := AdventureCoin.new()
		c.position = Vector3(start_x + float(i) * spacing, base_y + arc_y, 0.0)
		c.collected.connect(func(v: int) -> void: coin_collected.emit(v))
		add_child(c)


func _add_enemy(pos: Vector3, kind: String, rng: float, spd: float) -> void:
	var e := AdventureEnemy.new()
	e.position = pos
	e.enemy_kind = kind
	e.patrol_range = rng
	e.move_speed = spd
	e.defeated.connect(func(pts: int, wp: Vector3) -> void: enemy_defeated.emit(pts, wp))
	add_child(e)


func _add_flag(pos: Vector3, checkpoint: bool) -> void:
	var f := GoalFlag.new()
	f.position = pos
	f.is_checkpoint = checkpoint
	f.flag_reached.connect(func(cp: bool, wp: Vector3) -> void: flag_reached.emit(cp, wp))
	add_child(f)


func _add_decor_box(sz: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	add_child(mi)


func _make_mat(col: Color, rough: float, metal: float, emis: Color = Color.BLACK) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	mat.metallic = metal
	if emis != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emis
		mat.emission_energy_multiplier = 1.6
	return mat
