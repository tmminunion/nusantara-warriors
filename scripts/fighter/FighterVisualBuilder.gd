class_name FighterVisualBuilder
extends RefCounted
## Membangun model karakter 3D low-poly bergaya Modern PSX Remake secara prosedural.
## Orientasi default menghadap +X (kanan). Dapat langsung diganti dengan file .glb di masa depan.


static func build_fighter_visual(model_root: Node3D, data: FighterData) -> void:
	if model_root == null or data == null:
		return

	# Bersihkan child lama jika sudah ada
	for child in model_root.get_children():
		child.queue_free()

	var mat_primary := _make_psx_material(data.primary_color, 0.72, 0.08)
	var mat_secondary := _make_psx_material(data.secondary_color, 0.82, 0.05)
	var mat_accent := _make_psx_material(data.accent_color, 0.42, 0.45)
	var mat_skin := _make_psx_material(data.skin_color, 0.78, 0.0)
	var mat_weapon := _make_psx_material(data.weapon_color, 0.25, 0.65, data.primary_color * 0.35)

	var rig := Node3D.new()
	rig.name = "RigRoot"
	model_root.add_child(rig)

	# Hips (pusat massa & animasi lompat/crouch)
	var hips := Node3D.new()
	hips.name = "Hips"
	hips.position = Vector3(0.0, 0.92, 0.0)
	rig.add_child(hips)

	var pelvis_mesh := _make_box_mesh(Vector3(0.32, 0.20, 0.40), mat_secondary)
	pelvis_mesh.name = "PelvisMesh"
	hips.add_child(pelvis_mesh)

	# Sabuk & kain batik/sarung Nusantara di pinggang
	var belt_mesh := _make_box_mesh(Vector3(0.36, 0.10, 0.44), mat_accent)
	belt_mesh.position = Vector3(0.0, 0.08, 0.0)
	hips.add_child(belt_mesh)

	var sash_front := _make_box_mesh(Vector3(0.06, 0.36, 0.20), mat_primary)
	sash_front.position = Vector3(0.16, -0.14, 0.0)
	sash_front.rotation.z = 0.14
	hips.add_child(sash_front)

	# Torso
	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.12, 0.0)
	hips.add_child(torso)

	var chest_mesh := _make_box_mesh(Vector3(0.34, 0.48, 0.46), mat_primary)
	chest_mesh.position = Vector3(0.0, 0.26, 0.0)
	torso.add_child(chest_mesh)

	# Rompi / Ornamen dada emas Nusantara
	var chest_trim := _make_box_mesh(Vector3(0.37, 0.16, 0.32), mat_accent)
	chest_trim.position = Vector3(0.01, 0.34, 0.0)
	torso.add_child(chest_trim)

	# Selendang angin di punggung (siluet dinamis)
	var scarf_tail := Node3D.new()
	scarf_tail.name = "ScarfTail"
	scarf_tail.position = Vector3(-0.18, 0.42, 0.0)
	torso.add_child(scarf_tail)

	var scarf_mesh := _make_box_mesh(Vector3(0.46, 0.08, 0.18), mat_accent)
	scarf_mesh.position = Vector3(-0.20, -0.06, 0.0)
	scarf_mesh.rotation.z = 0.28
	scarf_tail.add_child(scarf_mesh)

	# Head + Udeng / Ikat Kepala Nusantara
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.02, 0.56, 0.0)
	torso.add_child(head)

	var head_mesh := _make_box_mesh(Vector3(0.26, 0.28, 0.26), mat_skin)
	head_mesh.position = Vector3(0.0, 0.14, 0.0)
	head.add_child(head_mesh)

	var udeng_band := _make_box_mesh(Vector3(0.30, 0.11, 0.30), mat_primary)
	udeng_band.position = Vector3(0.0, 0.25, 0.0)
	head.add_child(udeng_band)

	var udeng_crest := _make_box_mesh(Vector3(0.14, 0.12, 0.18), mat_accent)
	udeng_crest.position = Vector3(0.08, 0.32, 0.0)
	udeng_crest.rotation.z = -0.35
	head.add_child(udeng_crest)

	# Indikator arah hadap (mata/visor menyala halus)
	var eyes_mesh := _make_box_mesh(Vector3(0.04, 0.05, 0.18), mat_weapon)
	eyes_mesh.position = Vector3(0.13, 0.16, 0.0)
	head.add_child(eyes_mesh)

	# ArmL (sisi belakang kamera / -Z)
	var arm_l := Node3D.new()
	arm_l.name = "ArmL"
	arm_l.position = Vector3(0.0, 0.44, -0.30)
	torso.add_child(arm_l)

	var shoulder_l := _make_box_mesh(Vector3(0.18, 0.16, 0.18), mat_accent)
	arm_l.add_child(shoulder_l)

	var upper_arm_l := _make_box_mesh(Vector3(0.14, 0.30, 0.14), mat_skin)
	upper_arm_l.position = Vector3(0.0, -0.18, 0.0)
	arm_l.add_child(upper_arm_l)

	var forearm_l := _make_box_mesh(Vector3(0.13, 0.28, 0.13), mat_secondary)
	forearm_l.position = Vector3(0.08, -0.40, 0.0)
	forearm_l.rotation.z = 0.45
	arm_l.add_child(forearm_l)

	# ArmR (sisi depan kamera / +Z) + Senjata Bilah Bayu / Tongkat Sentinel
	var arm_r := Node3D.new()
	arm_r.name = "ArmR"
	arm_r.position = Vector3(0.0, 0.44, 0.30)
	torso.add_child(arm_r)

	var shoulder_r := _make_box_mesh(Vector3(0.18, 0.16, 0.18), mat_accent)
	arm_r.add_child(shoulder_r)

	var upper_arm_r := _make_box_mesh(Vector3(0.14, 0.30, 0.14), mat_skin)
	upper_arm_r.position = Vector3(0.0, -0.18, 0.0)
	arm_r.add_child(upper_arm_r)

	var forearm_r := _make_box_mesh(Vector3(0.13, 0.28, 0.13), mat_secondary)
	forearm_r.position = Vector3(0.10, -0.40, 0.0)
	forearm_r.rotation.z = 0.55
	arm_r.add_child(forearm_r)

	var weapon := Node3D.new()
	weapon.name = "Weapon"
	weapon.position = Vector3(0.24, -0.48, 0.0)
	arm_r.add_child(weapon)

	var hilt := _make_box_mesh(Vector3(0.16, 0.06, 0.06), mat_accent)
	weapon.add_child(hilt)

	var blade := _make_box_mesh(Vector3(0.72, 0.09, 0.03), mat_weapon)
	blade.position = Vector3(0.42, 0.04, 0.0)
	blade.rotation.z = 0.12
	weapon.add_child(blade)

	# LegL (-Z)
	var leg_l := Node3D.new()
	leg_l.name = "LegL"
	leg_l.position = Vector3(0.0, -0.06, -0.13)
	hips.add_child(leg_l)

	var thigh_l := _make_box_mesh(Vector3(0.18, 0.44, 0.18), mat_secondary)
	thigh_l.position = Vector3(0.0, -0.22, 0.0)
	leg_l.add_child(thigh_l)

	var shin_l := _make_box_mesh(Vector3(0.15, 0.44, 0.15), mat_primary)
	shin_l.position = Vector3(0.0, -0.62, 0.0)
	leg_l.add_child(shin_l)

	var foot_l := _make_box_mesh(Vector3(0.26, 0.10, 0.16), mat_secondary)
	foot_l.position = Vector3(0.05, -0.82, 0.0)
	leg_l.add_child(foot_l)

	# LegR (+Z)
	var leg_r := Node3D.new()
	leg_r.name = "LegR"
	leg_r.position = Vector3(0.0, -0.06, 0.13)
	hips.add_child(leg_r)

	var thigh_r := _make_box_mesh(Vector3(0.18, 0.44, 0.18), mat_secondary)
	thigh_r.position = Vector3(0.0, -0.22, 0.0)
	leg_r.add_child(thigh_r)

	var shin_r := _make_box_mesh(Vector3(0.15, 0.44, 0.15), mat_primary)
	shin_r.position = Vector3(0.0, -0.62, 0.0)
	leg_r.add_child(shin_r)

	var foot_r := _make_box_mesh(Vector3(0.26, 0.10, 0.16), mat_secondary)
	foot_r.position = Vector3(0.05, -0.82, 0.0)
	leg_r.add_child(foot_r)


static func _make_box_mesh(size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return mi


static func _make_psx_material(albedo: Color, rough: float, metal: float, emission: Color = Color.BLACK) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = rough
	mat.metallic = metal
	mat.rim_enabled = true
	mat.rim = 0.25
	mat.rim_tint = 0.5
	if emission != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = 1.4
	return mat
