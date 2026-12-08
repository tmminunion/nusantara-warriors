class_name HitboxManager
extends Node
## Mengelola pendaftaran Hitbox & Hurtbox fighter dan mencegah multi-hit dalam satu ayunan.
## Diaktifkan penuh bersama sistem damage & hit reaction pada Milestone 2.

signal hit_confirmed(attacker: FighterController, defender: FighterController, attack_data: AttackData)

var _fighters: Array[FighterController] = []


func register_fighter(fighter: FighterController) -> void:
	if fighter == null or fighter in _fighters:
		return
	_fighters.append(fighter)
	if fighter.hitbox and not fighter.hitbox.hit_landed.is_connected(_on_hitbox_landed):
		fighter.hitbox.hit_landed.connect(_on_hitbox_landed)


func _on_hitbox_landed(attacker: FighterController, defender: FighterController, attack_data: AttackData) -> void:
	if attacker == null or defender == null or attacker == defender:
		return
	hit_confirmed.emit(attacker, defender, attack_data)
