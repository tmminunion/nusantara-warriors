class_name HitstunState
extends FighterState
## State terkena serangan: menerapkan knockback dan durasi stun sebelum pulih.

var _stun_timer: float = 0.25


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	_stun_timer = float(data.get("duration", 0.25))
	var kb: Vector2 = data.get("knockback", Vector2(3.5, 0.5))
	var push_dir: float = float(data.get("push_dir", -fighter.facing_dir))
	fighter.velocity.x = push_dir * kb.x
	if kb.y > 0.1:
		fighter.velocity.y = maxf(fighter.velocity.y, kb.y)
	fighter.play_anim("hit")


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	fighter.velocity.x = move_toward(fighter.velocity.x, 0.0, 14.0 * delta)
	_stun_timer -= delta

	if _stun_timer <= 0.0:
		if not fighter.is_on_floor():
			state_machine.transition_to("Jump", {"from_fall": true})
		elif fighter.is_guard_held:
			state_machine.transition_to("Guard")
		elif absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
