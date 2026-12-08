class_name CrouchState
extends FighterState
## State menunduk: memperkecil collision & hurtbox, tetap siap menyerang atau bertahan.


func enter(_prev_state_name: String, _data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(true)
	fighter.play_anim("crouch")


func exit() -> void:
	fighter.set_crouch_collision(false)


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	fighter.velocity.x = move_toward(fighter.velocity.x, 0.0, 32.0 * delta)

	if not fighter.is_on_floor():
		state_machine.transition_to("Jump", {"from_fall": true})
		return

	var buffered: Dictionary = fighter.input_buffer.consume_highest_priority(["special_attack", "heavy_attack", "light_attack", "dodge", "jump"])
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
		elif action == "jump":
			state_machine.transition_to("Jump", {"from_fall": false})
			return

	if fighter.is_guard_held:
		state_machine.transition_to("Guard")
		return

	if not fighter.is_crouch_held:
		if absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
