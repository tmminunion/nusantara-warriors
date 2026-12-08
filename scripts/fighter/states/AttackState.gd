class_name AttackState
extends FighterState
## State serangan berbasis frame data (60 FPS):
## Startup frames -> Active frames (Hitbox ON + VFX) -> Recovery frames (Hitbox OFF + Combo Cancel).

var current_attack: AttackData
var _frame: int = 0
var _hitbox_on: bool = false
var _hit_connected: bool = false
var _combo_canceled: bool = false


func enter(_prev_state_name: String, data: Dictionary = {}) -> void:
	var attack_id: String = str(data.get("attack_id", "light_1"))
	current_attack = fighter.get_attack(attack_id)
	if current_attack == null:
		state_machine.transition_to("Idle")
		return

	_frame = 0
	_hitbox_on = false
	_hit_connected = false
	_combo_canceled = false

	# Konsumsi energi jika Special/Ultimate
	if current_attack.energy_cost > 0.0:
		fighter.spend_energy(current_attack.energy_cost)

	# Lunge ringan ke arah lawan saat mulai menyerang di darat
	if fighter.is_on_floor():
		var lunge: float = 3.2
		if current_attack.category == AttackData.AttackCategory.HEAVY:
			lunge = 4.8
		elif current_attack.category == AttackData.AttackCategory.SPECIAL:
			lunge = 7.2
		elif current_attack.category == AttackData.AttackCategory.DASH:
			lunge = 6.5
		fighter.velocity.x = float(fighter.facing_dir) * lunge

	fighter.play_anim(current_attack.animation_name)


func exit() -> void:
	if fighter.hitbox:
		fighter.hitbox.deactivate()
	_hitbox_on = false


func mark_hit_connected() -> void:
	_hit_connected = true


func physics_update(delta: float) -> void:
	fighter.apply_gravity(delta)
	if fighter.is_on_floor():
		fighter.velocity.x = move_toward(fighter.velocity.x, 0.0, 22.0 * delta)

	if current_attack == null:
		state_machine.transition_to("Idle")
		return

	_frame += 1
	var active_start: int = current_attack.startup_frames
	var active_end: int = current_attack.startup_frames + current_attack.active_frames
	var total_frames: int = current_attack.get_total_frames()

	# Aktifkan Hitbox & spawn VFX tepat di frame active
	if _frame == active_start and not _hitbox_on:
		_hitbox_on = true
		if fighter.hitbox:
			fighter.hitbox.activate(current_attack, fighter.facing_dir)
		var vfx_pos: Vector3 = fighter.global_position + Vector3(current_attack.hitbox_offset.x * float(fighter.facing_dir), current_attack.hitbox_offset.y, 0.0)
		var vfx_scale: float = 1.55 if current_attack.category == AttackData.AttackCategory.SPECIAL else (1.22 if current_attack.category == AttackData.AttackCategory.HEAVY else 0.92)
		var vfx_col: Color = fighter.fighter_data.accent_color if current_attack.category == AttackData.AttackCategory.SPECIAL else fighter.fighter_data.primary_color
		CombatVFX.spawn_slash(fighter.get_parent(), vfx_pos, fighter.facing_dir, vfx_col, vfx_scale)

	if _frame >= active_end and _hitbox_on:
		_hitbox_on = false
		if fighter.hitbox:
			fighter.hitbox.deactivate()

	# Combo Cancel Window: izinkan chain Light -> Light -> Heavy atau Light -> Heavy -> Special
	if _frame >= active_start + 2 and not _combo_canceled:
		var next_id: String = _check_combo_chain()
		if next_id != "":
			_combo_canceled = true
			state_machine.transition_to("Attack", {"attack_id": next_id})
			return

	# Akhiri serangan jika frame selesai atau mendarat dari air attack
	if _frame >= total_frames or (current_attack.category == AttackData.AttackCategory.AIR and fighter.is_on_floor() and _frame > active_start):
		if not fighter.is_on_floor():
			state_machine.transition_to("Jump", {"from_fall": true})
		elif fighter.is_guard_held:
			state_machine.transition_to("Guard")
		elif absf(fighter.move_input_x) > 0.15:
			state_machine.transition_to("Move")
		else:
			state_machine.transition_to("Idle")


func _check_combo_chain() -> String:
	if current_attack == null:
		return ""
	var cid: String = current_attack.attack_id
	if cid == "light_1":
		var picked: Dictionary = fighter.input_buffer.consume_highest_priority(["special_attack", "heavy_attack", "light_attack"])
		if not picked.is_empty():
			var act: String = str(picked["action"])
			if act == "special_attack" and fighter.can_use_special():
				return "special"
			if act == "heavy_attack":
				return "heavy"
			if act == "light_attack":
				return "light_2"
	elif cid == "light_2":
		var picked2: Dictionary = fighter.input_buffer.consume_highest_priority(["special_attack", "heavy_attack"])
		if not picked2.is_empty():
			var act2: String = str(picked2["action"])
			if act2 == "special_attack" and fighter.can_use_special():
				return "special"
			if act2 == "heavy_attack":
				return "heavy"
	elif cid == "heavy" and _hit_connected:
		if fighter.input_buffer.consume_action("special_attack") and fighter.can_use_special():
			return "special"
	return ""
