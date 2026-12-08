class_name GuardState
extends FighterState
## State bertahan (Guard): menahan serangan dengan chip damage kecil.
## 0.18 detik pertama adalah jendela Perfect Guard (0 damage + bonus energi + counter ready).

const PERFECT_GUARD_WINDOW: float = 0.18

var _guard_elapsed: float = 0.0
var _blockstun_timer: float = 0.0


func enter(_prev_state_name: String, _data: Dictionary = {}) -> void:
	_guard_elapsed = 0.0
	_blockstun_timer = 0.0
	fighter.set_crouch_collision(false)
	fighter.play_anim("block")


func is_perfect_guard_active() -> bool:
	return _guard_elapsed <= PERFECT_GUARD_WINDOW


func apply_blockstun(duration: float, pushback_x: float) -> void:
	_blockstun_timer = maxf(_blockstun_timer, duration)
	fighter.velocity.x = pushback_x


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	_guard_elapsed += delta
	fighter.velocity.x = move_toward(fighter.velocity.x, 0.0, 24.0 * delta)

	if _blockstun_timer > 0.0:
		_blockstun_timer -= delta
		return

	# Counter attack cepat jika menekan Light/Heavy setelah menahan serangan
	var atk: Dictionary = fighter.input_buffer.consume_highest_priority(["special_attack", "heavy_attack", "light_attack"])
	if not atk.is_empty():
		var act: String = str(atk["action"])
		if act == "special_attack" and fighter.can_use_special():
			state_machine.transition_to("Attack", {"attack_id": "special"})
			return
		elif act == "heavy_attack":
			state_machine.transition_to("Attack", {"attack_id": "heavy"})
			return
		elif act == "light_attack":
			state_machine.transition_to("Attack", {"attack_id": "light_1"})
			return

	if not fighter.is_guard_held:
		if absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")
