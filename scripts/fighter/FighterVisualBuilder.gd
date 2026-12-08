class_name FighterVisualBuilder
extends RefCounted
## Membangun model karakter 3D pendekar Nusantara bergaya Modern PSX Remake yang anatomis,
## proporsional, dan realistis secara prosedural (dengan tekstur batik/logam ImageTexture).
## Tetap mempertahankan hierarki rig: RigRoot/Hips/{Torso/{Head,ScarfTail,ArmL,ArmR/Weapon},LegL,LegR}.

static var _cached_batik_tex: Dictionary = {}
static var _cached_metal_tex: ImageTexture


static func build_fighter_visual(model_root: Node3D, data: FighterData) -> void:
	if model_root == null or data == null:
		return

	for child in model_root.get_children():
		child.queue_free()

	var is_jati: bool = (data.fighter_id == "jati")
	var batik_tex: ImageTexture = _get_batik_texture(data.primary_color, data.accent_color, data.secondary_color)
	var metal_tex: ImageTexture = _get_brushed_metal_texture()

	var mat_cloth := _make_material(Color.WHITE, 0.80, 0.05, Color.BLACK, batik_tex)
	var mat_dark := _make_material(data.secondary_color, 0.86, 0.08)
	var mat_gold := _make_material(data.accent_color, 0.30, 0.78, Color.BLACK, metal_tex)
	var mat_skin := _make_skin_material(data.skin_color)
	var mat_hair := _make_material(Color(0.08, 0.07, 0.09, 1.0), 0.72, 0.08)
	var mat_weapon := _make_material(data.weapon_color, 0.22, 0.82, data.primary_color * 0.45, metal_tex)
	var mat_eye_white := _make_material(Color(0.95, 0.94, 0.92, 1.0), 0.3, 0.0)
	var mat_eye_iris := _make_material(
		Color(0.28, 0.95, 0.86, 1.0) if is_jati else Color(1.0, 0.62, 0.16, 1.0),
		0.15,
		0.1,
		(Color(0.20, 0.92, 0.82) if is_jati else Color(1.0, 0.50, 0.10)) * 1.4
	)

	var rig := Node3D.new()
	rig.name = "RigRoot"
	model_root.add_child(rig)

	# --- HIPS & KAIN DODOT / SARUNG NUSANTARA ---
	var hips := Node3D.new()
	hips.name = "Hips"
	hips.position = Vector3(0.0, 0.92, 0.0)
	rig.add_child(hips)

	# Pelvis anatomis (tapered cylinder)
	_add_cyl(hips, 0.145, 0.175, 0.20, Vector3(0.0, 0.02, 0.0), mat_dark, Vector3(0.88, 1.0, 1.15))

	# Sabuk Stagen + Pending Emas (ikat pinggang tradisional Nusantara)
	_add_cyl(hips, 0.172, 0.178, 0.10, Vector3(0.0, 0.10, 0.0), mat_cloth, Vector3(0.92, 1.0, 1.18))
	_add_cyl(hips, 0.182, 0.182, 0.045, Vector3(0.0, 0.10, 0.0), mat_gold, Vector3(0.93, 1.0, 1.19))
	# Gesper Pending di depan
	_add_sphere(hips, 0.062, Vector3(0.16, 0.10, 0.0), mat_gold, Vector3(0.55, 0.95, 1.35))

	# Kain Dodot / Cawat Batik menjuntai depan & belakang (siluet pendekar kuat)
	var drape_front := _add_box(hips, Vector3(0.045, 0.42, 0.22), Vector3(0.145, -0.15, 0.0), mat_cloth)
	drape_front.rotation.z = 0.16
	var drape_trim := _add_box(hips, Vector3(0.050, 0.05, 0.23), Vector3(0.175, -0.34, 0.0), mat_gold)
	drape_trim.rotation.z = 0.16

	var drape_back := _add_box(hips, Vector3(0.045, 0.44, 0.24), Vector3(-0.145, -0.16, 0.0), mat_cloth)
	drape_back.rotation.z = -0.18

	# Pelindung panggul samping (Tassets)
	for sz in [-1.0, 1.0]:
		var tasset := _add_box(hips, Vector3(0.20, 0.26, 0.05), Vector3(0.0, -0.06, sz * 0.21), mat_cloth)
		tasset.rotation.x = sz * 0.16
		var t_trim := _add_box(hips, Vector3(0.21, 0.04, 0.055), Vector3(0.0, -0.18, sz * 0.23), mat_gold)
		t_trim.rotation.x = sz * 0.16

	# --- TORSO (V-TAPER BEROTOT + ROMPI PENDEKAR) ---
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.12, 0.0)
	hips.add_child(torso)

	# Pinggang / Perut (tapered naik ke dada)
	_add_cyl(torso, 0.185, 0.142, 0.24, Vector3(0.0, 0.12, 0.0), mat_dark, Vector3(0.86, 1.0, 1.15))
	# Dada atas bidang (V-taper heroik)
	_add_cyl(torso, 0.215, 0.180, 0.28, Vector3(0.0, 0.34, 0.0), mat_cloth, Vector3(0.86, 1.0, 1.24))
	# Kontur otot dada / pelindung dada depan
	for sz in [-1.0, 1.0]:
		_add_sphere(torso, 0.105, Vector3(0.11, 0.36, sz * 0.105), mat_cloth, Vector3(0.75, 0.85, 1.05))
	# Kerah & Kalung Sungsang Emas Nusantara
	_add_torus(torso, 0.115, 0.155, Vector3(0.01, 0.47, 0.0), mat_gold, Vector3(1.0, 0.7, 1.18))
	# Selempang menyilang dada
	var baldric := _add_box(torso, Vector3(0.35, 0.075, 0.44), Vector3(0.02, 0.28, 0.0), mat_gold)
	baldric.rotation = Vector3(0.42, 0.0, -0.22)
	# Leher anatomis
	_add_cyl(torso, 0.068, 0.078, 0.13, Vector3(0.01, 0.52, 0.0), mat_skin)

	# --- SELENDANG / SYAL ANGIN DI PUNGGUNG ---
	var scarf_tail := Node3D.new()
	scarf_tail.name = "ScarfTail"
	scarf_tail.position = Vector3(-0.18, 0.44, 0.0)
	torso.add_child(scarf_tail)

	var sc1 := _add_box(scarf_tail, Vector3(0.32, 0.045, 0.18), Vector3(-0.14, -0.05, 0.0), mat_cloth)
	sc1.rotation.z = 0.32
	var sc2 := _add_box(scarf_tail, Vector3(0.34, 0.035, 0.14), Vector3(-0.40, -0.18, 0.0), mat_gold)
	sc2.rotation.z = 0.48

	# --- KEPALA & WAJAH REALISTIS + UDENG / MAHKOTA CANDI ---
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.02, 0.56, 0.0)
	torso.add_child(head)

	# Tengkorak oval + rahang tegas
	_add_sphere(head, 0.128, Vector3(0.0, 0.155, 0.0), mat_skin, Vector3(1.02, 1.14, 0.94))
	_add_cyl(head, 0.095, 0.068, 0.11, Vector3(0.028, 0.075, 0.0), mat_skin, Vector3(1.05, 1.0, 0.88))
	# Hidung & alis
	_add_box(head, Vector3(0.045, 0.052, 0.028), Vector3(0.122, 0.132, 0.0), mat_skin)
	_add_box(head, Vector3(0.032, 0.020, 0.145), Vector3(0.112, 0.176, 0.0), mat_hair)
	# Sepasang mata ekspresif (sklera + iris bercahaya)
	for sz in [-1.0, 1.0]:
		_add_sphere(head, 0.022, Vector3(0.112, 0.155, sz * 0.044), mat_eye_white, Vector3(0.6, 0.72, 1.0))
		_add_sphere(head, 0.015, Vector3(0.122, 0.155, sz * 0.045), mat_eye_iris, Vector3(0.6, 0.85, 0.85))
		# Telinga
		_add_sphere(head, 0.026, Vector3(-0.01, 0.135, sz * 0.115), mat_skin, Vector3(0.75, 1.2, 0.45))

	if is_jati:
		# Rambut gelap pendekar + kuncir/juntai belakang
		_add_sphere(head, 0.132, Vector3(-0.022, 0.185, 0.0), mat_hair, Vector3(1.04, 1.02, 0.98))
		var hair_back := _add_cyl(head, 0.065, 0.025, 0.22, Vector3(-0.11, 0.09, 0.0), mat_hair)
		hair_back.rotation.z = -0.35
		# Udeng Bali / Ikat Kepala Pendekar Nusantara
		_add_torus(head, 0.115, 0.148, Vector3(0.0, 0.22, 0.0), mat_cloth, Vector3(1.06, 1.25, 0.98))
		var udeng_crest := _add_box(head, Vector3(0.09, 0.12, 0.14), Vector3(0.06, 0.285, 0.0), mat_cloth)
		udeng_crest.rotation.z = -0.32
		_add_sphere(head, 0.032, Vector3(0.115, 0.245, 0.0), mat_gold, Vector3(0.7, 1.1, 1.0))
	else:
		# Arca Latih: Mahkota Candi Nusantara bertingkat (Kala-Makara)
		_add_torus(head, 0.118, 0.152, Vector3(0.0, 0.225, 0.0), mat_gold, Vector3(1.06, 1.35, 1.0))
		_add_cyl(head, 0.075, 0.115, 0.14, Vector3(-0.01, 0.30, 0.0), mat_gold)
		_add_cyl(head, 0.015, 0.060, 0.12, Vector3(-0.01, 0.41, 0.0), mat_cloth)
		# Pelindung pipi perunggu
		for sz in [-1.0, 1.0]:
			_add_box(head, Vector3(0.11, 0.12, 0.028), Vector3(0.02, 0.11, sz * 0.115), mat_gold)

	# --- LENGAN KIRI (-Z) & LENGAN KANAN (+Z) ANATOMIS ---
	var arm_l := _build_arm("ArmL", Vector3(0.0, 0.43, -0.285), -1.0, mat_skin, mat_cloth, mat_dark, mat_gold)
	torso.add_child(arm_l)

	var arm_r := _build_arm("ArmR", Vector3(0.0, 0.43, 0.285), 1.0, mat_skin, mat_cloth, mat_dark, mat_gold)
	torso.add_child(arm_r)

	# --- SENJATA IKONIK NUSANTARA PADA TANGAN KANAN ---
	var weapon := Node3D.new()
	weapon.name = "Weapon"
	weapon.position = Vector3(0.14, -0.54, 0.02)
	arm_r.add_child(weapon)

	if is_jati:
		_build_keris_wind_blade(weapon, mat_weapon, mat_gold, mat_dark)
	else:
		_build_temple_mace(weapon, mat_weapon, mat_gold, mat_dark)

	# --- KAKI KIRI (-Z) & KAKI KANAN (+Z) ANATOMIS ---
	var leg_l := _build_leg("LegL", Vector3(0.0, -0.04, -0.125), mat_dark, mat_cloth, mat_gold, mat_skin)
	hips.add_child(leg_l)

	var leg_r := _build_leg("LegR", Vector3(0.0, -0.04, 0.125), mat_dark, mat_cloth, mat_gold, mat_skin)
	hips.add_child(leg_r)


static func _build_arm(
	node_name: String,
	pos: Vector3,
	side_z: float,
	mat_skin: Material,
	mat_cloth: Material,
	mat_dark: Material,
	mat_gold: Material
) -> Node3D:
	var arm := Node3D.new()
	arm.name = node_name
	arm.position = pos

	# Kelat Bahu (Shoulder Pauldron berlekuk)
	_add_sphere(arm, 0.105, Vector3(0.0, 0.01, side_z * 0.01), mat_gold, Vector3(1.10, 0.85, 1.05))
	_add_torus(arm, 0.075, 0.102, Vector3(0.0, -0.04, 0.0), mat_cloth, Vector3(1.05, 0.75, 1.05))

	# Lengan atas berotot (bicep tapered) + gelang kelat bahu
	_add_cyl(arm, 0.068, 0.056, 0.26, Vector3(0.0, -0.17, 0.0), mat_skin)
	_add_torus(arm, 0.056, 0.070, Vector3(0.0, -0.15, 0.0), mat_gold)

	# Siku membulat
	_add_sphere(arm, 0.054, Vector3(0.0, -0.30, 0.0), mat_skin)

	# Lengan bawah sedikit menekuk ke depan + Bracer / DekKer emas
	var forearm_pivot := Node3D.new()
	forearm_pivot.position = Vector3(0.0, -0.30, 0.0)
	forearm_pivot.rotation.z = 0.42
	arm.add_child(forearm_pivot)

	_add_cyl(forearm_pivot, 0.055, 0.044, 0.25, Vector3(0.0, -0.125, 0.0), mat_skin)
	_add_cyl(forearm_pivot, 0.056, 0.048, 0.15, Vector3(0.0, -0.16, 0.0), mat_dark)
	_add_torus(forearm_pivot, 0.048, 0.058, Vector3(0.0, -0.095, 0.0), mat_gold)
	_add_torus(forearm_pivot, 0.044, 0.054, Vector3(0.0, -0.22, 0.0), mat_gold)

	# Kepalan tangan anatomis
	_add_sphere(forearm_pivot, 0.052, Vector3(0.0, -0.275, 0.0), mat_skin, Vector3(1.05, 1.10, 0.85))
	return arm


static func _build_leg(
	node_name: String,
	pos: Vector3,
	mat_dark: Material,
	mat_cloth: Material,
	mat_gold: Material,
	mat_skin: Material
) -> Node3D:
	var leg := Node3D.new()
	leg.name = node_name
	leg.position = pos

	# Paha berotot (tapered cylinder)
	_add_cyl(leg, 0.098, 0.072, 0.42, Vector3(0.0, -0.21, 0.0), mat_dark, Vector3(1.06, 1.0, 0.98))
	# Lutut + pelindung lutut emas
	_add_sphere(leg, 0.070, Vector3(0.0, -0.43, 0.0), mat_dark)
	_add_sphere(leg, 0.054, Vector3(0.052, -0.43, 0.0), mat_gold, Vector3(0.65, 1.15, 0.95))

	# Betis anatomis + kain lilit & pelindung tulang kering
	_add_cyl(leg, 0.072, 0.048, 0.39, Vector3(0.0, -0.63, 0.0), mat_cloth)
	_add_box(leg, Vector3(0.040, 0.28, 0.085), Vector3(0.052, -0.63, 0.0), mat_gold)
	# Pergelangan kaki
	_add_sphere(leg, 0.046, Vector3(0.0, -0.82, 0.0), mat_skin)

	# Sepatu / Sandal Pendekar Nusantara menapak rata di lantai (y = -0.88)
	_add_box(leg, Vector3(0.24, 0.075, 0.115), Vector3(0.055, -0.845, 0.0), mat_dark)
	_add_sphere(leg, 0.056, Vector3(0.155, -0.845, 0.0), mat_dark, Vector3(1.15, 0.65, 1.0))
	_add_box(leg, Vector3(0.26, 0.026, 0.122), Vector3(0.06, -0.875, 0.0), mat_gold)
	return leg


static func _build_keris_wind_blade(weapon: Node3D, mat_blade: Material, mat_gold: Material, mat_grip: Material) -> void:
	# Gagang Ukiran Nusantara
	var grip := _add_cyl(weapon, 0.026, 0.022, 0.20, Vector3(-0.04, 0.0, 0.0), mat_grip)
	grip.rotation.z = PI * 0.5
	_add_sphere(weapon, 0.036, Vector3(-0.14, -0.01, 0.0), mat_gold)
	# Ganjar (Crossguard khas Keris/Pedang)
	_add_box(weapon, Vector3(0.06, 0.19, 0.055), Vector3(0.07, 0.02, 0.0), mat_gold)

	# Bilah Keris/Pedang Bayu berlekuk (Luk-5) yang tajam & bercahaya
	var offsets: Array[Vector2] = [
		Vector2(0.18, 0.02),
		Vector2(0.32, 0.06),
		Vector2(0.46, 0.01),
		Vector2(0.60, 0.055),
		Vector2(0.74, 0.02)
	]
	for i in range(offsets.size()):
		var w: float = 0.088 - float(i) * 0.013
		var seg := _add_box(weapon, Vector3(0.17, w, 0.022), Vector3(offsets[i].x, offsets[i].y, 0.0), mat_blade)
		seg.rotation.z = 0.24 if (i % 2 == 0) else -0.22
	# Ujung bilah runcing
	var tip := _add_cyl(weapon, 0.002, 0.028, 0.16, Vector3(0.87, 0.03, 0.0), mat_blade)
	tip.rotation.z = -PI * 0.5


static func _build_temple_mace(weapon: Node3D, mat_head: Material, mat_gold: Material, mat_shaft: Material) -> void:
	# Tongkat Gada Candi
	var shaft := _add_cyl(weapon, 0.026, 0.024, 0.82, Vector3(0.28, 0.0, 0.0), mat_shaft)
	shaft.rotation.z = PI * 0.5
	_add_torus(weapon, 0.026, 0.040, Vector3(0.56, 0.0, 0.0), mat_gold, Vector3(1.0, 1.0, 1.0))
	# Kepala Gada Berukir + Puncak Lancip
	_add_sphere(weapon, 0.115, Vector3(0.68, 0.0, 0.0), mat_head, Vector3(1.25, 0.95, 0.95))
	for a in range(4):
		var fin := _add_box(weapon, Vector3(0.18, 0.04, 0.26), Vector3(0.68, 0.0, 0.0), mat_gold)
		fin.rotation.x = float(a) * PI * 0.25
	var spike := _add_cyl(weapon, 0.004, 0.042, 0.16, Vector3(0.86, 0.0, 0.0), mat_gold)
	spike.rotation.z = -PI * 0.5


static func _add_box(parent: Node, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = sz
	mi.mesh = m
	mi.position = pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


static func _add_cyl(parent: Node, top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material, sc: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = 10
	m.rings = 1
	mi.mesh = m
	mi.position = pos
	mi.scale = sc
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


static func _add_sphere(parent: Node, rad: float, pos: Vector3, mat: Material, sc: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = rad
	m.height = rad * 2.0
	m.radial_segments = 12
	m.rings = 6
	mi.mesh = m
	mi.position = pos
	mi.scale = sc
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


static func _add_torus(parent: Node, inner_r: float, outer_r: float, pos: Vector3, mat: Material, sc: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := TorusMesh.new()
	m.inner_radius = inner_r
	m.outer_radius = outer_r
	m.rings = 12
	m.ring_segments = 6
	mi.mesh = m
	mi.position = pos
	mi.scale = sc
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


static func _make_material(albedo: Color, rough: float, metal: float, emission: Color = Color.BLACK, tex: Texture2D = null) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.albedo_texture = tex
	mat.roughness = rough
	mat.metallic = metal
	mat.rim_enabled = true
	mat.rim = 0.28
	mat.rim_tint = 0.45
	if emission != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = 1.6
	return mat


static func _make_skin_material(skin_col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = skin_col
	mat.roughness = 0.62
	mat.metallic = 0.0
	mat.rim_enabled = true
	mat.rim = 0.35
	mat.rim_tint = 0.65
	return mat


static func _get_batik_texture(primary: Color, accent: Color, dark: Color) -> ImageTexture:
	var key: String = "%s_%s_%s" % [primary.to_html(false), accent.to_html(false), dark.to_html(false)]
	if _cached_batik_tex.has(key):
		return _cached_batik_tex[key] as ImageTexture

	var size: int = 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		for x in range(size):
			# Pola Batik Parang diagonal + aksen Kawung emas
			var diag: float = sin(float(x + y) * 0.39)
			var wave: float = cos(float(x - y) * 0.39)
			var col: Color = primary
			if absf(diag) > 0.78:
				col = primary.lerp(accent, 0.72)
			elif diag * wave > 0.35:
				col = primary.lerp(dark, 0.45)
			else:
				col = primary.darkened(0.08 * sin(float(y) * 0.5))
			img.set_pixel(x, y, col)

	var tex := ImageTexture.create_from_image(img)
	_cached_batik_tex[key] = tex
	return tex


static func _get_brushed_metal_texture() -> ImageTexture:
	if _cached_metal_tex != null:
		return _cached_metal_tex
	var size: int = 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		var band: float = 0.86 + 0.14 * sin(float(y) * 1.1)
		for x in range(size):
			var grain: float = band + 0.05 * cos(float(x) * 0.7 + float(y) * 0.4)
			var v: float = clampf(grain, 0.72, 1.0)
			img.set_pixel(x, y, Color(v, v * 0.96, v * 0.88, 1.0))
	_cached_metal_tex = ImageTexture.create_from_image(img)
	return _cached_metal_tex
