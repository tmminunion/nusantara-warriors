class_name CombatVFX
extends RefCounted
## Efek VFX 3D ringan (mobile-friendly) untuk tebasan senjata, percikan hit, guard, dan special burst.


static func spawn_slash(parent: Node, world_pos: Vector3, facing_dir: int, color: Color, scale_mult: float = 1.0) -> void:
	if parent == null:
		return
	var root := Node3D.new()
	root.position = world_pos
	parent.add_child(root)

	var mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.55 * scale_mult
	torus.outer_radius = 0.82 * scale_mult
	torus.rings = 10
	torus.ring_segments = 6
	mi.mesh = torus
	mi.rotation_degrees = Vector3(14.0, 0.0, -35.0 if facing_dir >= 0 else 35.0)
	mi.scale = Vector3(1.25, 0.72, 0.16)
	mi.material_override = _make_glow_mat(color, 0.85)
	root.add_child(mi)

	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(1.75 * scale_mult, 1.10 * scale_mult, 0.08), 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "rotation_degrees:z", (65.0 if facing_dir >= 0 else -65.0), 0.18)
	tw.tween_property(mi.material_override, "albedo_color:a", 0.0, 0.18)
	tw.chain().tween_callback(root.queue_free)


static func spawn_hit_spark(parent: Node, world_pos: Vector3, color: Color, heavy: bool = false) -> void:
	if parent == null:
		return
	var root := Node3D.new()
	root.position = world_pos
	parent.add_child(root)

	var base_s: float = 0.42 if heavy else 0.28
	var core := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = base_s
	sph.height = base_s * 2.0
	sph.radial_segments = 8
	sph.rings = 4
	core.mesh = sph
	core.material_override = _make_glow_mat(color, 0.92)
	root.add_child(core)

	# 4 bilah percikan silang
	for i in range(4):
		var ray := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(base_s * 2.8, base_s * 0.22, base_s * 0.22)
		ray.mesh = box
		ray.rotation_degrees = Vector3(0.0, 0.0, float(i) * 45.0 + 15.0)
		ray.material_override = _make_glow_mat(color.lightened(0.35), 0.90)
		root.add_child(ray)

	var tw: Tween = root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3.ONE * (2.3 if heavy else 1.7), 0.20).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(core.material_override, "albedo_color:a", 0.0, 0.20)
	tw.chain().tween_callback(root.queue_free)


static func spawn_guard_ring(parent: Node, world_pos: Vector3, perfect: bool) -> void:
	if parent == null:
		return
	var col: Color = Color(1.0, 0.86, 0.28, 0.92) if perfect else Color(0.32, 0.72, 1.0, 0.85)
	spawn_hit_spark(parent, world_pos, col, perfect)


static func _make_glow_mat(color: Color, alpha: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(color.r, color.g, color.b, alpha)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2.2
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat
