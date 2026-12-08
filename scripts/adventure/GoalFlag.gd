class_name GoalFlag
extends Area3D
## Tiang Bendera Finish (ala Super Mario Flagpole) atau Checkpoint tengah stage!

signal flag_reached(is_checkpoint: bool, world_pos: Vector3)

@export var is_checkpoint: bool = false

var _triggered: bool = false
var _flag_mesh: MeshInstance3D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	_build_visual()


func _on_body_entered(body: Node3D) -> void:
	if _triggered or not body.is_in_group("player"):
		return
	_triggered = true

	if _flag_mesh:
		var tw: Tween = create_tween()
		var target_y: float = 3.2 if is_checkpoint else 6.2
		tw.tween_property(_flag_mesh, "position:y", target_y, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.18, 0.94, 0.56, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.18, 0.94, 0.56, 1.0)
		mat.emission_energy_multiplier = 1.4
		_flag_mesh.material_override = mat

	CombatVFX.spawn_hit_spark(get_parent(), global_position + Vector3(0.0, 2.2, 0.0), Color(1.0, 0.88, 0.25), true)
	flag_reached.emit(is_checkpoint, global_position)


func _build_visual() -> void:
	var pole_h: float = 3.8 if is_checkpoint else 7.0
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.2, pole_h, 2.2)
	col.shape = box
	col.position = Vector3(0.0, pole_h * 0.5, 0.0)
	add_child(col)

	var mat_pole := StandardMaterial3D.new()
	mat_pole.albedo_color = Color(0.90, 0.92, 0.96, 1.0)
	mat_pole.metallic = 0.80
	mat_pole.roughness = 0.22

	var mat_gold := StandardMaterial3D.new()
	mat_gold.albedo_color = Color(1.0, 0.82, 0.18, 1.0)
	mat_gold.metallic = 0.85
	mat_gold.roughness = 0.20

	var pole := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.09
	cyl.bottom_radius = 0.11
	cyl.height = pole_h
	pole.mesh = cyl
	pole.position = Vector3(0.0, pole_h * 0.5, 0.0)
	pole.material_override = mat_pole
	add_child(pole)

	var orb := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.26
	sph.height = 0.52
	orb.mesh = sph
	orb.position = Vector3(0.0, pole_h + 0.18, 0.0)
	orb.material_override = mat_gold
	add_child(orb)

	_flag_mesh = MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(1.5, 0.85, 0.08)
	_flag_mesh.mesh = fm
	_flag_mesh.position = Vector3(0.78, 1.4 if is_checkpoint else 2.0, 0.0)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.24, 0.72, 1.0, 1.0) if is_checkpoint else Color(0.98, 0.36, 0.16, 1.0)
	fmat.emission_enabled = true
	fmat.emission = fmat.albedo_color
	fmat.emission_energy_multiplier = 0.6
	_flag_mesh.material_override = fmat
	add_child(_flag_mesh)
