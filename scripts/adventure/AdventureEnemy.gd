class_name AdventureEnemy
extends Area3D
## Musuh petualangan ala Goomba & Koopa Paratroopa:
## - "walker" (Slag-Bot): patroli kiri-kanan di platform, bisa diinjak dari atas!
## - "flyer" (Weld-Drone): terbang naik-turun/kiri-kanan, bisa diinjak atau ditembak Spark!

signal defeated(score_points: int, world_pos: Vector3)

@export var enemy_kind: String = "walker" ## "walker" atau "flyer"
@export var patrol_range: float = 3.2
@export var move_speed: float = 2.6

var _origin: Vector3
var _dir: float = -1.0
var _phase: float = 0.0
var _alive: bool = true
var _visual: Node3D


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 2
	_origin = position
	body_entered.connect(_on_body_entered)
	_build_visual()


func _physics_process(delta: float) -> void:
	if not _alive:
		return
	_phase += delta * 5.0
	position.x += _dir * move_speed * delta
	if position.x < _origin.x - patrol_range:
		position.x = _origin.x - patrol_range
		_dir = 1.0
	elif position.x > _origin.x + patrol_range:
		position.x = _origin.x + patrol_range
		_dir = -1.0

	if enemy_kind == "flyer":
		position.y = _origin.y + sin(_phase * 0.75) * 0.85
	else:
		if _visual:
			_visual.position.y = absf(sin(_phase)) * 0.08

	if _visual:
		_visual.rotation.y = 0.0 if _dir >= 0.0 else PI


func defeat_enemy() -> void:
	if not _alive:
		return
	_alive = false
	monitoring = false
	monitorable = false
	CombatVFX.spawn_hit_spark(get_parent(), global_position + Vector3(0.0, 0.4, 0.0), Color(1.0, 0.46, 0.18), true)
	defeated.emit(100, global_position)

	if _visual:
		var tw: Tween = create_tween()
		tw.tween_property(_visual, "scale", Vector3(1.4, 0.18, 1.4), 0.16)
		tw.tween_callback(queue_free)
	else:
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if not _alive or not body.is_in_group("player"):
		return
	var player := body as CupTipPlayer
	if player == null:
		return

	# Cek apakah Cup Tip menginjak dari atas (forgiving Mario stomp!)
	if player.velocity.y < 0.8 and player.global_position.y > global_position.y + 0.08:
		player.bounce_from_stomp()
		defeat_enemy()
	else:
		var push_x: float = 1.0 if player.global_position.x >= global_position.x else -1.0
		player.take_damage(push_x)


func _build_visual() -> void:
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.56
	col.shape = sph
	col.position = Vector3(0.0, 0.48, 0.0)
	add_child(col)

	_visual = Node3D.new()
	add_child(_visual)

	var mat_body := StandardMaterial3D.new()
	mat_body.albedo_color = Color(0.86, 0.22, 0.18, 1.0) if enemy_kind == "walker" else Color(0.56, 0.20, 0.86, 1.0)
	mat_body.roughness = 0.45
	mat_body.metallic = 0.35

	var mat_eye := StandardMaterial3D.new()
	mat_eye.albedo_color = Color(1.0, 0.92, 0.22, 1.0)
	mat_eye.emission_enabled = true
	mat_eye.emission = Color(1.0, 0.84, 0.12, 1.0)
	mat_eye.emission_energy_multiplier = 2.0

	var mat_dark := StandardMaterial3D.new()
	mat_dark.albedo_color = Color(0.14, 0.12, 0.16, 1.0)
	mat_dark.roughness = 0.75

	# Badan Slag-Bot / Weld-Drone
	var body_mi := MeshInstance3D.new()
	var sph_m := SphereMesh.new()
	sph_m.radius = 0.46
	sph_m.height = 0.84
	sph_m.radial_segments = 12
	sph_m.rings = 6
	body_mi.mesh = sph_m
	body_mi.position = Vector3(0.0, 0.46, 0.0)
	body_mi.material_override = mat_body
	_visual.add_child(body_mi)

	# Mata marah bercahaya
	for sz in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var em := BoxMesh.new()
		em.size = Vector3(0.10, 0.14, 0.12)
		eye.mesh = em
		eye.position = Vector3(0.40, 0.54, sz * 0.15)
		eye.material_override = mat_eye
		_visual.add_child(eye)

	if enemy_kind == "flyer":
		# Sayap rotor kiri-kanan untuk Weld-Drone
		for sz in [-1.0, 1.0]:
			var wing := MeshInstance3D.new()
			var wm := BoxMesh.new()
			wm.size = Vector3(0.28, 0.06, 0.46)
			wing.mesh = wm
			wing.position = Vector3(0.0, 0.62, sz * 0.52)
			wing.material_override = mat_dark
			_visual.add_child(wing)
	else:
		# Sepatu kecil Slag-Bot
		for sz in [-1.0, 1.0]:
			var foot := MeshInstance3D.new()
			var fm := BoxMesh.new()
			fm.size = Vector3(0.26, 0.14, 0.18)
			foot.mesh = fm
			foot.position = Vector3(0.04, 0.08, sz * 0.18)
			foot.material_override = mat_dark
			_visual.add_child(foot)
