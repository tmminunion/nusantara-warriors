class_name AdventureLevelBuilder
extends Node3D
## Membangun 3 Stage 2.5D Platformer ala Super Mario bertema "Kerajaan Entah Berantah di Kayangan":
## Stage 1: WORLD 1-1 TAMAN AWAN KAYANGAN (cerah biru-emas, pilar marmer, awan melayang)
## Stage 2: WORLD 1-2 JEMBATAN PELANGI SENJA (kayangan senja persik-ungu, menara kastil awan)
## Stage 3: WORLD 1-3 ISTANA MAHKOTA KAYANGAN (istana bintang & kubah emas kayangan)
## Dirancang ramah, santai, dan menyenangkan: pulau lebar, celah aman, musuh pelan, banyak power-up!

signal coin_collected(amount: int)
signal enemy_defeated(points: int, pos: Vector3)
signal mystery_bonked(reward_type: String, pos: Vector3)
signal flag_reached(is_checkpoint: bool, pos: Vector3)

const STAGE_NAMES: Array[String] = [
	"WORLD 1-1: TAMAN AWAN KAYANGAN",
	"WORLD 1-2: JEMBATAN PELANGI SENJA",
	"WORLD 1-3: ISTANA MAHKOTA KAYANGAN"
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

	_build_sky_kingdom_backdrop(current_stage_index)
	return STAGE_NAMES[current_stage_index]


func _build_environment(stage_idx: int) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var smat := ProceduralSkyMaterial.new()

	if stage_idx == 0:
		# Langit Kayangan Pagi Cerah Berkilau Emas
		smat.sky_top_color = Color(0.20, 0.56, 0.98, 1.0)
		smat.sky_horizon_color = Color(0.76, 0.92, 1.0, 1.0)
		smat.ground_horizon_color = Color(0.86, 0.93, 1.0, 1.0)
		smat.ground_bottom_color = Color(0.68, 0.84, 0.98, 1.0)
		env.ambient_light_color = Color(0.92, 0.96, 1.0, 1.0)
		env.fog_light_color = Color(0.82, 0.92, 1.0, 1.0)
	elif stage_idx == 1:
		# Langit Kayangan Senja Pastel Ungu-Persik-Emas
		smat.sky_top_color = Color(0.32, 0.22, 0.58, 1.0)
		smat.sky_horizon_color = Color(1.0, 0.72, 0.56, 1.0)
		smat.ground_horizon_color = Color(0.92, 0.64, 0.62, 1.0)
		smat.ground_bottom_color = Color(0.56, 0.36, 0.56, 1.0)
		env.ambient_light_color = Color(1.0, 0.88, 0.80, 1.0)
		env.fog_light_color = Color(0.96, 0.74, 0.66, 1.0)
	else:
		# Langit Istana Mahkota Kayangan (Indigo Berbintang & Cahaya Emas)
		smat.sky_top_color = Color(0.12, 0.16, 0.42, 1.0)
		smat.sky_horizon_color = Color(0.42, 0.52, 0.88, 1.0)
		smat.ground_horizon_color = Color(0.30, 0.40, 0.72, 1.0)
		smat.ground_bottom_color = Color(0.18, 0.24, 0.52, 1.0)
		env.ambient_light_color = Color(0.86, 0.90, 1.0, 1.0)
		env.fog_light_color = Color(0.46, 0.56, 0.88, 1.0)

	sky.sky_material = smat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.78
	env.fog_enabled = true
	env.fog_density = 0.005

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.4
	sun.light_color = Color(1.0, 0.97, 0.88) if stage_idx != 1 else Color(1.0, 0.84, 0.68)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.rotation_degrees = Vector3(-34.0, 26.0, 0.0)
	add_child(sun)


func _build_stage_1() -> void:
	spawn_point = Vector3(0.0, 1.8, 0.0)
	var mat_turf := SkyKingdomTextures.get_sky_turf(0)
	var mat_marble := SkyKingdomTextures.get_marble_wall(0)
	var mat_pillar := SkyKingdomTextures.get_pillar_marble()
	var mat_gold := SkyKingdomTextures.get_gold_ornament()

	# Pulau-pulau melayang lebar dengan celah sempit (2.5 - 3.0 unit, mudah dilompati!)
	_add_sky_island(8.0, 22.0, 0.0, mat_turf, mat_marble, mat_gold)    # -3.0 .. 19.0
	_add_sky_island(31.5, 20.0, 0.0, mat_turf, mat_marble, mat_gold)   # 21.5 .. 41.5
	_add_sky_island(54.5, 20.0, 0.4, mat_turf, mat_marble, mat_gold)   # 44.5 .. 64.5
	_add_sky_island(84.5, 22.0, 0.0, mat_turf, mat_marble, mat_gold)   # 73.5 .. 95.5

	# Pilar marmer rendah untuk loncat santai & platform marmer lebar
	_add_royal_pillar(12.5, 0.0, 1.7, mat_pillar, mat_gold)
	_add_royal_pillar(34.5, 0.0, 2.0, mat_pillar, mat_gold)
	_add_platform(26.5, 2.5, 4.8, mat_marble, mat_gold)
	_add_platform(54.0, 2.9, 5.2, mat_marble, mat_gold)

	# Jembatan kristal pelan menyeberangi celah antara pulau 3 & pulau 4
	_add_moving_platform(Vector3(67.2, 0.6, 0.0), Vector3(3.6, 0.0, 0.0), 0.85, Vector3(4.4, 0.58, 2.4))

	# Peti Harta Kerajaan ('?') penuh bonus (Shield & Heart sejak awal!)
	_add_mystery(Vector3(5.5, 3.3, 0.0), "coin")
	_add_mystery(Vector3(7.2, 3.3, 0.0), "shield")
	_add_mystery(Vector3(26.5, 5.6, 0.0), "coin")
	_add_mystery(Vector3(49.5, 3.7, 0.0), "heart")
	_add_mystery(Vector3(78.5, 3.3, 0.0), "shield")

	# Koin emas pemandu lompatan
	_add_coin_line(2.5, 1.3, 3, 1.3)
	_add_coin_arc(18.5, 1.4, 4, 1.1)
	_add_coin_line(25.0, 3.7, 4, 1.2)
	_add_coin_arc(41.2, 1.6, 4, 1.1)
	_add_coin_line(52.2, 4.1, 4, 1.2)
	_add_coin_arc(66.5, 2.1, 4, 1.4)
	_add_coin_line(77.0, 1.3, 4, 1.3)

	# Musuh santai & pelan (mudah diinjak atau ditembak Spark)
	_add_enemy(Vector3(16.0, 0.0, 0.0), "walker", 2.0, 1.5)
	_add_enemy(Vector3(29.0, 0.0, 0.0), "walker", 2.2, 1.6)
	_add_enemy(Vector3(56.5, 0.4, 0.0), "walker", 2.2, 1.6)
	_add_enemy(Vector3(82.0, 0.0, 0.0), "walker", 2.2, 1.7)

	# Gapura Gerbang Kerajaan di titik start & dekat finish
	_add_royal_arch(2.0, 0.0, mat_pillar, mat_gold)
	_add_royal_arch(86.0, 0.0, mat_pillar, mat_gold)

	# Tangga marmer landai menuju Tiang Bendera Finish
	for s in range(3):
		_add_platform(87.5 + float(s) * 1.5, 0.6 + float(s) * 0.7, 1.6, mat_marble, mat_gold)

	_add_flag(Vector3(47.0, 0.4, 0.0), true)
	_add_flag(Vector3(93.0, 0.0, 0.0), false)


func _build_stage_2() -> void:
	spawn_point = Vector3(0.0, 1.8, 0.0)
	var mat_turf := SkyKingdomTextures.get_sky_turf(1)
	var mat_marble := SkyKingdomTextures.get_marble_wall(1)
	var mat_pillar := SkyKingdomTextures.get_pillar_marble()
	var mat_gold := SkyKingdomTextures.get_gold_ornament()

	# Pulau senja kayangan lebar + jembatan kristal pelan
	_add_sky_island(7.0, 20.0, 0.0, mat_turf, mat_marble, mat_gold)    # -3.0 .. 17.0
	_add_sky_island(31.0, 18.0, 0.5, mat_turf, mat_marble, mat_gold)   # 22.0 .. 40.0
	_add_sky_island(56.0, 20.0, 0.4, mat_turf, mat_marble, mat_gold)   # 46.0 .. 66.0
	_add_sky_island(84.0, 22.0, 0.0, mat_turf, mat_marble, mat_gold)   # 73.0 .. 95.0

	_add_moving_platform(Vector3(18.5, 0.5, 0.0), Vector3(2.2, 0.5, 0.0), 0.90, Vector3(4.2, 0.58, 2.4))
	_add_moving_platform(Vector3(41.8, 0.7, 0.0), Vector3(2.6, 0.0, 0.0), 0.95, Vector3(4.2, 0.58, 2.4))
	_add_moving_platform(Vector3(67.8, 0.6, 0.0), Vector3(3.2, 0.0, 0.0), 0.92, Vector3(4.4, 0.58, 2.4))

	_add_platform(31.0, 3.2, 5.0, mat_marble, mat_gold)
	_add_platform(56.0, 3.1, 5.2, mat_marble, mat_gold)
	_add_royal_pillar(12.0, 0.0, 1.8, mat_pillar, mat_gold)
	_add_royal_pillar(79.0, 0.0, 1.9, mat_pillar, mat_gold)

	_add_mystery(Vector3(6.0, 3.3, 0.0), "shield")
	_add_mystery(Vector3(31.0, 6.2, 0.0), "coin")
	_add_mystery(Vector3(52.0, 3.7, 0.0), "heart")
	_add_mystery(Vector3(76.5, 3.3, 0.0), "shield")

	_add_coin_arc(18.0, 2.0, 4, 1.2)
	_add_coin_line(29.2, 4.4, 4, 1.2)
	_add_coin_arc(41.5, 2.2, 4, 1.2)
	_add_coin_line(54.2, 4.3, 4, 1.2)
	_add_coin_arc(67.8, 2.2, 4, 1.3)

	_add_enemy(Vector3(31.0, 0.5, 0.0), "walker", 2.2, 1.7)
	_add_enemy(Vector3(43.0, 3.6, 0.0), "flyer", 2.0, 1.7)
	_add_enemy(Vector3(58.0, 0.4, 0.0), "walker", 2.4, 1.8)
	_add_enemy(Vector3(83.5, 0.0, 0.0), "walker", 2.2, 1.8)

	_add_royal_arch(2.0, 0.0, mat_pillar, mat_gold)
	_add_royal_arch(87.0, 0.0, mat_pillar, mat_gold)

	_add_flag(Vector3(49.0, 0.4, 0.0), true)
	_add_flag(Vector3(92.5, 0.0, 0.0), false)


func _build_stage_3() -> void:
	spawn_point = Vector3(0.0, 1.8, 0.0)
	var mat_turf := SkyKingdomTextures.get_sky_turf(2)
	var mat_marble := SkyKingdomTextures.get_marble_wall(2)
	var mat_pillar := SkyKingdomTextures.get_pillar_marble()
	var mat_gold := SkyKingdomTextures.get_gold_ornament()

	# Istana Mahkota Kayangan: pulau marmer megah & jembatan cahaya ramah
	_add_sky_island(7.0, 20.0, 0.0, mat_turf, mat_marble, mat_gold)    # -3.0 .. 17.0
	_add_sky_island(31.5, 18.0, 0.6, mat_turf, mat_marble, mat_gold)   # 22.5 .. 40.5
	_add_sky_island(56.5, 18.0, 0.8, mat_turf, mat_marble, mat_gold)   # 47.5 .. 65.5
	_add_sky_island(84.0, 22.0, 0.4, mat_turf, mat_marble, mat_gold)   # 73.0 .. 95.0

	_add_moving_platform(Vector3(18.5, 0.6, 0.0), Vector3(2.4, 0.5, 0.0), 0.95, Vector3(4.2, 0.58, 2.4))
	_add_moving_platform(Vector3(42.2, 0.9, 0.0), Vector3(3.2, 0.4, 0.0), 1.00, Vector3(4.2, 0.58, 2.4))
	_add_moving_platform(Vector3(67.2, 1.0, 0.0), Vector3(3.6, -0.4, 0.0), 0.98, Vector3(4.4, 0.58, 2.4))

	_add_platform(31.5, 3.4, 5.0, mat_marble, mat_gold)
	_add_platform(56.5, 3.6, 5.0, mat_marble, mat_gold)
	_add_royal_pillar(13.0, 0.0, 2.0, mat_pillar, mat_gold)
	_add_royal_pillar(78.0, 0.4, 2.0, mat_pillar, mat_gold)

	_add_mystery(Vector3(6.0, 3.3, 0.0), "shield")
	_add_mystery(Vector3(31.5, 6.4, 0.0), "coin")
	_add_mystery(Vector3(51.5, 4.1, 0.0), "heart")
	_add_mystery(Vector3(76.0, 3.7, 0.0), "shield")

	_add_coin_arc(18.2, 2.1, 4, 1.2)
	_add_coin_line(29.8, 4.6, 4, 1.2)
	_add_coin_arc(42.5, 2.4, 4, 1.3)
	_add_coin_line(54.8, 4.8, 4, 1.2)
	_add_coin_arc(67.5, 2.4, 4, 1.3)

	_add_enemy(Vector3(31.5, 0.6, 0.0), "walker", 2.2, 1.8)
	_add_enemy(Vector3(44.0, 3.8, 0.0), "flyer", 2.2, 1.8)
	_add_enemy(Vector3(58.0, 0.8, 0.0), "walker", 2.2, 1.9)
	_add_enemy(Vector3(69.5, 4.0, 0.0), "flyer", 2.0, 1.8)
	_add_enemy(Vector3(83.0, 0.4, 0.0), "walker", 2.2, 1.9)

	_add_royal_arch(2.0, 0.0, mat_pillar, mat_gold)
	_add_royal_arch(87.5, 0.4, mat_pillar, mat_gold)

	_add_flag(Vector3(50.0, 0.8, 0.0), true)
	_add_flag(Vector3(92.5, 0.4, 0.0), false)


func _build_sky_kingdom_backdrop(stage_idx: int) -> void:
	var mat_cloud := SkyKingdomTextures.get_cloud_puff(stage_idx)
	var mat_marble := SkyKingdomTextures.get_marble_wall(stage_idx)
	var mat_gold := SkyKingdomTextures.get_gold_ornament()
	var mat_pillar := SkyKingdomTextures.get_pillar_marble()

	# Lautan awan lembut di bawah pulau kayangan
	for cx in range(-8, 112, 12):
		var cy: float = -4.2 + sin(float(cx) * 0.25) * 0.8
		_add_cloud_cluster(Vector3(float(cx), cy, -5.5), 1.45, mat_cloud)

	# Awan melayang di langit tinggi
	for cx in [6.0, 24.0, 44.0, 66.0, 88.0, 106.0]:
		_add_cloud_cluster(Vector3(cx, 9.5 + fmod(cx, 2.8), -11.0), 1.25, mat_cloud)

	# Kastil & menara Kerajaan Entah Berantah di pulau awan latar belakang
	for kx in [14.0, 46.0, 82.0]:
		_add_distant_sky_palace(Vector3(kx, 2.4 + fmod(kx, 2.5), -14.5), mat_marble, mat_pillar, mat_gold, mat_cloud)


func _add_sky_island(center_x: float, width: float, top_y: float, top_mat: Material, body_mat: Material, gold_mat: Material) -> void:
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

	# Badan marmer istana kayangan
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(width, 3.4, 3.0)
	body.mesh = bm
	body.position = Vector3(0.0, -0.3, 0.0)
	body.material_override = body_mat
	sb.add_child(body)

	# Lis emas dekoratif mengelilingi bibir pulau
	var trim := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(width + 0.24, 0.22, 3.26)
	trim.mesh = tm
	trim.position = Vector3(0.0, 1.42, 0.0)
	trim.material_override = gold_mat
	sb.add_child(trim)

	# Permadani rumput/lumut kayangan di atas pulau
	var cap := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(width + 0.14, 0.46, 3.16)
	cap.mesh = cm
	cap.position = Vector3(0.0, 1.77, 0.0)
	cap.material_override = top_mat
	sb.add_child(cap)


func _add_platform(center_x: float, top_y: float, width: float, mat: Material, gold_mat: Material) -> void:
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
	bm.size = Vector3(width, 0.62, 2.2)
	mi.mesh = bm
	mi.material_override = mat
	sb.add_child(mi)

	var trim := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(width + 0.16, 0.14, 2.34)
	trim.mesh = tm
	trim.position = Vector3(0.0, 0.28, 0.0)
	trim.material_override = gold_mat
	sb.add_child(trim)


func _add_royal_pillar(x: float, base_y: float, height: float, pillar_mat: Material, gold_mat: Material) -> void:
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
	cm.top_radius = 0.62
	cm.bottom_radius = 0.66
	cm.height = height
	shaft.mesh = cm
	shaft.material_override = pillar_mat
	sb.add_child(shaft)

	var cap := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(1.58, 0.30, 1.58)
	cap.mesh = rm
	cap.position = Vector3(0.0, height * 0.5 - 0.15, 0.0)
	cap.material_override = gold_mat
	sb.add_child(cap)


func _add_royal_arch(x: float, base_y: float, pillar_mat: Material, gold_mat: Material) -> void:
	# Gapura hiasan Kerajaan Kayangan di belakang lintasan (z = -2.2, tidak menghalangi)
	for sx in [-2.0, 2.0]:
		var col_mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.32
		cm.bottom_radius = 0.36
		cm.height = 4.6
		col_mi.mesh = cm
		col_mi.position = Vector3(x + sx, base_y + 2.3, -2.2)
		col_mi.material_override = pillar_mat
		add_child(col_mi)

	var lintel := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(5.2, 0.65, 0.9)
	lintel.mesh = lm
	lintel.position = Vector3(x, base_y + 4.85, -2.2)
	lintel.material_override = gold_mat
	add_child(lintel)

	var crown := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 0.9
	dm.height = 1.4
	crown.mesh = dm
	crown.position = Vector3(x, base_y + 5.5, -2.2)
	crown.material_override = gold_mat
	add_child(crown)


func _add_cloud_cluster(center: Vector3, sc: float, mat_cloud: Material) -> void:
	var offsets: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.0),
		Vector3(-1.4, -0.25, 0.2),
		Vector3(1.5, -0.20, -0.1),
		Vector3(0.3, 0.45, -0.2)
	]
	var radii: Array[float] = [1.35, 1.05, 1.12, 0.98]
	for i in range(offsets.size()):
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = radii[i] * sc
		sm.height = radii[i] * 1.35 * sc
		sm.radial_segments = 10
		sm.rings = 6
		mi.mesh = sm
		mi.position = center + offsets[i] * sc
		mi.material_override = mat_cloud
		add_child(mi)


func _add_distant_sky_palace(base_pos: Vector3, mat_marble: Material, mat_pillar: Material, mat_gold: Material, mat_cloud: Material) -> void:
	# Pulau awan pengangkat istana
	_add_cloud_cluster(base_pos + Vector3(0.0, -1.5, 0.0), 1.9, mat_cloud)

	# Badan utama istana kayangan
	_add_decor_box(Vector3(6.2, 3.6, 3.0), base_pos + Vector3(0.0, 0.8, 0.0), mat_marble)
	# Kubah emas utama di tengah
	var dome := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 2.0
	dm.height = 3.2
	dm.radial_segments = 12
	dm.rings = 6
	dome.mesh = dm
	dome.position = base_pos + Vector3(0.0, 3.4, 0.0)
	dome.material_override = mat_gold
	add_child(dome)

	# Menara kembar kiri & kanan dengan puncak kerucut emas
	for sx in [-3.4, 3.4]:
		var tower := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.72
		tm.bottom_radius = 0.82
		tm.height = 5.4
		tower.mesh = tm
		tower.position = base_pos + Vector3(sx, 1.8, 0.2)
		tower.material_override = mat_pillar
		add_child(tower)

		var spire := MeshInstance3D.new()
		var sm := CylinderMesh.new()
		sm.top_radius = 0.05
		sm.bottom_radius = 0.95
		sm.height = 2.0
		spire.mesh = sm
		spire.position = base_pos + Vector3(sx, 5.4, 0.2)
		spire.material_override = mat_gold
		add_child(spire)


func _add_moving_platform(start_pos: Vector3, offset: Vector3, spd: float, sz: Vector3 = Vector3(4.2, 0.58, 2.4)) -> void:
	var mp := MovingPlatform.new()
	mp.position = start_pos
	mp.move_offset = offset
	mp.speed = spd
	mp.platform_size = sz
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
		var arc_y: float = sin(frac * PI) * 1.7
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
