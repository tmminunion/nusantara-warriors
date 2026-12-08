class_name AdventureCoin
extends Area3D
## Koin emas 3D berputar khas Mario yang bisa dikumpulkan Cup Tip.

signal collected(coin_value: int)

@export var value: int = 1

var _mesh: MeshInstance3D
var _phase: float = 0.0
var _base_y: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	_base_y = position.y
	_phase = position.x * 0.6
	body_entered.connect(_on_body_entered)
	_build_visual()


func _process(delta: float) -> void:
	_phase += delta * 4.2
	if _mesh:
		_mesh.rotation.y += delta * 3.8
		_mesh.position.y = sin(_phase) * 0.12


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	CombatVFX.spawn_hit_spark(get_parent(), global_position, Color(1.0, 0.86, 0.22), false)
	collected.emit(value)
	queue_free()


func _build_visual() -> void:
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.50
	col.shape = sph
	add_child(col)

	_mesh = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.34
	cyl.bottom_radius = 0.34
	cyl.height = 0.10
	cyl.radial_segments = 14
	_mesh.mesh = cyl
	_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.84, 0.18, 1.0)
	mat.metallic = 0.82
	mat.roughness = 0.22
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.72, 0.10, 1.0)
	mat.emission_energy_multiplier = 0.45
	_mesh.material_override = mat
	add_child(_mesh)
