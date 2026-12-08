class_name DashState
extends FighterState
## State dash cepat ke depan atau ke belakang, mendukung Dash Attack & Jump Cancel.

var _dash_timer: float = 0.0
var _dash_dir: int = 1


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	_dash_dir = int(data.get("dir", fighter.facing_dir))
	if _dash_dir == 0:
		_dash_dir = fighter.facing_dir
	_dash_timer = fighter.fighter_data.dash_duration
	fighter.velocity.x = float(_dash_dir) * fighter.fighter_data.dash_speed
	fighter.play_anim("dash")


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	_dash_timer -= delta

	# Dash Attack (serangan tusukan cepat saat dash maju)
	var atk: Dictionary = fighter.input_buffer.consume_highest_priority(["heavy_attack", "light_attack"])
	if not atk.is_empty():
		state_machine.transition_to("Attack", {"attack_id": "dash_attack"})
		return

	if fighter.is_on_floor() and fighter.input_buffer.consume_action("jump"):
		state_machine.transition_to("Jump", {"from_fall": false})
		return

	if _dash_timer <= 0.0:
		fighter.velocity.x *= 0.45
		if not fighter.is_on_floor():
			state_machine.transition_to("Jump", {"from_fall": true})
		elif absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
