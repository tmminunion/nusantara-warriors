class_name FighterController
extends CharacterBody3D
## Controller utama fighter 2.5D (bergerak pada sumbu X & Y, Z terkunci di 0).
## Mendukung Player (MobileControls + Keyboard) maupun AI (AIFighterController),
## sistem combat frame-data, HP/Energy, Guard/Perfect Guard, dan K.O.

signal hp_changed(current_hp: float, max_hp: float)
signal energy_changed(current_energy: float, max_energy: float)
signal state_updated(state_name: String)
signal fighter_ko(loser: FighterController)

@export var fighter_data: FighterData
@export var player_slot: int = 1
@export var is_player_controlled: bool = true
@export var gravity: float = 28.0
@export var pushbox_min_distance: float = 0.88

var opponent: FighterController
var ai_controller: AIFighterController
var facing_dir: int = 1
var current_hp: float = 1000.0
var current_energy: float = 50.0
var arena_left_bound: float = -9.0
var arena_right_bound: float = 9.0
var is_ko: bool = false
var match_locked: bool = false

# Input state terpadu (gabungan MobileControls + Keyboard atau AI)
var move_input_x: float = 0.0
var is_crouch_held: bool = false
var is_guard_held: bool = false
var input_buffer: InputBuffer = InputBuffer.new()

var _moveset: Dictionary = {}
var _special_cooldown_left: float = 0.0
var _hitstop_timer: float = 0.0
var _last_tap_dir: int = 0
var _last_tap_time: float = -10.0
var _prev_move_dir: int = 0
var _elapsed_time: float = 0.0
var _mobile_controls: MobileControls

@onready var body_collision: CollisionShape3D = $CollisionShape3D
@onready var character_model: Node3D = $CharacterModel
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var state_machine: FighterStateMachine = $StateMachine


func _ready() -> void:
	if fighter_data == null:
		fighter_data = FighterData.new()

	_moveset = FighterMoveset.build_moveset(fighter_data)
	current_hp = fighter_data.max_hp
	current_energy = fighter_data.max_energy * 0.5

	collision_layer = 0
	collision_mask = 0
	set_collision_layer_value(2, true)
	set_collision_mask_value(1, true)

	FighterVisualBuilder.build_fighter_visual(character_model, fighter_data)
	FighterAnimationSetup.setup_animations(character_model, animation_player, animation_tree)

	if hitbox:
		hitbox.setup(self)
	if hurtbox:
		hurtbox.setup(self)

	if state_machine:
		state_machine.state_changed.connect(_on_state_changed)
		state_machine.initialize(self)

	hp_changed.emit(current_hp, fighter_data.max_hp)
	energy_changed.emit(current_energy, fighter_data.max_energy)


func bind_mobile_controls(controls: MobileControls) -> void:
	_mobile_controls = controls
	if _mobile_controls == null:
		return
	if not _mobile_controls.action_pressed.is_connected(_on_mobile_action_pressed):
		_mobile_controls.action_pressed.connect(_on_mobile_action_pressed)
	if not _mobile_controls.action_released.is_connected(_on_mobile_action_released):
		_mobile_controls.action_released.connect(_on_mobile_action_released)
	if not _mobile_controls.dash_requested.is_connected(_on_mobile_dash_requested):
		_mobile_controls.dash_requested.connect(_on_mobile_dash_requested)


func set_arena_bounds(left_x: float, right_x: float) -> void:
	arena_left_bound = left_x
	arena_right_bound = right_x


func get_attack(attack_id: String) -> AttackData:
	return _moveset.get(attack_id, null) as AttackData


func can_use_special() -> bool:
	var sp: AttackData = get_attack("special")
	if sp == null:
		return false
	return _special_cooldown_left <= 0.0 and current_energy >= sp.energy_cost


func spend_energy(amount: float) -> void:
	current_energy = clampf(current_energy - amount, 0.0, fighter_data.max_energy)
	_special_cooldown_left = 4.0
	if is_player_controlled and _mobile_controls:
		_mobile_controls.trigger_special_cooldown(4.0)
	energy_changed.emit(current_energy, fighter_data.max_energy)


func gain_energy(amount: float) -> void:
	current_energy = clampf(current_energy + amount, 0.0, fighter_data.max_energy)
	energy_changed.emit(current_energy, fighter_data.max_energy)


func trigger_hitstop(duration: float) -> void:
	_hitstop_timer = maxf(_hitstop_timer, duration)


func reset_for_rematch(spawn_x: float) -> void:
	is_ko = false
	match_locked = false
	current_hp = fighter_data.max_hp
	current_energy = fighter_data.max_energy * 0.5
	_special_cooldown_left = 0.0
	_hitstop_timer = 0.0
	velocity = Vector3.ZERO
	global_position = Vector3(spawn_x, 0.0, 0.0)
	input_buffer.clear()
	if hitbox:
		hitbox.deactivate()
	if hurtbox:
		hurtbox.set_invulnerable(false)
	if state_machine:
		state_machine.transition_to("Idle", {"force": true})
	update_facing_immediate()
	hp_changed.emit(current_hp, fighter_data.max_hp)
	energy_changed.emit(current_energy, fighter_data.max_energy)


func receive_hit(attacker: FighterController, attack: AttackData) -> Dictionary:
	## Memproses serangan yang masuk. Mengembalikan hasil: { "blocked", "perfect_guard", "damage", "ko" }.
	if is_ko or attack == null:
		return {"blocked": false, "perfect_guard": false, "damage": 0.0, "ko": false}

	var push_dir: float = 1.0 if global_position.x >= attacker.global_position.x else -1.0
	var is_guarding: bool = (state_machine != null and state_machine.current_state_name == "Guard")

	# Cek apakah sedang Guard menghadap penyerang
	if is_guarding:
		var guard_st := state_machine.current_state as GuardState
		if guard_st and guard_st.is_perfect_guard_active():
			gain_energy(20.0)
			guard_st.apply_blockstun(0.06, push_dir * 2.2)
			trigger_hitstop(0.06)
			return {"blocked": true, "perfect_guard": true, "damage": 0.0, "ko": false}
		else:
			var chip: float = attack.chip_damage
			current_hp = maxf(1.0, current_hp - chip)
			gain_energy(6.0)
			hp_changed.emit(current_hp, fighter_data.max_hp)
			if guard_st:
				guard_st.apply_blockstun(attack.blockstun_duration, push_dir * attack.knockback.x * 0.55)
			trigger_hitstop(0.04)
			return {"blocked": true, "perfect_guard": false, "damage": chip, "ko": false}

	# Hit bersih!
	current_hp = maxf(0.0, current_hp - attack.damage)
	gain_energy(attack.energy_gain * 0.65)
	hp_changed.emit(current_hp, fighter_data.max_hp)
	trigger_hitstop(0.065 if attack.category in [AttackData.AttackCategory.HEAVY, AttackData.AttackCategory.SPECIAL] else 0.042)

	if current_hp <= 0.0:
		is_ko = true
		if state_machine:
			state_machine.transition_to("KO", {"winner": false, "push_dir": push_dir})
		fighter_ko.emit(self)
		return {"blocked": false, "perfect_guard": false, "damage": attack.damage, "ko": true}

	if attack.causes_knockdown:
		state_machine.transition_to("Knockdown", {"knockback": attack.knockback, "push_dir": push_dir})
	else:
		state_machine.transition_to("Hitstun", {"duration": attack.hitstun_duration, "knockback": attack.knockback, "push_dir": push_dir})

	return {"blocked": false, "perfect_guard": false, "damage": attack.damage, "ko": false}


func set_victory_pose() -> void:
	match_locked = true
	if state_machine:
		state_machine.transition_to("KO", {"winner": true})


func _physics_process(delta: float) -> void:
	_elapsed_time += delta
	if _special_cooldown_left > 0.0:
		_special_cooldown_left = maxf(0.0, _special_cooldown_left - delta)

	# Hitstop freeze singkat agar pukulan terasa berat & mantap
	if _hitstop_timer > 0.0:
		_hitstop_timer -= delta
		return

	input_buffer.tick(delta)

	if is_ko or match_locked:
		move_input_x = 0.0
		is_crouch_held = false
		is_guard_held = false
	elif is_player_controlled:
		_poll_player_inputs()
	elif ai_controller:
		ai_controller.tick_ai(delta)
	else:
		move_input_x = 0.0
		is_crouch_held = false
		is_guard_held = false

	if state_machine:
		state_machine.physics_update(delta)

	velocity.z = 0.0
	move_and_slide()
	global_position.z = 0.0

	_resolve_pushbox(delta)
	_clamp_to_arena()

	if not is_ko and is_on_floor() and state_machine and state_machine.current_state_name not in ["Dash", "Dodge", "Attack", "Knockdown", "KO"]:
		update_facing_immediate()


func _process(delta: float) -> void:
	if _hitstop_timer > 0.0:
		return
	if state_machine:
		state_machine.update(delta)


func _poll_player_inputs() -> void:
	var kb_x: float = Input.get_axis("move_left", "move_right")
	var kb_crouch: bool = Input.is_action_pressed("crouch")
	var kb_guard: bool = Input.is_action_pressed("guard")

	var touch_x: float = 0.0
	var touch_crouch: bool = false
	var touch_guard: bool = false
	if _mobile_controls:
		touch_x = _mobile_controls.get_move_x()
		touch_crouch = _mobile_controls.is_crouch_active()
		touch_guard = _mobile_controls.is_guard_held()

	move_input_x = touch_x if absf(touch_x) > 0.1 else kb_x
	is_crouch_held = touch_crouch or kb_crouch
	is_guard_held = touch_guard or kb_guard

	if Input.is_action_just_pressed("jump"):
		input_buffer.push_action("jump")
	if Input.is_action_just_pressed("dash"):
		var dir_hint: int = signi(int(round(move_input_x)))
		if dir_hint == 0:
			dir_hint = facing_dir
		input_buffer.push_action("dash", dir_hint)
	if Input.is_action_just_pressed("dodge"):
		input_buffer.push_action("dodge", -facing_dir)
	if Input.is_action_just_pressed("light_attack"):
		input_buffer.push_action("light_attack")
	if Input.is_action_just_pressed("heavy_attack"):
		input_buffer.push_action("heavy_attack")
	if Input.is_action_just_pressed("special_attack"):
		input_buffer.push_action("special_attack")

	var curr_dir: int = 0
	if kb_x > 0.5:
		curr_dir = 1
	elif kb_x < -0.5:
		curr_dir = -1
	if curr_dir != 0 and _prev_move_dir == 0:
		if curr_dir == _last_tap_dir and (_elapsed_time - _last_tap_time) <= 0.25:
			input_buffer.push_action("dash", curr_dir)
			_last_tap_dir = 0
		else:
			_last_tap_dir = curr_dir
			_last_tap_time = _elapsed_time
	_prev_move_dir = curr_dir


func _on_mobile_action_pressed(action_name: String) -> void:
	if not is_player_controlled or is_ko or match_locked:
		return
	var dir_hint: int = signi(int(round(move_input_x)))
	if dir_hint == 0:
		dir_hint = facing_dir
	input_buffer.push_action(action_name, dir_hint)


func _on_mobile_action_released(action_name: String) -> void:
	if not is_player_controlled or is_ko or match_locked:
		return
	var was_tap: bool = input_buffer.release_action(action_name)
	if action_name == "guard" and was_tap:
		input_buffer.push_action("dodge", -facing_dir)


func _on_mobile_dash_requested(dir: int) -> void:
	if not is_player_controlled or is_ko or match_locked:
		return
	input_buffer.push_action("dash", dir)


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * fighter_data.gravity_scale * delta


func update_facing_immediate() -> void:
	if opponent == null:
		return
	var dx: float = opponent.global_position.x - global_position.x
	if absf(dx) > 0.08:
		facing_dir = 1 if dx >= 0.0 else -1
	if character_model:
		character_model.rotation.y = 0.0 if facing_dir == 1 else PI


func is_moving_forward() -> bool:
	return (move_input_x * float(facing_dir)) > 0.15


func set_crouch_collision(crouching: bool) -> void:
	if body_collision and body_collision.shape is CapsuleShape3D:
		var cap := body_collision.shape as CapsuleShape3D
		if crouching:
			cap.height = 1.15
			body_collision.position.y = 0.62
		else:
			cap.height = 1.75
			body_collision.position.y = 0.92
	if hurtbox:
		hurtbox.set_crouching(crouching)


func play_anim(state_node_name: String) -> void:
	if animation_tree and animation_tree.active:
		var playback := animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
		if playback:
			playback.travel(state_node_name)
	elif animation_player and animation_player.has_animation(state_node_name):
		animation_player.play(state_node_name)


func _resolve_pushbox(delta: float) -> void:
	if opponent == null:
		return
	if absf(global_position.y - opponent.global_position.y) > 1.35:
		return
	var dx: float = global_position.x - opponent.global_position.x
	var abs_dx: float = absf(dx)
	if abs_dx < pushbox_min_distance:
		var push_dir: float = 1.0 if dx >= 0.0 else -1.0
		if abs_dx < 0.001:
			push_dir = -1.0 if player_slot == 1 else 1.0
		var overlap: float = (pushbox_min_distance - abs_dx) * 0.5
		global_position.x += push_dir * minf(overlap, 8.0 * delta)


func _clamp_to_arena() -> void:
	global_position.x = clampf(global_position.x, arena_left_bound, arena_right_bound)


func _on_state_changed(_prev: String, next_state: String) -> void:
	state_updated.emit(next_state)
