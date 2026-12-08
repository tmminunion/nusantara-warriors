class_name KOState
extends FighterState
## State akhir ronde: pose Victory bagi pemenang atau Defeat bagi yang kalah.


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	var is_winner: bool = bool(data.get("winner", false))
	fighter.set_crouch_collision(false)
	if fighter.hitbox:
		fighter.hitbox.deactivate()
	if fighter.hurtbox:
		fighter.hurtbox.set_invulnerable(true)
	if is_winner:
		fighter.velocity.x = 0.0
		fighter.play_anim("victory")
	else:
		var push_dir: float = float(data.get("push_dir", -fighter.facing_dir))
		fighter.velocity.x = push_dir * 5.0
		fighter.velocity.y = 3.5
		fighter.play_anim("defeat")


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	fighter.velocity.x = move_toward(fighter.velocity.x, 0.0, 14.0 * delta)
