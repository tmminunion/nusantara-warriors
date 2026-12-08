class_name MoveState
extends FighterState
## State berjalan maju atau mundur sepanjang sumbu X, siap transisi ke serangan atau guard.


func enter(_prev_state_name: String, _data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	_update_walk_anim()


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)

	if not fighter.is_on_floor():
		state_machine.transition_to("Jump", {"from_fall": true})
		return

	var buffered: Dictionary = fighter.input_buffer.consume_highest_priority(["special_attack", "heavy_attack", "light_attack", "dodge", "dash", "jump"])
	if not buffered.is_empty():
		var action: String = str(buffered["action"])
		if action == "special_attack" and fighter.can_use_special():
			state_machine.transition_to("Attack", {"attack_id": "special"})
			return
		elif action == "heavy_attack":
			state_machine.transition_to("Attack", {"attack_id": "heavy"})
			return
		elif action == "light_attack":
			state_machine.transition_to("Attack", {"attack_id": "light_1"})
			return
		elif action == "dodge":
			state_machine.transition_to("Dodge", {"dir": int(buffered.get("direction", -fighter.facing_dir))})
			return
		elif action == "dash":
			state_machine.transition_to("Dash", {"dir": int(buffered.get("direction", fighter.facing_dir))})
			return
		elif action == "jump":
			state_machine.transition_to("Jump", {"from_fall": false})
			return

	if fighter.is_guard_held:
		state_machine.transition_to("Guard")
		return

	if fighter.is_crouch_held:
		state_machine.transition_to("Crouch")
		return

	if absf(fighter.move_input_x) <= 0.15:
		state_machine.transition_to("Idle")
		return

	var moving_forward: bool = fighter.is_moving_forward()
	var target_speed: float = fighter.fighter_data.move_speed_forward if moving_forward else fighter.fighter_data.move_speed_backward
	fighter.velocity.x = fighter.move_input_x * target_speed
	_update_walk_anim()


func _update_walk_anim() -> void:
	if fighter.is_moving_forward():
		fighter.play_anim("walk_forward")
	else:
		fighter.play_anim("walk_back")
