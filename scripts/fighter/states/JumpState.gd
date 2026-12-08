class_name JumpState
extends FighterState
## State melompat dan jatuh dengan lintasan arcade klasik + kontrol udara ringan.

var _is_falling_anim: bool = false


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	_is_falling_anim = false

	var from_fall: bool = bool(data.get("from_fall", false))
	if not from_fall:
		fighter.velocity.y = fighter.fighter_data.jump_velocity
		# Momentum horizontal awal sesuai arah joystick saat melompat
		if absf(fighter.move_input_x) > 0.15:
			fighter.velocity.x = signf(fighter.move_input_x) * fighter.fighter_data.move_speed_forward * 0.92
		fighter.play_anim("jump")
	else:
		_is_falling_anim = true
		fighter.play_anim("fall")


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)

	# Kontrol udara halus khas arcade fighting (tidak terlalu licin)
	if absf(fighter.move_input_x) > 0.15:
		var air_target: float = fighter.move_input_x * fighter.fighter_data.move_speed_forward * 0.85
		fighter.velocity.x = move_toward(fighter.velocity.x, air_target, 9.0 * delta)

	if fighter.velocity.y < -0.5 and not _is_falling_anim:
		_is_falling_anim = true
		fighter.play_anim("fall")

	if fighter.is_on_floor() and fighter.velocity.y <= 0.0:
		if fighter.is_crouch_held:
			state_machine.transition_to("Crouch")
		elif absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
