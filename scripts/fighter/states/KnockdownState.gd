class_name KnockdownState
extends FighterState
## State jatuh terhempas (dari Heavy/Special) diikuti animasi bangkit dengan brief i-frames.

var _ground_timer: float = 0.55
var _landed: bool = false


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	fighter.set_crouch_collision(false)
	_ground_timer = 0.55
	_landed = false
	var kb: Vector2 = data.get("knockback", Vector2(6.5, 3.5))
	var push_dir: float = float(data.get("push_dir", -fighter.facing_dir))
	fighter.velocity.x = push_dir * kb.x
	fighter.velocity.y = maxf(3.2, kb.y)
	if fighter.hurtbox:
		fighter.hurtbox.set_invulnerable(true)
	fighter.play_anim("knockdown")


func exit() -> void:
	if fighter.hurtbox:
		fighter.hurtbox.set_invulnerable(false)


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	fighter.velocity.x = move_toward(fighter.velocity.x, 0.0, 12.0 * delta)

	if fighter.is_on_floor() and fighter.velocity.y <= 0.0:
		_landed = true

	if _landed:
		_ground_timer -= delta
		if _ground_timer <= 0.0:
			state_machine.transition_to("Idle")
