class_name CrouchState
extends FighterState
## State menunduk: memperkecil collision & hurtbox agar dapat menghindari serangan high.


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

	var buffered: Dictionary = fighter.input_buffer.consume_highest_priority(["dodge", "jump"])
	if not buffered.is_empty():
		var action: String = str(buffered["action"])
		if action == "dodge":
			state_machine.transition_to("Dodge", {"dir": int(buffered.get("direction", -fighter.facing_dir))})
			return
		elif action == "jump":
			state_machine.transition_to("Jump", {"from_fall": false})
			return

	if not fighter.is_crouch_held:
		if absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
