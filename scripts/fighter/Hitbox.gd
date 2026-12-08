class_name Hitbox
extends Area3D
## Area3D serangan yang hanya aktif pada active frames dan mencegah damage berulang
## dalam satu ayunan serangan melalui pelacakan target per attack instance.

signal hit_landed(attacker: FighterController, defender: FighterController, attack_data: AttackData)

@export var debug_visible: bool = false

var owner_fighter: FighterController
var current_attack: AttackData
var _is_active: bool = false
var _already_hit: Array[FighterController] = []

@onready var collision_shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	monitoring = false
	monitorable = false
	area_entered.connect(_on_area_entered)


func setup(fighter: FighterController) -> void:
	owner_fighter = fighter
	# Layer 5 = P1Hitbox, Layer 6 = P2Hitbox; Mask menarget Hurtbox lawan (Layer 3 / 4)
	collision_layer = 0
	collision_mask = 0
	if fighter.player_slot == 1:
		set_collision_layer_value(5, true)
		set_collision_mask_value(4, true)
	else:
		set_collision_layer_value(6, true)
		set_collision_mask_value(3, true)


func activate(attack: AttackData, facing_dir: int) -> void:
	current_attack = attack
	_already_hit.clear()
	_is_active = true

	if collision_shape and attack:
		var box := collision_shape.shape as BoxShape3D
		if box == null:
			box = BoxShape3D.new()
			collision_shape.shape = box
		box.size = attack.hitbox_size
		position = Vector3(
			attack.hitbox_offset.x * float(facing_dir),
			attack.hitbox_offset.y,
			attack.hitbox_offset.z
		)

	monitoring = true


func deactivate() -> void:
	_is_active = false
	monitoring = false
	current_attack = null
	_already_hit.clear()


func _on_area_entered(area: Area3D) -> void:
	if not _is_active or owner_fighter == null:
		return
	var hurtbox := area as Hurtbox
	if hurtbox == null or hurtbox.owner_fighter == null:
		return
	var defender: FighterController = hurtbox.owner_fighter
	if defender == owner_fighter:
		return
	if defender in _already_hit:
		return

	_already_hit.append(defender)
	hit_landed.emit(owner_fighter, defender, current_attack)
