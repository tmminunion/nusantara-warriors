class_name SparkProjectile
extends CharacterBody3D
## Proyektil Weld-Spark memantul ala Fireball Super Mario!

@export var speed_x: float = 13.5
@export var bounce_y: float = 7.2
@export var gravity: float = 28.0
@export var lifetime: float = 2.2

var dir_x: float = 1.0
var _age: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	velocity = Vector3(dir_x * speed_x, 2.0, 0.0)
	_build_visual()


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return

	velocity.y -= gravity * delta
	velocity.x = dir_x * speed_x
	velocity.z = 0.0
	move_and_slide()
	global_position.z = 0.0

	if is_on_floor():
		velocity.y = bounce_y
	if is_on_wall():
		CombatVFX.spawn_hit_spark(get_parent(), global_position, Color(1.0, 0.68, 0.20), false)
		queue_free()
		return

	# Cek tabrakan dengan musuh terdekat
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as AdventureEnemy
		if enemy and enemy.global_position.distance_to(global_position) < 0.92:
			enemy.defeat_enemy()
			queue_free()
			return


func _build_visual() -> void:
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.22
	col.shape = sph
	add_child(col)

	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.24
	m.height = 0.48
	m.radial_segments = 10
	m.rings = 5
	mi.mesh = m
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.80, 0.22, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.56, 0.10, 1.0)
	mat.emission_energy_multiplier = 2.4
	mi.material_override = mat
	add_child(mi)
