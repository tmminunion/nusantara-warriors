class_name AIFighterController
extends Node
## AI Fighter taktis dengan 3 tingkat kesulitan (Easy, Normal, Hard):
## - Mengukur jarak lawan untuk memilih spacing, serangan, combo, block, dan dodge.
## - Memiliki jeda keputusan manusiawi (tidak spam tanpa jeda & tidak selalu membaca input pemain).

enum Difficulty {
	EASY,
	NORMAL,
	HARD
}

@export var difficulty: Difficulty = Difficulty.NORMAL

var fighter: FighterController
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _decision_timer: float = 0.45
var _attack_cooldown: float = 0.35
var _guard_hold_timer: float = 0.0
var _combo_queue: Array[String] = []
var _combo_step_timer: float = 0.0
var _desired_move_x: float = 0.0


func _ready() -> void:
	_rng.randomize()


func bind(owner_fighter: FighterController) -> void:
	fighter = owner_fighter
	if fighter:
		fighter.ai_controller = self


func reset() -> void:
	_decision_timer = 0.45
	_attack_cooldown = 0.40
	_guard_hold_timer = 0.0
	_combo_queue.clear()
	_combo_step_timer = 0.0
	_desired_move_x = 0.0


func tick_ai(delta: float) -> void:
	if fighter == null or fighter.opponent == null or fighter.is_ko or fighter.match_locked:
		return

	var target: FighterController = fighter.opponent
	if target.is_ko:
		fighter.move_input_x = 0.0
		fighter.is_guard_held = false
		return

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)

	# 1. Pertahankan guard jika sedang dalam durasi block
	if _guard_hold_timer > 0.0:
		_guard_hold_timer -= delta
		fighter.is_guard_held = true
		fighter.move_input_x = 0.0
		return
	else:
		fighter.is_guard_held = false

	# 2. Jalankan antrean combo (Light -> Light -> Heavy) dengan timing natural
	if not _combo_queue.is_empty():
		_combo_step_timer -= delta
		if _combo_step_timer <= 0.0:
			var next_action: String = _combo_queue.pop_front()
			fighter.input_buffer.push_action(next_action, fighter.facing_dir)
			_combo_step_timer = 0.16
		fighter.move_input_x = 0.0
		return

	var dx: float = target.global_position.x - fighter.global_position.x
	var dist: float = absf(dx)
	var dir_to_target: int = 1 if dx >= 0.0 else -1

	# 3. Reaksi defensif terhadap serangan pemain (peluang adil sesuai difficulty)
	var target_state: String = target.state_machine.current_state_name if target.state_machine else ""
	if target_state == "Attack" and dist <= 2.75 and _decision_timer <= 0.14:
		var block_chance: float = _get_block_chance()
		var roll: float = _rng.randf()
		if roll < block_chance:
			_guard_hold_timer = _rng.randf_range(0.28, 0.52)
			fighter.is_guard_held = true
			fighter.move_input_x = 0.0
			_decision_timer = _get_decision_interval()
			return
		elif roll < block_chance + 0.18:
			fighter.input_buffer.push_action("dodge", -dir_to_target)
			_decision_timer = _get_decision_interval()
			return

	# 4. Pengambilan keputusan berkala berbasis jarak
	_decision_timer -= delta
	if _decision_timer <= 0.0:
		_decision_timer = _get_decision_interval()
		_choose_tactic(dist, dir_to_target)

	fighter.move_input_x = _desired_move_x


func _choose_tactic(dist: float, dir_to_target: int) -> void:
	var roll: float = _rng.randf()

	# Jarak jauh (> 3.6m): dekati lawan
	if dist > 3.6:
		if roll < 0.28:
			fighter.input_buffer.push_action("dash", dir_to_target)
			_desired_move_x = float(dir_to_target)
		elif roll < 0.42:
			_desired_move_x = float(dir_to_target)
			fighter.input_buffer.push_action("jump")
		else:
			_desired_move_x = float(dir_to_target)
		return

	# Jarak menengah (2.0m .. 3.6m): tutup jarak, dash attack, atau special lunge
	if dist > 2.05:
		if _attack_cooldown <= 0.0:
			if fighter.can_use_special() and roll < 0.24:
				_desired_move_x = 0.0
				fighter.input_buffer.push_action("special_attack", dir_to_target)
				_attack_cooldown = _get_attack_cooldown() + 0.35
				return
			elif roll < 0.46:
				fighter.input_buffer.push_action("dash", dir_to_target)
				_combo_queue.append("light_attack")
				_combo_step_timer = 0.10
				_attack_cooldown = _get_attack_cooldown()
				return
			elif roll < 0.60:
				_desired_move_x = float(dir_to_target)
				fighter.input_buffer.push_action("jump")
				_combo_queue.append("heavy_attack")
				_combo_step_timer = 0.22
				_attack_cooldown = _get_attack_cooldown()
				return
		# Spacing natural
		if roll < 0.84:
			_desired_move_x = float(dir_to_target)
		else:
			_desired_move_x = float(-dir_to_target) * 0.65
		return

	# Jarak dekat (<= 2.05m): serang, combo, atau mundur sejenak
	_desired_move_x = 0.0
	if _attack_cooldown <= 0.0:
		if fighter.can_use_special() and roll < 0.18:
			fighter.input_buffer.push_action("special_attack", dir_to_target)
			_attack_cooldown = _get_attack_cooldown() + 0.35
		elif roll < 0.56:
			# Combo Light -> Light -> Heavy (tergantung difficulty)
			fighter.input_buffer.push_action("light_attack", dir_to_target)
			if _rng.randf() < _get_combo_chance():
				_combo_queue.append("light_attack")
				if _rng.randf() < _get_combo_chance():
					_combo_queue.append("heavy_attack")
				_combo_step_timer = 0.16
			_attack_cooldown = _get_attack_cooldown()
		elif roll < 0.78:
			fighter.input_buffer.push_action("heavy_attack", dir_to_target)
			_attack_cooldown = _get_attack_cooldown() + 0.20
		elif roll < 0.90:
			fighter.input_buffer.push_action("dodge", -dir_to_target)
			_attack_cooldown = 0.30
		else:
			# Mundur singkat (jeda bernapas manusiawi)
			_desired_move_x = float(-dir_to_target) * 0.75
	else:
		if roll < 0.45:
			_desired_move_x = float(-dir_to_target) * 0.6
		elif roll < 0.70:
			_guard_hold_timer = 0.25


func _get_decision_interval() -> float:
	match difficulty:
		Difficulty.EASY:
			return _rng.randf_range(0.55, 0.95)
		Difficulty.HARD:
			return _rng.randf_range(0.18, 0.34)
		_:
			return _rng.randf_range(0.30, 0.54)


func _get_attack_cooldown() -> float:
	match difficulty:
		Difficulty.EASY:
			return _rng.randf_range(0.75, 1.25)
		Difficulty.HARD:
			return _rng.randf_range(0.28, 0.52)
		_:
			return _rng.randf_range(0.45, 0.80)


func _get_block_chance() -> float:
	match difficulty:
		Difficulty.EASY:
			return 0.22
		Difficulty.HARD:
			return 0.68
		_:
			return 0.45


func _get_combo_chance() -> float:
	match difficulty:
		Difficulty.EASY:
			return 0.30
		Difficulty.HARD:
			return 0.82
		_:
			return 0.58
