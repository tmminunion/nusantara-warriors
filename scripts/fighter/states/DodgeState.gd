class_name DodgeState
extends FighterState
## State menghindar cepat dengan jendela invulnerability (i-frames) pada hurtbox.

var _dodge_timer: float = 0.0
var _dodge_dir: int = -1


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	_dodge_dir = int(data.get("dir", -fighter.facing_dir))
	if _dodge_dir == 0:
		_dodge_dir = -fighter.facing_dir
	_dodge_timer = fighter.fighter_data.dodge_duration
	fighter.velocity.x = float(_dodge_dir) * fighter.fighter_data.dodge_speed
	if fighter.hurtbox:
		fighter.hurtbox.set_invulnerable(true)
	fighter.play_anim("dodge")


func exit() -> void:
	if fighter.hurtbox:
		fighter.hurtbox.set_invulnerable(false)


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	_dodge_timer -= delta

	# Matikan invulnerability sedikit sebelum akhir animasi (recovery window)
	if _dodge_timer <= 0.06 and fighter.hurtbox and fighter.hurtbox.is_invulnerable:
		fighter.hurtbox.set_invulnerable(false)

	if _dodge_timer <= 0.0:
		fighter.velocity.x *= 0.3
		if not fighter.is_on_floor():
			state_machine.transition_to("Jump", {"from_fall": true})
		elif fighter.is_crouch_held:
			state_machine.transition_to("Crouch")
		elif absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
