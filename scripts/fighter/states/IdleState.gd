class_name IdleState
extends FighterState
## State diam berdiri, siap menerima input gerak, lompat, crouch, dash, atau dodge.


func enter(_prev_state_name: String, _data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	fighter.play_anim("idle")


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	fighter.velocity.x = move_toward(fighter.velocity.x, 0.0, 28.0 * delta)

	if not fighter.is_on_floor():
		state_machine.transition_to("Jump", {"from_fall": true})
		return

	var buffered: Dictionary = fighter.input_buffer.consume_highest_priority(["dodge", "dash", "jump"])
	if not buffered.is_empty():
		var action: String = str(buffered["action"])
		if action == "dodge":
			state_machine.transition_to("Dodge", {"dir": int(buffered.get("direction", -fighter.facing_dir))})
			return
		elif action == "dash":
			state_machine.transition_to("Dash", {"dir": int(buffered.get("direction", fighter.facing_dir))})
			return
		elif action == "jump":
			state_machine.transition_to("Jump", {"from_fall": false})
			return

	if fighter.is_crouch_held:
		state_machine.transition_to("Crouch")
		return

	if absf(fighter.move_input_x) > 0.15:
		state_machine.transition_to("Move")
