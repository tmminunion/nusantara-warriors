class_name JumpState
extends FighterState
## State melompat dan jatuh dengan dukungan Air Attack (Jump -> Light/Heavy).

var _is_falling_anim: bool = false
var _air_attack_used: bool = false


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	_is_falling_anim = false

	var from_fall: bool = bool(data.get("from_fall", false))
	if not from_fall:
		_air_attack_used = false
		fighter.velocity.y = fighter.fighter_data.jump_velocity
		if absf(fighter.move_input_x) > 0.15:
			fighter.velocity.x = signf(fighter.move_input_x) * fighter.fighter_data.move_speed_forward * 0.92
		fighter.play_anim("jump")
	else:
		_is_falling_anim = true
		fighter.play_anim("fall")


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)

	if not _air_attack_used:
		var air_atk: Dictionary = fighter.input_buffer.consume_highest_priority(["heavy_attack", "light_attack"])
		if not air_atk.is_empty():
			_air_attack_used = true
			state_machine.transition_to("Attack", {"attack_id": "air_attack"})
			return

	if absf(fighter.move_input_x) > 0.15:
		var air_target: float = fighter.move_input_x * fighter.fighter_data.move_speed_forward * 0.85
		fighter.velocity.x = move_toward(fighter.velocity.x, air_target, 9.0 * delta)

	if fighter.velocity.y < -0.5 and not _is_falling_anim:
		_is_falling_anim = true
		fighter.play_anim("fall")

	if fighter.is_on_floor() and fighter.velocity.y <= 0.0:
		_air_attack_used = false
		if fighter.is_guard_held:
			state_machine.transition_to("Guard")
		elif fighter.is_crouch_held:
			state_machine.transition_to("Crouch")
		elif absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
