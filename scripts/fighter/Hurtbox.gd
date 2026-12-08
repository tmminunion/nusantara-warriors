class_name Hurtbox
extends Area3D
## Area3D penerima serangan pada fighter. Mendukung penyesuaian ukuran saat berdiri vs crouch.

var owner_fighter: FighterController
var is_invulnerable: bool = false

@onready var collision_shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	monitoring = false
	monitorable = true


func setup(fighter: FighterController) -> void:
	owner_fighter = fighter
	collision_layer = 0
	collision_mask = 0
	# Layer 3 = P1Hurtbox, Layer 4 = P2Hurtbox
	if fighter.player_slot == 1:
		set_collision_layer_value(3, true)
	else:
		set_collision_layer_value(4, true)


func set_crouching(crouching: bool) -> void:
	if collision_shape == null:
		return
	var capsule := collision_shape.shape as CapsuleShape3D
	if capsule == null:
		return
	if crouching:
		capsule.height = 1.15
		collision_shape.position.y = 0.62
	else:
		capsule.height = 1.75
		collision_shape.position.y = 0.92


func set_invulnerable(value: bool) -> void:
	is_invulnerable = value
	monitorable = not value
